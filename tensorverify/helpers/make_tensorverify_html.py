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
:root{--bg:#f6f8fc;--panel:#ffffff;--panel2:#eef2fa;--ink:#17203a;--muted:#4a5a7a;--accent:#0b63d6;--accent2:#0e7a41;--warn:#8a6d00;--bad:#b3261e;--line:#d6deef;}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){--bg:#10152a;--panel:#242e4c;--panel2:#1e2740;--ink:#e8edf7;--muted:#9fb0c8;--accent:#5aa0ff;--accent2:#7ee0a3;--warn:#ffcf6b;--bad:#ff7d7d;--line:#313d63;}}
:root[data-theme="dark"]{--bg:#10152a;--panel:#242e4c;--panel2:#1e2740;--ink:#e8edf7;--muted:#9fb0c8;--accent:#5aa0ff;--accent2:#7ee0a3;--warn:#ffcf6b;--bad:#ff7d7d;--line:#313d63;}
*{box-sizing:border-box}html{scroll-behavior:smooth}
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;background:var(--bg);color:var(--ink);line-height:1.55;font-size:16px;overflow-wrap:anywhere}
a{color:var(--accent);overflow-wrap:anywhere}
header.book{padding:28px 20px 6px;max-width:1180px;margin:0 auto}
header.book h1{font-size:1.85rem;margin:0 0 .3em}
header.book .meta{color:var(--muted);font-size:.9rem}
main{max-width:1180px;margin:0 auto;padding:8px 20px 160px}
section{background:var(--panel);border:1px solid var(--line);border-radius:12px;padding:18px 22px;margin:22px 0;scroll-margin-top:64px}
section>h2{margin-top:0;font-size:1.35rem;border-bottom:2px solid var(--line);padding-bottom:.35em}
h3{font-size:1.08rem;margin:1.15em 0 .4em} p{margin:.6em 0}
table{border-collapse:collapse;width:100%;margin:.8em 0;font-size:.9rem}
caption{caption-side:top;text-align:left;font-weight:600;padding:.4em 0;color:var(--muted)}
th,td{border:1px solid var(--line);padding:.4em .55em;text-align:left;vertical-align:top}
th{background:var(--panel2)}
tr:nth-child(even) td{background:color-mix(in srgb,var(--panel2) 45%,transparent)}
pre{background:var(--panel2);border:1px solid var(--line);border-radius:8px;padding:.8em 1em;overflow-x:auto;font-size:.85rem;line-height:1.45}
code{font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;overflow-wrap:anywhere}
pre code{overflow-wrap:normal}
#outline-toggle{position:fixed;top:10px;left:10px;z-index:1200;background:var(--accent);color:#fff;border:0;border-radius:8px;padding:.5em .8em;font-weight:700;cursor:pointer}
nav#outline{position:fixed;top:0;left:0;bottom:0;width:300px;background:var(--panel);border-right:1px solid var(--line);padding:56px 10px 90px;overflow-y:auto;transform:translateX(-100%);transition:transform .2s;z-index:1100}
nav#outline.open{transform:translateX(0)}
nav#outline a{display:block;color:var(--ink);text-decoration:none;padding:.26em .5em;border-radius:6px;font-size:.85rem}
nav#outline a:hover,nav#outline a:focus{background:var(--panel2);color:var(--accent)}
@media(min-width:1240px){nav#outline{transform:translateX(0)}main,header.book{margin-left:320px;max-width:1180px}}
#search-bar{position:fixed;top:8px;right:12px;z-index:1300;width:min(320px,42vw)}
#sectionq{width:100%;background:var(--panel);color:var(--ink);border:1px solid var(--line);border-radius:8px;padding:.45em .7em;font-size:.9rem}
#sectionhits{margin-top:4px;max-height:60vh;overflow-y:auto;background:var(--panel);border:1px solid var(--line);border-radius:8px;display:none}
#sectionhits.open{display:block}
#sectionhits a{display:block;color:var(--ink);text-decoration:none;padding:.4em .7em;font-size:.85rem;border-bottom:1px solid var(--line)}
#sectionhits .nohit{padding:.5em .7em;color:var(--muted);font-size:.85rem}
#ai-notice{pointer-events:none;position:fixed;right:12px;bottom:16px;z-index:1250;background:var(--warn);color:#20180a;font-weight:700;font-size:.76rem;border-radius:10px;padding:.5em .8em;max-width:230px;box-shadow:0 4px 14px rgba(0,0,0,.35)}
.skip{position:absolute;left:-9999px}.skip:focus{left:8px;top:8px;z-index:2000;background:var(--accent);color:#fff;padding:.5em}
footer{max-width:1180px;margin:0 auto 140px;padding:0 20px;color:var(--muted);font-size:.85rem}
.tablewrap,.scroll{overflow-x:auto;max-width:100%;margin:10px 0}.tablewrap>table,.scroll>table{margin:0}

/* reference-figure sizing (matches findings page; prevents wide data-URI figures overflowing narrow viewports) */
img{max-width:100%;height:auto}
.reffig-img{max-width:min(340px,100%);height:auto;border:1px solid var(--line);border-radius:4px;background:var(--panel)}
figure.fig{margin:1em 0}

/* Interactive infographic components (user report 2026-12-29: "executive
   summary / infographic 1.1 / 3.2 broken"). The sources embed .tabs/.tab-panel,
   .ov-grid/.ov-card and .infographic/.ig-* markup; without rules here every
   tab-panel and ig-detail renders visible at once and the click-to-reveal
   handlers in PAGE_JS toggle classes that have no effect. Theme vars below are
   defined for both light and dark. */
.tabs{display:flex;gap:8px;flex-wrap:wrap;margin:10px 0}
.tab-btn{font:inherit;font-size:.85rem;font-weight:600;color:var(--ink);background:var(--panel2);border:1px solid var(--line);border-radius:999px;padding:.35em .95em;cursor:pointer}
.tab-btn:hover,.tab-btn:focus{border-color:var(--accent)}
.tab-btn.active{background:var(--accent);border-color:var(--accent);color:var(--bg)}
.tab-panel{display:none}
.tab-panel.show{display:block}
.ov-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(250px,1fr));gap:12px;margin:12px 0}
.ov-card{background:var(--panel2);border:1px solid var(--line);border-radius:10px;padding:12px 14px}
.ov-card h3{margin:.2em 0 .35em}
.ov-tag{display:inline-block;font-size:.72rem;font-weight:700;color:var(--accent);border:1px solid var(--line);border-radius:999px;padding:.1em .6em;margin-bottom:.3em}
.ov-lbl{color:var(--muted);font-size:.78rem;font-weight:600;margin:.1em 0 .3em}
.mono{font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;font-size:.9em}
.infographic{border:1px solid var(--line);border-radius:10px;background:var(--panel);padding:14px 16px;margin:14px 0}
.ig-title{font-weight:700;color:var(--accent);margin-bottom:.5em}
.ig-row{display:flex;gap:8px;flex-wrap:wrap;margin:.4em 0 .8em}
.ig-node{font:inherit;font-size:.85rem;font-weight:600;text-align:left;color:var(--ink);background:var(--panel2);border:1px solid var(--line);border-radius:8px;padding:.45em .8em;cursor:pointer}
.ig-node:hover,.ig-node:focus{border-color:var(--accent)}
.ig-node.active{background:var(--accent);border-color:var(--accent);color:var(--bg)}
.ig-node.active .ig-sub{color:var(--bg)}
.ig-sub{display:block;font-size:.74rem;font-weight:500;color:var(--muted)}
.ig-detail{display:none;border-left:3px solid var(--accent);background:var(--panel2);border-radius:0 8px 8px 0;padding:.6em .9em;margin:.5em 0;font-size:.92rem}
.ig-detail.show{display:block}
.takeaways{border:1px solid var(--line);border-left:4px solid var(--accent2);background:var(--panel2);border-radius:8px;padding:.6em .9em;margin:12px 0;font-size:.9rem}
.meter{height:8px;border-radius:999px;background:var(--meter-bg,#e3e7ec);overflow:hidden;margin:.35em 0}
.meter span{display:block;height:100%;border-radius:999px;background:var(--accent)}
:root{--yes:#1a7f37;--no:#a40e4c;--partial:#8a6d1f}
html[data-theme="dark"]{--yes:#7ee0a3;--no:#ff8f8f;--partial:#ffcf6b}
@media (prefers-color-scheme:dark){html[data-theme="auto"]{--yes:#7ee0a3;--no:#ff8f8f;--partial:#ffcf6b}}
"""
PAGE_JS = r"""
(function(){
function buildOutline(){
    var nav=document.getElementById('outline'); if(!nav) return;
    // keep server-rendered labels (they carry the decimal sub-numbering from
    // the generator); fall back to normalized heading text
    var staticLabels={};
    [].forEach.call(nav.querySelectorAll('a[href^="#"]'),function(a){
      staticLabels[a.getAttribute('href')]=a.textContent;});
    nav.innerHTML='';
    document.querySelectorAll('main h2[id], main section[id]>h2, main h3[id]').forEach(function(h){
      var sec=h.closest('section'); var id=(h.id)|| (sec&&sec.id); if(!id) return;
      var t=h.textContent.replace(/\s+/g,' ').trim();
      var mm=t.match(/^(?:Chapter|Ch)\s+(\d+[a-z]?)\s*[—–-]\s+(.*)$/);
      if(mm){ t=mm[1]+'. '+mm[2]; }
      var a=document.createElement('a'); a.href='#'+id; a.textContent=staticLabels['#'+id]||t; if(h.tagName==='H3'){a.style.paddingLeft='1.2em';a.style.fontSize='.8rem';}
      nav.appendChild(a);
    });
  }
  function setupSearch(){
    var q=document.getElementById('sectionq'), box=document.getElementById('sectionhits'); if(!q||!box) return;
    var items=[]; document.querySelectorAll('main section[id], main h2[id]').forEach(function(sec){
      var el=sec.id?sec:sec.closest('section'); var h=(el&&el.querySelector('h2,h3'))||sec; if(!el||!el.id) return;
      items.push({id:el.id, title:(h.textContent||'').replace(/\s+/g,' ').trim(), text:(el.textContent||'').replace(/\s+/g,' ').toLowerCase()});
    });
    q.addEventListener('input', function(){
      var v=q.value.trim().toLowerCase(); box.innerHTML=''; if(!v){ box.classList.remove('open'); return; }
      var hits=items.filter(function(it){return it.title.toLowerCase().includes(v)||it.text.includes(v);}).slice(0,12);
      if(!hits.length){ box.innerHTML='<div class="nohit">No matches</div>'; box.classList.add('open'); return; }
      hits.forEach(function(it){ var a=document.createElement('a'); a.href='#'+it.id; a.textContent=it.title; a.onclick=function(){box.classList.remove('open');}; box.appendChild(a); });
      box.classList.add('open');
    });
  }
  function setupOutlineToggle(){ var btn=document.getElementById('outline-toggle'), nav=document.getElementById('outline'); if(!btn||!nav) return;
    btn.addEventListener('click', function(){ var open=nav.classList.toggle('open'); btn.setAttribute('aria-expanded', String(open)); }); }
buildOutline(); setupSearch(); setupOutlineToggle();
})();

</script>
<script>

(function(){
  var btns=document.querySelectorAll('.tab-btn');
  function show(sel,btn){ document.querySelectorAll('.tab-panel').forEach(function(p){ p.classList.toggle('show', '#'+p.id===sel); }); btns.forEach(function(b){ b.classList.toggle('active', b===btn); }); }
  btns.forEach(function(b){ b.addEventListener('click', function(){ show(b.getAttribute('data-panel'), b); }); });
})();

</script>
<script>

(function(){
"use strict";
var KW={
      lean:"def theorem lemma structure inductive class instance namespace variable example import open where let match if then else have show by exact apply rw simp intro cases induction constructor use exfalso by_contra decide native_decide omega linarith ring aesop norm_num positivity sorry Prop Type Set Fun Nat Int Bool Option Sum Prod",
      python:"def return for in range if elif else while import from as with lambda None True False and or not is class try except finally raise yield global nonlocal assert pass break continue del print len sum max min abs sorted enumerate zip map filter self",
      triton:"tl.constexpr tl.dot tl.load tl.store tl.program_id tl.arange tl.zeros tl.maximum tl.sum tl.exp tl.trans tl.full tl.cdiv float int block_ptr",
      ptx:"mov ld st add sub mul fma mad div rem setp selp bar membar fence atom red vote shfl cvt prmt lop3 tex smem",
      cuda:"template void int half float __global__ __shared__ __device__ __host__ blockIdx threadIdx blockDim gridDim const static inline struct class namespace using auto size_t",
      bash:"if then else elif fi for while do done case esac function return in set export local echo curl git cd mkdir rm cp mv cat grep sed awk sort uniq head tail wc xargs"
    };
    function detect(code, label){
      if(label) return label;
      var t=code;
      if(/tl\.(dot|load|store|program_id|arange|zeros|exp)/.test(t)) return "triton";
      // PTX: registers plus the memory-ordering mnemonics used by the litmus
      // tests (st.relaxed.gpu / ld.acquire.gpu / ...), user report 2026-12-29.
      if(/%r\d|\.reg\s|bar\.sync|ld\.global|st\.global|fence\.|mul\.f32|st\.(relaxed|release|acquire|sc|gpu|cta|sys)\b|ld\.(relaxed|release|acquire|sc|gpu|cta|sys)\b|atom\.|red\./.test(t)) return "ptx";
      if(/#include|template\s*<|__global__|blockIdx|threadIdx/.test(t)) return "cuda";
      if(/--/.test(t) && /\b(def|theorem|Prop|:=)\b/.test(t)) return "lean";
      // Lean without "--" comments (e.g. a bare `inductive hb : ... → Prop`):
      // key on Lean-only declaration keywords / Prop, shared with no other lang.
      if(/(^|\n)\s*(theorem|lemma|inductive|structure|instance|namespace|abbrev)\b/.test(t) || /\bProp\b/.test(t)) return "lean";
      if(/^\s*(#|\$|set -|curl |git |for \()/m.test(t)) return "bash";
      if(/\bdef \w+\s*\([^)]*\)\s*:/m.test(t) || /^\s*(import |from |print\()/m.test(t)) return "python";
      return "generic";
    }
    function esc(s){ return s.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;"); }
    function highlight(code, lang){
      var kwset={};
      (KW[lang]||"").split(" ").forEach(function(k){ if(k) kwset[k]=1; });
      var hashComment=(lang==="lean")?"--":"#";
      var out="", i=0, n=code.length;
      while(i<n){
        var c=code[i];
        if((hashComment==="--"&&c==="-"&&code[i+1]==="-")||(hashComment==="#"&&c==="#")){
          var j=code.indexOf("\n",i); if(j===-1)j=n;
          out+='<span class="tok-com">'+esc(code.slice(i,j))+"</span>"; i=j; continue;
        }
        if(c==='"'||c==="'"){
          var q=c, j=i+1;
          while(j<n){ if(code[j]==="\\"){j+=2;continue;} if(code[j]===q){j++;break;} j++; }
          out+='<span class="tok-str">'+esc(code.slice(i,j))+"</span>"; i=j; continue;
        }
        var m=/^(\d[\d_]*\.?\d*([eE][+-]?\d+)?|0[xX][0-9a-fA-F]+)/.exec(code.slice(i));
        if(m){ out+='<span class="tok-num">'+esc(m[0])+"</span>"; i+=m[0].length; continue; }
        var idm=/^[A-Za-z_][A-Za-z0-9_.]*/.exec(code.slice(i));
        if(idm){
          var word=idm[0];
          // PTX instructions carry dotted qualifiers (st.relaxed.gpu): colour the
          // whole instruction when its base mnemonic is a keyword.
          var base=word.split(".")[0];
          if(kwset[word]||(lang==="ptx"&&kwset[base])) out+='<span class="tok-kw">'+esc(word)+"</span>";
          else if(code[i+word.length]==="(") out+='<span class="tok-fn">'+esc(word)+"</span>";
          else out+=esc(word);
          i+=word.length; continue;
        }
        out+=esc(c); i++;
      }
      return out;
    }
    Array.prototype.forEach.call(document.querySelectorAll("main pre code"),function(code){
      var pre=code.parentElement;
      if(pre.dataset.hl) return;
      pre.dataset.hl="1";
      var dl=pre.getAttribute("data-lang");
      if(!dl){
        var prev=pre.previousElementSibling;
        if(prev&&prev.tagName==="H3"){
          var t=prev.textContent.trim().toLowerCase();
          if(["bash","sh","python","lean","code"].indexOf(t)!==-1) dl=(t==="sh"?"bash":t==="code"?"generic":t);
        }
      }
      var lang=detect(code.textContent, dl||"");
      code.innerHTML=highlight(code.textContent, lang);
    });
  })();

</script>
<script>

(function(){
  document.querySelectorAll(".ig-node").forEach(function(n){ n.addEventListener("click", function(){ var d=document.getElementById(n.getAttribute("data-detail")); if(!d) return; var was=n.classList.contains("active"); var scope=n.closest(".infographic")||document; scope.querySelectorAll(".ig-node").forEach(function(x){x.classList.remove("active");}); scope.querySelectorAll(".ig-detail").forEach(function(x){x.classList.remove("show");}); if(!was){ n.classList.add("active"); d.classList.add("show"); } }); });
  document.querySelectorAll('a[href^="#"]').forEach(function(a){ a.addEventListener("click", function(){ var id=a.getAttribute("href").slice(1); var el=document.getElementById(id); if(!el) return; var panel=el.closest(".tab-panel"); if(panel && !panel.classList.contains("show")){ var btn=document.querySelector('.tab-btn[data-panel="#'+panel.id+'"]'); if(btn) btn.click(); } }); });
})();
"""
CHROME = r"""<div id="search-bar" role="search"><input id="sectionq" type="search" placeholder="Search sections…" aria-label="Search all sections" autocomplete="off"><div id="sectionhits" role="listbox" aria-label="Search results"></div></div>
<button id="outline-toggle" aria-controls="outline" aria-expanded="false">☰ Outline</button>
<div id="ai-notice" role="note">⚠ AI generated — may contain mistakes. Verify important claims against the cited sources.</div>"""
SRCS = []
TITLE = "Tensor Kernel Formal Verification — Survey and Assessment"
NAV = "TV chapters"
SUB = "Formal verification of tensor kernels across ISAs."
SOURCES = os.path.join(BASE, "sources")


def repair_code_blocks(text):
    """Repair migration artifacts: orphaned <code> code blocks.

    The hand->generated migration lost the opening <pre> of some code blocks:
    a line starts with <code> and the block ends with </code></pre>. Rendered
    as-is the browser collapses every newline (inline code) so multi-line
    samples read as one run-on paragraph, and pagegen's tag-depth tracking goes
    negative, swallowing the following markdown as literal text. Outside fences
    re-add the opening tag so each block is a real <pre><code> the highlighter
    can pick up; inside a ``` fence the fence itself supplies pre/code, so there
    the leftover wrapper tags are stripped instead (they would otherwise render
    as literal tag text).
    """
    out = []
    infence = False
    for line in text.splitlines():
        s = line.strip()
        if s.startswith("```"):
            infence = not infence
            out.append(line)
            continue
        if infence:
            t = line
            if t.lstrip().startswith("<code>"):
                t = t.replace("<code>", "", 1)
            t = re.sub(r"(?:</code>|</pre>|</p>)+\s*$", "", t.rstrip())
            out.append(t)
            continue
        if s.startswith("<code>") and "</code>" not in s:
            line = line.replace("<code>", "<pre><code>", 1)
        out.append(line)
    return "\n".join(out)


def main():
    files = sorted(f for f in os.listdir(SOURCES) if f.endswith(".md"))
    if not files:
        raise SystemExit(f"no sources in {SOURCES}")
    secs = []
    # sidebar numbering (2026-12-31): chapter numbers must run without visual
    # gaps — supporting material between numbered chapters gets the parent's
    # decimal sub-numbers (3.1, 3.2, …); self-numbered table captions and
    # front/back matter stay unnumbered
    labels = []
    for fn in files:
        slug = fn.split("-", 1)[1][:-3]
        text = repair_code_blocks(open(os.path.join(SOURCES, fn), encoding="utf-8").read())
        m = re.search(r"(?m)^#\s+(.+?)\s*$", text)
        labels.append((slug, text, m.group(1) if m else slug))
    last_num = max((i for i, (_s, _t, lb) in enumerate(labels)
                    if re.match(r"^\d+\.\s", lb)), default=-1)
    parent, sub = None, 0
    for i, (slug, text, label) in enumerate(labels):
        mn = re.match(r"^(\d+)\.\s+(.*)$", label)
        if mn:
            parent, sub = mn.group(1), 0
        elif parent is not None and i < last_num and not re.match(r"^Table\s+\d", label):
            sub += 1
            label = f"{parent}.{sub} {label}"
        secs.append((slug, label, pg.md_to_html(text)))
    pg.build(BASE, TITLE, NAV, SUB, secs, family="book",
             css=PAGE_CSS, scripts=PAGE_JS, extra_body=CHROME, srcs=SRCS)
    print(f"wrote {os.path.basename(BASE)}/index.html from {len(secs)} sources")


if __name__ == "__main__":
    main()
