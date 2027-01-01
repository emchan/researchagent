#!/usr/bin/env python3
"""Shared reader theme + layout controls for all researchagent report pages.

Single source of truth for the Light/Dark/Auto theme switcher and the
Sidebar/Tabs layout switcher (directive: reader theme/layout switchers run).

Mechanics (identical on every page):
  * localStorage keys: ``ra-theme`` (light|dark|auto), ``ra-layout`` (sidebar|tabs)
    — ONE shared pair of keys repo-wide so the preference carries across pages.
  * An inline init script (first thing in <head>) sets ``<html data-theme>`` /
    ``<html data-layout>`` before first paint (no flash). Default theme state is
    ``auto`` (follows prefers-color-scheme); default layout state is the page's
    CURRENT committed layout (``sidebar`` for sidebar-native pages, ``tabs`` for
    tab-native pages), so the checker baseline / default render is unchanged.
  * Palette lives in CSS custom properties. Light values are each page's current
    committed palette verbatim; Dark values are derived from the repo reference
    dark set (bg #0f1420, panel #171e2e, ink #e8ecf5, line #2a3550) with accent
    hues adapted per family. ``html[data-theme=light]`` / ``html[data-theme=dark]``
    force a theme; ``html[data-theme=auto]`` follows the OS via a media query.

Generators call :func:`inject` on their final HTML string (or embed the pieces).
Hand-maintained pages (llm, aihw, applications, tensorverify) are processed with
the same :func:`inject` through ``apply_reader_controls.py`` (documented in
PROGRESS.md because those pages have no generator).
"""
import re

THEME_KEY = "ra-theme"
LAYOUT_KEY = "ra-layout"

# ---------------------------------------------------------------- palettes ---

def _v(d):
    """dict {'--bg': '#fff', ...} -> '--bg:#fff;--panel:#000;'"""
    return "".join(f"{k}:{v};" for k, v in d.items())

# Reference dark set (host-provided): bg #0f1420, panel #171e2e, ink #e8ecf5,
# line #2a3550. Accents adapted per family (blue->#5aa9ff, green->#7ee0a3, ...).
#
# IMPORTANT (default-theme gate): for pages that ALREADY ship their own
# prefers-color-scheme dark block (disruptive template, agentic skeleton,
# applications), DARK_BOOK must equal exactly the values that page computes
# under OS-dark today, so the default render is unchanged. Those pages keep
# their light-palette chip colours (--c-*, --chip-*) in dark mode because
# that is their committed behaviour; the switcher only forces light/dark on
# top of it.

DARK_BOOK = {  # applications / disruptive / agentic / root "book" family
    "--bg": "#0f1420", "--panel": "#171e2e", "--panel2": "#1e2740",
    "--ink": "#e8ecf5", "--muted": "#9fb0cc", "--accent": "#5aa9ff",
    "--accent2": "#7ee0a3", "--warn": "#ffcf6b", "--bad": "#ff7d7d",
    "--line": "#2a3550",
}

# --- hw/isa family: base palette (shared naming --fg/--mut/--blue/--green) ---

HW_BASE_LIGHT = {
    "--bg": "#f6f8fc", "--fg": "#17203a", "--mut": "#5b6a86",
    "--line": "#d6deef", "--blue": "#0b63d6", "--green": "#2d6a4f",
}
HW_BASE_DARK = {
    "--bg": "#0f1420", "--fg": "#e8ecf5", "--mut": "#9fb0cc",
    "--line": "#2a3550", "--blue": "#5aa9ff", "--green": "#7ee0a3",
}

# Semantic component variables shared by the hwaccel-findings and isagent
# pages (both use the same --fg/--mut/--blue/--green base). LIGHT values are
# each page's current committed hex verbatim (default render unchanged);
# DARK values are derived from the reference dark set.
HW_EXTRA_LIGHT = {
    "--panel": "#ffffff", "--panel2": "#e8eef5", "--thead": "#eef3f8",
    "--ink": "#17203a",  # alias used by the nav's inline-styled static.html link
    "--theadhover": "#dde8f3", "--zebra": "#fbfdff",
    "--rowhover": "#fff3c4", "--rowhoverline": "#e0b400",
    "--ink2": "#334155", "--link": "#1d4ed8", "--btnline": "#b9c6d4",
    "--hitbg": "#eaf3fb", "--focusring": "#9cc2e8",
    "--tipbg": "#17203a", "--tipink": "#ffffff", "--tipaccent": "#9ecbff",
    "--prebg": "#f6f8fc", "--codebg": "#eef2f7",
    "--tok-kw": "#cf222e", "--tok-str": "#0a3069", "--tok-com": "#6e7781",
    "--tok-num": "#0550ae", "--tok-purple": "#8250df", "--tok-type": "#953800",
    "--cov-cuda": "#cfe2f6", "--cov-non": "#d9f0df", "--cov-cpu": "#fdf0d0",
    "--cov-tot": "#e2e8f0",
    "--aif-bg": "#fff7ed", "--aif-ink": "#7c2d12", "--aif-line": "#d97706",
    "--aif-line2": "#b45309", "--aif-b": "#9a3412",
    "--soft": "#1e293b", "--callout-bg": "#f2f8f5",
    "--lane1": "#f6f8fc", "--lane2": "#ffffff", "--na-bg": "#f8fafc",
    "--svgline": "#e3e9f0", "--onaccent": "#ffffff",
    "--ev-source-ink": "#2d6a4f", "--ev-source-bg": "#eef7f1",
    "--ev-binary-ink": "#b3261e", "--ev-binary-bg": "#fdeeec",
    "--ev-closed-ink": "#6d28d9", "--ev-closed-bg": "#f3eefd",
    "--ev-inferred-ink": "#b45309", "--ev-inferred-bg": "#fdf3e3",
    "--ev-unchecked-ink": "#64748b", "--ev-unchecked-bg": "#f1f5f9",
    "--brand1": "#0b63d6", "--brand2": "#2d6a4f", "--headink": "#ffffff",
    "--navchip": "#ffffff",  # translucent-white chips on the brand gradient
}
HW_EXTRA_DARK = {
    "--panel": "#171e2e", "--panel2": "#1e2740", "--thead": "#1e2740",
    "--ink": "#e8ecf5",
    "--theadhover": "#26314e", "--zebra": "#131a2b",
    "--rowhover": "#3a3013", "--rowhoverline": "#8a6d00",
    "--ink2": "#b6c2d9", "--link": "#7ab5ff", "--btnline": "#2a3550",
    "--hitbg": "#1c2c44", "--focusring": "#5aa9ff",
    "--tipbg": "#243049", "--tipink": "#e8ecf5", "--tipaccent": "#9ecbff",
    "--prebg": "#171e2e", "--codebg": "#1e2740",
    "--tok-kw": "#ff7b72", "--tok-str": "#a5d6ff", "--tok-com": "#8b949e",
    "--tok-num": "#79c0ff", "--tok-purple": "#d2a8ff", "--tok-type": "#ffa657",
    "--cov-cuda": "#1c3d5a", "--cov-non": "#1a3626", "--cov-cpu": "#3d3417",
    "--cov-tot": "#24304a",
    "--aif-bg": "#33270f", "--aif-ink": "#f0c36b", "--aif-line": "#8a6d00",
    "--aif-line2": "#a16207", "--aif-b": "#ffcf6b",
    "--soft": "#c9d4e3", "--callout-bg": "#16301f",
    "--lane1": "#131a2b", "--lane2": "#1c2438", "--na-bg": "#10192b",
    "--svgline": "#2a3550", "--onaccent": "#0f1420",
    "--ev-source-ink": "#7ee0a3", "--ev-source-bg": "#16301f",
    "--ev-binary-ink": "#ff7d7d", "--ev-binary-bg": "#3a1d1d",
    "--ev-closed-ink": "#d2a8ff", "--ev-closed-bg": "#2a1f3d",
    "--ev-inferred-ink": "#ffa657", "--ev-inferred-bg": "#33270f",
    "--ev-unchecked-ink": "#9fb0cc", "--ev-unchecked-bg": "#24304a",
    "--brand1": "#0b63d6", "--brand2": "#2d6a4f", "--headink": "#ffffff",
    "--navchip": "#ffffff",
}

# isagent adds these to the shared base (its committed :root).
# --tag-purple is a committed constant kept identical in both themes (the page
# had a single fixed purple chip; dark mode keeps it for palette fidelity).
# --navchip* are the header's translucent-white chips over the brand gradient —
# committed constants, identical in both themes (the gradient itself is brand
# chrome and stays identical in both themes too).
ISA_EXTRA_LIGHT = {"--bad": "#b3261e", "--amber": "#8a6d00",
                   "--panel2": "#eef3f8",
                   "--ev-sec": "#1d4ed8", "--tag-purple": "#7a5ea8",
                   "--navbg": "#e8eef5",
                   "--navchip": "#ffffff22", "--navchip-border": "#ffffff55",
                   "--navchip-hover": "#ffffff3a"}
ISA_EXTRA_DARK = {"--bad": "#ff7d7d", "--amber": "#ffcf6b",
                  "--panel2": "#1e2740",
                  "--ev-sec": "#6ea8ff", "--tag-purple": "#7a5ea8",
                  "--navbg": "#1e2740",
                  "--navchip": "#ffffff22", "--navchip-border": "#ffffff55",
                  "--navchip-hover": "#ffffff3a"}


def isa_light():
    return {**HW_BASE_LIGHT, **HW_EXTRA_LIGHT, **ISA_EXTRA_LIGHT}


def isa_dark():
    return {**HW_BASE_DARK, **HW_EXTRA_DARK, **ISA_EXTRA_DARK}

# hwaccel static.html / static-analysis pages (--ink/--muted/--accent naming):
# base hw palette + their committed :root names. --tag-purple/--warnink are
# committed constants kept identical in both themes.
SA_EXTRA_LIGHT = {"--accent": "#0b63d6", "--accent2": "#2d6a4f", "--bad": "#b3261e",
                  "--muted": "#475569", "--amber": "#8a6d00",
                  "--tag-purple": "#7a5ea8", "--warnink": "#20180a"}
SA_EXTRA_DARK = {"--accent": "#5aa9ff", "--accent2": "#7ee0a3", "--bad": "#ff7d7d",
                 "--muted": "#9fb0cc", "--amber": "#ffcf6b",
                 "--tag-purple": "#7a5ea8", "--warnink": "#20180a"}

# disruptive report: the template already ships a var palette + OS-dark media
# query using the repo reference dark set. LIGHT = its committed :root values
# verbatim; DARK = DARK_BOOK (the shared book-family dark set — identical to
# the template's own media-query values) plus the page's chip/on-fill vars.
# The --c-* status-chip colors are committed constants, identical in both
# themes (the template's dark media query does not override them either —
# preserved). --onaccent/--warnink are shared text-on-fill vars.
DISRUPTIVE_LIGHT = {
    "--bg": "#f6f8fc", "--panel": "#ffffff", "--panel2": "#eef2fa",
    "--ink": "#17203a", "--muted": "#4a5a7a",
    "--accent": "#0b63d6", "--accent2": "#0e7a41",
    "--warn": "#8a6d00", "--bad": "#b3261e", "--line": "#d6deef",
    "--c-verified": "#1a6b1a", "--c-reported": "#0b63d6", "--c-guess": "#b00020",
    "--c-mixed": "#7a5ea8", "--c-med": "#8a6d00", "--c-low": "#4a5a7a",
    "--onaccent": "#ffffff", "--warnink": "#20180a",
    # infographic node/tile fills (generator EXTRA_CSS): light = committed values
    "--ig-node-theme": "#ddf4ff", "--ig-node-benefits": "#dafbe1",
    "--ig-node-loses": "#ffebe9", "--ig-node-new": "#fff8c5",
    "--ig-node-sig": "#fff1f7", "--ig-node-find": "#f6f8fc",
    "--ig-cat-frontier": "#ddf4ff", "--ig-cat-vendor": "#fff8c5",
    "--ig-cat-venues": "#dafbe1", "--ig-cat-aggregator": "#ffebe9",
    "--ig-cat-topic": "#f6f8fc", "--ig-cat-company": "#fbefff",
    "--ig-node-label": "#1f2328",
}
DISRUPTIVE_DARK = dict(DARK_BOOK, **{
    "--c-verified": "#1a6b1a", "--c-reported": "#0b63d6", "--c-guess": "#b00020",
    "--c-mixed": "#7a5ea8", "--c-med": "#8a6d00", "--c-low": "#4a5a7a",
    "--onaccent": "#ffffff", "--warnink": "#20180a",
    # infographic node/tile fills: dark = the generator's committed OS-dark block
    "--ig-node-theme": "#1c3d5a", "--ig-node-benefits": "#1a3626",
    "--ig-node-loses": "#4a1e1e", "--ig-node-new": "#3d3417",
    "--ig-node-sig": "#3d1e30", "--ig-node-find": "#2a2f36",
    "--ig-cat-frontier": "#12293d", "--ig-cat-vendor": "#33301a",
    "--ig-cat-venues": "#16301f", "--ig-cat-aggregator": "#3a1d1d",
    "--ig-cat-topic": "#262b31", "--ig-cat-company": "#331a33",
    "--ig-node-label": "#e6edf3",
})


# agentic-ecosystem book-skeleton: dark-first :root + prefers-color-scheme:light
# override. LIGHT = the skeleton's own light media-query values verbatim (plus the
# chip constants it keeps identical in both themes); DARK = DARK_BOOK (identical to
# the skeleton's :root) + the same chip constants. Default switcher state 'auto'
# preserves the skeleton's OS-following behaviour exactly.
AGENTIC_LIGHT = {
    "--bg": "#f6f8fc", "--panel": "#ffffff", "--panel2": "#eef2fa",
    "--ink": "#17203a", "--muted": "#4a5a7a",
    "--accent": "#0b63d6", "--accent2": "#0e7a41",
    "--warn": "#8a6d00", "--bad": "#b3261e", "--line": "#d6deef",
    "--chip-reported": "#2f6f4f", "--chip-estimate": "#7a5ea8",
    "--chip-unverified": "#8a5a2f",
}
AGENTIC_DARK = dict(DARK_BOOK, **{
    "--chip-reported": "#2f6f4f", "--chip-estimate": "#7a5ea8",
    "--chip-unverified": "#8a5a2f",
})


def hw_light(extra=None):
    """Full light var dict for hw/isa-family generator pages."""
    d = dict(HW_BASE_LIGHT)
    d.update(HW_EXTRA_LIGHT)
    if extra:
        d.update(extra)
    return d


def hw_dark(extra=None):
    """Full dark var dict for hw/isa-family generator pages."""
    d = dict(HW_BASE_DARK)
    d.update(HW_EXTRA_DARK)
    if extra:
        d.update(extra)
    return d


DARK_HWSTATIC = {  # hwaccel static.html / static-analysis (--ink/--muted naming)
    "--bg": "#0f1420", "--panel": "#171e2e", "--panel2": "#1e2740",
    "--ink": "#e8ecf5", "--muted": "#9fb0cc", "--accent": "#5aa9ff",
    "--accent2": "#7ee0a3", "--bad": "#ff7d7d", "--line": "#2a3550",
    "--warnbg": "#33270f", "--warnink": "#f0c36b", "--onaccent": "#0f1420",
}

# aihw (hand-maintained): the page's effective committed palette is the
# "host style alignment (2026-12-13)" override block (body #f6f8fc/#17203a,
# white sidebar, accent #0b63d6) plus a few still-effective literals from the
# original block (pre #2c3e50/#ecf0f1, caption #666, tr:hover #f5f5f5,
# search-box #ddd, td/infographic #e0e0e0/#fafafa, takeaways h4 #2c3e50).
# AIHW_LIGHT maps every var the page CSS references to those committed values
# (default render unchanged); AIHW_DARK derives from the reference dark set.
# Theme-invariant constants (kept literal in both themes, documented): tag
# chips (#d4edda/#fff3cd/#f8d7da family), #ai-disclaimer (#fff3cd/#ffc107),
# #attribution brand gradient, white text on dark fills (th/hover).
AIHW_LIGHT = {
    "--bg": "#f6f8fc", "--fg": "#17203a", "--ink": "#17203a",
    "--panel": "#ffffff", "--panel2": "#eef3f8",
    "--line": "#d6deef", "--line2": "#e0e0e0", "--line3": "#ddd",
    "--muted": "#666", "--accent": "#0b63d6",
    "--sideink": "#334155", "--slate": "#2c3e50",
    "--hoverrow": "#f5f5f5", "--prebg": "#2c3e50", "--preink": "#ecf0f1",
    "--infobg": "#fafafa", "--thead": "#0b63d6",
}
AIHW_DARK = {
    "--bg": "#0f1420", "--fg": "#e8ecf5", "--ink": "#e8ecf5",
    "--panel": "#171e2e", "--panel2": "#1e2740",
    "--line": "#2a3550", "--line2": "#2a3550", "--line3": "#2a3550",
    "--muted": "#9fb0cc", "--accent": "#5aa9ff",
    "--sideink": "#9fb0cc", "--slate": "#b6c2d9",
    "--hoverrow": "#1e2740", "--prebg": "#0b1020", "--preink": "#e6e6e6",
    "--infobg": "#131a2b", "--thead": "#26314e",
}
DARK_AIHW = AIHW_DARK  # back-compat alias

DARK_LLM = {
    "--bg-primary": "#0f1420", "--bg-secondary": "#171e2e",
    "--bg-card": "#1e2740", "--text-primary": "#e8ecf5",
    "--text-secondary": "#9fb0cc", "--accent-blue": "#5aa9ff",
    "--accent-purple": "#b794f6", "--accent-green": "#7ee0a3",
    "--accent-orange": "#ff7d7d", "--border-color": "#2a3550",
    "--shadow-sm": "0 1px 3px rgba(0,0,0,.4)", "--shadow-md": "0 4px 6px rgba(0,0,0,.4)",
    "--shadow-lg": "0 10px 25px rgba(0,0,0,.5)",
}

DARK_TV = {  # tensorverify main pages
    "--ink": "#e8ecf5", "--muted": "#9fb0cc", "--line": "#2a3550",
    "--accent": "#5aa9ff", "--accent2": "#e08a8a", "--bg": "#0f1420",
    "--panel": "#171e2e", "--code": "#0b1020", "--codeink": "#e6e6e6",
    "--note": "#ffcf6b",
    "--sev-high": "#ff8f8f", "--sev-med": "#ffcf6b", "--sev-low": "#7ee0a3",
    "--yes": "#7ee0a3", "--no": "#ff8f8f", "--partial": "#ffcf6b",
    "--surface": "#171e2e", "--th-ink": "#0f1420",
    "--notebg": "#33270f", "--warnbg": "#33270f", "--warnline": "#8a6d00",
    "--thmbg": "#2d1b1e", "--take-border": "#2f5a3e", "--take-bg": "#12241a",
    "--hover": "#232e47", "--hover2": "#26314b", "--active-bg": "#202b44",
    "--meter-bg": "#232e47", "--sep-soft": "#2a3550", "--on-accent-soft": "#16233d",
    "--line-soft": "#2a3550",
    "--bt-ink": "#e8ecf5", "--bt-small": "#9fb0cc",
    "--bt-banner-bg": "#3a2f0a", "--bt-banner-line": "#8a6d00", "--bt-banner-ink": "#ffcf6b",
    "--bt-zebra": "#131a2a", "--bt-code-bg": "#232e47", "--bt-note-bg": "#1a2338",
}

# tensorverify MAIN pages: light values for every var the pages reference beyond
# their :root block. Each light value equals the committed hardcoded literal it
# replaces, so the default (light/auto) render is byte-identical in effect.
TV_EXTRA_LIGHT = {
    "--sev-high": "#a01010", "--sev-med": "#9a6a00", "--sev-low": "#3f6f3f",
    "--yes": "#1a7f37", "--no": "#a40e4c", "--partial": "#8a6d1f",
    "--surface": "#fff", "--th-ink": "#fff",
    "--notebg": "#fdf9ec", "--warnbg": "#fff8e6", "--warnline": "#e0c36a", "--thmbg": "#fbf6f6",
    "--take-border": "#bfe3c8", "--take-bg": "#f9fdf9",
    "--hover": "#e9edf2", "--hover2": "#eef2f7", "--active-bg": "#e8edf3",
    "--meter-bg": "#e3e7ec", "--sep-soft": "#f0f0f0", "--on-accent-soft": "#dce4ee",
    "--line-soft": "#ddd",
    "--bt-ink": "#222", "--bt-small": "#444",
    "--bt-banner-bg": "#fff3cd", "--bt-banner-line": "#e0c05c", "--bt-banner-ink": "#5c4a00",
    "--bt-zebra": "#f7f8fa", "--bt-code-bg": "#f0f1f3", "--bt-note-bg": "#f2f5f9",
}

DARK_TVNOTES = {  # tensorverify notes/ + references/ mirror pages
    "--ink": "#e8ecf5", "--muted": "#9fb0cc", "--line": "#2a3550",
    "--accent": "#5aa9ff", "--accent2": "#ff9d9d", "--bg": "#0f1420",
    "--panel": "#171e2e", "--code": "#0b1020", "--codeink": "#e6e6e6",
    "--warnbg": "#33270f", "--warnline": "#8a6d00", "--quoteink": "#9fb0cc",
    "--th-ink": "#0f1420",  # dark text on the bright accent th fill in dark mode
    "--codebg": "#1e2740",
}

# tensorverify notes/references template palette, LIGHT values verbatim from the
# committed template style blocks (#1a1a1a/#fff/#1f3a5f/#7a1f1f/#ddd/#f6f7f9/
# #fff8e6/#e0c36a/#555/#0b1020/#e6e6e6/#f0f0f0).
TVNOTES_LIGHT = {
    "--ink": "#1a1a1a", "--muted": "#555", "--line": "#ddd",
    "--accent": "#1f3a5f", "--accent2": "#7a1f1f", "--bg": "#ffffff",
    "--panel": "#f6f7f9", "--code": "#0b1020", "--codeink": "#e6e6e6",
    "--warnbg": "#fff8e6", "--warnline": "#e0c36a", "--quoteink": "#555",
    "--th-ink": "#ffffff", "--codebg": "#f0f0f0",
}

# Canonical LIGHT palette shared by every page family (user directive
# 2026-12-14: "page themes are still not consistent with the root page" ->
# unify all pages to the root page's light values; dark already shared via
# the DARK_BOOK base). Per-family variable NAMES are mapped through CTL_VARS
# below, so each family's own naming convention is preserved while the values
# become identical site-wide.
CANON_LIGHT_VALUES = {"ink": "#17203a", "muted": "#5b6a86", "line": "#d6deef",
                      "accent": "#0b63d6", "bg": "#f6f8fc", "panel": "#ffffff"}
# variable name holding the panel/card surface per family
PANEL_VAR = {"llm": "--bg-secondary"}


def canon_light_vars(family):
    """Canonical light palette expressed in a family's variable names."""
    ink, muted, line, accent, bg = CTL_VARS[family]
    return {ink: CANON_LIGHT_VALUES["ink"], muted: CANON_LIGHT_VALUES["muted"],
            line: CANON_LIGHT_VALUES["line"], accent: CANON_LIGHT_VALUES["accent"],
            bg: CANON_LIGHT_VALUES["bg"],
            PANEL_VAR.get(family, "--panel"): CANON_LIGHT_VALUES["panel"]}


def canon_light_css(family):
    """CSS overriding light-theme surfaces site-wide to the canonical values.

    Emitted last in each page's injected style block: unscoped :root (OS-light
    under auto) + explicit light + auto-OS-light media, so every page renders
    the root page's light palette regardless of its committed per-family base.
    """
    v = _v(canon_light_vars(family))
    return ('/*ra-canon*/:root{' + v + '}'
            'html[data-theme="light"]{' + v + '}'
            '@media (prefers-color-scheme:light){html[data-theme="auto"]{' + v + '}}')


# Shared narrow-viewport menu rule: sidebar-native pages keep their outline
# off-canvas (translateX(-100%)) behind a per-page toggle button below 900px;
# user directive 2026-12-14 ("sidebar mode hides menus") -> make the outline
# a static, visible, scrollable block at narrow widths and drop the now-redundant
# toggle buttons there. Scoped to the outline nav ids used across the repo.
NARROW_MENU_CSS = (
    '/*ra-narrow*/@media (max-width:1239px){'
    'nav#outline,nav#outline-nav,#outline-nav,nav.sidebar,nav#sidebar,#sidebar,'
    'nav#tabs,#tabs{'
    'position:static!important;transform:none!important;width:auto!important;'
    'height:auto!important;max-height:40vh;overflow:auto;'
    'border-right:0!important;border-bottom:1px solid var(--line);'
    'margin:0!important;padding:8px 10px;z-index:auto!important}'
    'nav#outline ul,nav#outline-nav ul,#outline-nav ul,nav.sidebar ul,'
    'nav#sidebar ul{display:block;overflow-x:visible}'
    '.outline-toggle,#navtoggle,#outline-toggle{display:none!important}'
    'input[type="search"],#search,.search{position:static!important;margin:6px 0}'
    'body{display:flex;flex-direction:column}'
    'body>header,body>header.book{order:1}'
    'body>nav#outline,body>nav#outline-nav,body>#outline-nav,body>nav.sidebar,'
    'body>#sidebar,body>nav#tabs,body>.layout{order:2}'
    'body>main,body>#main-content,body>.main-wrapper{order:3}'
    'body>footer{order:4}'
    'body>*{min-width:0!important;max-width:100%!important}'
    'main,#main-content{margin-left:0!important;min-width:0;max-width:100%}}')


def narrow_menu_css():
    return NARROW_MENU_CSS


# control-CSS variable names per family (ink, muted, border, accent, bg)
CTL_VARS = {
    "book": ("--ink", "--muted", "--line", "--accent", "--bg"),
    "root": ("--ink", "--muted", "--line", "--accent", "--bg"),
    "hw": ("--fg", "--mut", "--line", "--blue", "--bg"),
    "hwstatic": ("--ink", "--muted", "--line", "--accent", "--bg"),
    "isa": ("--fg", "--mut", "--line", "--blue", "--bg"),
    "aihw": ("--ink", "--muted", "--line", "--accent", "--bg"),
    "llm": ("--text-primary", "--text-secondary", "--border-color", "--accent-blue", "--bg-primary"),
    "tensorverify": ("--ink", "--muted", "--line", "--accent", "--bg"),
    "tvnotes": ("--ink", "--muted", "--line", "--accent", "--bg"),
}

# ------------------------------------------------------------- script bits ---

INIT_TMPL = (
    '<script id="ra-init">(function(){{try{{var d=document.documentElement,'
    "t=localStorage.getItem('{theme_key}'),l=localStorage.getItem('{layout_key}');"
    "d.setAttribute('data-theme',(t==='light'||t==='dark'||t==='auto')?t:'auto');"
    "d.setAttribute('data-layout','sidebar');"
    "}}catch(e){{}}}})();</script>"
)

BEHAVIOR = """<script id="ra-behavior">
(function(){
  var d=document.documentElement;
  function cur(sel,attr){var b=d.querySelector(sel+'[data-ra-'+attr+'="'+d.getAttribute('data-'+attr)+'"]');return !!b;}
  function sync(){
    var t=d.getAttribute('data-theme')||'auto', l=d.getAttribute('data-layout')||'';
    document.querySelectorAll('[data-ra-theme]').forEach(function(b){
      b.setAttribute('aria-pressed', String(b.getAttribute('data-ra-theme')===t));});
    document.querySelectorAll('[data-ra-layout]').forEach(function(b){
      b.setAttribute('aria-pressed', String(b.getAttribute('data-ra-layout')===l));});
  }
  document.addEventListener('click',function(e){
    var el=e.target&&e.target.closest?e.target.closest('[data-ra-theme],[data-ra-layout]'):null;
    if(!el)return;
    try{
      if(el.hasAttribute('data-ra-theme')){
        localStorage.setItem('ra-theme',el.getAttribute('data-ra-theme'));
        d.setAttribute('data-theme',el.getAttribute('data-ra-theme'));
      }
      if(el.hasAttribute('data-ra-layout')){
        d.setAttribute('data-layout','sidebar');
        /* sidebar-only: layout toggle removed */
      }
    }catch(err){}
    sync();
  });
  window.addEventListener('storage',function(e){
    if(e.key==='ra-theme'){d.setAttribute('data-theme',localStorage.getItem('ra-theme')||'auto');sync();}
    if(e.key==='ra-layout'){d.setAttribute('data-layout','sidebar');sync();}
  });
  sync();
  // scrollspy: highlight the outline entry for the section in view
  try{
    var st=document.createElement('style');
    st.textContent='#outline a.active,#outline-nav a.active{background:var(--panel2,#e8edf3);color:var(--accent,#0b63d6);font-weight:600}';
    document.head.appendChild(st);
    var ol=document.querySelectorAll('#outline a[href^="#"],#outline-nav a[href^="#"]');
    if(ol.length&&window.IntersectionObserver){
      var byId={},curA=null;
      ol.forEach(function(a){var id=a.getAttribute('href').slice(1);if(id&&!byId[id])byId[id]=a;});
      var scrollActive=function(a){
        try{
          var nav=a.closest?a.closest('nav'):null;
          while(nav&&nav!==document.body){
            var s=getComputedStyle(nav);
            if((s.overflowY==='auto'||s.overflowY==='scroll')&&nav.scrollHeight>nav.clientHeight){
              a.scrollIntoView({block:'nearest'});return;
            }
            nav=nav.parentNode;
          }
        }catch(e){}
      };
      var io=new IntersectionObserver(function(es){
        es.forEach(function(e){
          if(e.isIntersecting){
            var a=byId[e.target.id];
            if(a&&a!==curA){
              if(curA)curA.classList.remove('active');
              a.classList.add('active');curA=a;scrollActive(a);
            }
          }
        });
      },{rootMargin:'-8% 0px -55% 0px',threshold:0});
      Object.keys(byId).forEach(function(id){var el=document.getElementById(id);if(el)io.observe(el);});
    }
  }catch(err){}
  // Chart.js theme reactivity: refresh charts when the reader theme toggles
  try{
    if(window.MutationObserver){
      var applyCharts=function(){
        try{
          if(!window.Chart)return;
          var t=d.getAttribute('data-theme')||'auto';
          var dark=t==='dark'||(t!=='light'&&window.matchMedia&&window.matchMedia('(prefers-color-scheme: dark)').matches);
          var ink=dark?'#e8ecf5':'#17203a', grid=dark?'#2a3550':'#d6deef';
          Chart.defaults.color=ink;
          Chart.defaults.borderColor=grid;
          document.querySelectorAll('canvas').forEach(function(c){
            var ch=window.Chart.getChart?window.Chart.getChart(c):null;
            if(!ch)return;
            var o=ch.options||{};
            if(o.plugins&&o.plugins.legend&&o.plugins.legend.labels)o.plugins.legend.labels.color=ink;
            if(o.legend&&o.legend.labels)o.legend.labels.color=ink;
            if(o.scales)Object.keys(o.scales).forEach(function(k){
              var sc=o.scales[k]||{};
              if(sc.ticks)sc.ticks.color=ink;
              if(sc.grid)sc.grid.color=grid;
              if(sc.pointLabels)sc.pointLabels.color=ink;
              if(sc.angleLines)sc.angleLines.color=grid;
            });
            ch.update();
          });
        }catch(e){}
      };
      new MutationObserver(applyCharts).observe(d,{attributes:true,attributeFilter:['data-theme']});
    }
  }catch(err){}
})();
</script>"""


def init_script(default_layout=""):
    """Inline <head> script: applies saved/OS preference before first paint."""
    dl = f"'{default_layout}'" if default_layout else "null"
    return INIT_TMPL.format(theme_key=THEME_KEY, layout_key=LAYOUT_KEY,
                            default_layout=dl)


def controls_html(layout=None):
    """Segmented control markup (keyboard accessible, aria-pressed)."""
    theme_btns = "".join(
        f'<button type="button" data-ra-theme="{t}" aria-pressed="false">{lab}</button>'
        for t, lab in (("light", "Light"), ("dark", "Dark"), ("auto", "Auto")))
    layout_html = ""  # sidebar-only: no layout toggle (2026-12-16 directive)
    return (f'<div class="ra-controls" id="ra-controls" role="group" '
            f'aria-label="Reader theme" style="margin-left:auto">'
            f'<span class="ra-group" role="group" '
            f'aria-label="Theme">{theme_btns}</span>{layout_html}</div>')


def controls_css(family):
    """Control styling wired to the family's palette variables (works in both
    themes: pressed button uses accent bg + page bg text)."""
    ink, muted, border, accent, bg = CTL_VARS[family]
    return (
        # Always-sidebar (user directive): the outline is permanently visible
        # (fixed >=1240px, static block below via NARROW_MENU_CSS), so the
        # legacy off-canvas toggle button is dead chrome on every page.
        "#outline-toggle{display:none!important}"
        # Header text readability: book headers are dark gradients; plain
        # paragraphs inside them must inherit white, not the (dark) ink color.
        # (Explicit .meta/.subtitle rules in page CSS keep their own colors.)
        "header{color:#fff}header p{color:inherit}"
        # Directive (2026-12-15): table header rows frozen on page scroll;
        # tables stay horizontally scrollable, never vertically scrolling.
        # Position-only rule: each page's own thead background is preserved.
        "thead th{position:sticky;top:0;z-index:2}"
        # 2026-12-18: min-width floor on cells so auto table layout cannot
        # squeeze label columns to slivers (tall multi-line wraps) in wide
        # matrices; wrappers stay horizontally scrollable (checker policy).
        "td,th{min-width:7em}"
        # 2026-12-24: moderate widening for scroll-wrapped tables (user directive
        # "moderate widening, keep scroll"); 2026-12-29 (user report: tables must
        # FILL the page width and scroll only when content genuinely overflows):
        # floor lowered 12em->8em so a many-column table fits the main column
        # instead of forcing horizontal scroll; .tablewrap still scrolls when the
        # columns' true min-widths exceed the container.
        ".tablewrap td,.tablewrap th{min-width:8em}"
        # Tables fill their container by default (shrink-wrap tables left a
        # ragged gutter); the scroll wrapper only engages on real overflow.
        "table{width:100%;max-width:100%}"
        ".ra-controls{display:flex;gap:8px;flex-wrap:wrap;align-items:center;"
        "font-size:.78rem;margin:8px 0}"
        ".ra-controls .ra-group{display:inline-flex;border:1px solid "
        "var(" + border + ");border-radius:8px;overflow:hidden}"
        ".ra-controls button{font:inherit;background:transparent;color:"
        "var(" + ink + ");border:0;padding:.28em .75em;cursor:pointer}"
        ".ra-controls button+button{border-left:1px solid "
        "var(" + border + ")}"
        ".ra-controls button[aria-pressed=\"true\"]{background:var("
        + accent + ");color:var(" + bg + ");font-weight:600}"
        ".ra-controls button:focus-visible{outline:2px solid var("
        + accent + ");outline-offset:-2px}"
        ".ra-controls .ra-lbl{color:var(" + muted + ");font-weight:600}"
        # ISAgent canonical look (REPORTING.md directive 2026-12-15): blue->green
        # gradient header with white text; header controls white-on-transparent;
        # wide tables freeze their first column; tabs-mode nav links as pills.
        "header,header.book{background:linear-gradient(120deg,var(--brand1,#0b63d6),var(--brand2,#2d6a4f))}"
        "header h1,header.book h1{color:#fff}"
        "header .meta,header.book .meta,header .subtitle,header .foundation-note{color:#eaf2ff}"
        "header .backlink a{color:#fff}"
        "header .foundation-note a,header p a,header .perma{color:#fff}"
        "header .ra-controls button{color:#fff}"
        "header .ra-controls .ra-group{border-color:rgba(255,255,255,.65)}"
        "header .ra-controls button[aria-pressed=\"true\"]{background:#fff;color:#0b63d6}"
        ".tablewrap.scrollmax th:first-child,.tablewrap.scrollmax td:first-child{position:sticky;left:0;z-index:1}"
        ".tablewrap.scrollmax thead th:first-child{z-index:3}"
        'html[data-layout="tabs"] nav#outline a{border-radius:999px;padding:.25em .7em}')
        # NOTE: a previous wave injected "header.book{max-width:none;margin-right:0}"
        # + "header.book>*{max-width:1080px;margin-left:auto;margin-right:auto}" here
        # for a full-bleed header. On sidebar pages whose main column is left-anchored
        # (margin-left:<sidebar-width>px + max-width), that stretched the banner to the
        # viewport edge and centered its text, so the banner read mis-indented versus
        # the content column at wide viewports. Removed 2026-12-14; the header now
        # follows each page's own header.book/main column rules.)


# ------------------------------------------------------------ layout rules ---

def layout_sidebar_to_tabs(extra=""):
    """Sidebar-native pages (disruptive/agentic pattern: fixed nav#outline +
    header.book margin): Tabs mode collapses the fixed sidebar into a horizontal
    top tab bar (below the header via body flex order) and content goes
    full-width. Same links, horizontal scroll; toggle button hidden (redundant).
    """
    return (
        'html[data-layout="tabs"] body{display:flex;flex-direction:column;min-height:100vh}'
        'html[data-layout="tabs"] header.book{order:1}'
        'html[data-layout="tabs"] nav#outline{order:2;position:static;transform:none;'
        "width:auto;max-height:none;border-right:0;border-bottom:1px solid var(--line);"
        "padding:6px 10px;display:flex;flex-wrap:nowrap;overflow-x:auto;overflow-y:hidden;"
        "z-index:auto;flex:0 0 auto}"
        'html[data-layout="tabs"] nav#outline a{white-space:nowrap;flex:0 0 auto}'
        'html[data-layout="tabs"] main{order:3}'
        'html[data-layout="tabs"] footer{order:4}'
        'html[data-layout="tabs"] #outline-toggle{display:none}'
        'html[data-layout="tabs"] main,html[data-layout="tabs"] header.book{margin-left:0}'
        # Mobile tabs: main/header are flex items with margin:0 auto + a large
        # max-width, so they size to fit-content (widest table) and overflow a
        # phone viewport. Cap them at the viewport width on narrow screens.
        '@media(max-width:900px){html[data-layout="tabs"] main,'
        'html[data-layout="tabs"] header.book{max-width:100% !important;min-width:0}'
        'html[data-layout="tabs"] body{overflow-x:hidden}}'
        + extra)


def layout_aihw():
    """aihw pattern: master-template shell nav#outline (formerly #outline-nav +
    #main-content margin-left:280px; legacy selectors kept harmless)."""
    return layout_sidebar_to_tabs() + (
        'html[data-layout="tabs"] #outline-nav{position:static;width:auto;height:auto;'
        "max-height:none;overflow-x:auto;overflow-y:hidden;display:flex;flex-wrap:nowrap;"
        "align-items:center;border-right:0;border-bottom:1px solid var(--line);padding:6px 10px}"
        'html[data-layout="tabs"] #outline-nav h2{flex:0 0 auto;border-bottom:0;'
        "padding:6px 10px;white-space:nowrap;margin-bottom:0}"
        'html[data-layout="tabs"] #outline-nav ul{display:flex;flex-wrap:nowrap;overflow-x:auto}'
        'html[data-layout="tabs"] #outline-nav li{flex:0 0 auto}'
        'html[data-layout="tabs"] #outline-nav a{white-space:nowrap;border-left:0;'
        "border-bottom:3px solid transparent}"
        'html[data-layout="tabs"] #outline-nav a:hover,html[data-layout="tabs"] #outline-nav a.active'
        "{border-left:0;border-bottom-color:var(--accent)}"
        'html[data-layout="tabs"] #main-content{margin-left:0}')


def layout_llm():
    """llm pattern: master-template shell nav#outline (formerly main.main-wrapper
    grid 280px|1fr + nav.sidebar; legacy selectors kept harmless)."""
    return layout_sidebar_to_tabs() + (
        'html[data-layout="tabs"] .main-wrapper{display:flex;flex-direction:column;grid-template-columns:none}'
        'html[data-layout="tabs"] nav.sidebar{display:block !important;position:static;height:auto;overflow:visible;'
        "border-right:0;border-bottom:1px solid var(--border-color);z-index:auto}"
        'html[data-layout="tabs"] .sidebar-nav{display:flex;flex-wrap:nowrap;overflow-x:auto;overflow-y:hidden}'
        'html[data-layout="tabs"] .sidebar-item{flex:0 0 auto}'
        'html[data-layout="tabs"] .sidebar-link{white-space:nowrap}'
        'html[data-layout="tabs"] .sidebar-title{padding:10px 18px 4px}'
        'html[data-layout="tabs"] .content{width:100%;max-width:100%}' 
        '@media (max-width:768px){html[data-layout="sidebar"] nav.sidebar{display:block !important;height:auto;overflow:visible;border-right:0;border-bottom:1px solid var(--border-color)}}')


def layout_tensorverify():
    """tensorverify pattern: .layout flex + sticky #sidebar + #navtoggle drawer."""
    return (
        'html[data-layout="tabs"] .layout{flex-direction:column;align-items:stretch}'
        'html[data-layout="tabs"] #sidebar{flex:0 0 auto;width:auto;max-height:none;'
        "position:static;border-right:0;border-bottom:1px solid var(--line);overflow:visible;transform:none !important;left:auto !important;top:auto !important}"
        'html[data-layout="tabs"] #sidebar ul{display:flex;flex-wrap:nowrap;overflow-x:auto;overflow-y:hidden}'
        'html[data-layout="tabs"] #sidebar li{flex:0 0 auto}'
        'html[data-layout="tabs"] #sidebar a{white-space:nowrap}'
        'html[data-layout="tabs"] #navtoggle{display:none}'
        'html[data-layout="tabs"] main.wrap,html[data-layout="tabs"] .content,html[data-layout="tabs"] main{margin-left:0 !important;max-width:100%}')


def layout_tabs_to_sidebar(extra=""):
    """Tab-native pages (isagent / hwaccel / hwaccel-SA pattern: horizontal
    nav#tabs of buttons): Sidebar mode renders the tab list as a vertical
    sidebar column with content offset (desktop widths); narrow screens keep
    the horizontal bar (no essential content hidden in either layout)."""
    return (
        '@media (min-width:900px){'
        'html[data-layout="sidebar"] nav#tabs{position:fixed;left:0;top:0;bottom:0;'
        "width:232px;flex-direction:column;flex-wrap:nowrap;align-items:stretch;"
        "overflow-y:auto;overflow-x:hidden;border-right:1px solid var(--line);"
        "border-radius:0;margin:0;padding:12px 8px;z-index:1100}"
        'html[data-layout="sidebar"] nav#tabs button{width:100%;text-align:left;'
        "white-space:normal;margin:0 0 4px}"
        'html[data-layout="sidebar"] main{margin-left:248px}'
        'html[data-layout="sidebar"] header,html[data-layout="sidebar"] footer,'
        'html[data-layout="sidebar"] #findbar,html[data-layout="sidebar"] .backlink,'
        'html[data-layout="sidebar"] .ra-controls'
        "{margin-left:248px !important}"
        'html[data-layout="sidebar"] nav#tabs a{display:block;margin:0 0 4px}'
        # Hide redundant unnamed navs in sidebar mode, EXCEPT any carrying a
        # back-link or a search control (directive: never hide essential
        # content/back-links/search in either layout).
        'html[data-layout="sidebar"] nav:not(#tabs):not([id])'
        ':not(:has(a[href*="index.html"])):not(:has(input))'
        '{display:none !important}'
        '}' + extra)


# ------------------------------------------------------------------ inject ----

def _jsonld(html):
    """Minimal JSON-LD (schema.org WebPage) for the knowledge base.

    Date is extracted from the page's own generation stamp when present
    (build footers, aihw attribution, root index, isagent meta) — never from
    content dates. Omitted when no stamp exists (e.g. disruptive).
    """
    import json as _json
    m = re.search(r"<title>(.*?)</title>", html, re.S)
    if not m:
        return ""
    title = re.sub(r"\s+", " ", re.sub(r"<[^>]+>", "", m.group(1))).strip()
    date = None
    body = html[html.find("</title>"):]  # never read dates out of <title>
    for pat in (r"\(model [^,]+,\s*(\d{4}-\d{2}-\d{2})\)",
                r"<strong>Date:</strong>\s*(\d{4}-\d{2}-\d{2})",
                r"Generation date:</strong>\s*(\d{4}-\d{2}-\d{2})",
                r"·\s*(\d{4}-\d{2}-\d{2})\s*·"):
        mm = re.search(pat, body)
        if mm:
            date = mm.group(1)
            break
    ld = {
        "@context": "https://schema.org",
        "@type": "WebPage",
        "name": title,
        "inLanguage": "en",
        "isPartOf": {"@type": "WebSite", "name": "researchagent",
                     "url": "https://emchan.github.io/researchagent/"},
        "creator": {"@type": "Organization", "name": "researchagent"},
    }
    if date:
        ld["dateGenerated"] = date
    return '<script type="application/ld+json">' + _json.dumps(ld, ensure_ascii=False) + "</script>\n"


def inject(html, family, light, dark, default_layout=None, layout_css="",
           controls_anchor=None):
    """Inject the full control set into a complete HTML document string.

    family: key of CTL_VARS (drives control styling).
    light/dark: dict of CSS variable -> value (light = current committed palette).
    default_layout: None (no layout toggle), 'sidebar', or 'tabs'.
    layout_css: extra page-specific layout rules (see LAYOUT_* helpers).
    controls_anchor: substring marking where controls go (default: first
      '<header'; falls back to right after '<body>').
    Idempotent: returns html unchanged if already injected.
    """
    if 'id="ra-init"' in html:
        return html
    # Legacy variable aliases: hand-maintained/migrated page CSS may use the
    # hw-family names (--fg/--mut/--blue) while book-family palettes define
    # --ink/--muted/--accent. Without aliases those pages keep light-mode
    # text colors in dark mode (invisible text). Synthesize from the dicts.
    light = dict(light); dark = dict(dark)
    # Light-mode readability (user report 2026-12-29): page CSS commonly
    # defines the secondary surface vars (--panel2 and friends) with dark
    # values inside its own prefers-color-scheme:dark (or bare dark-first)
    # block. That block keys off the OS, not the switcher, so under OS-dark +
    # forced Light those vars stay dark while the shared light set (which did
    # not carry them) keeps --ink dark -> dark-on-dark th/pre/card/takeaways
    # surfaces. Fill canonical light values for any secondary surface var the
    # family palette does not already define, so forced Light always equals
    # the committed OS-light palette. Dark dicts are untouched (dark already
    # defines them where it needs them).
    LIGHT_SECONDARY = {"--panel2": "#eef2fa", "--accent2": "#0e7a41",
                       "--warn": "#8a6d00", "--bad": "#b3261e"}
    for _k, _val in LIGHT_SECONDARY.items():
        light.setdefault(_k, _val)
    for _d in (light, dark):
        if '--fg' not in _d and '--ink' in _d:
            _d['--fg'] = _d['--ink']
        if '--mut' not in _d and '--muted' in _d:
            _d['--mut'] = _d['--muted']
        if '--blue' not in _d and '--accent' in _d:
            _d['--blue'] = _d['--accent']
        if '--zebra' not in _d and '--panel2' in _d:
            _d['--zebra'] = _d['--panel2']
        if '--thead' not in _d and '--panel2' in _d:
            _d['--thead'] = _d['--panel2']
        if '--btnline' not in _d and '--line' in _d:
            _d['--btnline'] = _d['--line']
    layout = "sidebar" if default_layout == "sidebar" else (
        "tabs" if default_layout == "tabs" else None)
    # 1) init script: first thing in <head> (before any CSS paint)
    html = html.replace("<head>", "<head>" + init_script(default_layout or ""), 1)
    # 2) style block: last in <head> so it wins equal-specificity ties
    style = ("<style id=\"ra-controls-style\">"
             + controls_css(family) + layout_css + canon_light_css(family)
             + NARROW_MENU_CSS
             + f'html[data-theme="light"]{{{_v(light)}color-scheme:light;}}'
             + f'html[data-theme="dark"]{{{_v(dark)}color-scheme:dark;}}'
             + '@media (prefers-color-scheme: dark){html[data-theme="auto"]{'
               + _v(dark) + 'color-scheme:dark;}}'
             + "</style>")
    html = html.replace("</head>", _jsonld(html) + style + "</head>", 1)
    # 3) controls markup inside the header (or top of body)
    controls = controls_html(layout)
    if controls_anchor and controls_anchor in html:
        i = html.index(controls_anchor)
        j = html.index(">", i) + 1  # end of the anchor's opening tag
        html = html[:j] + controls + html[j:]
    else:
        # fallback: nest controls in the header banner (visible, white-on-gradient)
        # rather than at the top of <body>, where the fixed left sidebar occludes
        # them on sidebar-layout pages. Only fall back to body-top if no header.
        hi = html.find("<header")
        if hi >= 0:
            j = html.index(">", hi) + 1
            html = html[:j] + controls + html[j:]
        else:
            i = html.index("<body>") + len("<body>")
            html = html[:i] + controls + html[i:]
    # 4) behavior script: end of body
    html = html.replace("</body>", BEHAVIOR + "</body>", 1)
    return html


def linkify(s):
    """Wrap bare http(s) URLs appearing in TEXT nodes with anchors.

    Shared fix for "urls missing links" (user reports 2026-12-22: disruptive,
    evolution). Tag segments (attributes included) and script/style content are
    left untouched; text inside existing anchors is not re-wrapped (anchor-depth
    aware), so this is idempotent on already-linked pages."""
    out = []
    in_code = 0
    depth = 0
    for p in re.split(r'(<[^>]*>)', s):
        low = p[:8].lower()
        if low.startswith('<script') or low.startswith('<style'):
            in_code += 1
            out.append(p)
            continue
        if low.startswith('</script') or low.startswith('</style'):
            in_code = max(0, in_code - 1)
            out.append(p)
            continue
        if low.startswith('<a ') or low == '<a>':
            depth += 1
        elif low.startswith('</a'):
            depth = max(0, depth - 1)
        if in_code or p.startswith('<'):
            out.append(p)
            continue
        if depth == 0:
            def _link(m):
                url = m.group(0)
                # trailing sentence punctuation is not part of the URL; a ')'
                # is kept only when it balances '(' inside the URL (Wikipedia-
                # style paths), so "(see https://host/p)" doesn't link the ')'
                while url and url[-1] in ".,;:!?":
                    url = url[:-1]
                while url.endswith(")") and url.count("(") < url.count(")"):
                    url = url[:-1]
                if not url:
                    return m.group(0)
                return '<a href="%s">%s</a>' % (url, url)
            p = re.sub(r'https?://[^\s<>"\']+', _link, p)
        out.append(p)
    return ''.join(out)
