#!/usr/bin/env python3
"""Build index.html: one fully self-contained interactive report.

Combines every docs/software/<PROJECT>.md (the per-repository findings), the aggregate
docs/findings.md, and the supporting docs (kernels, authors, dependencies, callgraph,
infographic) into one HTML file. CSS, JavaScript, the infographic PNG and SVG are all embedded —
no external assets or network access are needed to open the file.

Features: executive summary (dependency/coverage infographic, backend quick-start, add-a-backend
checklist, kernel master table, per-vendor SWOT), sortable + filterable findings table, selectable
infographic views (combined PNG, lineage SVG, coverage table), selectable document tabs, and hover
tooltips with full details.

Usage:  python3 make_findings_html.py
"""
import base64
import builtins
import glob
import html
import io
import json
import keyword
import os
import re
import sqlite3
import sys
import tokenize
from pathlib import Path

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS = os.path.join(BASE, "docs")
OUT = os.path.join(BASE, "index.html")
DB = os.path.join(BASE, "findings.db")

sys.path.insert(0, os.path.dirname(BASE))
import reader_controls as rc  # noqa: E402  (shared reader theme/layout controls)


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


TOKEN_CLASS = {
    tokenize.COMMENT: "com",
    tokenize.STRING: "str",
    tokenize.NUMBER: "num",
    tokenize.OP: "op",
}


def _slice_between(lines, start, end):
    if start == end:
        return ""
    if start[0] == end[0]:
        return lines[start[0] - 1][start[1]:end[1]]
    parts = [lines[start[0] - 1][start[1]:]]
    parts.extend(lines[start[0]:end[0] - 1])
    parts.append(lines[end[0] - 1][:end[1]])
    return "".join(parts)


def highlight_python(code):
    """Small, dependency-free Python highlighter using the stdlib tokenizer."""
    try:
        tokens = list(tokenize.generate_tokens(io.StringIO(code).readline))
    except (tokenize.TokenError, IndentationError, SyntaxError):
        return highlight_python_regex(code)
    lines = code.splitlines(keepends=True)
    out, last, prev = [], (1, 0), None
    for tok in tokens:
        typ, text, start, end, _ = tok
        if typ in (tokenize.ENCODING, tokenize.ENDMARKER):
            continue
        if start >= last and start[0] <= len(lines):
            gap = _slice_between(lines, last, start)
            if gap:
                out.append(html.escape(gap))
        cls = TOKEN_CLASS.get(typ)
        if typ == tokenize.NAME:
            if keyword.iskeyword(text):
                cls = "kw"
            elif text in builtins.__dict__:
                cls = "bi"
            elif prev in ("def", "class"):
                cls = "fn"
        if text:
            out.append(f'<span class="tok-{cls}">{html.escape(text)}</span>' if cls
                       else html.escape(text))
        if typ not in (tokenize.NL, tokenize.NEWLINE, tokenize.INDENT,
                       tokenize.DEDENT, tokenize.COMMENT):
            prev = text
        last = end
    if last[0] <= len(lines):
        rest = lines[last[0] - 1][last[1]:] + "".join(lines[last[0]:])
        if rest:
            out.append(html.escape(rest))
    return "".join(out)


PY_TOKEN_RE = re.compile(
    r"(?P<com>\#[^\n]*)"
    r'|(?P<str>"""(?:\\.|[^\\])*?"""|\'\'\'(?:\\.|[^\\])*?\'\'\''
    r'|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\')'
    r"|(?P<dec>@[A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)"
    r"|(?P<num>(?<![\w])(?:0[xX][0-9a-fA-F_]+|0[bB][01_]+|\d[\d_]*(?:\.[\d_]*)?"
    r"(?:[eE][+-]?\d+)?|\.\d[\d_]*(?:[eE][+-]?\d+)?)(?:[jJ])?(?![\w]))"
    r"|(?P<id>[A-Za-z_]\w*)"
    r"|(?P<op>[+\-*/%=<>!&|^~:.,;()\[\]{}]+)",
    re.S,
)


def highlight_python_regex(code):
    """Regex fallback for Python snippets that the stdlib tokenizer rejects (abridged code)."""
    out, last, prev = [], 0, None
    for m in PY_TOKEN_RE.finditer(code):
        if m.start() > last:
            out.append(html.escape(code[last:m.start()]))
        kind, text = m.lastgroup, m.group(0)
        if kind == "id":
            if keyword.iskeyword(text):
                cls = "kw"
            elif text in builtins.__dict__:
                cls = "bi"
            elif prev in ("def", "class"):
                cls = "fn"
            else:
                cls = None
        elif kind == "dec":
            cls = "pre"
        elif kind == "op":
            cls = "op"
        else:
            cls = {"com": "com", "str": "str", "num": "num"}[kind]
        out.append(f'<span class="tok-{cls}">{html.escape(text)}</span>' if cls
                   else html.escape(text))
        if text.strip():
            prev = text
        last = m.end()
    out.append(html.escape(code[last:]))
    return "".join(out)


C_KEYWORDS = set("""
auto break case const continue default do else enum extern for goto if inline
register restrict return sizeof static struct switch typedef union volatile while
_Alignas _Alignof _Atomic _Bool _Complex _Generic _Imaginary _Noreturn
_Static_assert _Thread_local
""".split())

CPP_KEYWORDS = C_KEYWORDS | set("""
alignas alignof and and_eq asm bitand bitor bool catch char8_t char16_t char32_t
class compl concept consteval constexpr constinit const_cast co_await co_return
co_yield decltype delete dynamic_cast explicit export false friend mutable
namespace new noexcept not not_eq nullptr operator or or_eq private protected
public reinterpret_cast requires static_assert static_cast template this
thread_local throw true try typeid typename using virtual wchar_t xor xor_eq
override final
""".split())

CUDA_KEYWORDS = {k.lower() for k in (CPP_KEYWORDS | set("""
__global__ __device__ __host__ __shared__ __constant__ __managed__ __restrict__
__launch_bounds__ __forceinline__ __inline__ __align__ __grid_constant__
__cluster_dims__ __device_builtin__ __cudart_builtin__
threadIdx blockIdx blockDim gridDim warpSize
__syncthreads __syncwarp __shfl __shfl_down_sync __shfl_up_sync __shfl_xor_sync
__shfl_sync __ballot_sync __activemask __ldg __builtin_assume
""".split()))}

C_TYPES = {t.lower() for t in set("""
void bool char short int long float double signed unsigned
size_t ssize_t ptrdiff_t intptr_t uintptr_t
int8_t int16_t int32_t int64_t uint8_t uint16_t uint32_t uint64_t
half __half __half2 bfloat16 __nv_bfloat16
float2 float3 float4 float8 int2 int3 int4 uint2 uint3 uint4 dim3
cudaError_t cudaStream_t cudaEvent_t cudaGraph_t hipError_t hipStream_t hipEvent_t
""".split())}

WGSL_KEYWORDS = set("""
alias break case const const_assert continue continuing default diagnostic discard
else enable false fn for if let loop override requires return struct switch true
var while
""".split())

WGSL_TYPES = set("""
array atomic bool f16 f32 i32 u32
mat2x2 mat2x3 mat2x4 mat3x2 mat3x3 mat3x4 mat4x2 mat4x3 mat4x4
ptr sampler sampler_comparison
texture_1d texture_2d texture_2d_array texture_3d texture_cube texture_cube_array
texture_multisampled_2d texture_storage_1d texture_storage_2d
texture_storage_2d_array texture_storage_3d texture_depth_1d texture_depth_2d
texture_depth_2d_array texture_depth_cube texture_depth_cube_array
texture_depth_multisampled_2d
vec2 vec2f vec2h vec2i vec2u vec3 vec3f vec3h vec3i vec3u vec4 vec4f vec4h vec4i vec4u
""".split())

PTX_OPS = set("""
abs activemask add addc all any atom bar barrier bfe bfi bfind brev brkpt call clz
cp cvt cvta div emm exit fence fma fns mad mad24 madc membar min max mov mul mul24
nanosleep neg not or pmext popc prmt rcp red rem ret sad selp set setp shf shfl shl
shr sin sqrt st sub suq syncthreads testp tex trap vabsdiff vadd vmax vmin vsub
vshl vote wgmma wmma tcgen05 ldmatrix stmatrix ld
""".split())

SHELL_KEYWORDS = set("""
if then elif else fi for while until do done case esac in function select
return local export readonly declare typeset unset shift exit break continue
source alias eval exec set trap wait time
""".split())

SQL_KEYWORDS = set("""
select from where and or not insert into values update set delete create table
index view drop alter add column primary key foreign references join inner left
right full outer cross on as group by order having limit offset union all distinct
case when then else end null is like in exists between asc desc with recursive
""".split())

MERMAID_KEYWORDS = set("""
graph flowchart sequenceDiagram classDiagram stateDiagram-v2 erDiagram gantt pie
journey mindmap timeline quadrantChart subgraph end participant actor note loop
alt else opt par and rect activate deactivate classDef class click style linkStyle
direction
""".split())

C_TOKEN_RE = re.compile(
    r"(?P<com>//[^\n]*|/\*.*?\*/)"
    r"|(?P<str>\"(?:\\.|[^\"\\])*\"|'(?:\\.|[^'\\])*')"
    r"|(?P<pre>^[ \t]*\#[ \t]*[A-Za-z_]\w*)"
    r"|(?P<dir>@[A-Za-z_]\w*)"
    r"|(?P<num>(?<![\w])(?:0[xX][0-9a-fA-F']+|0[bB][01']+|\d[\d']*(?:\.[\d']*)?"
    r"(?:[eE][+-]?\d+)?|\.\d[\d']*(?:[eE][+-]?\d+)?)(?:[uUlLfF]+)?(?![\w]))"
    r"|(?P<id>[A-Za-z_]\w*)"
    r"|(?P<op>[+\-*/%=<>!&|^~?:]+)",
    re.S | re.M,
)


def highlight_c_like(code, keywords, types=frozenset(), attributes=False):
    """Dependency-free C-family highlighter (C, C++, CUDA, HIP, SYCL, WGSL)."""
    out, last = [], 0
    for m in C_TOKEN_RE.finditer(code):
        if m.start() > last:
            out.append(html.escape(code[last:m.start()]))
        kind, text = m.lastgroup, m.group(0)
        if kind == "id":
            low = text.lower()
            if low in keywords:
                cls = "kw"
            elif low in types:
                cls = "type"
            elif re.match(r"\s*\(", code[m.end():]):
                cls = "fn"
            else:
                cls = None
        elif kind == "pre":
            cls = "pre"
        elif kind == "dir":
            cls = "pre" if attributes else None
        elif kind == "op":
            cls = "op"
        else:
            cls = {"com": "com", "str": "str", "num": "num"}[kind]
        out.append(f'<span class="tok-{cls}">{html.escape(text)}</span>' if cls
                   else html.escape(text))
        last = m.end()
    out.append(html.escape(code[last:]))
    return "".join(out)


PTX_TOKEN_RE = re.compile(
    r"(?P<com>//[^\n]*|/\*.*?\*/)"
    r"|(?P<str>\"(?:\\.|[^\"\\])*\")"
    r"|(?P<pre>^[ \t]*\.[A-Za-z_]\w*|\.[A-Za-z_]\w*)"
    r"|(?P<reg>%[A-Za-z_][\w.]*)"
    r"|(?P<num>(?<![\w])(?:0[xX][0-9a-fA-F]+|\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)(?![\w]))"
    r"|(?P<id>[A-Za-z_][\w.]*)"
    r"|(?P<op>[<>{}\[\](),;=+\-*/!&|^~:]+)",
    re.S | re.M,
)

PTX_TYPES = set("""pred ptr u8 u16 u32 u64 s8 s16 s32 s64 f16 f32 f64 b8 b16 b32 b64
v2 v4""".split())


def highlight_ptx(code):
    """Dependency-free PTX/SASS highlighter: opcodes, registers, directives, types."""
    out, last = [], 0
    for m in PTX_TOKEN_RE.finditer(code):
        if m.start() > last:
            out.append(html.escape(code[last:m.start()]))
        kind, text = m.lastgroup, m.group(0)
        if kind == "id":
            low = text.lower()
            if low in PTX_OPS or low.split(".")[0] in PTX_OPS:
                cls = "kw"
            elif low in PTX_TYPES:
                cls = "type"
            elif re.match(r"\s*\(", code[m.end():]):
                cls = "fn"
            else:
                cls = None
        elif kind == "reg":
            cls = "reg"
        elif kind == "pre":
            cls = "pre"
        elif kind == "op":
            cls = "op"
        else:
            cls = {"com": "com", "str": "str", "num": "num"}[kind]
        out.append(f'<span class="tok-{cls}">{html.escape(text)}</span>' if cls
                   else html.escape(text))
        last = m.end()
    out.append(html.escape(code[last:]))
    return "".join(out)


SH_TOKEN_RE = re.compile(
    r"(?P<com>\#[^\n]*)"
    r"|(?P<str>\"(?:\\.|[^\"\\])*\"|'[^']*')"
    r"|(?P<var>\$\{[^}]*\}|\$[A-Za-z_]\w*|\$[0-9@*#?$!-])"
    r"|(?P<num>(?<![\w])\d+(?![\w]))"
    r"|(?P<id>[A-Za-z_][\w-]*)"
    r"|(?P<op>[|&;<>()=]+)",
    re.S,
)


def highlight_shell(code):
    """Dependency-free shell highlighter: comments, strings, variables, keywords."""
    out, last = [], 0
    for m in SH_TOKEN_RE.finditer(code):
        if m.start() > last:
            out.append(html.escape(code[last:m.start()]))
        kind, text = m.lastgroup, m.group(0)
        if kind == "id":
            cls = "kw" if text.lower() in SHELL_KEYWORDS else (
                "fn" if re.match(r"\s*\(", code[m.end():]) else None)
        elif kind == "var":
            cls = "bi"
        elif kind in ("num", "op"):
            cls = kind
        else:
            cls = {"com": "com", "str": "str"}[kind]
        out.append(f'<span class="tok-{cls}">{html.escape(text)}</span>' if cls
                   else html.escape(text))
        last = m.end()
    out.append(html.escape(code[last:]))
    return "".join(out)


SQL_TOKEN_RE = re.compile(
    r"(?P<com>--[^\n]*|/\*.*?\*/)"
    r"|(?P<str>'(?:''|[^'])*')"
    r"|(?P<num>(?<![\w])\d+(?:\.\d+)?(?![\w]))"
    r"|(?P<id>[A-Za-z_]\w*)"
    r"|(?P<op>[=<>!+\-*/%,;().]+)",
    re.S,
)


def highlight_sql(code):
    """Dependency-free SQL highlighter: comments, strings, keywords, numbers."""
    out, last = [], 0
    for m in SQL_TOKEN_RE.finditer(code):
        if m.start() > last:
            out.append(html.escape(code[last:m.start()]))
        kind, text = m.lastgroup, m.group(0)
        if kind == "id":
            low = text.lower()
            cls = "kw" if low in SQL_KEYWORDS else (
                "fn" if re.match(r"\s*\(", code[m.end():]) else None)
        elif kind in ("num", "op"):
            cls = kind
        else:
            cls = {"com": "com", "str": "str"}[kind]
        out.append(f'<span class="tok-{cls}">{html.escape(text)}</span>' if cls
                   else html.escape(text))
        last = m.end()
    out.append(html.escape(code[last:]))
    return "".join(out)


MERMAID_TOKEN_RE = re.compile(
    r"(?P<com>%%[^\n]*)"
    r"|(?P<str>\"[^\"]*\"|'[^']*')"
    r"|(?P<op>--[xo>]|<-->|==>|-\.->|---|-->|--|==)"
    r"|(?P<id>[A-Za-z_][\w-]*)",
    re.I,
)


def highlight_mermaid(code):
    """Dependency-free Mermaid highlighter: diagram keywords, labels, links."""
    out, last = [], 0
    for m in MERMAID_TOKEN_RE.finditer(code):
        if m.start() > last:
            out.append(html.escape(code[last:m.start()]))
        kind, text = m.lastgroup, m.group(0)
        if kind == "id":
            cls = "kw" if text.lower() in MERMAID_KEYWORDS else None
        elif kind == "op":
            cls = "op"
        elif kind == "str":
            cls = "str"
        else:
            cls = "com"
        out.append(f'<span class="tok-{cls}">{html.escape(text)}</span>' if cls
                   else html.escape(text))
        last = m.end()
    out.append(html.escape(code[last:]))
    return "".join(out)


def highlight_code(code, lang):
    """Dispatch a fenced code block to the matching dependency-free highlighter."""
    key = (lang or "").strip().lower()
    if key in ("python", "py", "python3"):
        return highlight_python(code)
    if key in ("c", "h"):
        return highlight_c_like(code, C_KEYWORDS, C_TYPES)
    if key in ("cpp", "c++", "cc", "cxx", "hpp", "hxx"):
        return highlight_c_like(code, CPP_KEYWORDS, C_TYPES)
    if key in ("cuda", "cu", "cuh", "hip", "hipcc", "sycl", "opencl", "cl", "metal"):
        return highlight_c_like(code, CUDA_KEYWORDS, C_TYPES)
    if key == "wgsl":
        return highlight_c_like(code, WGSL_KEYWORDS, WGSL_TYPES, attributes=True)
    if key in ("ptx", "sass"):
        return highlight_ptx(code)
    if key in ("bash", "sh", "shell", "zsh", "console"):
        return highlight_shell(code)
    if key in ("sql", "sqlite"):
        return highlight_sql(code)
    if key in ("mermaid", "mmd"):
        return highlight_mermaid(code)
    return html.escape(code)


ID_ATTR = re.compile(r"""(?<![\w-])id=(?:"([^"]+)"|'([^']+)'|([\w-]+))""")


def add_heading_permalinks(doc):
    """Give every section heading an id and a # permalink.

    Existing ids (including the tab anchors) are respected; headings without one
    get a unique slug. Headings that already carry a perma are left untouched.
    """
    used = {m.group(1) or m.group(2) or m.group(3)
            for m in ID_ATTR.finditer(doc)}

    def repl(m):
        level, attrs, inner = m.group(1), m.group(2), m.group(3)
        if re.search(r'class=["\']?perma\b', inner):
            return m.group(0)
        idm = ID_ATTR.search(attrs)
        if idm:
            sid = idm.group(1) or idm.group(2) or idm.group(3)
        else:
            text = re.sub(r"<[^>]+>", "", inner)
            base = heading_slug(text) or "section"
            sid, n = base, 2
            while sid in used:
                sid = f"{base}-{n}"
                n += 1
            used.add(sid)
            attrs = f'{attrs} id="{sid}"'
        anchor = (f'<a class=perma href="#{html.escape(sid)}" title="Link to this section" '
                  f'aria-label="Permalink to this section">#</a>')
        return f"<h{level}{attrs}>{inner} {anchor}</h{level}>"

    return re.sub(r"<h([1-6])([^>]*)>(.*?)</h\1>", repl, doc, flags=re.S)


def md_to_html(text, base=DOCS, reserved=None):
    """Minimal, safe Markdown -> HTML for the report's doc panels (headings, tables, lists,
    fenced code, bold, inline code, links). No external dependencies.

    `reserved` seeds the heading-id set so document headings never shadow tab anchors.
    """
    out, i, lines = [], 0, text.split("\n")
    # Jekyll/GitHub Pages parses *.md through Liquid; docs/snippets.md is wrapped in
    # {% raw %}...{% endraw %} so PTX operands like "{%0,%1,%2,%3}" are not parsed as tags.
    # Drop those marker lines when embedding the same source into index.html.
    lines = [ln for ln in lines if ln.strip() not in ("{% raw %}", "{% endraw %}")]
    seen_ids = reserved if reserved is not None else set()
    while i < len(lines):
        ln = lines[i]
        if ln.startswith("```"):
            lang = ln[3:].strip()
            i += 1
            code = []
            while i < len(lines) and not lines[i].startswith("```"):
                code.append(lines[i]); i += 1
            i += 1
            code_text = chr(10).join(ln.rstrip() for ln in code)
            body = highlight_code(code_text, lang)
            out.append(f'<pre data-lang="{html.escape(lang)}"><code>{body}</code></pre>')
            continue
        if i + 1 < len(lines) and re.match(r"^\|.*\|$", ln) and re.match(r"^\|[\s:|-]+\|$", lines[i + 1]):
            header = [x.strip() for x in ln.strip("|").split("|")]
            i += 2
            body = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                body.append([x.strip() for x in lines[i].strip().strip("|").split("|")]); i += 1
            _mw = f' style="min-width:{len(header) * 170}px"' if len(header) >= 8 else ""
            out.append(f'<div class="tablewrap"><table{_mw}><thead><tr>' + "".join(f"<th>{inline(x)}</th>" for x in header)
                       + "</tr></thead><tbody>" + "".join(
                           "<tr>" + "".join(f"<td>{inline(x)}</td>" for x in row) + "</tr>" for row in body)
                       + "</tbody></table></div>")
            continue
        m = re.match(r"^(#{1,6})\s+(.*)$", ln)
        if m:
            lvl = len(m.group(1))
            label = m.group(2)
            sid = heading_slug(label) or "section"
            base, n = sid, 2
            while sid in seen_ids:
                sid = f"{base}-{n}"; n += 1
            seen_ids.add(sid)
            out.append(f'<h{lvl} id="{sid}">{inline(label)}</h{lvl}>'); i += 1; continue
        if re.match(r"^\s*[-*]\s+", ln):
            # collect list items AND their wrapped continuation lines (indented,
            # non-block) into ONE list so a multi-line item stays one <li>.
            # Indented sub-bullets still match the item pattern first, so nested
            # source bullets keep their current flat rendering.
            items = []
            while i < len(lines) and lines[i].strip():
                cur = lines[i]
                if re.match(r"^\s*[-*]\s+", cur):
                    items.append([re.sub(r"^\s*[-*]\s+", "", cur).strip()]); i += 1
                elif cur[:1].isspace() and items and not re.match(r"^(#{1,6}\s|\||```|>|<)", cur.strip()):
                    items[-1].append(cur.strip()); i += 1
                else:
                    break
            out.append("<ul>" + "".join(f'<li>{inline(" ".join(t))}</li>' for t in items) + "</ul>"); continue
        if re.match(r"^\d+\.\s+", ln):
            items = []
            while i < len(lines) and lines[i].strip():
                cur = lines[i]
                if re.match(r"^\d+\.\s+", cur):
                    items.append([re.sub(r"^\d+\.\s+", "", cur).strip()]); i += 1
                elif cur[:1].isspace() and items and not re.match(r"^(#{1,6}\s|\||```|>|<)", cur.strip()) \
                        and not re.match(r"^\s*[-*]\s+", cur):
                    # indented SUB-BULLETS break out (rendered as their own <ul>,
                    # as before) — only prose continuation lines merge into the item
                    items[-1].append(cur.strip()); i += 1
                else:
                    break
            out.append("<ol>" + "".join(f'<li>{inline(" ".join(t))}</li>' for t in items) + "</ol>"); continue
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


def heading_slug(text):
    """GitHub-compatible heading anchor (`docs/` links are written for GitHub)."""
    t = re.sub(r"<[^>]+>", "", text).lower()
    t = re.sub(r"[^\w\-\s]", "", t)
    return re.sub(r"\s", "-", t.strip())


def rewrite_href(href):
    """Resolve a doc link (authored relative to docs/) against the report's location."""
    if re.match(r"^[a-zA-Z][a-zA-Z0-9+.-]*:", href) or href.startswith(("#", "//", "/")):
        return href
    target = os.path.normpath(os.path.join(DOCS, href))
    if os.path.dirname(target) == DOCS and os.path.basename(target) in ("findings.html", "index.html"):
        target = OUT
    return os.path.relpath(target, os.path.dirname(OUT)).replace(os.sep, "/")


def inline(s):
    s = html.escape(s, quote=False)

    def link(m):
        href = m.group(2)
        if re.search(r"\s", href):  # not a valid Markdown destination; leave as code/text
            return m.group(0)
        href = rewrite_href(href)
        # .md -> .html applies to internal docs/*.md links only; absolute URLs
        # (e.g. github.com/.../SKILL.md) must keep their real path
        if href.endswith(".md") and "://" not in href:
            href = href[:-3] + ".html"
        return f'<a href="{html.escape(href)}">{m.group(1)}</a>'

    def image(m):
        alt, src = m.group(1), m.group(2)
        if re.search(r"\s", src):
            return m.group(0)
        target = os.path.normpath(os.path.join(DOCS, src))
        if target.endswith(".svg") and os.path.exists(target):
            data = base64.b64encode(open(target, "rb").read()).decode()
            return (f'<figure><img alt="{alt}" src="data:image/svg+xml;base64,{data}">'
                    f'<figcaption>{alt}</figcaption></figure>')
        return f'<img alt="{alt}" src="{html.escape(rewrite_href(src))}">'

    s = re.sub(r"!\[([^\]]*)\]\(([^)]+)\)", image, s)
    s = re.sub(r"(?<!!)\[([^\]]+)\]\(([^)]+)\)", link, s)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    s = re.sub(r"<code>(docs/[A-Za-z0-9_./-]*\.md)</code>",
               lambda m: (f'<a href="{m.group(1)[:-3]}.html"><code>{m.group(1)[:-3]}.html</code></a>'
                          if os.path.exists(os.path.join(BASE, m.group(1)[:-3] + ".html")) else m.group(0)), s)
    s = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)
    # italics: convert *word* pairs, but ONLY outside <code> spans and only when
    # the opening star starts a word — globs (docs/software/*.md) and C derefs
    # (*(ptr)) must stay literal. Content may not cross a newline so a match can
    # never bridge two block-level elements.
    parts = re.split(r"(<code>[\s\S]*?</code>|<img[^>]*>)", s)
    for j in range(0, len(parts), 2):
        parts[j] = re.sub(r"(?<![\w*])\*(?=[A-Za-z0-9])([^*\n]+?)\*(?![*\w])", r"<em>\1</em>", parts[j])
    s = "".join(parts)
    return s



DRIVER_CHAIN_INFORFA = """
<div class="chainbox" id="driverchain">
<h2>Acceleration chain — framework to accelerator driver</h2>
<p class="chain-sub">AI software stacks reach accelerator hardware through libraries, then the Linux
compute framework, then the device driver and finally the AI accelerator. Hover a stage for details.</p>
<div class="chain-flow">
<div class="chain-node" data-chain="AI Framework" title="AI Framework — PyTorch / TensorFlow / JAX / vLLM / SGLang / TGI: application-level model execution; dispatches kernels and collectives through libraries."><div class="chain-name">AI Framework</div><div class="chain-tag"><a href="docs/software/pytorch.html">PyTorch</a> / <a href="docs/software/tensorflow.html">TensorFlow</a> / <a href="docs/software/jax.html">JAX</a> / <a href="docs/software/vllm.html">vLLM</a> / <a href="docs/software/sglang.html">SGLang</a> / <a href="docs/software/tgi.html">TGI</a> / …</div><div class="chain-det">Application-level model execution; dispatches kernels and collectives through libraries.</div></div>
<div class="chain-link"></div>
<div class="chain-node" data-chain="AI Library" title="AI Library — NCCL / RCCL / oneCCL / DeepEP / DeepGEMM / ROCm / oneDNN / XLA / Triton / MSCCL: collective kernels, GEMM/MoE, attention, memory management (DMA-BUF / SHMEM / USM)."><div class="chain-name">AI Library</div><div class="chain-tag"><a href="docs/software/nccl.html">NCCL</a> / <a href="docs/software/rccl.html">RCCL</a> / oneCCL / <a href="docs/software/deep-ep.html">DeepEP</a> / <a href="docs/software/deep-gemm.html">DeepGEMM</a> / ROCm / oneDNN / <a href="docs/software/triton.html">Triton</a> / <a href="docs/software/msccl.html">MSCCL</a></div><div class="chain-det">Collective kernels, GEMM/MoE, attention and memory management (DMA-BUF / SHMEM / USM).</div></div>
<div class="chain-link"></div>
<div class="chain-node" data-chain="Linux Compute Driver" title="Linux Compute Driver — DRM_ACCEL / DRM / DMA-BUF / GEM / scheduler: Compute Acceleration Framework and DRM compute path owning scheduling, allocation and fault isolation for ML accelerators."><div class="chain-name">Linux Compute Driver</div><div class="chain-tag"><a href="docs/drivers.html">DRM_ACCEL</a> / DRM / DMA-BUF / GEM / scheduler</div><div class="chain-det">Compute Acceleration Framework and DRM compute path owning scheduling, allocation and faults for ML accelerators.</div></div>
<div class="chain-node" data-chain="AI Accelerator Hardware" title="AI Accelerator Hardware — AMD AI Engine / Intel NPU / Arm Ethos-U / Qualcomm Cloud AI / Rocket / Habana AI: NPU or GPU silicon executing inference/training workloads."><div class="chain-name">AI Accelerator Hardware</div><div class="chain-tag">AMD AI Engine / Intel NPU / Arm Ethos-U / Qualcomm Cloud AI / Rocket / Habana AI</div><div class="chain-det">NPU or GPU silicon that executes inference/training workloads; see the backend catalog in <a href="docs/kernels.html">docs/kernels.html</a>.</div></div>
</div>
<div class="chain-legend">Layers correspond to the framework &rarr; library &rarr; driver &rarr; hardware mapping catalogued in <a href="docs/drivers.html"><code>docs/drivers.html</code></a>.</div>
<span class="figcap"><b>Figure SECTION:</b> Framework → library → driver → hardware chain infographic (executive summary)</span>
</div>
"""

# ---------------------------------------------------------------------------
# Dispatch-path swimlane infographic (hwaccel README step 16).
#
# A real sequence/swimlane diagram (SVG lanes + arrows), not cards: one row per
# layer (framework → library → runtime → submission/doorbell → driver → hardware
# → completion → interrupt → wake-up), nodes per stage, arrows between
# consecutive stages. Per-operation and per-backend toggles re-render the chain;
# hover shows the source citation; click jumps to the traced section in the
# Dispatch path tab. Evidence status per node: source-backed / binary only /
# closed firmware / inferred / not checked.
# ---------------------------------------------------------------------------
DISPATCH_SWIMLANE = """
<div class="dsw" id="dsw">
<style>
.dsw{margin:14px 0;border:1px solid var(--line);border-radius:10px;background:var(--panel);padding:12px;overflow:hidden}
.dsw h2{margin:2px 0 6px;color:var(--blue)}
.dsw-sub{color:var(--mut);font-size:13px;margin:0 0 10px}
.dsw-ctl{display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin:8px 0}
.dsw-ctl .lbl{font-size:11px;color:var(--mut);text-transform:uppercase;letter-spacing:.04em;margin-right:2px}
.dsw-ctl button{font:inherit;font-size:12.5px;padding:4px 11px;border-radius:999px;border:1px solid var(--btnline);background:var(--panel);color:var(--fg);cursor:pointer}
.dsw-ctl button.on{background:var(--blue);border-color:var(--blue);color:var(--onaccent)}
.dsw-scroll{display:flex;overflow-x:auto;border:1px solid var(--line);border-radius:8px;background:var(--zebra)}
/* The swimlane SVG renders at its natural size (legible 11px labels); the scroll box pans
   horizontally and an HTML lane-label column stays pinned to the left edge. */
.dsw svg{display:block;width:auto;height:auto;max-width:none}
.dsw-scroll>svg{flex:0 0 auto}
.dsw-lanes{position:sticky;left:0;z-index:2;flex:0 0 auto;background:var(--panel);border-right:1px solid var(--line)}
.dsw-lane{height:62px;display:flex;align-items:center;font-size:11.5px;font-weight:700;color:var(--blue);padding:0 10px;box-sizing:border-box}
.dsw-legend{display:flex;gap:12px;flex-wrap:wrap;font-size:11.5px;color:var(--mut);margin-top:8px}
.dsw-legend .chip{display:inline-flex;align-items:center;gap:5px}
.dsw-legend .sw{width:11px;height:11px;border-radius:3px;border:2px solid}
.dsw-tip{position:fixed;z-index:99;max-width:460px;background:var(--tipbg);color:var(--tipink);padding:9px 11px;border-radius:7px;font-size:12px;line-height:1.4;box-shadow:0 6px 20px #0004;pointer-events:none;display:none}
.dsw-tip b{color:var(--tipaccent)}
</style>
<h2 data-sec="0">Dispatch swimlane — framework → library → runtime → submission → proxy/transport → driver → hardware → NIC/fabric → completion → interrupt → wake-up</h2>
<p class="dsw-sub">One row per layer; arrows follow one operator dispatch. Toggle the operation and the
backend: node colour is the evidence status, hover for the source citation, click to jump to the traced
section in the <a href="#dispatch">Dispatch path</a> tab. Stages marked <i>not checked</i> were not traced
in this environment and are left open rather than filled in.</p>
<div class="dsw-ctl" id="dsw-op"><span class="lbl">Operation</span></div>
<div class="dsw-ctl" id="dsw-be"><span class="lbl">Backend</span></div>
<div class="dsw-scroll" id="dsw-box"></div>
<div class="dsw-legend" id="dsw-legend"></div>
<span class="figcap"><b>Figure SECTION:</b> Dispatch swimlane — framework → library → runtime → driver → hardware → completion → interrupt → wake-up (cross-machine collectives: Dispatch path tab §9)</span>
</div>
<div class="dsw-tip" id="dsw-tip"></div>
<script>
(function(){
 var LANES=["Framework","Library","Runtime API","Submission / doorbell","Proxy / transport","Driver (KMD)","Hardware / firmware","NIC / fabric","Completion","Interrupt","Wake-up / return"];
 // stage id -> [lane, title, detail, status, src, sec]
 var S={
  fw_gemm:[0,"aten::mm / aten::addmm","TORCH_IMPL_FUNC(addmm_out_cuda) → addmm_out_cuda_impl → CUDABlas heuristic → library call","source","pytorch d2bf5f9 · aten/src/ATen/native/cuda/Blas.cpp:913,556; CUDABlas.cpp:617","1.1"],
  fw_attn:[0,"aten::scaled_dot_product_attention","select_sdp_backend → flash / mem-efficient / cuDNN / math backends","source","pytorch · sdp_utils.cpp:1378; attention.cu:908,942","1.2"],
  fw_conv:[0,"aten::convolution","ConvBackend selection: cudnn vs miopen predicate","source","pytorch · Convolution.cpp:485,1671","1.2"],
  fw_elem:[0,"ATen native elementwise kernel","direct kernel launch, no library layer (ApplyGridUtils grid helpers)","source","pytorch · aten/src/ATen/native/cuda/ApplyGridUtils.cuh","5.4"],
  lib_cublas:[1,"cuBLAS / cuBLASLt","cublasGemmEx / cublasLtMatmul after cublasLtMatmulAlgoGetHeuristic","binary","NVIDIA binary; call sites pytorch CUDABlas.cpp:1260,651,743","2"],
  lib_fmha:[1,"CUTLASS FMHA / cuDNN SDPA","run_mha_fwd template dispatch; cuDNN frontend graph for SDPA","binary","call sites pytorch flash_attn/flash_api.cpp:292; cudnn/MHA.cpp","2"],
  lib_cudnn:[1,"cuDNN frontend conv","cudnnBackendExecute; plan cache + heuristic","binary","pytorch Conv_v8.cpp:423,448","2"],
  lib_elem:[1,"none — direct ATen kernel","elementwise / norm / softmax launch hand-written ATen kernels","source","pytorch · aten/src/ATen/native/cuda/","5.4"],
  lib_hipblaslt:[1,"hipBLASLt → rocBLASLt → Tensile/CK","hipblasLtMatmul; Tensile logic tables; CK instances","source","hipBLASLt 3a609b0 hipblaslt.cpp:444; rocBLAS defce20 library/src/blas3/","2"],
  lib_ckfmha:[1,"CK FMHA / AOTriton","mha_fwd_ck (CK) or AOTriton flash (gfx90a/gfx942/gfx1100)","source","pytorch attention.cu:118-138,1785; transformers/hip/flash_attn/ck/mha_fwd_ck.hip; CK dispatcher/codegen/fmha/","2"],
  lib_miopen:[1,"MIOpen solver → CK/invoker","miopenConvolutionForward; GetSolutions; invokers","source","pytorch native/miopen/Conv_miopen.cpp:914; MIOpen 0697717 src/convolution.cpp:426","2"],
  lib_onednn:[1,"oneDNN / SYCL library path","not traced in this environment","unchecked","—","2"],
  rt_cuda:[2,"cudaLaunchKernel / cuLaunchKernel","user-mode ring: GPFIFO put token + USERD write (policy lives in the closed user-mode driver)","binary","NVIDIA libcuda.so (no source)","3.1"],
  rt_hip:[2,"hipModuleLaunchKernel → HSA AQL","ihipLaunchKernel → ihipModuleLaunchKernel → ihipLaunchKernelCommand → enqueue; AQL packet header/fence scopes; grid/workgroup sizes","source","ROCm/clr 1eb9a9b hip_module.cpp:504,415,354; palkernel.cpp:353-378","3.2"],
  rt_lz:[2,"ze_command_list_append_launch_kernel","Level Zero command-list append","source","compute-runtime 820495d level_zero/api/core/ze_cmdlist_api_entrypoints.cpp","3.3"],
  sub_nv:[3,"GPFIFO / USERD user-space ring","user-mode driver writes put token; KMD maps the page (nvidia_mmap); RM control GPFIFO_SCHEDULE 0xa06f0103 schedules the channel","binary","user-mode write binary only; KMD side open-gpu-kernel-modules f691356 nv.c:269,2649,3005; ctrla06fgpfifo.h:66; kernel_channel.c:3138","3.1"],
  sub_amd:[3,"AQL ring + doorbell store","_mm_sfence(); *(hardware_doorbell_ptr) = value; release-ordered write index; doorbell pages assigned per process","source","ROCR-Runtime ba56a24 amd_aql_queue.cpp:474,463; linux kfd_doorbell.c:31-40","3.2"],
  sub_lz:[3,"ze_command_queue_execute_command_lists","executeCommandLists → NEO submission (deeper path not checked)","source","compute-runtime ze_cmdqueue_api_entrypoints.cpp:35","3.3"],
  drv_nv:[5,"RM ioctl: nvidia_ioctl → rm_ioctl","channel/GPFIFO creation, USERD client-allocated, control-command dispatch","source","open-gpu-kernel-modules kernel-open/nvidia/nv.c:2649,3005; src/nvidia/src/kernel/gpu/fifo/kernel_channel.c:2284-2323","3.1"],
  drv_amd:[5,"AMDKFD ioctls → KFD DQM","AMDKFD_IOC_CREATE_QUEUE/UPDATE/DESTROY; kfd_ioctl_create_queue; MQD/HQD programming","source","ROCR-Runtime libhsakmt/src/queues.c:712; linux 15e8f96 amdkfd/kfd_chardev.c:381,3507; kfd_device_queue_manager_v9.c:47","3.2"],
  drv_lz:[5,"NEO / DRM kernel ioctls","not checked in this environment","unchecked","—","3.3"],
  hw_nv:[6,"host engine / GSP","GSP firmware closed; GSP-RPC message queue visible in KMD source","closed","open-gpu-kernel-modules src/nvidia/src/kernel/gpu/gsp/","4.1"],
  hw_amd:[6,"MEC firmware","consumes AQL packet rings; firmware closed — KMD only programs queue descriptors","closed","linux kfd_device_queue_manager_v9.c:47","4.1"],
  hw_lz:[6,"GPU compute engines","not checked","unchecked","—","4.1"],
  cmp_nv:[8,"device semaphore / timestamp","completion write observed by the user-mode driver; ordering inferred","inferred","—","4.2"],
  cmp_amd:[8,"HSA completion signal → dma_fence","queue completion signal; dma_fence_signal_timestamp_locked","source","linux drivers/dma-buf/dma-fence.c:353; palkernel.cpp:378","4.2"],
  cmp_lz:[8,"completion","not checked","unchecked","—","4.2"],
  int_nv:[9,"RM interrupt handling","ISR / bottom half in RM intr.c; stall + pending-engine queries","source","open-gpu-kernel-modules src/nvidia/src/kernel/gpu/intr/intr.c","4.2"],
  int_amd:[9,"amdgpu_irq_handler → KFD ISR","shared IRQ demux; event_interrupt_isr_v9 (KFD VMIDs only); pasid resolution","source","linux amdgpu/amdgpu_irq.c:235,396; amdkfd/kfd_int_process_v9.c:264,275","4.2"],
  int_lz:[9,"interrupt","not checked","unchecked","—","4.2"],
  wk_nv:[10,"cudaStreamSynchronize","user-mode wait; spin-vs-sleep policy binary only","binary","—","4.3"],
  wk_amd:[10,"eventfd / signal wait → hipStreamSynchronize","HSA signal wait; KFD event wake-up","source","ROCR-Runtime amd_aql_queue.cpp:139-147","4.3"],
  wk_lz:[10,"wait","not checked","unchecked","—","4.3"],
   fw_coll:[0,"ProcessGroupNCCL::all_reduce","c10d entry: operation stream, start/end events, waitForNcclOperation watchdog","source","pytorch d2bf5f9 · ProcessGroupNCCL.cpp:1058,1082,177","9.1"],
   lib_nccl:[1,"ncclAllReduce → ncclEnqueueCheck","ring/tree plan; LL vs Simple protocol; one plan per collective","source","nccl 351f33f · collectives.cc:206,231; enqueue.cc:554,969","9.2"],
   rt_nccl:[2,"ncclLaunchKernel (planner stream)","grid = nChannels; cuLaunchKernelEx, cluster attrs sm90+","source","nccl · enqueue/enqueue.cc:1956,1984","9.2"],
   sub_nccl:[3,"enqueue plan / grouped launch","fifo flags per protocol; groupStart batches collectives","source","pytorch NcclApi.cpp:573 (group); nccl enqueue plan","9.2"],
   prx_nccl:[4,"proxy thread progressOps","CPU proxy threads progress NET ops and poll completions","source","nccl · proxy.cc:801","9.5"],
   drv_nccl:[5,"ibv_post_send → NIC QP","proxy posts RDMA work requests to NIC queue pairs","source","nccl · transport/net_ib/p2p.cc:251","9.4"],
   hw_nccl:[6,"collective kernel (ring steps)","reduce-scatter + all-gather; inner loop not line-traced","source","nccl · enqueue.cc:1956 launch; rings.cc:29","9.4"],
   nic_nccl:[7,"NIC → switch → remote NIC","rail-local NIC (PATH_PXN); fabric internals closed","unchecked","nccl · graph.h:140-142; switch not in source","9.4"],
   cmp_nccl:[8,"stream completion event","launch-completion event joins device + proxy planes","source","nccl · enqueue.cc:1964; pytorch recordEnd :1095","9.5"],
   int_nccl:[9,"proxy CQ polling (no IRQ)","host polls NIC completions; no device interrupt on NET path","inferred","nccl · proxy.cc:801 polling model","9.5"],
   wk_nccl:[10,"WorkNCCL::wait → return","host blocks on end event; timeout revokes comm (watchdog)","source","pytorch · ProcessGroupNCCL.cpp:177,1095","9.5"],
   lib_rccl:[1,"rccl ncclAllReduce_impl","NCCL-API fork; ncclEnqueueCheck planner","source","rccl 57e5868 · collectives.cc:246; enqueue.cc:3027","9.6"],
   rt_rccl:[2,"HIP collective kernel launch","launch lines not traced here — ROCm §3.2 by analogy","inferred","rccl enqueue; HIP path §3.2","9.6"],
   prx_rccl:[4,"RCCL proxy progress","proxy pattern forked; NET plugin internals not traced","inferred","rccl · src/proxy.cc; transport.cc:15-20","9.6"],
   hw_rccl:[6,"collective kernel (XGMI ring)","XGMI edges as NVLink-type links","source","rccl · graph/topo.cc:620","9.6"],
   cmp_rccl:[8,"HIP stream event completion","by ROCm §4.2 analogy; RCCL lines not traced","inferred","§3.2/§4.2 HIP path","9.6"]
 };
 var CHAINS={
  "gemm|cuda":["fw_gemm","lib_cublas","rt_cuda","sub_nv","drv_nv","hw_nv","cmp_nv","int_nv","wk_nv"],
  "attn|cuda":["fw_attn","lib_fmha","rt_cuda","sub_nv","drv_nv","hw_nv","cmp_nv","int_nv","wk_nv"],
  "conv|cuda":["fw_conv","lib_cudnn","rt_cuda","sub_nv","drv_nv","hw_nv","cmp_nv","int_nv","wk_nv"],
  "elem|cuda":["fw_elem","lib_elem","rt_cuda","sub_nv","drv_nv","hw_nv","cmp_nv","int_nv","wk_nv"],
  "gemm|rocm":["fw_gemm","lib_hipblaslt","rt_hip","sub_amd","drv_amd","hw_amd","cmp_amd","int_amd","wk_amd"],
  "attn|rocm":["fw_attn","lib_ckfmha","rt_hip","sub_amd","drv_amd","hw_amd","cmp_amd","int_amd","wk_amd"],
  "conv|rocm":["fw_conv","lib_miopen","rt_hip","sub_amd","drv_amd","hw_amd","cmp_amd","int_amd","wk_amd"],
  "elem|rocm":["fw_elem","lib_elem","rt_hip","sub_amd","drv_amd","hw_amd","cmp_amd","int_amd","wk_amd"],
  "gemm|lz":["fw_gemm","lib_onednn","rt_lz","sub_lz","drv_lz","hw_lz","cmp_lz","int_lz","wk_lz"],
  "attn|lz":["fw_attn","lib_onednn","rt_lz","sub_lz","drv_lz","hw_lz","cmp_lz","int_lz","wk_lz"],
  "conv|lz":["fw_conv","lib_onednn","rt_lz","sub_lz","drv_lz","hw_lz","cmp_lz","int_lz","wk_lz"],
  "elem|lz":["fw_elem","lib_onednn","rt_lz","sub_lz","drv_lz","hw_lz","cmp_lz","int_lz","wk_lz"],
   "allreduce|nccl":["fw_coll","lib_nccl","rt_nccl","sub_nccl","prx_nccl","drv_nccl","hw_nccl","nic_nccl","cmp_nccl","int_nccl","wk_nccl"],
   "allreduce|rccl":["fw_coll","lib_rccl","rt_rccl","prx_rccl","hw_rccl","nic_nccl","cmp_rccl","int_nccl","wk_nccl"]
 };
 var OPS=[["gemm","GEMM / matmul"],["attn","Attention"],["conv","Convolution"],["elem","Elementwise / norm"],["allreduce","All-reduce (collective)"]];
 var BES=[["cuda","CUDA"],["rocm","ROCm"],["lz","Level Zero"],["nccl","NCCL"],["rccl","RCCL"]];
 var STY={source:["var(--ev-source-ink)","var(--ev-source-bg)","source-backed"],binary:["var(--ev-binary-ink)","var(--ev-binary-bg)","binary only"],
          closed:["var(--ev-closed-ink)","var(--ev-closed-bg)","closed firmware"],inferred:["var(--ev-inferred-ink)","var(--ev-inferred-bg)","inferred"],
          unchecked:["var(--ev-unchecked-ink)","var(--ev-unchecked-bg)","not checked"]};
 var curOp="gemm",curBe="cuda";
 var box=document.getElementById('dsw-box'),tip=document.getElementById('dsw-tip');
 function esc(s){return String(s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;")}
 function wrap(t,n){var w=[],cur="";t.split(/\\s+/).forEach(function(word){
   if((cur+" "+word).trim().length>n){if(w.length<2){w.push(cur.trim());cur=word}else{cur+=" ";return}}else cur=(cur+" "+word).trim()});
   if(cur&&w.length<3)w.push(cur);if(w.length===3&&t.split(/\\s+/).length>w.join(" ").split(/\\s+/).length)w[2]+="…";return w}
 function render(){
   var chain=CHAINS[curOp+"|"+curBe]||[];
   var NW=178,NH=52,RH=62,CW=NW+26,PAD=16,top=34;
   var lanesHtml='<div class="dsw-lanes" style="padding-top:20px">'+LANES.map(function(n,i){
     return '<div class="dsw-lane" style="background:'+(i%2?"var(--lane1)":"var(--lane2)")+'">'+esc(n)+'</div>';}).join('')+'</div>';
   if(!chain.length){
     var naMsg=(curBe==="nccl"||curBe==="rccl")
       ? "N/A — "+curBe.toUpperCase()+" is a collective communication library; select the All-reduce operation"
       : "N/A — no traced dispatch chain for this operation × backend";
     var pw=720,ph=top+LANES.length*RH+10;
     var psvg='<svg width="'+pw+'" height="'+ph+'" viewBox="0 0 '+pw+' '+ph+'" role="img" aria-label="N/A">'
       +'<rect x="0" y="0" width="'+pw+'" height="'+ph+'" style="fill:var(--na-bg)"/>'
       +LANES.map(function(n,i){return '<rect x="0" y="'+(top+i*RH-14)+'" width="'+pw+'" height="'+RH+'" style="fill:'+((i%2)?"var(--lane1)":"var(--na-bg)")+'"/>';}).join('')
       +'<text x="'+(pw/2)+'" y="'+(ph/2-8)+'" text-anchor="middle" font-size="26" font-weight="700" style="fill:var(--ev-unchecked-ink)">N/A</text>'
       +'<text x="'+(pw/2)+'" y="'+(ph/2+22)+'" text-anchor="middle" font-size="13" style="fill:var(--mut)">'+esc(naMsg)+'</text></svg>';
     box.innerHTML=lanesHtml+psvg;
     return;
   }
   var W=PAD+chain.length*CW+16,H=top+LANES.length*RH+10;
   var svg='<svg width="'+W+'" height="'+H+'" viewBox="0 0 '+W+' '+H+'" role="img" aria-label="Dispatch swimlane">';
   svg+='<defs><marker id="dsw-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#334155"/></marker></defs>';
   LANES.forEach(function(name,i){var y=top+i*RH;
     svg+='<rect x="0" y="'+(y-14)+'" width="'+W+'" height="'+RH+'" style="fill:'+((i%2)?"var(--lane1)":"var(--lane2)")+'"/>';
     svg+='<line x1="0" y1="'+(y-14)+'" x2="'+W+'" y2="'+(y-14)+'" style="stroke:var(--svgline)"/>';});
   var pts=[];
   chain.forEach(function(id,i){var st=S[id];if(!st)return;
     var lane=st[0],x=PAD+i*CW,y=top+lane*RH-14+5;
     pts.push({x:x,y:y,i:i});
     var col=STY[st[3]]||STY.unchecked;
     var lines=wrap(st[1],30);
     svg+='<g class="dsw-node" data-id="'+esc(id)+'" data-sec="'+esc(st[5])+'" style="cursor:pointer">';
     svg+='<rect x="'+x+'" y="'+y+'" width="'+NW+'" height="'+NH+'" rx="8" fill="'+col[1]+'" stroke="'+col[0]+'" stroke-width="2"/>';
     lines.forEach(function(ln,j){svg+='<text x="'+(x+9)+'" y="'+(y+17+j*13)+'" font-size="11" font-weight="600" style="fill:var(--fg)">'+esc(ln)+'</text>'});
     svg+='<text x="'+(x+9)+'" y="'+(y+NH-7)+'" font-size="9.5" fill="'+col[0]+'">'+esc(st[3])+'</text>';
     svg+='</g>';});
   for(var i=0;i<pts.length-1;i++){var a=pts[i],b=pts[i+1];
     var x1=a.x+NW,y1=a.y+NH/2,x2=b.x,y2=b.y+NH/2;
     var mx=(x1+x2)/2;
     svg+='<path d="M'+x1+','+y1+' C'+mx+','+y1+' '+mx+','+y2+' '+x2+','+y2+'" fill="none" style="stroke:var(--ink2)" stroke-width="2" marker-end="url(#dsw-arrow)"/>';}
   svg+='</svg>';
   box.innerHTML=lanesHtml+svg;
   box.querySelectorAll('.dsw-node').forEach(function(g){
     var st=S[g.getAttribute('data-id')];
     g.addEventListener('mouseenter',function(){tip.innerHTML='<b>'+esc(st[1])+'</b> — <i>'+esc(st[3])+'</i><br>'+esc(st[2])+'<br><b>src:</b> '+esc(st[4]);tip.style.display='block'});
     g.addEventListener('mousemove',function(e){var x=Math.min(e.clientX+14,innerWidth-480),y=Math.min(e.clientY+16,innerHeight-120);tip.style.left=Math.max(4,x)+'px';tip.style.top=Math.max(4,y)+'px'});
     g.addEventListener('mouseleave',function(){tip.style.display='none'});
     g.addEventListener('click',function(){jumpTo(st[5])});});
 }
 function jumpTo(sec){
   var panel=document.getElementById('dispatch');if(!panel)return;
   var hs=panel.querySelectorAll('h2,h3,h4');
   for(var i=0;i<hs.length;i++){var t=hs[i].textContent.replace(/\\s*#\\s*$/,'').trim();
     if(t.indexOf(sec)===0){hs[i].scrollIntoView({block:'start',behavior:'smooth'});
       hs[i].style.transition='background .3s';hs[i].style.background='var(--rowhover)';
       setTimeout(function(){hs[i].style.background=''},1600);return;}}
 }
 function mkBtns(host,items,cur,fn){items.forEach(function(it){var b=document.createElement('button');
   b.type='button';b.textContent=it[1];b.dataset.k=it[0];
   b.addEventListener('click',function(){fn(it[0]);
     host.querySelectorAll('button').forEach(function(x){x.classList.toggle('on',x===b)});});
   host.appendChild(b);});}
 mkBtns(document.getElementById('dsw-op'),OPS,curOp,function(k){curOp=k;render()});
 mkBtns(document.getElementById('dsw-be'),BES,curBe,function(k){curBe=k;render()});
 document.getElementById('dsw-op').querySelector('button').classList.add('on');
 document.getElementById('dsw-be').querySelector('button').classList.add('on');
 var lg=document.getElementById('dsw-legend');
 Object.keys(STY).forEach(function(k){var s=document.createElement('span');s.className='chip';
   s.innerHTML='<span class="sw" style="border-color:'+STY[k][0]+';background:'+STY[k][1]+'"></span>'+STY[k][2];lg.appendChild(s)});
 render();
})();
</script>
"""

# ---------------------------------------------------------------------------
# Executive summary
#
# Every number in the summary is derived at build time: findings/projects/authors
# from findings.db, kernel coverage from the master table (and llama.cpp section A)
# in docs/kernels.md, and gap notes from the "Gap summary by backend" table.
# ---------------------------------------------------------------------------

BUG_RE = re.compile(r"hang|deadlock|race|use-after|out-of-bounds|\bOOB\b|overflow|crash|segfault|fault", re.I)
PERF_RE = re.compile(r"perf|throughput|latency|faster|speed|optimi[sz]|regression", re.I)

# api/dispatch/enable are the quick-start guide; cols/a_col select kernel-coverage
# evidence; db/regex select findings evidence. Extra vendors beyond the README's
# minimum list are included because the catalog and DB cover them.
VENDORS = [
    dict(name="NVIDIA CUDA", db=["cuda"], cols=["CUDA"], gap_key=None,
         api="CUDA Runtime/Driver API + cuBLAS, cuDNN, CUTLASS",
         dispatch="nvcc compiles `__global__` kernels; streams and CUDA graphs launch them",
         enable="`GGML_CUDA=ON` · `CUDA_VISIBLE_DEVICES` · `CMAKE_CUDA_ARCHITECTURES` · `TORCH_CUDA_ARCH_LIST`"),
    dict(name="AMD ROCm", db=["rocm"], cols=["ROCm / HIP"], gap_key=None,
         api="HIP + rocBLAS, MIOpen, Composable Kernel (CK)",
         dispatch="hipcc builds HIP sources; hipify ports CUDA sources; HIP streams/graphs launch",
         enable="`GGML_HIP=ON` · `HIP_VISIBLE_DEVICES` · `PYTORCH_ROCM_ARCH` · `ROCM_PATH`"),
    dict(name="Intel SYCL/oneAPI + AMX", db=["sycl", "oneapi", "xpu", "ipex", "amx", "openvino", "onnx"],
         cols=["SYCL / oneAPI", "CPU / AMX"], a_col="CPU", gap_key="cpu / amx",
         api="SYCL 2020 + oneDNN/oneMKL for GPU; oneDNN + AMX tiles for CPU",
         dispatch="DPC++ (`icpx -fsycl`) queues dispatch SYCL kernels; oneDNN primitives call AMX/AVX paths",
         enable="`source /opt/intel/oneapi/setvars.sh` · `GGML_SYCL=ON` · `ONEAPI_DEVICE_SELECTOR` · `ONEDNN_MAX_CPU_ISA=AVX512_CORE_AMX`"),
    dict(name="Apple Metal/MPS", db=["metal"], cols=["Metal / MPS"], a_col="Metal", gap_key="metal / mps",
         api="Metal Shading Language + MPS/MPSGraph",
         dispatch="`.metal` kernels compiled into pipelines; MPS ops wrap vendor graph primitives",
         enable="`GGML_METAL=ON` · `PYTORCH_ENABLE_MPS_FALLBACK=1` (macOS only)"),
    dict(name="Microsoft DirectML", db=["dml"], cols=["DirectML"], gap_key=None,
         api="DirectML metacommands over DirectX 12 compute",
         dispatch="`IDMLDevice` compiles operator graphs; DML dispatches to the installed driver",
         enable="`pip install torch-directml` · `torch_directml.device()` · Windows + DX12 driver"),
    dict(name="Google TPU/XLA", db=["tpu"], cols=["TPU / XLA"], gap_key=None,
         api="XLA + Pallas kernels, lowered through Mosaic to the TPU runtime",
         dispatch="Pallas kernel bodies lower to Mosaic; PJRT executes compiled executables",
         enable="`PJRT_DEVICE=TPU` · `pip install libtpu` · `XLA_USE_BF16=1`"),
    dict(name="AWS Trainium/Neuron", db=["neuron"], cols=[], a_col=None, gap_key=None,
         api="AWS Neuron SDK (`torch-neuronx`, `neuronx-cc`) + NxD runtime",
         dispatch="Graphs are compiled ahead of time by neuronx-cc; NxD executes on Trainium/Inferentia",
         enable="`pip install torch-neuronx` · `NEURON_RT_VISIBLE_CORES` · `NEURON_COMPILE_CACHE_URL`"),
    dict(name="Habana/Gaudi", db=["hpu"], cols=["HPU / Gaudi"], gap_key=None,
         api="SynapseAI + `habana_frameworks.torch` + vendor GEMM/attention ops",
         dispatch="Eager or lazy graph capture; Habana runtime executes fused ops on Gaudi",
         enable="`HABANA_VISIBLE_DEVICES` · `PT_HPU_LAZY_MODE=1` · SynapseAI container"),
    dict(name="Huawei Ascend/CANN", db=["npu"], cols=["NPU / CANN"], gap_key="npu / cann",
         api="CANN + ACLNN graph operators + `torch_npu`",
         dispatch="ACLNN graph calls replace hand-written kernels; CANN schedules them on Ascend cores",
         enable="`ASCEND_HOME_PATH` · `source set_env.sh` · `GGML_CANN=ON` · `pip install torch_npu`"),
    dict(name="Moore Threads MUSA", db=["musa"], cols=["MUSA"], gap_key="musa",
         api="MUSA toolchain + muDNN (a cuDNN-compatible shim)",
         dispatch="`mcc` builds MUSA sources; muDNN serves GEMM/conv/attention",
         enable="`MUSA_HOME` · `mcc` on PATH · `pip install torch_musa` · `MUSA_VISIBLE_DEVICES`"),
    dict(name="Qualcomm Hexagon", db=[], regex=r"hexagon", cols=[], a_col="Hexagon", gap_key="hexagon",
         api="Hexagon SDK + HTP NN library (`ggml-hexagon/htp`)",
         dispatch="HTP graphs/kernels run on the Hexagon NPU; CPU fallback for missing ops",
         enable="`GGML_HEXAGON=ON` · `HEXAGON_SDK_ROOT` · `ADSP_LIBRARY_PATH`"),
    dict(name="Arm Ethos-U/SME", db=[], regex=r"ethos[- ]?u|\bsme\b", cols=[], a_col="Ethos-U", gap_key="ethos-u",
         api="Ethos-U Vela/ExecuTorch for NPU; Arm SME intrinsics for CPU",
         dispatch="Vela compiles NPU command streams; SME tiles execute on Armv9 CPU cores",
         enable="`GGML_CPU_ARM_ARCH` · `-march=armv9-a+sme` · ExecuTorch Ethos-U delegate"),
    dict(name="WebGPU", db=["webgpu"], cols=["WebGPU"], a_col="WebGPU", gap_key="webgpu",
         api="WGSL + the WebGPU API (Dawn/wgpu implementations)",
         dispatch="WGSL compute shaders are compiled by the browser/dawn driver and dispatched in workgroups",
         enable="`GGML_WEBGPU=ON` · `navigator.gpu` in a WebGPU-capable browser"),
    dict(name="CPU/SIMD", db=["cpu"], cols=["CPU / AMX"], a_col="CPU", gap_key="cpu / amx",
         api="ATen/oneDNN CPU kernels + AVX-512/AMX, NEON/SVE/SME, RVV, VSX, VXE",
         dispatch="Compiled intrinsics and vector loops; oneDNN selects the widest ISA at runtime",
         enable="`GGML_CPU=ON` · `-march=native` · `ONEDNN_MAX_CPU_ISA=AVX512_CORE_AMX`"),
    dict(name="Khronos Vulkan", db=["vulkan"], cols=["Vulkan"], a_col="Vulkan", gap_key="vulkan",
         api="GLSL compute shaders compiled to SPIR-V",
         dispatch="Vulkan compute pipelines dispatch workgroups through the vendor ICD",
         enable="`GGML_VULKAN=ON` · `VULKAN_SDK` · `VK_ICD_FILENAMES`"),
    dict(name="Khronos OpenCL", db=["opencl"], cols=["OpenCL"], a_col="OpenCL", gap_key="opencl",
         api="OpenCL C kernels",
         dispatch="`clBuildProgram` compiles kernels; command queues dispatch them through the ICD",
         enable="`GGML_OPENCL=ON` · `OCL_ICD_VENDORS` · `clinfo`"),
    dict(name="Triton (portable GPU DSL)", db=["triton"], cols=["Triton"], gap_key=None,
         api="Triton language/IR (MLIR) + `tl` primitives",
         dispatch="JIT lowers Triton IR to PTX (NVIDIA) or HSACO/AMDGCN (AMD)",
         enable="`TRITON_CACHE_DIR` · AMD: `TRITON_HIP_*` · Python package `triton`"),
    dict(name="Cambricon MLU", db=["mlu"], cols=[], a_col=None, gap_key=None,
         api="BANG C + CNNL via `torch_mlu`",
         dispatch="DeepSpeed `op_builder/mlu` and torch_mlu dispatch to CNNL kernels",
         enable="`pip install torch_mlu` · `MLU_VISIBLE_DEVICES` · BANG toolkit"),
    dict(name="IBM zDNN", db=[], regex=r"zdnn|ibm z", cols=[], a_col="zDNN", gap_key="zdnn",
         api="IBM zDNN library on IBM Z",
         dispatch="zDNN graph API executes NNPA instructions; CPU fallback for missing families",
         enable="`GGML_ZDNN=ON` · zDNN runtime libraries on IBM Z"),
]

ADD_BACKEND_STEPS = [
    ("Locate the device abstraction and dispatch layer.",
     "Start from the capability entry points mapped in `docs/callgraph.md` — e.g. llama.cpp "
     "`ggml_backend_dev_supports_op` / `ggml_backend_supports_buft`, vLLM `Platform.supports_op`, "
     "PyTorch `at::cuda::getCurrentCUDAStream` and the `Backend`/`DeviceInterface` registries."),
    ("Implement capability queries and availability probes.",
     "Report device name/count, memory, supported ops and buffer types; gate every kernel path on "
     "these probes so unsupported ops fall back instead of failing."),
    ("Port or bind kernels family by family.",
     "Use the master table below as the work list; prioritise GEMM, quantized matvec, "
     "flash/decode attention, RMSNorm/softmax and elementwise, then MoE, collectives and optimizer."),
    ("Wire memory management.",
     "Support the backend's unified/pinned/host-device model (`cudaMallocManaged`/`cudaMallocHost` "
     "analogues, SYCL USM, HIP pinned memory, DMA-BUF/UMA) and register it with the allocator layer."),
    ("Register the backend in build files, packaging and runtime selection.",
     "Add the CMake option / Python extra / platform plugin (e.g. `GGML_<BACKEND>=ON`, "
     "`VLLM_TARGET_DEVICE`, a `Platform` subclass) and auto-detect it at startup."),
    ("Add correctness tests and a reference fallback.",
     "Diff every ported kernel against the CUDA or CPU reference on small shapes, then add "
     "tolerance-based tests, CI coverage and an explicit fallback path."),
    ("Document remaining gaps.",
     "Record uncovered families and the substitution vs AI-assisted authoring plan in "
     "`docs/kernels.md` under \"Backend coverage gaps\" (README step 11)."),
]


def parse_md_table(text, start_marker, end_marker):
    """Parse the first pipe table between two Markdown markers."""
    s = text.find(start_marker)
    if s < 0:
        return [], []
    e = text.find(end_marker, s + len(start_marker))
    if e < 0:
        e = len(text)
    lines = [ln for ln in text[s:e].splitlines() if ln.strip().startswith("|")]
    if len(lines) < 2:
        return [], []
    header = [c.strip() for c in lines[0].strip().strip("|").split("|")]
    body = []
    for ln in lines[2:]:
        cells = [c.strip() for c in ln.strip().strip("|").split("|")]
        if len(cells) == len(header):
            body.append(cells)
    return header, body


def coverage_from_table(header, table_rows, cols):
    """Return (covered, gaps) family lists for the given column names, or (None, None)."""
    idx = {h: i for i, h in enumerate(header)}
    present = [c for c in cols if c in idx]
    if not present:
        return None, None
    covered, gaps = [], []
    for row in table_rows:
        ok = any(row[idx[c]].strip() not in ("", "—", "-") for c in present)
        (covered if ok else gaps).append(row[0])
    return covered, gaps


def vendor_rows(vendor, rows):
    if vendor.get("db"):
        wanted = set(vendor["db"])
        return [r for r in rows if r["backend"] in wanted]
    rx = re.compile(vendor["regex"], re.I)
    return [r for r in rows if rx.search(f"{r['message'] or ''} {r['notes'] or ''}")]


def vendor_stats(vendor, rows):
    vr = vendor_rows(vendor, rows)
    projects = {}
    for r in vr:
        projects[r["project"]] = projects.get(r["project"], 0) + 1
    top = ", ".join(f"{p} ({n})" for p, n in sorted(projects.items(), key=lambda kv: -kv[1])[:3])
    bugs = sum(1 for r in vr if BUG_RE.search(f"{r['message'] or ''} {r['notes'] or ''}"))
    perf = sum(1 for r in vr if PERF_RE.search(f"{r['message'] or ''} {r['notes'] or ''}"))
    return len(vr), len(projects), bugs, perf, top


def build_exec_summary(rows, master_header, master_rows, section_a_header, section_a_rows,
                       gap_notes, n_projects, n_backends, n_authors, png):
    families = len(master_rows)
    # --- headline stats -----------------------------------------------------
    stats = [
        (len(rows), "findings in findings.db"),
        (n_projects, "cloned projects"),
        (n_backends, "backend labels"),
        (n_authors, "commit authors"),
        (families, "kernel families"),
        (len(VENDORS), "vendors / backends"),
    ]
    stat_html = "".join(
        f"<div class=stat><b>{n}</b><span>{html.escape(label)}</span></div>" for n, label in stats)

    # --- quick start guide --------------------------------------------------
    qs = []
    for v in VENDORS:
        qs.append(
            "<tr><td class=vn>{}</td><td>{}</td><td>{}</td><td>{}</td></tr>".format(
                inline(v["name"]), inline(v["api"]), inline(v["dispatch"]), inline(v["enable"])))
    quickstart = (
        "<table id=quickstart><thead><tr><th>Backend / vendor</th><th>Abstraction &amp; API</th>"
        "<th>How kernels are dispatched</th><th>Enable from a clean checkout</th></tr></thead>"
        "<tbody>" + "".join(qs) + "</tbody></table>")

    # --- steps to add a backend --------------------------------------------
    steps_html = "<ol class=steps>" + "".join(
        f"<li><b>{inline(title)}</b> {inline(body)}</li>" for title, body in ADD_BACKEND_STEPS) + "</ol>"

    # --- master table (sortable + filterable) ------------------------------
    mhead = "".join(f"<th>{inline(h)}</th>" for h in master_header)
    mbody = "".join(
        "<tr>" + "".join(f"<td>{inline(c)}</td>" for c in r) + "</tr>" for r in master_rows)
    master_html = (
        "<div class=controls><input id=mtf placeholder=\"Filter kernel families or values…\">"
        "<span class=hint>Click a column header to sort; type to filter rows.</span></div>"
        "<div class=tblwrap><table id=mastertbl class=sortable><thead><tr>" + mhead +
        "</tr></thead><tbody>" + mbody + "</tbody></table></div>")

    # --- per-vendor SWOT (ranked most capable first) ------------------------
    swot_entries = []
    for v in VENDORS:
        master_cov = coverage_from_table(master_header, master_rows, v["cols"]) if v.get("cols") else (None, None)
        a_cov = (coverage_from_table(section_a_header, section_a_rows, [v["a_col"]])
                 if v.get("a_col") else (None, None))
        covered, gaps = master_cov if master_cov[0] is not None else a_cov
        total = (len(master_rows) if master_cov[0] is not None
                 else len(section_a_rows) if a_cov[0] is not None else 0)
        n_find, n_proj, bugs, perf, top = vendor_stats(v, rows)
        ev_parts = ([f"{n_find} findings · {n_proj} projects"] if n_find else
                    ["no DB-labelled findings"])
        if master_cov[0] is not None:
            ev_parts.append(f"master {len(master_cov[0])}/{len(master_rows)}")
        if a_cov[0] is not None:
            ev_parts.append(f"llama.cpp {len(a_cov[0])}/{len(section_a_rows)}")
        if master_cov[0] is None and a_cov[0] is None:
            ev_parts.append("runtime-delegated")
        evidence = " · ".join(ev_parts)

        # Strengths
        if covered is not None:
            sample = ", ".join(covered[:4])
            s = (f"{len(covered)}/{total} catalogued kernel families have a dedicated implementation "
                 f"(e.g. {sample}).")
            s += (f" {n_find} findings across {n_proj} projects"
                  + (f"; most active: {top}." if top else ".")) if n_find else \
                 " No findings carry this backend label, so coverage evidence is the kernel catalog."
        else:
            s = (f"{n_find} findings across {n_proj} projects"
                 + (f" (most active: {top})" if top else "")
                 + "; work is concentrated in compiler/runtime bring-up rather than hand-written kernels.")
        # Weaknesses
        note = re.sub(r"\s+", " ", gap_notes.get(v.get("gap_key") or "", "")).strip()
        if gaps:
            gtxt = ", ".join(gaps[:6]) + (" …" if len(gaps) > 6 else "")
            w = f"{len(gaps)}/{total} families have no dedicated kernel: {gtxt}."
            if note:
                w += " llama.cpp lens: " + note
        elif covered is not None:
            w = (f"No family gap in the master table; residual risk is depth — coverage counts "
                 f"files, not performance parity or edge-case correctness.")
            if note:
                w += " llama.cpp lens: " + note
        else:
            w = ("No hand-written kernel column in these trees; the backend is reached through an "
                 "ahead-of-time compiler or vendor graph runtime, so gaps surface as unsupported ops.")
        # Opportunities
        if gaps:
            o = (f"Port {', '.join(gaps[:3])} by substitution (vendor runtime / oneDNN-style library) "
                 f"or AI-assisted authoring from the CUDA reference, as specified in README step 11.")
        elif covered is not None:
            o = (f"Deepen the {len(covered)} covered families: add tolerance tests against the CUDA/CPU "
                 f"reference, then close performance gaps on GEMM, attention and quantized matvec.")
        else:
            o = ("Expose common families (GEMM, quantized matvec, attention) as first-class kernels so "
                 "the stack does not depend on one opaque compiler release.")
        # Threats
        deleg = 0
        if v.get("cols"):
            idx = {h: i for i, h in enumerate(master_header)}
            for r in master_rows:
                for c in v["cols"]:
                    j = idx.get(c)
                    if j is not None and re.search(r"via |ACLNN|muDNN|metacommand|DML |delegat",
                                                   r[j], re.I):
                        deleg += 1
        t = (f"{bugs} bug/hang and {perf} perf-related findings in the DB"
             + (f"; {deleg} covered cells delegate to a vendor runtime" if deleg else "")
             + ("; kernel evidence is llama.cpp-centric, so other stacks may differ." if v.get("a_col") else "."))
        ratio = (len(covered) / total) if (covered is not None and total) else 0.0
        swot_entries.append((
            (1 if covered is not None else 0, ratio, n_find, n_proj), v["name"],
            "<tr><td class=vn><b>{}</b><br><span class=ev>{}</span></td>"
            "<td><ul class=swot><li>{}</li></ul></td>"
            "<td><ul class=swot><li>{}</li></ul></td>"
            "<td><ul class=swot><li>{}</li></ul></td>"
            "<td><ul class=swot><li>{}</li></ul></td></tr>".format(
                inline(v["name"]), html.escape(evidence), inline(s), inline(w), inline(o), inline(t))))
    # Coverage ratio, then findings and project breadth; most capable alternatives first.
    swot_entries.sort(key=lambda e: (-e[0][0], -e[0][1], -e[0][2], -e[0][3], e[1]))
    swot_html = (
        "<table id=swot><thead><tr><th>Vendor</th><th>Strengths</th><th>Weaknesses</th>"
        "<th>Opportunities</th><th>Threats</th></tr></thead><tbody>" +
        "".join(e[2] for e in swot_entries) + "</tbody></table>")

    chain_html = DRIVER_CHAIN_INFORFA

    exec_html = f"""
<div class=exec>
<h1>Executive summary <a class=perma href="#summary" title="Link to the Executive summary tab" aria-label="Permalink to the Executive summary tab">#</a></h1>
<p class=lede>This report mines {n_projects} AI software repositories for how they support non-CUDA
hardware. The summary below is generated from <code>findings.db</code> and the kernel catalog in
<code>docs/kernels.md</code>: it explains how each backend is wired, what it takes to add one,
which kernel families are covered, and where each vendor is strong or exposed.</p>
<div class=statgrid>{stat_html}</div>

<div class="doc">
{chain_html}
</div>
<h2>Dependency and coverage infographic</h2>
<p>The combined infographic shows (a) the project lineage tree — shared forks and embedded kernel
libraries such as SYCL TLA's CUTLASS lineage — and (b) the project × backend coverage heatmap,
one row per cloned project, one column per backend label, with cell intensity equal to the number
of findings. It is embedded here so the executive summary is self-contained; the Infographics tab
keeps the full-size selectable PNG, lineage SVG and coverage table.</p>
<div class=imgbox><img src="data:image/png;base64,{png}" alt="Project dependency tree and backend coverage heatmap"></div>

<h2>Quick start guide: how hardware backends are supported</h2>
<p>Each row names the abstraction the surveyed projects use, the dispatch path from framework to
device, and the knobs that enable it. Flags are the ones used by the cloned trees (llama.cpp
<code>GGML_*</code>, PyTorch <code>USE_*</code>, vLLM platform selection, vendor SDKs).</p>
{quickstart}

<h2>Steps needed to add a backend</h2>
<p>The checklist is ordered by dependency: capability queries first, kernels and memory next,
registration and tests last. It mirrors the layers visible in <code>docs/callgraph.md</code>.</p>
{steps_html}

<h2>Kernel-family × backend master table</h2>
<p>Copied from the top of <code>docs/kernels.md</code> (the same table that heads the Kernels tab).
Every cell names a verified representative kernel or file; <code>—</code> means no dedicated
kernel was found in the cloned trees.</p>
{master_html}

<h2>Vendor SWOT analysis</h2>
<p>Strengths and weaknesses count catalogued kernel families; findings, bug/hang and perf counts
come from <code>findings.db</code>. Opportunities follow the gap-filling options in README step 11
(substitution or AI-assisted authoring from a reference kernel). Rows are ranked most capable
first: kernel-family coverage, then findings and project breadth.</p>
{swot_html}
<div class="takeaways"><strong>Takeaways — Executive summary</strong><ul><li>Non-CUDA coverage is broad but uneven: catalog presence does not imply production maturity.</li><li>Depth varies by backend family; check the master table cell-by-cell before committing.</li><li>Vendor SWOT balances capability against exposure; read both halves before choosing.</li></ul></div>
</div>
"""
    exec_html = re.sub(r"<table\b.*?</table>", lambda m: '<div class="tablewrap">' + m.group(0) + "</div>", exec_html, flags=re.S)
    return exec_html


FIG_TOKEN_RE = re.compile(
    r"<h[1-3]\b[^>]*>.*?</h[1-3]>"
    r"|<figure\b.*?</figure>"
    r"|<div class=imgbox id=vsvg[^>]*>.*?</div>"
    r"|<span class=\"figcap\"><b>Figure SECTION:</b>.*?</span>"
    r"|<img\b[^>]*>", re.S)


def number_figures(doc):
    """Number every figure by the section it appears in: 'Figure <section>.<n>:'.

    Walks headings and figure tokens in document order (REPORTING.md: section-based
    numbering, never document-global). A heading's section comes from its numeric
    prefix ('9.4 ...') or data-sec attribute; otherwise from heading ordinals
    (h1.h2.h3 path). Counters are per-section. Existing <figure> elements get the
    number prefixed to their <figcaption>; bare <img> tags, the inline lineage-SVG
    block, and the swimlane's Figure SECTION placeholder get a numbered caption.
    Pre-numbered figures keep their text but still consume a number in-section.
    """
    counters = {}
    state = {"section": "0", "h1": 0, "h2": 0, "h3": 0}

    def heading_section(block):
        m = re.match(r"<h([1-3])([^>]*)>(.*?)</h[1-3]>", block, re.S)
        level, attrs, inner = int(m.group(1)), m.group(2), m.group(3)
        ds = re.search(r'data-sec="([^"]+)"', attrs)
        if ds:
            if level <= 2:
                state["h3"] = 0
            return ds.group(1)
        text = html.unescape(re.sub(r"<[^>]+>", " ", inner))
        text = re.sub(r"\s+", " ", text).strip()
        num = re.match(r"(\d+(?:\.\d+)*)\.?(?:\s+|$)", text)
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
        if state["h2"]:
            base = f"{state['h1']}.{state['h2']}" if state["h1"] else str(state["h2"])
            return f"{base}.{state['h3']}"
        return f"{state['h1']}.{state['h3']}"

    def repl(m):
        block = m.group(0)
        if block.startswith("<h"):
            state["section"] = heading_section(block)
            return block
        sec = state["section"]
        counters[sec] = counters.get(sec, 0) + 1
        label = f"<b>Figure {sec}.{counters[sec]}:</b>"
        if "Figure SECTION:" in block:
            return block.replace("<b>Figure SECTION:</b>", label, 1)
        if block.startswith("<figure"):
            if "<b>Figure " in block:
                return block
            if "<figcaption>" in block:
                return block.replace("<figcaption>", f"<figcaption>{label} ", 1)
            alt = re.search(r'alt="([^"]*)"', block)
            cap = html.escape(html.unescape(alt.group(1))) if alt else "figure"
            return block.replace("</figure>",
                                 f"<figcaption>{label} {cap}</figcaption></figure>", 1)
        if block.startswith("<div"):
            return block + f'<span class="figcap">{label} Project lineage tree (SVG)</span>'
        alt = re.search(r'alt="([^"]*)"', block)
        cap = html.escape(html.unescape(alt.group(1))) if alt else "image"
        return block + f'<span class="figcap">{label} {cap}</span>'

    return FIG_TOKEN_RE.sub(repl, doc)


def rebase_relative_links(text, from_dir):
    """Rewrite relative href/src in a standalone mirror so links resolve from its own folder.

    Rendered Markdown links are authored relative to the hwaccel/ tree (BASE), docs/, or the
    source file's folder depending on the document; mirrors live at varying depths. Each
    relative URL is resolved against [from_dir, BASE/docs, BASE, repo root] and rewritten to
    the first existing target as a path relative to from_dir. Unresolvable/external/anchor
    URLs are left untouched.
    """
    bases = [from_dir, os.path.join(BASE, "docs"), BASE, os.path.dirname(BASE)]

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

    return re.sub(r'(href|src)=("([^"]*)"|\'([^\']*)\')', repl, text)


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
    cov_html = '<div class="tablewrap">' + cov_html + "</div>"

    docs = [("kernels", "Kernel catalog", "docs/kernels.md"),
            ("collectives", "Collectives", "docs/collectives.md"),
            ("drivers", "Drivers", "docs/drivers.md"),
            ("dispatch", "Dispatch path", "docs/dispatch.md"),
            ("authors", "Authors", "docs/authors.md"),
            ("dependencies", "Dependencies", "docs/dependencies.md"),
            ("callgraph", "Call graph", "docs/callgraph.md"),
            ("network-isolation", "Network isolation (CPU+DPU)", "docs/network-isolation.md"),
            ("container-agent-path", "Containerized agent path (CPU→NIC→GPU)", "docs/container-agent-path.md"),
            ("hygon-xpu", "Hygon XPU (CPUs, DCUs, HSL)", "docs/hygon-xpu.md"),
            ("dpu-ipu-nic-containers", "BlueField vs IPU vs AMD NICs (agentic containers)", "docs/dpu-ipu-nic-containers.md"),
            ("containerization-open-problems", "Agentic containerization open problems", "docs/containerization-open-problems.md"),
            ("hw-dependent-bugs", "Hardware-dependent bugs & agent discovery", "docs/hw-dependent-bugs-agent-discovery.md"),
            ("training-collapse", "Training collapse: hardware causes", "docs/training-collapse-hardware-causes.md"),
            ("snippets", "Snippets", "docs/snippets.md")]
    tab_ids = {"summary", "findings", "infographic", "kernels", "collectives", "drivers",
               "dispatch", "authors", "dependencies", "callgraph", "network-isolation",
               "container-agent-path", "hygon-xpu", "dpu-ipu-nic-containers",
               "containerization-open-problems", "hw-dependent-bugs", "training-collapse",
               "snippets"}
    heading_ids = set(tab_ids)
    panels = []
    for key, label, path in docs:
        p = os.path.join(BASE, path)
        if os.path.exists(p):
            content = md_to_html(open(p, errors="replace").read(), reserved=heading_ids)
            if key == "dispatch":
                content = DISPATCH_SWIMLANE + content
            _tk = {
                "kernels": ("Kernel catalog", ["Coverage is uneven: most families have a representative kernel on CUDA first, with non-CUDA backends trailing.","A missing cell means no DB-labelled kernel was found in the cloned trees, not that support is impossible.","Use the catalog to find porting starting points, then verify against the source repos."]),
                "collectives": ("Collectives", ["Collective choice follows the parallelism strategy: data parallel, tensor parallel, expert parallel each pay different operations.","Latency-bound decode collectives and bandwidth-bound prefill collectives need different protocols.","DeepEP-style all-to-all dispatch/combine is the MoE-specialized path."]),
                "drivers": ("Drivers", ["Driver and runtime layers decide which kernels are actually reachable from frameworks.","Backend gaps are usually dispatch and driver gaps before they are kernel gaps.","Verify driver claims against the cloned trees, not vendor pages alone."]),
                "dispatch": ("Dispatch path", ["Dispatch traverses framework, library, runtime, and driver layers; each layer can drop or reroute a kernel.","The swimlane is the fastest way to see where a backend falls out of the path.","Profile the dispatch path before blaming kernel performance."]),
                "authors": ("Authors", ["Authorship and maintenance activity signal which backends are actively sustained.","Single-maintainer backends carry bus-factor risk for production use.","Treat author counts as maintenance evidence, not quality scores."]),
                "dependencies": ("Dependencies", ["Dependency chains explain why some backends inherit support and others stall.","A backend is only as portable as its least-portable dependency.","Check version pins before assuming a kernel transfers between stacks."]),
                "callgraph": ("Call graph", ["Call graphs show how frameworks reach kernels through libraries and runtimes.","Hot paths cluster around a few dispatch hubs; optimize those first.","Missing edges usually mark abstraction boundaries worth inspecting."]),
                "snippets": ("Snippets", ["Snippets are abridged evidence, not drop-in code; provenance is recorded per snippet.","PTX and inline-asm examples need the surrounding memory-model context to be safe.","Prefer the cited source trees for anything load-bearing."]),
            }.get(key)
            if _tk:
                _lis = "".join(f"<li>{b}</li>" for b in _tk[1])
                content += f'<div class="takeaways"><strong>Takeaways — {_tk[0]}</strong><ul>{_lis}</ul></div>'
            panels.append((key, label, content))
    inf_src_path = os.path.join(BASE, "docs/infographic.md")
    inf_src = (md_to_html(open(inf_src_path, errors="replace").read(), reserved=heading_ids)
               if os.path.exists(inf_src_path) else "")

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
                    html.escape(r["backend"]), inline(r["message"]),
                    html.escape(r["file"]), html.escape(r["commit"][:12]),
                    html.escape(r["author"]), r["date"], inline(r["notes"])))
    projects = sorted({r["project"] for r in rows})
    back_used = sorted({r["backend"] for r in rows})
    authors = sorted({r["author"] for r in rows})

    # --- data for the executive summary (all parsed/derived, not hand-copied) ---
    kernels_text = open(os.path.join(DOCS, "kernels.md"), errors="replace").read()
    master_header, master_rows = parse_md_table(
        kernels_text, "## Master comparison — kernel families × backends", "## Backend index")
    section_a_header, section_a_rows = parse_md_table(
        kernels_text, "### A. llama.cpp op coverage per backend", "### B. Flash attention")
    _, gap_rows = parse_md_table(
        kernels_text, "### Gap summary by backend", "### How gaps can be filled")
    gap_notes = {}
    for r in gap_rows:
        label = re.sub(r"\*|\(.*?\)", "", r[0]).strip().lower()
        gap_notes[re.sub(r"\s+", " ", label)] = r[1]
    exec_html = build_exec_summary(rows, master_header, master_rows, section_a_header,
                                   section_a_rows, gap_notes, len(projects), len(back_used),
                                   len(authors), png)

    tpl = r"""<!doctype html>
<html lang=en><head><meta charset=utf-8>
<meta name=viewport content="width=device-width,initial-scale=1">
<title>Non-CUDA Hardware Optimization — Interactive Findings</title>
<style>
:root{__ROOTVARS__}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--fg);font:14px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",DejaVu Sans,Arial,sans-serif}
header{background:linear-gradient(120deg,var(--brand1),var(--brand2));color:var(--headink);padding:18px 24px}
header h1{margin:0;font-size:24px}header p{margin:4px 0 0;opacity:.9}
nav{display:flex;gap:6px;flex-wrap:wrap;padding:10px 24px;background:var(--panel2);border-bottom:1px solid var(--line)}
#findbar{padding:10px 24px 0;position:relative}
#find{max-width:680px;position:relative}
#sectionq{width:100%;padding:9px 12px;border:1px solid var(--line);border-radius:8px;background:var(--panel);color:var(--fg);font-size:14px}
#sectionq:focus{outline:2px solid var(--focusring);outline-offset:1px}
#sectionhits{position:absolute;left:0;right:0;top:calc(100% + 5px);z-index:50;margin:0;padding:5px;list-style:none;background:var(--panel);border:1px solid var(--line);border-radius:8px;box-shadow:0 10px 28px rgba(15,23,42,.18);max-height:360px;overflow:auto}
#sectionhits[hidden]{display:none}
#sectionhits button{display:flex;width:100%;gap:14px;align-items:baseline;justify-content:space-between;border:0;background:none;padding:7px 10px;border-radius:6px;text-align:left}
#sectionhits button:hover,#sectionhits button.on{background:var(--hitbg)}
#sectionhits .tab{flex:0 0 auto;color:var(--mut);font-size:11px;text-transform:uppercase;letter-spacing:.04em}
#sectionhits .none{padding:9px 10px;color:var(--mut);font-size:13px}
button{font:inherit;cursor:pointer;border:1px solid var(--btnline);background:var(--panel);color:var(--fg);padding:6px 12px;border-radius:6px}
button.on{background:var(--blue);border-color:var(--blue);color:var(--onaccent)}
main{padding:14px 24px 40px}.panel{display:none}.panel.on{display:block}
.controls{display:flex;gap:10px;flex-wrap:wrap;align-items:center;margin:8px 0 12px}
input,select{font:inherit;padding:6px 9px;border:1px solid var(--line);border-radius:6px;background:var(--panel);color:var(--fg)}
input#q{min-width:280px}
table{border-collapse:collapse;width:100%;background:var(--panel);font-size:13px}
th,td{border:1px solid var(--line);padding:5px 8px;text-align:left;vertical-align:top}
thead th{background:var(--thead);position:sticky;top:0;cursor:pointer;user-select:none;white-space:nowrap}
thead th:hover{background:var(--theadhover)}thead th::after{content:" ⇅";opacity:.45;font-size:10px}
tbody tr:nth-child(even){background:var(--zebra)}
tbody tr:hover{background:var(--rowhover);outline:1px solid var(--rowhoverline)}
td.notes{max-width:420px;color:var(--ink2)}td.file{font-family:ui-monospace,monospace;font-size:12px;color:var(--ink2)}
td.hash{font-family:ui-monospace,monospace;font-size:12px;color:var(--link)}td.num{color:var(--mut)}
.backend{font-weight:700}.backend[data-b]::before{content:attr(data-b);font-size:11px}
#tip{position:fixed;z-index:99;max-width:520px;background:var(--tipbg);color:var(--tipink);padding:9px 12px;border-radius:7px;
     font-size:12.5px;box-shadow:0 6px 20px #0004;pointer-events:none;display:none}
#count{color:var(--mut);margin-left:auto}
.imgbox{margin:10px 0;border:1px solid var(--line);background:var(--panel);padding:10px;border-radius:8px}
figure{margin:18px 0;text-align:center}figcaption{font-size:12px;color:var(--mut);margin-top:6px}
.figcap{display:block;text-align:center;font-size:12px;color:var(--mut);margin-top:6px}
.imgbox img{max-width:100%;height:auto;display:block;margin:auto}
.panel>h1{color:var(--blue);margin:4px 0 12px;scroll-margin-top:12px}
.perma{color:var(--mut);text-decoration:none;font-weight:400;margin-left:6px;opacity:.6}
.perma:hover,.perma:focus{color:var(--blue);opacity:1}
.doc{max-width:1200px;background:var(--panel);padding:18px 24px;border:1px solid var(--line);border-radius:8px}
.backlink{margin:0 0 12px}.backlink a{font-weight:600}
.doc h1,.doc h2,.doc h3{color:var(--blue)}.doc table{width:auto;margin:10px 0}
.doc code{background:var(--codebg);padding:1px 4px;border-radius:3px}
.doc code,.doc a{overflow-wrap:anywhere}
.doc pre code{overflow-wrap:normal}
.doc pre{background:var(--prebg);color:var(--fg);padding:12px;border:1px solid var(--line);border-radius:6px;overflow:auto;line-height:1.5}
.doc pre code{background:none;padding:0;border-radius:0;color:inherit}
.doc pre .tok-kw{color:var(--tok-kw);font-weight:600}.doc pre .tok-str{color:var(--tok-str)}
.doc pre .tok-com{color:var(--tok-com);font-style:italic}.doc pre .tok-num{color:var(--tok-num)}
.doc pre .tok-bi{color:var(--tok-purple)}.doc pre .tok-fn{color:var(--tok-purple)}.doc pre .tok-op{color:var(--tok-kw)}
.doc pre .tok-type{color:var(--tok-type)}.doc pre .tok-pre{color:var(--tok-purple);font-weight:600}
.doc pre .tok-reg{color:var(--tok-type)}
.doc img,.doc svg,.panel img,.panel svg{max-width:100%;height:auto}
.tablewrap{overflow-x:auto;max-width:100%;margin:10px 0}
.tablewrap>table{margin:0}
.doc{overflow-wrap:anywhere}
.doc pre{overflow-wrap:normal}
.doc figure{max-width:100%}
#dispatch .doc{max-width:1720px}
.doc figure{margin:18px 0;text-align:center}.doc figure img{max-width:100%;height:auto;border:1px solid var(--line);border-radius:8px;background:var(--panel)}.doc figcaption{font-size:12px;color:var(--mut);margin-top:6px}
#ai-notice{pointer-events:none;position:fixed;right:16px;bottom:16px;z-index:60;max-width:320px;padding:9px 12px;border:1px solid var(--aif-line);border-left:5px solid var(--aif-line2);border-radius:8px;background:var(--aif-bg);color:var(--aif-ink);box-shadow:0 8px 24px rgba(15,23,42,.2);font-size:12px;line-height:1.4}
.doc .chainbox{border:1px solid var(--line);border-radius:8px;background:var(--panel);padding:18px 24px;margin:14px 0}
.doc .chainbox h2{color:var(--blue);margin:0 0 6px}.doc .chain-sub{color:var(--mut);font-size:13px;margin:0 0 12px}
.doc .chain-flow{display:flex;flex-direction:column;align-items:stretch}
.doc .chain-node{width:100%;min-width:0;background:var(--prebg);border:1px solid var(--line);border-radius:8px;padding:12px;margin:8px 0}
.doc .chain-flow .chain-node:last-child{margin-bottom:0}
.doc .chain-link{width:2px;height:16px;background:var(--line);margin:0 auto}
.doc .chain-name{color:var(--blue);font-weight:700;margin-bottom:4px}.doc .chain-tag{color:var(--blue);font-size:12px;margin-bottom:6px;font-weight:600}.doc .chain-det{color:var(--mut);font-size:12px;line-height:1.5}.doc .chain-tag a,.doc .chain-det a,.doc .chain-legend a{color:var(--blue)}
.doc .chain-link{width:2px;background:var(--line);min-height:18px}
.doc .chain-legend{color:var(--mut);font-size:12px;margin-top:10px}
#ai-notice b{color:var(--aif-b)}
table.cov{font-size:11px}table.cov th.vert{writing-mode:vertical-rl;height:90px;max-width:28px;padding:3px}
table.cov td{text-align:center}table.cov td.c-cuda{background:var(--cov-cuda)}table.cov td.c-non{background:var(--cov-non)}
table.cov td.c-cpu{background:var(--cov-cpu)}table.cov td.tot{background:var(--cov-tot);font-weight:700}
#svgbox svg{max-width:100%;height:auto}
.exec{max-width:1400px}.exec h1{margin:4px 0 6px;color:var(--blue)}.exec h2{color:var(--blue);margin-top:26px}
.lede{max-width:1100px;color:var(--soft);font-size:15px}
.statgrid{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:10px;margin:14px 0}
.stat{background:var(--panel);border:1px solid var(--line);border-left:4px solid var(--green);border-radius:8px;padding:10px 12px}
.stat b{display:block;font-size:24px;line-height:1.2;color:var(--blue)}
.stat span{color:var(--mut);font-size:12px}
#quickstart td,#swot td{font-size:12.5px}
#quickstart td.vn{font-weight:700;white-space:nowrap}
#swot td.vn{font-weight:700;white-space:normal}
.ev{font-weight:400;color:var(--mut);font-size:11px}
ol.steps{background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:12px 14px 12px 34px;max-width:1200px}
ol.steps li{margin:7px 0}
.tblwrap{overflow:auto;max-height:72vh;border:1px solid var(--line);border-radius:8px}
#mastertbl{font-size:12px;min-width:2200px}
#mastertbl thead th{position:sticky;top:0;z-index:2}
.doc .tblwrap>table{min-width:1400px}
.hint{color:var(--mut);font-size:12px}
ul.swot{margin:0;padding-left:16px}ul.swot li{margin:2px 0}
#swot{table-layout:fixed;min-width:1000px}#swot th:nth-child(1){width:150px}
footer{padding:16px 24px;color:var(--mut);font-size:12px;border-top:1px solid var(--line)}
</style></head><body>
<p class="backlink"><a href="../index.html">← Repository index</a></p>
<header><h1>Non-CUDA Hardware Optimization — Interactive Findings</h1>
<p>__N__ findings · __P__ projects · __B__ backends · __A__ commit authors — generated from findings.db, cross-checked against all docs/software/*.md, and combined with the supporting docs. Fully self-contained: no external JS, CSS, fonts or images.</p><p><strong>Foundation:</strong> new to GPU/kernel basics? Start with the <a href="../academy/index.html">Academy</a> (Ch. 2 GPUs, Ch. 3 numbers, Ch. 6 kernels, plus the Kernel Academy track).</p></header>
<nav id=tabs>
  <button class=on data-tab=summary>Executive summary</button>
  <button data-tab=findings>Findings table</button>
  <button data-tab=infographic>Infographics</button>
  <button data-tab=kernels>Kernels</button>
  <button data-tab=collectives>Collectives</button>
  <button data-tab=drivers>Drivers</button>
  <button data-tab=dispatch>Dispatch path</button>
  <button data-tab=authors>Authors</button>
  <button data-tab=dependencies>Dependencies</button><button data-tab=callgraph>Call graph</button>
  <button data-tab=snippets>Snippets</button>
</nav>
<div id=findbar><div id=find>
  <input id=sectionq type=search placeholder="Search all sections (e.g. softmax, SWOT, Metal)" aria-label="Search all sections" aria-controls=sectionhits autocomplete=off>
  <ul id=sectionhits role=listbox aria-label="Matching sections" hidden></ul>
</div></div>
<main>
<section class="panel on" id=summary>__EXEC__</section>
<section class=panel id=findings>
  <h1 id=findings-heading>Findings table <a class=perma href="#findings" title="Link to the Findings table tab" aria-label="Permalink to the Findings table tab">#</a></h1>
  <div class=controls>
    <input id=q placeholder="Search message, notes, file, author, hash…">
    <select id=fp><option value="">All projects</option>__POPTS__</select>
    <select id=fb><option value="">All backends</option>__BOPTS__</select>
    <select id=fa><option value="">All authors</option>__AOPTS__</select>
    <button id=reset>Reset</button><span id=count></span>
  </div>
  <div class=tablewrap><table id=grid><thead><tr>
    <th data-k="0">#</th><th data-k="1">Project</th><th data-k="2">Backend</th>
    <th data-k="3">Commit message</th><th data-k="4">File</th><th data-k="5">Commit</th>
    <th data-k="6">Author</th><th data-k="7">Date</th><th data-k="8">Notes</th>
  </tr></thead><tbody>__ROWS__</tbody></table></div>
<div class="takeaways"><strong>Takeaways — Findings table</strong><ul><li>Filter by project, backend, or author before drawing conclusions; raw counts mix activity with importance.</li><li>Commit messages are claims; check the linked file and hash before citing a finding.</li><li>Absence of rows for a backend usually means no DB-labelled activity, not zero work.</li></ul></div>
</section>
<section class=panel id=infographic>
  <h1 id=infographic-heading>Infographics <a class=perma href="#infographic" title="Link to the Infographics tab" aria-label="Permalink to the Infographics tab">#</a></h1>
  <h2>All infographics in this report</h2>
  <p>Every infographic in this report and where it lives. The four dependency/coverage views are shown below with the buttons; the rest open in their home tab.</p>
  <div class=tablewrap><table class=infolist><thead><tr><th>Infographic</th><th>Home tab</th><th>What it shows</th><th>View</th></tr></thead><tbody>
  <tr><td>Combined dependency + coverage PNG</td><td>Infographics / Executive summary</td><td>Project lineage tree plus project × backend coverage heatmap</td><td><button class=iv data-view=png>Show here</button></td></tr>
  <tr><td>Project lineage tree (SVG)</td><td>Infographics</td><td>Fork / lineage graph of the cloned projects</td><td><button class=iv data-view=svg>Show here</button></td></tr>
  <tr><td>Project × backend coverage table</td><td>Infographics / Executive summary</td><td>Coverage counts per project and backend label</td><td><button class=iv data-view=table>Show here</button></td></tr>
  <tr><td>Dependency infographic source (Mermaid)</td><td>Infographics</td><td>Source document for the lineage / coverage infographic</td><td><button class=iv data-view=src>Show here</button></td></tr>
  <tr><td>Framework → library → driver → hardware chain</td><td>Executive summary</td><td>Layer chain from frameworks through libraries and the Linux compute driver to accelerator hardware</td><td><a href="#driverchain">Open</a></td></tr>
  <tr><td>Dispatch swimlane</td><td>Dispatch path</td><td>One operator dispatch per layer, operation × backend toggles — including All-reduce × NCCL/RCCL cross-machine trace (§9)</td><td><a href="#dsw">Open</a></td></tr>
  __ACADLIST__
  </tbody></table></div>
  <div class=controls>
    <button class=iv on data-view=png>Combined PNG</button>
    <button class=iv data-view=svg>Lineage (SVG)</button>
    <button class=iv data-view=table>Coverage table</button>
    <button class=iv data-view=src>Source doc</button>
  </div>
  <div class=imgbox id=vpng><img src="data:image/png;base64,__PNG__" alt="Project dependency infographic"></div>
  <div class=imgbox id=vsvg style="display:none" >__SVG__</div>
  <div class=imgbox id=vtable style="display:none">__COV__</div>
  <div class=imgbox id=vsrc style="display:none"><div class=doc>__INFSRC__</div></div>
  <div class="takeaways"><strong>Takeaways — Infographics</strong><ul><li>Coverage counts summarize catalogued kernels, not production usage or performance.</li><li>Lineage shows inheritance between projects; shared code is not independent evidence.</li><li>Use the infographics tab views to inspect the PNG, SVG, and table forms of the same data.</li></ul></div>
</section>
__PANELS__
</main>
<div id=tip></div>
<div id=ai-notice role=note><b>⚠ AI-generated — may have errors.</b> Verify formulas, code and hardware claims before use.</div>
<footer>Generated by <code>make_findings_html.py</code> from <code>findings.db</code> and the Markdown documents in <code>docs/</code>. Hover any findings row for full details; click a column header to sort; use the controls to filter. Relative links in the document panels are resolved against <code>docs/</code> and rewritten for this report's location.</footer>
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
  $$('.chain-node').forEach(function(n){
    n.addEventListener('mouseenter',function(e){tip.textContent=n.getAttribute('data-chain')+': '+n.querySelector('.chain-det').textContent;tip.style.display='block';move(e);});
    n.addEventListener('mousemove',move);
    n.addEventListener('mouseleave',function(){tip.style.display='none'});
  });
 function move(e){var x=Math.min(e.clientX+14,innerWidth-540),y=Math.min(e.clientY+16,innerHeight-110);
   tip.style.left=Math.max(4,x)+'px';tip.style.top=Math.max(4,y)+'px'}
 function activate(key,sync){
   var panel=document.getElementById(key);
   var btn=$$('#tabs button').filter(function(b){return b.dataset.tab===key})[0];
   if(!panel||!btn) return false;
   $$('#tabs button').forEach(function(b){b.classList.toggle('on',b===btn)});
   $$('main .panel').forEach(function(p){p.classList.toggle('on',p===panel)});
   if(sync&&('#'+key)!==location.hash){
     try{history.replaceState(null,'','#'+key)}catch(e){location.hash=key}
   }
   return true;
 }
 $$('#tabs button').forEach(function(btn){
   btn.addEventListener('click',function(){activate(btn.dataset.tab,true)});
 });
 function reveal(key){
   if(activate(key,false)) return true;
   var el=document.getElementById(key);
   if(!el) return false;
   var panel=el.closest?el.closest('.panel'):null;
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
     var p=h.closest?h.closest('.panel'):null;
     return {id:h.id,text:h.textContent.replace(/\s*#\s*$/,'').trim(),
             tab:p?p.id:'',lvl:+h.tagName.charAt(1)};
   }).filter(function(x){return x&&x.text;});
 }
 function findSections(term){
   var terms=term.toLowerCase().split(/\s+/).filter(Boolean);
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
     d.textContent=sq.value.trim()?'No matching sections':'Type to search all tabs';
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

 $$('.iv').forEach(function(btn){
   btn.addEventListener('click',function(){
     $$('.iv').forEach(function(b){b.classList.remove('on')});btn.classList.add('on');
     ['png','svg','table','src'].forEach(function(v){$('#v'+v).style.display=(v===btn.dataset.view?'':'none')});
   });
 });
 var mt=$('#mtf'), mtb=$$('#mastertbl tbody tr');
 if(mt){
   mt.addEventListener('input',function(){
     var t=(mt.value||'').toLowerCase();
     mtb.forEach(function(tr){tr.style.display=tr.textContent.toLowerCase().indexOf(t)>=0?'':'none'});
   });
   $$('#mastertbl thead th').forEach(function(th,idx){
     th.addEventListener('click',function(){
       var asc=th.dataset.asc!=='1'; th.dataset.asc=asc?'1':'0';
       var tbody=$('#mastertbl tbody');
       mtb.slice().sort(function(a,b){
         var x=a.cells[idx].textContent.trim(), y=b.cells[idx].textContent.trim();
         return x.localeCompare(y,undefined,{numeric:true})*(asc?1:-1);
       }).forEach(function(tr){tbody.appendChild(tr)});
     });
   });
 }
 filters();
})();
</script></body></html>
"""
    opts = lambda vals: "".join(f'<option value="{html.escape(v)}">{html.escape(v)}</option>' for v in vals)

    # Write HTML mirror copies of each Markdown report, rendered with the same style as index.html.
    # The Markdown files remain the source of truth; the mirrors are styled HTML copies for linking.
    # Reader theme variables (shared reader_controls): light values are this page's
    # committed palette verbatim; __ROOTVARS__ fills the :root rule. The switcher is
    # injected into the index page (theme + layout) and into every mirror (theme only;
    # mirrors are single scrolling documents with no tab/sidebar structure to switch).
    _light = rc.hw_light()
    tpl = tpl.replace("__ROOTVARS__", rc._v(_light))
    style_block = re.search(r"<style>(.*?)</style>", tpl, re.S).group(1)
    md_paths = sorted(
        glob.glob(os.path.join(DOCS, "*.md")) + glob.glob(os.path.join(DOCS, "software", "*.md")))
    written_mirrors = []
    for mp in md_paths:
        base = os.path.basename(mp)
        if base.startswith("."):
            continue
        html_text = number_figures(md_to_html(open(mp, errors="replace").read()))
        html_text = rebase_relative_links(html_text, os.path.dirname(mp))
        # Liquid-safety for mirrors too (same rule as the index postprocess):
        # entity-encode opening-brace sequences from code/diagram content.
        html_text = html_text.replace("{%", "&#123;%").replace("{{", "&#123;{")
        mirror = os.path.join(os.path.dirname(mp), base[:-3] + ".html")
        doc_html = (
            "<!doctype html>\n<html lang=en><head><meta charset=utf-8>\n"
            '<meta name=viewport content="width=device-width,initial-scale=1">\n'
            f"<title>Non-CUDA Hardware Optimization — {base[:-3]}</title>\n<style>\n"
            f"{style_block}\n</style>\n</head>\n<body>\n<div class=\"doc\">\n"
            f'<p class="backlink"><a href="{os.path.relpath(os.path.join(BASE, "index.html"), os.path.dirname(mp))}">\u2190 Back to main report</a></p>\n'
            f"{html_text}\n</div>\n</body>\n</html>\n"
        )
        # Reader theme switcher (theme only: mirrors are single scrolling docs).
        doc_html = rc.inject(doc_html, "hw", _light, rc.hw_dark(),
                             default_layout=None)
        with open(mirror, "w", encoding="utf-8") as f:
            f.write(doc_html)
        written_mirrors.append(os.path.basename(mirror))

    page = (tpl.replace("__N__", str(len(rows))).replace("__P__", str(len(projects)))
            .replace("__B__", str(len(back_used))).replace("__A__", str(len(authors)))
            .replace("__POPTS__", opts(projects)).replace("__BOPTS__", opts(back_used))
            .replace("__AOPTS__", opts(authors)).replace("__ROWS__", "\n".join(trs))
            .replace("__PNG__", png).replace("__SVG__", svg).replace("__COV__", cov_html)
            .replace("__INFSRC__", inf_src)
            .replace("__EXEC__", exec_html)
            .replace("__PANELS__", "\n".join(
                f'<section class="panel" id="{k}"><div class="doc">{content}</div></section>'
                for k, label, content in panels)))
    page = add_heading_permalinks(page)
    page = number_figures(page)
    _acad = re.search(r'id="academy"(.*?)<section', page, re.S)
    _rows = []
    if _acad:
        for _hid, _htxt in re.findall(r'<h2 id="([^"]+)"[^>]*>(.*?)</h2>', _acad.group(1), re.S):
            _t = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", _htxt))).strip()
            _t = re.sub(r"\s*#\s*$", "", _t)
            if re.match(r"\d+\.", _t):
                _rows.append(f'<tr><td>Concept diagram — {html.escape(_t)}</td><td>Academy</td><td>Kernel-family concept diagram</td><td><a href="#{html.escape(_hid)}">Open</a></td></tr>')
    page = page.replace("__ACADLIST__", "\n".join(_rows))
    # Liquid-safety: PTX operands ({%0,...}) and mermaid labels ({{...}}) in
    # embedded code/diagrams must not survive as literal Liquid sequences in the
    # emitted HTML (the .md sources are {% raw %}-wrapped; the HTML is not).
    # Entity-encode the opening brace; browsers/mermaid decode it identically.
    page = page.replace("{%", "&#123;%").replace("{{", "&#123;{")
    # Reader theme + layout switcher (shared reader_controls): default layout is
    # this page's committed layout (horizontal tabs); sidebar mode re-renders the
    # tab list as a vertical sidebar column. Light/Dark/Auto persists via ra-theme.
    page = rc.inject(page, "hw", _light, rc.hw_dark(),
                     default_layout="sidebar",
                     layout_css=rc.layout_tabs_to_sidebar())
    page = rc.linkify(page)  # bare URLs in text -> anchors (user report 2026-12-22)
    open(OUT, "w").write(page)
    print(f"wrote {OUT}: {len(page)//1024} KB, {len(rows)} findings rows, {len(panels)} doc panels, "
          f"{md_count} sections across per-project md files, executive summary "
          f"({len(master_rows)} kernel families x {len(master_header)-1} backends, "
          f"{len(VENDORS)} vendor SWOT blocks)")


if __name__ == "__main__":
    main()
