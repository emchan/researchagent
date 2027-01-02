#!/usr/bin/env python3
"""Thin generator: renders <subproject>/sources/*.md into index.html via pagegen."""
import os
import re
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(BASE))
import pagegen as pg

PAGE_CSS = r""".backlink{margin:8px 0 12px}.backlink a{font-weight:600}
:root{
  --bg:#f6f8fc; --panel:#ffffff; --panel2:#eef2fa; --ink:#17203a; --muted:#4a5a7a;
  --accent:#0b63d6; --accent2:#7ee0a3; --warn:#ffcf6b; --bad:#ff7d7d; --line:#d6deef;
  --chip-reported:#2f6f4f; --chip-estimate:#7a5ea8; --chip-unverified:#8a5a2f;
}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){--bg:#10152a;--panel:#242e4c;--panel2:#1e2740;--ink:#e8edf7;--muted:#9fb0c8;--accent:#5aa0ff;--accent2:#7ee0a3;--warn:#ffcf6b;--bad:#ff7d7d;--line:#313d63;--chip-reported:#66d98a;--chip-estimate:#c9b1f7;--chip-unverified:#ff9a93;}}
:root[data-theme="dark"]{--bg:#10152a;--panel:#242e4c;--panel2:#1e2740;--ink:#e8edf7;--muted:#9fb0c8;--accent:#5aa0ff;--accent2:#7ee0a3;--warn:#ffcf6b;--bad:#ff7d7d;--line:#313d63;--chip-reported:#66d98a;--chip-estimate:#c9b1f7;--chip-unverified:#ff9a93;}
@media (prefers-color-scheme: light){
  :root{ --bg:#f6f8fc; --panel:#ffffff; --panel2:#eef2fa; --ink:#17203a; --muted:#4a5a7a;
    --accent:#0b63d6; --accent2:#0e7a41; --warn:#8a6d00; --bad:#b3261e; --line:#d6deef; }
}
*{box-sizing:border-box}
html{scroll-behavior:smooth}
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;background:var(--bg);color:var(--ink);line-height:1.55;font-size:16px}
a{color:var(--accent)}
main{max-width:980px;margin:0 auto;padding:24px 20px 140px 20px}
header.book{padding:32px 20px 8px;max-width:980px;margin:0 auto}
header.book h1{font-size:1.9rem;margin:0 0 .3em}
header.book .meta{color:var(--muted);font-size:.9rem}
section.chapter{background:var(--panel);border:1px solid var(--line);border-radius:12px;padding:20px 22px;margin:26px 0}
section.chapter>h2{margin-top:0;font-size:1.4rem;border-bottom:2px solid var(--line);padding-bottom:.35em}
h3{font-size:1.1rem;margin:1.2em 0 .4em}
p{margin:.6em 0}
table{border-collapse:collapse;width:100%;margin:.8em 0;font-size:.92rem}
caption{caption-side:top;text-align:left;font-weight:600;padding:.4em 0;color:var(--muted)}
th,td{border:1px solid var(--line);padding:.45em .6em;text-align:left;vertical-align:top}
th{background:var(--panel2)}
tr:nth-child(even) td{background:color-mix(in srgb,var(--panel2) 45%,transparent)}
.tag{display:inline-block;font-size:.72rem;font-weight:700;letter-spacing:.03em;border-radius:999px;padding:.1em .6em;color:#fff;vertical-align:middle}
.tag-reported{background:var(--chip-reported)}
.tag-estimate{background:var(--chip-estimate)}
.tag-unverified{background:var(--chip-unverified)}
.figure-label{display:block;font-size:.8rem;font-weight:700;color:var(--muted);text-transform:uppercase;letter-spacing:.06em;margin:.8em 0 .2em}
.chart-wrap{position:relative;width:100%;max-width:760px;margin:.6em auto;background:var(--panel2);border:1px solid var(--line);border-radius:10px;padding:10px}
.chart-wrap canvas{max-width:100%}
.cards{display:grid;grid-template-columns:repeat(auto-fill,minmax(240px,1fr));gap:12px;margin:.8em 0}
.card{background:var(--panel2);border:1px solid var(--line);border-radius:10px;padding:12px 14px;cursor:pointer;transition:transform .12s,box-shadow .12s}
.card:hover,.card:focus{transform:translateY(-2px);box-shadow:0 4px 14px rgba(0,0,0,.25);outline:2px solid var(--accent)}
.card h4{margin:.1em 0 .3em;font-size:1rem}
.card .small{color:var(--muted);font-size:.85rem}
.mermaid{background:var(--panel2);border:1px solid var(--line);border-radius:10px;padding:10px;margin:.8em 0;overflow-x:auto}
/* Sidebar outline */
#outline-toggle{position:fixed;top:10px;left:10px;z-index:1200;background:var(--accent);color:#fff;border:0;border-radius:8px;padding:.5em .8em;font-weight:700;cursor:pointer}
nav#outline{position:fixed;top:0;left:0;bottom:0;width:280px;background:var(--panel);border-right:1px solid var(--line);padding:56px 10px 90px;overflow-y:auto;transform:translateX(-100%);transition:transform .2s;z-index:1100}
nav#outline.open{transform:translateX(0)}
nav#outline a{display:block;color:var(--ink);text-decoration:none;padding:.28em .5em;border-radius:6px;font-size:.88rem}
nav#outline a:hover,nav#outline a:focus{background:var(--panel2);color:var(--accent)}
nav#outline a.part{font-weight:700;margin-top:.6em}
@media(min-width:1200px){nav#outline{transform:translateX(0)}main,header.book{margin-left:300px;max-width:980px}}
.block.reading{outline:2px solid var(--accent);background:color-mix(in srgb,var(--accent) 12%,transparent);border-radius:6px}
/* Detail bar */
#detail-bar{position:fixed;top:0;left:0;right:0;z-index:1250;background:var(--panel2);border-bottom:1px solid var(--line);padding:.5em 14px;font-size:.85rem;min-height:2.2em;display:none}
#detail-bar.visible{display:block}
/* Floating AI-generated notice */
#ai-notice{pointer-events:none;position:fixed;right:12px;bottom:64px;z-index:1250;background:var(--warn);color:#20180a;font-weight:700;font-size:.78rem;border-radius:10px;padding:.5em .8em;max-width:220px;box-shadow:0 4px 14px rgba(0,0,0,.35)}
.placeholder{color:var(--muted);font-style:italic}
.skip{position:absolute;left:-9999px}
.skip:focus{left:8px;top:8px;z-index:2000;background:var(--accent);color:#fff;padding:.5em}
/* Live search box (REPORTING.md: document-wide search on every page) */
#search-bar{position:fixed;top:8px;right:12px;z-index:1300;width:min(320px,42vw)}
#sectionq{width:100%;background:var(--panel);color:var(--ink);border:1px solid var(--line);border-radius:8px;padding:.45em .7em;font-size:.9rem}
#sectionq:focus{outline:2px solid var(--accent);border-color:var(--accent)}
#sectionhits{margin-top:4px;max-height:60vh;overflow-y:auto;background:var(--panel);border:1px solid var(--line);border-radius:8px;display:none}
#sectionhits.open{display:block}
#sectionhits a{display:block;color:var(--ink);text-decoration:none;padding:.4em .7em;font-size:.85rem;border-bottom:1px solid var(--line)}
#sectionhits a:hover,#sectionhits a:focus{background:var(--panel2);color:var(--accent)}
#sectionhits .hit-part{color:var(--muted);font-size:.72rem;display:block}
#sectionhits .hit-count{color:var(--accent2);font-weight:700}
#sectionhits .nohit{padding:.5em .7em;color:var(--muted);font-size:.85rem}

footer{max-width:980px;margin:0 auto 120px;padding:0 20px;color:var(--muted);font-size:.85rem}
@media(min-width:1240px){footer{margin-left:300px}}
"""
PAGE_JS = r"""
</script>
<script>
/* theme-aware chart text/grid colours: resolve at chart-creation time from the
   reader theme (html[data-theme]); the mermaid block re-renders on toggle but
   Chart.js configs are built once per load; the shared reader_controls BEHAVIOR watcher refreshes them on theme toggle (2026-12-31). */
(function(){var M=window.matchMedia?window.matchMedia('(prefers-color-scheme: dark)'):null;
 window.__raDark=function(){var t=document.documentElement.getAttribute('data-theme');return t==='dark'||(t!=='light'&&!!(M&&M.matches));};
 window.__raInk=function(){return window.__raDark()?'#e8ecf5':'#17203a';};
 window.__raMuted=function(){return window.__raDark()?'#9fb0cc':'#5b6a86';};
 window.__raGrid=function(){return window.__raDark()?'#2a3550':'#d6deef';};})();
</script>
<script>

</script>
<script>

(function(){
 try{
  if(!window.Chart) return;
  var ink=getComputedStyle(document.body).color||'#e8ecf5';
  Chart.defaults.color=ink;
  /* Concentration-risk: 2026 capex guidance by operator (Fortune 2026-10-31 compilation) */
  var c1=document.getElementById('p1-conc');
  if(c1){new Chart(c1,{type:'bar',data:{labels:['Amazon','Alphabet','Microsoft','Meta','SpaceX'],datasets:[{label:'2026 capex guidance (USD B)',data:[220,205,170,145,88],backgroundColor:['#5aa9ff','#7ee0a3','#ffcf6b','#ff7d7d','#b48ce8']}]},options:{indexAxis:'y',responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false},title:{display:true,text:'2026 capex guidance by operator (USD B) — reported; shares computed as estimate'}},scales:{x:{title:{display:true,text:'USD billions'}}}}});}
  /* Rack power by generation — floating bars, planning estimates (unverified ranges) */
  var c2=document.getElementById('p1-rackpower');
  if(c2){new Chart(c2,{type:'bar',data:{labels:['A100-era air-cooled rack','H100 HGX air-cooled rack','GB200 NVL72 liquid rack','Rubin NVL144 liquid rack (2026–27)'],datasets:[{label:'Approx rack power range (kW)',data:[[6,10],[8,14],[100,140],[150,250]],backgroundColor:'#7ee0a3'}]},options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false},title:{display:true,text:'Rack power by generation (kW) — planning ESTIMATE ranges, unverified; see Ch 10/Ch 14'}},scales:{y:{title:{display:true,text:'kW per rack (log-ish spread; linear scale)'}}}}});}
  /* ERCOT constraint pressure — reported */
  var c3=document.getElementById('p1-ercot');
  if(c3){new Chart(c3,{type:'bar',data:{labels:['Requested (June 2026)','Approved','Energized'],datasets:[{label:'GW',data:[447,37,9],backgroundColor:['#ff7d7d','#ffcf6b','#7ee0a3']}]},options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false},title:{display:true,text:'ERCOT large-load queue (GW) — reported (requested shown at 420–474 midpoint)'}},scales:{y:{title:{display:true,text:'GW'}}}}});}
  /* TCO teaser pie with visible slice labels + percentages */
  var c4=document.getElementById('p1-tco');
  if(c4){
    var slicePlugin={id:'sliceLabels',afterDatasetsDraw:function(chart){
      var meta=chart.getDatasetMeta(0); if(!meta||!meta.data)return;
      var ds=chart.data.datasets[0].data||[]; var total=ds.reduce(function(a,b){return a+(+b||0)},0)||1;
      var ctx=chart.ctx; ctx.save(); ctx.font='bold 12px system-ui'; ctx.textAlign='center'; ctx.textBaseline='middle';
      meta.data.forEach(function(arc,i){
        var pos=arc.tooltipPosition(); var pct=(100*(+ds[i]||0)/total);
        ctx.fillStyle='#0f1420'; ctx.fillText(chart.data.labels[i]+': '+pct.toFixed(1)+'%',pos.x,pos.y);
      });
      ctx.restore();
    }};
    new Chart(c4,{type:'pie',data:{labels:['Capex amortization','Power & cooling','Network/egress','Operations & compliance','Idle/reserve'],datasets:[{data:[45,30,8,12,5],backgroundColor:['#5aa9ff','#ff7d7d','#ffcf6b','#7ee0a3','#9fb0cc']}]},options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{position:'right'},title:{display:true,text:'Illustrative agentic TCO mix (estimate — planning only; use App E calculator)'}}},plugins:[slicePlugin]});
  }
 }catch(e){ if(window.console)console.warn('part1 charts:',e); }
})();

</script>
<script>
(function(){try{
document.querySelectorAll('table,object').forEach(function(el){
  var p=el.parentElement;
  if(p && p.classList && p.classList.contains('ra-twrap'))return;
  var d=document.createElement('div');d.className='tablewrap ra-twrap';
  d.style.overflowX='auto';d.style.maxWidth='100%';
  el.replaceWith(d);d.appendChild(el);
});
}catch(e){}})();
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

(function(){
 try{
  if(!window.Chart) return;
  var ink=getComputedStyle(document.body).color||'#e8ecf5';
  Chart.defaults.color=ink;
  var slicePlugin={id:'sliceLabels4',afterDatasetsDraw:function(chart){
    var meta=chart.getDatasetMeta(0); if(!meta||!meta.data)return;
    var ds=chart.data.datasets[0].data||[]; var total=ds.reduce(function(a,b){return a+(+b||0)},0)||1;
    var ctx=chart.ctx; ctx.save(); ctx.font='bold 12px system-ui'; ctx.textAlign='center'; ctx.textBaseline='middle';
    meta.data.forEach(function(arc,i){
      var pos=arc.tooltipPosition(); var pct=(100*(+ds[i]||0)/total);
      ctx.fillStyle=(Chart.defaults.borderColor==='#d6deef')?'#17203a':'#0f1420';
      ctx.fillText(chart.data.labels[i]+': '+pct.toFixed(0)+'%',pos.x,pos.y);
    });
    ctx.restore();
  }};
  function pie(id,labels,data,colors,title){
    var el=document.getElementById(id); if(!el)return;
    new Chart(el,{type:'pie',data:{labels:labels,datasets:[{data:data,backgroundColor:colors}]},
      options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{position:'right'},title:{display:true,text:title}}},
      plugins:[slicePlugin]});
  }
  pie('ch4-pie-frontier',['Training bursts','Inference/serving','Sandbox CPU fleet','Network/interconnect','Storage/checkpoints'],[40,30,12,10,8],['#5aa9ff','#7ee0a3','#ffcf6b','#ff7d7d','#9fb0cc'],'Frontier lab planning mix (estimate)');
  pie('ch4-pie-cloud',['Own-silicon inference','Elastic GPU inference','Sandbox/CPU fleet','Network','Storage'],[35,25,15,12,13],['#7ee0a3','#5aa9ff','#ffcf6b','#ff7d7d','#9fb0cc'],'Big cloud planning mix (estimate)');
  pie('ch4-pie-neocloud',['GPU substrate (resale)','Power/cooling fit-out','Network','Financing/reserve','Orchestration software'],[50,20,10,15,5],['#5aa9ff','#ff7d7d','#ffcf6b','#7ee0a3','#9fb0cc'],'Neocloud planning mix (estimate)');
  pie('ch4-pie-byo',['CPU-dense racks','GPU inference node','Facility/power','Spare/ops','Network'],[35,25,20,12,8],['#ffcf6b','#5aa9ff','#ff7d7d','#7ee0a3','#9fb0cc'],'BYO operator planning mix (estimate)');
  pie('ch4-pie-enterprise',['Controls/audit/mandates','Inference nodes','Sandbox fleet','Compliance/residency tooling','Burst cloud reserve'],[30,25,15,20,10],['#7ee0a3','#5aa9ff','#ffcf6b','#ff7d7d','#9fb0cc'],'Self-hosted enterprise planning mix (estimate)');
  // Ch 4 / Segment needs radar chart — qualitative 1-5 judgment scale (estimate, not measured).
  var radarEl=document.getElementById('ch4-radar-needs');
  if(radarEl&&window.Chart){
    var radarDims=['Sandbox CPU density','Memory bandwidth/capacity','Network/interconnect','Storage/checkpoints','Power efficiency ($/W)','Isolation/compliance','Cost flexibility'];
    new Chart(radarEl,{type:'radar',data:{labels:radarDims,datasets:[
      {label:'Frontier labs',data:[3,5,5,4,3,2,2],backgroundColor:'rgba(90,169,255,0.18)',borderColor:'#5aa9ff',pointBackgroundColor:'#5aa9ff'},
      {label:'Big clouds',data:[3,4,4,3,4,3,3],backgroundColor:'rgba(126,224,163,0.16)',borderColor:'#7ee0a3',pointBackgroundColor:'#7ee0a3'},
      {label:'Neoclouds',data:[2,4,3,2,4,2,5],backgroundColor:'rgba(255,125,125,0.14)',borderColor:'#ff7d7d',pointBackgroundColor:'#ff7d7d'},
      {label:'BYO operators',data:[4,3,2,3,4,3,4],backgroundColor:'rgba(255,207,107,0.16)',borderColor:'#ffcf6b',pointBackgroundColor:'#ffcf6b'},
      {label:'Self-hosted enterprises',data:[4,2,2,3,3,5,3],backgroundColor:'rgba(159,176,204,0.16)',borderColor:'#9fb0cc',pointBackgroundColor:'#9fb0cc'}
    ]},options:{responsive:true,maintainAspectRatio:false,
      plugins:{title:{display:true,text:'Ch 4 / Segment needs radar — qualitative 1-5 (estimate; not measured market data)'},
        legend:{position:'right'},
        tooltip:{callbacks:{label:function(ctx){return ctx.dataset.label+': '+ctx.parsed.r+'/5 (judgment, estimate);'}}}}},
      scales:{r:{min:0,max:5,ticks:{stepSize:1,backdropColor:'transparent'},pointLabels:{callback:function(l){return l;}}}}});
  }
 }catch(e){ if(window.console)console.warn('ch4 charts:',e); }
})();

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

(function(){
 try{
  if(!window.Chart) return;
  var ink=getComputedStyle(document.body).color||'#e8ecf5';
  Chart.defaults.color=ink;
  var s1=document.getElementById('ch5-capex-sources');
  if(s1){new Chart(s1,{type:'bar',data:{labels:['Fortune headline (incl. SpaceX)','Fortune combined low','GPU Smith / datacentres band','walnutinvest guidance','io-fund H1 2026 ACTUALS'],datasets:[{label:'USD B',data:[828,700,725,730,301],backgroundColor:['#5aa9ff','#7ee0a3','#ffcf6b','#b48ce8','#ff7d7d']}]},options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false},title:{display:true,text:'2026 AI capex estimates by source — scopes differ (guidance vs actuals; SpaceX in/out)'}},scales:{y:{title:{display:true,text:'USD billions'}}}}});}
  var s2=document.getElementById('ch5-capex-guidance');
  if(s2){new Chart(s2,{type:'bar',data:{labels:['Amazon','Alphabet','Microsoft','Meta','SpaceX'],datasets:[{label:'2026 guidance — low/ceiling (USD B)',data:[220,205,170,145,88],backgroundColor:['#5aa9ff','#7ee0a3','#ffcf6b','#ff7d7d','#9fb0cc']},{label:'Q2 2026 run-rate (walnutinvest)',data:[77.3,51.4,39.4,33.9,null],backgroundColor:'rgba(126,224,163,0.45)'}]},options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{position:'bottom'},title:{display:true,text:'2026 capex guidance by operator (Fortune compilation; Q2 run-rate overlay where tracked)'}},scales:{y:{title:{display:true,text:'USD billions'}}}}});}
  var s3=document.getElementById('ch5-segpie');
  if(s3){
    var slicePlugin={id:'sliceLabels5',afterDatasetsDraw:function(chart){
      var meta=chart.getDatasetMeta(0); if(!meta||!meta.data)return;
      var ds=chart.data.datasets[0].data||[]; var total=ds.reduce(function(a,b){return a+(+b||0)},0)||1;
      var ctx=chart.ctx; ctx.save(); ctx.font='bold 13px system-ui'; ctx.textAlign='center'; ctx.textBaseline='middle';
      meta.data.forEach(function(arc,i){
        var pos=arc.tooltipPosition(); var pct=(100*(+ds[i]||0)/total);
        ctx.fillStyle='#0f1420'; ctx.fillText(chart.data.labels[i]+': '+pct.toFixed(1)+'%',pos.x,pos.y);
      });
      ctx.restore();
    }};
    new Chart(s3,{type:'pie',data:{labels:['Amazon','Alphabet','Microsoft','Meta','SpaceX'],datasets:[{data:[220,205,170,145,88],backgroundColor:['#5aa9ff','#7ee0a3','#ffcf6b','#ff7d7d','#9fb0cc']}]},options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{position:'right'},title:{display:true,text:'2026 capex guidance shares (computed vs $828B Fortune headline)'}},tooltip:{callbacks:{label:function(c){var assumptions=['Amazon ~$220B guidance (Fortune)','Alphabet up to $205B (ceiling)','Microsoft ~$170B (cut on DC delays)','Meta up to $145B','SpaceX up to $88B (per Fortune compilation)'];return c.label+': '+assumptions[c.dataIndex];}}}},plugins:[slicePlugin]});
  }
 }catch(e){ if(window.console)console.warn('ch5 charts:',e); }
})();

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

try{
  const ctx=document.getElementById('ch10-rack-power');
  if(ctx&&window.Chart){
    new Chart(ctx,{type:'bar',data:{
      labels:['Hopper HGX era','GB200 NVL72','GB300 NVL72','Vera Rubin NVL72','Rubin Ultra Kyber (quoted)','Feynman era (class)'],
      datasets:[{label:'Approx rack IT power (kW)',data:[[30,40],[120,130],[132,155],[156,227],[600,600],[1000,1000]],
        backgroundColor:['#5aa9ff','#5aa9ff','#7ee0a3','#ffcf6b','#ff7d7d','#9fb0cc'],borderWidth:0,borderRadius:4}]},
      options:{responsive:true,maintainAspectRatio:false,
        plugins:{title:{display:true,text:'Ch 10 / Rack power by generation (kW, approximate ranges)'},
          legend:{display:false},
          tooltip:{callbacks:{label:function(c){const v=c.raw;return (Array.isArray(v)?(v[0]===v[1]?v[0]+' kW (point/quoted)':v[0]+'–'+v[1]+' kW'):'');}}}},
        scales:{y:{type:'logarithmic',title:{display:true,text:'kW (log scale)'},min:20},x:{ticks:{autoSkip:false,maxRotation:40,minRotation:30}}}}});
  }
}catch(e){console.error('ch10 chart',e);}

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})();
</script>
<script>

(function(){
  document.querySelectorAll('table').forEach(function(t){
    if(t.closest('.ra-twrap,.tablewrap,.scrollmax'))return;
    var d=document.createElement('div');
    d.className='tablewrap ra-twrap scrollmax';
    t.parentNode.insertBefore(d,t);
    d.appendChild(t);
  });
})();

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

try{
  const el=document.getElementById('ch12-scatter');
  if(el&&window.Chart){
    const pts=[
      {x:0.5,y:150,label:'Groq 3 LPU SRAM (~500 MB/pkg, ~150 TB/s) [reported]'},
      {x:4,y:12,label:'Trainium3SR SRAM 4 GB/pkg (bandwidth unverified — plotted at HBM4-stack class for visibility) [estimate]'},
      {x:36,y:2.048,label:'HBM4 JEDEC baseline stack (2 TB/s) [reported]'},
      {x:48,y:3.3,label:'HBM4 Samsung 12-high, up to 3.3 TB/s/stack [reported]'},
      {x:288,y:8,label:'HBM3E GPU (MI355X-class, 8 TB/s total) [reported/computed]'},
      {x:288,y:19.2,label:'Vera Rubin GPU HBM4 (19.2 TB/s; NVIDIA page also says 22) [reported, disputed]'},
      {x:432,y:23.3,label:'AMD MI455X 432 GB HBM4 (up to 23.3 TB/s; some coverage says 19.6) [reported, disputed]'},
      {x:128,y:0.273,label:'DGX Spark unified 128 GB @ 273 GB/s [reported]'},
      {x:128,y:0.256,label:'Strix Halo unified 128 GB @ 256 GB/s [reported]'},
      {x:9000,y:0.614,label:'EPYC 9965 socket DDR5 (up to 9 TB, 614 GB/s/socket) [reported]'},
      {x:9000,y:0.256,label:'CXL pool aggregate (Structera X, 256 GB/s across 4 hosts) [reported]'},
      {x:8000,y:0.014,label:'NVMe tier (~14 GB/s per PCIe5 x4) [estimate arithmetic]'}
    ];
    const frontier=[{x:0.5,y:150},{x:48,y:3.3},{x:432,y:23.3},{x:9000,y:0.614}];
    new Chart(el,{type:'scatter',data:{datasets:[
      {label:'Memory tiers (reported/estimate)',data:pts,backgroundColor:'#5aa9ff',pointRadius:6,pointHoverRadius:9},
      {label:'Pareto frontier (computed — estimate)',data:frontier,showLine:true,borderColor:'#ffcf6b',borderDash:[6,4],pointRadius:0,fill:false}
    ]},options:{responsive:true,maintainAspectRatio:false,
      plugins:{title:{display:true,text:'Ch 12 / Bandwidth vs capacity (log-log) with Pareto frontier'},
        tooltip:{callbacks:{label:function(c){return c.datasetIndex===0?c.raw.label:'';}}}},
      scales:{
        x:{type:'logarithmic',title:{display:true,text:'Capacity (GB, log)'},min:0.2,max:20000},
        y:{type:'logarithmic',title:{display:true,text:'Bandwidth (TB/s, log)'},min:0.005,max:500}}}});
  }
}catch(e){console.error('ch12 chart',e);}

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

/* Ch 15 charts — defensive, non-fatal */
try{
  if (window.Chart){
    (function(){
      var el=document.getElementById('ch15-density-chart');
      if(!el) return;
      new Chart(el.getContext('2d'),{
        type:'bar',
        data:{
          labels:['Intel Xeon 6+ Clearwater Forest\n(16x2-socket 1U nodes)','AMD EPYC 9965 Turin Dense\n(16x2-socket 1U nodes)'],
          datasets:[
            {label:'Cores per rack (estimate)',data:[9216,6144],backgroundColor:'#5aa9ff'},
            {label:'Hardware threads per rack (estimate)',data:[9216,12288],backgroundColor:'#7ee0a3'}
          ]
        },
        options:{
          responsive:true,maintainAspectRatio:false,
          plugins:{
            title:{display:true,text:'Ch 15 / Design E density chart — planning arithmetic (estimate), CPU specs reported 2026-12-08',color:__raInk()},
            legend:{labels:{color:__raInk()}},
            tooltip:{callbacks:{afterLabel:function(ctx){return ctx.dataset.label+' — planning arithmetic from reported socket specs';}}}
          },
          scales:{
            x:{ticks:{color:__raMuted()},grid:{color:__raGrid()}},
            y:{ticks:{color:__raMuted()},grid:{color:__raGrid()},title:{display:true,text:'cores / threads per rack',color:__raMuted()}}
          }
        }
      });
    })();
    (function(){
      var el=document.getElementById('ch15-hbm-chart');
      if(!el) return;
      new Chart(el.getContext('2d'),{
        type:'bar',
        data:{
          labels:['NVIDIA Rubin GPU (NVL144)','AMD MI455X (Helios)','Google TPU Ironwood','AWS Trainium3'],
          datasets:[
            {label:'HBM capacity per accelerator (GB)',data:[288,432,192,144],backgroundColor:'#5aa9ff',yAxisID:'y'},
            {label:'Memory bandwidth per accelerator (TB/s)',data:[22,null,7.37,4.9],backgroundColor:'#ffcf6b',yAxisID:'y1'}
          ]
        },
        options:{
          responsive:true,maintainAspectRatio:false,
          plugins:{
            title:{display:true,text:'Ch 15 / HBM per accelerator — reported figures (MI455X 432 GB by arithmetic; per-GPU bandwidth figures differ across AMD docs — see Design F)',color:__raInk()},
            legend:{labels:{color:__raInk()}},
            tooltip:{callbacks:{afterLabel:function(ctx){
              if(ctx.datasetIndex===1&&ctx.dataIndex===1) return 'MI455X per-GPU bandwidth: 19.6 vs 23.3 TB/s figures differ across AMD documents — unverified';
              return '';
            }}}
          },
          scales:{
            x:{ticks:{color:__raMuted()},grid:{color:__raGrid()}},
            y:{position:'left',ticks:{color:__raMuted()},grid:{color:__raGrid()},title:{display:true,text:'GB per accelerator',color:__raMuted()}},
            y1:{position:'right',ticks:{color:__raMuted()},grid:{drawOnChartArea:false},title:{display:true,text:'TB/s per accelerator',color:__raMuted()}}
          }
        }
      });
    })();
  }
}catch(e){ if(window.console&&console.warn) console.warn('Ch 15 charts failed:',e); }

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

/* Ch 16 charts — defensive, non-fatal */
try{
  if (window.Chart){
    (function(){
      var el=document.getElementById('ch16-token-chart');
      if(!el) return;
      new Chart(el.getContext('2d'),{
        type:'bar',
        data:{
          labels:['Customer-service agent','Coding agent','Computer-use / browser','Data-analyst agent','Deep-research swarm','Long-context RAG'],
          datasets:[{
            label:'Typical input:output token ratio (judgment, estimate)',
            data:[3,15,8,5,40,80],
            backgroundColor:['#7ee0a3','#5aa9ff','#ffcf6b','#5aa9ff','#ff7d7d','#ff7d7d']
          }]
        },
        options:{
          indexAxis:'y',
          responsive:true,maintainAspectRatio:false,
          plugins:{
            title:{display:true,text:'Ch 16 / Token pattern chart — typical input:output ratio by family (judgment, estimate — not measured)',color:__raInk()},
            legend:{labels:{color:__raInk()}},
            tooltip:{callbacks:{afterLabel:function(ctx){return 'Judgment figure (estimate); actual ratios vary widely by harness and context policy';}}}
          },
          scales:{
            x:{type:'logarithmic',ticks:{color:__raMuted()},grid:{color:__raGrid()},title:{display:true,text:'input : output token ratio (log)',color:__raMuted()}},
            y:{ticks:{color:__raMuted()},grid:{color:__raGrid()}}
          }
        }
      });
    })();
    (function(){
      // Ch 16 / Session-memory stacked chart — illustrative per-session private state (GB, estimate)
      var el=document.getElementById('ch16-session-memory-stack');
      if(!el) return;
      var ink=(function(){try{return getComputedStyle(document.body).color||'#e8ecf5';}catch(e){return '#e8ecf5';}})();
      new Chart(el.getContext('2d'),{
        type:'bar',
        data:{
          labels:['Customer-service agent','Coding agent','Computer-use / browser','Data-analyst agent','Deep-research swarm','Long-context RAG'],
          datasets:[
            {label:'KV cache per session (GB, estimate)',data:[0.5,4,2,1,8,16],backgroundColor:'#5aa9ff',stack:'mem'},
            {label:'Sandbox / tool state (GB, estimate)',data:[0.5,4,2,4,1,0.5],backgroundColor:'#7ee0a3',stack:'mem'},
            {label:'Snapshot reserve (GB, estimate)',data:[0.5,4,2,2,4,1],backgroundColor:'#ffcf6b',stack:'mem'}
          ]
        },
        options:{
          responsive:true,maintainAspectRatio:false,
          plugins:{
            title:{display:true,text:'Ch 16 / Session-memory budget — illustrative per-session private state, GB (estimate; not measured)',color:ink},
            legend:{labels:{color:ink}},
            tooltip:{callbacks:{
              label:function(ctx){return ctx.dataset.label+': '+ctx.parsed.y.toFixed(1)+' GB';},
              afterBody:function(items){return 'Illustrative planning arithmetic (estimate); model weights are a shared per-replica floor, not per-session.';}
            }}
          },
          scales:{
            x:{stacked:true,ticks:{color:__raMuted()},grid:{color:__raGrid()}},
            y:{stacked:true,beginAtZero:true,ticks:{color:__raMuted()},grid:{color:__raGrid()},title:{display:true,text:'GB per session (private state only)',color:__raMuted()}}
          }
        }
      });
    })();
  }
}catch(e){ if(window.console&&console.warn) console.warn('Ch 16 charts failed:',e); }

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

/* Ch 17 charts + mermaid re-render — defensive, non-fatal */
try{
  if (window.Chart){
    (function(){
      var el=document.getElementById('ch17-startup-chart');
      if(!el) return;
      new Chart(el.getContext('2d'),{
        type:'bar',
        data:{
          labels:['Bare metal (est.)','Container/runc (est.)','Kata container-in-VM (est.)','gVisor (est.)','microVM cold boot (reported <125 ms)','microVM snapshot restore (3rd-party, tens of ms)','WASM instantiate (est.)'],
          datasets:[{
            label:'Cold-start / resume time (ms, log scale)',
            data:[120000,2000,1000,500,125,30,1],
            backgroundColor:['#ff7d7d','#ffcf6b','#ffcf6b','#5aa9ff','#7ee0a3','#7ee0a3','#5aa9ff']
          }]
        },
        options:{
          responsive:true,maintainAspectRatio:false,
          plugins:{
            title:{display:true,text:'Ch 17 / Cold-start by isolation tier — log scale; provenance per bar in the isolation tiers table',color:__raInk()},
            legend:{display:false},
            tooltip:{callbacks:{label:function(ctx){return ctx.parsed.y.toLocaleString()+' ms (see table for reported vs estimate)';}}}
          },
          scales:{
            x:{ticks:{color:__raMuted(),maxRotation:60,minRotation:45},grid:{color:__raGrid()}},
            y:{type:'logarithmic',ticks:{color:__raMuted()},grid:{color:__raGrid()},title:{display:true,text:'milliseconds (log)',color:__raMuted()}}
          }
        }
      });
    })();
  }
}catch(e){ if(window.console&&console.warn) console.warn('Ch 17 charts failed:',e); }
/* Mermaid re-render removed: the skeleton's mermaid.initialize({startOnLoad:true})
   already processes every pre.mermaid block on DOMContentLoaded. Re-running
   mermaid.run/init here fired during parsing (before startOnLoad marked nodes),
   causing double-processing and an unhandled internal promise rejection
   ("Uncaught (in promise) #<Object>"). No fragment injects mermaid after load,
   so the defensive re-render was redundant. */

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

/* Ch 18 / Concurrency scaling chart — illustrative estimate, planning arithmetic */
(function(){
  try{
    if(typeof Chart==='undefined')return;
    var ctx=document.getElementById('ch18ScalingChart');
    if(!ctx)return;
    new Chart(ctx,{
      type:'line',
      data:{
        labels:['1','2','4','8','16','32','64'],
        datasets:[{
          label:'Wall-clock speedup vs 1 worker (estimate, sub-linear)',
          data:[1,1.9,3.4,5.8,9.5,14,18],
          borderColor:'#5aa9ff',
          backgroundColor:'rgba(90,169,255,.15)',
          fill:true,
          tension:.25,
          pointRadius:4
        }]
      },
      options:{
        responsive:true,
        maintainAspectRatio:false,
        plugins:{
          legend:{labels:{color:__raMuted(),font:{size:12}}},
          tooltip:{callbacks:{label:function(c){return c.parsed.y.toFixed(1)+'× speedup at '+c.label+' concurrent workers (estimate)';}}}
        },
        scales:{
          x:{title:{display:true,text:'Concurrent workers (fan-out width)',color:__raMuted()},ticks:{color:__raMuted()}},
          y:{title:{display:true,text:'Speedup vs single agent (×)',color:__raMuted()},ticks:{color:__raMuted()},beginAtZero:true}
        }
      }
    });
  }catch(e){console.error('ch18 chart failed',e);}
})();

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

(function(){
try{
  if(!window.Chart) return;
  /* Inline plugin: draw percentage labels on pie slices */
  var pctPlugin={id:'ch19pct',afterDatasetsDraw:function(chart){
    var ctx=chart.ctx;var meta=chart.getDatasetMeta(0);
    var data=chart.data.datasets[0].data;var total=data.reduce(function(a,b){return a+b;},0)||1;
    meta.data.forEach(function(arc,i){
      var mid=(arc.startAngle+arc.endAngle)/2;
      var r=((arc.outerRadius||0)+(arc.innerRadius||0))/2||((arc.outerRadius||60)*0.62);
      var x=arc.x+Math.cos(mid)*r*0.75, y=arc.y+Math.sin(mid)*r*0.75;
      ctx.save();ctx.fillStyle='#fff';ctx.font='bold 12px system-ui,sans-serif';ctx.textAlign='center';ctx.textBaseline='middle';
      ctx.shadowColor='rgba(0,0,0,.7)';ctx.shadowBlur=3;
      ctx.fillText((data[i]/total*100).toFixed(0)+'%',x,y);ctx.restore();
    });
  }};
  Chart.register(pctPlugin);
  var colors=['#5aa9ff','#7ee0a3','#ffcf6b','#ff7d7d','#b48cff','#6bd6e0','#f0a6ff'];
  function pie(id,labels,values,captionNote){
    var el=document.getElementById(id);if(!el)return;
    new Chart(el.getContext('2d'),{
      type:'pie',
      data:{labels:labels,datasets:[{data:values,backgroundColor:colors,borderColor:'rgba(0,0,0,.35)',borderWidth:1}]},
      options:{responsive:true,maintainAspectRatio:false,
        plugins:{
          legend:{position:'right',labels:{color:__raInk(),font:{size:12},boxWidth:14}},
          tooltip:{callbacks:{label:function(c){var t=c.dataset.data.reduce(function(a,b){return a+b;},0)||1;return c.label+': '+c.parsed+'% of active time';}}}
        }
      }
    });
  }
  pie('ch19-coding-pie',
    ['Context gathering (est.)','Reproduce failing state (est.)','Patch generation (est.)','Test execution (est.) — BOTTLENECK','PR prep + summary (est.)'],
    [10,20,25,30,15]);
  pie('ch19-research-pie',
    ['Subquery decomposition (est.)','Parallel search+read fan-out (est.) — PARALLEL stage','Merge / dedupe (est.)','Missing-source retry loop (est.)','Citation check + synthesis (est.)'],
    [5,55,15,15,10]);
  pie('ch19-service-pie',
    ['Intent + entity understanding (est.)','Residency / policy check (est.)','Knowledge retrieval (est.)','Answer / action generation (est.)','Verification + confirmation (est.)','Post-resolution QA (est.)'],
    [10,5,15,30,25,15]);
  pie('ch19-compliance-pie',
    ['Alert triage (est.)','Evidence gathering (est.) — BOTTLENECK','Adversarial review (est.)','Case report + control mapping (est.)','Audit logging (est.)'],
    [20,30,25,15,10]);
  pie('ch19-computeruse-pie',
    ['Capture: screenshot/DOM (est.)','Model: decide action (est.) — BOTTLENECK','Execute: click/type (est.)','Verify / self-heal retry (est.)'],
    [20,45,15,20]);
  pie('ch19-analyst-pie',
    ['Query interpretation (est.)','Code gen + sandbox execution (est.) — BOTTLENECK','Validation (est.)','Chart + report (est.)'],
    [15,40,20,25]);
}catch(e){console.warn('ch19 charts failed:',e);}
})();

</script>
<script>

/* re-color charts when the theme toggles (B1: charts sampled theme at load) */
try{
  if(window.Chart){
    var __recolor=function(){
      var t=document.documentElement.getAttribute('data-theme');
      var dark=t==='dark'||(t!=='light'&&window.matchMedia&&window.matchMedia('(prefers-color-scheme: dark)').matches);
      var ink=dark?'#e8ecf5':'#17203a', mut=dark?'#9fb0cc':'#5b6a86', grid=dark?'#2a3550':'#d6deef';
      if(window.__raInk){ink=window.__raInk();mut=window.__raMuted();grid=window.__raGrid();}
      Chart.defaults.color=ink; Chart.defaults.borderColor=grid;
      document.querySelectorAll('canvas').forEach(function(cv){
        var ch=Chart.getChart(cv); if(!ch||!ch.options) return;
        var pl=ch.options.plugins||{};
        if(pl.title){pl.title.color=ink;}
        if(pl.legend&&pl.legend.labels){pl.legend.labels.color=ink;}
        Object.keys(ch.options.scales||{}).forEach(function(k){
          var sc=ch.options.scales[k];
          if(sc.ticks){sc.ticks.color=mut;}
          if(sc.grid){sc.grid.color=grid;}
          if(sc.title){sc.title.color=mut;}
        });
        try{ch.update('none');}catch(e){}
      });
    };
    new MutationObserver(__recolor).observe(document.documentElement,
      {attributes:true,attributeFilter:['data-theme']});
  }
}catch(e){}
</script>

<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

try {
  const ctx = document.getElementById('ch23-fleet-mix');
  if (ctx && window.Chart) {
    new Chart(ctx, {
      type: 'bar',
      data: {
        labels: ['Frontier labs', 'Hyperscalers', 'Neoclouds', 'Self-hosted enterprises'],
        datasets: [
          { label: 'NVIDIA accelerators (%)', data: [60, 70, 88, 80], backgroundColor: 'rgba(118, 255, 123, 0.6)' },
          { label: 'AMD accelerators (%)', data: [30, 20, 12, 10], backgroundColor: 'rgba(255, 99, 132, 0.6)' },
          { label: 'Custom silicon (%)', data: [15, 10, 0, 10], backgroundColor: 'rgba(255, 206, 86, 0.6)' }
        ]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        scales: { x: { stacked: true }, y: { stacked: true, beginAtZero: true, max: 100 } },
        plugins: { title: { display: true, text: 'Accelerator vendor mix by segment (estimate)' } }
      }
    });
  }
} catch (e) { console.error('Ch 23 fleet mix chart error:', e); }

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

try {
  const ctx = document.getElementById('ch25-multiplier');
  if (ctx && window.Chart) {
    new Chart(ctx, {
      type: 'bar',
      data: {
        labels: [
          'NVIDIA Rubin 3.3x GB300 (headline)',
          'Groq 3 LPU bandwidth vs Rubin HBM',
          'AWS "2.3x efficiency vs x86"',
          'Trainium3SR 5x vs Trainium3',
          'AMD MI455X bandwidth (23.3 vs 19.6 TB/s)',
          'DDR5 price inflation (Oct25→Sep26)',
          'HBM ASP YoY (2027F)',
          'CoreWeave revenue growth YoY'
        ],
        datasets: [{
          label: 'Headline / conservative multiplier (log scale)',
          data: [3.3, 6.8, 2.3, 5.0, 1.19, 5.5, 2.2, 2.1],
          backgroundColor: [
            'rgba(90,169,255,0.7)','rgba(126,224,163,0.7)','rgba(255,207,107,0.7)',
            'rgba(255,125,125,0.7)','rgba(90,169,255,0.5)','rgba(126,224,163,0.5)',
            'rgba(255,207,107,0.5)','rgba(255,125,125,0.5)'
          ]
        }]
      },
      options: {
        indexAxis: 'y',
        responsive: true,
        maintainAspectRatio: false,
        scales: { x: { type: 'logarithmic', min: 0.5, title: { display: true, text: 'Multiplier (headline ÷ conservative, log scale)' } } },
        plugins: {
          title: { display: true, text: 'Headline vs most conservative defensible reading (estimate — writer-computed ratios from reported figures)' },
          tooltip: { callbacks: { label: (c) => c.parsed.x + 'x' } }
        }
      }
    });
  }
} catch (e) { console.error('Ch 25 multiplier chart error:', e); }

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

try {
  const ctx = document.getElementById('ch29-risk-bubble');
  if (ctx && window.Chart) {
    // x = likelihood ordinal (1 low, 2 med-low, 3 medium, 4 med-high, 5 high), y = impact ordinal (1 minor .. 5 severe)
    // Deterministic de-overlap (layout only; ordinal encoding unchanged): points sharing a
    // (likelihood x impact) cell are offset by a seeded amount so each stays hit-testable.
    // Offsets are stable constants (not random), so regenerations are byte-identical.
    const pts = [
      {x:2.55, y:5.2, r:14, label:'1. Bubble burst'},
      {x:3.45, y:4.8, r:13, label:'2. Credit crunch'},
      {x:4, y:3, r:11, label:'3. Local-AI demand destruction'},
      {x:3, y:4, r:12, label:'4. Efficiency shock'},
      {x:4, y:4, r:13, label:'5. Export/supply shock'},
      {x:5, y:4, r:14, label:'6. Power/grid failure (constrained mkts)'},
      {x:3, y:3, r:10, label:'7. Regulatory shock'}
    ];
    new Chart(ctx, {
      type: 'bubble',
      data: {
        datasets: [{
          label: 'Scenario (estimate — judgmental ordinals, not probabilities)',
          data: pts,
          backgroundColor: pts.map((_, i) => ['rgba(90,169,255,0.55)','rgba(255,125,125,0.55)','rgba(126,224,163,0.55)','rgba(255,207,107,0.55)','rgba(199,125,255,0.55)','rgba(255,160,90,0.55)','rgba(160,170,190,0.55)'][i]),
          borderColor: 'rgba(255,255,255,0.35)',
          borderWidth: 1
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        scales: {
          x: { min: 0.5, max: 5.5, ticks: { stepSize: 1, callback: (v) => ({1:'Low',2:'Med-low',3:'Medium',4:'Med-high',5:'High'}[v] || '') }, title: { display: true, text: 'Judgmental likelihood (24-month horizon) — estimate' } },
          y: { min: 0.5, max: 5.5, ticks: { stepSize: 1, callback: (v) => ({1:'Minor',2:'Moderate',3:'Major',4:'Severe',5:'Catastrophic'}[v] || '') }, title: { display: true, text: 'Impact on rack plans / balance sheets' } }
        },
        plugins: {
          title: { display: true, text: 'Catastrophic scenarios: likelihood vs impact (bubble size = severity judgment; all estimate-tagged)' },
          tooltip: { callbacks: { label: (c) => c.raw.label + ' — likelihood ' + c.raw.x + '/5, impact ' + c.raw.y + '/5 (estimate)' } }
        }
      }
    });
  }
} catch (e) { console.error('Ch 29 bubble chart error:', e); }

</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>
(function(){function raTwrapGo(){try{document.querySelectorAll("table").forEach(function(t){if(t.closest(".ra-twrap"))return;var w=document.createElement("div");w.className="tablewrap ra-twrap";w.style.overflowX="auto";w.style.maxWidth="100%";t.parentNode.insertBefore(w,t);w.appendChild(t);});}catch(e){}}if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",raTwrapGo);else raTwrapGo();})()
</script>
<script>

/* ---------- Outline sidebar ---------- */
(function(){
  const nav=document.getElementById('outline'),btn=document.getElementById('outline-toggle');
  let lastPart=null;
  document.querySelectorAll('main section.chapter').forEach(sec=>{
    const part=sec.getAttribute('data-part');
    if(part&&part!==lastPart){const a=document.createElement('a');a.href='#'+sec.id;a.className='part';a.textContent=part;nav.appendChild(a);lastPart=part;}
    const h2=sec.querySelector('h2');const a=document.createElement('a');a.href='#'+sec.id;a.textContent=h2?h2.textContent:sec.id;nav.appendChild(a);
  });
  function toggle(){const open=nav.classList.toggle('open');btn.setAttribute('aria-expanded',open);}
  btn.addEventListener('click',toggle);
  nav.addEventListener('click',e=>{if(e.target.tagName==='A'&&window.innerWidth<1200)nav.classList.remove('open');});
})();

/* ---------- Shared detail bar for interactive elements ---------- */
(function(){
  const bar=document.getElementById('detail-bar');
  function show(el){const t=el.getAttribute('data-detail')||el.querySelector('.card-detail')?.textContent||'';if(!t)return;bar.innerHTML=t.replace(/<(?!\/?a\b)/g,'&lt;');bar.classList.add('visible');}
  function hide(){bar.classList.remove('visible');}
  document.addEventListener('mouseover',e=>{const c=e.target.closest('[data-detail]');if(c)show(c);});
  document.addEventListener('mouseout',e=>{if(e.target.closest('[data-detail]'))hide();});
  document.addEventListener('focusin',e=>{const c=e.target.closest('[data-detail]');if(c)show(c);});
  document.addEventListener('focusout',hide);
  document.addEventListener('click',e=>{const c=e.target.closest('.card[data-detail]');if(c){show(c);c.setAttribute('aria-expanded','true');}});
})();

/* ---------- Evidence tag helper: writer fragments may use class="tag tag-reported" etc. ---------- */


/* ---------- Mermaid init (theme-aware: follows the reader theme switcher and
   re-renders every diagram when data-theme changes; the .mermaid container
   background is var(--panel2) in PAGE_CSS so it follows the theme too) ---------- */
(function(){
  if(!window.mermaid) return;
  function darkNow(){
    var t=document.documentElement.getAttribute('data-theme');
    if(t==='dark')return true;
    if(t==='light')return false;
    try{return !!(window.matchMedia&&window.matchMedia('(prefers-color-scheme: dark)').matches);}catch(e){return false;}
  }
  function themeName(){return darkNow()?'dark':'default';}
  /* keep each diagram's source so a theme toggle can re-render it */
  document.querySelectorAll('pre.mermaid,div.mermaid').forEach(function(el){
    if(!el.hasAttribute('data-mermaid-src')) el.setAttribute('data-mermaid-src', el.textContent);
  });
  try{mermaid.initialize({startOnLoad:true,theme:themeName()});}catch(e){}
  var last=themeName();
  try{
    new MutationObserver(function(){
      var t=themeName();
      if(t===last)return;
      last=t;
      try{
        mermaid.initialize({startOnLoad:false,theme:t});
        var nodes=[].slice.call(document.querySelectorAll('pre.mermaid,div.mermaid'));
        nodes.forEach(function(el){
          var src=el.getAttribute('data-mermaid-src');
          if(src!=null){el.innerHTML=src;el.removeAttribute('data-processed');}
        });
        if(typeof mermaid.run==='function')mermaid.run({nodes:nodes});
        else if(typeof mermaid.init==='function')mermaid.init(undefined,nodes);
      }catch(e){if(window.console)console.warn('mermaid re-theme:',e);}
    }).observe(document.documentElement,{attributes:true,attributeFilter:['data-theme']});
  }catch(e){}
})();

/* ---------- Document-wide live search (REPORTING.md) ---------- */
(function(){
  var q=document.getElementById('sectionq'),hits=document.getElementById('sectionhits');
  if(!q||!hits)return;
  var secs=Array.prototype.slice.call(document.querySelectorAll('main section.chapter'));
  var index=secs.map(function(sec){
    var h2=sec.querySelector('h2');
    var part=sec.getAttribute('data-part')||'';
    return {id:sec.id,title:h2?h2.textContent:sec.id,part:part,text:(sec.textContent||'').toLowerCase()};
  });
  function esc(s){return s.replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];});}
  function jump(id){
    var sec=document.getElementById(id);
    if(!sec)return;
    sec.scrollIntoView({behavior:'smooth',block:'start'});
    try{history.replaceState(null,'','#'+id);}catch(e){location.hash=id;}
    sec.setAttribute('tabindex','-1');sec.focus({preventScroll:true});
    hits.classList.remove('open');hits.innerHTML='';q.value='';
  }
  function render(list){
    if(!list.length){hits.innerHTML='<div class="nohit">No matching sections.</div>';hits.classList.add('open');return;}
    hits.innerHTML=list.slice(0,25).map(function(r){
      return '<a href="#'+r.id+'" role="option" data-id="'+r.id+'">'+
        (r.part?'<span class="hit-part">'+esc(r.part)+'</span>':'')+
        esc(r.title)+' <span class="hit-count">('+r.count+'×)</span></a>';
    }).join("");
    hits.classList.add('open');
  }
  function search(){
    var term=q.value.trim().toLowerCase();
    if(term.length<2){hits.classList.remove('open');hits.innerHTML='';return;}
    var terms=term.split(/\s+/);
    var list=index.map(function(r){
      var c=0,i=-1;
      while((i=r.text.indexOf(terms[0],i+1))!==-1){c++;i+=terms[0].length;}
      terms.slice(1).forEach(function(t){var j=-1;while((j=r.text.indexOf(t,j+1))!==-1){c++;j+=t.length;}});
      return {id:r.id,title:r.title,part:r.part,count:c};
    }).filter(function(r){return r.count>0;}).sort(function(a,b){return b.count-a.count;});
    render(list);
  }
  var t=null;
  q.addEventListener('input',function(){clearTimeout(t);t=setTimeout(search,120);});
  q.addEventListener('keydown',function(e){
    if(e.key==='Enter'){var first=hits.querySelector('a');if(first){e.preventDefault();jump(first.getAttribute('data-id'));}}
    else if(e.key==='Escape'){hits.classList.remove('open');hits.innerHTML='';q.value='';}
  });
  hits.addEventListener('click',function(e){
    var a=e.target.closest('a[data-id]');
    if(a){e.preventDefault();jump(a.getAttribute('data-id'));}
  });
  document.addEventListener('click',function(e){
    if(!e.target.closest('#search-bar')){hits.classList.remove('open');}
  });
})();
"""
CHROME = r"""<div id="search-bar" role="search">
  <input id="sectionq" type="search" placeholder="Search sections…" aria-label="Search all sections" autocomplete="off">
  <div id="sectionhits" role="listbox" aria-label="Search results"></div>
</div>
<button id="outline-toggle" aria-controls="outline" aria-expanded="false">☰ Outline</button>
<div id="ai-notice" role="note">⚠ AI generated — may contain mistakes. All claims tagged reported / estimate / unverified.</div>
<div id="detail-bar" role="status" aria-live="polite"></div>"""
SRCS = ['https://cdn.jsdelivr.net/npm/chart.js@4.4.7/dist/chart.umd.min.js', 'https://cdn.jsdelivr.net/npm/mermaid@10/dist/mermaid.min.js']
TITLE = "Agentic ecosystem deep dive — MagicNUC — qwen4-35b-a3b — 2026-12-08"
NAV = "Ecosystem chapters"
SUB = "Market forces, workloads, KV/memory, networking, fleets, power."
SOURCES = os.path.join(BASE, "sources")

# --- markdown-headings-inside-raw-HTML absorption (user report: 167 literal
# "###" leaked into the rendered page) --------------------------------------
# Many sources embed "### Title" headings mid-line inside raw-HTML card blocks
# (<div class="card" ...>### Title<div class="small">…</div></div>). pagegen
# passes raw-HTML lines through verbatim, so the "###" markers stayed visible
# text. Convert each mid-line "### " marker on a raw-HTML line into a proper
# <h4>: open after the marker, close before the next block-level tag, a
# '**bold**' run, or end of line — inline tags (<span class="tag">…) stay
# inside the heading so evidence chips keep their styling.
_BLOCKISH_RE = re.compile(
    r"<\s*/?\s*(?:div|p|br|hr|table|thead|tbody|tfoot|tr|td|th|caption|ul|ol|li|"
    r"blockquote|pre|figure|figcaption|section|article|aside|header|footer|nav|main|"
    r"h[1-6]|details|summary|form|fieldset|legend|label|input|button|select|option|"
    r"textarea|iframe|video|audio|canvas|img|colgroup|col)\b")


def _h4ify_line(line):
    """Rewrite every '### ' heading marker embedded in a raw-HTML line as <h4>."""
    out, pos = [], 0
    while True:
        i = line.find("###", pos)
        if i < 0:
            out.append(line[pos:])
            break
        out.append(line[pos:i])
        rest = line[i + 3:]
        m = re.match(r"[ \t]+", rest)
        lead = m.end() if m else 0
        body = rest[lead:]
        ends = []
        bm = _BLOCKISH_RE.search(body)
        if bm:
            ends.append(bm.start())
        bm2 = body.find("**")
        if bm2 >= 0:
            ends.append(bm2)
        end = min(ends) if ends else len(body)
        out.append('<h4 class="card-h">' + body[:end].rstrip() + "</h4>")
        pos = i + 3 + lead + end
    return "".join(out)


def absorb_md_headings(text):
    """Apply _h4ify_line to every raw-HTML line (lines whose first char is '<')."""
    return "\n".join(_h4ify_line(ln) if ln.lstrip().startswith("<") and "###" in ln
                     else ln for ln in text.split("\n"))


def main():
    files = sorted(f for f in os.listdir(SOURCES) if f.endswith(".md"))
    if not files:
        raise SystemExit(f"no sources in {SOURCES}")
    secs = []
    for fn in files:
        slug = fn.split("-", 1)[1][:-3]
        text = absorb_md_headings(open(os.path.join(SOURCES, fn), encoding="utf-8").read())
        m = re.search(r"(?m)^#\s+(.+?)\s*$", text)
        label = m.group(1) if m else slug
        secs.append((slug, label, pg.md_to_html(text)))
    pg.build(BASE, TITLE, NAV, SUB, secs, family="book",
             css=PAGE_CSS, scripts=PAGE_JS, extra_body=CHROME, srcs=SRCS)
    print(f"wrote {os.path.basename(BASE)}/index.html from {len(secs)} sources")


if __name__ == "__main__":
    main()
