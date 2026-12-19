#!/usr/bin/env python3
"""Paced arXiv title search: read titles (one per line), write TSV results."""
import re, sys, time, urllib.parse, urllib.request, urllib.error

UA = {"User-Agent": "researchagent-deepdive/1.0"}

def search(q, n=2, attempts=5):
    url = ("http://export.arxiv.org/api/query?search_query=%s&start=0&max_results=%d"
           % (urllib.parse.quote(q), n))
    delay = 4
    for i in range(attempts):
        try:
            req = urllib.request.Request(url, headers=UA)
            with urllib.request.urlopen(req, timeout=30) as r:
                body = r.read().decode("utf-8", "ignore")
            out = []
            for e in re.findall(r"<entry>(.*?)</entry>", body, re.S):
                aid = re.search(r"<id>http://arxiv.org/abs/([^<]+)</id>", e)
                t = re.search(r"<title>(.*?)</title>", e, re.S)
                pub = re.search(r"<published>(\d{4})-", e)
                out.append((aid.group(1) if aid else "?", pub.group(1) if pub else "?",
                            re.sub(r"\s+", " ", t.group(1)).strip()[:100] if t else "?"))
            return out
        except urllib.error.HTTPError as ex:
            if ex.code == 429 and i < attempts - 1:
                time.sleep(delay); delay = min(delay * 2, 90); continue
            return [("ERR", str(ex.code), "")]
        except Exception as ex:
            if i < attempts - 1:
                time.sleep(delay); continue
            return [("ERR", repr(ex)[:60], "")]
    return [("ERR", "exhausted", "")]

def main():
    queries = [l.strip() for l in open(sys.argv[1]) if l.strip() and not l.startswith("#")]
    for q in queries:
        res = search(q, 2)
        for r in res:
            print(f"{q[:60]}\t{r[0]}\t{r[1]}\t{r[2]}", flush=True)
        time.sleep(3.5)

if __name__ == "__main__":
    main()
