#!/usr/bin/env python3
"""Build academy/anatomy-of-an-agent-figure.html — an interactive figure for the
Academy Ch. 0 "Anatomy of an agent": the five-level stack (agent loop -> LLM ->
software -> hardware -> silicon) as a clickable diagram with a detail panel, an
animated agent loop (perceive/plan/act/verify/repeat), and a "follow a token down
/ follow a weight up" cross-layer walkthrough.

Theme-consistent with the rest of the site: the page is run through
reader_controls.inject with the same "book" family + palette the academy index
uses (LIGHT_BOOK below mirrors make_academy_html.LIGHT_BOOK; dark = rc.DARK_BOOK),
so the Light/Dark/Auto switcher and ra-theme/ra-layout keys carry across pages.

Run from the repo root:  python3 academy/helpers/make_anatomy_figure.py
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, ROOT)
import reader_controls as rc  # noqa: E402

# Mirror of make_academy_html.LIGHT_BOOK (book family) so the figure matches.
LIGHT_BOOK = {
    "--bg": "#f6f8fc", "--panel": "#ffffff", "--panel2": "#eef2fa",
    "--ink": "#17203a", "--muted": "#4a5a7a", "--accent": "#0b63d6",
    "--accent2": "#0e7a41", "--warn": "#8a6d00", "--bad": "#b3261e",
    "--line": "#d6deef",
}

# --------------------------------------------------------------------------
# Figure-specific CSS. Uses the book-family palette variables (--bg/--ink/
# --muted/--line/--accent/--panel/--panel2/--accent2) so it themes for free.
# --------------------------------------------------------------------------
CSS = """
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;
background:var(--bg);color:var(--ink);line-height:1.55;font-size:16px}
header.book{padding:18px 22px 14px}
header.book h1{margin:0 0 4px;font-size:1.5rem}
header.book .subtitle{font-weight:400;color:var(--muted);font-size:1.05rem}
header.book .meta{margin:4px 0 0;color:var(--muted);font-size:.85rem}
header.book .meta a{color:#dfe9ff}
header.book .subtitle a{color:#dfe9ff}
main{max-width:1080px;margin:0 auto;padding:18px 22px 60px}
.lede{color:var(--muted);max-width:70ch}
.figwrap{display:grid;grid-template-columns:minmax(300px,5fr) minmax(300px,4fr);gap:18px;align-items:start;margin-top:14px}
@media(max-width:820px){.figwrap{grid-template-columns:1fr}}
/* the stack of five layer bands */
.stack{display:flex;flex-direction:column;gap:8px}
.layer{border:1px solid var(--line);border-left:6px solid var(--line);border-radius:10px;
background:var(--panel);padding:12px 14px;cursor:pointer;transition:border-color .15s,transform .1s,box-shadow .15s;position:relative}
.layer:hover{border-color:var(--accent);transform:translateX(3px)}
.layer:focus-visible{outline:2px solid var(--accent);outline-offset:2px}
.layer.active{border-left-color:var(--accent);box-shadow:0 0 0 2px var(--accent) inset;background:var(--panel2)}
.layer .lname{font-weight:700;font-size:1.02rem}
.layer .lsub{color:var(--muted);font-size:.85rem}
.layer .lidx{position:absolute;right:12px;top:10px;font-size:.72rem;color:var(--muted);
border:1px solid var(--line);border-radius:999px;padding:1px 8px}
.layer.depth-0{border-left-color:var(--accent)}
.layer.depth-1{border-left-color:#7a5ea8}
.layer.depth-2{border-left-color:#0e7a41}
.layer.depth-3{border-left-color:#b3261e}
.layer.depth-4{border-left-color:#8a6d00}
/* detail panel */
.panel{border:1px solid var(--line);border-radius:10px;background:var(--panel);padding:16px 18px;position:sticky;top:12px}
.panel h2{margin:0 0 2px;font-size:1.15rem}
.panel .psub{color:var(--muted);font-size:.85rem;margin-bottom:10px}
.panel .pblock{margin:10px 0}
.panel .plabel{font-size:.7rem;text-transform:uppercase;letter-spacing:.06em;color:var(--muted);font-weight:700;margin-bottom:2px}
.panel .ptext{font-size:.92rem}
.panel .pchips{margin-top:10px}
.panel .pchip{display:inline-block;font-size:.72rem;border:1px solid var(--line);border-radius:999px;padding:1px 9px;margin:2px 4px 0 0;color:var(--muted);background:var(--bg)}
.panel .placeholder{color:var(--muted);font-style:italic}
/* walkthrough controls */
.walk{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin:16px 0 6px}
.walk button{font:inherit;font-size:.85rem;border:1px solid var(--line);background:var(--panel);
color:var(--ink);border-radius:8px;padding:.4em .9em;cursor:pointer}
.walk button:hover{border-color:var(--accent)}
.walk button[aria-pressed="true"]{background:var(--accent);color:var(--bg);font-weight:600}
.walk .wcaption{flex:1 1 100%;color:var(--muted);font-size:.88rem;min-height:1.4em;margin-top:4px}
.walk .wstep{color:var(--accent);font-weight:700}
/* agent loop diagram */
.loopwrap{margin-top:26px}
.loopwrap h2{font-size:1.05rem;margin:0 0 8px}
.loop{display:flex;align-items:center;gap:6px;flex-wrap:wrap}
.loop .node{border:1px solid var(--line);background:var(--panel);border-radius:999px;
padding:.45em 1em;font-size:.88rem;font-weight:600;cursor:pointer;transition:all .15s}
.loop .node:hover{border-color:var(--accent)}
.loop .node.lit{background:var(--accent);color:var(--bg);border-color:var(--accent)}
.loop .arrow{color:var(--muted);font-size:1.1rem}
.loop .repeat{color:var(--muted);font-size:.8rem;margin-left:6px}
footer{max-width:1080px;margin:0 auto;padding:0 22px 40px;color:var(--muted);font-size:.8rem}
footer a{color:var(--accent)}
.ai-notice{border:1px solid var(--line);background:var(--panel2);border-radius:8px;padding:8px 12px;font-size:.8rem;color:var(--muted);margin-top:14px}
"""

# --------------------------------------------------------------------------
# Figure JavaScript. Layer data + interactions. Plain string (no Python format).
# --------------------------------------------------------------------------
JS = r"""
(function(){
  var LAYERS = [
    {name:"Agent layer", sub:"the loop", depth:0,
     role:"An agent is a loop, not a model: perceive -> plan -> act -> verify -> repeat. The loop reads a context window (its working memory), calls tools, observes results, and decides the next step. Everything distinctive about an agent is software around the model.",
     example:"A coding agent fixing a bug: read files (perceive), propose a patch (plan), run tests (act/verify), read failures (perceive again). The loop terminates on a verification signal, not on a feeling.",
     term:"agent scaffold (harness) = the code that owns the loop, the tool schemas, the context budget, and the stop conditions.",
     insight:"The agent's context window is a memory-hierarchy problem: working memory = the LLM's KV cache; eviction/summarization = a cache-replacement policy; tool outputs = DMA into that cache.",
     chips:["Ch 1","Ch 5","Ch 9"]},
    {name:"LLM layer", sub:"tokens, attention, context", depth:1,
     role:"The LLM turns a token sequence into a next-token distribution. Attention is a weighted gather over prior tokens' key/value vectors; the KV cache stores those vectors so decoding does not recompute them.",
     example:"prefill (process the prompt in one parallel pass) vs decode (one token at a time) - the same matrix-multiply shapes, two different bottlenecks (compute vs memory bandwidth).",
     term:"context = memory; prompt engineering is memory management.",
     insight:"Attention's quadratic gather is exactly the all-to-all / allgather communication pattern when it spans devices (tensor parallelism, MoE dispatch). A layer's communication pattern equals its parallelism pattern.",
     chips:["Ch 2","Ch 5","Ch 9"]},
    {name:"Software layer", sub:"kernels, serving, verification", depth:2,
     role:"Below the model is the software that makes tokens cheap: fused kernels (GEMM, attention, normalization), serving stacks (continuous batching, paged KV), compilers/DSLs (Triton-class), and formal verification of the tensor programs.",
     example:"flash-attention fuses softmax(QK^T)V so the score matrix never lands in HBM - a software decision that changes a hardware bottleneck.",
     term:"kernel family = one mathematical shape (GEMM, matvec, reduction) with per-backend implementations.",
     insight:"Every software abstraction here is a cache hierarchy in disguise (register file -> SRAM -> HBM -> DRAM -> disk), and the same hierarchy appears again in silicon.",
     chips:["Ch 6","Kernel Academy","hwaccel"]},
    {name:"Hardware layer", sub:"GPUs, memory, interconnect", depth:3,
     role:"Hardware executes the kernels: SMs with tensor cores, SRAM hierarchies (register file, shared/L2), HBM for capacity, NVLink/PCIe/InfiniBand for scale-up/scale-out, NICs and collectives engines for communication.",
     example:"an all-reduce over 8 GPUs is a ring of point-to-point links doing reduce-scatter + all-gather - communication volume per GPU is ~2(N-1)/N of the payload.",
     term:"fabric = the interconnect topology (ring, mesh, rail-optimized) that collectives run on.",
     insight:"Coherence and ordering semantics (what a \"write\" means across devices) are the same question at three levels: CPU cache coherence, one-sided RDMA put/get, and silicon memory ordering models.",
     chips:["Ch 9","hwaccel"]},
    {name:"Silicon layer", sub:"transistors to systolic arrays", depth:4,
     role:"At the bottom, silicon: transistors as switches, SRAM cells as cache, systolic arrays as matrix engines, HBM stacks as capacity, packaging/chiplets as the unit of scaling. Silicon sets the physical budget every layer above spends against.",
     example:"a systolic array holds activations streaming across an array of multiply-accumulate units so weights stay resident in local SRAM - silicon choosing to move data instead of instructions.",
     term:"roofline = compute bound vs memory bound; the same diagram explains a kernel, a GPU, and a whole datacenter tier.",
     insight:"The agent loop's \"verify\" step is the software mirror of silicon's error-correcting codes and RAS: redundancy and checks at every level, because every level fails.",
     chips:["Ch 1","Ch 6","aihw"]}
  ];

  var TOKEN_STEPS = [
    "The agent loop writes a prompt (context budget).",
    "The LLM layer prefill-parallelizes it into attention over KV cache.",
    "The software layer fuses that into kernels and batches it.",
    "The hardware layer schedules it across SMs and links.",
    "The silicon layer executes it as multiply-accumulates in SRAM/HBM."
  ];
  var WEIGHT_STEPS = [
    "A weight byte lives in HBM (silicon).",
    "It is moved across SMs and links (hardware).",
    "It is paged by the serving stack (software).",
    "It is gathered by attention (LLM).",
    "It becomes a tool call the agent verifies (agent)."
  ];

  var stackEl = document.getElementById("stack");
  var panelEl = document.getElementById("panel");
  var captionEl = document.getElementById("wcaption");
  var active = -1;
  var walkTimer = null;

  function esc(s){return s.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");}

  function buildStack(){
    LAYERS.forEach(function(L, idx){
      var d = document.createElement("div");
      d.className = "layer depth-" + L.depth;
      d.setAttribute("role","button");
      d.setAttribute("tabindex","0");
      d.setAttribute("aria-pressed","false");
      d.dataset.idx = idx;
      d.innerHTML = '<span class="lidx">level ' + (idx+1) + ' of 5</span>' +
        '<div class="lname">' + esc(L.name) + '</div>' +
        '<div class="lsub">' + esc(L.sub) + '</div>';
      d.addEventListener("click", function(){ select(idx); });
      d.addEventListener("keydown", function(e){ if(e.key==="Enter"||e.key===" "){e.preventDefault();select(idx);} });
      stackEl.appendChild(d);
    });
  }

  function select(idx){
    active = idx;
    var kids = stackEl.children;
    for (var i=0;i<kids.length;i++){
      var on = (i===idx);
      kids[i].classList.toggle("active", on);
      kids[i].setAttribute("aria-pressed", on ? "true":"false");
    }
    renderPanel(idx);
  }

  function renderPanel(idx){
    if (idx < 0){
      panelEl.innerHTML = '<p class="placeholder">Select a level (click a band, or run a walkthrough below) to see its role, worked example, anatomy term, and cross-layer insight.</p>';
      return;
    }
    var L = LAYERS[idx];
    var chips = L.chips.map(function(c){return '<span class="pchip">'+esc(c)+'</span>';}).join("");
    panelEl.innerHTML =
      '<h2>' + esc(L.name) + '</h2>' +
      '<div class="psub">' + esc(L.sub) + ' &middot; level ' + (idx+1) + ' of 5</div>' +
      '<div class="pblock"><div class="plabel">Role</div><div class="ptext">' + esc(L.role) + '</div></div>' +
      '<div class="pblock"><div class="plabel">Worked example</div><div class="ptext">' + esc(L.example) + '</div></div>' +
      '<div class="pblock"><div class="plabel">Anatomy term</div><div class="ptext">' + esc(L.term) + '</div></div>' +
      '<div class="pblock"><div class="plabel">Cross-layer insight</div><div class="ptext">' + esc(L.insight) + '</div></div>' +
      '<div class="pchips">' + chips + '</div>';
  }

  function stopWalk(){
    if (walkTimer){ clearInterval(walkTimer); walkTimer = null; }
    var b1=document.getElementById("wtoken"), b2=document.getElementById("wweight");
    if(b1)b1.setAttribute("aria-pressed","false");
    if(b2)b2.setAttribute("aria-pressed","false");
  }

  function runWalk(steps, direction, btnId){
    stopWalk();
    document.getElementById(btnId).setAttribute("aria-pressed","true");
    var order = direction==="down" ? [0,1,2,3,4] : [4,3,2,1,0];
    var i = 0;
    function tick(){
      if (i >= order.length){
        stopWalk();
        captionEl.innerHTML = '<span class="wstep">done.</span> ' +
          (direction==="down" ? "One token crossed all five levels." : "One weight byte rose through all five levels.") +
          ' Each arrow across levels is a cross-layer insight.';
        return;
      }
      var lvl = order[i];
      select(lvl);
      captionEl.innerHTML = '<span class="wstep">level ' + (lvl+1) + ' &middot; ' + esc(LAYERS[lvl].name) + ':</span> ' + esc(steps[i]);
      i++;
    }
    tick();
    walkTimer = setInterval(tick, 1400);
  }

  // agent loop diagram
  var LOOP = ["perceive","plan","act","verify","repeat"];
  function buildLoop(){
    var el = document.getElementById("loop");
    LOOP.forEach(function(step, idx){
      var n = document.createElement("span");
      n.className = "node";
      n.textContent = step;
      n.setAttribute("role","button");
      n.setAttribute("tabindex","0");
      n.addEventListener("click", function(){ litLoop(idx); });
      el.appendChild(n);
      if (idx < LOOP.length-1){
        var a = document.createElement("span"); a.className="arrow"; a.textContent="\u2192"; el.appendChild(a);
      }
    });
    var rep = document.createElement("span"); rep.className="repeat"; rep.textContent="\u21ba repeat until a verification signal"; el.appendChild(rep);
  }
  var loopTimer=null, loopIdx=0;
  function litLoop(idx){
    var nodes = document.querySelectorAll("#loop .node");
    nodes.forEach(function(n,i){ n.classList.toggle("lit", i===idx); });
    loopIdx = idx;
  }
  function autoLoop(){
    var nodes = document.querySelectorAll("#loop .node");
    if(!nodes.length) return;
    litLoop(loopIdx % nodes.length);
    loopIdx++;
  }

  buildStack();
  renderPanel(-1);
  buildLoop();
  document.getElementById("wtoken").addEventListener("click", function(){ runWalk(TOKEN_STEPS,"down","wtoken"); });
  document.getElementById("wweight").addEventListener("click", function(){ runWalk(WEIGHT_STEPS,"up","wweight"); });
  document.getElementById("wstop").addEventListener("click", function(){ stopWalk(); captionEl.textContent=""; });
  // gently auto-cycle the loop diagram to draw the eye
  setInterval(autoLoop, 1600);
})();
"""

PAGE = """<!DOCTYPE html>
<html lang="en" id="top">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="description" content="Interactive figure: the anatomy of an agent as a five-level stack (agent loop, LLM, software, hardware, silicon) with a cross-layer walkthrough.">
<title>Anatomy of an agent — interactive figure · Academy</title>
<style>""" + CSS + """
/* embed mode: the chapter iframe shows the figure only — no banner/controls */
.embed-mode header.book,.embed-mode footer,.embed-mode #ai-notice,.embed-mode .ra-controls,.embed-mode #outline-toggle{display:none!important}
.embed-mode main{padding-top:12px}</style>
<script>if(location.search.indexOf('embed')>=0)document.documentElement.classList.add('embed-mode');</script>
</head>
<body>
<header class="book">
<h1>Anatomy of an agent <span class="subtitle">— interactive figure</span></h1>
<p class="meta">The five-level stack of Academy <a href="index.html">Anatomy of an agent</a>:
an <b>agent</b> (loop, tools, memory) on an <b>LLM</b> (tokens, attention, context), on
<b>software</b> (kernels, serving, KV caches), on <b>hardware</b> (GPUs, memory, interconnects), on
<b>silicon</b> (transistors, systolic arrays, HBM). Click a level, or run a walkthrough.</p>
</header>
<main>
<p class="lede">Every layer buys speed, quality, or cost by pushing work down a layer or pulling it
up. Select a level to see its role, a worked example, its anatomy term, and the cross-layer insight
that ties it to the levels above and below. The walkthrough follows one <b>token</b> down the stack
and one <b>weight byte</b> up it — the same constraint (bandwidth, capacity, redundancy, locality)
re-expressed in each layer's vocabulary.</p>
<div class="walk">
<button type="button" id="wtoken" aria-pressed="false">&#9660; Follow a token down</button>
<button type="button" id="wweight" aria-pressed="false">&#9650; Follow a weight up</button>
<button type="button" id="wstop">Stop</button>
<div class="wcaption" id="wcaption" aria-live="polite"></div>
</div>
<div class="figwrap">
<div class="stack" id="stack" aria-label="The five levels of the agent stack"></div>
<aside class="panel" id="panel" aria-live="polite"></aside>
</div>
<div class="loopwrap">
<h2>The agent loop</h2>
<div class="loop" id="loop" aria-label="perceive, plan, act, verify, repeat"></div>
</div>
<div class="ai-notice"><b>&#9888; AI-generated — may have errors.</b> Verify important claims against
the primary sources. Part of the <a href="index.html">Academy</a>; see
<a href="../index.html">researchagent root</a>.</div>
</main>
<footer>
<p>Generated by <code>academy/helpers/make_anatomy_figure.py</code> from the anatomy chapter.
Theme + layout follow the shared reader controls (<code>ra-theme</code>/<code>ra-layout</code>).</p>
</footer>
<script>""" + JS + """</script>
</body>
</html>
"""


def main():
    page = rc.inject(PAGE, "book", LIGHT_BOOK, rc.DARK_BOOK,
                     default_layout="sidebar",
                     controls_anchor="<header class=\"book\">")
    out = os.path.join(ROOT, "academy", "anatomy-of-an-agent-figure.html")
    with open(out, "w", encoding="utf-8") as f:
        f.write(page)
    print(f"wrote {os.path.relpath(out, ROOT)}: {len(page)} bytes")


if __name__ == "__main__":
    main()