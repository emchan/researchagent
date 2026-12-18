#!/usr/bin/env python3
"""Extract arXiv search results from arxiv.org/search HTML saved by curl.
Usage: arxiv_extract.py FILE.html [FILE2.html ...]  -> prints ID<TAB>date<TAB>first-author<TAB>title
"""
import re, sys, html

def parse(path):
    t = open(path, encoding="utf-8", errors="ignore").read()
    # each result: <li class="arxiv-result"> ... </li>
    items = re.split(r'<li class="arxiv-result">', t)[1:]
    out = []
    for it in items:
        m = re.search(r'href="/abs/([0-9v.]+)"', it) or re.search(r'arXiv:([0-9v.]+)', it)
        if not m:
            continue
        aid = m.group(1)
        tm = re.search(r'<p class="title[^"]*">\s*(?:<span[^>]*>)?\s*(.*?)\s*</p>', it, re.S)
        title = html.unescape(re.sub(r'<[^>]+>', '', tm.group(1))).strip() if tm else '?'
        am = re.search(r'<p class="authors">.*?</span>(.*?)</p>', it, re.S)
        auth = '?'
        if am:
            names = [html.unescape(re.sub(r'<[^>]+>', '', a)).strip()
                     for a in re.findall(r'<a[^>]*>(.*?)</a>', am.group(1), re.S)]
            auth = names[0] if names else '?'
        dm = re.search(r'<p class="is-size-7">.*?(Submitted[^.<]*)', it, re.S)
        date = ''
        if dm:
            date = html.unescape(re.sub(r'<[^>]+>', '', dm.group(1))).strip()[:60]
        cm = re.search(r'<p class="comments[^"]*">(.*?)</p>', it, re.S)
        comments = html.unescape(re.sub(r'<[^>]+>', '', cm.group(1))).strip()[:80] if cm else ''
        out.append((aid, date, auth, title, comments))
    return out

seen = set()
for path in sys.argv[1:]:
    for aid, date, auth, title, comments in parse(path):
        key = aid.split('v')[0]
        if key in seen:
            continue
        seen.add(key)
        print(f"{aid}\t{date}\t{auth}\t{title}\t{comments}")
