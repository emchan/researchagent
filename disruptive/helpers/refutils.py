#!/usr/bin/env python3
"""Reference verification helpers for the disruptive deep-dive wave (2026-12-18).

- arxiv_search(title): query the arXiv API by title, return (id, title, year, url).
- check_url(url): HTTP HEAD (fallback GET) status.
Used while authoring disruptive/sources/*.md so every cited reference is verified
before it is written down. Not part of the HTML build.
"""
import json, re, socket, sys, time, urllib.parse, urllib.request

socket.setdefaulttimeout(20)
UA = {"User-Agent": "researchagent-refutils/1.0 (deep-dive wave verification)"}


def _get(url, timeout=20):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read(), r.status


def arxiv_search(title, max_results=5):
    """Search arXiv for a paper title; return list of dicts."""
    q = urllib.parse.quote(f'ti:"{title}"')
    url = (f"http://export.arxiv.org/api/query?search_query={q}"
           f"&start=0&max_results={max_results}")
    try:
        body, _ = _get(url)
    except Exception as e:
        return [{"error": repr(e)[:120], "query": title}]
    text = body.decode("utf-8", "ignore")
    entries = re.findall(r"<entry>(.*?)</entry>", text, re.S)
    out = []
    for e in entries:
        aid = re.search(r"<id>http://arxiv.org/abs/([^<]+)</id>", e)
        t = re.search(r"<title>(.*?)</title>", e, re.S)
        pub = re.search(r"<published>(\d{4})-", e)
        upd = re.search(r"<updated>(\d{4}-\d{2}-\d{2})", e)
        authors = re.findall(r"<name>([^<]+)</name>", e)
        out.append({
            "id": aid.group(1) if aid else None,
            "title": re.sub(r"\s+", " ", t.group(1)).strip() if t else None,
            "published": pub.group(1) if pub else None,
            "updated": upd.group(1) if upd else None,
            "first_author": authors[0] if authors else None,
            "n_authors": len(authors),
        })
    return out


def github_repo(full_name):
    """Return repo metadata or error string."""
    try:
        body, _ = _get(f"https://api.github.com/repos/{full_name}")
        j = json.loads(body.decode())
        return {"full_name": j.get("full_name"), "stars": j.get("stargazers_count"),
                "pushed_at": j.get("pushed_at"), "desc": (j.get("description") or "")[:120]}
    except Exception as e:
        return {"error": repr(e)[:120], "repo": full_name}


def check_url(url, method="HEAD"):
    """Return (status, final_url) or ('ERR', reason)."""
    try:
        req = urllib.request.Request(url, method=method, headers=UA)
        with urllib.request.urlopen(req, timeout=20) as r:
            return r.status, r.url
    except urllib.error.HTTPError as e:
        return e.code, url
    except Exception as e:
        return "ERR", repr(e)[:140]


def extract_urls(path):
    """All http(s) URLs in a markdown file, in order of first appearance."""
    text = open(path, encoding="utf-8").read()
    urls = re.findall(r"https?://[^\s<>)\]\"']+", text)
    seen, out = set(), []
    for u in urls:
        u = u.rstrip(".,;:")
        if u not in seen:
            seen.add(u)
            out.append(u)
    return out


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "help"
    if cmd == "arxiv":
        for r in arxiv_search(sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 3):
            print(json.dumps(r, ensure_ascii=False))
    elif cmd == "gh":
        print(json.dumps(github_repo(sys.argv[2]), ensure_ascii=False))
    elif cmd == "urls":
        for p in sys.argv[2:]:
            for u in extract_urls(p):
                print(u)
    else:
        print("usage: refutils.py arxiv TITLE | gh OWNER/REPO | urls FILE...")
