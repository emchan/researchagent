#!/usr/bin/env python3
"""Shared page machinery for generator-driven subprojects.

House pattern (isagent/disruptive/academy): sources/*.md are the canonical
content; a helpers/make_*_html.py renders them into index.html (+ a dated copy).
This module provides the renderer, page shell and migration extractor so each
subproject generator stays a thin wrapper.

Migration extractor CLI:  python3 pagegen.py extract <old-index.html> <sources-dir>
"""
import datetime
import html
import os
import re
import sys

MODEL = os.environ.get("REPORT_MODEL", "Qwen4 35B A3B")
MODELNAME = os.environ.get("REPORT_MODELNAME", "qwen4-35B-A3B")
DATE = os.environ.get("REPORT_DATE", datetime.date.today().isoformat())


# ------------------------------------------------------------------ md -> html
_CODE_REGION = re.compile(r"(<code\b.*?</code>|<pre\b.*?</pre>)", re.S | re.I)
_CODE_TAG = re.compile(r"(<code\b[^>]*>)(.*?)(</code>)", re.S | re.I)

# Single-pass tokenizer for plain code blocks: comments, strings, keywords,
# numbers, function calls — classes match HILITE_CSS (tok-com/str/kw/num/fn).
_HL_RE = re.compile(
    r"(?P<com>//[^\n]*|/\*.*?\*/|^[ \t]*#[^\n]*)"
    r"|(?P<str>\"(?:[^\"\\\n]|\\.)*\"|'(?:[^'\\\n]|\\.)*')"
    r"|(?P<kw>\b(?:def|return|if|else|elif|for|while|in|not|and|or|is|import|"
    r"from|class|try|except|finally|with|as|lambda|yield|None|True|False|async|"
    r"await|var|let|const|function|new|this|public|private|protected|static|void|"
    r"int|float|double|char|bool|unsigned|struct|enum|typedef|template|typename|"
    r"namespace|using|do|switch|case|default|break|continue|pass|print|range|"
    r"len|self|super|throw|catch|interface|extends|implements)\b)"
    r"|(?P<num>\b\d+(?:\.\d+)?\b)"
    r"|(?P<fn>\b[A-Za-z_]\w*(?=\s*\())",
    re.M)
_HL_CLS = {"com": "tok-com", "str": "tok-str", "kw": "tok-kw",
           "num": "tok-num", "fn": "tok-fn"}


def _esc_code(s):
    """Escape code text without double-escaping existing entities (&lt; etc.)."""
    s = re.sub(r"&(?![a-zA-Z#][a-zA-Z0-9]*;)", "&amp;", s)
    return s.replace("<", "&lt;").replace(">", "&gt;")


def _highlight(src):
    """Wrap plain source in tok-* spans; each segment is escaped individually so
    inserted markup survives while source text never does."""
    out, pos = [], 0
    for m in _HL_RE.finditer(src):
        out.append(_esc_code(src[pos:m.start()]))
        out.append('<span class="%s">%s</span>'
                   % (_HL_CLS[m.lastgroup], _esc_code(m.group(0))))
        pos = m.end()
    out.append(_esc_code(src[pos:]))
    return "".join(out)


def _hl_region(region):
    """Highlight a <code>...</code> region unless it already carries tok- spans
    or raw markup inside (hand-highlighted / HTML-fragment sources)."""
    def rep(m):
        inner = m.group(2)
        if "tok-" in inner or "<" in inner or not inner.strip():
            return m.group(0)
        return m.group(1) + _highlight(inner) + m.group(3)
    return _CODE_TAG.sub(rep, region)


def _inline(text):
    """Markdown inline syntax -> HTML. Raw HTML tags pass through untouched.

    Markdown inline conversion is skipped inside existing <code>/<pre> regions:
    hand-maintained sources embed raw HTML code blocks whose content (e.g. the
    C++ lambda capture [&](sycl::handler & cgh)) must not be reinterpreted as
    markdown links/emphasis."""
    # house pattern <code>…</code></pre> (stray </pre>): promote to a real
    # <pre><code> pair so the block gets pre box styling and balanced tags
    text = re.sub(r"(?<!<pre>)<code>(.*?)</code></pre>",
                  r"<pre><code>\1</code></pre>", text, flags=re.S)
    parts = _CODE_REGION.split(text)
    out = []
    for i, part in enumerate(parts):
        if i % 2 == 1:  # captured <code>/<pre> region — verbatim + highlight
            out.append(_hl_region(part))
            continue
        part = re.sub(r"`([^`]+)`",
                      lambda m: "<code>" + _esc_code(m.group(1)) + "</code>", part)
        part = re.sub(r"\*\*(.+?)\*\*", lambda m: "<strong>" + m.group(1) + "</strong>", part)
        part = re.sub(r"(?<!\*)\*([^*]+)\*(?!\*)", lambda m: "<em>" + m.group(1) + "</em>", part)
        part = re.sub(r"\[([^\]]+)\]\(([^)]+)\)",
                      lambda m: f'<a href="{m.group(2)}">{m.group(1)}</a>', part)
        out.append(part)
    return "".join(out)


TBL_CSS = (".tablewrap{overflow-x:auto}pre{overflow-x:auto;max-width:100%}"
           "table th{position:sticky;top:0;z-index:2}"
           "code{overflow-wrap:anywhere;word-break:break-word;white-space:pre-wrap}"
           "main{overflow-x:clip}"
           "#outline ol,#outline ul{list-style:none;padding-left:0;margin:0}")

HILITE_CSS = (".tok-com{color:#6b7280;font-style:italic}.tok-fn{color:#0b63d6}"
              ".tok-kw{color:#7c3aed;font-weight:600}.tok-num{color:#b45309}"
              ".tok-str{color:#0e7a41}"
              'html[data-theme="dark"] .tok-com{color:#9fb0cc}'
              'html[data-theme="dark"] .tok-fn{color:#7ab5ff}'
              'html[data-theme="dark"] .tok-kw{color:#c4b5fd}'
              'html[data-theme="dark"] .tok-num{color:#f0c36b}'
              'html[data-theme="dark"] .tok-str{color:#7ee0a3}')

NARROW_CSS = ("@media(max-width:1239px){#search-bar{position:static!important;left:0!important;right:0!important;"
              "width:auto!important;max-width:100%}#search-bar input{width:100%!important;"
              "max-width:100%}}")


def _table(rows):
    out = ['<div class="tablewrap"><table>']
    for i, r in enumerate(rows):
        tag = "th" if i == 0 else "td"
        out.append("<tr>" + "".join(f"<{tag}>{_inline(c.strip())}</{tag}>" for c in r) + "</tr>")
    out.append("</table></div>")
    return "".join(out)


def md_to_html(text, heading_offset=0):
    """Line-based Markdown renderer; raw HTML lines pass through verbatim."""
    # Jekyll {% raw %}...{% endraw %} markers protect Liquid-looking literals
    # (mermaid {{...}} shapes, PTX {%...%} operands) from the Pages build;
    # strip them here so they never reach the published HTML.
    text = text.replace("{% raw %}", "").replace("{% endraw %}", "")
    out = []
    lines = text.splitlines()
    i = 0
    n = len(lines)
    while i < n:
        line = lines[i]
        s = line.strip()
        if not s:
            i += 1
            continue
        m = re.match(r"^(#{1,4})\s+(.*)$", s)
        if m:
            lvl = min(4, len(m.group(1)) + 1 + heading_offset)
            title = re.sub(r"\[([^\]]*)\]\(#[^)]*\)", "", m.group(2)).strip()
            out.append(f"<h{lvl}>{_inline(title)}</h{lvl}>")
            i += 1
            continue
        # CSS rule lines inside inline <style> blocks (svg/figure markup in
        # hand-maintained sources) must pass through verbatim, not be
        # paragraphized into visible text. Tight match only: a selector-like
        # token, one brace pair, no backticks/spaces — prose lines mentioning
        # braces (e.g. `Activation{Elu,...}Kernel.cu`) must NOT match.
        if ('{' in s and '}' in s and '|' not in s and '`' not in s
                and s.count('{') == 1 and s.rstrip().endswith('}')
                and re.match(r"^[.#@\w][^\s{]*\{", s)):
            out.append(line)
            i += 1
            continue
        if s.startswith("|"):
            rows = []
            while i < n and lines[i].strip().startswith("|"):
                # split on unescaped pipes only; \| inside a cell is content
                cells = [c.strip().replace("\\|", "|")
                         for c in re.split(r"(?<!\\)\|", lines[i].strip().strip("|"))]
                if not re.match(r"^[\s:|-]+$", "".join(cells)):
                    rows.append(cells)
                i += 1
            if rows:
                out.append(_table(rows))
            continue
        if s.startswith("```"):
            buf = []
            i += 1
            while i < n and not lines[i].strip().startswith("```"):
                buf.append(lines[i])
                i += 1
            i += 1
            body = "\n".join(buf)
            if '<span class="tok-' in body:
                # hand-highlighted markup inside a fence: render verbatim
                # (trusted repo sources; same tok- passthrough policy as _hl_region)
                out.append("<pre><code>" + body + "</code></pre>")
            else:
                out.append("<pre><code>" + _highlight(body) + "</code></pre>")
            continue
        if re.match(r"^\d{1,3}\.\s", s):
            buf = []
            while i < n and re.match(r"^\d{1,3}\.\s", lines[i].strip()):
                item = [re.sub(r"^\d{1,3}\.\s+", "", lines[i].strip())]
                i += 1
                # wrapped continuation lines belong to the same list item —
                # same absorption rule as the bullet branch above
                while i < n:
                    nx = lines[i].strip()
                    if (not nx or re.match(r"^(#{1,4}\s|\||[-*]\s|\d+\.\s|>|```|<|\{%|---)", nx)):
                        break
                    item.append(nx)
                    i += 1
                buf.append("<li>" + _inline(" ".join(item)) + "</li>")
            out.append("<ol>" + "".join(buf) + "</ol>")
            continue
        if s.startswith("- ") or s.startswith("* "):
            buf = []
            while i < n and (lines[i].strip().startswith("- ") or lines[i].strip().startswith("* ")):
                item = [lines[i].strip()[2:]]
                i += 1
                # wrapped continuation lines belong to the same list item —
                # otherwise a **bold** span split across lines never closes
                while i < n:
                    nx = lines[i].strip()
                    if (not nx or re.match(r"^(#{1,4}\s|\||[-*]\s|\d+\.\s|>|```|<|\{%|---)", nx)):
                        break
                    item.append(nx)
                    i += 1
                buf.append("<li>" + _inline(" ".join(item)) + "</li>")
            out.append("<ul>" + "".join(buf) + "</ul>")
            continue
        if s.startswith("<"):
            buf = []
            depth = 0  # open <code>/<pre> nesting: blank lines inside a code
                       # block belong to the block, they must not end the run
            while i < n:
                cur = lines[i].strip()
                if not cur:
                    if depth > 0:
                        buf.append("")
                        i += 1
                        continue
                    break
                if depth == 0 and re.match(r"^(#{1,4}\s|\||-\s|\*\s|```)", cur):
                    break
                depth += (len(re.findall(r"<(code|pre)\b", cur, re.I))
                          - len(re.findall(r"</(code|pre)>", cur, re.I)))
                buf.append(lines[i])
                i += 1
            # raw HTML lines pass through, but markdown inline syntax in the
            # TEXT segments between tags (extracted sources mix md into HTML
            # prose) must still convert — else `code`/**bold** leak visibly
            raw = "\n".join(buf)
            out.append(_inline(raw))
            continue
        buf = [s]
        i += 1
        while i < n and lines[i].strip() and not re.match(r"^(#|\||-|\*|\d{1,3}\.\s|```|<)", lines[i].strip()):
            buf.append(lines[i].strip())
            i += 1
        out.append("<p>" + _inline(" ".join(buf)) + "</p>")
    return "\n".join(out)


# ------------------------------------------------------------------ extraction
def cell_text(c):
    t = re.sub(r"<[^>]+>", "", c)
    t = html.unescape(t).replace("|", "\\|").replace("\n", " ")
    return re.sub(r"\s+", " ", t).strip()


def _table_to_md(m):
    tbl = m.group(0)
    rows = re.findall(r"<tr[^>]*>(.*?)</tr>", tbl, re.S)
    out = []
    for ri, r in enumerate(rows):
        cells = re.findall(r"<t[hd][^>]*>(.*?)</t[hd]>", r, re.S)
        out.append("| " + " | ".join(cell_text(c) for c in cells) + " |")
        if ri == 0:
            out.append("|" + "---|" * len(cells))
    return "\n".join(out)


def strip_inline(s):
    s = re.sub(r"<code>(.*?)</code>", lambda m: "`" + re.sub(r"<[^>]+>", "", m.group(1)) + "`", s)
    s = re.sub(r"<a[^>]*href=\"([^\"]+)\"[^>]*>(.*?)</a>",
               lambda m: f"[{re.sub(r'<[^>]+>', '', m.group(2))}]({m.group(1)})", s)
    s = re.sub(r"<strong>(.*?)</strong>", lambda m: "**" + m.group(1) + "**", s)
    s = re.sub(r"<em>(.*?)</em>", lambda m: "*" + m.group(1) + "*", s)
    s = re.sub(r"<br\s*/?>", " ", s)
    return html.unescape(s).strip()


def html_to_md(body):
    tokens = []
    # page-level scripts live in the generator's PAGE_JS constant, not in sources
    body = re.sub(r"<script[^>]*>.*?</script>", "", body, flags=re.S)

    def stash(m):
        tokens.append(m.group(0))
        return f"\x00RAW{len(tokens) - 1}\x00"

    body = re.sub(r"<svg.*?</svg>|<figure.*?</figure>|<style.*?</style>|<script.*?</script>",
                  stash, body, flags=re.S)
    body = re.sub(r'<a[^>]*class="permalink"[^>]*>.*?</a>', "", body, flags=re.S)
    body = re.sub(r"<h2[^>]*>\s*(.*?)\s*</h2>", lambda m: "# " + strip_inline(m.group(1)),
                  body, flags=re.S)
    body = re.sub(r"<h3[^>]*>\s*(.*?)\s*</h3>", lambda m: "## " + strip_inline(m.group(1)),
                  body, flags=re.S)
    body = re.sub(r"<h4[^>]*>\s*(.*?)\s*</h4>", lambda m: "### " + strip_inline(m.group(1)),
                  body, flags=re.S)
    body = re.sub(r"<table[^>]*>.*?</table>", _table_to_md, body, flags=re.S)
    body = re.sub(r"<li[^>]*>(.*?)</li>", lambda m: "- " + strip_inline(m.group(1)), body, flags=re.S)
    body = re.sub(r"</?[ou]l[^>]*>", "", body)
    body = re.sub(r"<p[^>]*>(.*?)</p>", lambda m: strip_inline(m.group(1)) + "\n", body, flags=re.S)
    body = re.sub(r"<pre[^>]*><code[^>]*>(.*?)</code></pre>",
                  lambda m: "```\n" + html.unescape(m.group(1)) + "\n```", body, flags=re.S)
    for i, t in enumerate(tokens):
        body = body.replace(f"\x00RAW{i}\x00", t)
    body = re.sub(r"\n{3,}", "\n\n", body)
    return body.strip() + "\n"


def extract(src_html, out_dir):
    """One-off migration: split a hand-maintained page into sources/NN-<slug>.md.

    Prefers <section id> wrappers; falls back to splitting on top-level <h2>
    headings for pages that never used section wrappers.
    """
    raw = open(src_html, encoding="utf-8").read()
    sections = re.findall(r'<section id="([^"]+)">(.*?)</section>', raw, re.S)
    if not sections:
        chunks = re.split(r'(?=<h2[^>]*>)', raw)
        sections = []
        for chunk in chunks[1:]:
            m = re.match(r'<h2([^>]*)>(.*?)</h2>', chunk, re.S)
            if not m:
                continue
            mid = re.search(r'id="([^"]+)"', m.group(1))
            if mid:
                sid = mid.group(1)
            else:
                text = re.sub(r'<a[^>]*>.*?</a>', "", m.group(2), flags=re.S)
                text = html.unescape(re.sub(r"<[^>]+>", "", text))
                sid = re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")[:80] or "section"
            body = chunk
            sections.append((sid, body))
    os.makedirs(out_dir, exist_ok=True)
    for idx, (sid, body) in enumerate(sections):
        body = re.sub(r"</(body|html)>", "", body)
        md = html_to_md(body)
        path = os.path.join(out_dir, f"{idx:02d}-{sid}.md")
        with open(path, "w", encoding="utf-8") as f:
            f.write(md)
    # body-level content outside sections (loose headings/paragraphs) would be
    # dropped by section-only extraction; capture it as a trailing source.
    remainder = re.sub(r"<section[^>]*>.*?</section>", "", raw, flags=re.S)
    remainder = re.sub(r"<(head|nav|header|footer|style|script)[^>]*>.*?</\1>", "",
                       remainder, flags=re.S)
    remainder = re.sub(r"</(body|html)>", "", remainder)
    # keep only content blocks: body-level chrome divs (search bar, toggles)
    # belong to the generator's CHROME constant, not to sources
    blocks = re.findall(
        r"<h[234][^>]*>.*?</h[234]>|<table[^>]*>.*?</table>"
        r"|<ul[^>]*>.*?</ul>|<ol[^>]*>.*?</ol>|<p[^>]*>.*?</p>",
        remainder, re.S)
    loose = html_to_md("\n\n".join(blocks))
    if loose.strip() and re.search(r"(?m)^#{1,4}\s", loose):
        with open(os.path.join(out_dir, "99-loose-body.md"), "w", encoding="utf-8") as f:
            f.write(loose)
    return len(sections)


def capture_css(raw):
    """Hand-written CSS of a hand-maintained page (first <style> block)."""
    m = re.search(r"<style>(.*?)</style>", raw, re.S)
    css = m.group(1) if m else ""
    return css.split("/* ra-controls")[0]


def capture_srcs(raw):
    """External <script src> URLs (CDN libs) of a hand-maintained page."""
    return re.findall(r'<script[^>]*src="([^"]+)"', raw)


def capture_scripts(raw):
    """Page-level script bodies except the reader-control ones."""
    out = []
    for m in re.finditer(r'<script([^>]*)>(.*?)</script>', raw, re.S):
        attrs, body = m.group(1), m.group(2)
        if "ra-init" in attrs or "ra-behavior" in attrs:
            continue
        out.append(body)
    # separate tags: top-level const declarations in two bodies would collide
    return "\n</script>\n<script>\n".join(out)


# ------------------------------------------------------------------ page shell

# hand-authored SVG figures hard-code the LIGHT values of the theme vars as
# text fills; map text[fill=...] back to the vars so figures follow dark mode
# (light mode is unchanged because the light var values equal the hexes)
THEME_SVG_CSS = ('text[fill="#17203a"]{fill:var(--ink)}'
                 'text[fill="#4a5a7a"]{fill:var(--muted)}')

SHELL_CSS = """__PAGE_CSS__"""


OUTLINE_FIX_SCRIPT = """<script id="ra-outline-fix">(function(){
function fix(){
  var nav=document.getElementById('outline'); if(!nav) return;
  [].slice.call(nav.children).forEach(function(el){
    if(el.tagName==='OL'||el.tagName==='UL') nav.removeChild(el);});
  var seen={};
  [].slice.call(nav.querySelectorAll('a')).forEach(function(a){
    var h=a.getAttribute('href'); if(seen[h]) a.remove(); else seen[h]=1;});
  if(nav.querySelector('details')) return;
  var degraded=[].slice.call(nav.querySelectorAll('a')).some(function(a){
    return a.textContent.trim()===(a.getAttribute('href')||'').slice(1);});
  if(nav.querySelector('a') && !degraded) return;
  var t=nav.querySelector('div'); var tText=t?t.textContent:'';
  nav.innerHTML='';
  if(t){ t.className='nav-title'; nav.appendChild(t); }
  else if(tText){ var d=document.createElement('div'); d.className='nav-title';
    d.textContent=tText; nav.appendChild(d); }
  // items go inside an <ol>: <li> directly under <nav> renders UA list
  // markers (disc bullets) — hwaccel/agentic sidebar-bullets defect
  var ol=document.createElement('ol'); nav.appendChild(ol);
  [].slice.call(document.querySelectorAll('main section')).forEach(function(sec){
    var h=sec.querySelector('h2')||sec.querySelector('h1');
    var txt=h?h.textContent.replace(/\\s+/g,' ').trim():sec.id.replace(/[-_]+/g,' ')
      .replace(/(^|\\s)([a-z])/g,function(m,p,c){return p+c.toUpperCase();});
    // uniform sidebar chapter numbering (directive 2026-12-31): mirror the
    // static-nav "N. Title" normalization so rebuilt navs match
    txt=txt.replace(/\\s*#\\s*$/,'');
    var mm=txt.match(/^(?:Chapter|Ch)\\s+(\\d+[a-z]?)\\s*[—–-]\\s+(.*)$/);
    if(mm){ txt=mm[1]+'. '+mm[2]; }
    else{ mm=txt.match(/^Part\\s+([IVX]+)\\s*[—–-]\\s+(.*)$/);
      if(mm){ var rn={I:1,II:2,III:3,IV:4,V:5};
        txt=(rn[mm[1]]||mm[1])+'. '+mm[2]; } }
    var a=document.createElement('a'); a.href='#'+sec.id; a.textContent=txt;
    var li=document.createElement('li'); li.appendChild(a); ol.appendChild(li);});
}
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',fix);
else fix();
})();</script>"""


def build(base, title, nav_title, subtitle, sections_html, family="book",
          light=None, dark=None, default_layout="sidebar", extra_css="", scripts="",
          css="", srcs=(), extra_body=""):
    """Assemble the full page and write <base>/<slug>-<model>-<date>.html + index.html."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import reader_controls as rc
    if light is None:
        light = rc.isa_light() if family in ("hw", "isa") else _book_light()
    if dark is None:
        dark = rc.isa_dark() if family in ("hw", "isa") else _book_dark()
    def _clean_label(lbl):
        # outline label: strip in-page markdown permalink links "[#](#…)" that
        # extraction left inside source h1 titles, and collapse whitespace
        lbl = re.sub(r"\[\s*#\s*\]\(#[^)]*\)", "", lbl)   # permalink "#" -> drop entirely
        lbl = re.sub(r"\[([^\]]*)\]\(#[^)]*\)", r"\1", lbl)  # other in-page links -> text
        lbl = re.sub(r"\s+", " ", lbl).strip()
        # uniform sidebar chapter numbering (directive 2026-12-31): sidebar
        # entries read "N. Title" — normalize "Ch N —"/"Chapter N —"/"Part X —"
        # prefixes; body titles keep their own style
        lbl = re.sub(r"\s*#\s*$", "", lbl)  # stray permalink "#" (academy perma)
        m = re.match(r"^(?:Chapter|Ch)\s+(\d+[a-z]?)\s*[—–-]\s+(.*)$", lbl)
        if m:
            return f"{m.group(1)}. {m.group(2)}"
        m = re.match(r"^Part\s+([IVX]+)\s*[—–-]\s+(.*)$", lbl)
        if m:
            roman = {"I": 1, "II": 2, "III": 3, "IV": 4, "V": 5}
            return f"{roman.get(m.group(1), m.group(1))}. {m.group(2)}"
        return lbl

    nav = "".join(f'<li><a href="#{t[0]}">{html.escape(_clean_label(t[1]))}</a></li>'
                  for t in sections_html)
    secs = "".join(
        # structural tags leaked by extraction must never escape <main> —
        # a raw </main> mid-content strands later sections outside the
        # margin'd container (hwaccel 161 defect, 2026-12-31)
        f'<section id="{sid}">{re.sub(r"</?(?:main|footer)\\b[^>]*>", "", body, flags=re.I)}</section>'
        for sid, _l, body in sections_html)
    page = f"""<!DOCTYPE html>
<html lang="en" data-theme="light" data-layout="sidebar">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
<style>{css}{extra_css}{TBL_CSS}{HILITE_CSS}{THEME_SVG_CSS}{NARROW_CSS}</style>
</head>
<body>
<nav id="outline" aria-label="{html.escape(nav_title)}">
<div class="nav-title">{html.escape(nav_title)}</div>
<ol>{nav}</ol>
<p class="nav-sub">{html.escape(subtitle)}</p>
</nav>
<header class="book">
<p class="backlink"><a href="../index.html">← Repository index</a></p>
<h1>{html.escape(title)}</h1>
<p class="subtitle">{html.escape(subtitle)}</p>
</header>
<main id="main">
{secs}
</main>
<footer class="book">
<p>Generated by <code>helpers/</code> from <code>sources/*.md</code>
(model {html.escape(MODEL)}, {html.escape(DATE)}).</p>
</footer>
</body>
</html>"""
    if srcs:
        page = page.replace("</head>", "".join(
            f'<script src="{u}"></script>' for u in srcs) + "</head>")
    if os.environ.get("PG_DEBUG"):
        print("DBG template </body>:", page.count("</body>"))
    page = rc.inject(page, family, light, dark, default_layout=default_layout)
    page = rc.linkify(page)  # bare URLs in text nodes -> anchors (doubleagent census)
    if os.environ.get("PG_DEBUG"):
        print("DBG pre-extra </body>:", page.count("</body>"))
        if page.count("</body>") > 1:
            open("/tmp/opencode/dbg-body.html", "w", encoding="utf-8").write(page)
    if extra_body:
        page = page.replace("</body>", extra_body + "\n</body>")
    # dedupe ids: keep first occurrence, drop later duplicates (browser/JS
    # resolve getElementById to the first anyway)
    seen_ids = set()

    def _dedupe(m):
        val = m.group(1)
        if val in seen_ids:
            return ""
        seen_ids.add(val)
        return m.group(0)

    page = re.sub(r'id="([^"]+)"', _dedupe, page)
    if os.environ.get("PG_DEBUG"):
        print("DBG post-extra </body>:", page.count("</body>"))
    # recovery: script blocks dropped by the hand->generated migration live in
    # <page>/helpers/recovered_scripts.js and are appended to PAGE_JS verbatim
    _rs = os.path.join(base, "helpers", "recovered_scripts.js")
    if os.path.exists(_rs):
        scripts = (scripts or "") + "\n" + open(_rs, encoding="utf-8").read()
    # outline builders captured from hand-maintained pages fall back to the
    # section id when a section lacks an h2; generated sections title with h1,
    # so give the fallback an h1 lookup before it degrades to the raw id
    page = re.sub(r"h2\?h2\.textContent\s*:\s*sec\.id",
                  "h2?h2.textContent:(sec.querySelector('h1')||{textContent:sec.id}).textContent",
                  page)
    if scripts:
        page = page.replace("</body>", f"<script>{scripts}</script>\n</body>")
    # same outline fallback, applied after recovered scripts are appended
    page = re.sub(r"h2\?h2\.textContent\s*:\s*sec\.id",
                  "h2?h2.textContent:(sec.querySelector('h1')||{textContent:sec.id}).textContent",
                  page)
    # deterministic outline repair: hand-maintained pages carried a static
    # outline list whose entries degraded to section ids; some pages have no
    # runtime outline builder at all. This runs last: drop static OL/UL lists,
    # and rebuild the list from section headings when it is absent or degraded
    # (pages whose builder emits id-as-text) — but never touch pages whose
    # builder produces a collapsible <details> group (disruptive pattern).
    page = page.replace("</body>", OUTLINE_FIX_SCRIPT + "\n</body>")
    if os.environ.get("PG_DEBUG"):
        print("DBG post-scripts </body>:", page.count("</body>"))
    page = linkify_visible(page)
    slug = os.path.basename(base.rstrip("/"))
    out = os.path.join(base, f"{slug}-{MODELNAME}-{DATE}.html")
    with open(out, "w", encoding="utf-8") as f:
        f.write(page)
    import shutil
    shutil.copyfile(out, os.path.join(base, "index.html"))
    return out



# ---- visible-text linkifier: wrap bare domain pointers in anchors ----
_TLDS_P = (r"(?:com|org|net|io|ai|dev|app|co|gg|sh|xyz|edu|gov|blog|news|tech|systems|"
           r"page|site|uk|de|jp|cn|hk|tw|kr|in|br|ca|au|nl|fr|es|it|se|no|fi|pl|ru|tr|"
           r"il|sg|mx|za)")
_DOMP = re.compile(r"(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+" + _TLDS_P +
                   r"(?:/[A-Za-z0-9._~/?#@!$&'*+,;=%-]*)?", re.I)
_NOTLDP = re.compile(r"(?<![\w.-])(datacenterdynamics|techpowerup|meta-llama|"
                     r"electronicsweekly|globenewswire|chipstrat)(?![\w.-])", re.I)
_ARXP = re.compile(r"(?<![\w/])arXiv\s+(\d{4}\.\d{4,5})(?!\d)")
_NOTLD_MAP_P = {"datacenterdynamics": "https://www.datacenterdynamics.com",
                "techpowerup": "https://www.techpowerup.com",
                "meta-llama": "https://github.com/meta-llama",
                "electronicsweekly": "https://electronicsweekly.com",
                "globenewswire": "https://www.globenewswire.com",
                "chipstrat": "https://chipstrat.com"}
# regions whose content must stay literal (code, scripts, existing links, ...)
_LIT_P = re.compile(
    r"(<script\b[^>]*>.*?</script>|<style\b[^>]*>.*?</style>|<pre\b[^>]*>.*?</pre>|"
    r"<code\b[^>]*>.*?</code>|<a\b[^>]*>.*?</a>|<title\b[^>]*>.*?</title>|"
    r"<button\b[^>]*>.*?</button>|<label\b[^>]*>.*?</label>|<!--.*?-->)",
    re.S | re.I)


def _linkify_text(t):
    if not t or "<a href" in t:
        return t
    def dom(m):
        tok = m.group(0)
        return '<a class="auto" href="https://%s">%s</a>' % (tok, tok)
    t = _DOMP.sub(dom, t)
    t = _NOTLDP.sub(lambda m: '<a class="auto" href="%s">%s</a>' % (_NOTLD_MAP_P[m.group(1).lower()],
                                                        m.group(1)), t)
    t = _ARXP.sub(lambda m: 'arXiv <a class="auto" href="https://arxiv.org/abs/%s">%s</a>' % (
        m.group(1), m.group(1)), t)
    return t


def linkify_visible(page):
    """Wrap bare domains in visible text nodes only; never touch tags/attrs or
    literal regions (script/style/pre/code/anchors/title/button/label). Bails
    out unchanged if a nested anchor would be produced."""
    out = []
    for i, seg in enumerate(_LIT_P.split(page)):
        if i % 2:
            out.append(seg)
            continue
        parts = re.split(r"(<[^>]*>)", seg)
        for j in range(0, len(parts), 2):
            parts[j] = _linkify_text(parts[j])
        out.append("".join(parts))
    result = "".join(out)
    if re.search(r"<a\b[^>]*>[^<]*<a\b", result):
        return page
    return result


def _book_light():
    return {"--ink": "#17203a", "--muted": "#5b6a86", "--line": "#d6deef",
            "--accent": "#0b63d6", "--bg": "#f6f8fc", "--panel": "#ffffff"}


def _book_dark():
    return {"--ink": "#e8ecf5", "--muted": "#9fb0cc", "--line": "#2a3550",
            "--accent": "#5aa9ff", "--bg": "#0f1420", "--panel": "#171e2e",
            "--panel2": "#1e2740", "--accent2": "#7ee0a3", "--warn": "#ffcf6b",
            "--bad": "#ff7d7d", "color-scheme": "dark"}


if __name__ == "__main__":
    if len(sys.argv) > 3 and sys.argv[1] == "extract":
        n = extract(sys.argv[2], sys.argv[3])
        print(f"extracted {n} sections from {sys.argv[2]} into {sys.argv[3]}")
