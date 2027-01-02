#!/usr/bin/env python3
"""Build isagent/index.html: one fully self-contained interactive ISA atlas.

Combines every Markdown source chapter (isagent/sources/NN-*.md, filename order) into a
single HTML file following the shared scaffolding in REPORTING.md and mirroring the
scaffolding patterns of hwaccel/helpers/make_findings_html.py:

- self-contained HTML (all CSS/JS inline; no external runtime assets, no network)
- chapter tabs as outline navigation + live section search (results name section and tab)
- `#` permalinks on every heading (GitHub-compatible slugs, unique)
- section-numbered table/code captions (per-section counters, never document-global)
- responsive sizing: contained table scroll wrappers, per-column min-widths via
  <colgroup> (sized from header + cell content so no column is squeezed into
  excessive wrapping), sticky floating thead + frozen first column on wide
  tables, overflow-wrap:anywhere prose, overflow-wrap:normal code blocks
- explicit evidence tags rendered as badges ([verified]/[secondary]/[not-checked]/
  [proprietary]/[no-source]/[not ratified]) so gaps are never blank
- model + generation-date attribution, floating AI-generated disclaimer
- subpage back-links: this project publishes a single main report page (no subpages),
  so the report carries the depth-correct back-link to the repository index itself

Output: isagent/isagent-{MODELNAME}-{DATE}.html, copied to isagent/index.html.
The Markdown sources in isagent/sources/ remain the source of truth.

Usage:  python3 helpers/make_isa_html.py
"""
import datetime
import html
import os
import re
import shutil
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # isagent/
sys.path.insert(0, os.path.dirname(BASE))
import reader_controls as rc  # noqa: E402  (shared reader theme/layout controls)
SOURCES = os.path.join(BASE, "sources")
MODEL = os.environ.get("REPORT_MODEL", "Qwen4 35B A3B")
MODELNAME = os.environ.get("REPORT_MODELNAME", "qwen4-35B-A3B")
DATE = os.environ.get("REPORT_DATE", datetime.date.today().isoformat())

# Tab labels: curated short names keyed by chapter filename prefix (UI chrome only;
# content is never re-authored here). Falls back to the chapter H1 for future chapters.
SHORT_LABELS = {
    "01": "1 · Scope & method",
    "02": "2 · Master table",
    "03": "3 · x86-64",
    "04": "4 · AArch64",
    "05": "5 · RISC-V",
    "06": "6 · POWER / s390x / other",
    "07": "7 · NVIDIA GPU",
    "08": "8 · AMD GPU",
    "09": "9 · Intel / Apple / mobile",
    "10": "10 · SPIR-V / Vulkan compute",
    "11": "11 · ASIC / NPU",
    "12": "12 · Equivalents",
    "13": "13 · QEMU targets",
    "14": "14 · Cross-links",
    "15": "15 · Cheat-sheet index",
    "16": "16 · Disassembler & encoding sources",
    "17": "17 · Feature gaps & compiler compensation",
    "19": "19 · CPU features, containers & Rust",
    "18": "18 · Operand placement",
}

# Evidence-tag vocabulary used across the sources (chapter 01 §1.2 defines the model).
EVIDENCE_TAGS = {
    "verified": "ev-verified",
    "secondary": "ev-secondary",
    "not-checked": "ev-notchecked",
    "proprietary": "ev-proprietary",
    "no-source": "ev-nosource",
    "not ratified": "ev-notratified",
}

CSS = """
:root{__ROOTVARS__}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--fg);overflow-wrap:anywhere;
font:14px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",DejaVu Sans,Arial,sans-serif}
a{color:var(--blue)}
header{background:linear-gradient(120deg,var(--brand1),var(--brand2));color:var(--headink);padding:18px 24px}
header h1{margin:0;font-size:24px}
header p{margin:4px 0 0;opacity:.92}
header .meta{font-size:12.5px}
header nav{display:flex;gap:6px;flex-wrap:wrap;margin-top:10px}
header nav a{display:inline-block;background:var(--navchip);color:var(--headink);border:1px solid var(--navchip-border);
border-radius:8px;padding:.3em .7em;font-weight:600;text-decoration:none;font-size:12.5px}
header nav a:hover{background:var(--navchip-hover)}
nav#tabs{display:flex;gap:6px;flex-wrap:wrap;padding:10px 24px;background:var(--navbg);
border-bottom:1px solid var(--line);position:sticky;top:0;z-index:40}
nav#tabs button{font:inherit;cursor:pointer;border:1px solid var(--btnline);background:var(--panel);color:var(--fg);
padding:5px 10px;border-radius:6px;font-size:12.5px;font-weight:600}
nav#tabs button.on{background:var(--blue);border-color:var(--blue);color:var(--onaccent)}
#findbar{padding:10px 24px 0;position:relative;max-width:1240px;margin:0 auto}
#find{display:flex;gap:10px;flex-wrap:wrap;position:relative}
#find input{font:inherit;padding:8px 11px;border:1px solid var(--line);border-radius:8px;
background:var(--panel);color:var(--fg);font-size:14px}
#sectionq{flex:1 1 320px;max-width:680px}
#sectionq:focus{outline:2px solid var(--focusring);outline-offset:1px}
#rowfilter{flex:0 1 320px}
#sectionhits{position:absolute;left:0;right:0;top:calc(100% + 5px);z-index:50;margin:0;padding:5px;
list-style:none;background:var(--panel);border:1px solid var(--line);border-radius:8px;
box-shadow:0 10px 28px rgba(15,23,42,.18);max-height:360px;overflow:auto}
#sectionhits[hidden]{display:none}
#sectionhits button{display:flex;width:100%;gap:14px;align-items:baseline;justify-content:space-between;
border:0;background:none;padding:7px 10px;border-radius:6px;text-align:left;font:inherit;cursor:pointer}
#sectionhits button:hover,#sectionhits button.on{background:var(--hitbg)}
#sectionhits .tab{flex:0 0 auto;color:var(--mut);font-size:11px;text-transform:uppercase;letter-spacing:.04em}
#sectionhits .none{padding:9px 10px;color:var(--mut);font-size:13px}
#rowcount{color:var(--mut);font-size:12.5px;align-self:center}
main{padding:14px 24px 60px;max-width:1240px;margin:0 auto}
section.panel{display:block;background:var(--panel);padding:18px 24px;border:1px solid var(--line);
border-radius:8px;margin:0 0 18px;scroll-snap-align:start}
section.panel.on{display:block}
h1,h2,h3,h4{color:var(--blue);scroll-margin-top:64px}
h1{margin:4px 0 12px}
h2{border-bottom:2px solid var(--line);padding-bottom:.25em;margin-top:1.4em}
.perma{color:var(--mut);text-decoration:none;font-weight:400;margin-left:6px;opacity:.55}
.perma:hover,.perma:focus{color:var(--blue);opacity:1}
.doc{overflow-wrap:anywhere}
.doc code{background:var(--codebg);padding:1px 4px;border-radius:3px}
.doc code,.doc a{overflow-wrap:anywhere}
.doc pre{background:var(--prebg);color:var(--fg);padding:12px;border:1px solid var(--line);
border-radius:6px;overflow:auto;line-height:1.5;overflow-wrap:normal}
.doc pre code{background:none;padding:0;border-radius:0;color:inherit;overflow-wrap:normal}
pre{overflow-x:auto;max-width:100%}
.doc pre .tok-kw{color:var(--tok-kw);font-weight:600}.doc pre .tok-str{color:var(--tok-str)}
.doc pre .tok-com{color:var(--tok-com);font-style:italic}.doc pre .tok-num{color:var(--tok-num)}
.doc pre .tok-reg{color:var(--tok-type)}.doc pre .tok-pre{color:var(--tok-purple);font-weight:600}
.doc blockquote{margin:12px 0;padding:8px 14px;border-left:4px solid var(--green);
background:var(--callout-bg);color:var(--soft);border-radius:0 6px 6px 0}
.doc blockquote p{margin:0}
table{border-collapse:collapse;width:100%;background:var(--panel);font-size:13px}
th,td{border:1px solid var(--line);padding:5px 8px;text-align:left;vertical-align:top}
thead th{background:var(--panel2);position:sticky;top:0;z-index:2;cursor:pointer;user-select:none}
thead th:hover{background:var(--theadhover)}
thead th .arrow{color:var(--mut);font-size:10px}
tbody tr:nth-child(even){background:var(--zebra)}
tbody tr:hover{background:var(--rowhover);outline:1px solid var(--rowhoverline)}
.tablewrap{overflow-x:auto;max-width:100%;margin:10px 0}
.tablewrap>table{margin:0}
/* Wide tables (per-column min-widths sum past the container): scrollable with a
   frozen/floating header. .scrollmax caps the wrapper height so the sticky thead
   actually floats; .freeze-first pins column 1 (sticky left, solid backgrounds
   matching row state) so row labels stay visible while scrolling horizontally. */
.tablewrap.scrollmax{overflow-x:auto}
.tablewrap.freeze-first tbody td:first-child{position:sticky;left:0;background:var(--panel);z-index:1}
.tablewrap.freeze-first tbody tr:nth-child(even) td:first-child{background:var(--zebra)}
.tablewrap.freeze-first tbody tr:hover td:first-child{background:var(--rowhover)}
.tablewrap.freeze-first thead th:first-child{position:sticky;top:0;left:0;z-index:3}
.tablewrap.freeze-first thead th{box-shadow:0 1px 0 var(--line)}
.tablewrap.freeze-first tbody td:first-child{box-shadow:inset -1px 0 0 var(--line)}
.figcap{display:block;text-align:center;font-size:12px;color:var(--mut);margin-top:6px}
/* inline row-filter control injected by sources/20-interactive-table-controls.md */
.table-tools{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin:10px 0;padding:8px 10px;
background:var(--panel2);border:1px solid var(--line);border-radius:8px}
.table-tools input{font:inherit;padding:6px 9px;border:1px solid var(--line);border-radius:6px;
background:var(--panel);color:var(--fg)}
.figcap-top{display:block;text-align:left;font-size:12px;color:var(--mut);margin:10px 0 0}
.takeaways{border:2px solid var(--line);border-radius:10px;padding:12px 16px;margin:14px 0;background:var(--panel2)}
.takeaways strong{display:block;margin-bottom:.3em}
.ev{display:inline-block;font-size:.68rem;font-weight:700;border-radius:999px;padding:.1em .55em;
color:var(--onaccent);white-space:nowrap}
.ev-verified{background:var(--green)}.ev-secondary{background:var(--ev-sec)}
.ev-notchecked{background:var(--amber)}.ev-proprietary{background:var(--bad)}
.ev-nosource{background:var(--mut)}.ev-notratified{background:var(--tag-purple)}
#ai-notice{pointer-events:none;position:fixed;right:16px;bottom:16px;z-index:60;max-width:320px;padding:9px 12px;
border:1px solid var(--aif-line);border-left:5px solid var(--aif-line2);border-radius:8px;background:var(--aif-bg);
color:var(--aif-ink);box-shadow:0 8px 24px rgba(15,23,42,.2);font-size:12px;line-height:1.4}
#ai-notice b{color:var(--aif-b)}
footer{padding:16px 24px;color:var(--mut);font-size:12px;border-top:1px solid var(--line);
max-width:1240px;margin:0 auto}
.backlink{margin:0 0 12px}.backlink a{font-weight:600}
@media (max-width:600px){nav#tabs{padding:8px 10px}main{padding:10px 10px 60px}
header{padding:14px 12px}#findbar{padding:8px 10px 0}
/* At phone widths every table is wider than the viewport: freeze column 1 on
   all of them so row labels stay visible while the table scrolls sideways. */
.tablewrap tbody td:first-child{position:sticky;left:0;background:var(--panel);z-index:1;
box-shadow:inset -1px 0 0 var(--line)}
.tablewrap tbody tr:nth-child(even) td:first-child{background:var(--zebra)}
.tablewrap tbody tr:hover td:first-child{background:var(--rowhover)}
.tablewrap thead th:first-child{position:sticky;top:0;left:0;z-index:3}}
"""

JS = """
(function(){
 var $=function(s,r){return (r||document).querySelector(s)},
     $$=function(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))};
 function activate(key,sync,scroll){
   var panel=document.getElementById(key);
   var btn=$$('#tabs button').filter(function(b){return b.dataset.tab===key})[0];
   if(!panel||!btn) return false;
   $$('#tabs button').forEach(function(b){b.classList.toggle('on',b===btn)});
   $$('main section.panel').forEach(function(p){p.classList.toggle('on',p===panel)});
   if(scroll&&panel&&panel.scrollIntoView)panel.scrollIntoView({behavior:'smooth',block:'start'});
   if(sync&&('#'+key)!==location.hash){
     try{history.replaceState(null,'','#'+key)}catch(e){location.hash=key}
   }
   return true;
 }
 $$('#tabs button').forEach(function(btn){
   btn.addEventListener('click',function(){activate(btn.dataset.tab,true,true)});
 });
 // chapter-map / in-panel data-tab buttons also navigate
 document.addEventListener('click',function(e){
   var el=e.target&&e.target.closest?e.target.closest('[data-tab]'):null;
   if(el&&el.dataset.tab&&!el.closest('#tabs')){
     if(activate(el.dataset.tab,true)){var pn=document.getElementById(el.dataset.tab);if(pn)pn.scrollIntoView({block:'start'});}
   }
 });
 function reveal(key){
   if(activate(key,false)) return true;
   var el=document.getElementById(key);
   if(!el) return false;
   var panel=el.closest?el.closest('section.panel'):null;
   if(panel&&panel.id&&activate(panel.id,false)){
     el.scrollIntoView();
     return true;
   }
   return false;
 }
 window.addEventListener('hashchange',function(){
   var key=decodeURIComponent(location.hash.slice(1));
   if(key) reveal(key);
 });
 if(location.hash) reveal(decodeURIComponent(location.hash.slice(1)),false);

 var sq=$('#sectionq'), hitbox=$('#sectionhits'), sectionIndex=[], activeHit=-1;
 function tabLabel(key){
   var b=$$('#tabs button').filter(function(x){return x.dataset.tab===key})[0];
   return b?b.textContent.trim():key;
 }
 function buildSectionIndex(){
   sectionIndex=$$('main h1,main h2,main h3,main h4,main h5,main h6').map(function(h){
     if(!h.id) return null;
     var p=h.closest?h.closest('section.panel'):null;
     return {id:h.id,text:h.textContent.replace(/\\s*#\\s*$/,'').trim(),
             tab:p?p.id:'',lvl:+h.tagName.charAt(1)};
   }).filter(function(x){return x&&x.text;});
 }
 function findSections(term){
   var terms=term.toLowerCase().split(/\\s+/).filter(Boolean);
   if(!terms.length) return [];
   return sectionIndex.filter(function(s){
     var hay=(s.text+' '+tabLabel(s.tab)).toLowerCase();
     return terms.every(function(t){return hay.indexOf(t)>=0});
   }).sort(function(a,b){
     return a.lvl-b.lvl||a.text.length-b.text.length||a.text.localeCompare(b.text);
   }).slice(0,40);
 }
 function paintHits(items){
   hitbox.innerHTML=''; activeHit=-1;
   if(!items.length){
     var d=document.createElement('div'); d.className='none';
     d.textContent=sq.value.trim()?'No matching sections':'Type to search all chapters';
     hitbox.appendChild(d); hitbox.hidden=false; return;
   }
   items.forEach(function(s){
     var li=document.createElement('li'), b=document.createElement('button');
     b.type='button'; b.dataset.id=s.id; b.setAttribute('role','option');
     var t=document.createElement('span'); t.textContent=s.text;
     var tag=document.createElement('span'); tag.className='tab'; tag.textContent=tabLabel(s.tab);
     b.appendChild(t); b.appendChild(tag);
     b.addEventListener('click',function(){choose(s.id)});
     li.appendChild(b); hitbox.appendChild(li);
   });
   hitbox.hidden=false;
 }
 function choose(id){
   reveal(id);
   try{history.replaceState(null,'','#'+id)}catch(e){location.hash=id}
   hitbox.hidden=true; sq.value='';
 }
 sq.addEventListener('input',function(){paintHits(findSections(sq.value))});
 sq.addEventListener('keydown',function(e){
   var btns=$$('#sectionhits button');
   if(e.key==='ArrowDown'||e.key==='ArrowUp'){
     if(!btns.length) return;
     e.preventDefault();
     activeHit=(activeHit+(e.key==='ArrowDown'?1:-1)+btns.length)%btns.length;
     btns.forEach(function(b,i){b.classList.toggle('on',i===activeHit)});
     btns[activeHit].scrollIntoView({block:'nearest'});
   }else if(e.key==='Enter'){
     if(btns.length){e.preventDefault();choose(btns[Math.max(0,activeHit)].dataset.id)}
   }else if(e.key==='Escape'){hitbox.hidden=true}
 });
 document.addEventListener('click',function(e){
   if(!$('#find').contains(e.target)) hitbox.hidden=true;
 });
 buildSectionIndex();

 /* global table-row filter across every chapter tab */
 var rf=$('#rowfilter'), rc=$('#rowcount'), allRows=[];
 $$('main section.panel tbody tr').forEach(function(tr){allRows.push(tr)});
 function filtRows(){
   var t=(rf.value||'').trim().toLowerCase(), n=0;
   allRows.forEach(function(tr){
     var ok=!t||tr.textContent.toLowerCase().indexOf(t)>=0;
     tr.style.display=ok?'':'none'; if(ok)n++;
   });
   rc.textContent=t?(n+' / '+allRows.length+' rows match'):(allRows.length+' table rows');
 }
 rf.addEventListener('input',filtRows);
 filtRows();

 /* sortable table headers (click to sort, numeric-aware) */
 $$('main section.panel table').forEach(function(table){
   $$('thead th',table).forEach(function(th){
     th.addEventListener('click',function(){
       var idx=[].indexOf.call(th.parentNode.children,th);
       var asc=th.dataset.dir!=='asc';
       $$('thead th',table).forEach(function(h){delete h.dataset.dir;
         var s=h.querySelector('.arrow'); if(s)s.remove()});
       th.dataset.dir=asc?'asc':'desc';
       var sp=document.createElement('span'); sp.className='arrow';
       sp.textContent=asc?' ▲':' ▼'; th.appendChild(sp);
       var tbody=$('tbody',table); if(!tbody) return;
       var rows=$$('tbody tr',tbody);
       rows.sort(function(a,b){
         var x=(a.children[idx]?a.children[idx].textContent:'').trim(),
             y=(b.children[idx]?b.children[idx].textContent:'').trim();
         var nx=parseFloat(x),ny=parseFloat(y);
         var c=(!isNaN(nx)&&!isNaN(ny))?nx-ny:x.localeCompare(y,undefined,{numeric:true});
         return asc?c:-c;
       });
       rows.forEach(function(r){tbody.appendChild(r)});
     });
   });
 });
})();
"""


def heading_slug(text):
    """GitHub-compatible heading slug (same algorithm as hwaccel/helpers)."""
    t = html.unescape(re.sub(r"<[^>]+>", "", text)).strip().lower()
    t = re.sub(r"[^\w\-\s]", "", t)
    return re.sub(r"\s", "-", t) or "section"


def badge(tag_text):
    cls = EVIDENCE_TAGS.get(tag_text.lower())
    return f'<span class="ev {cls}">{html.escape(tag_text)}</span>' if cls else None


_SAFE_TAGS = (r"(?:p|br|b|strong|i|em|code|a|span|div|ul|ol|li|table|thead|"
              r"tbody|tfoot|tr|td|th|h[1-6]|blockquote|hr|caption|pre)")
_BLOCK_TAG_RE = re.compile(r"</?(?:" + _SAFE_TAGS + r")\b")


def inline(s):
    """Inline Markdown -> HTML (escape-first, then links/code/bold/evidence badges).

    The isagent sources mix raw HTML (tables, takeaways divs, inline tags) into
    Markdown; after the escape-first pass we re-enable the whitelisted safe tags
    (with their attributes) so they render as markup instead of literal text."""
    s = html.escape(s, quote=False)
    s = re.sub(r"&lt;(\/?)(" + _SAFE_TAGS + r")((?:\s+[a-zA-Z-]+(?:=&quot;[^&]*?&quot;|=\"[^\"]*\"|='[^']*')?)*)\s*\/?&gt;",
               lambda m: "<" + m.group(1) + m.group(2) + m.group(3) + ">", s)
    s = re.sub(r"!\[([^\]]*)\]\(([^)]+)\)", r'<img src="\2" alt="\1">', s)
    s = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", r'<a href="\2">\1</a>', s)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    # Non-greedy: cells like "**MMA family**: mma.* … wgmma.*" contain bare
    # wildcard asterisks, which the old [^*]+ class could never match across.
    s = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", s)
    # italics: *word* pairs only — outside <code> spans, opening star must start
    # a word (so globs and mma.* … wgmma.* wildcards stay literal), content may
    # not cross a newline (never bridge two block-level elements).
    _segs = re.split(r"(<code[^>]*>[\s\S]*?</code>)", s)
    for _k in range(0, len(_segs), 2):
        _segs[_k] = re.sub(r"(?<![\w*])\*(?=[A-Za-z0-9])([^*\n]+?)\*(?![*\w])", r"<em>\1</em>", _segs[_k])
    s = "".join(_segs)
    # Evidence tags: [verified] / [secondary] / [not-checked] / [proprietary] /
    # [no-source] / [not ratified] -> coloured badges (explicit gaps, never blank).
    s = re.sub(r"\[([a-z][a-z\- ]*)\]",
               lambda m: badge(m.group(1)) or m.group(0), s)
    # Autolink bare/angle URLs and bare domain paths (incl. inside <code> spans) so
    # cheat-sheet references are clickable, not plain text. Angle forms are placeholder-
    # protected so the bare pass cannot nest anchors; existing <a> segments untouched.
    saved = []
    def _angle(m):
        saved.append('<a href="%s">%s</a>' % (m.group(1), m.group(1)))
        return "\x00%d\x00" % (len(saved) - 1)
    s = re.sub(r"&lt;(https?://[^&<>]+)&gt;", _angle, s)
    def _bare(m):
        u = m.group(0); trail = ""
        while u and u[-1] in ".,;:!?":
            trail = u[-1] + trail; u = u[:-1]
        if u.endswith(")") and u.count("(") < u.count(")"):
            trail = ")" + trail; u = u[:-1]
        href = u if u.startswith("http") else "https://" + u
        return '<a href="%s">%s</a>%s' % (href, u, trail)
    _url_re = r"(?<![\w\"=/.-])(?:https?://[^\s<>\"']+|www\.[^\s<>\"']+|(?:[a-z0-9-]+\.)+(?:com|org|net|io|dev|edu|ai|gov)(?:/[^\s<>\"']*)?)"
    parts = re.split(r"(<code>.*?</code>|<a href=\"[^\"]*\".*?</a>)", s)
    for i, part in enumerate(parts):
        if part.startswith("<a href"):
            continue
        if part.startswith("<code>"):
            inner = part[len("<code>"):-len("</code>")]
            parts[i] = "<code>" + re.sub(_url_re, _bare, inner) + "</code>"
        else:
            parts[i] = re.sub(_url_re, _bare, part)
    s = "".join(parts)
    for i, html_a in enumerate(saved):
        s = s.replace("\x00%d\x00" % i, html_a)
    return s


def highlight(code, lang):
    """Minimal syntax highlighting for asm/ptx-ish fenced blocks; everything else escaped."""
    code = html.escape(code)
    if lang in ("asm", "ptx", "sass", "gas"):
        code = re.sub(r"(?m)^(\s*)([a-z][a-z0-9_.]*)", r"\1<span class=\"tok-pre\">\2</span>", code)
        code = re.sub(r"\b(v|t[0-9]+|r[0-9]+|zr|sp|lr|pc|cpsr|x[0-9]+)\b",
                      r'<span class="tok-reg">\1</span>', code)
    elif lang == "text":
        pass  # plain escaped listing
    return code


# --- per-column table sizing (anti-squeeze) ---------------------------------
# Auto table layout with overflow-wrap:anywhere prose can squeeze a column down
# to a few px wide (cells then wrap one-or-two-chars per line — e.g. a ~34px
# first column). To prevent that, every table gets a <colgroup> whose per-column
# min-width is derived from the column's own header + cell content:
#   floor  = longest unbreakable token (word / evidence badge / code span), so
#            nothing is squeezed to char-per-line wrapping;
#   volume = the column's longest cell, sized to wrap to at most ~CELL_TARGET_LINES
#            lines at the table font, so content-heavy columns get proportional room;
#   clamp  = [COL_FLOOR, COL_CAP] keeps totals sane; wide tables (min-width sum
#            past the ~1192px content column, or >= WIDE_COLS columns) additionally
#            get the .scrollmax .freeze-first wrapper: horizontal-only scroll container,
#            sticky floating thead (solid bg), frozen first column.
COL_CW = 7.6            # px per character at the 13px table font (DejaVu-class metrics)
COL_PAD = 20            # cell padding (5px*2 sides) + border slack
COL_FLOOR = 56          # narrowest any column is allowed to be
COL_CAP = 340           # widest a single column may demand from min-widths
CELL_TARGET_LINES = 4   # volume sizing: longest cell wraps to ~this many lines
WIDE_SUM = 1000         # min-width sum above which a table is treated as "wide"
WIDE_COLS = 8            # column count at/above which a table is treated as "wide"


def _plain_text(frag):
    """Rendered-HTML fragment -> single-spaced plain text (tags stripped, entities unescaped)."""
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", frag))).strip()


def column_min_widths(header_cells, body_rows):
    """Per-column min-width px from header + body content (token floor + content volume)."""
    ncols = max([len(header_cells)] + [len(r) for r in body_rows]) if (header_cells or body_rows) else 0
    maxtok = [0] * ncols
    maxtok_hdr = [0] * ncols
    maxchars = [0] * ncols
    for cells in [header_cells] + body_rows:
        for c, frag in enumerate(cells):
            txt = _plain_text(frag)
            for tok in txt.split():
                if len(tok) > maxtok[c]:
                    maxtok[c] = len(tok)
            if cells is header_cells:
                for tok in txt.split():
                    if len(tok) > maxtok_hdr[c]:
                        maxtok_hdr[c] = len(tok)
            if len(txt) > maxchars[c]:
                maxchars[c] = len(txt)
    widths = []
    for c, (t, th, n) in enumerate(zip(maxtok, maxtok_hdr, maxchars)):
        # Header cells are bold: ~18% wider glyphs than body text at the same size.
        token_px = max(t, int(th * 1.18)) * COL_CW + COL_PAD
        volume_px = (n / CELL_TARGET_LINES) * COL_CW + COL_PAD
        widths.append(max(COL_FLOOR, min(COL_CAP, int(max(token_px, volume_px)))))
    return widths


def md_to_html(text, reserved):
    """Minimal Markdown -> HTML converter (headings w/ ids, tables, code, lists,
    blockquotes). Mirrors hwaccel/helpers/make_findings_html.py:md_to_html plus
    blockquote support and Liquid-raw-marker stripping for GitHub Pages safety.
    `reserved` is the shared heading-id set (mutated across chapters so ids are
    unique document-wide, same contract as hwaccel's)."""
    lines = text.splitlines()
    out, i = [], 0
    seen_ids = reserved
    in_code = False
    code_lang = ""
    code_buf = []
    while i < len(lines):
        ln = lines[i]
        stripped = ln.strip()
        # Strip Liquid raw markers so the output is safe under GitHub Pages Jekyll.
        if stripped.startswith('<p class="figure-label">'):
            out.append(stripped)
            i += 1
            continue
        if stripped.startswith('<div class="takeaways">'):
            block = [ln]
            i += 1
            while i < len(lines) and '</div>' not in block[-1]:
                block.append(lines[i])
                i += 1
            # raw takeaways block: convert md inline (`code`, **bold**) in the
            # text segments between tags so nothing leaks as literal markdown.
            # html.unescape first: inline() is escape-first, and the sources
            # already carry entities (e.g. "&amp;") that would double-escape.
            def _seg(t):
                parts = re.split(r"(<[^>]+>)", t)
                return "".join(inline(html.unescape(p)) if not p.startswith("<") else p
                               for p in parts)
            out.append('\n'.join(_seg(b) for b in block))
            continue
        # Raw-HTML block lines / comments pass through verbatim (the isagent
        # sources use an HTML-in-Markdown dialect; escape-first would show them
        # as literal text).
        if stripped.startswith("<!--") and stripped.endswith("-->"):
            out.append(stripped)
            i += 1
            continue
        if stripped.startswith("<script"):
            # Raw inline <script> blocks (e.g. sources/20-interactive-table-controls.md)
            # pass through verbatim: escaping them would leak the JavaScript as
            # visible text (user report 2026-12-29). Same contract as pagegen's
            # raw-HTML passthrough for the book family.
            block = [ln]
            i += 1
            while i < len(lines) and "</script>" not in block[-1]:
                block.append(lines[i])
                i += 1
            out.append("\n".join(block))
            continue
        if re.match(r"<table\b", stripped):
            block = [ln]
            i += 1
            while i < len(lines) and "</table>" not in block[-1]:
                block.append(lines[i])
                i += 1
            # raw HTML tables in sources may carry markdown inline syntax in
            # cell text (**bold**, `code`); convert it in text segments only
            # (tags/attributes pass through untouched)
            def _seg_inline(t):
                parts = re.split(r"(<[^>]+>)", t)

                def _conv(p):
                    p = re.sub(r"`([^`]+)`", r"<code>\1</code>", p)
                    p = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", p)
                    # italic outside <code> spans only (globs/wildcards in code stay literal)
                    subs = re.split(r"(<code[^>]*>[\s\S]*?</code>)", p)
                    for k in range(0, len(subs), 2):
                        subs[k] = re.sub(r"(?<![\w*])\*(?=[A-Za-z0-9])([^*\n]+?)\*(?![*\w])", r"<em>\1</em>", subs[k])
                    return "".join(subs)

                parts = [_conv(p) if not p.startswith("<") else p for p in parts]
                return "".join(parts)
            out.append('<div class="tablewrap scrollmax freeze-first">')
            out.append('\n'.join(_seg_inline(b) for b in block))
            out.append('</div>')
            continue
        if _BLOCK_TAG_RE.match(stripped):
            # raw HTML line: convert markdown inline syntax in text segments
            # (extracted sources mix **bold**/*italic* into raw prose lines)
            parts = re.split(r"(<[^>]+>)", stripped)
            out.append("".join(inline(p) if not p.startswith("<") else p for p in parts))
            i += 1
            continue
        if stripped.startswith("{% raw %}"):
            i += 1
            continue
        if stripped.startswith("{% endraw %}"):
            i += 1
            continue
        if stripped.startswith("```"):
            if in_code:
                lang = code_lang or "text"
                out.append(f'<pre data-lang="{html.escape(lang)}"><code>'
                           f"{highlight(chr(10).join(code_buf), lang)}</code></pre>")
                in_code = False
                code_buf = []
            else:
                in_code = True
                code_lang = stripped[3:].strip() or "text"
            i += 1
            continue
        if in_code:
            code_buf.append(ln)
            i += 1
            continue
        if not stripped:
            i += 1
            continue
        m = re.match(r"^(#{1,6})\s+(.*)$", stripped)
        if m:
            lvl = len(m.group(1))
            title = m.group(2).strip()
            hid = heading_slug(title)
            while hid in seen_ids:
                hid += "-2"
            seen_ids.add(hid)
            out.append(f'<h{lvl} id="{html.escape(hid, quote=True)}">{inline(title)}</h{lvl}>')
            i += 1
            continue
        if stripped.startswith("|"):
            rows = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                row = lines[i].strip()
                cells = [c.strip() for c in row.strip("|").split("|")]
                if not all(re.match(r"^:?-+:?$", c) for c in cells):
                    rows.append(cells)
                i += 1
            if rows:
                head_cells = [inline(c) for c in rows[0]]
                body_rows = [[inline(c) for c in r] for r in rows[1:]]
                minw = column_min_widths(head_cells, body_rows)
                colgroup = "<colgroup>" + "".join(
                    f'<col style="min-width:{w}px">' for w in minw) + "</colgroup>"
                thead = "<thead><tr>" + "".join(
                    f"<th>{c}</th>" for c in head_cells) + "</tr></thead>"
                tbody = "<tbody>" + "".join(
                    "<tr>" + "".join(f"<td>{c}</td>" for c in r) + "</tr>"
                    for r in body_rows) + "</tbody>"
                wide = sum(minw) > WIDE_SUM or len(head_cells) >= WIDE_COLS
                wrap_cls = "tablewrap scrollmax freeze-first" if wide else "tablewrap"
                out.append(f'<div class="{wrap_cls}"><table>{colgroup}{thead}{tbody}</table></div>')
            continue
        # Blockquote run (consecutive '>' lines)
        if stripped.startswith(">"):
            quote_lines = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                quote_lines.append(re.sub(r"^\s*>\s?", "", lines[i]))
                i += 1
            out.append("<blockquote><p>" +
                       inline(" ".join(q for q in quote_lines if q.strip())) +
                       "</p></blockquote>")
            continue
        if stripped.startswith("---") or stripped == "***":
            out.append("<hr>")
            i += 1
            continue
        m = re.match(r"^(\s*)([-*]|\d+\.)\s+(.*)$", ln)
        if m:
            ordered = m.group(2)[0].isdigit()
            tag = "ol" if ordered else "ul"
            out.append(f"<{tag}>")
            while i < len(lines):
                m2 = re.match(r"^(\s*)([-*]|\d+\.)\s+(.*)$", lines[i])
                if not m2:
                    break
                out.append(f"<li>{inline(m2.group(3))}</li>")
                i += 1
            out.append(f"</{tag}>")
            continue
        # Paragraph: join consecutive plain lines so wrapped source paragraphs
        # keep inline spans (**bold**/*italic*) closed across line breaks —
        # single-line paragraphs leaked unmatched ** as visible text.
        para = [stripped]
        i += 1
        while i < len(lines):
            nx = lines[i].strip()
            if (not nx or re.match(r"^(#{1,4}\s|\||[-*]\s|\d+\.\s|>|```|<|\{%|---)", nx)):
                break
            para.append(nx)
            i += 1
        out.append(f"<p>{inline(' '.join(para))}</p>")
    if in_code and code_buf:
        lang = code_lang or "text"
        out.append(f'<pre data-lang="{html.escape(lang)}"><code>'
                   f"{highlight(chr(10).join(code_buf), lang)}</code></pre>")
    return "\n".join(out)


def add_heading_permalinks(doc):
    """Add a # permalink to every heading (hwaccel pattern: existing heading ids are
    preserved as-is — cross-chapter uniqueness is guaranteed by md_to_html's shared
    reserved set; only id-less headings get a freshly slugged id)."""
    seen = set(re.findall(r'id="([^"]+)"', doc))

    def repl(m):
        level, attrs, inner = m.group(1), m.group(2), m.group(3)
        if re.search(r'class=["\']?perma\b', inner):
            return m.group(0)
        idm = re.search(r'id="([^"]+)"', attrs)
        if idm:
            hid = idm.group(1)
        else:
            hid = heading_slug(re.sub(r"<[^>]+>", "", inner)) or "section"
            base, n = hid, 2
            while hid in seen:
                hid = f"{base}-{n}"
                n += 1
            seen.add(hid)
            attrs = f'{attrs} id="{hid}"'
        anchor = (f'<a class=perma href="#{html.escape(hid)}" title="Link to this section" '
                  f'aria-label="Permalink to this section">#</a>')
        return f"<h{level}{attrs}>{inner} {anchor}</h{level}>"

    return re.sub(r"<h([1-6])([^>]*)>(.*?)</h\1>", repl, doc, flags=re.S)


ART_TOKEN_RE = re.compile(
    r"<h([1-6])([^>]*)>(.*?)</h\1>"
    r"|<div class=\"tablewrap[^\"]*\">"
    r"|<pre[^>]*>",
    re.S)


def caption_artifacts(doc):
    """Section-numbered captions for every table and code block (per-section counters).

    Mirrors hwaccel's number_figures approach: the section comes from the nearest
    preceding heading's numeric prefix ('2.1 ...') or, for un-numbered chapter H1s,
    from the H1 ordinal (which equals the chapter number, since chapters are 01..13
    in filename order and each has exactly one H1). Counters are per (section, kind).
    """
    counters = {}
    state = {"sec": "0", "h1": 0, "h2": 0, "h3": 0}
    last_heading = ""
    parts = []
    pos = 0

    def section_of(level, text):
        num = re.match(r"(\d+(?:\.\d+)*)\.?(?:\s|$)", text)
        if num:
            if level == 1:
                state["h2"] = state["h3"] = 0
            elif level == 2:
                state["h3"] = 0
            return num.group(1)
        if level == 1:
            state["h1"] += 1
            state["h2"] = state["h3"] = 0
            return str(state["h1"])
        if level == 2:
            state["h2"] += 1
            state["h3"] = 0
            return f"{state['h1']}.{state['h2']}" if state["h1"] else str(state["h2"])
        state["h3"] += 1
        base = f"{state['h1']}.{state['h2']}" if state["h1"] else str(state["h2"])
        return f"{base}.{state['h3']}"

    for m in ART_TOKEN_RE.finditer(doc):
        parts.append(doc[pos:m.start()])
        pos = m.end()
        tok = m.group(0)
        if tok.startswith("<h"):
            text = html.unescape(re.sub(r"<[^>]+>", " ", m.group(3)))
            text = re.sub(r"\s+", " ", text).strip()
            text = re.sub(r"\s*#\s*$", "", text)
            last_heading = text
            state["sec"] = section_of(int(m.group(1)), text)
            parts.append(tok)
            continue
        sec = state["sec"]
        ctx = html.escape(last_heading) if last_heading else ("table" if tok.startswith("<div") else "listing")
        if tok.startswith("<div"):
            key = (sec, "t")
            n = counters.get(key, 0) + 1
            counters[key] = n
            num = f"{sec}.{n}"
            if ctx.startswith("Master table at a glance"):
                # The executive-summary glance table is the document's Table 1,
                # not a nested section table (user directive 2026-12-22).
                num = "1"
            parts.append(f'<div class="figcap-top"><b>Table {num}:</b> {ctx}</div>')
        else:
            key = (sec, "c")
            n = counters.get(key, 0) + 1
            counters[key] = n
            lang = ""
            lm = re.search(r'data-lang="([^"]*)"', tok)
            if lm and lm.group(1) and lm.group(1) != "text":
                lang = f" — {lm.group(1)}"
            parts.append(f'<div class="figcap-top"><b>Code {sec}.{n}:</b> {ctx}{lang}</div>')
        parts.append(tok)
    parts.append(doc[pos:])
    return "".join(parts)


TPL = """<!doctype html>
<html lang=en><head><meta charset=utf-8>
<meta name=viewport content="width=device-width,initial-scale=1">
<meta name=description content="ISAgent — interactive, self-contained ISA reference atlas: master component table, per-family/version cheat sheets, cross-ISA equivalents.">
<title>ISAgent — Interactive ISA Atlas</title>
<style>__CSS__</style></head><body>
<header>
<h1>ISAgent — Interactive ISA Atlas</h1>
<p class=meta>Generated by <b>__MODEL__</b> (model) · __DATE__ · __NCH__ source chapters
(<code>isagent/sources/</code>) · evidence tags: __TAGS__ · fully self-contained HTML —
no external JS, CSS, fonts or images</p>
<p><strong>Foundation:</strong> new to instruction execution? Start with the <a href="../academy/index.html">Academy</a> Ch. 1 (CPUs) and Ch. 2 (GPUs) first.</p>
<nav>
<a href="../index.html" title="Back to the repository index">← Repository index</a>
<a href="#ch02" title="Master ISA component table">Master table</a>
<a href="#ch11" title="Cross-ISA equivalents">Equivalents</a>
<a href="#ch12" title="QEMU system-target inventory">QEMU targets</a>
<a href="#ch13" title="Cross-links (bidirectional)">Cross-links</a>
</nav>
</header>
<nav id=tabs>__TABS__</nav>
<div id=findbar><div id=find>
<input id=sectionq type=search placeholder="Search all chapters (e.g. SME, AVX-512, MFMA, AMX)" aria-label="Search all chapters" aria-controls=sectionhits autocomplete=off>
<input id=rowfilter type=search placeholder="Filter table rows (all tabs)…" aria-label="Filter table rows" autocomplete=off>
<span id=rowcount></span>
<ul id=sectionhits role=listbox aria-label="Matching sections" hidden></ul>
</div></div>
<main>
__PANELS__
</main>
<div id=ai-notice role=note><b>⚠ AI-generated — may have errors.</b> Verify formulas, instruction
encodings, and hardware claims against the cited primary sources before use.</div>
<footer>Generated by <code>isagent/helpers/make_isa_html.py</code> from the Markdown sources in
<code>isagent/sources/</code> (source of truth; regenerate with <code>python3 helpers/make_isa_html.py</code>).
Evidence model: <code>[verified]</code> = primary spec/manual, <code>[secondary]</code> = secondary source,
<code>[not-checked]</code> = not yet verified, <code>[proprietary]</code> = NDA/vendor-only,
<code>[no-source]</code> = no public source, <code>[not ratified]</code> = task group not ratified.
Shared scaffolding: <a href="../REPORTING.md">REPORTING.md</a>. AI-generated — may contain mistakes;
verify important claims against the cited sources.</footer>
<script>__JS__</script>
</body></html>
"""


def main():
    files = sorted(f for f in os.listdir(SOURCES) if f.endswith(".md") and not f.startswith("."))
    if not files:
        raise SystemExit(f"no Markdown sources found in {SOURCES}")
    reserved = set()
    panels = []
    tabs = []
    tag_counts = {t: 0 for t in EVIDENCE_TAGS}
    for fn in files:
        prefix = fn.split("-", 1)[0]
        pid = f"ch{prefix}"
        text = open(os.path.join(SOURCES, fn), errors="replace").read()
        for tag in EVIDENCE_TAGS:
            tag_counts[tag] += len(re.findall(rf"\[{re.escape(tag)}\]", text))
        if prefix in SHORT_LABELS:
            label = SHORT_LABELS[prefix]
        else:
            m = re.search(r"(?m)^#\s+(.+?)\s*$", text)
            label = f"{prefix} · {m.group(1) if m else prefix}"
        content = md_to_html(text, reserved)
        panels.append((pid, label, content))
        tabs.append(f'<button data-tab="{pid}">{html.escape(label)}</button>')

    tags_line = " · ".join(f"{tag_counts[t]} {t}" for t in EVIDENCE_TAGS)
    nchapters = len(panels)

    # --- Executive summary panel (first tab): scope, evidence census, condensed
    # master table (one headline row per family, derived from Ch. 2 Mat/Vec cells),
    # chapter map, takeaways. Inserted ahead of the chapter panels. ---
    def _cells(line):
        return [c.strip() for c in line.strip().strip("|").split("|")]
    glance_rows = []
    try:
        mt = open(os.path.join(SOURCES, "02-master-table.md"), errors="replace").read().splitlines()
        i = 0
        while i < len(mt):
            if mt[i].strip().startswith("|") and i + 1 < len(mt) and re.match(r"^\s*\|[\s:|-]+\|\s*$", mt[i + 1]):
                hdr = _cells(mt[i])[1:]
                rows = []
                j = i + 2
                while j < len(mt) and mt[j].strip().startswith("|"):
                    rows.append(_cells(mt[j])); j += 1
                for ci, fam in enumerate(hdr):
                    head = ""
                    for want in ("Mat", "Vec", "S-int"):
                        for r in rows:
                            if r and want in r[0] and len(r) > ci + 1:
                                c = r[ci + 1]
                                c = re.sub(r"\[([^\]]*)\]\(([^)]*)\)", r"\1", c)  # [text](url) -> text
                                c = c.replace("`", "")  # strip inline-code markers
                                head = re.sub(r"\s+", " ", c).strip()
                                break
                        if head:
                            break
                    glance_rows.append((fam, head))
                i = j
                continue
            i += 1
    except OSError:
        pass
    glance_trs = "".join(
        f"<tr><td><strong>{html.escape(f)}</strong></td><td>{inline(h)}</td></tr>"
        for f, h in glance_rows if f and h and h.strip())
    chmap = "".join(
        f'<li><button type="button" data-tab="{pid}">{html.escape(label)}</button></li>'
        for pid, label, _ in panels)
    exec_body = (
        "<h2>Executive summary</h2>"
        "<p>This atlas catalogues every instruction-set architecture referenced across the "
        "repository — CPU, GPU, and ASIC/NPU families — as component-class tables plus "
        "per-family cheat sheets, with cross-ISA equivalents for matrix/vector operations.</p>"
        f"<p><strong>Evidence census:</strong> {html.escape(tags_line)} — every cell carries "
        "its tag; gaps are marked, never blank.</p>"
        "<h3>Master table at a glance</h3>"
        "<p>One headline row per ISA family, condensed from the Ch. 2 master table "
        "(matrix/vector headline cells). Full component-by-family counts live in Ch. 2.</p>"
        '<div class="tablewrap scrollmax freeze-first"><table><caption><b>Executive summary / Master table at a glance.</b> Family headlines derived from Ch. 2 component cells.</caption>'
        "<thead><tr><th>ISA family</th><th>Headline (Mat/Vec cells, Ch. 2)</th></tr></thead>"
        f"<tbody>{glance_trs}</tbody></table></div>"
        "<h3>Chapter map</h3>"
        f'<ol class="chmap">{chmap}</ol>'
        '<div class="takeaways"><strong>Takeaways — Executive summary</strong><ul>'
        "<li>Start from the master table for breadth, then drop into the family chapter for instruction-level detail.</li>"
        "<li>Equivalents (Ch. 12) translate between MFMA/WMMA/WGMMA/mma.sync/AMX/SME matrix ops; Ch. 2 is the counting layer.</li>"
        "<li>SPIR-V (Ch. 10) is the portable IR layer — formal semantics stay canonical in tensorverify.</li>"
        "<li>Untagged or not-checked cells are explicit gaps with resolution paths, not omissions.</li>"
        "</ul></div>")
    panels.insert(0, ("summary", "Executive summary", exec_body))
    tabs.insert(0, '<button data-tab="summary">Executive summary</button>')

    panels_html = "\n".join(
        f'<section class="panel{" on" if i == 0 else ""}" id="{pid}">{body}</section>'
        for i, (pid, label, body) in enumerate(panels))
    # Reader theme variables (shared reader_controls): light values are this
    # page's committed palette verbatim; dark values derived from the repo
    # reference dark set with the page's accent hues adapted.
    _light = rc.isa_light()
    page = (TPL.replace("__CSS__", CSS.replace("__ROOTVARS__", rc._v(_light))).replace("__JS__", JS)
            .replace("__MODEL__", html.escape(MODEL))
            .replace("__DATE__", html.escape(DATE))
            .replace("__NCH__", str(nchapters))
            .replace("__TAGS__", tags_line)
            .replace("__TABS__", "\n".join(tabs))
            .replace("__PANELS__", panels_html))
    page = add_heading_permalinks(page)
    page = caption_artifacts(page)
    # Reader theme + layout switcher (shared reader_controls): this page is
    # tab-native (nav#tabs) -> default layout stays tabs; sidebar mode renders
    # the tab list as a vertical sidebar column. Light/Dark/Auto via ra-theme.
    # Page-specific layout CSS: nav#tabs is the chapter navigation in BOTH
    # layouts (horizontal bar in tabs mode, vertical sidebar in sidebar mode),
    # so the header's unnamed <nav> chapter chips (Master table / Equivalents /
    # QEMU targets / Cross-links) duplicate it and are hidden in every layout
    # (BACKLOG B3); the back-link (href^= not "#") stays visible in both
    # layouts (directive: never hide back-links).
    _isa_layout_css = rc.layout_tabs_to_sidebar(
        'header nav a[href^="#"]{display:none}')
    page = rc.inject(page, "hw", _light, rc.isa_dark(),
                     default_layout="sidebar",
                     layout_css=_isa_layout_css)

    out_name = f"isagent-{MODELNAME}-{DATE}.html"
    out_path = os.path.join(BASE, out_name)
    with open(out_path, "w", encoding="utf-8") as f:
        page = rc.linkify(page)  # bare URLs in text -> anchors (user report 2026-12-22)
        f.write(page)
    index_path = os.path.join(BASE, "index.html")
    shutil.copyfile(out_path, index_path)
    n_tables = len(re.findall(r'<div class="tablewrap', page))
    n_wide = len(re.findall(r'<div class="tablewrap scrollmax', page))
    n_pre = len(re.findall(r"<pre ", page))
    n_headings = len(re.findall(r"<h[1-6][ >]", page))
    print(f"wrote {os.path.relpath(out_path, os.path.dirname(BASE))}: {len(page)//1024} KB, "
          f"{len(panels)} chapter panels, {n_headings} headings, {n_tables} tables "
          f"({n_wide} wide/scrollable), {n_pre} code blocks; "
          f"copied to isagent/index.html")


if __name__ == "__main__":
    main()
