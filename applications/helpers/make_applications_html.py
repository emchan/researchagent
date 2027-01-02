#!/usr/bin/env python3
"""Thin generator: renders <subproject>/sources/*.md into index.html via pagegen."""
import os
import re
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(BASE))
import pagegen as pg

PAGE_CSS = r"""
.backlink{margin:8px 0 12px}.backlink a{font-weight:600}
:root{
  --bg:#f6f8fc; --panel:#ffffff; --panel2:#eef2fa; --ink:#17203a; --muted:#4a5a7a;
  --accent:#0b63d6; --accent2:#0e7a41; --warn:#8a6d00; --bad:#b3261e; --line:#d6deef;
  --chip-reported:#1a6b1a; --chip-estimate:#7a5ea8; --chip-unverified:#b00020;
}
@media (prefers-color-scheme: dark){
  :root{ --bg:#f6f8fc; --panel:#ffffff; --panel2:#1e2740; --ink:#17203a; --muted:#4a5a7a;
    --accent:#0b63d6; --accent2:#7ee0a3; --warn:#ffcf6b; --bad:#ff7d7d; --line:#d6deef; }
}
*{box-sizing:border-box}
html{scroll-behavior:smooth}
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;background:var(--bg);color:var(--ink);line-height:1.55;font-size:16px}
a{color:var(--accent)}
header.book{padding:28px 20px 6px;max-width:1080px;margin:0 auto}
header.book h1{font-size:1.85rem;margin:0 0 .3em}
header.book .meta{color:var(--muted);font-size:.9rem}
main{max-width:1080px;margin:0 auto;padding:8px 20px 160px}
section{background:var(--panel);border:1px solid var(--line);border-radius:12px;padding:18px 22px;margin:22px 0;scroll-margin-top:64px}
section>h2{margin-top:0;font-size:1.35rem;border-bottom:2px solid var(--line);padding-bottom:.35em}
h3{font-size:1.08rem;margin:1.15em 0 .4em}
p{margin:.6em 0}
table{border-collapse:collapse;width:100%;margin:.8em 0;font-size:.9rem}
caption{caption-side:top;text-align:left;font-weight:600;padding:.4em 0;color:var(--muted)}
th,td{border:1px solid var(--line);padding:.4em .55em;text-align:left;vertical-align:top}
th{background:var(--panel2);cursor:pointer;user-select:none}
th:hover{color:var(--accent)}
th .arrow{font-size:.75em;opacity:.7}
tr:nth-child(even) td{background:color-mix(in srgb,var(--panel2) 45%,transparent)}
.tag{display:inline-block;font-size:.7rem;font-weight:700;letter-spacing:.03em;border-radius:999px;padding:.1em .55em;color:#fff;vertical-align:middle;white-space:nowrap}
.tag-reported{background:var(--chip-reported)}
.tag-estimate{background:var(--chip-estimate)}
.tag-unverified{background:var(--chip-unverified)}
.figure-label{display:block;font-size:.78rem;font-weight:700;color:var(--muted);text-transform:uppercase;letter-spacing:.06em;margin:.9em 0 .25em}
.chart-wrap{position:relative;width:100%;max-width:860px;margin:.6em auto;background:var(--panel2);border:1px solid var(--line);border-radius:10px;padding:12px}
.cards{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:12px;margin:.8em 0}
.card{background:var(--panel2);border:1px solid var(--line);border-radius:10px;padding:12px 14px;cursor:pointer;transition:transform .12s,box-shadow .12s}
.card:hover,.card:focus{transform:translateY(-2px);box-shadow:0 4px 14px rgba(0,0,0,.18);outline:2px solid var(--accent)}
.card h4{margin:.1em 0 .3em;font-size:1rem}
.card .small{color:var(--muted);font-size:.85rem}
.takeaways{border:2px solid var(--line);border-radius:10px;padding:12px 16px;margin:1em 0;background:color-mix(in srgb,var(--panel2) 60%,transparent)}
.takeaways strong{display:block;margin-bottom:.3em}
pre{background:var(--panel2);border:1px solid var(--line);border-radius:8px;padding:.8em 1em;overflow-x:auto;font-size:.85rem;line-height:1.45}
code{font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace}
.kw{color:var(--accent);font-weight:600}.str{color:var(--accent2)}.num{color:var(--bad)}.cmt{color:var(--muted);font-style:italic}
#outline-toggle{position:fixed;top:10px;left:10px;z-index:1200;background:var(--accent);color:#fff;border:0;border-radius:8px;padding:.5em .8em;font-weight:700;cursor:pointer}
nav#outline{position:fixed;top:0;left:0;bottom:0;width:290px;background:var(--panel);border-right:1px solid var(--line);padding:56px 10px 90px;overflow-y:auto;transform:translateX(-100%);transition:transform .2s;z-index:1100}
nav#outline.open{transform:translateX(0)}
nav#outline a{display:block;color:var(--ink);text-decoration:none;padding:.26em .5em;border-radius:6px;font-size:.86rem}
nav#outline a:hover,nav#outline a:focus{background:var(--panel2);color:var(--accent)}
@media(min-width:1200px){nav#outline{transform:translateX(0)}main,header.book{margin-left:310px;max-width:1080px}}
#search-bar{position:fixed;top:8px;right:12px;z-index:1300;width:min(320px,42vw)}
#sectionq{width:100%;background:var(--panel);color:var(--ink);border:1px solid var(--line);border-radius:8px;padding:.45em .7em;font-size:.9rem}
#sectionq:focus{outline:2px solid var(--accent);border-color:var(--accent)}
#sectionhits{margin-top:4px;max-height:60vh;overflow-y:auto;background:var(--panel);border:1px solid var(--line);border-radius:8px;display:none}
#sectionhits.open{display:block}
#sectionhits a{display:block;color:var(--ink);text-decoration:none;padding:.4em .7em;font-size:.85rem;border-bottom:1px solid var(--line)}
#sectionhits a:hover,#sectionhits a:focus{background:var(--panel2);color:var(--accent)}
#sectionhits .nohit{padding:.5em .7em;color:var(--muted);font-size:.85rem}
#ai-notice{pointer-events:none;position:fixed;right:12px;bottom:16px;z-index:1250;background:var(--warn);color:#20180a;font-weight:700;font-size:.76rem;border-radius:10px;padding:.5em .8em;max-width:230px;box-shadow:0 4px 14px rgba(0,0,0,.35)}
#detail-bar{position:fixed;top:0;left:0;right:0;z-index:1250;background:var(--panel2);border-bottom:1px solid var(--line);padding:.5em 14px;font-size:.85rem;min-height:2.2em;display:none}
#detail-bar.visible{display:block}
.skip{position:absolute;left:-9999px}
.skip:focus{left:8px;top:8px;z-index:2000;background:var(--accent);color:#fff;padding:.5em}
footer{max-width:1080px;margin:0 auto 140px;padding:0 20px;color:var(--muted);font-size:.85rem}
.svg-chart text{font-family:system-ui,sans-serif}
.tablewrap{overflow-x:auto;max-width:100%;margin:10px 0}.tablewrap>table{margin:0}code{overflow-wrap:anywhere}a{overflow-wrap:anywhere}pre code{overflow-wrap:normal}
body{overflow-wrap:anywhere}pre{overflow-wrap:normal}
@media(min-width:1240px){footer{margin-left:310px}}
"""
PAGE_JS = r"""
(function(){
  /* Outline sidebar */
  var nav=document.getElementById('outline'),btn=document.getElementById('outline-toggle');
  var secs=Array.prototype.slice.call(document.querySelectorAll('main section'));
  secs.forEach(function(sec){
    var h2=sec.querySelector('h2');
    var a=document.createElement('a');a.href='#'+sec.id;
    a.textContent=h2?h2.textContent:sec.id;
    /* permalink on each h2 */
    if(h2){
      var p=document.createElement('a');p.href='#'+sec.id;p.textContent=' #';
      p.className='permalink';p.setAttribute('aria-label','Permalink to '+ (h2.textContent||sec.id));
      p.style.cssText='color:var(--muted);text-decoration:none;font-weight:400;font-size:.8em';
      h2.appendChild(p);
    }
    nav.appendChild(a);
  });
  function toggle(){var open=nav.classList.toggle('open');btn.setAttribute('aria-expanded',open);}
  btn.addEventListener('click',toggle);
  nav.addEventListener('click',function(e){if(e.target.tagName==='A'&&window.innerWidth<1200)nav.classList.remove('open');});

  /* Live search */
  var q=document.getElementById('sectionq'),hits=document.getElementById('sectionhits');
  var index=secs.map(function(sec){
    var h2=sec.querySelector('h2');
    return {id:sec.id,title:h2?h2.textContent:sec.id,text:(sec.textContent||'').toLowerCase()};
  });
  function esc(s){return s.replace(/[&<>"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c];});}
  function jump(id){
    var sec=document.getElementById(id);if(!sec)return;
    sec.scrollIntoView({behavior:'smooth',block:'start'});
    try{history.replaceState(null,'','#'+id);}catch(e){location.hash=id;}
    sec.setAttribute('tabindex','-1');sec.focus({preventScroll:true});
    hits.classList.remove('open');hits.innerHTML='';q.value='';
  }
  function search(){
    var term=q.value.trim().toLowerCase();
    if(term.length<2){hits.classList.remove('open');hits.innerHTML='';return;}
    var terms=term.split(/\s+/);
    var list=index.map(function(r){
      var c=0,i=-1;
      while((i=r.text.indexOf(terms[0],i+1))!==-1){c++;i+=terms[0].length;}
      terms.slice(1).forEach(function(t){var j=-1;while((j=r.text.indexOf(t,j+1))!==-1){c++;j+=t.length;}});
      return {id:r.id,title:r.title,count:c};
    }).filter(function(r){return r.count>0;}).sort(function(a,b){return b.count-a.count;});
    if(!list.length){hits.innerHTML='<div class="nohit">No matching sections.</div>';}
    else{hits.innerHTML=list.slice(0,25).map(function(r){return '<a href="#'+r.id+'" role="option" data-id="'+r.id+'">'+esc(r.title)+' <span style="color:var(--accent2);font-weight:700">('+r.count+'×)</span></a>';}).join("");}
    hits.classList.add('open');
  }
  var t=null;
  q.addEventListener('input',function(){clearTimeout(t);t=setTimeout(search,120);});
  q.addEventListener('keydown',function(e){
    if(e.key==='Enter'){var first=hits.querySelector('a');if(first){e.preventDefault();jump(first.getAttribute('data-id'));}}
    else if(e.key==='Escape'){hits.classList.remove('open');hits.innerHTML='';q.value='';}
  });
  hits.addEventListener('click',function(e){var a=e.target.closest('a[data-id]');if(a){e.preventDefault();jump(a.getAttribute('data-id'));}});
  document.addEventListener('click',function(e){if(!e.target.closest('#search-bar'))hits.classList.remove('open');});

  /* Sortable tables */
  document.querySelectorAll('table.sortable th').forEach(function(th){
    th.addEventListener('click',function(){
      var table=th.closest('table');
      var idx=Array.prototype.indexOf.call(th.parentNode.children,th);
      var tbody=table.querySelector('tbody');
      var rows=Array.prototype.slice.call(tbody.querySelectorAll('tr'));
      var dir=th.dataset.dir==='asc'?'desc':'asc';
      table.querySelectorAll('th').forEach(function(h){delete h.dataset.dir;var s=h.querySelector('.arrow');if(s)s.remove();});
      th.dataset.dir=dir;
      var span=document.createElement('span');span.className='arrow';span.textContent=dir==='asc'?' ▲':' ▼';
      th.appendChild(span);
      rows.sort(function(r1,r2){
        var a=(r1.children[idx]?r1.children[idx].textContent:'').trim();
        var b=(r2.children[idx]?r2.children[idx].textContent:'').trim();
        var na=parseFloat(a.replace(/[^0-9.\-–%×x]/g,'')),nb=parseFloat(b.replace(/[^0-9.\-–%×x]/g,''));
        var cmp;
        if(!isNaN(na)&&!isNaN(nb))cmp=na-nb;else cmp=a.localeCompare(b);
        return dir==='asc'?cmp:-cmp;
      });
      rows.forEach(function(r){tbody.appendChild(r);});
    });
  });

  /* Detail bar for cards */
  var bar=document.getElementById('detail-bar');
  function show(el){var d=el.getAttribute('data-detail');if(!d)return;bar.textContent=d;bar.classList.add('visible');}
  function hide(){bar.classList.remove('visible');}
  document.addEventListener('mouseover',function(e){var c=e.target.closest('[data-detail]');if(c)show(c);});
  document.addEventListener('mouseout',function(e){if(e.target.closest('[data-detail]'))hide();});
  document.addEventListener('focusin',function(e){var c=e.target.closest('[data-detail]');if(c)show(c);});
  document.addEventListener('focusout',hide);
  document.addEventListener('click',function(e){var c=e.target.closest('.card[data-detail]');if(c){show(c);c.setAttribute('aria-expanded','true');}});

  /* Deep-link on load */
  if(location.hash){
    var id=decodeURIComponent(location.hash.slice(1));
    var el=document.getElementById(id);
    if(el){setTimeout(function(){el.scrollIntoView({block:'start'});},50);}
  }
})();
"""
CHROME = r"""<div id="search-bar" role="search">
  <input id="sectionq" type="search" placeholder="Search sections…" aria-label="Search all sections" autocomplete="off">
  <div id="sectionhits" role="listbox" aria-label="Search results"></div>
</div>
<button id="outline-toggle" aria-controls="outline" aria-expanded="false">☰ Outline</button>
<div id="ai-notice" role="note">⚠ AI generated — may contain mistakes. Verify important claims against the cited sources.</div>
<div id="detail-bar" role="status" aria-live="polite"></div>"""
SRCS = []
TITLE = "Applications & benchmarks for agentic AI — research report"
NAV = "Application chapters"
SUB = "Domain applications: risk, science, code, media, robotics, edge."
SOURCES = os.path.join(BASE, "sources")


def main():
    files = sorted(f for f in os.listdir(SOURCES) if f.endswith(".md"))
    if not files:
        raise SystemExit(f"no sources in {SOURCES}")
    secs = []
    for fn in files:
        slug = fn.split("-", 1)[1][:-3]
        text = open(os.path.join(SOURCES, fn), encoding="utf-8").read()
        m = re.search(r"(?m)^#\s+(.+?)\s*$", text)
        label = m.group(1) if m else slug
        secs.append((slug, label, pg.md_to_html(text)))
    pg.build(BASE, TITLE, NAV, SUB, secs, family="book",
             css=PAGE_CSS, scripts=PAGE_JS, extra_body=CHROME, srcs=SRCS)
    print(f"wrote {os.path.basename(BASE)}/index.html from {len(secs)} sources")


if __name__ == "__main__":
    main()
