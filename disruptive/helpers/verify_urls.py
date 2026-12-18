#!/usr/bin/env python3
"""Verify a list of candidate URLs (one per line, # comments allowed).
HEAD first; on 4xx/5xx retry GET; record final status + redirected URL.
Usage: verify_urls.py LIST.txt > RESULTS.tsv   (TSV: status<TAB>url<TAB>final)
Paces requests to be polite; 3 concurrent streams are avoided (serial + 1.2s gap).
"""
import re, sys, time, urllib.request, urllib.error

UA = {"User-Agent": "Mozilla/5.0 (X11; Linux x86_64) researchagent-deepdive/1.0"}


def check(url, timeout=25):
    for method in ("HEAD", "GET"):
        try:
            req = urllib.request.Request(url, method=method, headers=UA)
            with urllib.request.urlopen(req, timeout=timeout) as r:
                body = r.read(200000).decode("utf-8", "ignore") if method == "GET" else ""
                return r.status, r.url, body
        except urllib.error.HTTPError as e:
            if method == "HEAD" and e.code in (403, 405, 501):
                continue  # try GET
            return e.code, url, ""
        except Exception as e:
            if method == "GET":
                return "ERR", repr(e)[:100], ""
            time.sleep(2)
    return "ERR", "both methods failed", ""


def page_title(body):
    if not body:
        return ""
    m = re.search(r"<title[^>]*>(.*?)</title>", body, re.S | re.I)
    if not m:
        m = re.search(r'<meta[^>]+property="og:title"[^>]+content="([^"]+)"', body, re.I)
    return re.sub(r"\s+", " ", m.group(1)).strip()[:110] if m else ""


def main():
    lines = [l.strip() for l in open(sys.argv[1]) if l.strip() and not l.startswith("#")]
    for u in lines:
        st, fin, body = check(u)
        title = page_title(body) if st == 200 else ""
        print(f"{st}\t{u}\t{fin if fin != u else ''}\t{title}", flush=True)
        time.sleep(1.2)


if __name__ == "__main__":
    main()
