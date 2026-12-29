#!/usr/bin/env python3
"""Rebuild agentic-ecosystem/index.html from the chapter sources.

Pipeline (documented so regeneration never regresses the host back-link fix):
  1. assemble.py merges book-skeleton.html + chapters/*.html -> base book HTML.
  2. Re-apply the host back-link fix that lives ONLY in the assembled output:
       a. inject `.backlink{margin:8px 0 12px}.backlink a{font-weight:600}` CSS
       b. rewrite the <body> back-link to the depth-correct root link
          (<a href="../index.html">Repository index</a>) with inline margin.
       c. rewrite concept-map card anchors (../index.html#chN -> #chN): correct
          in chapters/, dead once inlined into the folder index.
This keeps index.html == assemble(sources) + host-fix, deterministically.
"""
import os, sys, subprocess

BASE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, BASE)

# 1. assemble from sources (writes the dated rack file by default; we capture to a temp then post-process)
tmp = os.path.join(BASE, "_regen_base.html")
subprocess.run([sys.executable, os.path.join(BASE, "assemble.py"), tmp], check=True)

with open(tmp, encoding="utf-8") as f:
    h = f.read()
os.remove(tmp)

# 2a. inject .backlink CSS (host fix) right after the first <style> open
css = ".backlink{margin:8px 0 12px}.backlink a{font-weight:600}"
marker = "<style>"
i = h.index(marker) + len(marker)
h = h[:i] + css + h[i:]

# 2b. rewrite the header back-link to the depth-correct root index (host fix).
# The skeleton carries the back-link inside <header class="book"> (it moved there
# from <body> when the header was introduced); assemble.py now injects the reader
# controls right after the <header> opening tag, so match the anchor itself
# (unique in the assembled output) rather than the contiguous header line.
old = '<a href="index.html">\u2190 Back to main report</a>'
new = '<a href="../index.html">\u2190 Repository index</a>'
assert h.count(old) == 1, "header back-link pattern not found/ambiguous — skeleton changed"
h = h.replace(old, new, 1)

# 2c. de-duplicate injected ra-* style blocks: every chapter fragment carries its
# own copy of the reader-control styles; assembled pages must keep one each.
import re as _re
_seen_ids = set()
def _dedup_style(m):
    sid = m.group(2)
    if sid in _seen_ids:
        return ''
    _seen_ids.add(sid)
    return m.group(0)
h = _re.sub(r'<(style|script) id="(ra-[^"]+)">.*?</\1>', _dedup_style, h, flags=_re.S)

# 2d. concept-map card anchors: chapter fragments carry href="../index.html#chN",
# which is correct from chapters/ (resolves to the agentic index) but dead once
# inlined here (resolves to the ROOT index, which has no ch*/appE anchors).
# Rewrite to same-page fragments in the assembled output only.
h = h.replace('href="../index.html#', 'href="#')

out = os.path.join(BASE, "index.html")
with open(out, "w", encoding="utf-8") as f:
    f.write(h)
print(f"rebuilt {out}: {len(h)} bytes")
