#!/usr/bin/env python3
"""Batch-verify arXiv IDs against the arXiv API (id_list lookup).

Usage: check_ids.py IDS_FILE > RESULTS.tsv
IDS_FILE: one arXiv id (with or without version) per line; # comments allowed.
Prints: id<TAB>status<TAB>title (status OK if the API returns an entry whose
title plausibly matches the expected title given in the ids file as `id # expected`).
"""
import re, sys, time, urllib.parse, urllib.request, urllib.error

UA = {"User-Agent": "researchagent-deepdive/1.0 (ref verification)"}


def fetch(id_list, attempts=6):
    url = ("http://export.arxiv.org/api/query?id_list=%s&max_results=%d"
           % (",".join(id_list), len(id_list)))
    req = urllib.request.Request(url, headers=UA)
    delay = 5
    for i in range(attempts):
        try:
            with urllib.request.urlopen(req, timeout=30) as r:
                return r.read().decode("utf-8", "ignore")
        except urllib.error.HTTPError as e:
            if e.code == 429 and i < attempts - 1:
                time.sleep(delay)
                delay = min(delay * 2, 60)
                continue
            raise
    raise RuntimeError("arxiv API rate-limited after %d attempts" % attempts)


def main():
    lines = [l.strip() for l in open(sys.argv[1]) if l.strip() and not l.startswith("#")]
    ids, expects = [], {}
    for l in lines:
        parts = l.split("#", 1)
        i = parts[0].strip()
        if i:
            ids.append(i)
            expects[i] = parts[1].strip() if len(parts) > 1 else ""
    # arXiv API caps id_list per request; chunk by 40
    out = []
    for c in range(0, len(ids), 40):
        chunk = ids[c:c + 40]
        body = fetch(chunk)
        entries = re.findall(r"<entry>(.*?)</entry>", body, re.S)
        got = {}
        for e in entries:
            aid = re.search(r"<id>http://arxiv.org/abs/([^<]+)</id>", e)
            t = re.search(r"<title>(.*?)</title>", e, re.S)
            pub = re.search(r"<published>(\d{4})-", e)
            if aid:
                got[re.sub(r"v\d+$", "", aid.group(1))] = (
                    re.sub(r"\s+", " ", t.group(1)).strip() if t else "",
                    pub.group(1) if pub else "")
        for i in chunk:
            base = re.sub(r"v\d+$", "", i)
            if base in got:
                title, year = got[base]
                exp = expects.get(i, "") or expects.get(base, "")
                ok = "OK" if not exp else ("OK" if exp.lower()[:40] in title.lower() else "MISMATCH")
                out.append(f"{i}\t{ok}\t{year}\t{title[:110]}")
            else:
                out.append(f"{i}\tNOTFOUND\t\t")
        time.sleep(8)
    print("\n".join(out))


if __name__ == "__main__":
    main()
