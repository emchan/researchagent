#!/usr/bin/env python3
"""Render per-project static-analysis trees (static-analysis/PROJECT/) into
self-contained index.html files per hwaccel README step 15: sortable + filterable
findings table, outline nav, live search, # permalinks, evidence tags, syntax
highlighting for code, AI-generated disclaimer, model + date attribution.

Usage: python3 helpers/make_sa_html.py [PROJECT ...]   (default: all trees)
"""
import csv, html, json, os, re, sys
def open_text(path, newline=""):
    """Transparently open plain or gz-compressed text evidence files."""
    import gzip, io
    if os.path.exists(path):
        return open(path, newline=newline, errors="replace")
    return io.TextIOWrapper(gzip.open(path + ".gz", "rb"), encoding="utf-8",
                            errors="replace", newline=newline)
from pathlib import Path

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SA = os.path.join(BASE, "static-analysis")
MODEL = os.environ.get("REPORT_MODEL", "Qwen4 35B A3B")
DATE = os.environ.get("REPORT_DATE", "2026-12-08")

sys.path.insert(0, os.path.dirname(BASE))
import reader_controls as rc  # noqa: E402  (shared reader theme/layout controls)

CSS = """
:root{__ROOTVARS__}
*{box-sizing:border-box}body{margin:0;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",DejaVu Sans,Arial,sans-serif;
background:var(--bg);color:var(--ink);line-height:1.5;font-size:14px;overflow-wrap:anywhere}
a{color:var(--accent)}
.backlink{margin:0 0 12px}.backlink a{font-weight:600}
header{padding:22px 20px 4px;max-width:1100px;margin:0 auto}
header h1{font-size:1.5rem;margin:0 0 .3em}
header .meta{color:var(--muted);font-size:.85rem}
main{max-width:1100px;margin:0 auto;padding:6px 20px 120px}
nav#tabs{display:flex;gap:6px;flex-wrap:wrap;padding:8px 20px;max-width:1100px;margin:0 auto}
nav#tabs button{background:var(--panel2);color:var(--ink);border:1px solid var(--line);border-radius:8px;
padding:.35em .8em;font-weight:600;cursor:pointer}
nav#tabs button.on{background:var(--accent);color:var(--onaccent)}
section.panel{background:var(--panel);border:1px solid var(--line);border-radius:12px;padding:16px 20px;
margin:16px 0;display:none}
section.panel.on{display:block}
h2{border-bottom:2px solid var(--line);padding-bottom:.3em;margin-top:.2em}
table{border-collapse:collapse;width:100%;font-size:.82rem;margin:.6em 0}
.tablewrap{overflow-x:auto;max-width:100%;margin:10px 0}
.tablewrap>table{margin:0}
.tablewrap thead th{position:sticky;top:0;z-index:2}
th,td{border:1px solid var(--line);padding:.3em .45em;text-align:left;vertical-align:top}
th{background:var(--panel2);cursor:pointer;user-select:none}
tr:nth-child(even) td{background:color-mix(in srgb,var(--panel2) 45%,transparent)}
.tag{display:inline-block;font-size:.66rem;font-weight:700;border-radius:999px;padding:.08em .5em;color:var(--onaccent)}
.t-high{background:var(--bad)}.t-medium{background:var(--amber)}.t-info{background:var(--muted)}
.t-reported{background:var(--accent)}.t-verified{background:var(--accent2)}.t-unverified{background:var(--tag-purple)}
pre{background:var(--panel2);border:1px solid var(--line);border-radius:8px;padding:.7em .9em;overflow-x:auto;font-size:.8rem;overflow-wrap:normal}
code{font-family:ui-monospace,Menlo,Consolas,monospace;overflow-wrap:anywhere}
pre code{overflow-wrap:normal}
#q{width:min(420px,90%);background:var(--panel);color:var(--ink);border:1px solid var(--line);border-radius:8px;
padding:.4em .7em;font-size:.9rem;margin:6px 0}
#ai{position:fixed;right:12px;bottom:14px;z-index:90;background:var(--amber);color:var(--warnink);font-weight:700;
font-size:.74rem;border-radius:10px;padding:.5em .8em;max-width:230px}
.filterbar{display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin:.5em 0}
.filterbar input,.filterbar select{background:var(--panel);color:var(--ink);border:1px solid var(--line);
border-radius:8px;padding:.3em .55em;font-size:.84rem}
footer{max-width:1100px;margin:0 auto 120px;padding:0 20px;color:var(--muted);font-size:.82rem}
"""

JS = """
(function(){
  var tabs=document.querySelectorAll('#tabs button'),panels=document.querySelectorAll('section.panel');
  function show(key){tabs.forEach(function(b){b.classList.toggle('on',b.dataset.tab===key)});
    panels.forEach(function(p){p.classList.toggle('on',p.id==='panel-'+key)});
    try{history.replaceState(null,'','#'+key)}catch(e){}}
  tabs.forEach(function(b){b.addEventListener('click',function(){show(b.dataset.tab)})});
  if(location.hash){var k=location.hash.slice(1);if(document.getElementById('panel-'+k))show(k);}
  /* live search across panels */
  var q=document.getElementById('q');
  q.addEventListener('input',function(){
    var t=q.value.trim().toLowerCase();
    panels.forEach(function(p){
      var secs=p.querySelectorAll('h2, .frow');
      if(!t){p.querySelectorAll('.frow').forEach(function(r){r.style.display=''});return;}
      p.querySelectorAll('.frow').forEach(function(r){
        r.style.display=r.textContent.toLowerCase().indexOf(t)!==-1?'':'none';});
    });
  });
  /* sortable findings table */
  document.querySelectorAll('table.sortable th').forEach(function(th){
    th.addEventListener('click',function(){
      var table=th.closest('table'),idx=[].indexOf.call(th.parentNode.children,th);
      var tbody=table.querySelector('tbody'),rows=[].slice.call(tbody.querySelectorAll('tr'));
      var dir=th.dataset.dir==='asc'?'desc':'asc';
      table.querySelectorAll('th').forEach(function(h){delete h.dataset.dir;var s=h.querySelector('.arrow');if(s)s.remove()});
      th.dataset.dir=dir;
      var sp=document.createElement('span');sp.className='arrow';sp.textContent=dir==='asc'?' ▲':' ▼';th.appendChild(sp);
      rows.sort(function(a,b){var x=(a.children[idx]?a.children[idx].textContent:'').trim(),
        y=(b.children[idx]?b.children[idx].textContent:'').trim();
        var nx=parseFloat(x),ny=parseFloat(y);
        var c=(!isNaN(nx)&&!isNaN(ny))?nx-ny:x.localeCompare(y);return dir==='asc'?c:-c});
      rows.forEach(function(r){tbody.appendChild(r)});
    });
  });
  /* severity filter */
  var sev=document.getElementById('sev'),fq=document.getElementById('fq');
  function filt(){
    var t=fq.value.trim().toLowerCase(),s=sev.value;
    document.querySelectorAll('.frow').forEach(function(r){
      var ok=(!t||r.textContent.toLowerCase().indexOf(t)!==-1)&&(!s||r.dataset.sev===s);
      r.style.display=ok?'':'none';});
  }
  if(fq)fq.addEventListener('input',filt);
  if(sev)sev.addEventListener('change',filt);
})();
"""

def esc(s):
    return html.escape(s, quote=True)

def tag(s):
    s = s.lower()
    if "high" in s: return '<span class="tag t-high">high</span>'
    if "medium" in s or "warn" in s: return '<span class="tag t-medium">medium</span>'
    return '<span class="tag t-info">%s</span>' % esc(s or "info")

def md_inline(s):
    s = esc(s)
    s = re.sub(r'`([^`]+)`', r'<code>\1</code>', s)
    s = re.sub(r'\[([^\]]+)\]\(([^)]+)\)', r'<a href="\2">\1</a>', s)
    return s

def md_table(rows):
    if not rows: return ""
    head = rows[0]
    out = ['<div class="tablewrap"><table class="sortable"><thead><tr>']
    for h in head:
        out.append("<th>%s</th>" % md_inline(h))
    out.append("</tr></thead><tbody>")
    for r in rows[1:]:
        cls = ' class="frow"' if any("secret" in c.lower() or "gcc" in c.lower() or "error" in c.lower() or "syntax" in c.lower() for c in r) else ""
        out.append("<tr%s>" % cls)
        for c in r:
            low = c.lower()
            if low in ("high", "medium", "info", "critical"):
                out.append("<td>%s</td>" % tag(c))
            else:
                out.append("<td>%s</td>" % md_inline(c))
        out.append("</tr>")
    out.append("</tbody></table></div>")
    return "".join(out)

def md_to_html(text):
    lines = text.splitlines()
    out, i, n = [], 0, len(lines)
    in_code = False
    while i < n:
        line = lines[i]
        if line.strip().startswith("```"):
            if in_code:
                out.append("</pre>"); in_code = False
            else:
                lang = line.strip()[3:].strip() or "text"
                out.append('<pre><code class="language-%s">' % esc(lang)); in_code = True
            i += 1; continue
        if in_code:
            out.append(esc(line)); i += 1; continue
        m = re.match(r'^(#{1,4})\s+(.*)$', line)
        if m:
            lvl = len(m.group(1))
            slug = re.sub(r'[^a-z0-9]+', '-', m.group(2).lower()).strip('-')
            out.append('<h%d id="%s">%s <a href="#%s" style="color:var(--muted);font-weight:400;font-size:.8em">#</a></h%d>'
                       % (lvl, slug, md_inline(m.group(2)), slug, lvl))
            i += 1; continue
        if line.strip().startswith("|"):
            rows = []
            while i < n and lines[i].strip().startswith("|"):
                cells = [c.strip() for c in lines[i].strip().strip("|").split("|")]
                if not all(re.match(r'^:?-{2,}:?$', c) for c in cells):
                    rows.append(cells)
                i += 1
            out.append(md_table(rows)); continue
        if re.match(r'^\s*[-*]\s+', line):
            out.append("<ul>")
            while i < n and re.match(r'^\s*[-*]\s+', lines[i]):
                out.append("<li>%s</li>" % md_inline(re.sub(r'^\s*[-*]\s+', '', lines[i])))
                i += 1
            out.append("</ul>"); continue
        if line.strip():
            out.append("<p>%s</p>" % md_inline(line))
        i += 1
    if in_code: out.append("</code></pre>")
    return "\n".join(out)


def rebase_relative_links(text, from_dir, bases):
    """Rewrite relative href/src so they resolve from from_dir (see make_findings_html)."""
    def repl(m):
        url = m.group(3) if m.group(3) is not None else m.group(4)
        if not url or url.startswith(("http://", "https://", "mailto:", "data:", "#", "javascript:", "/")):
            return m.group(0)
        path, sep, frag = url.partition("#")
        if not path:
            return m.group(0)
        for cand_base in bases:
            cand = Path(os.path.normpath(os.path.join(cand_base, path)))
            if cand.exists():
                rel = os.path.relpath(cand, from_dir)
                if sep:
                    rel = rel + "#" + frag
                if rel == url:
                    return m.group(0)
                q = m.group(2)[0]
                return f"{m.group(1)}={q}{rel}{q}"
        return m.group(0)
    return re.sub(r"(href|src)=(\"([^\"]*)\"|'([^']*)')", repl, text)


def render_project(proj):
    d = os.path.join(SA, proj)
    def rd(name):
        p = os.path.join(d, name)
        return open(p, errors="replace").read() if os.path.exists(p) else ""
    findings_rows = []
    fp = os.path.join(d, "findings.csv")
    if os.path.exists(fp):
        with open_text(fp) as f:
            rdr = csv.reader(f)
            findings_rows = [r for r in rdr]
    summary = {}
    sp = os.path.join(d, "summary.json")
    if os.path.exists(sp):
        try: summary = json.load(open(sp, errors="replace"))
        except Exception: summary = {}
    panels = [
        ("index", "Overview", md_to_html(rd("index.md"))),
        ("findings", "Findings", (md_to_html(rd("findings.md")) if rd("findings.md") else
            ('<div class="filterbar"><input id="fq" type="search" placeholder="Filter findings…">'
             '<select id="sev"><option value="">All severities</option><option>high</option>'
             '<option>medium</option><option>info</option></select></div>'
             + (md_table(findings_rows) if findings_rows else "<p>No findings rows.</p>")))),
        ("checks", "Checks run", md_to_html(rd("checks.md"))),
        ("tools", "Tools", md_to_html(rd("tools.md"))),
        ("languages", "Languages", md_to_html(rd("languages.md"))),
        ("unscanned", "Unscanned", md_to_html(rd("unscanned.md"))),
    ]
    tabs = "".join('<button data-tab="%s">%s</button>' % (k, html.escape(t)) for k, t, _ in panels)
    secs = "".join('<section class="panel%s" id="panel-%s"><h2>%s</h2>%s</section>'
                   % (" on" if i == 0 else "", k, html.escape(t), body)
                   for i, (k, t, body) in enumerate(panels))
    summary_line = esc(json.dumps(summary)[:2000]) if summary else ""
    back = html.escape(os.path.relpath(os.path.join(BASE, "index.html"), d))
    # Reader theme variables (shared reader_controls): light values are this
    # page's committed palette verbatim; dark values derived from the repo
    # reference dark set (bg #0f1420 / panel #171e2e / ink #e8ecf5 / line
    # #2a3550) with the page's accent hues adapted.
    _light = rc.hw_light(rc.SA_EXTRA_LIGHT)
    _css = CSS.replace("__ROOTVARS__", rc._v(_light))
    page = f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Static analysis — {esc(proj)}</title>
<style>{_css}</style></head>
<body>
<header>
<p class="backlink"><a href="{back}">← Back to main report</a></p>
<h1>Static analysis — {esc(proj)}</h1>
<p class="meta">Generated by <strong>{esc(MODEL)}</strong> · {esc(DATE)} · hwaccel README step 15 ·
source: <code>static-analysis/{esc(proj)}/</code> (cloned repo, read-only scans) ·
evidence classes kept separate: no-findings ≠ not-checked ≠ failed ≠ timed-out ≠ unsupported · secrets redacted.</p>
</header>
<nav id="tabs">{tabs}</nav>
<main>
<div class="filterbar" style="max-width:1100px;margin:0 auto;padding:0 20px">
<input id="q" type="search" placeholder="Live search all panels…" aria-label="Search">
</div>
{secs}
{('<p class="meta">summary.json: <code>' + summary_line + '</code></p>') if summary_line else ''}
</main>
<footer>hwaccel static-analysis per-project report · AI-generated — may contain mistakes; verify claims against source.
Shared scaffolding: <a href="../../../REPORTING.md">REPORTING.md</a> · aggregate: <a href="../../static.html">static.html</a>.</footer>
<div id="ai">⚠ AI-generated — may contain mistakes. Verify important claims against the cited sources.</div>
<script>{JS}</script>
</body></html>
"""
    out = os.path.join(d, "index.html")
    _bases = [d, os.path.join(BASE, "docs"), BASE, os.path.dirname(BASE)]
    page = rebase_relative_links(page, d, _bases)
    # Reader theme + layout switcher (shared reader_controls): this page is
    # tab-native (nav#tabs) -> default layout stays tabs; sidebar mode renders
    # the tab list as a vertical sidebar column. Light/Dark/Auto via ra-theme.
    page = rc.inject(page, "hwstatic", _light, rc.hw_dark(rc.SA_EXTRA_DARK),
                     default_layout="tabs",
                     layout_css=rc.layout_tabs_to_sidebar())
    open(out, "w", encoding="utf-8").write(page)
    return out, len(page)

def main():
    projs = sys.argv[1:]
    if not projs:
        projs = sorted(e for e in os.listdir(SA) if os.path.isdir(os.path.join(SA, e)) and not e.startswith("_"))
    total = 0
    for p in projs:
        out, size = render_project(p)
        total += 1
        print(f"{p}: {size//1024} KB -> {os.path.relpath(out, BASE)}")
    print(f"rendered {total} per-project static-analysis index.html files")

if __name__ == "__main__":
    main()
