#!/usr/bin/env python3
"""Build academy/sram-vs-dram-figure.html — an interactive figure for the Academy
showing the difference between a 6T SRAM cell and a 1T1C (DRAM) cell.

Left: the 6T SRAM cell — two cross-coupled inverters (PMOS pull-up + NMOS
pull-down each) forming a bistable latch, plus two NMOS access transistors on
the word line. Right: the 1T1C DRAM cell — one NMOS access transistor + one
storage capacitor. Color-coded, labeled (WL/BL/BLB/Q/QB/VDD/GND), theme-aware,
with a comparison table and highlight toggles.

Theme-consistent with the rest of the site: run through reader_controls.inject
with the same "book" family + palette the academy index uses.

Run from the repo root:  python3 academy/helpers/make_sram_dram_figure.py
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, ROOT)
import reader_controls as rc  # noqa: E402

LIGHT_BOOK = {
    "--bg": "#f6f8fc", "--panel": "#ffffff", "--panel2": "#eef2fa",
    "--ink": "#17203a", "--muted": "#4a5a7a", "--accent": "#0b63d6",
    "--accent2": "#0e7a41", "--warn": "#8a6d00", "--bad": "#b3261e",
    "--line": "#d6deef",
}

CSS = """
/* Global border-box reset (as on every other repo page): without it the padded
   <main> uses content-box sizing and overflows a 375px viewport by its padding. */
*,*::before,*::after{box-sizing:border-box}
/* The shared book palette supplies --accent/--muted/--line but not --bad/--accent2/
   --warn; define them here (light + dark) so rail/WL/PMOS/Q labels render. */
:root{--bad:#b3261e;--accent2:#0e7a41;--warn:#8a6d00;}
html[data-theme="dark"]{--bad:#ff7d7d;--accent2:#7ee0a3;--warn:#ffcf6b;}
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;
background:var(--bg);color:var(--ink);line-height:1.55;font-size:16px}
header.book{padding:18px 22px 14px}
header.book h1{margin:0 0 4px;font-size:1.5rem}
header.book .subtitle{font-weight:400;color:var(--muted);font-size:1.05rem}
header.book .meta{margin:4px 0 0;color:var(--muted);font-size:.85rem}
header.book .meta a{color:var(--accent)}
main{max-width:1140px;margin:0 auto;padding:18px 22px 60px}
.lede{color:var(--muted);max-width:82ch}
.cells{display:grid;grid-template-columns:1fr 1fr;gap:18px;margin-top:14px}
@media(max-width:920px){.cells{grid-template-columns:1fr}}
.cellcard{border:1px solid var(--line);border-radius:12px;background:var(--panel);padding:14px 16px}
.cellcard h2{margin:0 0 2px;font-size:1.14rem}
.cellcard .csub{color:var(--muted);font-size:.86rem;margin-bottom:8px}
.cellcard.sram{border-top:4px solid var(--accent)}
.cellcard.dram{border-top:4px solid var(--warn)}
.cellcard .count{display:inline-block;font-size:.72rem;font-weight:700;border:1px solid var(--line);
border-radius:999px;padding:1px 9px;color:var(--muted);margin-left:6px;vertical-align:middle}
svg{width:100%;height:auto;display:block}
.wire{stroke:var(--muted);stroke-width:1.7;fill:none}
.rail{stroke:var(--bad);stroke-width:2.6}
.gndrail{stroke:var(--muted);stroke-width:2.6}
.chan{stroke:var(--ink);stroke-width:2.6}
.gateN{stroke:var(--accent);stroke-width:2.6}
.gateP{stroke:var(--bad);stroke-width:2.6}
.lead{stroke:var(--ink);stroke-width:1.7}
.wlwire{stroke:var(--accent2);stroke-width:3}
.blwire{stroke:#7a5ea8;stroke-width:3}
.fbQ{stroke:var(--accent);stroke-width:2.4;fill:none}
.fbQB{stroke:var(--bad);stroke-width:2.4;fill:none}
.storagefill{fill:var(--warn)}
.lbl{fill:var(--muted);font-size:12px;font-weight:600}
.lblink{fill:var(--ink);font-size:13px;font-weight:700}
.lblWl{fill:var(--accent2);font-size:13px;font-weight:700}
.lblBl{fill:#7a5ea8;font-size:13px;font-weight:700}
.lblQ{fill:var(--warn);font-size:13.5px;font-weight:800}
.nmostxt{fill:var(--accent);font-size:11px;font-weight:700}
.pmostxt{fill:var(--bad);font-size:11px;font-weight:700}
.node{fill:var(--ink)}
.annot{fill:var(--muted);font-size:12px;font-style:italic}
.annotB{fill:var(--warn);font-size:12px;font-weight:700}
.hlbox{fill:none;stroke:var(--warn);stroke-width:2.5;stroke-dasharray:5 4;rx:8}
.lg{display:flex;gap:16px;flex-wrap:wrap;margin:12px 0 0;font-size:.82rem;color:var(--muted)}
.lg span{display:inline-flex;align-items:center;gap:6px}
.sw{width:15px;height:15px;border-radius:3px;display:inline-block;border:1px solid var(--line)}
.toggles{display:flex;gap:8px;flex-wrap:wrap;margin:18px 0 4px}
.toggles button{font:inherit;font-size:.86rem;border:1px solid var(--line);background:var(--panel);
color:var(--ink);border-radius:8px;padding:.42em .95em;cursor:pointer}
.toggles button:hover{border-color:var(--accent)}
.toggles button[aria-pressed="true"]{background:var(--accent);color:var(--bg);font-weight:600}
/* The comparison matrix scrolls horizontally inside .tablewrap at narrow widths;
   min-width keeps columns wide enough that cells stay <=2 lines (checker policy). */
.tablewrap{overflow-x:auto}
table.cmp{border-collapse:collapse;width:100%;min-width:640px;margin-top:14px;font-size:.9rem}
table.cmp th,table.cmp td{border:1px solid var(--line);padding:7px 11px;text-align:left;vertical-align:top}
table.cmp th{background:var(--panel2)}
table.cmp td:first-child{font-weight:700;white-space:nowrap}
table.cmp .sc{color:var(--accent);font-weight:600}
table.cmp .dc{color:var(--warn);font-weight:600}
footer{max-width:1140px;margin:0 auto;padding:0 22px 40px;color:var(--muted);font-size:.8rem}
footer a{color:var(--accent)}
.ai-notice{border:1px solid var(--line);background:var(--panel2);border-radius:8px;padding:8px 12px;font-size:.8rem;color:var(--muted);margin-top:16px}
"""

JS = r"""
(function(){
  function setHL(on){
    document.querySelectorAll('.hl-only').forEach(function(e){ e.style.opacity = on ? '1' : '0'; });
    document.querySelectorAll('.hl-target').forEach(function(e){ e.style.opacity = on ? '1' : ''; });
  }
  var btn = document.getElementById('hlstore');
  if(btn){ btn.addEventListener('click', function(){
    var on = btn.getAttribute('aria-pressed') !== 'true';
    btn.setAttribute('aria-pressed', on ? 'true':'false');
    setHL(on);
  }); }
})();
"""

def esc(s):
    return str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")

def line(x1, y1, x2, y2, cls="wire", dash=None):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    return f'<line class="{cls}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}"{d}/>'

def dot(x, y, r=3.6):
    return f'<circle class="node" cx="{x}" cy="{y}" r="{r}"/>'

def txt(x, y, s, cls="lbl", anchor="start"):
    return f'<text class="{cls}" x="{x}" y="{y}" text-anchor="{anchor}">{esc(s)}</text>'

# upright MOSFET symbol; origin at channel center; gate lead left; D top / S bottom leads (symmetric)
def mosfet(x, y, kind, name, label_side="right"):
    gcls = "gateP" if kind == "p" else "gateN"
    tcls = "pmostxt" if kind == "p" else "nmostxt"
    sym = "PMOS" if kind == "p" else "NMOS"
    bubble = '<circle cx="-30" cy="0" r="3.4" fill="none" class="wire"/>' if kind == "p" else ""
    lx = 10 if label_side == "right" else -10
    anch = "start" if label_side == "right" else "end"
    return (f'<g transform="translate({x},{y})">'
            f'<line class="{gcls}" x1="-8" y1="-17" x2="-8" y2="17"/>'
            f'<line class="chan" x1="0" y1="-17" x2="0" y2="17"/>'
            f'<line class="lead" x1="-8" y1="0" x2="-30" y2="0"/>'
            f'<line class="lead" x1="0" y1="-9" x2="30" y2="-9"/>'
            f'<line class="lead" x1="0" y1="9" x2="30" y2="9"/>'
            f'{bubble}'
            f'<text class="{tcls}" x="{lx}" y="-22" text-anchor="{anch}">{esc(name)}·{sym}</text>'
            f'</g>')

# Horizontal-channel MOSFET, used for the two access transistors. The upright
# mosfet() symbol puts BOTH the drain and source leads on the same side (right),
# which cannot route a bit line on the outside AND a storage node on the inside.
# A horizontal channel puts the two terminals on opposite ends, so BL connects on
# one side and Q/QB on the other with no collinear wire that would read as a short.
def mosfet_h(x, y, kind, name, drain_left=True, dlead=58, slead=58, glead=142):
    gcls = "gateP" if kind == "p" else "gateN"
    tcls = "pmostxt" if kind == "p" else "nmostxt"
    sym = "PMOS" if kind == "p" else "NMOS"
    xL, xR = x - 16, x + 16
    gy = y + 8                      # gate electrode sits just below the channel
    d_end = xL - dlead if drain_left else xR + dlead
    s_end = xR + slead if drain_left else xL - slead
    g_end = gy + glead              # gate lead runs down to the word line
    return (f'<g>'
            f'<line class="{gcls}" x1="{xL}" y1="{gy}" x2="{xR}" y2="{gy}"/>'
            f'<line class="chan" x1="{xL}" y1="{y}" x2="{xR}" y2="{y}"/>'
            f'<line class="lead" x1="{x}" y1="{gy}" x2="{x}" y2="{g_end}"/>'
            f'<line class="lead" x1="{xL}" y1="{y}" x2="{d_end}" y2="{y}"/>'
            f'<line class="lead" x1="{xR}" y1="{y}" x2="{s_end}" y2="{y}"/>'
            f'<text class="{tcls}" x="{x}" y="{y - 22}" text-anchor="middle">{esc(name)}·{sym}</text>'
            f'</g>')

def sram_svg():
    W, H = 520, 510
    p = [f'<svg viewBox="0 0 {W} {H}" role="img" aria-label="6T SRAM cell: two cross-coupled inverters plus two access transistors">']
    vdd, gnd, wl = 60, 452, 390
    lx, rx = 210, 310          # inverter columns (Q left, QB right)
    blx, blbx = 62, 458        # bit-line verticals (outer)
    pu_y, pd_y = 140, 340      # pull-up / pull-down channel centers
    qy = 240                   # storage-node / access-transistor y
    # rails
    p.append(line(50, vdd, 470, vdd, "rail"));  p.append(txt(260, vdd - 10, "VDD", "lblink", "middle"))
    p.append(line(50, gnd, 470, gnd, "gndrail"))
    gx = 260
    p.append(line(gx, gnd, gx, gnd + 7, "wire"))
    p.append(line(gx - 13, gnd + 7, gx + 13, gnd + 7, "wire"))
    p.append(line(gx - 8, gnd + 12, gx + 8, gnd + 12, "wire"))
    p.append(line(gx - 4, gnd + 17, gx + 4, gnd + 17, "wire"))
    p.append(txt(gx + 20, gnd + 14, "GND", "lbl"))
    # word line + bit lines
    p.append(line(50, wl, 470, wl, "wlwire"));  p.append(txt(476, wl + 4, "WL", "lblWl"))
    p.append(line(blx, 95, blx, qy, "blwire"));  p.append(txt(blx, 84, "BL", "lblBl", "middle"))
    p.append(line(blbx, 95, blbx, qy, "blwire")); p.append(txt(blbx, 84, "BLB", "lblBl", "middle"))
    # four inverter transistors (upright): PU top lead->VDD, PD bottom lead->GND
    p.append(mosfet(lx, pu_y, "p", "PU1"))
    p.append(mosfet(lx, pd_y, "n", "PD1"))
    p.append(mosfet(rx, pu_y, "p", "PU2"))
    p.append(mosfet(rx, pd_y, "n", "PD2"))
    for cx in (lx, rx):
        p.append(line(cx, pu_y - 9, cx, vdd, "wire"))     # PU source(top) -> VDD
        p.append(line(cx, pd_y + 9, cx, gnd, "wire"))     # PD source(bottom) -> GND
    # storage nodes Q / QB: PU drain + PD drain + access source meet here
    p.append(line(lx, pu_y + 9, lx, qy, "wire"))
    p.append(line(lx, pd_y - 9, lx, qy, "wire"))
    p.append(line(rx, pu_y + 9, rx, qy, "wire"))
    p.append(line(rx, pd_y - 9, rx, qy, "wire"))
    p.append(dot(lx, qy)); p.append(dot(rx, qy))
    # access transistors (horizontal channel): drain->BL/BLB, source->Q/QB, gate->WL
    p.append(mosfet_h(136, qy, "n", "PG1", drain_left=True))
    p.append(mosfet_h(384, qy, "n", "PG2", drain_left=False))
    p.append(dot(blx, qy)); p.append(dot(blbx, qy))       # BL/BLB meet the drains
    p.append(dot(136, wl)); p.append(dot(384, wl))         # gate leads meet WL
    p.append(txt(lx - 12, qy + 4, "Q", "lblQ", "end"))
    p.append(txt(rx + 12, qy + 4, "Q\u0304", "lblQ"))
    # inverter input gate buses (tie each inverter's PU+PD gates), then cross-couple
    a1 = lx - 30   # 180: left inverter gates carry QB
    a2 = rx - 30   # 280: right inverter gates carry Q
    p.append(line(a1, pu_y, a1, pd_y, "fbQB"))
    p.append(line(a2, pu_y, a2, pd_y, "fbQ"))
    # The PMOS gate bubbles (from mosfet(), at x-30) already mark the pull-up gate
    # terminals at (a1,pu_y)/(a2,pu_y); adding connection dots there would stack a
    # filled circle on the outline bubble (checker: overlapping circles). Only the
    # NMOS pull-down gates get a dot.
    p.append(dot(a1, pd_y))
    p.append(dot(a2, pd_y))
    # cross-coupled feedback at two distinct heights: Q->right inverter (A2), QB->left (A1).
    # The QB->A1 net necessarily crosses the Q column and the A2 bus (crossings, no dots).
    fb_q_y, fb_qb_y = 222, 258
    p.append(f'<path class="fbQ" d="M {lx} {fb_q_y} H {a2}"/>')
    p.append(f'<path class="fbQB" d="M {rx} {fb_qb_y} H {a1}"/>')
    p.append(dot(lx, fb_q_y)); p.append(dot(rx, fb_qb_y))
    p.append(dot(a2, fb_q_y)); p.append(dot(a1, fb_qb_y))
    p.append('</svg>')
    return "".join(p)

def dram_svg():
    W, H = 300, 470
    p = [f'<svg viewBox="0 0 {W} {H}" role="img" aria-label="1T1C DRAM cell: one access transistor plus one storage capacitor">']
    wl = 150
    p.append(line(40, wl, 260, wl, "wlwire")); p.append(txt(266, wl + 4, "WL", "lblWl"))
    p.append(dot(142, wl))  # WL ties to the access transistor gate
    # bit line (vertical) into the access transistor drain (top lead)
    p.append(line(150, 40, 150, wl - 9, "blwire")); p.append(txt(150, 30, "BL (bit line)", "lblBl", "middle"))
    p.append(dot(150, wl - 9))  # BL meets the drain
    # access transistor (NMOS), upright, centered on the WL
    p.append(mosfet(150, wl, "n", "T1 access", label_side="right"))
    # source (bottom lead) down to the storage node, then capacitor to GND
    sx = 150
    p.append(line(sx, wl + 9, sx, wl + 60, "wire"))          # source lead down to storage node
    p.append(dot(sx, wl + 60))
    p.append(txt(sx + 14, wl + 64, "storage node", "lblQ"))
    # capacitor: two parallel plates from storage node to GND
    cy = wl + 90
    p.append(line(sx, wl + 60, sx, cy - 14, "wire"))
    p.append(line(sx - 26, cy - 14, sx + 26, cy - 14, "storagefill"))   # top plate
    p.append(line(sx - 26, cy + 6, sx + 26, cy + 6, "storagefill"))     # bottom plate
    p.append(line(sx, cy + 6, sx, cy + 40, "wire"))
    # GND
    p.append(line(sx - 16, cy + 40, sx + 16, cy + 40, "gndrail"))
    p.append(line(sx - 10, cy + 45, sx + 10, cy + 45, "gndrail"))
    p.append(line(sx - 5, cy + 50, sx + 5, cy + 50, "gndrail"))
    p.append(txt(sx + 22, cy + 46, "GND", "lbl"))
    p.append(txt(sx - 34, cy - 4, "C", "lblQ", "end"))
    p.append('</svg>')
    return "".join(p)

PAGE = """<!DOCTYPE html>
<html lang="en" id="top">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="description" content="Interactive figure: the difference between a 6T SRAM cell and a 1T1C DRAM cell — transistor-level schematics, storage mechanism, refresh, density, and use.">
<title>6T SRAM vs 1T1C DRAM — interactive figure · Academy</title>
<style>""" + CSS + """</style>
</head>
<body>
<header class="book">
<h1>6T SRAM vs 1T1C DRAM <span class="subtitle">— how a bit is stored</span></h1>
<p class="meta">Two ways to keep one volatile bit in silicon. The <b>6T SRAM cell</b>
(a <a href="index.html">Academy</a> memory cell) uses six transistors forming a
<b>bistable latch</b>; the <b>1T1C DRAM cell</b> uses one transistor and one
<b>capacitor</b> storing charge. Click a highlight below, then compare.</p>
</header>
<main>
<p class="lede">Both cells are <b>volatile</b> (they forget when power is removed), but they
store the bit differently and that one difference propagates everywhere: <b>SRAM</b> holds its
bit in a positive-feedback latch that never needs refreshing, so it is fast and used for
<b>caches and register files</b>; <b>DRAM</b> holds the bit as charge on a capacitor that leaks,
so it must be <b>refreshed</b> periodically, but the cell is far smaller, so DRAM wins on
<b>capacity and cost per bit</b> (main memory, HBM).</p>
<div class="toggles">
<button type="button" id="hlstore" aria-pressed="false">Highlight the storage element</button>
</div>
<div class="cells">
<div class="cellcard sram">
<h2>6T SRAM cell <span class="count">6 transistors / bit</span></h2>
<div class="csub">Two cross-coupled inverters (PU1/PD1, PU2/PD2) form a latch: Q feeds the
right inverter's gates, Q&#772; feeds the left inverter's — positive feedback holds the bit.
Two access transistors (PG1/PG2, gates on the word line) connect the latch to the bit lines
only when WL is high. <b>No refresh.</b></div>
<!--SRAM-->
</div>
<div class="cellcard dram">
<h2>1T1C DRAM cell <span class="count">1 transistor + 1 capacitor / bit</span></h2>
<div class="csub">One access transistor (gate on the word line) connects the storage capacitor
to the bit line. The bit is the <b>charge on the capacitor</b> (charged&#8776;1, empty&#8776;0).
The capacitor <b>leaks</b>, so every row must be <b>refreshed</b> periodically (read-and-restore,
because reading a DRAM cell destroys its charge). Much smaller than 6T &#8594; higher density.</div>
<!--DRAM-->
</div>
</div>
<div class="lg">
<span><span class="sw" style="background:var(--bad)"></span>PMOS (pull-up)</span>
<span><span class="sw" style="background:var(--accent)"></span>NMOS (pull-down / access)</span>
<span><span class="sw" style="background:var(--accent2)"></span>word line (WL)</span>
<span><span class="sw" style="background:#7a5ea8"></span>bit line (BL/BL&#772;)</span>
<span><span class="sw" style="background:var(--warn)"></span>stored bit (Q/Q&#772;, capacitor)</span>
</div>
<h2 style="margin-top:22px;font-size:1.05rem">Why the cell choice matters</h2>
<div class="tablewrap">
<table class="cmp">
<tr><th></th><th class="sc">6T SRAM</th><th class="dc">1T1C DRAM</th></tr>
<tr><td>Transistors / bit</td><td class="sc">6 (2 inverters = 4T, + 2 access)</td><td class="dc">1 access + 1 capacitor</td></tr>
<tr><td>Stored as</td><td class="sc">Bistable latch (positive feedback)</td><td class="dc">Charge on a capacitor</td></tr>
<tr><td>Refresh</td><td class="sc">None while powered</td><td class="dc">Required (~every 32&ndash;64 ms; destructive read)</td></tr>
<tr><td>Cell area</td><td class="sc">Large (~100&ndash;150 F&sup2; typical)</td><td class="dc">Small (~6&ndash;8 F&sup2; typical) &#8594; much higher density</td></tr>
<tr><td>Speed</td><td class="sc">Fast (single-digit-ns access; cache speed)</td><td class="dc">Slower (precharge, sense amp, refresh overhead)</td></tr>
<tr><td>Used for</td><td class="sc">Register file, L1/L2/L3 cache, on-die SRAM</td><td class="dc">Main memory (DDR DIMMs), HBM stacks, graphics memory</td></tr>
<tr><td>Volatile?</td><td class="sc">Yes</td><td class="dc">Yes</td></tr>
</table>
</div>
<p class="annot" style="margin-top:10px">F&sup2; = square of the minimum feature size; area figures are
typical order-of-magnitude values, not process-specific. The same latch-vs-capacitor choice recurs
at every level of the memory hierarchy (register file &rarr; cache &rarr; main memory), which is why the
Academy keeps meeting it.</p>
<div class="ai-notice"><b>&#9888; AI-generated — may have errors.</b> Verify important claims against
the primary sources. Part of the <a href="index.html">Academy</a>; see
<a href="../index.html">researchagent root</a>.</div>
</main>
<footer>
<p>Generated by <code>academy/helpers/make_sram_dram_figure.py</code>.
Theme + layout follow the shared reader controls (<code>ra-theme</code>/<code>ra-layout</code>).</p>
</footer>
<script>""" + JS + """</script>
</body>
</html>
"""

def build():
    page = PAGE.replace("<!--SRAM-->", sram_svg()).replace("<!--DRAM-->", dram_svg())
    page = rc.inject(page, "book", LIGHT_BOOK, rc.DARK_BOOK,
                     default_layout="sidebar",
                     controls_anchor="<header class=\"book\">")
    out = os.path.join(ROOT, "academy", "sram-vs-dram-figure.html")
    with open(out, "w", encoding="utf-8") as f:
        f.write(page)
    print(f"wrote {os.path.relpath(out, ROOT)}: {len(page)} bytes")

if __name__ == "__main__":
    build()
