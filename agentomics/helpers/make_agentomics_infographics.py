#!/usr/bin/env python3
"""Generate agentomics/infographics.html — interactive speed/capacity and
density/speed infographics for the Agentomics (tokenomics) section.

Self-contained page: inline SVG scatter charts rendered client-side from embedded
JSON, vendor filter chips, log/linear axis toggles, hover tooltips, shared reader
theme/layout controls via reader_controls.py.
"""
import os
import sys

BASE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(BASE))
sys.path.insert(0, ROOT)
import reader_controls as rc  # noqa: E402

OUT = os.path.join(ROOT, "agentomics", "infographics.html")

# Reported vendor specs as of 2026-12; verify against spec sheets (see page footer).
ACCEL = [
    # name, vendor, capacity GB/device, peak dense throughput TFLOPS (BF16/FP16), bandwidth TB/s
    ["NVIDIA H100 SXM", "NVIDIA", 80, 989, 3.35],
    ["NVIDIA H200", "NVIDIA", 141, 989, 4.8],
    ["NVIDIA B200", "NVIDIA", 180, 2250, 8.0],
    ["AMD MI300X", "AMD", 192, 1307, 5.3],
    ["AMD MI325X", "AMD", 256, 1307, 6.0],
    ["Intel Gaudi 3", "Intel", 128, 920, 3.2],
    ["Google TPU v4", "Google", 32, 275, 1.2],
    ["AWS Trainium2", "AWS", 32, 600, 1.5],
    ["Groq LPU", "Groq", 0.23, 750, 80.0],
    ["Cerebras WSE-3", "Cerebras", 44, 980, 21000.0],
]

CPUS = [
    # name, vendor, cores/socket, max boost GHz (per-core speed proxy), TDP W
    ["AMD EPYC 9965 (Turin)", "AMD", 192, 3.7, 400],
    ["AMD EPYC 9755 (Turin)", "AMD", 128, 4.4, 320],
    ["Intel Xeon 6980P (GNR)", "Intel", 128, 3.8, 500],
    ["AmpereOne", "Ampere", 192, 3.0, 250],
    ["NVIDIA Grace", "NVIDIA", 72, 3.4, 500],
    ["AWS Graviton4", "AWS", 96, 2.8, 350],
    ["Apple M4 Max", "Apple", 16, 4.5, 80],
]

PAGE = """<!DOCTYPE html>
<html lang="en" data-theme="auto">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Agentomics infographics — accelerator speed vs capacity, CPU density vs speed</title>
<meta name="description" content="Interactive infographics: AI accelerator speed vs memory capacity, and CPU core density vs per-core speed.">
<style>
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;background:var(--bg,#f6f8fc);color:var(--ink,#17203a)}
header{padding:20px 24px 8px;max-width:1200px;margin:0 auto}
h1{font-size:1.5rem;margin:0 0 6px}
.sub{color:var(--muted,#4a5a7a);margin:0 0 10px}
.backlink{margin:8px 0 12px}.backlink a{font-weight:600}
main{max-width:1200px;margin:0 auto;padding:8px 24px 48px}
section{margin:28px 0}
h2{font-size:1.15rem;margin:0 0 6px}
.note{color:var(--muted,#4a5a7a);font-size:.9rem;margin:0 0 10px}
.chips{display:flex;flex-wrap:wrap;gap:6px;margin:8px 0}
.chips button{border:1px solid var(--line,#d6deef);background:var(--panel,#fff);color:var(--ink,#17203a);border-radius:999px;padding:3px 12px;font-size:.85rem;cursor:pointer}
.chips button[aria-pressed="true"]{background:var(--accent,#0b63d6);color:#fff;border-color:var(--accent,#0b63d6)}
.toggles{display:flex;gap:14px;align-items:center;font-size:.85rem;color:var(--muted,#4a5a7a);margin:4px 0 8px}
.toggles label{display:flex;gap:4px;align-items:center;cursor:pointer}
svg{width:100%;height:auto;display:block;background:var(--panel,#fff);border:1px solid var(--line,#d6deef);border-radius:8px}
svg .grid{stroke:var(--line,#d6deef);stroke-width:1;opacity:.6}
svg .tick{fill:var(--muted,#4a5a7a);font-size:11px}
svg .axis-title{fill:var(--ink,#17203a);font-size:12px;font-weight:600}
svg circle{stroke:var(--ink,#17203a);stroke-width:.8;fill-opacity:.55;cursor:pointer}
svg circle:hover{fill-opacity:.9}
svg .lbl{fill:var(--ink,#17203a);font-size:10px;pointer-events:none}
#tip{position:fixed;pointer-events:none;background:var(--panel,#fff);border:1px solid var(--line,#d6deef);border-radius:6px;padding:6px 10px;font-size:.8rem;box-shadow:0 4px 14px rgba(0,0,0,.18);display:none;z-index:50;max-width:340px}
#tip b{display:block}
footer{max-width:1200px;margin:0 auto;padding:0 24px 40px;color:var(--muted,#4a5a7a);font-size:.8rem}
</style>
</head>
<body>
<p class="backlink"><a href="../index.html">← Repository index</a> · <a href="README.md">agentomics README</a></p>
<header>
<h1>Agentomics infographics</h1>
<p class="sub">Two interactive views of "the economics of intelligence": where accelerator money
buys speed vs capacity, and where CPU money buys density vs per-core speed. Figures are
vendor-reported specs as of 2026-12 — verify against spec sheets before citing.</p>
</header>
<main>
<section id="accel">
<h2>AI accelerators — speed vs capacity</h2>
<p class="note">x: memory capacity per device (GB, log). y: peak dense throughput (TFLOPS
BF16/FP16, log). Bubble area: memory bandwidth (TB/s, log-scaled radius). Filter by vendor;
toggle log axes. Groq/Cerebras sit at the SRAM-capacity corner: tiny "memory", enormous
bandwidth — the capacity-vs-bandwidth trade in one glance.</p>
<div class="chips" id="accel-chips" role="group" aria-label="Vendor filter"></div>
<div class="toggles"><label><input type="checkbox" id="accel-xlog" checked> x log</label>
<label><input type="checkbox" id="accel-ylog" checked> y log</label></div>
<svg id="accel-svg" viewBox="0 0 900 480" role="img" aria-label="Accelerator speed vs capacity scatter plot"></svg>
</section>
<section id="cpu">
<h2>CPUs — density vs speed</h2>
<p class="note">x: cores per socket/package (log). y: max boost clock GHz — a per-core speed
proxy (log toggle). Bubble area: TDP (W). The density-vs-speed frontier: adding cores buys
throughput per dollar but trades away per-core clock headroom; the lever that moves the curve
is process/memory capacity, not core count alone.</p>
<div class="chips" id="cpu-chips" role="group" aria-label="Vendor filter"></div>
<div class="toggles"><label><input type="checkbox" id="cpu-xlog" checked> x log</label>
<label><input type="checkbox" id="cpu-ylog" checked> y log</label></div>
<svg id="cpu-svg" viewBox="0 0 900 480" role="img" aria-label="CPU density vs speed scatter plot"></svg>
</section>
</main>
<footer>
<p>Labels: <code>reported</code> = vendor spec as of 2026-12 (verify against spec sheets);
throughput figures mix BF16/FP16 dense peaks across vendors — read as order-of-magnitude,
not a benchmark. Unverified cells are tracked in <a href="../BACKLOG.md">BACKLOG.md</a>.
Shared reader controls (theme/layout) persist via <code>ra-theme</code>/<code>ra-layout</code>.</p>
</footer>
<div id="tip" role="tooltip"></div>
<script id="accel-data" type="application/json">__ACCEL__</script>
<script id="cpu-data" type="application/json">__CPU__</script>
<script>
(function(){
var tip=document.getElementById('tip');
function showTip(ev,html){tip.innerHTML=html;tip.style.display='block';
  var x=ev.clientX+14,y=ev.clientY+14;
  if(x+360>window.innerWidth)x=ev.clientX-370;
  if(y+120>window.innerHeight)y=ev.clientY-130;
  tip.style.left=x+'px';tip.style.top=y+'px';}
function hideTip(){tip.style.display='none';}
function scale(v,lo,hi,a,b,log){if(!log)return a+(v-lo)/(hi-lo)*(b-a);
  var lv=Math.log10(Math.max(v,1e-9)),llo=Math.log10(Math.max(lo,1e-9)),lhi=Math.log10(Math.max(hi,1e-9));
  return a+(lv-llo)/(lhi-llo)*(b-a);}
function ticks(lo,hi,log){var out=[];if(!log){for(var v=lo;v<=hi*1.0001;v+=(hi-lo)/4)out.push(v);return out;}
  var llo=Math.floor(Math.log10(Math.max(lo,1e-9))),lhi=Math.ceil(Math.log10(Math.max(hi,1e-9)));
  for(var d=llo;d<=lhi;d++)for(var m=1;m<10;m++){var v=m*Math.pow(10,d);if(v>=lo&&v<=hi)out.push(v);}
  return out;}
function fmt(v){if(v>=1000)return (v/1000)+'k';if(v<1&&v>0)return v.toFixed(2);return String(v);}
function render(svgId,dataId,xFmt,yFmt,xTitle,yTitle,sizeField){
  var data=JSON.parse(document.getElementById(dataId).textContent);
  var svg=document.getElementById(svgId);
  var chipsId=svgId.replace('-svg','-chips');
  var vendors=[];data.forEach(function(r){if(vendors.indexOf(r[1])<0)vendors.push(r[1]);});
  var off={};vendors.forEach(function(v){off[v]=false;});
  var xlog=document.getElementById(svgId.replace('-svg','-xlog')).checked;
  var ylog=document.getElementById(svgId.replace('-svg','-ylog')).checked;
  var chipBox=document.getElementById(chipsId);
  vendors.forEach(function(v){var b=document.createElement('button');b.textContent=v;
    b.setAttribute('aria-pressed','true');
    b.onclick=function(){off[v]=!off[v];b.setAttribute('aria-pressed',String(!off[v]));draw();};
    chipBox.appendChild(b);});
  document.getElementById(svgId.replace('-svg','-xlog')).onchange=function(){xlog=this.checked;draw();};
  document.getElementById(svgId.replace('-svg','-ylog')).onchange=function(){ylog=this.checked;draw();};
  function draw(){
    var rows=data.filter(function(r){return !off[r[1]];});
    var W=900,H=480,L=70,R=890,T=20,B=430;
    var xs=rows.map(function(r){return r[2];}),ys=rows.map(function(r){return r[3];});
    var xlo=Math.min.apply(null,xs),xhi=Math.max.apply(null,xs);
    var ylo=Math.min.apply(null,ys),yhi=Math.max.apply(null,ys);
    if(xlo===xhi){xlo=xlo/2;xhi=xhi*2;}if(ylo===yhi){ylo=ylo/2;yhi=yhi*2;}
    var pad=1.15;xlo*= xlo<1?0.5:1/pad;xhi*=pad;ylo*=ylo<1?0.5:1/pad;yhi*=pad;
    var s='<rect x="0" y="0" width="'+W+'" height="'+H+'" fill="none"/>';
    ticks(xlo,xhi,xlog).forEach(function(v){var x=scale(v,xlo,xhi,L,R,xlog);
      s+='<line class="grid" x1="'+x+'" y1="'+T+'" x2="'+x+'" y2="'+B+'"/>';
      s+='<text class="tick" x="'+x+'" y="'+(B+16)+'" text-anchor="middle">'+xFmt(v)+'</text>';});
    ticks(ylo,yhi,ylog).forEach(function(v){var y=scale(v,ylo,yhi,B,T,ylog);
      s+='<line class="grid" x1="'+L+'" y1="'+y+'" x2="'+R+'" y2="'+y+'"/>';
      s+='<text class="tick" x="'+(L-8)+'" y="'+(y+4)+'" text-anchor="end">'+yFmt(v)+'</text>';});
    s+='<text class="axis-title" x="'+((L+R)/2)+'" y="'+(H-8)+'" text-anchor="middle">'+xTitle+'</text>';
    s+='<text class="axis-title" transform="translate(16,'+((T+B)/2)+') rotate(-90)" text-anchor="middle">'+yTitle+'</text>';
    var smax=Math.max.apply(null,rows.map(function(r){return r[4];}));
    rows.forEach(function(r){
      var x=scale(r[2],xlo,xhi,L,R,xlog),y=scale(r[3],ylo,yhi,B,T,ylog);
      var rad=4+16*Math.sqrt(Math.max(r[4],1e-9)/smax);
      s+='<circle cx="'+x+'" cy="'+y+'" r="'+rad+'" data-tip="'+encodeURIComponent(r[0]+'|'+r[1]+'|'+r[2]+'|'+r[3]+'|'+r[4])+'"/>';
      s+='<text class="lbl" x="'+(x+rad+3)+'" y="'+(y+3)+'">'+r[0]+'</text>';});
    svg.innerHTML=s;
    svg.querySelectorAll('circle').forEach(function(c){
      c.addEventListener('mousemove',function(ev){
        var p=decodeURIComponent(c.getAttribute('data-tip')).split('|');
        showTip(ev,'<b>'+p[0]+'</b>'+p[1]+'<br>x='+xFmt(+p[2])+'<br>y='+yFmt(+p[3])+'<br>'+sizeField+'='+p[4]);});
      c.addEventListener('mouseleave',hideTip);});
  }
  draw();
}
render('accel-svg','accel-data',function(v){return fmt(v);},function(v){return fmt(v);},
  'memory capacity per device (GB)','peak dense throughput (TFLOPS)','bandwidth TB/s');
render('cpu-svg','cpu-data',function(v){return fmt(v);},function(v){return fmt(v);},
  'cores per socket','max boost GHz (per-core speed proxy)','TDP W');
})();
</script>
</body>
</html>
"""

import json  # noqa: E402

LIGHT_BOOK = {
    "--bg": "#f6f8fc", "--panel": "#ffffff", "--panel2": "#eef2fa",
    "--ink": "#17203a", "--muted": "#4a5a7a", "--accent": "#0b63d6",
    "--accent2": "#0e7a41", "--warn": "#8a6d00", "--bad": "#b3261e",
    "--line": "#d6deef",
}

page = PAGE.replace("__ACCEL__", json.dumps(ACCEL)).replace("__CPU__", json.dumps(CPUS))
page = rc.inject(page, "book", LIGHT_BOOK, rc.DARK_BOOK, default_layout=None)
with open(OUT, "w", encoding="utf-8") as f:
    f.write(page)
print("wrote", OUT, len(page), "bytes")