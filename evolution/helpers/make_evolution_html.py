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
import json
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
import pagegen as pg  # noqa: E402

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


# ---------------------------------------------------------------- insight diagram
# (host directive: an interactive diagram summarizing the evolution insights).
# Mines the per-layer bold-bullet insights from sources 02-06 (each chapter's
# "What today ... constrain" / "Preconditions" / "Co-optimization" bullets),
# renders a stacked-layer diagram of clickable insight nodes with type filter
# chips and a shared fixed detail bar. Server-rendered so the dated copy never
# diverges from index.html.

LAYER_OF = {  # source filename prefix -> stack layer
    "02": "Compute", "03": "Memory", "04": "Interconnect",
    "05": "Apps & agents", "06": "Ecosystem",
}
STACK_ORDER = ["Ecosystem", "Apps & agents", "Interconnect", "Memory", "Compute"]
TYPE_META = {  # type -> (label, css class)
    "constraint": ("Constrains today", "t-con"),
    "precondition": ("Precondition", "t-pre"),
    "co-opt": ("Co-optimization", "t-co"),
}


def _classify(heading):
    h = heading.lower()
    if "constrain" in h:
        return "constraint"
    if "precondition" in h:
        return "precondition"
    if "co-optim" in h or "coopt" in h:
        return "co-opt"
    return None


def mine_insights(text, layer):
    """Pull (layer, type, title, first-sentence) from a chapter's bold bullets,
    tagging each with the ## section it lives under."""
    out, cur = [], None
    for line in text.splitlines():
        m = re.match(r"^##\s+(.*)$", line)
        if m:
            cur = _classify(m.group(1))
            continue
        m = re.match(r"^-\s+\*\*([^*]+)\*\*\s*(.*)$", line)
        if m and cur:
            title = m.group(1).strip().rstrip(".").strip()
            rest = m.group(2).strip()
            desc = re.split(r"(?<=\.)\s+", rest)[0] if rest else ""
            out.append((layer, cur, title, desc))
    return out


DIAGRAM_CSS = """
/* Table 7.1 status chips (V verified / A announced / S speculative) */
.st{display:inline-block;min-width:1.55em;text-align:center;font-size:.72rem;font-weight:700;
  padding:.05em .45em;border-radius:5px;margin-left:.4em;vertical-align:middle;line-height:1.45;
  background:color-mix(in srgb,currentColor 15%,transparent)}
.st-v{color:#0e7a41}.st-a{color:#8a6d00}.st-s{color:#7a5ea8}
.st-a.s-partial{color:#8a6d00}
.st-na{background:none;color:#9aa7bf;font-weight:400;margin-left:0;min-width:0}

#evolution-insights .evo-filters{display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin:10px 0}
#evolution-insights .evo-fchip{font:inherit;font-size:.8rem;border:1px solid var(--line);
  border-radius:999px;padding:.2em .8em;cursor:pointer;background:var(--panel);color:var(--ink)}
#evolution-insights .evo-fchip[aria-pressed="false"]{opacity:.45}
#evolution-insights .evo-band{display:flex;gap:10px;align-items:flex-start;border:1px solid
  var(--line);border-left-width:4px;border-radius:10px;padding:8px 10px;margin:8px 0;background:var(--panel)}
#evolution-insights .evo-band[data-layer="Compute"]{border-left-color:var(--bad)}
#evolution-insights .evo-band[data-layer="Memory"]{border-left-color:var(--warn)}
#evolution-insights .evo-band[data-layer="Interconnect"]{border-left-color:#7a5ea8}
#evolution-insights .evo-band[data-layer="Apps & agents"]{border-left-color:var(--accent2)}
#evolution-insights .evo-band[data-layer="Ecosystem"]{border-left-color:var(--accent)}
#evolution-insights .evo-layer{flex:0 0 128px;font-weight:700;font-size:.9rem}
#evolution-insights .evo-nodes{display:flex;gap:6px;flex-wrap:wrap}
#evolution-insights .evo-node{font:inherit;font-size:.78rem;border:1px solid var(--line);
  border-radius:999px;padding:.2em .75em;cursor:pointer;background:var(--panel2);color:var(--ink)}
#evolution-insights .evo-node.t-con{border-color:var(--bad)}
#evolution-insights .evo-node.t-pre{border-color:var(--accent)}
#evolution-insights .evo-node.t-co{border-color:var(--accent2)}
#evolution-insights .evo-node[hidden]{display:none}
#evo-detail-bar{position:fixed;left:0;right:0;bottom:0;z-index:1200;background:var(--panel);
  border-top:1px solid var(--line);padding:8px 16px;max-height:38vh;overflow:auto;box-shadow:0 -2px 8px rgba(0,0,0,.15)}
#evo-detail-bar[hidden]{display:none}
#evo-detail-bar h3{margin:0 1.6rem 0 0;font-size:.95rem;display:inline}
#evo-detail-bar-close{position:absolute;top:.35rem;right:.5rem}
#evo-detail-bar p{margin:.3rem 0;font-size:.85rem}
"""

DIAGRAM_JS = r"""
(function(){
  var D = __EVO_INSIGHTS__;
  var M = Object.create(null);
  D.forEach(function(d){ M[d.i] = d; });
  var bar = document.getElementById('evo-detail-bar');
  var bT = document.getElementById('evo-detail-bar-title');
  var bB = document.getElementById('evo-detail-bar-body');
  function show(i){
    var d = M[i]; if(!d || !bar) return;
    if(bT) bT.textContent = d.title;
    if(bB) bB.innerHTML = '<p><strong>Layer:</strong> ' + d.layer +
      ' &middot; <strong>Type:</strong> ' + d.typeLabel + '</p>' +
      (d.desc ? '<p>' + d.desc + '</p>' : '') +
      '<p><a href="#' + d.hid + '">open chapter &rarr;</a></p>';
    bar.hidden = false;
  }
  var nodes = Array.prototype.slice.call(document.querySelectorAll('#evolution-insights .evo-node'));
  nodes.forEach(function(n){ n.addEventListener('click', function(){ show(+n.getAttribute('data-i')); }); });
  var fchips = Array.prototype.slice.call(document.querySelectorAll('#evolution-insights .evo-fchip'));
  fchips.forEach(function(c){
    c.addEventListener('click', function(){
      var on = c.getAttribute('aria-pressed') !== 'true';
      c.setAttribute('aria-pressed', String(on));
      var t = c.getAttribute('data-type');
      nodes.forEach(function(n){
        if(n.getAttribute('data-type') !== t) return;
        var anyOn = fchips.some(function(o){
          return o.getAttribute('data-type') === t && o.getAttribute('aria-pressed') === 'true'; });
        n.hidden = !anyOn;
      });
    });
  });
  var close = document.getElementById('evo-detail-bar-close');
  if(close) close.addEventListener('click', function(){ if(bar) bar.hidden = true; });
})();
"""


def build_diagram(insights, layer_hid):
    """insights: list of (layer, type, title, desc); layer_hid: layer->chapter id."""
    payload = []
    bands = []
    for layer in STACK_ORDER:
        items = [(i, ins) for i, ins in enumerate(insights) if ins[0] == layer]
        if not items:
            continue
        nodes = []
        for i, (_layer, typ, title, desc) in items:
            cls = TYPE_META[typ][1]
            nodes.append(
                f'<button type="button" class="evo-node {cls}" data-i="{i}" '
                f'data-type="{typ}" data-layer="{html.escape(layer)}" '
                f'title="{html.escape(TYPE_META[typ][0])}">{html.escape(title)}</button>')
        bands.append(
            f'<div class="evo-band" data-layer="{html.escape(layer)}">'
            f'<div class="evo-layer">{html.escape(layer)}</div>'
            f'<div class="evo-nodes">{"".join(nodes)}</div></div>')
        for i, (_layer, typ, title, desc) in items:
            payload.append(dict(i=i, layer=layer, type=typ,
                                typeLabel=TYPE_META[typ][0], title=title, desc=desc,
                                hid=layer_hid.get(layer, "")))
    fchips = "".join(
        f'<button type="button" class="evo-fchip" data-type="{t}" aria-pressed="true">'
        f'{html.escape(lbl)}</button>' for t, (lbl, _c) in TYPE_META.items())
    section = (
        '<section id="evolution-insights">\n<h2>Stack insight diagram</h2>\n'
        '<p class="figure-label">Interactive summary of the evolution insights: one band per '
        'stack layer (foundation at the bottom), one clickable node per insight. Node colour = '
        'insight type; the chips filter by type; clicking a node opens the detail bar with the '
        'layer, type, first sentence and a jump to the source chapter. Mined from the chapter '
        'bullets, not hand-copied.</p>\n'
        f'<div class="evo-filters" role="group" aria-label="Insight type filter">{fchips}</div>\n'
        f'<div class="evo-stack">{"".join(bands)}</div>\n'
        '</section>\n')
    js = DIAGRAM_JS.replace("__EVO_INSIGHTS__", json.dumps(payload, separators=(",", ":")))
    return section, DIAGRAM_CSS, js


def main():
    files = sorted(f for f in os.listdir(SOURCES) if f.endswith(".md"))
    anchors = academy_anchor_map()
    ids = acad.Ids()
    ids.get("top")
    chapters = []  # (title, hid, body_html)
    insights = []
    layer_hid = {}
    for fn in files:
        text = open(os.path.join(SOURCES, fn), encoding="utf-8").read()
        m = re.search(r"^#\s+(.*?)\s*$", text, re.M)
        title = m.group(1) if m else fn
        hid = ids.get(re.sub(r"[*`]", "", title))
        body = acad.render_md(text, SOURCES, len(chapters) + 1, ids)
        chapters.append((title, hid, body))
        layer = LAYER_OF.get(fn[:2])
        if layer:
            insights.extend(mine_insights(text, layer))
            layer_hid[layer] = hid

    def _nav_title(t):
        # uniform sidebar chapter numbering (directive 2026-12-31): "N. Title"
        t = re.sub(r"[*_`]", "", t)
        m = re.match(r"^(?:Chapter|Ch)\s+(\d+[a-z]?)\s*[—–-]\s+(.*)$", t)
        if m:
            return f"{m.group(1)}. {m.group(2)}"
        return t

    nav_items = "".join(
        f'<li><a href="#{hid}">{html.escape(_nav_title(t))}</a></li>'
        for t, hid, _ in chapters)

    sections = "\n".join(f'<section id="{hid}">{body}</section>'
                         for _, hid, body in chapters)

    diagram_section, diagram_css, diagram_js = build_diagram(insights, layer_hid)

    page = f"""<!DOCTYPE html>
<html lang="en" id="top">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="description" content="Evolution — grounding the disruptive scenarios: what must be true at each stack layer (CPU, GPU, memory, interconnect, applications, ecosystem) for each future path to materialize, and where co-optimization can occur.">
<title>Evolution — how the stack evolves</title>
<style>{acad.CSS}{diagram_css}</style>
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
<p class="subtitle">The grounding layer: for every future path in <a href="../disruptive/index.html">disruptive</a>,
what must be true at each level of the stack (CPU, GPU, memory, interconnect, applications,
ecosystem) — and where co-optimization across levels can occur.</p>
</header>
<main>
{diagram_section}
<p class="foundation-note"><strong>Bridge project.</strong> Evolution uses the architectures and
challenges catalogued by every sibling subproject to ground the horizon scan: each chapter states
the preconditions of a path (e.g., optical needs very large transfer volumes, limited shorelines,
multi-datacenter cooperation; pooled memory needs memory prices staying high and large models
dominating) and the co-optimization pairs that unlock it. Basics first: start with the
<a href="../academy/index.html">Academy</a>.</p>
{sections}
</main>
<footer>
<p>Generated by <code>evolution/helpers/make_evolution_html.py</code> from
<code>evolution/sources/*.md</code> (model {html.escape(MODEL)}, {html.escape(DATE)}).
AI-generated companion to the researchagent subprojects — verify important claims against
the linked primary sources.</p>
</footer>
<div id="evo-detail-bar" role="region" aria-label="Insight detail bar" aria-live="polite" hidden>
<h3 id="evo-detail-bar-title"></h3><button id="evo-detail-bar-close" type="button" aria-label="Close detail bar">✕</button>
<div id="evo-detail-bar-body"></div></div>
<script>{diagram_js}</script>
</body>
</html>"""

    page = rewrite_links(page, anchors)
    page = rc.inject(page, "book", acad.LIGHT_BOOK, rc.DARK_BOOK,
                     default_layout="sidebar",
                     layout_css=rc.layout_sidebar_to_tabs(),
                     controls_anchor="<header")
    out = os.path.join(BASE, f"evolution-{MODELNAME}-{DATE}.html")
    page = rc.linkify(page)  # bare URLs in text -> anchors (user report 2026-12-22)
    # md table cells are HTML-escaped; restore the Table 7.1 status chips
    # (<span class="st ...">) that the cell escaper turned into literal text
    page = re.sub(r'&lt;span class=&quot;st st-([vas]|na)&quot;&gt;(.*?)&lt;/span&gt;',
                  r'<span class="st st-\1">\2</span>', page)
    page = pg.linkify_visible(page)
    open(out, "w", encoding="utf-8").write(page)
    shutil.copyfile(out, os.path.join(BASE, "index.html"))
    print(f"wrote {out}: {len(page)//1024} KB, {len(chapters)} chapters, copied to index.html")


if __name__ == "__main__":
    main()