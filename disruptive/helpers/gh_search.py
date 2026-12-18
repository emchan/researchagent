#!/usr/bin/env python3
"""GitHub repo search via API (paced). Usage: gh_search.py "query" [query2 ...]"""
import json, sys, time, urllib.parse, urllib.request

UA = {"User-Agent": "researchagent-deepdive/1.0", "Accept": "application/vnd.github+json"}


def search(q, per_page=4):
    url = "https://api.github.com/search/repositories?q=" + urllib.parse.quote(q) + f"&per_page={per_page}"
    for attempt in range(3):
        try:
            req = urllib.request.Request(url, headers=UA)
            with urllib.request.urlopen(req, timeout=25) as r:
                j = json.loads(r.read())
            return [(it["full_name"], it["stargazers_count"], (it.get("description") or "")[:80])
                    for it in j.get("items", [])]
        except Exception as e:
            time.sleep(10 * (attempt + 1))
    return [("ERR", repr(e)[:60], "")]


for q in sys.argv[1:]:
    res = search(q)
    print(f"### {q}")
    for fn, st, desc in res:
        print(f"  {fn}  ★{st}  {desc}")
    time.sleep(8)
