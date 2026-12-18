#!/usr/bin/env python3
"""Build hwaccel/static.html — the static-analysis aggregate page, kept OUT of
index.html per user directive (the 25 MB docs/static-analysis.md aggregate and
143K finding rows would bloat the combined report). static.html holds the
per-project summary table (sortable/filterable), tool availability, severity
convention, and links to each project's own static-analysis/<PROJECT>/index.html
(where the full row set is sortable/filterable/searchable).

Usage: python3 helpers/make_static_html.py
"""
import csv, json, os, glob, html, re
def open_text(path, newline=""):
    """Transparently open plain or gz-compressed text evidence files."""
    import gzip, io
    if os.path.exists(path):
        return open(path, newline=newline, errors="replace")
    return io.TextIOWrapper(gzip.open(path + ".gz", "rb"), encoding="utf-8",
                            errors="replace", newline=newline)
from collections import Counter

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SA = os.path.join(BASE, "static-analysis")
MODEL = os.environ.get("REPORT_MODEL", "Qwen4 35B A3B")
DATE = os.environ.get("REPORT_DATE", "2026-12-09")

import sys
sys.path.insert(0, os.path.dirname(BASE))
import reader_controls as rc  # noqa: E402  (shared reader theme/layout controls)

CSS = """
:root{__ROOTVARS__}
*{box-sizing:border-box}body{margin:0;font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",DejaVu Sans,Arial,sans-serif;
background:var(--bg);color:var(--ink);line-height:1.5;font-size:15px}
a{color:var(--accent)}
header{padding:22px 20px 4px;max-width:1200px;margin:0 auto}
header h1{font-size:1.5rem;margin:0 0 .3em}
header .meta{color:var(--muted);font-size:.85rem}
main{max-width:1200px;margin:0 auto;padding:6px 20px 120px}
section{background:var(--panel);border:1px solid var(--line);border-radius:12px;padding:16px 20px;margin:16px 0}
h2{border-bottom:2px solid var(--line);padding-bottom:.3em;margin-top:.2em}
table{border-collapse:collapse;width:100%;font-size:.84rem;margin:.6em 0}
.tablewrap{overflow-x:auto;max-width:100%;margin:10px 0}
.tablewrap>table{margin:0}
.tablewrap thead th{position:sticky;top:0;z-index:2}
th,td{border:1px solid var(--line);padding:.3em .45em;text-align:left;vertical-align:top}
th{background:var(--panel2);cursor:pointer;user-select:none}
tr:nth-child(even) td{background:color-mix(in srgb,var(--panel2) 45%,transparent)}
.tag{display:inline-block;font-size:.66rem;font-weight:700;border-radius:999px;padding:.08em .5em;color:var(--onaccent)}
.t-high{background:var(--bad)}.t-medium{background:var(--amber)}.t-info{background:var(--muted)}
#q,#sev{background:var(--panel);color:var(--ink);border:1px solid var(--line);border-radius:8px;padding:.4em .7em;font-size:.9rem}
#ai-notice{position:fixed;right:12px;bottom:14px;z-index:90;background:var(--amber);color:var(--warnink);font-weight:700;
font-size:.74rem;border-radius:10px;padding:.5em .8em;max-width:230px}
.filterbar{display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin:.5em 0}
.back{display:inline-block;background:var(--accent);color:var(--onaccent);border-radius:8px;padding:.4em .9em;
font-weight:700;text-decoration:none;margin:8px 20px}
footer{max-width:1200px;margin:0 auto 120px;padding:0 20px;color:var(--muted);font-size:.82rem}
"""

JS = """
(function(){
  var q=document.getElementById('q'),sev=document.getElementById('sev'),count=document.getElementById('count');
  function filt(){
    var t=q.value.trim().toLowerCase(),s=sev.value,shown=0;
    document.querySelectorAll('#projtbl tbody tr').forEach(function(r){
      var ok=(!t||r.textContent.toLowerCase().indexOf(t)!==-1)&&(!s||r.dataset.sev===s);
      r.style.display=ok?'':'none';if(ok)shown++;});
    count.textContent=shown+' of '+document.querySelectorAll('#projtbl tbody tr').length+' projects';
  }
  q.addEventListener('input',filt);sev.addEventListener('change',filt);filt();
  document.querySelectorAll('#projtbl th').forEach(function(th){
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
})();
"""

def esc(s): return html.escape(str(s), quote=True)


def colgroup_for(rows_html):
    """Per-column min-widths from header + row content (same anti-squeeze idea as
    isagent/helpers/make_isa_html.py): floor = longest unbreakable token, volume =
    longest cell wrapped to ~6 lines; clamped to [56, 340] px."""
    CW, PAD, FLOOR, CAP, TARGET = 6.8, 20, 56, 340, 6
    head = ["Project", "Clone @ revision", "Findings", "high", "medium", "info", "Tools run"]
    maxtok = [len(h) for h in head]
    maxchars = [len(h) for h in head]
    for row in rows_html:
        cells = re.findall(r"<td[^>]*>(.*?)</td>", row, re.S)
        for c, frag in enumerate(cells[:len(maxtok)]):
            txt = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", frag))).strip()
            for tok in txt.split():
                if len(tok) > maxtok[c]:
                    maxtok[c] = len(tok)
            if len(txt) > maxchars[c]:
                maxchars[c] = len(txt)
    widths = []
    for c in range(len(maxtok)):
        token_px = maxtok[c] * CW + PAD
        volume_px = (maxchars[c] / TARGET) * CW + PAD
        widths.append(max(FLOOR, min(CAP, int(max(token_px, volume_px)))))
    return "<colgroup>" + "".join(f'<col style="min-width:{w}px">' for w in widths) + "</colgroup>"

def main():
    projects = []
    for d in sorted(glob.glob(os.path.join(SA, "*/"))):
        p = os.path.basename(d.rstrip("/"))
        if p.startswith("_"): continue
        summ = os.path.join(d, "summary.json")
        if not os.path.exists(summ): continue
        try: s = json.load(open(summ, errors="replace"))
        except Exception: continue
        fcsv = os.path.join(d, "findings.csv")
        nrows = 0
        if os.path.exists(fcsv):
            with open_text(fcsv) as f:
                nrows = max(0, sum(1 for _ in f) - 1)
        sev = s.get("finding_counts_by_severity", {}) or {}
        high, med, info = sev.get("high", 0), sev.get("medium", 0), sev.get("info", 0)
        projects.append({"p": p, "clone": s.get("clone", ""), "rev": str(s.get("revision", ""))[:12],
                        "n": nrows or s.get("total_findings", 0), "high": high, "med": med,
                        "info": info, "ran": s.get("ran", []), "not_run": s.get("not_run", [])})
    total = sum(p["n"] for p in projects)
    rows_html = []
    for p in sorted(projects, key=lambda x: -x["n"]):
        sev_attr = "high" if p["high"] else "medium" if p["med"] else "info"
        rows_html.append(
            f'<tr data-sev="{sev_attr}"><td><a href="static-analysis/{esc(p["p"])}/index.html">{esc(p["p"])}</a></td>'
            f'<td><code>{esc(p["clone"])}@{esc(p["rev"])}</code></td>'
            f'<td>{p["n"]}</td><td>{p["high"]}</td><td>{p["med"]}</td><td>{p["info"]}</td>'
            f'<td>{esc(", ".join(p["ran"][:5]))}{"…" if len(p["ran"]) > 5 else ""}</td></tr>')
    # Reader theme variables (shared reader_controls): light values are this
    # page's committed palette verbatim; dark values derived from the repo
    # reference dark set with the page's accent hues adapted. This aggregate
    # page has no tab/sidebar structure to switch, so it gets theme-only
    # controls (recorded in PROGRESS.md).
    _light = rc.hw_light(rc.SA_EXTRA_LIGHT)
    _css = CSS.replace("__ROOTVARS__", rc._v(_light))
    page = f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Static analysis — aggregate · hwaccel</title>
<style>{_css}</style></head>
<body>
<a class="back" href="index.html">← combined report (index.html)</a>
<header>
<h1>Static analysis — aggregate</h1>
<p class="meta">Generated by <strong>{esc(MODEL)}</strong> · {esc(DATE)} · hwaccel README step 15 ·
kept in its own page per user directive (the full {total:,}-row aggregate would bloat index.html;
row-level detail lives in each project's <code>static-analysis/&lt;PROJECT&gt;/index.html</code>).<br>
Evidence discipline: no-findings ≠ not-checked ≠ failed ≠ timed-out ≠ unsupported ≠ excluded.
Secret values [REDACTED]. Device-code compilation (CUDA/HIP/SYCL/Metal) unsupported here (no toolchains/GPUs) —
inventoried, not compiled. clang-tidy/cppcheck/semgrep/CodeQL/shellcheck not installed — recorded, not faked.</p>
</header>
<main>
<section>
<h2>Per-project summaries</h2>
<div class="filterbar">
<input id="q" type="search" placeholder="Filter projects…" aria-label="Filter projects">
<select id="sev" aria-label="Filter by top severity"><option value="">All</option>
<option value="high">has high</option><option value="medium">has medium</option><option value="info">has info</option></select>
<span id="count" style="color:var(--muted);font-size:.85rem"></span>
</div>
<div class="tablewrap"><table id="projtbl" class="sortable">{colgroup_for(rows_html)}
<thead><tr><th>Project</th><th>Clone @ revision</th><th>Findings</th><th>high</th><th>medium</th><th>info</th><th>Tools run</th></tr></thead>
<tbody>
{"".join(rows_html)}
</tbody></table></div>
<p class="meta">Total finding rows: <strong>{total:,}</strong> across {len(projects)} projects.
Severity convention: <span class="tag t-high">high</span> secret-pattern hits (status: reported, unverified,
possible false positive — test fixtures/type annotations dominate), environment-limited gcc syntax errors,
bandit HIGH; <span class="tag t-medium">medium</span> ruff correctness (F/B/S), bandit MEDIUM, gcc warnings;
<span class="tag t-info">info</span> ruff style, node --check ESM-in-CJS false positives, <div class="takeaways"><strong>Takeaways — Per-project summaries</strong><ul><li>Finding counts reflect tool coverage and clone state, not code quality rankings.</li><li>Severity tiers are conventions of this survey; high does not mean exploitable.</li><li>Zero-findings rows mean no hits from the installed tools, not clean code.</li></ul></div>

<section>
<h2>Tool availability</h2>
<ul>
<li><strong>Installed &amp; run:</strong> ruff 0.17.6, bandit 1.9.4, mypy 2.4.1, pyflakes (via ruff), gcc 13.3
(-fsyntax-only, -fanalyzer on bounded subsets), cargo/rustc 1.93 (cargo check — offline-blocked for
nccl4rust's cuda-oxide git dep, recorded), node 18 (--check), python 3.14 (compileall), git grep
(secret patterns, redacted).</li>
<li><strong>Not installed (recorded, not faked):</strong> clang-tidy, cppcheck, semgrep, CodeQL, shellcheck,
go vet, miri, sanitizers.</li>
<li><strong>Unsupported in this environment:</strong> CUDA/HIP/SYCL/Metal/OpenCL/Vulkan device compilation
(no toolchains/GPUs) — kernel-device findings remain unverifiable here; <div class="takeaways"><strong>Takeaways — Tool availability</strong><ul><li>Only installed tools produced findings; missing tools are recorded, not faked.</li><li>Device compilation is unsupported here, so kernel-device claims stay unverifiable in this aggregate.</li><li>Re-running with full toolchains could change several rows.</li></ul></div>

<section>
<h2>Cross-references</h2>
<p><a href="index.html">combined report (index.html)</a> ·
<a href="docs/snippets.md">snippets</a> · <a href="docs/kernels.md">kernels</a> ·
<a href="docs/findings.md">findings</a> · <a href="docs/callgraph.md">callgraph</a> ·
<a href="docs/authors.md">authors</a> · <a href="docs/dependencies.md">dependencies</a> ·
<a href="docs/drivers.md">drivers</a> · <a href="../academy/index.html">academy (now the crosscutting Academy subproject)</a> ·
<div class="takeaways"><strong>Takeaways — Cross-references</strong><ul><li>Static-analysis evidence feeds the combined report; kernel and driver claims live in their sibling docs.</li><li>Academy chapters explain the machinery behind the findings.</li><li>Follow the combined report for synthesis; use this page for audit detail.</li></ul></div>

</main>
<footer>hwaccel static-analysis aggregate · AI-generated — may contain mistakes; verify claims against source.
Shared scaffolding: <a href="../REPORTING.md">REPORTING.md</a>.</footer>
<div id="ai-notice">⚠ AI-generated — may contain mistakes. Verify important claims against the cited sources.</div>
<script>{JS}</script>
</body></html>
"""
    out = os.path.join(BASE, "static.html")
    page = rc.inject(page, "hwstatic", _light, rc.hw_dark(rc.SA_EXTRA_DARK),
                     default_layout=None)
    open(out, "w", encoding="utf-8").write(page)
    print(f"wrote {out}: {len(page)//1024} KB, {len(projects)} projects, {total:,} finding rows summarized")

if __name__ == "__main__":
    main()
