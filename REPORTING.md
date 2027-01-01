# Shared report scaffolding

This is the canonical baseline for researchagent reports. Every subproject README links here;
project-specific instructions add requirements or make shared requirements stricter. If a
project explicitly overrides a shared requirement, follow the project-specific instruction.
Output filenames, scope, audience, evidence vocabulary, section names, and artifact naming
remain local unless this document or the subproject says otherwise.

This file governs report authoring. It is not a runtime asset: generated HTML reports must not
need this repository file in order to render.

## Master report template (canonical)

- Canonical master template: `templates/applications-report-template.html` (copied from
  `applications/index.html`). Regenerate/rebuild report pages to use this template's shell
  (theme/controls/outline/search/AI-notice/header/footer/backlink structure) while preserving
  page-specific content and interactive behavior. Generators must emit output consistent with
  this master template; regeneration must not revert to older shells.

## Canonical look — ISAgent style (required)

User directive (2026-12-15): the `isagent` page is the best-looking page in this repository;
**all pages must adopt the ISAgent look**. Concretely:

- **Gradient header:** blue-to-green gradient (`#0b63d6` to `#2d6a4f`, via the page's brand
  variables where defined) with white title, meta text, and links. Reader controls sit in the
  header: white-on-transparent buttons, pressed state white background with blue text.
- **Sidebar navigation only:** primary navigation is the fixed left outline sidebar (drawer
  with toggle on narrow screens). There is **no tabs mode and no layout toggle** on any page
  (user directive 2026-12-16, superseding the earlier tabs-default adoption); the layout is
  forced to `sidebar` regardless of any previously stored preference.
- **Tables:** horizontally scrollable wrappers only (never vertically scrolling); header rows
  frozen (sticky) on page scroll; wide tables use the `scrollmax freeze-first` treatment
  (frozen first column). Per-column min-widths via colgroup so no column is squeezed.
- **Palette/typography:** root values (`--bg #f6f8fc`, ink `#17203a`, accent `#0b63d6`, line
  `#d6deef` in light mode; dark equivalents), system font stack, white content panels.
- **Chrome:** shared Light/Dark/Auto theme controls persisted (no layout controls), floating
  `#ai-notice`, depth-correct back-link to the repository index, Academy foundation link.
- **Exceptions:** the root index carries theme controls only (no
  outline sidebar structure; gradient header still applies). Mirrored reference
  subpages keep their content with controls/palette injected. Interactive generator shells
  (hwaccel dashboard, isagent atlas) keep their behavior and adopt this look.
- **Verification:** `researchagent-check-html` PASS plus a mobile pass at phone widths
  (375px and 390px, sidebar layout, light and dark, including text-contrast checks in both
  themes) before declaring complete; a desktop-only pass does not satisfy this section.

## Output and document structure

- **Self-contained HTML.** Produce a polished, responsive, keyboard-accessible HTML report,
  typically one self-contained file. Embed required CSS, JavaScript, images, data, tables,
  captions, outline/navigation, filters, and interactive components inline. No external build
  step or external runtime assets. External links to sources or sibling projects are allowed
  when they are not required to render the report. CDNs are allowed only when the subproject
  explicitly permits them. Preserve any local restriction against external assets.
- **Structure.** Include a left-side outline or equivalent navigation, visible section
  headings, clear captions, no hidden essential content, readable styling, and clean professional
  design. Add stable deep-linkable anchors. Preserve local navigation requirements. Every
  subpage — standalone mirror, per-section/per-platform page, or chapter fragment rendered
  standalone — must carry a visible back-link to the main report page (e.g. “← Back to main
  report” in the header/nav, keyboard-accessible, correct relative path at the subpage's own
  directory depth), emitted by the generator by default, and must use the same theme as the
  main report page (same light/dark mode, palette, and typography — no subpage left on a
  different or dark-only theme). Offer **reader-selectable themes and layouts**: at minimum
  Light/Dark (plus Auto following `prefers-color-scheme` where feasible), persisted across
  pages (localStorage) and driven by CSS variables from a single theme definition. Navigation
  layout is sidebar-only (no tabs mode or layout toggle anywhere; any stored layout
  preference is ignored and forced to sidebar). Switchers must not break anchors,
  deep links, search, or keyboard access, and the default theme remains the gated baseline
  for checker comparisons. Verify the back-link resolves from every subpage depth. Each subproject's main report page
must likewise carry a visible back-link to the repository root index (`../index.html` at
subproject depth; the root index itself is exempt).
- **Live search + `#` heading jumps.** Include an always-available live search box; on
  multipage or tabbed reports, provide it on every page/tab or as document-wide search. Filter
  matching section headings and content in real time without reloading. Results should identify
  the section and containing page/tab; selecting one must jump to the target, open any containing
  tab/panel, scroll it into view, restore focus, and preserve back-history where possible.
  Every section heading must carry a visible `#` permalink. Clicking `#` must jump to that
  heading, update the URL fragment, open any containing tab/panel, and scroll it into view;
  deep links to those anchors must work. Keep keyboard accessibility and stricter local
  navigation requirements.
- **Code blocks.** Syntax-highlight all code blocks. Specify the language when known, preserve
  code content accurately, use readable contrast, and embed any required highlighter or styles
  rather than relying on external runtime assets. Before every code sample, include a standalone
  plain-English paragraph explaining what the sample does, including its purpose and key
  behavior; do not rely on comments inside the code or an explanation only afterward. Preserve
  stricter local code-presentation requirements.
- **Completion and naming.** Follow the subproject output name, sanitization, report copy,
  checkpoint location, and required sections. Use the current date for date-sensitive snapshots
  unless a source date is explicitly requested. Preserve any output-name `{MODELNAME}`,
  `MODELNAME`, `{DATE}`, `{YYYY-MM-DD}`, or `{MODELNAME}-{DATE}` placeholders using the
  sanitized actual model identifier and generation date; do not leave placeholders in the
  final output name.
- **Model + generation-date attribution.** Every generated report must visibly state which
  model generated it and the generation date. Put this in report metadata near the title,
  in the shared disclaimer, or both; keep it visible on every page/tab if applicable. Use the
  actual model name/identifier and version when available; include generation date in
  `YYYY-MM-DD` form. Do not infer or invent attribution. If the actual model identifier or
  generation date is unavailable, say `model not recorded` or `date not recorded`, as
  applicable, rather than guessing. Apply any stricter local attribution requirements.
- **AI-generated disclaimer.** Show a floating **AI-generated — may have mistakes** notice on
  every page/tab, or one floating notice for the whole document. Require readers to verify
  important claims against cited sources. Keep any stricter local placement, wording, or
  source list.

## Repository-level index

When a repository contains multiple research subprojects, generate a root `index.html` that links
to every subproject and identifies its scope and outline. Include the shared scaffolding and
cross-project references where relevant; make project, section, and outline entries searchable
with the live search box. Apply the same navigation, anchor, accessibility, attribution,
disclaimer, and rendering checks. Keep generated content synchronized with subproject READMEs;
provide a reproducible generator rather than maintaining a second hand-written copy when
practical. The root index must open with an executive summary — the first content after the
header — giving every subproject a clear relative link to its published page (`<slug>/`
from the top-level page — never an absolute Pages/GitHub URL or a checked-in output copy,
so the links work on the deployed site, GitHub, forks, and local serving alike) and a
one-line description, generated from
the same project list and scope sources as the rest of the index (never hand-maintained
separately).

## Acronym links in Academy (required)

- In Academy chapters, where an acronym/technology name is mentioned (CUDA, ROCm, XDNA,
  NCCL/RCCL, NVLink/NVSwitch, RDMA, HBM, GEMM, MoE, KV, and peers), link its first mention
  in each chapter to the best page in this repository for that topic (canonical home per the
  cross-project map — e.g. collectives/library topics to `hwaccel/docs/collectives.html`,
  ISA topics to the matching `isagent` chapter, hardware mechanisms to `aihw`, serving
  topics to `llm`), at the correct relative depth — where such a page exists. Do not link
  acronyms to external marketing pages when a repo page covers the topic.

## Direct links in top-level outlines (required)

- Every top-level outline entry must be a **direct link**: on the root index, each
  subproject entry links directly to that subproject's published page; on each subproject
  main page, each outline entry links directly to its section/chapter anchor.
- Outline links must be present as real `href` anchors in the shipped HTML (not
  JS-only generated, button-triggered, or click-handler navigation), keyboard-focusable,
  and resolvable at the correct relative depth — they must work with scripts disabled
  and from a plain static serve. Verify by link/anchor census before COMPLETE.

## Figures, charts, tables, and infographics

- **Interactive content.** Make all infographics and charts interactive with hover, click, or
  focus details where supported. Details should include full reasoning, source notes,
  evidence/confidence, payload/latency or other annotations when required locally. Keep
  essential content available through an accessible shared detail bar or equivalent. **Mouseover
  alone (hover, no click required) must surface the expanded detail** for the hovered item —
  title, scores with rationale, confidence, plain description, evidence links, and
  what-would-change — with click/focus parity for the same payload.
- **Meaning.** Infographics must be meaningful visual representations, not merely lists, cards,
  or grids of text. Charts, diagrams, tables, and figures must render correctly, with readable
  labels/titles, correct aspect ratio, no clipping or overlap, and no stretching/squashing.
  In **ALL bubble and scatter charts**, when discrete items share a chart cell,
  **deterministically jiggle/de-overlap** them within their correct band/row — seeded by item
  id, stable across
  regeneration, layout only (encodings/scores unchanged, stated in the caption) — so overlap
  is minimized and every item remains individually hit-testable.
- **Responsive sizing — adapt to page size.** Every figure, chart, infographic, and diagram must
  adapt to the page/container size at every viewport: fluid width (`max-width: 100%` with
  `height: auto`, or SVG `viewBox` scaling), preserved aspect ratio, and no fixed pixel
  widths/heights that clip, overflow, stretch, or squash. Wide diagrams (swimlanes, dependency
  trees, sequence diagrams) must scale to their container — widening the container (e.g. a
  full-width/breakout panel) rather than forcing horizontal scroll; contained horizontal scroll
  is acceptable only as a small-screen fallback where scaling would make labels unreadable, and
  the figure must still reflow on resize/rotation. Generators must emit these fluid rules by
  default, and verification must include a narrow-viewport (~375px) and a wide-viewport
  (≥1600px) check with no clipped or overflowing figure.
- **Captions and numbering.** Give every table, chart, figure, code block, mermaid diagram, and
  infographic a visible caption or label. Every code snippet (`<pre>` block) must carry its own
  visible label immediately before it (a `Code:`/`figure-label` line or section-numbered code
  caption naming what the snippet shows) — a bare snippet with only surrounding prose does not
  pass; verify by snippet/label census before COMPLETE. Every section/chapter must end with a
  **takeaways box**: a visible `Takeaways — <section>` box containing 3–5 bullets summarizing
  that section's actual content (no invented numbers); verify by section/box census before
  COMPLETE. Every tracked topic/source must carry at least 3 findings (per-topic
  finding-count census before COMPLETE; topics at 0–2 findings are mined into tagged
  findings, widened, removed with reason, or honestly recorded as gaps). Number **all figures, code blocks, tables, and
  infographics according to the section in which they appear**, not with document-global
  sequential IDs. Use section-based artifact labels such as `Ch 4 / Segment mix chart`,
  `2.3 / Memory table`, `2.3 / Kernel listing`, or section-relative numbers such as `4.1` /
  `4.2`, following the subproject convention. Preserve any stricter local naming convention
  that retains section-based numbering. Generators must enforce this automatically with
  per-section counters that reset at each heading (never a single document-global counter,
  never hand-numbered captions that drift on regeneration); standalone mirrors keep
  section-local numbering within their own file. Verify after every regeneration that sampled
  captions carry their containing section's number.
- **Table width (wide screens).** Table width adjusts to page width: on wide viewports a
  table stretches to fill the available content width (`width: 100%`, columns expand to
  fill via min-width/colgroup), never leaving a narrow table floating inside a wide
  container; horizontal scroll is the narrow-screen fallback only (when the content
  min-width exceeds the viewport).
- **Table scrolling.** Tables scroll **horizontally only** (contained `overflow-x` wrapper);
  never wrap a table in a max-height container with internal vertical scrolling. Freeze header
  rows with `position: sticky` tied to page/nav scroll (solid header background, correct
  z-index, top offset under any sticky nav) so headers stay visible as the reader scrolls down;
  a sticky first column for horizontal scrolling is acceptable. Tall tables grow with the page.
- **No blank combinations.** Interactive diagrams with toggles, filters, or tabs must never render
  blank for a selected combination that has no traced or data-backed result: show an explicit
  **N/A** placeholder with the reason (e.g. an operation × backend selector where that backend
  only implements a different operation class), keeping surrounding structure (labels, axes,
  legends) visible so the empty state reads as an answer, not a rendering failure.
- **Specific checks.** When pie charts are used, include visible slice labels and percentages,
  caption and describing text, mouseover detail, readable non-overflowing text, and valid
  slices. When flow diagrams are used, include size-of-transfer and latency estimates where
  relevant; mark estimates when not measured. Sortable/filterable tables are encouraged where
  practical. Preserve additional local chart, mermaid, and artifact requirements.

## Sources, accuracy, and evidence

- **Sourcing.** Ground factual claims in named sources. Provide numbered references or other
  required citation format with working links where available, titles/authors or vendors,
  relevant revision/version, publication or source date, accessed/checked date where available,
  and what each source supports. Separate source reading from inference. Keep model-support,
  repository, vendor, and hardware claims tied to checked versions/revisions. Include source
  notes, per-article notes, full-text copies, references, errata, issue tables, gaps, and what
  could not be checked when required locally. Record accessed/checked dates where available;
  say which links could not be checked.
- **Paper access.** For papers, link to **PDF versions whenever possible**. Prefer a direct
  publisher PDF, arXiv / preprint PDF, author or institutional repository, PubMed Central or
  other open-access full text, conference / proceedings PDF, or lawfully available free version;
  discover alternatives through Google Scholar `[PDF]`, Semantic Scholar, Unpaywall, OpenAlex,
  or similar sources when appropriate. Provide separate PDF + article / abstract links when
  both are available. Check that links resolve and record whether full text, PDF, open access,
  preprint, author manuscript, paywall, abstract-only, `no free full text found`, or `unverified`
  access applies. If no free PDF can be found, retain working article / abstract links and say
  which full text could not be checked; don't invent PDF URLs, claim reading inaccessible
  material, use piracy, or bypass access controls. Follow stricter local source-access rules.
- **Accuracy.** Do not invent facts, sources, numbers, citations, test runs, checks, or result
  artifacts. Mark approximate, unreported, inferred, planned, shipping, research, unsupported,
  disputed, historical, or unchecked claims accurately. Preserve local evidence vocabulary;
  common projects use `reported`, `estimate`, `unverified`, but this shared baseline does not
  impose one global tag set. When a format cannot be met without bending facts, keep facts
  first and say what could not fit. Report checks actually run and checks not run, including
  failures. Correct errors openly; do not hide failure or weaken checks.
- **Cross-project references.** Link to the canonical home for shared topics instead of
  copying full sibling prompts. Self-contained output does not mean duplicating sibling-project
  content. Cross-references must not replace evidence required for factual claims. Keep
  repeated material only when it is truly crosscutting or adds a local requirement, and say
  what the repetition adds.

## Review checklist

Use a reviewer subagent or explicit checklist, with visual-polish and accuracy review. Before
finishing, verify:

- [ ] Required sections, scope, local output name, artifact labels, captions, and disclaimer.
- [ ] Citations, links, dates, revisions, versions, claims, evidence/confidence tags, source
      status, no invented facts, and checked-vs-unverified limitations.
- [ ] Paper citations link to PDF versions whenever possible; arXiv, Google Scholar, or other
      lawfully available free full text has been checked; paywall / abstract-only / no-free-PDF
      status is recorded when no PDF can be found.
- [ ] All charts, tables, figures, mermaid diagrams, infographics, and interactive components
      render; labels/titles do not overlap; aspect ratio and readability are correct; pie
      charts meet the checks above; sorting/filtering and mouseover/click/focus work where
      required; anchors and permalinks resolve; navigation/search/back-history work where
      required.
- [ ] No external runtime assets; embedded CSS/JS/images/data; self-contained output; any
      permitted CDN use is explicitly allowed; local style, figure, and output checks.
- [ ] Project-specific required artifacts, takeaways, worked examples, per-section content,
      tables, and minimum content requirements.
- [ ] Every code sample is syntax-highlighted and preceded by a standalone plain-English
      paragraph explaining what it does.
- [ ] Every subpage/mirror carries a working back-link to the main report page at its own
      directory depth and uses the same theme (light/dark mode, palette, typography) as the
      main report page.
- [ ] Jekyll/Liquid build safety (root README Publishing checklist is canonical): every tracked
      `*.md` scanned — no malformed tokens (e.g. literal percent-brace pairs), per-file
      raw/endraw balance, no Liquid sequences outside raw blocks (dev container:
      `researchagent-check-liquid`, exit 1 on any breaker); literals wrapped or paraphrased.
      Log/progress appends are themselves breakers: never write literal percent-brace or
      double-brace sequences in PROGRESS.md/REPORTING.md entries (paraphrase or wrap in raw);
      run the liquid scan after the FINAL append of a wave, not just mid-wave.
- [ ] Reader-toggle states verified visually per page (Playwright): theme Light/Dark/Auto and
      layout sidebar/tabs exercised in both directions with reload persistence; nav/menus present
      and non-overlapping in every mode; interactive captions/panels update on click (no stale
      "N/A" text). Source-only inspection is not sufficient.
- [ ] Rescan completeness (updater runs): every subproject and section rechecked against its
      README task/deliverables; each section verified filled-in and up to date, or explicitly
      marked not checked/gap in PROGRESS.md.
- [ ] Leaked / unescaped injected JavaScript (doubleagent pass): no raw script IIFE text
      outside `<script>` blocks and balanced script open/close tags on every published page —
      run `check_leaked_js.py` (exit 0) and confirm zero console/page errors on mains.
- [ ] Syntax highlighting visible (doubleagent pass): every published page containing
      `<pre><code>` snippets ships `.tok-*` CSS rules and a highlighter that runs (probe
      computed color of a `.tok-kw` span in BOTH light and dark themes; unstyled spans
      mean the CSS block was swallowed by a nested/bogus selector).
- [ ] Bare URLs linked (doubleagent pass): user-reported class 2026-12-22 (disruptive,
      evolution) — census every published main for `http(s)://` URLs sitting in visible
      text nodes outside `<a>` (script/style excluded); fix at the generator with
      `reader_controls.linkify` (shared, idempotent), never by hand-editing shipped HTML.
- [ ] README ↔ actual-content sync (doubleagent pass): every README's descriptions match what
      actually exists — root README project-table Focus/Boundaries, the cross-project map's
      canonical homes, the standing-backlog statuses, and each subproject README's task/scope —
      flag and fix drift (overstated/understated scope, misplaced ownership, stale status, dead
      relative links). A README that promises content the subproject does not have (or omits a
      topic that exists) is a defect, fixed at the README or by filling the content.
- [ ] Adversarial double-check (doubleagent pass): factual claims re-verified against primary
      sources, staleness (versions/dates/links/tooling) hunted, duplication/ownership drift
      challenged, every shipped page scanned for unescaped generator temp code (placeholder
      tokens, %s/%d format remnants, double-brace / percent-brace template syntax outside
      legitimate CSS/JS,
      __TOKEN__/TODO/FIXME/PLACEHOLDER markers, unconverted evidence-tag markers), presentation
      confirmed tidy/camera-ready at narrow and wide viewports,
      table cells wrapping more than 2 lines checked (widen columns where possible, otherwise
      horizontally-scrollable table with header rows frozen on page scroll — never vertically
      scrolling inside a max-height wrapper), every bubble/scatter chart enumerated by
      circle/point geometry (all SVG/canvas plots, not only hero figures) and de-overlapped, the pass beginning from the checker census (every figure/table/chart/bar
      enumerated per page) and dispositioning EACH enumerated item — sampling never passes an
      enumerable class, every `[not-checked]`/gap cell verified
      intentional (unresolvable here, resolution path recorded — not a leftover placeholder),
      every mentioned file/path (e.g. `notes/*.html`, sibling pages) verified as a working
      relative link at the correct depth, every subpage/mirror verified on the main report
      page's theme (same light/dark mode, palette, typography), and every subpage/mirror
      verified to back-link to the main report page at its own depth, every subproject main page
      verified to back-link to the repository root index, and fixed bars/sidebars hit-tested
      (elementFromPoint, bars shown) for occlusion at narrow/wide widths, theme switchers
      present and persisted (and **no tabs/layout toggle anywhere** — sidebar-only forced),
      **text contrast
      verified in BOTH light and dark themes** (computed foreground/background contrast
      for text elements on every main page in each theme — flag any content text below
      a 2:1 ratio, evaluating gradient backgrounds by their stop colors; a probe that
      only checks the body background changed does NOT pass, since header-scoped white
      rules can otherwise white-out panel/table text in light mode), Jekyll/GitHub Pages
      safety (every mermaid diagram block parses with zero errors via the Mermaid
      parser — semicolons inside labels act as statement terminators, so labels must use
      commas; every figure audited for errors — zero broken images (naturalWidth>0),
      inline and embedded SVGs well-formed/renderable, canvas charts initialized, zero
      console/page/request errors on main pages; front-matter audit — any file carrying
      front matter is fully Liquid-checked
      for balanced tags and valid tokens; tracked-Markdown Liquid scan exit 0; published
      HTML mains and generated mirrors strict-scanned for Liquid sequences, with every hit
      either fixed at its generator or explicitly dispositioned in writing as a static
      no-front-matter file that Jekyll copies verbatim; no new `_config`/front-matter
      regressions), and a concurrent-write
      duplicate audit over every file touched in the run: duplicates left by overlapping or
      interrupted writers (parallel agents, repeated attempts, host edits during a container
      run) — duplicated injected snippets/CSS/init scripts or controls, duplicated
      sections/rows/captions/TOC/catalog/chart items, stray near-duplicate files, diverging
      dated-vs-index copies, duplicated adjacent lines/blocks, interleaved or corrupted
      hunks, and double-appended (rather than regenerated) generator output. The audit is a
      census of all touched files (git status/diff, hash/diff of index vs dated copies,
      per-page counts of controls and ids); each duplicate found is removed via its generator
      with outputs regenerated idempotently before COMPLETE, and a "none found" claim must
      state the census method used; the producing agent
      does not grade its own work.
- [ ] Pre-generator content parity (doubleagent pass, directive 2026-12-27): every
      published main's figures/charts/tables/infographics/headings enumerated against
      the pre-generator baseline tree (the revert commit that restored the
      hand-maintained state — see root DIRECTIVE.md for the current baseline ref);
      nothing missing, nothing duplicated. Duplicate source chapters (same content
      under two filenames) are removed at the sources level and the generator output
      regenerated; the census (per subproject counts baseline vs current) is recorded
      in PROGRESS.md before COMPLETE.
- [ ] Generator + sources completeness, single template (doubleagent pass, directive
      2026-12-27): every published page is created from a generator (no hand-edited
      shipped HTML) and every generator has sources/*.md; inline markdown conversion
      flows through the single shared template (pagegen renderer + reader_controls
      chrome) so a renderer fix applies once repo-wide — per-renderer divergences are
      tracked as consistency debt, not silently accepted.
- [ ] Interactive elements verified in-container (doubleagent pass, directive
      2026-12-27): outlines, infographics, buttons (theme/layout toggle, search,
      figure controls) and javascript (syntax highlighter, charts, calculators)
      exercised in the container browser at 375/1600px in BOTH themes — source-only
      inspection is not sufficient; zero console/page errors on every main.
- [ ] Draft-only publication (policy 2026-12-27): all work and pushes go to `draft`;
      `main` is untouched without explicit user review; `.githooks/pre-commit` enabled
      via `./setup.sh` on every clone; the Jekyll/Liquid check stays green.

Render with Playwright when requested or when rendering cannot otherwise be verified. Check
visual polish, accuracy, citations, numbering, source labels, captions, tables, figures, and
missing required elements. When a test or check fails, fix it honestly; report checks that
remain unrun or failing. Rendering checks do not replace factual verification.

## Research workflow and subagents

- **Checkpoint.** Persist partial results as produced: source notes, references, findings,
  section drafts, tables, figures, output checkpoints, progress log, pending/failed links,
  checked revisions, inferred-vs-documented claims, validation results, and next steps. Write
  output periodically. Never lose work if a step, subagent, or session fails. Use `PROGRESS.md`
  or the subproject progress convention when required.
- **Context hygiene.** Keep raw research out of the orchestrator/main context. Use dedicated
  research, writer, reviewer, or per-project subagents when requested or when work is large;
  return distilled findings. Keep per-agent context within local limits, often 64k tokens;
  reduce context or chunk work on timeouts. Follow any local API timeout strategy. If
  "Context size has been exceeded" errors recur **10 times** in one session/attempt, reduce
  context immediately: checkpoint state to PROGRESS.md at once, switch to tail/grep/head-only
  reads, summarize long tool/checker output instead of ingesting it whole, and delegate large
  audits to bounded subagents; if the pressure persists, end the attempt without COMPLETE so
  the goal loop restarts a fresh session from the PROGRESS.md checkpoint (the host launcher
  also stops an attempt after 10 such errors and restarts it fresh — `--directive-context-limit`,
  default 10, 0 disables).
- **Parallelism.** Run at most **3 subagents at a time**, usually with one main/orchestrator
  agent; queue remaining work and start more as slots free up. Preserve stricter local limits.
  Split independent topics, sources, chapters, sections, repositories, or output parts into
  disjoint assignments; merge at the end. Do not let subagents invent facts. Require source
  URLs, evidence tags or accuracy labels, checked-vs-unverified status, and open questions.
- **Local additions.** Research-output formats, chapter structure, per-chapter artifacts,
  per-paper summaries, per-repository findings, project-specific schemas, vendor checks,
  safety restrictions, scope boundaries, and crosswalks remain in the subproject README and
  apply in addition to this baseline.

## Directive 2026-12-31: cross-project links must target rendered pages

- Links between subprojects (sources and generators) must point at the **rendered page**
  (`../<project>/index.html`, optionally `#anchor`) — never at raw markdown sources
  (`<project>/README.md`, `<project>/sources/NN-*.md`) and never at bare directories
  (`../<project>/`). Raw `.md` targets serve as plain text/downloads to readers; bare
  directory targets depend on server listing behaviour.
- Relative link bases are written for the **rendered** page location (`<project>/index.html`),
  not the source-file location. The evolution generator normalizes `../../` → `../` for
  source-authored paths; do not rely on `../../` elsewhere.
- Internal meta-files (PROGRESS.md) linked from a rendered page must use the correct relative
  depth (`../PROGRESS.md` from a subproject page).
- Applied 2026-12-31: source-level sed pass over all `*/sources/*.md` (README.md link targets
  → index.html); academy/appendix/agentomics generators retargeted; build_index.py project URLs
  → `<project>/index.html`, repository README → GitHub blob.

## Directive 2026-12-31: chapter numbering must be sequential per subproject

- Chapter numbers in H1 titles ("7. Title", "Ch 30 — Title") must form one sequential
  run in source-filename order per subproject: no gaps, no out-of-order or duplicated
  numbers left over from moved chapters.
- Moving a chapter between subprojects means renumbering it into the destination's
  scheme (applied 2026-12-31: academy quantum 16->7 after chapters 7-15/17-19 moved
  to appendix/agentic; agentic trailing chapters 40-44 renumbered to Ch 30-34).
- README chapter-table rows (number + source filename) must stay in sync with the H1s.

## Directive 2026-12-31: source title rule (outline extracts first `^# ` line)

- Every source file must carry its chapter title as a markdown H1 (`# Title`) on the
  first heading line. Do not use a raw HTML `<h1>` for chapter titles: the
  generators' title extraction reads the first `^# ` line of the raw source, so a
  raw-HTML h1 is invisible to the outline (llm ch 1 defect, fixed 2026-12-31).
- Python/code comments starting with `# ` inside fenced blocks are fine as long as
  the markdown H1 comes first in the file.
- Chart.js theme colors resolve at chart creation; the shared reader_controls
  BEHAVIOR watcher refreshes charts on theme toggle (2026-12-31). Keep chart
  scripts guarded with `if(!window.Chart)`.

## Directive 2026-12-31: structural tags in sources (rendering integrity)

- Sources are raw-HTML fragments: never emit structural document tags
  (`<main>`, `</main>`, `<footer>`, `</footer>`) from source content — they
  break out of the page shell (hwaccel 161 shipped a leaked `</main>` that
  stranded 94 sections outside the margin'd container, hiding them behind the
  fixed outline). `pagegen.build()` now strips them defensively, but keep
  sources clean.
- Table wrappers close on their own line: `| … |</div>` glues the closer into
  the last row as a ghost cell (column misalignment). Put `</div>` on the
  following line (101 rows fixed 2026-12-31).
- Code blocks use paired `<pre><code> … </code></pre>`; the legacy
  `<code> … </code></pre>` form is promoted at render time. Raw `<tag>` text
  inside code (e.g. `<iface>`, `<spec>`, `<M, N, K>`) must be escaped as
  `&lt;…&gt;` or the browser eats it as an element.

## Directive 2026-12-31 (doubleagent): uniform sidebar chapter numbering

- Sidebar (outline) chapter entries use the format **`N. Title`** — integer
  chapter number, period, space, then the title. `Ch N —`, `Chapter N —` and
  `Part X —` prefixes are normalized to `N. Title` at nav-build time in
  `pagegen.build()` (and mirrored in the `OUTLINE_FIX_SCRIPT` rebuild path);
  body headings keep their own style.
- Sidebar numbering runs **without visual gaps**: supporting material placed
  between numbered chapters (code samples, ledgers, sub-sections) carries the
  parent's decimal sub-numbers (`3.1`, `3.2`, …). Self-numbered captions
  (e.g. `Table 4.1. …`) are exempt and stay unnumbered. Front matter
  (abstract, executive summary) and back matter (references, tools) stay
  unnumbered.
- Inserted chapters keep their canonical letter suffix until a full renumber
  (`7b. Title`), never `Ch 7b —`.
- Sidebar `<li>` elements must live inside an `<ol>`/`<ul>` with
  `list-style:none` (UA markers render as stray bullets when `<li>` is
  appended directly to `<nav>` — hwaccel/agentic defect 2026-12-31).

## Tracked consistency debt (doubleagent pass 2026-12-31)

- isagent and disruptive build their outlines with per-generator JS/markup
  (`button[data-tab]` tabs / JS-assembled nav) instead of the pagegen `<ol>`
  outline. Behaviour verified working in-container (labels, anchors, no
  occlusion); the divergence is tracked here as debt per the single-template
  directive, not silently accepted.
- agentic-ecosystem sidebar/file numbers: chapter h1 numbers (now 1–36,
  contiguous after the 7b/7c renumber of 2026-12-31) intentionally differ from
  legacy file numbers (`NN-ch-N-...` filenames keep anchors stable); external
  cross-page prose citations use file numbers ("agentic ch. 40") by convention.

## Directive 2027-01-01 (doubleagent): mobile viewport verification

- Every published main (and figure/subpage) is verified at **mobile widths —
  375px primary, 414/768px secondary — in addition to 375/1600 gates**:
  - **No horizontal page overflow**: `documentElement.scrollWidth <= innerWidth`
    at each mobile width (a body-level horizontal scrollbar is a defect even
    when individual tables scroll internally).
  - **Charts** (canvas/SVG plots): each canvas renders with non-zero CSS size,
    stays inside the viewport (no clipped legend/axis labels), and remains
    readable — a chart whose width collapses below ~300px or whose container
    overflows the viewport is widened or wrapped in a horizontally scrollable
    container.
  - **Tables**: every table wider than the viewport sits inside a
    `.tablewrap` with `overflow-x:auto` (scrollable, frozen header per the
    standing rule); a wide table NOT in a scroll wrapper is a FAIL.
  - **Figures/images/SVGs**: bounding box within the viewport width; embeds
    (iframes, animations) sized to fit, not scaled to overflow.
  - **Fixed chrome** (search bar, ai-notice, toggle) never covers content at
    mobile widths (elementFromPoint spot-check).
- The check runs in-container via Playwright as part of the doubleagent pass;
  source-only inspection is not sufficient. Disposition each finding in
  PROGRESS.md before COMPLETE.

## Directive 2027-01-01 (doubleagent): figure and table numbering census

- Every published main is census-checked for **numbered captions** — figures
  (`Figure N…`) and tables (`Table N…`):
  - caption numbers are **sequential and consistent with the chapter's own
    heading number** (a `Table 2.1` under chapter 1 is a defect; caption
    numbers derive from the `N.` in the chapter title, never from file
    position or an internal counter);
  - no orphan **`0.x`** captions (front-matter tables get a plain
    `Table 1`, `Table 2`, … in page order);
  - duplicate numbers (two `Table 4.1` on one page) and gaps in a page's
    caption sequence are defects;
  - the caption census is run per page from the rendered HTML
    (`<b>Table …</b>` / `<b>Figure …</b>` extraction) and each hit is
    dispositioned in PROGRESS.md — sampling never passes an enumerable class.
- Cross-check the same numbers in the outline/sidebars: a chapter whose
  heading number disagrees with its captions (or with its neighbours in the
    sidebar) is fixed at the source heading or the caption generator, never
    by editing shipped HTML.

## Directive 2027-01-01 (doubleagent): knowledge-base exports

- The machine-readable KB exports are generated by `build_kb.py` **from the
  rendered pages** — never hand-edited — and regenerate together with the
  pages after any content change:
  `llms.txt` (root + per project), `<project>/toc.json`,
  `search-index.json`, `<project>/tables/*.csv`, `<project>/references.bib`,
  `<project>/claims.jsonl`, `kb/graph.json`, plus JSON-LD (schema.org WebPage)
  in every page `<head>` (emitted by `reader_controls.inject`).
- doubleagent checks per run: all exports present for every project; every
  export's `generated_at` matches the pages' generation date and `git`
  matches HEAD; **`kb/graph.json` → `stats.broken_links` must be `[]`** and
  no dangling edges (cross-page anchors resolve — pagegen's check-html only
  validates in-page anchors, so this is the cross-page link gate); claims
  counts match the evidence-tag census; no stale export carries an older
  `generated_at` than its index.html.
- Adding a page or moving a chapter requires re-running `build_kb.py` in the
  same wave (anchor moves are how `broken_links` catches stale cross-references).
