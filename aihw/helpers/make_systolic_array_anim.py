#!/usr/bin/env python3
"""Build aihw/systolic-array-animation.html — an animated figure of a weight-stationary
systolic array for the aihw "Systolic Arrays & Matrix Engines" section.

Shows the hallmark of a systolic array: a 2D grid of processing elements holding
STATIONARY weights while an activation pulse rakes through diagonally (the systolic
wavefront), each PE doing a multiply-accumulate and passing results to neighbours.
Animated cycle-by-cycle with play/step/reset/speed/array-size controls.

Theme-consistent with aihw: run through reader_controls.inject with the "aihw"
family + palette (rc.AIHW_LIGHT / rc.AIHW_DARK) so the Light/Dark/Auto switcher and
ra-theme/ra-layout keys carry across pages.

Run from the repo root:  python3 aihw/helpers/make_systolic_array_anim.py
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
BASE = os.path.dirname(HERE)                      # aihw/
ROOT = os.path.dirname(BASE)
sys.path.insert(0, ROOT)
import reader_controls as rc  # noqa: E402

CSS = """
*,*::before,*::after{box-sizing:border-box}
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;
background:var(--bg);color:var(--ink);line-height:1.55;font-size:16px}
header.book{padding:18px 22px 14px}
header.book h1{margin:0 0 4px;font-size:1.5rem}
header.book .subtitle{font-weight:400;color:var(--muted);font-size:1.05rem}
header.book .meta{margin:4px 0 0;color:var(--muted);font-size:.85rem}
header.book .meta a{color:var(--accent)}
main{max-width:1080px;margin:0 auto;padding:18px 22px 60px}
.lede{color:var(--muted);max-width:80ch}
.ctrl{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin:14px 0 6px}
.ctrl button,.ctrl select{font:inherit;font-size:.88rem;border:1px solid var(--line);
background:var(--panel);color:var(--ink);border-radius:8px;padding:.4em .9em;cursor:pointer}
.ctrl button:hover,.ctrl select:hover{border-color:var(--accent)}
.ctrl button[aria-pressed="true"]{background:var(--accent);color:var(--bg);font-weight:600}
.ctrl label{font-size:.85rem;color:var(--muted)}
.caption{border:1px solid var(--line);border-left:6px solid var(--accent);border-radius:10px;
background:var(--panel);padding:12px 16px;margin:10px 0 18px;min-height:3.4em}
.caption .ct{font-weight:700}
.caption .cc{color:var(--muted);font-size:.92rem}
/* the PE grid: left input rail + N columns + bottom output rail */
.arraywrap{overflow-x:auto;margin:8px 0}
.grid{display:grid;gap:4px;width:max-content;margin:0 auto}
.pe{border:1px solid var(--line);background:var(--panel);border-radius:6px;
  padding:4px 6px;text-align:center;font-size:.72rem;transition:background .18s,outline-color .18s;
  outline:2px solid transparent;min-width:52px}
.pe .w{font-weight:700;color:var(--muted)}
.pe .p{color:var(--accent);font-weight:600}
.pe.pulse{background:var(--accent);outline-color:var(--accent)}
.pe.pulse .w,.pe.pulse .p{color:var(--bg)}
.rail{display:flex;flex-direction:column;gap:4px}
.rail .tok{border:1px dashed var(--line);border-radius:6px;background:var(--panel2);
  font-size:.7rem;padding:3px 6px;text-align:center;min-width:40px;transition:background .18s}
.rail .tok.lit{background:var(--accent2);border-color:var(--accent2);color:var(--bg);font-weight:700}
.arrayrow{display:flex;gap:6px;align-items:stretch;justify-content:center}
.arrayrow .colhead{writing-mode:vertical-rl;transform:rotate(180deg);font-size:.68rem;color:var(--muted);text-align:center}
.legend{display:flex;gap:14px;flex-wrap:wrap;font-size:.8rem;color:var(--muted);margin:8px 0}
.legend .sw{display:inline-block;width:12px;height:12px;border-radius:3px;border:1px solid var(--line);vertical-align:-1px}
.ai-notice{border:1px solid var(--line);background:var(--panel2);border-radius:8px;padding:8px 12px;font-size:.8rem;color:var(--muted);margin-top:18px}
footer{max-width:1080px;margin:0 auto;padding:0 22px 40px;color:var(--muted);font-size:.8rem}
footer a{color:var(--accent)}
"""

JS = r"""
(function(){
  var N = 4, t = 0, timer = null, speed = 600, W = [], P = [], A = [];
  function seedWeights(){
    W = []; P = [];
    for (var i=0;i<N;i++){ W.push([]); P.push([]);
      for (var j=0;j<N;j++){
        // deterministic stationary weights in {-2..2}, never all-zero rows
        W[i].push(((i*3 + j*5 + i*j) % 5) - 2);
        P[i].push(0);
      } }
  }
  function act(t){ return ((t*7) % 4) - 1; }   // activation train in {-1..2}
  function build(){
    seedWeights();
    var host = document.getElementById("grid");
    host.innerHTML = "";
    host.style.gridTemplateColumns = "auto repeat(" + N + ",auto)";
    // corner + column headers
    var corner = document.createElement("div"); corner.className="pe"; corner.style.border="none";
    corner.style.background="transparent"; host.appendChild(corner);
    for (var j=0;j<N;j++){ var ch=document.createElement("div"); ch.className="pe";
      ch.style.border="none"; ch.style.background="transparent"; ch.textContent="col "+j; host.appendChild(ch); }
    for (var i=0;i<N;i++){
      var rowlab=document.createElement("div"); rowlab.className="pe"; rowlab.style.border="none";
      rowlab.style.background="transparent"; rowlab.textContent="row "+i; host.appendChild(rowlab);
      for (var j=0;j<N;j++){
        var pe=document.createElement("div"); pe.className="pe"; pe.id="pe-"+i+"-"+j;
        pe.innerHTML='<div class="w">w='+W[i][j]+'</div><div class="p">p='+P[i][j]+'</div>';
        host.appendChild(pe);
      }
    }
    // bottom output rail
    var outlab=document.createElement("div"); outlab.className="pe"; outlab.style.border="none";
    outlab.style.background="transparent"; outlab.textContent="out &darr;"; host.appendChild(outlab);
    for (var j=0;j<N;j++){ var o=document.createElement("div"); o.className="tok"; o.id="out-"+j;
      o.textContent="0"; host.appendChild(o); }
    apply(0);
  }
  function apply(k){
    t = k;
    var d = t % (2*N-1);                       // anti-diagonal wavefront i+j==d
    var a = act(t);
    document.getElementById("ct").textContent = "cycle " + t + " — wavefront on anti-diagonal i+j=" + d;
    document.getElementById("cc").innerHTML =
      "Weight-stationary dataflow: weights sit still in the PE grid while the activation pulse " +
      "(a=" + a + ") rakes through diagonally, one column per cycle. Every lit PE does one " +
      "multiply-accumulate (p &larr; p + w&middot;a) and hands the activation to its right neighbour — " +
      "that rhythmic pulse is the &ldquo;systolic&rdquo; beat, and it is what buys the data reuse.";
    for (var i=0;i<N;i++) for (var j=0;j<N;j++){
      var pe=document.getElementById("pe-"+i+"-"+j);
      var on = (i+j)===d;
      pe.classList.toggle("pulse", on);
      if (on){ P[i][j] += W[i][j]*a;
        pe.querySelector(".p").textContent = "p=" + P[i][j]; }
    }
    // output rail: column j accumulates its row partial sums as the wavefront leaves the grid
    var out=document.getElementById("out-"+ (d % N));
    if (out){ var v=parseInt(out.textContent,10)||0; out.textContent=String(v + (W[d % N][ (d) % N ]*a)); }
    document.getElementById("play").setAttribute("aria-pressed", timer ? "true":"false");
    document.getElementById("play").textContent = timer ? "⏸ Pause" : "▶ Play";
  }
  function stop(){ if(timer){clearInterval(timer);timer=null;} apply(t); }
  function play(){ if(timer) return; timer=setInterval(function(){ apply(t+1); }, speed); apply(t); }
  document.getElementById("play").addEventListener("click", function(){ timer?stop():play(); });
  document.getElementById("step").addEventListener("click", function(){ stop(); apply(t+1); });
  document.getElementById("reset").addEventListener("click", function(){ stop(); build(); t=0; apply(0); });
  document.getElementById("nsel").addEventListener("change", function(e){ stop(); N=parseInt(e.target.value,10); build(); });
  document.getElementById("ssel").addEventListener("change", function(e){ speed=parseInt(e.target.value,10); if(timer){stop();play();} });
  build();
})();
"""

PAGE = """<!DOCTYPE html>
<html lang="en" id="top">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="description" content="Animated figure of a weight-stationary systolic array: a 2D PE grid holding stationary weights while an activation pulse rakes through diagonally, each PE doing a multiply-accumulate — the dataflow behind TPU MXU, NVIDIA tensor cores, AMX and SME.">
<title>Systolic array — an animated figure · AIHW</title>
<style>__CSS__</style>
</head>
<body>
<header class="book">
<h1>Systolic array <span class="subtitle">— an animated figure</span></h1>
<p class="meta">Companion to the AIHW <a href="index.html#systolic-arrays">Systolic Arrays &amp; Matrix Engines</a>
section. A weight-stationary 2D PE grid: weights sit still, an activation pulse rakes through
diagonally (the systolic wavefront), and every PE does one multiply-accumulate as the pulse passes.
Press Play, or step cycle-by-cycle; change the array size or the speed.</p>
</header>
<main>
<p class="lede">A systolic array achieves high throughput by <b>data reuse</b>: a value loaded once is
used by many PEs as it rakes through the grid. Weights are <b>stationary</b> here (weight-stationary
dataflow, as in a TPU MXU); activations enter at the left, pulse one column per cycle along the
anti-diagonal wavefront, and each PE accumulates <b>p &larr; p + w&middot;a</b> and forwards the activation
to its neighbour. The rhythmic diagonal beat is the &ldquo;systolic&rdquo; (cardiac) part — it is what keeps
every PE busy and the memory traffic low.</p>
<div class="ctrl">
<button type="button" id="play" aria-pressed="false">&#9654; Play</button>
<button type="button" id="step">Step &#9654;</button>
<button type="button" id="reset">Reset</button>
<label for="nsel">Array:
<select id="nsel"><option value="2">2&times;2</option><option value="4" selected>4&times;4</option>
<option value="6">6&times;6</option><option value="8">8&times;8</option></select></label>
<label for="ssel">Speed:
<select id="ssel"><option value="900">Slow</option><option value="600" selected>Normal</option>
<option value="250">Fast</option></select></label>
</div>
<div class="caption" aria-live="polite"><div class="ct" id="ct"></div><div class="cc" id="cc"></div></div>
<div class="arraywrap"><div class="grid" id="grid" aria-label="Systolic array PE grid"></div></div>
<div class="legend">
<span><span class="sw" style="background:var(--accent)"></span>lit PE = the activation pulse is doing a MAC here this cycle</span>
<span><span class="sw" style="background:var(--panel)"></span>idle PE (weight stationary, waiting for the wavefront)</span>
</div>
<div class="ai-notice"><b>&#9888; AI-generated — may have errors.</b> Verify important claims against
the primary sources. Part of the <a href="index.html">AIHW</a> atlas; see
<a href="../index.html">researchagent root</a>.</div>
</main>
<footer>
<p>Generated by <code>aihw/helpers/make_systolic_array_anim.py</code>.
Theme + layout follow the shared reader controls (<code>ra-theme</code>/<code>ra-layout</code>).</p>
</footer>
<script>__JS__</script>
</body>
</html>
"""


def main():
    page = PAGE.replace("__CSS__", CSS).replace("__JS__", JS)
    page = rc.inject(page, "aihw", rc.AIHW_LIGHT, rc.AIHW_DARK,
                     default_layout="sidebar",
                     controls_anchor="<header class=\"book\">")
    out = os.path.join(BASE, "systolic-array-animation.html")
    with open(out, "w", encoding="utf-8") as f:
        f.write(page)
    print(f"wrote {os.path.relpath(out, ROOT)}: {len(page)} bytes")


if __name__ == "__main__":
    main()