#!/usr/bin/env python3
import re, sys, io

SRC = "/mnt/f/researchagent/tensorverify/findings-qwen4-35B-A3B.html"

def rd(p):
    with io.open(p, encoding="utf-8") as f: return f.read()

content = rd(SRC)
orig_len = len(content)

css   = rd("/tmp/opencode/block_css.html")
lopen = rd("/tmp/opencode/block_layout_open.html")
lclose= rd("/tmp/opencode/block_layout_close.html")
over  = rd("/tmp/opencode/block_overview.html")

# 1) inject CSS before the single </style>
assert content.count("</style>") == 1
content = content.replace("</style>", css.rstrip("\n") + "\n</style>", 1)

# 2) body open: wrap in layout + sidebar + main
old_open = '<body>\n<div class="wrap">'
assert content.count(old_open) == 1, content.count(old_open)
content = content.replace(old_open, lopen.rstrip("\n"), 1)

# 3) replace the old in-content TOC nav with the overview infographic
m = re.search(r'<nav class="toc">.*?</nav>', content, flags=re.DOTALL)
assert m, "nav.toc not found"
content = content[:m.start()] + over.rstrip("\n") + content[m.end():]

# 4) tail: replace </div></body></html> with main-close + layout-close + disclaimer + script
tail = '</div>\n</body>\n</html>\n'
assert content.endswith(tail), repr(content[-40:])
content = content[:-len(tail)] + lclose

with io.open(SRC, "w", encoding="utf-8", newline="") as f:
    f.write(content)

print("OK structural restructure applied")
print("orig bytes:", orig_len, "-> new bytes:", len(content))