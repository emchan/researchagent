#!/usr/bin/env python3
"""Assemble the final book HTML from the skeleton + chapter fragments.

Each fragment file chapters/<id>.html contains the INNER content for the
<section class="chapter" id="<id>"> body (headings + content). This script
replaces the placeholder div in the skeleton with the fragment content and
writes the final output file.
"""
import re, sys, os, glob

BASE = os.path.dirname(os.path.abspath(__file__))
SKELETON = os.path.join(BASE, 'book-skeleton.html')
OUTNAME = sys.argv[1] if len(sys.argv) > 1 else 'agentic-rack-MagicNUC-qwen4-35b-a3b-2026-12-06.html'

with open(SKELETON, encoding='utf-8') as f:
    html = f.read()

frags = {}
for path in glob.glob(os.path.join(BASE, 'chapters', '*.html')):
    sec_id = os.path.splitext(os.path.basename(path))[0]
    with open(path, encoding='utf-8') as f:
        frags[sec_id] = f.read().strip()

replaced = 0
for sec_id, content in sorted(frags.items()):
    # Replace <div class="body placeholder">...</div> inside the section with that id
    pat = re.compile(
        r'(<section class="chapter" id="' + re.escape(sec_id) + r'"[^>]*>\s*<h2>.*?</h2>)\s*<div class="body placeholder">.*?</div>',
        re.S)
    new_html, n = pat.subn(lambda m: m.group(1) + '\n' + content, html)
    if n:
        html = new_html
        replaced += 1
    else:
        print(f'WARN: no placeholder found for {sec_id}', file=sys.stderr)

with open(os.path.join(BASE, OUTNAME), 'w', encoding='utf-8') as f:
    f.write(html)

remaining = html.count('placeholder">Writer subagent')
print(f'assembled {OUTNAME}: {replaced} fragments applied, {remaining} chapter placeholders remaining')