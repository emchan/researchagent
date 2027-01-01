# researchagent

**researchagent — using agents to research how agents work, from agent to LLM to SW to HW
to silicon, and making cross-layer insights along the way.** A set of linked projects that
test how well AI agents can investigate complex technical topics and turn their findings
into self-contained, interactive reports — where the subject of the research is the stack
that does the researching.

**Live site:** [emchan.github.io/researchagent](https://emchan.github.io/researchagent/) — the
published Pages site for all reports below.

## Purpose

The research question is whether an AI agent can gather sources, read code and papers,
synthesize findings, and present them in a polished, navigable report — reliably and at
depth. Each subproject below is one controlled test of that question on a different layer
of the stack.

The stack being introspected, top to bottom: **agent** (loops, tools, memory, evaluation —
`agentic-ecosystem`, `applications`, `disruptive`), **LLM** (architectures, training,
inference — `llm`), **SW** (kernels, serving stacks, formal verification — `hwaccel`,
`tensorverify`), **HW** (accelerators, memory hierarchies, interconnect — `aihw`,
`isagent`), and **silicon** (transistors, systolic arrays, packaging — `aihw`, `isagent`,
with `academy` as the foundation chapters). [Academy](academy/index.html) is the shared
foundation: its Ch. 0, "Anatomy of an agent viewed from each level," is the map; every
other subproject is one level of that anatomy studied in depth, and cross-layer insights
are recorded as they emerge.

## Projects

Ordered along the research flow rather than alphabetically. Each subproject contains its own
`README.md`. The **boundaries** column links sibling projects; the topic → canonical-home
mapping itself lives in the Cross-project map below.

| Project | Focus | Boundaries and cross-references |
| :--- | :--- | :--- |
| **[academy](https://emchan.github.io/researchagent/academy/)** | **Foundation (read first):** Feynman-style basics — computers/CPUs, GPUs/parallelism, numbers/linear algebra, AI/ML, LLMs, kernels/systems, quantum computing, plus hardware memory tagging (appendix ch. 8); deep-dive and hood-open material (pipeline circuits, Vortex internals, compilers, networking/topology, gVisor vs UML, textbook CPUs) lives in the [appendix](appendix/index.html) and the Kernel Academy track in [hwaccel](hwaccel/index.html); the shared prerequisite layer every other subproject builds on. | [hwaccel](hwaccel/index.html) · [isagent](isagent/index.html) · [aihw](aihw/index.html) · [llm](llm/index.html) · [tensorverify](tensorverify/index.html) |
| **[applications](https://emchan.github.io/researchagent/applications/)** | Concrete applications + benchmarks: financial risk analysis, customer support, medical use cases, deep research, hardware design, coding agents, security-bug finding, Terminal-Bench, τ-bench, AgentKernelArena, verification, reliability, and scoring. | [llm](llm/index.html) · [aihw](aihw/index.html) · [hwaccel](hwaccel/index.html) · [tensorverify](tensorverify/index.html) · [agentic-ecosystem](agentic-ecosystem/index.html) |
| **[disruptive](https://emchan.github.io/researchagent/disruptive/)** | Horizon scanning for upcoming trends across frontier-lab GitHub, research papers, Hot Chips, company news, and repo-mentioned vendors; groups findings by timeframe; scores likely impact + industry disruption + confidence; interactive impact-vs-timeframe + disruption chart. | [aihw](aihw/index.html) · [hwaccel](hwaccel/index.html) · [tensorverify](tensorverify/index.html) · [applications](applications/index.html) · [agentic-ecosystem](agentic-ecosystem/index.html) |
| **[evolution](https://emchan.github.io/researchagent/evolution/)** | The grounding layer: for each disruptive path, what must be true at every stack level (compute, memory, interconnect, applications, ecosystem) and where co-optimization can occur. | [disruptive](disruptive/index.html) · [academy](academy/index.html) · [aihw](aihw/index.html) · [hwaccel](hwaccel/index.html) · [tensorverify](tensorverify/index.html) |
| **[llm](https://emchan.github.io/researchagent/llm/)** | Popular LLM architectures and trends: model mechanisms, evolution, timelines, benchmarks, evolution diagrams, and research directions. | [aihw](aihw/index.html) · [hwaccel](hwaccel/index.html) · [agentic-ecosystem](agentic-ecosystem/index.html) |
| **[aihw](https://emchan.github.io/researchagent/aihw/)** | AI hardware itself: systolic arrays, tensor cores, memory controllers, NICs, NUMA, chiplets, multi-die designs, interconnects, packaging, power/thermal, reliability, and vendor hardware manuals. | [hwaccel](hwaccel/index.html) · [tensorverify](tensorverify/index.html) · [agentic-ecosystem](agentic-ecosystem/index.html) |
| **[hwaccel](https://emchan.github.io/researchagent/hwaccel/)** | Real-world hardware acceleration: kernel catalogs, per-project findings, non-CUDA optimization, dependency resolution, call graphs, backend gaps, and repository evidence. | [aihw](aihw/index.html) · [tensorverify](tensorverify/index.html) |
| **[tensorverify](https://emchan.github.io/researchagent/tensorverify/)** | Formal verification of tensor kernels (PTX/SASS and other ISAs): instruction semantics, data movement, fusion, GEMM, coherence, data exclusivity, and cross-hardware applicability. | [hwaccel](hwaccel/index.html) · [aihw](aihw/index.html) · [llm](llm/index.html) · [isagent](isagent/index.html) |
| **[isagent](https://emchan.github.io/researchagent/isagent/)** | ISA deep-dive atlas: master table of ISA components (compute, data movement, synchronization, vector, matrix, memory) across CPU/GPU/ASIC ISAs, per-instruction cheat sheets by family and version through time, cross-ISA equivalents (e.g. MFMA vs WMMA vs WGMMA). | [tensorverify](tensorverify/index.html) · [aihw](aihw/index.html) · [hwaccel](hwaccel/index.html) |
| **[agentic-ecosystem](https://emchan.github.io/researchagent/agentic-ecosystem/)** | Agentic-AI infrastructure and strategy: market forces, workloads, KV/memory, networking, racks/fleets, power/facilities, cost, compliance, vendor strategy, scenarios, and red-teaming. | [llm](llm/index.html) · [aihw](aihw/index.html) · [hwaccel](hwaccel/index.html) · [tensorverify](tensorverify/index.html) |
| **[agentomics](https://emchan.github.io/researchagent/agentomics/)** | **Agentomics — The Economics of the Agentic Economy:** the amalgamation of "the economics of intelligence" — tokenomics (per-token price by provider and use case: RAG, coding, long/short input/output), Agentomics (per-agent, per-sandbox, spot-fleet cost), and the cost of solving problems (per-solved-task cost on SWE-bench, τ-bench, Terminal-Bench; recompute vs cache); plus TCO levers (accelerator memory, CPU density, batching, quantization) that move the price; interactive infographics: accelerator speed-vs-capacity and CPU density-vs-speed. | [agentic-ecosystem](agentic-ecosystem/index.html) · [llm](llm/index.html) · [aihw](aihw/index.html) · [applications](applications/index.html) |
| **[appendix](https://emchan.github.io/researchagent/appendix/)** | Top-level appendix for detailed material moved out of the academy overview track: compilers & optimization/fusion, network topologies (fat tree / dragonfly / torus), gVisor vs User Mode Linux, quantum computing. Chapters moved out of the academy overview track live here whole (no stub copies); academy's README points here. | [academy](academy/index.html) · [disruptive](disruptive/index.html) · [evolution](evolution/index.html) |

## Standing research backlog (requested tasks)

User-requested research tasks are recorded append-only in each subproject's
`README.md` under `## Steering — user directives`. Future updater iterations must
read that section for their subproject and keep every standing item covered;
completed items stay listed with their completion date so coverage is never
silently dropped. Still-open items are tracked in [BACKLOG.md](BACKLOG.md).
Canonical homes:

| Requested task | Canonical home (Steering record) | Status |
| :--- | :--- | :--- |
| Textbook CPU chapter: MIPS + RISC-V encodings, pipeline, extensions | [appendix/README.md](appendix/index.html) ch. 14 (`appendix/sources/14-textbook-cpus-mips-riscv.md`) | covered, standing |
| Textbook open-source GPU chapter: Vortex ISA + execution model | [appendix/README.md](appendix/index.html) ch. 15 (`appendix/sources/15-open-source-gpu-vortex.md`) | covered, standing |
| Agentomics: cross-provider token cost by use case (RAG, coding, long/short I/O), spot-instance cost for agents, recompute cost, cost levers (accelerator memory, CPU density) | [agentomics/README.md](agentomics/index.html) | research started 2026-12-19 |
| Cross-ISA comparison: master component table + equivalents matrix | [isagent/README.md](isagent/index.html) (`sources/02`, `sources/12`) | covered, standing |
| Worked collectives examples (MoE all-to-all, TP, reduce-scatter) | [appendix/README.md](appendix/index.html) (`appendix/sources/09-networking-and-collectives.md`) | done 2026-12-16 |
| `[not-checked]` cell audit against primary vendor docs | [isagent/README.md](isagent/index.html) | OPEN — re-census each regenerate |
| Disruptive deep-dive wave (18 topics: quantization, RL, kernel gen, world models, interp, safety, security, formal verification, co-evolution, heterogeneity, OEMs, CPU design space, architects, analysts, NPUs) | [disruptive/README.md](disruptive/index.html) | done 2026-12-18 |
| Sovereign-infrastructure chapter (Ch 7c) + regulation cluster links | [agentic-ecosystem/README.md](agentic-ecosystem/index.html) | done 2026-12-19, standing |
| Inbound link to `SPIR-V-port-summary.html` from tensorverify | [tensorverify/README.md](tensorverify/index.html) | done 2026-12-19 |
| Table cells must not wrap more than 2 lines (checker WARN class) | repo-wide; doubleagent pass in [REPORTING.md](REPORTING.md) | OPEN |

## Tracked follows

- **Nidhi Chappell** (CVP Azure AI Infrastructure → Global President AI
  Infrastructure, Nscale; ex-Intel AI product strategy): feed log
  [follows/nidhi-chappell.md](follows/nidhi-chappell.md), rescanned monthly by
  an automation job; her cluster-scale/interconnect posts are primary-source
  material for `hwaccel`, `academy` Ch.9, `disruptive`, `isagent`.
- **Artificial Analysis** (independent AI benchmarking org; Intelligence Index,
  Coding Agent Index, Search/Speech arenas; X @ArtificialAnlys; Google profile
  /g/11z_xmm35n): feed log [follows/artificial-analysis.md](follows/artificial-analysis.md),
  rescanned monthly by the same automation job; their indices are the primary
  cross-model benchmark source for `llm`, `hwaccel`, `isagent`, `disruptive`.

## Cross-project map

**Generated repository index:** [index.html](index.html) links to every subproject with its scope,
outline, related-project boundaries, checked-in outputs where available, shared scaffolding, and
a live search box. Regenerate it after changing subproject scope or outlines.

**Suggested flow:** horizon scan in `disruptive` + concrete requirements + benchmarks in
`applications` → model requirements in `llm` → hardware mechanisms in `aihw` → working kernels
and backend coverage in `hwaccel` → correctness in `tensorverify` (ISA lookups in `isagent`) → rack, cluster, economic,
policy, vendor, and strategic implications in `agentic-ecosystem`. Verification can proceed in
parallel once kernels and target instruction sets are known; `agentic-ecosystem` should synthesize
results rather than re-derive them.

Shared topics should have one canonical home and links from sibling projects:

- **Applications + benchmarks:** `applications`; infrastructure + strategy in `agentic-ecosystem`.
- **Upcoming trends + disruption:** `disruptive`; timeframe + impact + disruption + confidence +
  evidence + falsification + recommendations.
- **Hardware mechanisms:** `aihw`; deployment implications in `agentic-ecosystem`.
- **Networking / interconnect:** interconnect mechanisms + comparison in `aihw`; collectives and topology grounding in `academy` (Ch 09, 10) and `hwaccel` (`collectives`, `network-isolation`); how the links evolved in `evolution` (Ch 04); rack/scale-up framing in `agentic-ecosystem`.
- **Kernels and backend coverage:** `hwaccel`; hardware instruction requirements in `aihw`.
- **ISA and formal correctness:** `tensorverify`; ISA deep-dive, master component table, and
  cheat sheets in `isagent`; hardware/programming-model mapping in `aihw`.
- **Cloud/custom-silicon adoption, vendor claims, SWOT, scenarios:** `agentic-ecosystem`, with
  hardware facts checked in `aihw`, not duplicated from vendor marketing.

## How it works

Each subproject contains its own `README.md` that defines the research task and expected
deliverables. Running that prompt produces a self-contained output, typically a single
interactive HTML file with embedded assets.

Each analysis folder publishes that report at its folder root: when a project has no
`index.html`, copy its first generated report HTML to `index.html`. This makes the published
directory URL (for example `/disruptive/`) serve the report instead of a 404, and it lets the
repository index list a checked-in output for every project. (This per-folder `index.html`
report copy is distinct from the root generated `index.html` index above, which
`build_index.py` builds.) To add a subproject: create its folder with a `README.md` defining
the task and deliverables (linking `REPORTING.md`), generate its report HTML, copy the first
report to `<folder>/index.html` if none exists, and add a row to the Projects table.

### Machine-readable knowledge base

The site doubles as a static knowledge base; everything below is generated from
the rendered pages by `build_kb.py` (never hand-edited) and carries
`generated_at` + git provenance:

- `llms.txt` (root and per project) — agent/crawler entry points with chapter maps
- `<project>/toc.json` — heading trees with stable anchors
- `search-index.json` — cross-project chapter index
- `<project>/tables/*.csv` — every rendered table as a dataset
- `<project>/references.bib` — numbered reference sections as BibTeX
- `<project>/claims.jsonl` — evidence-tagged claims (`reported` / `estimate` /
  `unverified` / `not-checked`) with chapter anchors (where the project carries
  evidence-tagged claims; not every project has one)
- `kb/graph.json` — chapters, tables, claims, sources and their relations
  (`partOf`, `linksTo`, `cites`, `inChapter`); `stats.broken_links` must stay empty
- every page carries JSON-LD (schema.org `WebPage`) in `<head>`

## Crosscutting conventions

Shared report scaffolding is canonical in [REPORTING.md](REPORTING.md); every subproject
links to it. Keep repetition only where it is truly crosscutting or adds a local requirement.

**Publication policy (standing policy, user directive 2026-12-27):** the agent commits only
to the `draft` branch — commit and push to `origin/draft` freely, no per-commit approval
needed. `main` is review-gated: never commit to, merge into, or push `main` without explicit
user review and approval first. The pre-commit hook (`.githooks/pre-commit`) blocks direct
commits to `main` (`RESEARCHAGENT_ALLOW_MAIN=1 git commit ...` bypasses it for
user-approved operations). Enable it on any clone or machine by running `./setup.sh`
(Windows: `powershell -File setup.ps1`) — git has no versioned-config mechanism, so this
one-time step is required per clone; it is also set `--global` on the host, and container
agents inherit it because they mount this checkout (its `.git/config` carries the setting).
This replaces the 2026-12-23 "end-of-wave commit/merge/push to main without approval"
policy.
Retain project-specific output, evidence vocabulary, artifact, verification, workflow, and
scope details; stricter local requirements take precedence.

Repeated wording should not mean repeated ownership: link to the canonical project above when
a topic is already covered.

- **Referenced articles → `articles.db`:** the full text of every article referenced across
  the repo is stored in the SQLite database [`articles.db`](articles.db) at the root (table
  `articles`: url, fetch_date, title, authors, keywords, summary, full_text), built with
  Python's `sqlite3` library. Per-article HTML copies were retired in favor of the database.
- **Figures:** adapt to page size, are numbered by section, and are listed in a single
  registry/index view. Tables scroll **horizontally only** — never vertically inside a
  max-height wrapper — with header rows frozen via sticky positioning so they stay visible
  as the reader scrolls down the page —
  [REPORTING.md](REPORTING.md#figures-charts-tables-and-infographics) is canonical
  (reference implementation: the hwaccel report); chart items carry rich mouseover payloads
  and shared-cell bubbles are deterministically de-overlapped.
- **Interactive diagrams:** explicit N/A with reason for untraced combinations, never blank
  (same REPORTING.md section; reference implementation: the hwaccel dispatch swimlane).
- **Back-link every subpage — and test for it:** standalone mirrors and per-section/per-platform
  pages carry a visible link back to the main report page, correct at their own directory depth,
  and every generated subpage is checked for a resolving back-link before publishing (parser
  audit + `researchagent-check-html` in the dev container)
  ([REPORTING.md](REPORTING.md#output-and-document-structure) is canonical; reference
  implementation: the hwaccel HTML mirrors). Subproject main pages likewise back-link to the
  root repository index (`../index.html` from subproject depth).
- **Academy foundation (first):** [`academy`](academy/index.html) is the crosscutting
  prerequisite subproject — it comes first in the project table and the generated
  index, and every subproject README/report header links to the Academy chapters its
  readers should start with. New subprojects must add an Academy-foundation pointer;
  terminology changes must keep the pointer current
  ([academy/README.md](academy/index.html) is canonical).
- **Top-level executive summary: the generated root page (`index.html` via `build_index.py`)
  opens with an executive summary — a clear link and one-line description per subproject, linking
  each project's published page with a relative link (`<slug>/`) rather than an absolute
  Pages/GitHub URL or a checked-in output copy ([REPORTING.md](REPORTING.md#repository-level-index)
  is canonical). Per-project sections may additionally link the GitHub source tree.
- **Published-site links in this README:** link to the live GitHub Pages site
  (`https://emchan.github.io/researchagent/`, per-subproject `.../<slug>/`), not to `github.com`
  repo/tree URLs — README readers should land on the published reports. The generated root
  `index.html` itself keeps relative `<slug>/` links (see above) so it works on Pages, GitHub,
  forks, and local serving alike.
- **Reader themes/layouts:** reports offer selectable Light/Dark/Auto themes and
  sidebar/tab navigation layouts, persisted and shared with subpages (single theme definition
  via CSS variables; default theme is the checker baseline) —
  [REPORTING.md](REPORTING.md#output-and-document-structure) is canonical.
- **Rescan everything on updater runs:** when `researchagent-podman.sh` runs its directive
  (goal-mode) updater, rescan **all** subprojects and sections against their README task and
  deliverables — never assume a previously filled section is still current. Double-check that
  every section is filled in and up to date (or honestly marked `not checked`/gap with what
  would change it), regenerate affected outputs, and record the rescan outcome in PROGRESS.md
  before declaring COMPLETE ([REPORTING.md](REPORTING.md#review-checklist) is canonical).
- **Doubleagent adversarial pass:** before any updater/review run declares COMPLETE, spawn the
  `doubleagent` subagent — an adversarial reviewer whose job is to question everything: re-verify
  factual claims against primary sources (not the repo's own summaries), hunt outdated
  versions/dates/links/tooling, challenge duplication and ownership drift, verify every README's
  descriptions match the actual content (project-table Focus/Boundaries, cross-project-map homes,
  backlog statuses, subproject task/scope — flag overstated scope, stale status, misplaced
  ownership), scan every shipped
  page for unescaped generator temp code (placeholder tokens, %s/%d format remnants, template
  syntax leaking outside legitimate CSS/JS, __TOKEN__/TODO/FIXME markers, unconverted
  evidence-tag markers), and check the result is in tidy, camera-ready order (structure, flow,
  links, formatting at narrow/wide viewports).
  For tables specifically, flag any cell wrapping more than 2 lines: widen the column so the cell
  does not excessively overflow where possible, otherwise make the table scrollable with a
  floating/frozen header. Also verify every `[not-checked]`/gap cell is intentional (a fact that
  could not be checked, with what would resolve it recorded — not a leftover placeholder), every
  mentioned file/path (e.g. `notes/*.html` or a sibling-project page) is a working relative link
  at the correct directory depth rather than bare code text, every subpage/mirror uses the same
  theme (light/dark mode, palette, typography) as its main report page, and every subpage/mirror
  carries a working back-link to its main report page at its own depth. The pass explicitly
  checks that every subproject main page back-links to the repository root index and that fixed
  sidebars/bars do not occlude infographic detail/help elements (Playwright hit-test at
  narrow/wide widths with bars shown; `researchagent-check-html` fails both classes). The
  pass begins from the checker census (every figure/table/chart/bar enumerated per page) and
  dispositions each enumerated item — sampling never passes an enumerable class.
  It also runs a concurrent-write duplicate audit over every file touched in the run:
  duplicated injected controls/snippets/CSS, sections, rows, captions, TOC/catalog entries,
  chart items, stray near-duplicate files, diverging dated-vs-index copies, duplicated
  adjacent blocks, and interleaved hunks left by overlapping or interrupted writers
  (parallel agents, repeated attempts, host edits during a container run) are enumerated,
  removed via generators, and outputs regenerated idempotently; a "none found" claim must
  state the census method used.
  Findings are fixed or
  honestly recorded as gaps in PROGRESS.md; the producing agent does not
  grade its own work ([REPORTING.md](REPORTING.md#review-checklist) is canonical).

## Publishing (GitHub Pages / Jekyll task)

{% raw %}
The site is served by GitHub Pages from `main`, which runs Jekyll over the repository. The
`jekyll-optional-front-matter` plugin renders every `*.md` through Liquid even when the file has
no front matter, so Markdown is code too: a literal `{%` or unterminated `{{` aborts the build
(this already happened once — inline PTX operands like `{%0,%1,%2,%3}` in
`hwaccel/docs/snippets.md` were parsed as a Liquid tag). Checked-in `*.html` is what visitors
actually load; Jekyll still parses the Markdown sources, so a Liquid error fails the whole site.

Run this task before any push, and always before merging `draft` into `main` (user review):

1. **Scan every Markdown file for Liquid syntax** (including `PROGRESS.md` notes, which are also
   rendered): `grep -rn "{%\|{{" --include="*.md" .` — every hit must be a deliberate Liquid
   expression or wrapped in a Liquid raw block (`raw` / `endraw` tags). Also catch malformed
   tokens that are not valid tags at all (e.g. a literal percent-brace pair, which broke the
   build on 2026-12-12): per-file `raw`/`endraw` counts must balance and no `{%`/`{{` may remain
   outside a raw block. In the dev container this whole scan is one command —
   `researchagent-check-liquid` (exit 1 on any breaker) — run it before every push.
2. **Escape literal sequences:** wrap the smallest span that contains the literal, never leave a
   lone `{%` or `{{`; prefer whole-file wrapping for machine-generated atlases such as
   `hwaccel/docs/snippets.md`. When quoting a scan result or error message inside Markdown,
   paraphrase the literal token in words instead of copying it verbatim into prose.
3. **Regenerate after any generator or source edit:** `python3 build_index.py` (root index) and,
   as applicable, `hwaccel/helpers/make_findings_html.py`. Then verify every subpage still
   back-links to its main report page at its own directory depth. Re-run
   `researchagent-check-liquid` after regeneration (generators and agents append to `*.md` logs
   too).
4. **Check the staged set:** `git status --short` must not include junk, session dumps, or
   symlinks.
5. **Push `draft` and watch the build:** a failed Pages build reports the file and line (for example
   `Liquid syntax error (line 5161): Tag '{%' was not properly terminated`); fix and push `draft`
   again. Merging `draft` into `main` happens only after explicit user review.
{% endraw %}

## About the prompts and generated content

- The prompts are human-written and AI-edited.
- Repository content is MIT-licensed (see `LICENSE`).
- Generated-date tag: every generated page carries a `Generated <date>` (or
  `Snapshot <date>` / `Generation date:`) tag in its header or footer meta line.
  The tag is bumped whenever pages are regenerated or reviewed-updated; review all
  mains against their sources whenever content changes.

> [!WARNING]
> All generated pages are AI-generated and may contain mistakes. Verify important claims
> against the cited sources before relying on them.

<!-- TOKEN_LEDGER_START -->
## Token usage & cost (estimates)

Total token usage across the researchagent waves (kept current by
`python3 update_token_ledger.py`; details in [token_ledger.json](token_ledger.json)):

| Category | Tokens |
| --- | ---: |
| Input (context sent to the model) | 1,111,534,028 |
| Output / writing | 7,369,126 |
| Thinking / reasoning | 12,814,556 |
| Error-correction work (proxy: failed/interrupted sessions) | 144,289,755 in / 633,135 out / 1,008,071 think |
| Cache reads (prompt cache) | 1,370,161,589 |

Most of the work ran on **local Qwen4 via LM Studio**, so the real cost was
**electricity only** (~51 h of busy time ≈ ~13 kWh ≈ ~$1.93).
Had the same token volume been bought at popular API list prices it would have
cost roughly $1,928–$2,434 across the three class price points
(Claude Sonnet-class $2,434; GPT-6.2-Sol-class $2,434; Gemini Flash-class $1,928); each class price point carries its source and fetch date in
`token_ledger.json` (sources.api_price_points). Container goal-mode runs are not
recorded in the host OpenCode database, so they are included as a documented
estimate (19 waves × 3 attempts ×
2,500,000 input tokens/attempt).
<!-- TOKEN_LEDGER_END -->
