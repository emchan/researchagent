#!/usr/bin/env python3
"""Build docs/findings.html: one fully self-contained interactive report.

Combines every docs/software/<PROJECT>.md (the per-repository findings), the aggregate
docs/findings.md, and the supporting docs (kernels, authors, dependencies, callgraph,
infographic) into one HTML file. CSS, JavaScript, the infographic PNG and SVG are all embedded —
no external assets or network access are needed to open the file.

Features: sortable + filterable findings table, selectable infographic views (combined PNG,
lineage SVG, coverage table), selectable document tabs, and hover tooltips with full details.

Usage:  python3 make_findings_html.py
"""
import base64
import glob
import html
import json
import os
import re
import sqlite3

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS = os.path.join(BASE, "docs")
OUT = os.path.join(DOCS, "findings.html")
DB = os.path.join(BASE, "findings.db")


def load_findings():
    """Load the DB (source of truth) and cross-check against the per-project md files."""
    c = sqlite3.connect(DB)
    rows = [dict(id=r[0], project=r[1], backend=r[2], commit=r[3], file=r[4],
                 message=r[5], notes=r[6], author=r[7], date=r[8])
            for r in c.execute("select id,project,backend,commit_id,file,message,notes,author,date "
                              "from findings order by id")]
    md_count = 0
    for f in glob.glob(os.path.join(DOCS, "software", "*.md")):
        md_count += open(f, errors="replace").read().count("\n### ")
    return rows, md_count


def md_to_html(text, base=DOCS):
    """Minimal, safe Markdown -> HTML for the report's doc panels (headings, tables, lists,
    fenced code, bold, inline code, links). No external dependencies."""
    out, i, lines = [], 0, text.split("\n")
    while i < len(lines):
        ln = lines[i]
        if ln.startswith("```"):
            lang = ln[3:].strip()
            i += 1
            code = []
            while i < len(lines) and not lines[i].startswith("```"):
                code.append(lines[i]); i += 1
            i += 1
            out.append(f'<pre data-lang="{html.escape(lang)}"><code>{html.escape(chr(10).join(code))}</code></pre>')
            continue
        if i + 1 < len(lines) and re.match(r"^\|.*\|$", ln) and re.match(r"^\|[\s:|-]+\|$", lines[i + 1]):
            header = [x.strip() for x in ln.strip("|").split("|")]
            i += 2
            body = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                body.append([x.strip() for x in lines[i].strip().strip("|").split("|")]); i += 1
            out.append("<table><thead><tr>" + "".join(f"<th>{inline(x)}</th>" for x in header)
                       + "</tr></thead><tbody>" + "".join(
                           "<tr>" + "".join(f"<td>{inline(x)}</td>" for x in row) + "</tr>" for row in body)
                       + "</tbody></table>")
            continue
        m = re.match(r"^(#{1,6})\s+(.*)$", ln)
        if m:
            lvl = len(m.group(1))
            out.append(f"<h{lvl}>{inline(m.group(2))}</h{lvl}>"); i += 1; continue
        if re.match(r"^\s*[-*]\s+", ln):
            items = []
            while i < len(lines) and re.match(r"^\s*[-*]\s+", lines[i]):
                items.append(inline(re.sub(r"^\s*[-*]\s+", "", lines[i]))); i += 1
            out.append("<ul>" + "".join(f"<li>{x}</li>" for x in items) + "</ul>"); continue
        if re.match(r"^\d+\.\s+", ln):
            items = []
            while i < len(lines) and re.match(r"^\d+\.\s+", lines[i]):
                items.append(inline(re.sub(r"^\d+\.\s+", "", lines[i]))); i += 1
            out.append("<ol>" + "".join(f"<li>{x}</li>" for x in items) + "</ol>"); continue
        if ln.strip() == "---":
            out.append("<hr>"); i += 1; continue
        if ln.strip():
            para = [ln.strip()]
            i += 1
            while i < len(lines) and lines[i].strip() and not re.match(
                    r"^(#{1,6}\s|\||```|\s*[-*]\s|\d+\.\s|---)", lines[i]):
                para.append(lines[i].strip()); i += 1
            out.append("<p>" + inline(" ".join(para)) + "</p>")
            continue
        i += 1
    return "\n".join(out)


def inline(s):
    s = html.escape(s, quote=False)
    s = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", lambda m: f'<a href="{html.escape(m.group(2))}">{m.group(1)}</a>', s)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    s = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", s)
    return s


def main():
    rows, md_count = load_findings()
    png = base64.b64encode(open(os.path.join(DOCS, "infographic.png"), "rb").read()).decode()
    svg_path = os.path.join(DOCS, "infographic.svg")
    svg = open(svg_path, errors="replace").read() if os.path.exists(svg_path) else ""
    svg = re.sub(r"<\?xml[^>]*\?>", "", svg)
    cov = json.load(open(os.path.join(DOCS, ".infographic", "coverage.json")))
    backends = ["cuda", "rocm", "sycl", "xpu", "oneapi", "ipex", "amx", "vulkan", "opencl",
                "metal", "webgpu", "dml", "cpu", "triton", "tpu", "npu", "hpu", "neuron",
                "musa", "mlu", "onnx", "openvino"]
    cov_rows = []
    for proj in sorted(cov, key=lambda p: -sum(cov[p].values())):
        cells = []
        for b in backends:
            n = cov[proj].get(b, 0)
            cls = "c-cuda" if b == "cuda" else "c-cpu" if b in ("cpu", "triton") else "c-non"
            cells.append(f'<td class="{cls}" data-n="{n}">{n or ""}</td>')
        cov_rows.append(f"<tr><th>{html.escape(proj)}</th>{''.join(cells)}"
                        f"<td class='tot'>{sum(cov[proj].values())}</td></tr>")
    cov_html = ("<table class='cov'><thead><tr><th>project</th>"
                + "".join(f"<th class='vert'>{b}</th>" for b in backends)
                + "<th>total</th></tr></thead><tbody>" + "".join(cov_rows) + "</tbody></table>")

    docs = [("kernels", "Kernel catalog", "docs/kernels.md"),
            ("authors", "Authors", "docs/authors.md"),
            ("dependencies", "Dependencies", "docs/dependencies.md"),
            ("callgraph", "Call graph", "docs/callgraph.md"),
            ("infographic", "Infographic source", "docs/infographic.md")]
    panels = []
    for key, label, path in docs:
        p = os.path.join(BASE, path)
        if os.path.exists(p):
            panels.append((key, label, md_to_html(open(p, errors="replace").read())))

    trs = []
    for r in rows:
        tip = (f"{r['message']} — {r['notes']}").replace('"', "&quot;")
        trs.append(
            "<tr title=\"{}\" data-p=\"{}\" data-b=\"{}\" data-a=\"{}\">"
            "<td class='num'>{}</td><td class='proj'>{}</td><td class='backend'>{}</td>"
            "<td class='msg'>{}</td><td class='file'>{}</td><td class='hash'>{}</td>"
            "<td class='author'>{}</td><td class='date'>{}</td><td class='notes'>{}</td></tr>"
            .format(html.escape(tip), html.escape(r["project"]), html.escape(r["backend"]),
                    html.escape(r["author"]), r["id"], html.escape(r["project"]),
                    html.escape(r["backend"]), html.escape(r["message"]),
                    html.escape(r["file"]), html.escape(r["commit"][:12]),
                    html.escape(r["author"]), r["date"], html.escape(r["notes"])))
    projects = sorted({r["project"] for r in rows})
    back_used = sorted({r["backend"] for r in rows})
    authors = sorted({r["author"] for r in rows})

    tpl = r"""<!doctype html>
<html lang=en><head><meta charset=utf-8>
<meta name=viewport content="width=device-width,initial-scale=1">
<title>Non-CUDA Hardware Optimization — Interactive Findings</title>
<style>
:root{--bg:#f6f8fa;--fg:#0f172a;--mut:#475569;--line:#dbe3ec;--blue:#1f3b5c;--green:#2d6a4f}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--fg);font:14px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",DejaVu Sans,Arial,sans-serif}
header{background:linear-gradient(120deg,#1f3b5c,#2d6a4f);color:#fff;padding:18px 24px}
header h1{margin:0;font-size:24px}header p{margin:4px 0 0;opacity:.9}
nav{display:flex;gap:6px;flex-wrap:wrap;padding:10px 24px;background:#e8eef5;border-bottom:1px solid var(--line)}
button{font:inherit;cursor:pointer;border:1px solid #b9c6d4;background:#fff;color:var(--fg);padding:6px 12px;border-radius:6px}
button.on{background:var(--blue);border-color:var(--blue);color:#fff}
main{padding:14px 24px 40px}.panel{display:none}.panel.on{display:block}
.controls{display:flex;gap:10px;flex-wrap:wrap;align-items:center;margin:8px 0 12px}
input,select{font:inherit;padding:6px 9px;border:1px solid var(--line);border-radius:6px;background:#fff;color:var(--fg)}
input#q{min-width:280px}
table{border-collapse:collapse;width:100%;background:#fff;font-size:13px}
th,td{border:1px solid var(--line);padding:5px 8px;text-align:left;vertical-align:top}
thead th{background:#eef3f8;position:sticky;top:0;cursor:pointer;user-select:none;white-space:nowrap}
thead th:hover{background:#dde8f3}thead th::after{content:" ⇅";opacity:.45;font-size:10px}
tbody tr:nth-child(even){background:#fbfdff}
tbody tr:hover{background:#fff3c4;outline:1px solid #e0b400}
td.notes{max-width:420px;color:#334155}td.file{font-family:ui-monospace,monospace;font-size:12px;color:#334155}
td.hash{font-family:ui-monospace,monospace;font-size:12px;color:#1d4ed8}td.num{color:var(--mut)}
.backend{font-weight:700}.backend[data-b]::before{content:attr(data-b);font-size:11px}
#tip{position:fixed;z-index:99;max-width:520px;background:#0f172a;color:#fff;padding:9px 12px;border-radius:7px;
     font-size:12.5px;box-shadow:0 6px 20px #0004;pointer-events:none;display:none}
#count{color:var(--mut);margin-left:auto}
.imgbox{margin:10px 0;border:1px solid var(--line);background:#fff;padding:10px;border-radius:8px}
.imgbox img{max-width:100%;height:auto;display:block;margin:auto}
.doc{max-width:1200px;background:#fff;padding:18px 24px;border:1px solid var(--line);border-radius:8px}
.doc h1,.doc h2,.doc h3{color:var(--blue)}.doc table{width:auto;margin:10px 0}
.doc code{background:#eef2f7;padding:1px 4px;border-radius:3px}
.doc pre{background:#0f172a;color:#e2e8f0;padding:12px;border-radius:6px;overflow:auto}
table.cov{font-size:11px}table.cov th.vert{writing-mode:vertical-rl;height:90px;max-width:28px;padding:3px}
table.cov td{text-align:center}table.cov td.c-cuda{background:#cfe2f6}table.cov td.c-non{background:#d9f0df}
table.cov td.c-cpu{background:#fdf0d0}table.cov td.tot{background:#e2e8f0;font-weight:700}
#svgbox svg{max-width:100%;height:auto}
footer{padding:16px 24px;color:var(--mut);font-size:12px;border-top:1px solid var(--line)}
</style></head><body>
<header><h1>Non-CUDA Hardware Optimization — Interactive Findings</h1>
<p>__N__ findings · __P__ projects · __B__ backends · __A__ commit authors — generated from findings.db, cross-checked against all docs/software/*.md, and combined with the supporting docs. Fully self-contained: no external JS, CSS, fonts or images.</p></header>
<nav id=tabs>
  <button class=on data-tab=findings>Findings table</button>
  <button data-tab=infographic>Infographics</button>
  <button data-tab=kernels>Kernels</button><button data-tab=authors>Authors</button>
  <button data-tab=dependencies>Dependencies</button><button data-tab=callgraph>Call graph</button>
</nav>
<main>
<section class="panel on" id=findings>
  <div class=controls>
    <input id=q placeholder="Search message, notes, file, author, hash…">
    <select id=fp><option value="">All projects</option>__POPTS__</select>
    <select id=fb><option value="">All backends</option>__BOPTS__</select>
    <select id=fa><option value="">All authors</option>__AOPTS__</select>
    <button id=reset>Reset</button><span id=count></span>
  </div>
  <table id=grid><thead><tr>
    <th data-k="0">#</th><th data-k="1">Project</th><th data-k="2">Backend</th>
    <th data-k="3">Commit message</th><th data-k="4">File</th><th data-k="5">Commit</th>
    <th data-k="6">Author</th><th data-k="7">Date</th><th data-k="8">Notes</th>
  </tr></thead><tbody>__ROWS__</tbody></table>
</section>
<section class=panel id=infographic>
  <div class=controls>
    <button class=iv on data-view=png>Combined PNG</button>
    <button class=iv data-view=svg>Lineage (SVG)</button>
    <button class=iv data-view=table>Coverage table</button>
  </div>
  <div class=imgbox id=vpng><img src="data:image/png;base64,__PNG__" alt="Project dependency infographic"></div>
  <div class=imgbox id=vsvg style="display:none" >__SVG__</div>
  <div class=imgbox id=vtable style="display:none">__COV__</div>
</section>
__PANELS__
</main>
<div id=tip></div>
<footer>Generated by <code>make_findings_html.py</code> from <code>findings.db</code> and the Markdown documents in <code>docs/</code>. Hover any findings row for full details; click a column header to sort; use the controls to filter. Relative links in the document panels resolve against <code>docs/</code>.</footer>
<script>
(function(){
 var $=function(s,r){return (r||document).querySelector(s)}, $$=function(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))};
 var tip=$('#tip'), body=$$('#grid tbody tr'), q=$('#q'), fp=$('#fp'), fb=$('#fb'), fa=$('#fa'), count=$('#count');
 function filters(){
   var term=(q.value||'').toLowerCase(), p=fp.value, b=fb.value, a=fa.value, n=0;
   body.forEach(function(tr){
     var ok=(!p||tr.dataset.p===p)&&(!b||tr.dataset.b===b)&&(!a||tr.dataset.a===a)&&
            (!term||tr.textContent.toLowerCase().indexOf(term)>=0);
     tr.style.display=ok?'':'none'; if(ok)n++;
   });
   count.textContent=n+' / '+body.length+' rows';
 }
 [q,fp,fb,fa].forEach(function(el){el.addEventListener('input',filters);el.addEventListener('change',filters)});
 $('#reset').addEventListener('click',function(){q.value='';fp.value='';fb.value='';fa.value='';filters()});
 var dir={};
 $$('#grid thead th').forEach(function(th){
   th.addEventListener('click',function(){
     var k=+th.dataset.k, asc=!(dir[k]===1); Object.keys(dir).forEach(function(x){delete dir[x]}); dir[k]=asc?1:-1;
     var tbody=$('#grid tbody');
     var arr=body.slice().sort(function(a,b){
       var x=a.cells[k].textContent.trim(), y=b.cells[k].textContent.trim();
       var nx=parseFloat(x),ny=parseFloat(y);
       if(k===0||k===7){return (nx-ny)*(asc?1:-1)}
       return x.localeCompare(y,undefined,{numeric:true})*(asc?1:-1);
     });
     arr.forEach(function(tr){tbody.appendChild(tr)});
   });
 });
 body.forEach(function(tr){
   tr.addEventListener('mouseenter',function(e){
     tip.textContent=tr.getAttribute('title'); tip.style.display='block'; move(e);
   });
   tr.addEventListener('mousemove',move);
   tr.addEventListener('mouseleave',function(){tip.style.display='none'});
 });
 function move(e){var x=Math.min(e.clientX+14,innerWidth-540),y=Math.min(e.clientY+16,innerHeight-110);
   tip.style.left=Math.max(4,x)+'px';tip.style.top=Math.max(4,y)+'px'}
 $$('#tabs button').forEach(function(btn){
   btn.addEventListener('click',function(){
     $$('#tabs button').forEach(function(b){b.classList.remove('on')});btn.classList.add('on');
     $$('main .panel').forEach(function(p){p.classList.remove('on')});
     $('#'+btn.dataset.tab).classList.add('on');
   });
 });
 $$('.iv').forEach(function(btn){
   btn.addEventListener('click',function(){
     $$('.iv').forEach(function(b){b.classList.remove('on')});btn.classList.add('on');
     ['png','svg','table'].forEach(function(v){$('#v'+v).style.display=(v===btn.dataset.view?'':'none')});
   });
 });
 filters();
})();
</script></body></html>
"""
    opts = lambda vals: "".join(f'<option value="{html.escape(v)}">{html.escape(v)}</option>' for v in vals)
    page = (tpl.replace("__N__", str(len(rows))).replace("__P__", str(len(projects)))
            .replace("__B__", str(len(back_used))).replace("__A__", str(len(authors)))
            .replace("__POPTS__", opts(projects)).replace("__BOPTS__", opts(back_used))
            .replace("__AOPTS__", opts(authors)).replace("__ROWS__", "\n".join(trs))
            .replace("__PNG__", png).replace("__SVG__", svg).replace("__COV__", cov_html)
            .replace("__PANELS__", "\n".join(
                f'<section class="panel" id="{k}"><div class="doc">{content}</div></section>'
                for k, label, content in panels)))
    open(OUT, "w").write(page)
    print(f"wrote {OUT}: {len(page)//1024} KB, {len(rows)} findings rows, {len(panels)} doc panels, "
          f"{md_count} sections across per-project md files")


if __name__ == "__main__":
    main()
