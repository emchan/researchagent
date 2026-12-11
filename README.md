# researchagent

Experiments in autonomous deep research: a set of projects that test how well AI agents
can investigate complex technical topics and turn their findings into self-contained,
interactive reports.

## Purpose

The goal is to probe the current limits of agentic deep research: can an AI agent gather
sources, read code and papers, synthesize findings, and present them in a polished,
navigable report — reliably and at depth?

## Projects

Ordered along the research flow rather than alphabetically. Each subproject contains its own
`README.md`; the **boundaries** column identifies the canonical home for shared topics and points
to sibling projects instead of repeating their full scope.

| Project | Focus | Boundaries and cross-references |
| :--- | :--- | :--- |
| **[applications](https://emchan.github.io/researchagent/applications/)** | Concrete applications + benchmarks: financial risk analysis, customer support, medical use cases, deep research, hardware design, coding agents, security-bug finding, Terminal-Bench, τ-bench, AgentKernelArena, verification, reliability, and scoring. | Canonical application/benchmark layer; connect [llm](llm/README.md), [aihw](aihw/README.md), [hwaccel](hwaccel/README.md), [tensorverify](tensorverify/README.md), and [agentic-ecosystem](agentic-ecosystem/README.md). |
| **[disruptive](https://emchan.github.io/researchagent/disruptive/)** | Horizon scanning for upcoming trends across frontier-lab GitHub, research papers, Hot Chips, company news, and repo-mentioned vendors; groups findings by timeframe; scores likely impact + industry disruption + confidence; interactive impact-vs-timeframe + disruption chart. | Canonical disruption/trends layer; verify hardware in [aihw](aihw/README.md), kernels in [hwaccel](hwaccel/README.md), verification in [tensorverify](tensorverify/README.md), applications + benchmarks in [applications](applications/README.md), and deployment + strategy in [agentic-ecosystem](agentic-ecosystem/README.md). |
| **[llm](https://emchan.github.io/researchagent/llm/)** | Popular LLM architectures and trends: model mechanisms, evolution, timelines, benchmarks, evolution diagrams, and research directions. | Model layer; use [aihw](aihw/README.md) for hardware, [hwaccel](hwaccel/README.md) for kernels, and [agentic-ecosystem](agentic-ecosystem/README.md) for deployment. |
| **[aihw](https://emchan.github.io/researchagent/aihw/)** | AI hardware itself: systolic arrays, tensor cores, memory controllers, NICs, NUMA, chiplets, multi-die designs, interconnects, packaging, power/thermal, reliability, and vendor hardware manuals. | Canonical hardware layer; map mechanisms to [hwaccel](hwaccel/README.md) kernels, [tensorverify](tensorverify/README.md) verification, and [agentic-ecosystem](agentic-ecosystem/README.md) deployment. |
| **[hwaccel](https://emchan.github.io/researchagent/hwaccel/)** | Real-world hardware acceleration: kernel catalogs, per-project findings, non-CUDA optimization, dependency resolution, call graphs, backend gaps, and repository evidence. | Canonical software/kernel layer; take hardware details from [aihw](aihw/README.md) and correctness methods from [tensorverify](tensorverify/README.md). |
| **[tensorverify](https://emchan.github.io/researchagent/tensorverify/)** | Formal verification of tensor kernels (PTX/SASS and other ISAs): instruction semantics, data movement, fusion, GEMM, coherence, data exclusivity, and cross-hardware applicability. | Canonical verification layer; connect testing in [hwaccel](hwaccel/README.md), hardware targets in [aihw](aihw/README.md), and tensor workloads in [llm](llm/README.md). |
| **[agentic-ecosystem](https://emchan.github.io/researchagent/agentic-ecosystem/)** | Agentic-AI infrastructure and strategy: market forces, workloads, KV/memory, networking, racks/fleets, power/facilities, cost, compliance, vendor strategy, scenarios, and red-teaming. | Synthesis/deployment layer; cross-reference [llm](llm/README.md), [aihw](aihw/README.md), [hwaccel](hwaccel/README.md), and [tensorverify](tensorverify/README.md). |

## Cross-project map

**Generated repository index:** [index.html](index.html) links to every subproject with its scope,
outline, related-project boundaries, checked-in outputs where available, shared scaffolding, and
a live search box. Regenerate it after changing subproject scope or outlines.

**Suggested flow:** horizon scan in `disruptive` + concrete requirements + benchmarks in
`applications` → model requirements in `llm` → hardware mechanisms in `aihw` → working kernels
and backend coverage in `hwaccel` → correctness in `tensorverify` → rack, cluster, economic,
policy, vendor, and strategic implications in `agentic-ecosystem`. Verification can proceed in
parallel once kernels and target instruction sets are known; `agentic-ecosystem` should synthesize
results rather than re-derive them.

Shared topics should have one canonical home and links from sibling projects:

- **Applications + benchmarks:** `applications`; infrastructure + strategy in `agentic-ecosystem`.
- **Upcoming trends + disruption:** `disruptive`; timeframe + impact + disruption + confidence +
  evidence + falsification + recommendations.
- **Hardware mechanisms:** `aihw`; deployment implications in `agentic-ecosystem`.
- **Kernels and backend coverage:** `hwaccel`; hardware instruction requirements in `aihw`.
- **ISA and formal correctness:** `tensorverify`; hardware/programming-model mapping in `aihw`.
- **Cloud/custom-silicon adoption, vendor claims, SWOT, scenarios:** `agentic-ecosystem`, with
  hardware facts checked in `aihw`, not duplicated from vendor marketing.

## How it works

Each subproject contains its own `README.md` that defines the research task and expected
deliverables. Running that prompt produces a self-contained output, typically a single
interactive HTML file with embedded assets.

Each analysis folder publishes that report at its folder root: when a project has no
`index.html`, copy its first generated report HTML to `index.html`. This makes the published
directory URL (for example `/disruptive/`) serve the report instead of a 404, and it lets the
repository index list a checked-in output for every project.

### Crosscutting conventions

Shared report scaffolding is canonical in [REPORTING.md](REPORTING.md); every subproject
links to it. Keep repetition only where it is truly crosscutting or adds a local requirement.
Retain project-specific output, evidence vocabulary, artifact, verification, workflow, and
scope details; stricter local requirements take precedence.

Repeated wording should not mean repeated ownership: link to the canonical project above when
a topic is already covered.

**Figures adapt to page size and are numbered by section (global directive).** Every figure,
chart, and infographic must fluidly adapt to the page/container size at all viewports —
`max-width: 100%` with preserved aspect ratio (or SVG `viewBox` scaling), wide diagrams scaling
to a widened/full-width container rather than clipping or overflowing — and every figure, table,
code block, and infographic must carry a caption numbered **by the section it appears in**
(per-section counters enforced by the generator, never document-global sequential numbering).
Single-report generators should also list every infographic in one index/registry view (e.g. an
Infographics tab) with deep links to each. Canonical text and verification checks (narrow
~375px and wide ≥1600px viewports): [REPORTING.md — Figures, charts, tables, and
infographics](REPORTING.md#figures-charts-tables-and-infographics).

**Interactive diagrams must say N/A, never blank (global directive).** When an interactive figure
offers toggles/filters/tabs (e.g. operation × backend) and the selected combination has no traced
or data-backed result, render an explicit **N/A** placeholder with the reason — e.g. “N/A — NCCL
is a collective communication library; select the All-reduce operation” — instead of a blank/empty
diagram, keeping labels/legends visible. Reference implementation: the hwaccel dispatch swimlane;
canonical text: [REPORTING.md — Figures, charts, tables, and
infographics](REPORTING.md#figures-charts-tables-and-infographics).

## Publishing (GitHub Pages / Jekyll task)

{% raw %}
The site is served by GitHub Pages from `main`, which runs Jekyll over the repository. The
`jekyll-optional-front-matter` plugin renders every `*.md` through Liquid even when the file has
no front matter, so Markdown is code too: a literal `{%` or unterminated `{{` aborts the build
(this already happened once — inline PTX operands like `{%0,%1,%2,%3}` in
`hwaccel/docs/snippets.md` were parsed as a Liquid tag). Checked-in `*.html` is what visitors
actually load; Jekyll still parses the Markdown sources, so a Liquid error fails the whole site.

Run this task before pushing to `main`:

1. **Scan every Markdown file for Liquid syntax** (including `PROGRESS.md` notes, which are also
   rendered): `grep -rn "{%\|{{" --include="*.md" .` — every hit must be a deliberate Liquid
   expression or wrapped in a Liquid raw block (`raw` / `endraw` tags).
2. **Escape literal sequences:** wrap the smallest span that contains the literal, never leave a
   lone `{%` or `{{`; prefer whole-file wrapping for machine-generated atlases such as
   `hwaccel/docs/snippets.md`.
3. **Regenerate after any generator or source edit:** `python3 build_index.py` (root index) and,
   as applicable, `hwaccel/helpers/make_findings_html.py`, `hwaccel/helpers/make_sa_html.py`,
   `hwaccel/helpers/make_static_html.py`.
4. **Check the staged set:** `git status --short` must not include junk, session dumps, symlinks,
   or `hwaccel/docs/static-analysis.html` (deliberately untracked — see `.gitignore`).
5. **Push and watch the build:** a failed Pages build reports the file and line (for example
   `Liquid syntax error (line 5161): Tag '{%' was not properly terminated`); fix and push again
   before merging `draft` into `main`.
{% endraw %}

## About the prompts

- Prompts live in the `README.md` of each project.
- They are human-written and AI-edited.

> [!WARNING]
> All generated pages are AI-generated and may contain mistakes. Verify important claims
> against the cited sources before relying on them.
