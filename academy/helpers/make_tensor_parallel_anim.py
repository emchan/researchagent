#!/usr/bin/env python3
"""Build academy/tensor-parallel-animation.html — a simple step-through animation of
tensor parallelism (Megatron-style column-parallel -> row-parallel -> all-reduce) for
Academy Ch. 2 (Parallelism and GPUs) / Ch. 8 (networking and collectives).

Theme-consistent with the rest of the site: run through reader_controls.inject with the
same "book" family + palette the academy index uses (LIGHT_BOOK mirrors
make_academy_html.LIGHT_BOOK; dark = rc.DARK_BOOK), so the Light/Dark/Auto switcher and
ra-theme/ra-layout keys carry across pages.

Run from the repo root:  python3 academy/helpers/make_tensor_parallel_anim.py
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, ROOT)
import reader_controls as rc  # noqa: E402

# Mirror of make_academy_html.LIGHT_BOOK (book family) so the page matches.
LIGHT_BOOK = {
    "--bg": "#f6f8fc", "--panel": "#ffffff", "--panel2": "#eef2fa",
    "--ink": "#17203a", "--muted": "#4a5a7a", "--accent": "#0b63d6",
    "--accent2": "#0e7a41", "--warn": "#8a6d00", "--bad": "#b3261e",
    "--line": "#d6deef",
}

CSS = """
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;
background:var(--bg);color:var(--ink);line-height:1.55;font-size:16px}
header.book{padding:18px 22px 14px}
header.book h1{margin:0 0 4px;font-size:1.5rem}
header.book .subtitle{font-weight:400;color:var(--muted);font-size:1.05rem}
header.book .meta{margin:4px 0 0;color:var(--muted);font-size:.85rem}
header.book .meta a{color:var(--accent)}
main{max-width:1080px;margin:0 auto;padding:18px 22px 60px}
.lede{color:var(--muted);max-width:75ch}
/* controls */
.ctrl{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin:14px 0 6px}
.ctrl button,.ctrl select{font:inherit;font-size:.88rem;border:1px solid var(--line);
background:var(--panel);color:var(--ink);border-radius:8px;padding:.4em .9em;cursor:pointer}
.ctrl button:hover,.ctrl select:hover{border-color:var(--accent)}
.ctrl button[aria-pressed="true"]{background:var(--accent);color:var(--bg);font-weight:600}
.ctrl label{font-size:.85rem;color:var(--muted)}
.dots{display:flex;gap:6px;margin-left:auto}
.dot{width:12px;height:12px;border-radius:50%;border:1px solid var(--line);background:var(--panel);cursor:pointer}
.dot.on{background:var(--accent);border-color:var(--accent)}
/* caption */
.caption{border:1px solid var(--line);border-left:6px solid var(--accent);border-radius:10px;
background:var(--panel);padding:12px 16px;margin:10px 0 18px;min-height:3.4em}
.caption .ct{font-weight:700}
.caption .cc{color:var(--muted);font-size:.92rem}
/* input broadcast row */
.xrow{display:flex;align-items:center;gap:10px;justify-content:center;margin:6px 0 2px}
.xbox{border:1px solid var(--line);background:var(--panel2);border-radius:10px;padding:8px 18px;
font-weight:600;text-align:center}
.xbox .sub{display:block;font-weight:400;color:var(--muted);font-size:.78rem}
.downarrow{text-align:center;color:var(--muted);font-size:1.05rem;margin:2px 0 8px}
/* GPU cards */
.cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(170px,1fr));gap:12px}
.card{border:1px solid var(--line);border-radius:10px;background:var(--panel);padding:10px 12px;
transition:opacity .4s,box-shadow .4s}
.card .chead{font-weight:700;font-size:.95rem;margin-bottom:8px;color:var(--accent)}
.card .shard,.card .mid{margin:6px 0;padding:7px 9px;border:1px dashed var(--line);border-radius:8px;
background:var(--bg);transition:opacity .4s,outline-color .4s}
.card .slab{font-size:.8rem;color:var(--muted);margin-top:4px}
.card .mid .sub{color:var(--muted);font-size:.78rem}
.mini{display:flex;gap:3px;flex-wrap:wrap}
.cell{width:14px;height:14px;border-radius:3px;background:var(--panel2);border:1px solid var(--line)}
.cell.on{background:var(--accent);border-color:var(--accent)}
/* hidden-until-stage groups */
[data-g]{opacity:.22}
[data-g].shown{opacity:1}
[data-g].now{outline:2px solid var(--accent);outline-offset:1px}
/* all-reduce bar */
.redbar{display:flex;align-items:center;gap:8px;flex-wrap:wrap;justify-content:center;
margin:16px 0 4px;opacity:.22;transition:opacity .4s}
.redbar.shown{opacity:1}
.chip{border:1px solid var(--line);background:var(--panel);border-radius:999px;padding:3px 12px;font-size:.82rem}
.chip.full{background:var(--accent);color:var(--bg);border-color:var(--accent);font-weight:600}
.sigma{font-size:1.3rem;font-weight:700;color:var(--accent)}
/* ledger */
.ledger{margin-top:26px;overflow-x:auto;max-width:100%}
.ledger table{border-collapse:collapse;width:100%;table-layout:fixed;font-size:.88rem}
.ledger th,.ledger td{border:1px solid var(--line);padding:6px 10px;text-align:left;vertical-align:top;overflow-wrap:anywhere}
.ledger th{background:var(--panel2)}
.ledger td:first-child{font-weight:600}
.ai-notice{border:1px solid var(--line);background:var(--panel2);border-radius:8px;padding:8px 12px;font-size:.8rem;color:var(--muted);margin-top:18px}
footer{max-width:1080px;margin:0 auto;padding:0 22px 40px;color:var(--muted);font-size:.8rem}
footer a{color:var(--accent)}
"""

JS = r"""
(function(){
  var STAGES = [
    {t:"Why split?",
     c:"One transformer block's matrices (Y = GeLU(X&middot;A)&middot;B) are too big for one GPU's memory and too slow on one device. Tensor parallelism splits each matrix across N GPUs so they compute a single layer together. The input X is the same on every GPU.",
     groups:[]},
    {t:"Column-parallel: cut A by columns",
     c:"A is sliced into N column strips — GPU i owns strip i. Each GPU therefore produces a contiguous slice of the hidden dimension. Slicing the columns of the first GEMM is what makes the next step communication-free.",
     groups:["a"]},
    {t:"Local GEMM 1 (no communication)",
     c:"Every GPU computes P_i = X&middot;A_i in parallel. GeLU is element-wise, so it applies locally too — it commutes with the split. This is the only stage where nothing crosses the interconnect.",
     groups:["p"]},
    {t:"Row-parallel: cut B by rows",
     c:"B is sliced into N row strips — GPU i owns strip i. B_i's rows match P_i's columns exactly, so each GPU multiplies its own partial hidden slice with nobody else.",
     groups:["b"]},
    {t:"All-reduce: sum the partials",
     c:"O_i = P_i&middot;B_i is a partial sum of the true output. One all-reduce (ring) sums them: every GPU ends with the full O = &Sigma; O_i. Communication cost ~2(N&minus;1)/N &middot; payload per GPU — this is the price of the split.",
     groups:["o","red"]},
    {t:"The pattern (&times;2 per block)",
     c:"Column &rarr; row &rarr; all-reduce is the whole trick. A full transformer block pays two all-reduces (attention out-proj + MLP down-proj). Compare the ledger below: pipeline parallel splits by layer; data parallel replicates and averages gradients. The collectives themselves are Ch. 8.",
     groups:["led"]}
  ];
  var INTRO = {a:1, p:2, b:3, o:4, red:4, led:5};
  var N = 4, stage = 0, timer = null;

  function esc(s){return s.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");}

  function miniCells(idx){
    var h = "";
    for (var k=0;k<N;k++) h += '<span class="cell'+(k===idx?" on":"")+'"></span>';
    return '<span class="mini">'+h+'</span>';
  }

  function build(){
    var host = document.getElementById("cards");
    host.innerHTML = "";
    for (var i=0;i<N;i++){
      var card = document.createElement("div");
      card.className = "card";
      card.innerHTML =
        '<div class="chead">GPU '+i+'</div>'+
        '<div class="shard" data-g="a">'+miniCells(i)+
          '<div class="slab">A<sub>i</sub> = A[:, cols '+i+'/'+N+'] (column slice)</div></div>'+
        '<div class="mid" data-g="p">P<sub>i</sub> = X&middot;A<sub>i</sub>'+
          '<span class="sub"> — local GEMM, no comms; GeLU applied here</span></div>'+
        '<div class="shard" data-g="b">'+miniCells(i)+
          '<div class="slab">B<sub>i</sub> = B[rows '+i+'/'+N+', :] (row slice)</div></div>'+
        '<div class="mid" data-g="o">O<sub>i</sub> = P<sub>i</sub>&middot;B<sub>i</sub>'+
          '<span class="sub"> — partial sum of the output</span></div>';
      host.appendChild(card);
    }
    var red = document.getElementById("redbar");
    var h = "";
    for (var k=0;k<N;k++) h += '<span class="chip">O<sub>'+k+'</sub></span>';
    red.innerHTML = h + '<span class="sigma">&Sigma;</span>' +
      '<span class="chip full">O (full, on every GPU)</span>' +
      '<span class="chip">one ring all-reduce &middot; ~2(N&minus;1)/N &middot; payload per GPU</span>';
    var dots = document.getElementById("dots");
    dots.innerHTML = "";
    for (var d=0;d<STAGES.length;d++){
      var b = document.createElement("span");
      b.className = "dot";
      b.title = STAGES[d].t;
      b.setAttribute("role","button");
      b.setAttribute("tabindex","0");
      b.addEventListener("click", function(e){ stop(); apply(parseInt(e.target.dataset.i||e.target.getAttribute("data-i"),10)); });
      b.setAttribute("data-i", d);
      dots.appendChild(b);
    }
    apply(stage);
  }

  function apply(k){
    stage = k;
    var S = STAGES[k];
    document.getElementById("ct").innerHTML = "Stage " + (k+1) + " of " + STAGES.length + " — " + S.t;
    document.getElementById("cc").innerHTML = S.c;
    var groups = document.querySelectorAll("[data-g]");
    for (var i=0;i<groups.length;i++){
      var g = groups[i].getAttribute("data-g");
      var intro = INTRO[g];
      groups[i].classList.toggle("shown", k >= intro);
      groups[i].classList.toggle("now", S.groups.indexOf(g) !== -1);
    }
    document.getElementById("redbar").classList.toggle("shown", k >= INTRO.red);
    var dots = document.querySelectorAll(".dot");
    for (var d=0;d<dots.length;d++) dots[d].classList.toggle("on", d === k);
    document.getElementById("play").setAttribute("aria-pressed", timer ? "true" : "false");
    document.getElementById("play").textContent = timer ? "⏸ Pause" : "▶ Play";
  }

  function stop(){
    if (timer){ clearInterval(timer); timer = null; }
    apply(stage);
  }

  function play(){
    if (timer) return;
    timer = setInterval(function(){
      if (stage >= STAGES.length-1){ stop(); return; }
      apply(stage+1);
    }, 2400);
    apply(stage);
  }

  document.getElementById("play").addEventListener("click", function(){ timer ? stop() : play(); });
  document.getElementById("step").addEventListener("click", function(){
    stop();
    apply(stage >= STAGES.length-1 ? 0 : stage+1);
  });
  document.getElementById("reset").addEventListener("click", function(){ stop(); apply(0); });
  document.getElementById("nsel").addEventListener("change", function(e){
    N = parseInt(e.target.value, 10);
    build();
  });
  build();
})();
"""

PAGE = """<!DOCTYPE html>
<html lang="en" id="top">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="description" content="Simple step-through animation of tensor parallelism: column-parallel GEMM, row-parallel GEMM, all-reduce — how one matrix multiply is split across N GPUs.">
<title>Tensor parallelism — a simple animation · Academy</title>
<style>""" + CSS + """</style>
</head>
<body>
<header class="book">
<h1>Tensor parallelism <span class="subtitle">— a simple animation</span></h1>
<p class="meta">Companion to Academy <a href="../academy/index.html#2-parallelism-and-gpus-hire-a-crowd-not-a-genius">ch. 2 (Parallelism and GPUs)</a> and
<a href="../appendix/index.html#2-networking-and-collectives-how-many-gpus-act-like-one">appendix ch. 2 (networking and collectives)</a>. The whole trick in one picture:
<b>column-parallel cut &rarr; local GEMM &rarr; row-parallel cut &rarr; local GEMM &rarr; one all-reduce</b>.
Press Play, or step through at your own pace; change the GPU count to see the shapes change.</p>
</header>
<main>
<p class="lede">A transformer block computes Y = GeLU(X&middot;A)&middot;B. Tensor parallelism splits the two
weight matrices across N GPUs so one layer is computed by the whole node together: A by
<b>columns</b> (each GPU owns a slice of the hidden dimension), B by <b>rows</b> (so each GPU's
partial hidden slice multiplies cleanly), then a single <b>all-reduce</b> sums the partial outputs.
Everything between the two collectives is local compute — that is why tensor parallelism scales
to the fast interconnect (NVLink-class) and not beyond it.</p>
<div class="ctrl">
<button type="button" id="play" aria-pressed="false">&#9654; Play</button>
<button type="button" id="step">Step &#9654;</button>
<button type="button" id="reset">Reset</button>
<label for="nsel">GPUs:
<select id="nsel">
<option value="2">2</option>
<option value="4" selected>4</option>
<option value="8">8</option>
</select></label>
<span class="dots" id="dots" aria-label="Animation stages"></span>
</div>
<div class="caption" aria-live="polite"><div class="ct" id="ct"></div><div class="cc" id="cc"></div></div>
<div class="xrow">
<div class="xbox">X (input activations)<span class="sub">replicated on every GPU — no split here</span></div>
</div>
<div class="downarrow">&darr; broadcast (same X to all GPUs) &darr;</div>
<div class="cards" id="cards" aria-label="One card per GPU"></div>
<div class="downarrow">&darr; partial outputs &darr;</div>
<div class="redbar" id="redbar" data-g="red" aria-label="All-reduce sums the partial outputs"></div>
<div class="ledger tablewrap">
<h2 style="font-size:1.05rem;margin:0 0 8px">The parallelism ledger (compare, don't mix up)</h2>
<table>
<colgroup><col style="width:16%"><col style="width:24%"><col style="width:34%"><col style="width:26%"></colgroup>
<tr><th>Strategy</th><th>What is split</th><th>Communication per step</th><th>When it wins</th></tr>
<tr><td>Tensor parallel</td><td>Each weight matrix (columns / rows)</td><td>2 all-reduces per transformer block, ~2(N&minus;1)/N&middot;payload per GPU</td><td>One layer too big for one device; needs fast intra-node fabric</td></tr>
<tr><td>Pipeline parallel</td><td>Layers (stage boundaries)</td><td>Point-to-point activations between stages</td><td>Model too big for one node; pays in pipeline bubbles</td></tr>
<tr><td>Data parallel</td><td>Nothing (model replicated); data split</td><td>Gradient all-reduce per step</td><td>Throughput scaling once the model fits</td></tr>
<tr><td>Expert parallel (MoE)</td><td>Experts across devices</td><td>All-to-all dispatch/combine per MoE layer</td><td>Sparse MoE capacity; see Ch. 8 collectives</td></tr>
</table>
</div>
<div class="ai-notice"><b>&#9888; AI-generated — may have errors.</b> Verify important claims against
the primary sources. Part of the <a href="index.html">Academy</a>; see
<a href="../index.html">researchagent root</a>.</div>
</main>
<footer>
<p>Generated by <code>academy/helpers/make_tensor_parallel_anim.py</code>.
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
    out = os.path.join(ROOT, "academy", "tensor-parallel-animation.html")
    with open(out, "w", encoding="utf-8") as f:
        f.write(page)
    # appendix hosts a mirror of this figure page (figure-parity copy);
    # keep both outputs byte-identical from this single generator
    out2 = os.path.join(ROOT, "appendix", "tensor-parallel-animation.html")
    with open(out2, "w", encoding="utf-8") as f:
        f.write(page)
    print(f"wrote {os.path.relpath(out, ROOT)}: {len(page)} bytes")


if __name__ == "__main__":
    main()
