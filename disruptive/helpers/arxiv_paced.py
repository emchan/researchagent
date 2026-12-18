#!/usr/bin/env python3
"""Paced arXiv API search helper for the 2026-12-18 deep-dive wave.

Queries the arXiv export API with pacing + retry/backoff (429 rate limits),
prints compact one-line results: ID | published-year | first-author | title.
Usage:
  arxiv_paced.py "query string" [max_results]
  arxiv_paced.py --file queries.txt        # one query per line; results grouped
"""
import re, sys, time, urllib.parse, urllib.request, urllib.error

UA = {"User-Agent": "researchagent-deepdive-wave/1.0 (reference verification)"}
BASE = "http://export.arxiv.org/api/query?"


def query(search_query, max_results=10, retries=4):
    q = urllib.parse.quote(search_query)
    url = f"{BASE}search_query={q}&start=0&max_results={max_results}&sortBy=relevance"
    for attempt in range(retries):
        try:
            req = urllib.request.Request(url, headers=UA)
            with urllib.request.urlopen(req, timeout=30) as r:
                return r.read().decode("utf-8", "ignore")
        except urllib.error.HTTPError as e:
            if e.code == 429:
                time.sleep(8 * (attempt + 1))
                continue
            return f"__ERROR__ {e.code} {search_query}"
        except Exception as e:
            time.sleep(4 * (attempt + 1))
    return "__ERROR__ exhausted retries"


def entries(xml):
    out = []
    for e in re.findall(r"<entry>(.*?)</entry>", xml, re.S):
        aid = re.search(r"<id>http://arxiv.org/abs/([^<]+)</id>", e)
        t = re.search(r"<title>(.*?)</title>", e, re.S)
        pub = re.search(r"<published>(\d{4})-", e)
        au = re.findall(r"<name>([^<]+)</name>", e)
        out.append((aid.group(1) if aid else "?", pub.group(1) if pub else "????",
                    au[0] if au else "?", re.sub(r"\s+", " ", t.group(1)).strip() if t else "?"))
    return out


def main():
    args = sys.argv[1:]
    queries = []
    if args and args[0] == "--file":
        queries = [l.strip() for l in open(args[1]) if l.strip() and not l.startswith("#")]
        n = 10
    else:
        queries = [args[0]]
        n = int(args[1]) if len(args) > 1 else 10
    for i, qy in enumerate(queries):
        xml = query(f'ti:"{qy}"' if False else qy, n)
        if xml.startswith("__ERROR__"):
            print(f"### QUERY: {qy}\n{xml}")
        else:
            es = entries(xml)
            print(f"### QUERY ({len(es)} results): {qy}")
            for aid, yr, au, title in es:
                print(f"{aid} | {yr} | {au} | {title}")
        if i < len(queries) - 1:
            time.sleep(4)


if __name__ == "__main__":
    main()
