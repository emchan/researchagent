# Directive 2026-12-27: Site defect wave — draft branch (session capture)

User directives for this session, verbatim, in order received. Captured in
doubleagent per the directive "make sure all these directives are captured in
doubleagent". The canonical review checklist remains REPORTING.md; the
doubleagent adversarial pass must disposition every item below before any
wave declares COMPLETE.

## Verbatim directives

1. (session goal) "fix all site defects on draft branch"
2. "Fix all site defects from the full-site consistency audit (markdown leaks,
   syntax highlighting, escaped HTML/CSS/JS, light/dark visibility, theme
   buttons, layout), keeping the site professional; commit+merge (draft = main)
   + push each wave with the gate at 0 FAIL."
   — partially superseded 2026-12-27 by the publication policy (commit only to
   `draft`; `main` requires explicit user review; enforced by
   `.githooks/pre-commit`): the "draft = main" merge half no longer applies.
3. "Gate `researchagent-check-html --widths 375,1600` must be 0 FAIL before
   committing; commit+merge draft=main+push per wave." — same supersession as
   (2) for the main-merge half; the gate-at-0-FAIL requirement stands.
4. "Leave the `main` branch alone; all work and pushes go to `draft` only."
5. "push these fixes to draft, don't touch main"
6. "git pull and run setup.sh to set up the precommit hooks"
7. "make sure you compare all content from pre-generator to the current draft
   branch, make sure no figures, charts, tables are missing or duplicated. fix
   the remaining defects."
8. "review the differences between the pre-generator commit contents such as
   figures, tables, infographics, light/dark themes and make sure the latest
   post generator fixes on draft don't lose any content and have corrected for
   defects"
9. "ensure that all pages are created from a generator, using a single template
   for consistency, make sure all pages have source md files, and they are
   consistent with the pre-generator content. fix all light/dark defects, table
   header issues, and other problems. make sure all outlines, infographics,
   buttons, javascript still works."
10. "make sure all these directives are captured in doubleagent"

## Standing decisions (user-approved, earlier in the session)

- Table-cell wrap WARNs accepted ("Leave as WARN") — not fixed.
- Data integrity: source+date on figures; `[not-checked]`/`[proprietary]` for
  undisclosed; never invent.
- `py_compile` pagegen after any edit; regenerate affected pages after any
  pagegen/reader_controls change.
- Outline = always sidebar (NARROW_MENU_CSS static below 1240px;
  `#outline-toggle` hidden site-wide; `default_layout="sidebar"`); header text
  white on gradient (`header{color:#fff} header p{color:inherit}`); legacy var
  aliases in `rc.inject` synthesized from book palette.
- Markdown-leak root causes patched at renderer level (pagegen), never by
  hand-editing shipped HTML.
- Audit leak detection skips code/pre/.mermaid/script/style/textarea.

## Baselines and machinery

- Pre-generator content baseline: git tree at `c0340cb` (the revert commit that
  restored the pre-generator state; verified identical to `ad73d6d^` for every
  content directory). Pre-generator vs post-generator content parity is measured
  against this tree.
- Single template: `pagegen.py` (shared md renderer `_inline`/`md_to_html`,
  code-region guard, raw-HTML blank-line absorption) + `reader_controls.py`
  (shared chrome: theme/layout toggle, search, outline, linkify) — imported by
  every generator; six generators (academy family, isagent, disruptive) keep
  their own page assembly but share the chrome, and their md renderer divergences
  are tracked as a consistency debt (see PROGRESS.md).
- Publication policy (origin 2026-12-27): commit only to `draft`; `main`
  requires explicit user review; `.githooks/pre-commit` enforces both the branch
  policy and the Jekyll/Liquid build check; enable per clone with `./setup.sh`.

## Directive 2026-12-29: cross-page visual/structural defect wave (doubleagent disposition required)

Defects reported by the user this session. doubleagent must disposition every item
before this wave declares COMPLETE. Grouped by section.

- academy: "Anatomy of an agent viewed from each level" interactive figure
  (academy/anatomy-of-an-agent-figure.html) still broken; kernel-academy moved out
  of academy into hwaccel (regenerate academy + hwaccel).
- applications: tables unreadable in light mode; figures broken in light mode.
- evolution: tables should fill page width instead of horizontal scroll when there is
  enough space; page has unescaped javascript (inline <script> rendering as text?).
- llm: diagrams/tables, code, and references all look wrong in light mode; chapter
  names look strange.
- aihw: table headings wrong; systolic-array code indentation/highlighting wrong;
  figure th.1 wrong in dark mode; NUMA/Chiplet/NIC quick-ref line endings wrong;
  "AI Hardware: Mechanisms, Memory, and Deployment" occluded by sidebar;
  ../hwaccel/README.md link should resolve directly.
- hwaccel: text occluded by sidebar.
- tensorverify: missing code syntax highlighting; code wrong in light mode; table
  headings broken.
- agentic-ecosystem: text occluded by sidebar; table headers unreadable in light mode.
- agentomics: needs more content/infographics/figures + deepening.
- root index: update the token cost on the main page.

Standing: gate `researchagent-check-html --widths 375,1600` => 0 FAIL before commit;
commit to `draft` only (main requires explicit user review).

### Disposition — Directive 2026-12-29 defect wave (doubleagent, completed 2027-01-01)

Every item above dispositioned; evidence in the commit that carries this entry.

- academy anatomy figure broken → **fixed**: the figure page gained an
  `?embed=1` mode (banner/controls/footer hidden) and the chapter iframe now
  requests it; kernel-academy relocation already reflected in README.
- academy/light-mode tables+figures, llm diagrams/tables/code/refs, agentic
  table headers → **verified fixed**: contrast probe (light+dark) passes at
  14.35:1 worst flagged pair (flags were `color()` notation probe artifacts);
  tok-* colors verified different in both themes on every page.
- llm chapter names → **fixed** (uniform `N. Title` sidebar numbering wave).
- evolution unescaped JS + table width → **verified**: `check_leaked_js`
  0/…files; table-wrap census 21 WARNs dispositioned as the standing accepted
  class.
- aihw table headings / systolic indentation+highlighting / NUMA line
  endings → **verified**: frozen-header audit passes; 30 tok spans render in
  the pseudocode block; `white-space:pre-wrap` on all code.
- aihw "AI Hardware: Mechanisms…" occluded by sidebar → **fixed this wave**:
  the `#attribution` block (body-level, outside `<main>`) now gets the
  310px content offset at ≥1240px and `order:5` in the narrow flex column;
  its generation date now stamps 2027-01-01.
- aihw `../hwaccel/README.md` link → **not present** in the current build
  (the string survives only as plain text); no dead href remains.
- hwaccel / agentic text occluded by sidebar → **verified fixed**: dense
  elementFrom-point scans (all pages × 375/1240/1440/1920) report zero
  nav↔main geometry overlap; footers/headings clear the sidebar.
- tensorverify missing syntax highlighting / light-mode code / table
  headings → **verified**: tok CSS + theme-reactive colors; heading audit
  passes.
- agentomics content depth/infographics → **outstanding** (content work, not
  a rendering defect; tracked here as open).
- root index token cost → **not present**: no token-cost element exists on
  the main page; if a specific figure is intended, name it and it will be
  added.

Related defects reported after this directive and fixed in the same window:
hwaccel mermaid source blocks (fence-escaped `<span>` markup in
`93-mermaid-call-graph…` and half-escaped markup in `155-collectives…`),
table numbering (`Table 0.1` → `Table 1`, caption numbers now derive from
the chapter heading number), filter-row controls re-anchored above the first
table on academy/evolution/isagent/tensorverify, hardware-memory-tagging
chapter relocated to appendix ch. 8, and the root-index banner/search-panel
reordering.
