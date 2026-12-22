#!/usr/bin/env python3
"""Build evolution/index.html: the cross-stack evolution/grounding subproject.

Renders evolution/sources/*.md (filename order) into one self-contained page,
reusing the Academy renderer (academy/helpers/make_academy_html.py) so the
look, heading slugs, and reader controls match. Sidebar-native layout with the
shared reader theme/layout switchers (reader_controls.py). Output is written
dated and copied to index.html, following the dated == index convention.
Usage:  python3 helpers/make_evolution_html.py   (from the evolution/ directory)
"""
import datetime
import html
import os
import re
import shutil
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # evolution/
ROOT = os.path.dirname(BASE)
sys.path.insert(0, os.path.join(ROOT, "academy", "helpers"))
sys.path.insert(0, ROOT)
import make_academy_html as acad  # noqa: E402  (reuses renderer + CSS)
import reader_controls as rc  # noqa: E402

SOURCES = os.path.join(BASE, "sources")
MODEL = os.environ.get("REPORT_MODEL", "Qwen4 35B A3B")
MODELNAME = os.environ.get("REPORT_MODELNAME", "qwen4-35B-A3B")
DATE = os.environ.get("REPORT_DATE", datetime.date.today().isoformat())


def academy_anchor_map():
    """Map academy source filename -> section id in academy/index.html,
    replicating the Academy generator's heading-slug sequence so cross-links
    jump to the right chapter instead of dead-ending on a raw .md file."""
    src = os.path.join(ROOT, "academy", "sources")
    ids = acad.Ids()
    ids.get("top")
    anchors = {}
    for fn in sorted(f for f in os.listdir(src) if f.endswith(".md")):
        text = open(os.path.join(src, fn), encoding="utf-8").read()
        m = re.search(r"^#\s+(.*?)\s*$", text, re.M)
        title = m.group(1) if m else fn
        anchors[fn] = ids.get(re.sub(r"[*`]", "", title))
    return anchors


def rewrite_links(page, anchors):
    """Chapters are authored relative to evolution/sources/ (../../ = repo
    root). The rendered page lives in evolution/, so ../.. becomes ..; and
    academy source links become in-page-anchor jumps into academy/index.html."""
    page = page.replace('href="../../academy/sources/', 'href="../academy/index.html#')
    for fn, anchor in anchors.items():
        page = page.replace(f'href="../academy/index.html#{fn}"',
                            f'href="../academy/index.html#{anchor}"')
        page = page.replace(f'href="../academy/index.html#{fn}.md"',
                            f'href="../academy/index.html#{anchor}"')
    page = page.replace('href="../../', 'href="../')
    return page


def main():
    files = sorted(f for f in os.listdir(SOURCES) if f.endswith(".md"))
    anchors = academy_anchor_map()
    ids = acad.Ids()
    ids.get("top")
    chapters = []  # (title, hid, body_html)
    for fn in files:
        text = open(os.path.join(SOURCES, fn), encoding="utf-8").read()
        m = re.search(r"^#\s+(.*?)\s*$", text, re.M)
        title = m.group(1) if m else fn
        hid = ids.get(re.sub(r"[*`]", "", title))
        body = acad.render_md(text, SOURCES, len(chapters) + 1, ids)
        chapters.append((title, hid, body))

    nav_items = "".join(
        f'<li><a href="#{hid}">{html.escape(re.sub(r"[*_`]", "", t))}</a></li>'
        for t, hid, _ in chapters)

    sections = "\n".join(f'<section id="{hid}">{body}</section>'
                         for _, hid, body in chapters)

    page = f"""<!DOCTYPE html>
<html lang="en" id="top">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="description" content="Evolution — grounding the disruptive scenarios: what must be true at each stack layer (CPU, GPU, memory, interconnect, applications, ecosystem) for each future path to materialize, and where co-optimization can occur.">
<title>Evolution — how the stack evolves</title>
<style>{acad.CSS}</style>
</head>
<body>
<div id="ai-notice" role="note"><b>⚠ AI-generated — may have errors.</b> Verify important claims against the cited primary sources.</div>
<nav id="outline" aria-label="Evolution chapters">
<div class="nav-title">Evolution</div>
<ol>{nav_items}</ol>
<p class="nav-sub">Grounding layer: preconditions per stack level, co-optimization pairs, falsification watchlist.</p>
</nav>
<header class="book">
<p class="backlink"><a href="../index.html">← Repository index</a></p>
<h1>Evolution — how the stack actually evolves</h1>
<p class="subtitle">The grounding layer: for every future path in <a href="../disruptive/">disruptive</a>,
what must be true at each level of the stack (CPU, GPU, memory, interconnect, applications,
ecosystem) — and where co-optimization across levels can occur.</p>
</header>
<main>
<p class="foundation-note"><strong>Bridge project.</strong> Evolution uses the architectures and
challenges catalogued by every sibling subproject to ground the horizon scan: each chapter states
the preconditions of a path (e.g., optical needs very large transfer volumes, limited shorelines,
multi-datacenter cooperation; pooled memory needs memory prices staying high and large models
dominating) and the co-optimization pairs that unlock it. Basics first: start with the
<a href="../academy/">Academy</a>.</p>
{sections}
</main>
<footer>
<p>Generated by <code>evolution/helpers/make_evolution_html.py</code> from
<code>evolution/sources/*.md</code> (model {html.escape(MODEL)}, {html.escape(DATE)}).
AI-generated companion to the researchagent subprojects — verify important claims against
the linked primary sources.</p>
</footer>
</body>
</html>"""

    page = rewrite_links(page, anchors)
    page = rc.inject(page, "book", acad.LIGHT_BOOK, rc.DARK_BOOK,
                     default_layout="sidebar",
                     layout_css=rc.layout_sidebar_to_tabs(),
                     controls_anchor="<header")
    out = os.path.join(BASE, f"evolution-{MODELNAME}-{DATE}.html")
    page = rc.linkify(page)  # bare URLs in text -> anchors (user report 2026-12-22)
    open(out, "w", encoding="utf-8").write(page)
    shutil.copyfile(out, os.path.join(BASE, "index.html"))
    print(f"wrote {out}: {len(page)//1024} KB, {len(chapters)} chapters, copied to index.html")


if __name__ == "__main__":
    main()