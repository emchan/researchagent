#!/usr/bin/env python3
"""Fetch external links found in the repo and store them in articles.db.

Scope (per user): fetch title + full text for content pages.
- HTML pages: extract <title>/og:title, author meta, keywords, description, and
  visible text as full_text (stdlib html.parser; no bs4 available).
- PDFs: extract text with pypdf.
- Binary assets (images/fonts/etc.): skipped.

Safety/ethics:
- Descriptive User-Agent identifying a research fetcher.
- Per-host minimum interval (polite rate limiting) + retry/backoff on 429/5xx.
- Resume-safe: any URL already present in articles.db is skipped.
- Progress + failures written to log files.
"""
import os, sys, re, time, sqlite3, threading, collections, datetime, io, json
import concurrent.futures as cf
import requests

ROOT = "/mnt/f/researchagent"
DB = os.path.join(ROOT, "articles.db")
URL_LIST = os.path.join(ROOT, "new_external_links_clean.txt")
LOGDIR = os.path.join(ROOT, "fetch_logs")
os.makedirs(LOGDIR, exist_ok=True)
PROGRESS_LOG = os.path.join(LOGDIR, "fetch_progress.log")
FAIL_LOG = os.path.join(LOGDIR, "fetch_failures.txt")

UA = ("Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) "
      "Chrome/120.0 Safari/537.36 researchagent-corpus/1.0 (+research corpus build)")

# per-host politeness: minimum seconds between requests to the same host
HOST_INTERVAL = float(os.environ.get("HOST_INTERVAL", "1.2"))
MAX_WORKERS = int(os.environ.get("MAX_WORKERS", "12"))
TIMEOUT = float(os.environ.get("TIMEOUT", "25"))
RETRIES = int(os.environ.get("RETRIES", "2"))

BINARY_EXT = {".png",".jpg",".jpeg",".gif",".svg",".webp",".css",".js",".mjs",
              ".woff",".woff2",".ttf",".otf",".ico",".mp4",".webm",".mp3",".zip",
              ".tar",".gz",".bz2",".xz",".bin",".so",".dll",".exe"}

from html.parser import HTMLParser

class MetaParser(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.title = None
        self.in_title = False
        self.metas = []          # list of (name/property, content)
        self.text_chunks = []
        self._skip_depth = 0
        self.h1 = None
        self.in_h1 = False

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag in ("script","style","noscript","template","svg","iframe"):
            self._skip_depth += 1
        if tag == "title":
            self.in_title = True
        if tag == "h1" and self.h1 is None:
            self.in_h1 = True
            self._h1_parts = []
        if tag == "meta":
            name = (a.get("name") or a.get("property") or "").lower()
            content = a.get("content")
            if name and content is not None:
                self.metas.append((name, content))

    def handle_endtag(self, tag):
        if tag in ("script","style","noscript","template","svg","iframe"):
            self._skip_depth = max(0, self._skip_depth - 1)
        if tag == "title":
            self.in_title = False
        if tag == "h1" and self.in_h1:
            self.in_h1 = False
            self.h1 = " ".join("".join(self._h1_parts).split())

    def handle_data(self, data):
        if self.in_title and self.title is None:
            self.title = data
        if self.in_h1:
            self._h1_parts.append(data)
        if self._skip_depth == 0:
            s = data.strip()
            if s:
                self.text_chunks.append(s)

    def get_meta(self, *names):
        out = []
        for n, c in self.metas:
            if n in names and c:
                out.append(c)
        return out

def collapse(s):
    return re.sub(r"\s+", " ", s or "").strip()

def extract_html(text):
    p = MetaParser()
    try:
        p.feed(text)
        p.close()
    except Exception:
        pass
    title = collapse(p.title) or p.h1 or ""
    authors = []
    # citation_author / article:author are typically ONE author per tag in
    # "Last, First" form -> split on ';' only, keep commas intact.
    for names in (("citation_author",), ("article:author",), ("parsely-author",)):
        for v in p.get_meta(*names):
            for part in re.split(r"[;]", v):
                part = collapse(part)
                if part and part not in authors:
                    authors.append(part)
    # generic 'author' meta is often a comma/semicolon list of names.
    if not authors:
        for v in p.get_meta("author", "parsely-author", "dc.creator"):
            for part in re.split(r"[;,]", v):
                part = collapse(part)
                if part and part not in authors:
                    authors.append(part)
    keywords = []
    for v in p.get_meta("keywords", "citation_keywords"):
        for part in re.split(r"[;,]", v):
            part = part.strip()
            if part and part not in keywords:
                keywords.append(part)
    summary = ""
    for v in p.get_meta("description", "og:description", "citation_abstract", "dc.description"):
        if v:
            summary = collapse(v)
            break
    if not summary:
        # fall back to first substantial paragraph-ish chunk
        for ch in p.text_chunks:
            if len(ch) > 80:
                summary = ch[:600]
                break
    full_text = collapse(" ".join(p.text_chunks))
    return title, "; ".join(authors), "; ".join(keywords), summary, full_text

def extract_pdf(data):
    try:
        from pypdf import PdfReader
        r = PdfReader(io.BytesIO(data))
        title = ""
        try:
            md = r.metadata or {}
            title = collapse(str(md.get("/Title") or ""))
        except Exception:
            pass
        chunks = []
        for i, page in enumerate(r.pages):
            if i >= 60:  # cap pages
                break
            try:
                t = page.extract_text() or ""
            except Exception:
                t = ""
            if t.strip():
                chunks.append(t)
        full_text = collapse(" ".join(chunks))
        return title, full_text
    except Exception as e:
        return "", ""

# ---- rate limiting ----
host_lock = threading.Lock()
host_last = {}
host_cv = threading.Condition(host_lock)

def wait_host(host):
    with host_cv:
        while True:
            now = time.monotonic()
            last = host_last.get(host, 0.0)
            delta = now - last
            if delta >= HOST_INTERVAL:
                host_last[host] = now
                return
            time.sleep(min(HOST_INTERVAL - delta, HOST_INTERVAL))

def host_of(url):
    m = re.match(r"https?://([^/]+)", url)
    return m.group(1).lower() if m else url

def fetch_one(url):
    host = host_of(url)
    last_err = None
    for attempt in range(RETRIES + 1):
        wait_host(host)
        try:
            r = requests.get(url, headers={"User-Agent": UA, "Accept": "*/*"},
                             timeout=TIMEOUT, allow_redirects=True)
            ct = (r.headers.get("Content-Type") or "").lower()
            if r.status_code == 404:
                return ("404", url, host, "")
            if r.status_code in (403, 429, 503):
                # backoff then retry
                time.sleep(min(2 ** attempt * 2, 20))
                last_err = f"HTTP {r.status_code}"
                continue
            if r.status_code >= 400:
                return (f"HTTP {r.status_code}", url, host, "")
            # binary?
            path = r.url.split("?")[0].lower()
            ext = os.path.splitext(path)[1]
            if ext in BINARY_EXT or ("image/" in ct or "font/" in ct):
                return ("skip-binary", url, host, ct)
            if "pdf" in ct or path.endswith(".pdf"):
                title, full = extract_pdf(r.content)
                if not title:
                    # fallback: use the last path segment, humanized
                    seg = path.rstrip("/").split("/")[-1]
                    title = collapse(re.sub(r"[_%+]", " ", os.path.splitext(seg)[0]))
                return ("ok-pdf", url, host, (title, "", "", "", full))
            if "html" in ct or ct == "" or "text/" in ct or "xml" in ct:
                text = r.text
                title, authors, keywords, summary, full = extract_html(text)
                return ("ok-html", url, host, (title, authors, keywords, summary, full))
            # unknown content type: treat as text if small, else skip
            return ("skip-ct", url, host, ct)
        except requests.exceptions.RequestException as e:
            last_err = type(e).__name__
            time.sleep(min(2 ** attempt, 10))
        except Exception as e:
            last_err = f"{type(e).__name__}: {e}"
            time.sleep(min(2 ** attempt, 10))
    return ("fail:" + (last_err or "?"), url, host, "")

def main():
    os.makedirs(LOGDIR, exist_ok=True)
    urls = [l.strip() for l in open(URL_LIST) if l.strip()]
    con = sqlite3.connect(DB)
    existing = set(r[0] for r in con.execute("SELECT url FROM articles"))
    todo = [u for u in urls if u not in existing]
    print(f"total={len(urls)} existing={len(existing)} todo={len(todo)}", flush=True)

    done = 0
    ok = 0
    fails = collections.Counter()
    lock = threading.Lock()
    start = time.time()

    def store(result):
        nonlocal done, ok
        status, url, host, payload = result
        done += 1
        if status.startswith("ok-"):
            ok += 1
            title, authors, keywords, summary, full = payload
            fetch_date = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
            with lock:
                con.execute("INSERT INTO articles (url,fetch_date,title,authors,keywords,summary,full_text) "
                            "VALUES (?,?,?,?,?,?,?)",
                            (url, fetch_date, title, authors, keywords, summary, full))
                con.commit()
        else:
            fails[status.split(":")[0]] += 1
            with lock:
                with open(FAIL_LOG, "a") as f:
                    f.write(f"{status}\t{url}\n")
        if done % 25 == 0 or done == len(todo):
            el = time.time() - start
            rate = done / el if el else 0
            with lock:
                msg = f"[{done}/{len(todo)}] ok={ok} fail={dict(fails)} rate={rate:.2f}/s elapsed={el:.0f}s"
            print(msg, flush=True)
            with open(PROGRESS_LOG, "a") as f:
                f.write(msg + "\n")

    with cf.ThreadPoolExecutor(max_workers=MAX_WORKERS) as ex:
        futs = [ex.submit(fetch_one, u) for u in todo]
        for fut in cf.as_completed(futs):
            try:
                store(fut.result())
            except Exception as e:
                with lock:
                    fails["exc"] += 1
                    with open(FAIL_LOG, "a") as f:
                        f.write(f"exc\t{e}\n")

    el = time.time() - start
    total_now = con.execute("SELECT COUNT(*) FROM articles").fetchone()[0]
    print(f"DONE todo={len(todo)} ok={ok} fails={dict(fails)} elapsed={el:.0f}s db_total={total_now}", flush=True)
    con.close()

if __name__ == "__main__":
    main()
