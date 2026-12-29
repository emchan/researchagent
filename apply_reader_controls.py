#!/usr/bin/env python3
"""Inject the shared reader theme/layout controls into hand-maintained pages.

The llm, aihw, applications and tensorverify report pages have no generator
(they are hand-maintained sources; see PROGRESS.md). This script applies the
IDENTICAL control set produced by reader_controls.inject() to those pages,
in place and idempotently, so the shared ra-theme/ra-layout behaviour is
consistent repo-wide. It also bulk-converts + injects the tensorverify
notes/ and references/ full-text mirrors (template chrome only; inline
content colours of cited sources stay content constants).

Light values are parsed from each page's own :root block (verbatim current
palette); dark values come from reader_controls.DARK_* families. For the
tensorverify main pages, committed hardcoded literals outside :root are first
converted to var() references whose LIGHT values equal those literals exactly
(TV_MAIN_XFORMS), so the default render is unchanged.

Usage: python3 apply_reader_controls.py   (processes the known hand-maintained set)
"""
import glob
import os
import re
import sys

BASE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, BASE)
import reader_controls as rc  # noqa: E402

# page -> (family, dark palette, default layout or None, layout css, controls anchor)
PAGES = {
    "llm/index.html": ("llm", rc.DARK_LLM, "sidebar", rc.layout_llm(), "<header>"),
    "llm/llm-research-LLM-Trends-2026.html": ("llm", rc.DARK_LLM, "sidebar", rc.layout_llm(), "<header>"),
    "aihw/index.html": ("aihw", rc.DARK_AIHW, "sidebar", rc.layout_aihw(), None),
    "aihw/findings-qwen4-35b-a3b.html": ("aihw", rc.DARK_AIHW, "sidebar", rc.layout_aihw(), None),
    "applications/index.html": ("book", rc.DARK_BOOK, "sidebar", rc.layout_sidebar_to_tabs(), "<header"),
    "applications/applications-research-qwen4-35b-a3b-2026-12-08.html":
        ("book", rc.DARK_BOOK, "sidebar", rc.layout_sidebar_to_tabs(), "<header"),
    "tensorverify/index.html": ("tensorverify", rc.DARK_TV, "sidebar", rc.layout_tensorverify(), "<header"),
    "tensorverify/findings-qwen4-35B-A3B.html": ("tensorverify", rc.DARK_TV, "sidebar", rc.layout_tensorverify(), "<header"),
}

# --- tensorverify MAIN pages: declaration-level literal -> var() conversions ----
# Every light value of the target var equals the committed literal (TV_EXTRA_LIGHT
# + :root), so light/auto rendering is unchanged. Patterns are declaration-level
# so :root's own hex definitions (--accent:#1f3a5f etc.) are never touched.
TV_MAIN_XFORMS = [
    # inline severity cell colours (findings tables)
    ("color:#9a6a00", "color:var(--sev-med)"),
    ("color:#a01010", "color:var(--sev-high)"),
    ("color:#3f6f3f", "color:var(--sev-low)"),
    # scorecard classes + meter-bar fills
    ("color:#1a7f37", "color:var(--yes)"),
    ("solid #1a7f37", "solid var(--yes)"),
    ("color:#a40e4c", "color:var(--no)"),
    ("background:#a40e4c", "background:var(--no)"),
    ("color:#8a6d1f", "color:var(--partial)"),
    ("background:#8a6d1f", "background:var(--partial)"),
    # white-on-accent text + white card surfaces
    ("color:#fff;", "color:var(--th-ink);"),
    ("background:#fff;", "background:var(--surface);"),
    ("background:#fff}", "background:var(--surface)}"),
    # scope-block palettes (.cs-scope / .bt-scope) onto the shared vars
    ("color:#1f3a5f", "color:var(--accent)"),
    ("background:#1f3a5f", "background:var(--accent)"),
    ("solid #1f3a5f", "solid var(--accent)"),
    ("color:#1a1a1a", "color:var(--ink)"),
    ("color:#7a1f1f", "color:var(--accent2)"),
    ("solid #ddd", "solid var(--line-soft)"),
    ("background:#f6f7f9", "background:var(--panel)"),
    ("background:#fff8e6", "background:var(--warnbg)"),
    ("solid #e0c36a", "solid var(--warnline)"),
    ("color:#555", "color:var(--muted)"),
    ("background:#0b1020", "background:var(--code)"),
    ("color:#e6e6e6", "color:var(--codeink)"),
    ("color:#222", "color:var(--bt-ink)"),
    ("color:#444", "color:var(--bt-small)"),
    ("background:#fff3cd", "background:var(--bt-banner-bg)"),
    ("solid #e0c05c", "solid var(--bt-banner-line)"),
    ("color:#5c4a00", "color:var(--bt-banner-ink)"),
    ("background:#f7f8fa", "background:var(--bt-zebra)"),
    ("background:#f0f1f3", "background:var(--bt-code-bg)"),
    ("background:#f2f5f9", "background:var(--bt-note-bg)"),
    # main-block chrome literals
    ("background:#fdf9ec", "background:var(--notebg)"),
    ("background:#fbf6f6", "background:var(--thmbg)"),
    ("solid #bfe3c8", "solid var(--take-border)"),
    ("background:#f9fdf9", "background:var(--take-bg)"),
    ("background:#e9edf2", "background:var(--hover)"),
    ("background:#e8edf3", "background:var(--active-bg)"),
    ("background:#eef2f7", "background:var(--hover2)"),
    ("color:#dce4ee", "color:var(--on-accent-soft)"),
    ("background:#e3e7ec", "background:var(--meter-bg)"),
    ("solid #f0f0f0", "solid var(--sep-soft)"),
]

# --- tensorverify notes/references template chrome conversions ------------------
# Applied to the FIRST style block only (template chrome). Inline colours of
# cited full-text content stay content constants (source-faithful).
TVNOTES_XFORMS = [
    ("color:#1a1a1a", "color:var(--ink)"),
    ("background:#fff}", "background:var(--bg)}"),
    ("background:#fff;", "background:var(--bg);"),
    ("color:#1f3a5f", "color:var(--accent)"),
    ("background:#1f3a5f", "background:var(--accent)"),
    ("color:#7a1f1f", "color:var(--accent2)"),
    ("solid #ddd", "solid var(--line)"),
    ("background:#f6f7f9", "background:var(--panel)"),
    ("background:#fff8e6", "background:var(--warnbg)"),
    ("solid #e0c36a", "solid var(--warnline)"),
    ("color:#555", "color:var(--quoteink)"),
    ("background:#0b1020", "background:var(--code)"),
    ("color:#e6e6e6", "color:var(--codeink)"),
    ("color:#fff}", "color:var(--th-ink)}"),
    ("background:#f0f0f0", "background:var(--codebg)"),
    # references variant body rule has no background; add it so dark mode works
    ("color:var(--ink)}", "color:var(--ink);background:var(--bg)}"),
]

ROOTVAR_RE = re.compile(r":root\s*\{([^}]*)\}")

# --- aihw MAIN pages: declaration-level literal -> var() conversions -----------
# The aihw pages are hand-maintained; their effective committed palette is the
# "host style alignment (2026-12-13)" override block layered over the original
# block. Every conversion's light value (rc.AIHW_LIGHT) equals the effective
# committed literal, so the default render is unchanged. Theme-invariant
# constants stay literal in both themes (tag chips, #ai-disclaimer, #attribution
# brand gradient, white text on dark fills) — see reader_controls.AIHW_LIGHT.
AIHW_XFORMS = [
    # --- original block (spaced declarations) ---
    ("color: #1a1a1a; background: #f5f5f5;",
     "color: var(--ink); background: var(--bg);"),
    ("height: 100vh; background: #2c3e50; color: #ecf0f1;",
     "height: 100vh; background: var(--panel); color: var(--ink);"),
    ("border-bottom: 1px solid #34495e;", "border-bottom: 1px solid var(--line);"),
    ("padding: 8px 20px; color: #bdc3c7;",
     "padding: 8px 20px; color: var(--sideink);"),
    ("background: #34495e; color: #fff; border-left-color: #3498db;",
     "background: var(--panel2); color: #fff; border-left-color: var(--accent);"),
    ("z-index: 9998; background: #fff;", "z-index: 9998; background: var(--panel);"),
    ("border: 1px solid #ddd; border-radius: 4px;",
     "border: 1px solid var(--line3); border-radius: 4px;"),
    ("section { background: #fff;", "section { background: var(--panel);"),
    ("border-bottom: 3px solid #3498db;", "border-bottom: 3px solid var(--accent);"),
    ("transform: translateY(-50%); color: #3498db;",
     "transform: translateY(-50%); color: var(--accent);"),
    ("section h3 { font-size: 20px; margin: 25px 0 15px; color: #2c3e50; }",
     "section h3 { font-size: 20px; margin: 25px 0 15px; color: var(--accent); }"),
    ("th { background: #34495e; color: #fff;",
     "th { background: var(--thead); color: #fff;"),
    ("border-bottom: 1px solid #e0e0e0;", "border-bottom: 1px solid var(--line2);"),
    ("tr:hover { background: #f5f5f5; }", "tr:hover { background: var(--hoverrow); }"),
    (".takeaways { background: #e8f4f8; border-left: 4px solid #3498db;",
     ".takeaways { background: var(--panel2); border-left: 4px solid var(--accent);"),
    (".takeaways h4 { font-size: 16px; margin-bottom: 10px; color: #2c3e50; }",
     ".takeaways h4 { font-size: 16px; margin-bottom: 10px; color: var(--slate); }"),
    ("pre { background: #2c3e50; color: #ecf0f1;",
     "pre { background: var(--prebg); color: var(--preink);"),
    (".infographic { background: #fafafa; border: 2px solid #e0e0e0;",
     ".infographic { background: var(--infobg); border: 2px solid var(--line2);"),
    (".caption { font-size: 13px; color: #666;",
     ".caption { font-size: 13px; color: var(--muted);"),
    # --- host style alignment block (minified declarations) ---
    ("body{background:#f6f8fc;color:#17203a;",
     "body{background:var(--bg);color:var(--ink);"),
    ("#outline-nav{background:#ffffff;color:#17203a;border-right:1px solid #dbe3ec}",
     "#outline-nav{background:var(--panel);color:var(--ink);border-right:1px solid var(--line)}"),
    ("#outline-nav h2{border-bottom-color:#dbe3ec}",
     "#outline-nav h2{border-bottom-color:var(--line)}"),
    ("#outline-nav a{color:#334155}", "#outline-nav a{color:var(--sideink)}"),
    ("#outline-nav a:hover,#outline-nav a.active{background:#eef3f8;color:#1f3b5c;border-left-color:#1f3b5c}",
     "#outline-nav a:hover,#outline-nav a.active{background:var(--panel2);color:var(--accent);border-left-color:var(--accent)}"),
    ("section h2{border-bottom-color:#1f3b5c}",
     "section h2{border-bottom-color:var(--accent)}"),
    ("section h2 .permalink{color:#1f3b5c}",
     "section h2 .permalink{color:var(--accent)}"),
    ("section h3{color:#1f3b5c}", "section h3{color:var(--accent)}"),
    ("th{background:#1f3b5c}", "th{background:var(--thead)}"),
    (".takeaways{background:#eef3f8;border-left-color:#1f3b5c}",
     ".takeaways{background:var(--panel2);border-left-color:var(--accent)}"),
    # (#attribution brand gradient stays literal in both themes: brand chrome)
]

AIHW_FILES = ["aihw/index.html", "aihw/findings-qwen4-35b-a3b.html"]


def _ra_style_block(light, dark):
    """Fresh ra-controls-style content: control CSS + layout + theme blocks."""
    return (rc.controls_css("aihw") + rc.layout_aihw()
            + f'html[data-theme="light"]{{{rc._v(light)}color-scheme:light;}}'
            + f'html[data-theme="dark"]{{{rc._v(dark)}color-scheme:dark;}}'
            + '@media (prefers-color-scheme: dark){html[data-theme="auto"]{'
              + rc._v(dark) + 'color-scheme:dark;}}')


def repair_aihw(html):
    """Idempotent literal->var() repair for the hand-maintained aihw pages.

    Converts the committed hardcoded surface literals to var() refs (light
    values == the literals, default render unchanged), rewrites the page's
    :root block to the full AIHW_LIGHT set, and regenerates the injected
    ra-controls-style block so its theme blocks carry the full palettes.
    """
    for old, new in AIHW_XFORMS:
        html = html.replace(old, new)
    # :root block -> full light palette (idempotent: pattern matches once)
    html = html.replace(
        ":root{--bg:#f6f8fc;--fg:#17203a;--ink:#17203a;--panel:#ffffff;"
        "--panel2:#eef3f8;--line:#dbe3ec;--muted:#475569;--accent:#1f3b5c}",
        ":root{" + rc._v(rc.AIHW_LIGHT) + "}", 1)
    # regenerate the injected controls style block (idempotent)
    m = re.search(r'(<style id="ra-controls-style">)(.*?)(</style>)', html, re.S)
    if m:
        html = html[:m.start(2)] + _ra_style_block(rc.AIHW_LIGHT, rc.AIHW_DARK) + html[m.end(2):]
    return html



def parse_light(html):
    """Extract the page's own :root custom properties (verbatim light palette)."""
    m = ROOTVAR_RE.search(html)
    if not m:
        raise SystemExit("no :root block found")
    light = {}
    for decl in m.group(1).split(";"):
        if ":" not in decl:
            continue
        k, v = decl.split(":", 1)
        k, v = k.strip(), v.strip()
        if k.startswith("--"):
            light[k] = v
    return light


def xform_tv_main(html):
    for old, new in TV_MAIN_XFORMS:
        html = html.replace(old, new)
    return html


def xform_tvnotes(html):
    """Convert the first style block (template chrome) only."""
    m = re.search(r"<style>(.*?)</style>", html, re.S)
    s = m.group(1)
    for old, new in TVNOTES_XFORMS:
        s = s.replace(old, new)
    return html[:m.start(1)] + s + html[m.end(1):]


# tensorverify full-text mirrors (hand-maintained, one shared template chrome).
# xform converts the template-chrome literals in the FIRST style block to var()
# refs (light values == the literals, so default render is unchanged). Defined
# here (after xform_tvnotes) because the dict values are evaluated at import.
BULK = {
    "tensorverify/notes/*.html": ("tvnotes", rc.TVNOTES_LIGHT, rc.DARK_TVNOTES, xform_tvnotes),
}

# Historical dated snapshots that predate the switcher wave: give them the same
# shared control set as the current pages (isagent 12-12; the 12-13 copy is
# byte-identical to the generator output and already carries controls).
EXTRA_INJECT = {
    "isagent/isagent-qwen4-35B-A3B-2026-12-12.html":
        ("isa", rc.isa_light(), rc.isa_dark(), "tabs", rc.layout_tabs_to_sidebar()),
}

# Surgical, idempotent fixes for checker-flagged defects in hand-maintained or
# historical pages that no generator regenerates (each old-string disappears
# after the fix, so re-runs report SKIP):
#   * isagent 12-12 historical snapshot: its older generator emitted
#     scrollmax{max-height:72vh;overflow:auto} (vertical-scrolling table
#     wrapper = checker FAIL); align with the current generator's horizontal-
#     only scrollmax{overflow-x:auto}.
#   * applications dated copy: its header back-link lacks the margin-top:48px
#     that index.html carries, so the top-fixed detail bar (shown during the
#     checker's occlusion hit-test) occludes it at every width.
SNAP_FIXES = {
    "isagent/isagent-qwen4-35B-A3B-2026-12-12.html": [
        ("scrollmax{max-height:72vh;overflow:auto}", "scrollmax{overflow-x:auto}"),
    ],
    "applications/applications-research-qwen4-35b-a3b-2026-12-08.html": [
        ('<p class="backlink"><a href="index.html">',
         '<p class="backlink" style="margin-top:48px"><a href="index.html">'),
    ],
    # Master-template shell conversion (2026-12-15 directive) put the
    # back-link + foundation-note block inside <header class="book"> (canonical
    # applications shell position); the pre-existing body-level copies at the top
    # of <main id="main"> were left behind as adjacent duplicate blocks. Remove
    # the body-level duplicate, keep the header-level one. The prefix anchor
    # (</header> ... <main id="main">) makes each old-string unique even where
    # the two blocks are otherwise byte-identical. Idempotent: once removed the
    # fix reports SKIP.
    "llm/index.html": [
        ('</header>\n\n<main id="main">\n'
         '<p class="backlink" style="margin-top:150px"><a href="../index.html">'
         '\u2190 Repository index</a></p><p class="foundation-note">'
         '<strong>New to the basics?</strong> Start with the '
         '<a href="../academy/">Academy</a> foundation chapters for this '
         'subject.</p>',
         '</header>\n\n<main id="main">\n'),
    ],
    "llm/llm-research-LLM-Trends-2026.html": [
        ('</header>\n\n<main id="main">\n'
         '<p class="backlink" style="margin-top:150px"><a href="../index.html">'
         '\u2190 Repository index</a></p><p class="foundation-note">'
         '<strong>New to the basics?</strong> Start with the '
         '<a href="../academy/">Academy</a> foundation chapters for this '
         'subject.</p>',
         '</header>\n\n<main id="main">\n'),
    ],
    "aihw/index.html": [
        ('</header>\n<main id="main">\n'
         '<p class="backlink" style="margin-top:48px"><a href="../index.html">'
         '\u2190 Repository index</a></p><p class="foundation-note">'
         '<strong>New to the basics?</strong> Start with the '
         '<a href="../academy/">Academy</a> foundation chapters for this '
         'subject.</p>',
         '</header>\n<main id="main">\n'),
    ],
    "aihw/findings-qwen4-35b-a3b.html": [
        ('</header>\n<main id="main">\n'
         '<p class="backlink" style="margin-top:48px"><a href="../index.html">'
         '\u2190 Repository index</a></p><p class="foundation-note">'
         '<strong>New to the basics?</strong> Start with the '
         '<a href="../academy/">Academy</a> foundation chapters for this '
         'subject.</p>',
         '</header>\n<main id="main">\n'),
    ],
    "tensorverify/index.html": [
        ('</header>\n<main id="main">\n'
         '<p class="backlink" style="margin-top:48px"><a href="../index.html">'
         '\u2190 Repository index</a></p><p class="foundation-note">'
         '<strong>New to the basics?</strong> Start with the '
         '<a href="../academy/">Academy</a> foundation chapters for this '
         'subject.</p>',
         '</header>\n<main id="main">\n'),
    ],
    "tensorverify/findings-qwen4-35B-A3B.html": [
        ('</header>\n<main id="main">\n'
         '<p class="backlink" style="margin-top:48px"><a href="../index.html">'
         '\u2190 Repository index</a></p><p class="foundation-note">'
         '<strong>New to the basics?</strong> Start with the '
         '<a href="../academy/">Academy</a> foundation chapters for this '
         'subject.</p>',
         '</header>\n<main id="main">\n'),
    ],
}

# Dated copies regenerated from their sub-project index ("dated == index"
# convention). The applications dated copy had diverged structurally from its
# index (pre-host-fix body structure: back-link paragraphs sat as direct body
# children at x=0, under the fixed outline nav at wide viewports -> checker
# back-link occlusion hit-test FAIL). Regenerating from index keeps the dated
# copy's structure identical to the index while preserving the dated-copy
# back-link convention (points at the sub-project's own index). Idempotent:
# once aligned, the re-run reports SKIP.
REGEN_FROM = {
    "applications/applications-research-qwen4-35b-a3b-2026-12-08.html": (
        "applications/index.html",
        [('<a href="../index.html">\u2190 Repository index</a>',
          '<a href="index.html">\u2190 Back to main report</a>')],
    ),
}

# Directive (2026-12-15): table header rows must be frozen on page scroll
# (tables stay horizontally scrollable, never vertically). The shared rule
# lives in rc.controls_css(); pages injected before that change carry an older
# style block, so this idempotent step guarantees the rule in every page this
# applier touches (hand-maintained mains, historical snapshots, tv mirrors).
STICKY_THEAD_RULE = "thead th{position:sticky;top:0;z-index:2}"
STICKY_ANCHOR = '<style id="ra-controls-style">'


def ensure_sticky_thead(html):
    if STICKY_THEAD_RULE in html:
        return html
    i = html.find(STICKY_ANCHOR)
    if i < 0:
        return html
    j = i + len(STICKY_ANCHOR)
    return html[:j] + STICKY_THEAD_RULE + html[j:]


def relocate_bodytop_controls(html):
    """Move reader controls from the top of <body> into the header banner.

    Body-top controls (the first <body> child, injected before the anchor fix
    or with a missing/broken anchor) sit behind the fixed left sidebar on
    sidebar-layout pages, so the theme pills are occluded. Header-nested
    controls render in the main column (visible white-on-gradient, matching the
    generator-built pages). The controls markup is a flat div>span>buttons with
    no nested divs, so the first '</div>' after the open tag is its close.
    Idempotent: after the move the '<body><div class="ra-controls"' pattern is
    gone, so re-runs are a no-op.
    """
    m = re.search(r'<body>(<div class="ra-controls".*?</div>)', html)
    if not m:
        return html
    controls = m.group(1)
    html = html[:m.start(1)] + html[m.end(1):]
    hi = html.find("<header")
    if hi >= 0:
        j = html.index(">", hi) + 1
        html = html[:j] + controls + html[j:]
    else:
        html = html[:m.start(1)] + controls + html[m.start(1):]
    return html


def inject_file(path, family, light, dark, layout, layout_css, anchor, xform=None):
    with open(path, encoding="utf-8") as f:
        html = f.read()
    if 'id="ra-init"' in html:
        return False
    if xform:
        html = xform(html)
    out = rc.inject(html, family, light, dark,
                    default_layout=layout, layout_css=layout_css,
                    controls_anchor=anchor)
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(out)
    return True


def unify_pass():
    """Canonical light-palette unification post-pass (user directive
    2026-12-14: all pages must render the root page's light palette).

    Appends the /*ra-canon*/ override CSS to every page that carries an
    injected ra-controls-style block, mapped through the page's family variable
    names. Idempotent (marker check). Historical example outputs are left
    untouched.
    """
    import subprocess
    files = subprocess.run(["git", "ls-files", "*.html"], cwd=BASE,
                           capture_output=True, text=True, check=True).stdout.split()
    EXCL = ("llm/example-outputs/",)
    FAM = (("llm/", "llm"), ("aihw/", "aihw"),
           ("hwaccel/", "hw"),
           ("isa-sage/", "isa"), ("isagent/", "isa"),
           ("tensorverify/", "tensorverify"), ("disruptive/", "book"),
           ("agentic-ecosystem/", "book"), ("applications/", "book"),
           ("academy/", "book"), ("index.html", "book"))
    changed = []
    for rel in files:
        if any(rel.startswith(e) for e in EXCL):
            continue
        path = os.path.join(BASE, rel)
        with open(path, encoding="utf-8") as f:
            h = f.read()
        if 'id="ra-controls-style"' not in h:
            continue
        fam = next((f for p, f in FAM if rel.startswith(p)), "book")
        if "/*ra-canon*/" in h and "/*ra-narrow*/" in h:
            continue
        if "/*ra-canon*/" not in h:
            h = h.replace('<style id="ra-controls-style">',
                          '<style id="ra-controls-style">' + rc.canon_light_css(fam), 1)
        if "/*ra-narrow*/" not in h:
            h = h.replace('<style id="ra-controls-style">',
                          '<style id="ra-controls-style">' + rc.narrow_menu_css(), 1)
        with open(path, "w", encoding="utf-8", newline="") as f:
            f.write(h)
        changed.append(rel)
    return changed


def main():
    changed = []
    # 1) aihw literal->var() repair (idempotent; pages already carry ra-init)
    for rel in AIHW_FILES:
        path = os.path.join(BASE, rel)
        with open(path, encoding="utf-8") as f:
            before = f.read()
        after = repair_aihw(before)
        if after != before:
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write(after)
            changed.append(rel)
            print(f"REPAIRED (var-driven surfaces): {rel}")
        else:
            print(f"SKIP (aihw repair idempotent): {rel}")
    # 2) historical dated snapshots that predate the switcher wave get the
    #    shared control set (isagent 12-12; its 12-13 copy == index).
    for rel, (family, light, dark, layout, layout_css) in EXTRA_INJECT.items():
        path = os.path.join(BASE, rel)
        if inject_file(path, family, light, dark, layout, layout_css, None):
            changed.append(rel)
            print(f"INJECTED: {rel}")
        else:
            print(f"SKIP (already injected): {rel}")
    # 2b) surgical idempotent fixes (see SNAP_FIXES)
    for rel, fixes in SNAP_FIXES.items():
        path = os.path.join(BASE, rel)
        with open(path, encoding="utf-8") as f:
            h = f.read()
        orig = h
        for old, new in fixes:
            h = h.replace(old, new)
        if h != orig:
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write(h)
            changed.append(rel)
            print(f"SNAP-FIXED: {rel}")
        else:
            print(f"SKIP (snap fixes already applied): {rel}")
    # 2c) dated copies regenerated from index (dated == index convention)
    for rel, (src, reps) in REGEN_FROM.items():
        with open(os.path.join(BASE, src), encoding="utf-8") as f:
            h = f.read()
        for old, new in reps:
            assert h.count(old) == 1, f"source anchor not unique/found in {src}: {old[:40]!r}"
            h = h.replace(old, new, 1)
        path = os.path.join(BASE, rel)
        cur = None
        if os.path.exists(path):
            with open(path, encoding="utf-8") as f:
                cur = f.read()
        if h != cur:
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write(h)
            changed.append(rel)
            print(f"REGENERATED from index: {rel}")
        else:
            print(f"SKIP (dated copy already == index + convention): {rel}")
    # 3) hand-maintained mains
    for rel, (family, dark, layout, layout_css, anchor) in PAGES.items():
        path = os.path.join(BASE, rel)
        if 'id="ra-init"' in open(path, encoding="utf-8").read():
            print(f"SKIP (already injected): {rel}")
            continue
        light = parse_light(open(path, encoding="utf-8").read())
        if family == "tensorverify":
            light = dict(rc.TV_EXTRA_LIGHT, **light)
        xform = xform_tv_main if family == "tensorverify" else None
        if inject_file(path, family, light, dark, layout, layout_css, anchor, xform):
            changed.append(rel)
            print(f"INJECTED: {rel} ({len(light)} light vars)")
    # 4) tensorverify notes/references bulk
    for pattern, (family, light, dark, xform) in BULK.items():
        n = 0
        for path in sorted(glob.glob(os.path.join(BASE, pattern))):
            if inject_file(path, family, light, dark, None, "", None, xform):
                n += 1
        print(f"BULK: {pattern}: {n} pages injected")
        changed.append(f"{pattern} ({n})")
    # 5) Directive (2026-12-15): guarantee the sticky-thead rule (table header
    # rows frozen on page scroll; tables stay horizontally scrollable, never
    # vertically scrolling) in EVERY published page carrying the shared reader
    # control style block. Idempotent: pages already carrying the rule are
    # untouched; the rule is position-only so each page's own thead background
    # is preserved. Non-published fragments (no ra-controls-style anchor) and
    # third-party example-outputs / git-repos clones / intermediate build
    # blocks are skipped by the anchor check or the exclusions below.
    n_sticky = 0
    for path in sorted(glob.glob(os.path.join(BASE, "**", "*.html"),
                                 recursive=True)):
        rel = os.path.relpath(path, BASE)
        if any(part in rel.split(os.sep) for part in
               ("git-repos", "example-outputs", "intermediate")):
            continue
        with open(path, encoding="utf-8") as f:
            before = f.read()
        after = relocate_bodytop_controls(ensure_sticky_thead(before))
        if after != before:
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write(after)
            n_sticky += 1
            changed.append(rel)
            print(f"STICKY-THEAD: {rel}")
    print(f"sticky-thead rule guaranteed: {n_sticky} pages updated")
    u = unify_pass()
    changed.extend(u)
    print(f"unify: {len(u)} pages canon-patched")
    print(f"done: {len(changed)} targets processed")


if __name__ == "__main__":
    main()
