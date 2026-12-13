# agentic-ecosystem — progress log

Checkpoint log per REPORTING.md ("persist partial results as produced"). Snapshot/generation date:
2026-12-08 (research partials in `research/` dated 2026-12-06; new chapters researched 2026-12-08).

## Pipeline

1. `book-skeleton.html` — 35 section placeholders (part1, ch2–ch29, appA–appF); CSS classes
   (tag-reported/estimate/unverified, chart-wrap, cards, figure-label, mermaid); Chart.js 4.4.7 +
   Mermaid 10 via CDN (CDN explicitly permitted by this project's README); outline sidebar, TTS bar
   with localStorage resume, floating AI-generated notice, detail bar. Dates updated to 2026-12-08.
2. `research/analysis-qwen4-35b-a3b-part{1-2,3-4,5-6}.html` — research partials (evidence-tagged
   findings, source URLs + access dates, open questions). part1-2 was an empty skeleton left by a
   timed-out agent; repopulated 2026-12-08 by the retry agent (18.5 KB).
3. `chapters/*.html` — writer subagent fragments (inner body content only; no `<section>` wrappers;
   duplicate leading `<h2 id>` stripped from 13 fragments so skeleton h2s remain canonical).
4. `assemble.py OUTNAME` — splices fragments into the skeleton → final book.

## Chapter fragment status (2026-12-08) — COMPLETE

All 35 fragments written and well-formed. Final assembly done:
`agentic-rack-MagicNUC-qwen4-35b-a3b-2026-12-08.html` (606 KB, 35/35 fragments, 0 placeholders).

| Fragment | Status | Notes |
|---|---|---|
| part1 | done (34.8 KB) | concept map, control points, forces, concentration risk, physical limits, rack power charts, workload families, stacks copy, TCO teaser, SWOT/scenario copy |
| ch2–ch9 | done | Part I–II retry agent completed all 8 + repopulated research partial; JPMorgan 400+/450+ conflict preserved; unverified items flagged |
| ch10–ch14 | done | from timed-out Part III–IV agent (fragments well-formed, 0 parser errors) |
| ch15, ch18 | written | ch15–17 agent / ch18–20 agent in progress |
| ch16, ch17, ch19, ch20 | pending | running subagents |
| ch21–ch29 | done | from timed-out Part V–VI agent |
| appA–appD | done | from timed-out Part V–VI agent |
| appE | done (main context) | working TCO calculator: 8 inputs, doughnut + line charts, break-even utilization, cost/1M tokens, localStorage save/reset |
| appF | done (main context) | stakeholder user-stories table + reading orders |

All fragments pass an HTMLParser well-formedness check (0 malformed, 0 unclosed) as of 2026-12-08.

## Verification done so far

- Fragment well-formedness: 31/31 clean (html.parser stack check).
- llm report (sibling project): fixed 2.2 KB trailing transcript junk, 3 stray `</strong>`, unclosed
  header/content divs, missing ch1 `</section>`, `grid color:` JS syntax errors (2), div→canvas chart
  containers (2), em-dash-in-numeric-array, fictitious "LLaMA 2 (1.4T)" data point → LLaMA-1 65B.
  Playwright render check: 0 console/page errors, 2 canvases 1024×300, 0 missing anchors.
- hwaccel/index.html render check: 0 errors, 10 tabs switch, 0 missing anchors.
- tensorverify/index.html render check: 0 errors, 0 missing anchors.
- Root index.html regenerated via `REPORT_MODEL="Qwen4 35B A3B" python3 build_index.py` (attribution
  now records the model; date 2026-12-08).

## Next steps

1. ~~Wait for ch16, ch17, ch19, ch20 fragments~~ — DONE 2026-12-08 (all 35 present, 0 malformed).
2. ~~Assemble~~ — DONE: `python3 assemble.py agentic-rack-MagicNUC-qwen4-35b-a3b-2026-12-08.html`
   → 35 fragments applied, 0 placeholders.
3. Render-check the assembled book — DONE, with fixes:
   - **Fixed**: ch17's defensive mermaid re-render (`mermaid.run({querySelector:'pre.mermaid'})` fired
     during parsing, before startOnLoad marked nodes → double-processing → unhandled
     "Uncaught (in promise) #<Object>"). Removed the redundant re-render (startOnLoad covers all 14).
   - **Fixed**: 8 duplicate DOM ids from mermaid-generated node ids shared across diagrams
     (CN/US/EU/CTRL in ch7+ch13; ORCH/SCHED/AUDIT in ch11+ch17; V/C/H/R edge ids in ch19 blocks).
     Renamed node ids in ch13 (→*13), ch17 (→*17), ch19 (w/a namespaces) — visible labels unchanged.
   - **Final state**: 0 pageerrors, 0 console errors, 0 dup ids; 30/30 canvases non-zero;
     14/14 mermaid SVGs; 35 sections; 42 outline links; TTS bar + AI notice present;
     body 389,411 chars. Screenshot: /tmp/opencode/shot-book-final.png.
4. Spot-check evidence tags and figure-label captions in the final book — pending reviewer pass.


## 2026-12-11 — Ch 12 memory tiers: QEMU CXL testbed reference noted

Added pointer under Ch 12 Memory subheadings: QEMU CXL emulation docs
(https://www.qemu.org/docs/master/system/devices/cxl.html) as the functional testbed
reference for CXL-attached memory tiers (single-host emulation only; no coherency or
fabric emulation). Hardware facts remain canonical in aihw.

## 2026-12-11 — chapter back-links + assemble rebasing

All 35 chapter fragments + research analyses now carry a standalone back-link to the
book index (../index.html); assemble.py rebases them to in-book #main links when
assembling and re-applies .tablewrap responsive wrapping by construction (skeleton
lacked it). Book regenerated (35 fragments, 0 placeholders; index copy identical),
parser/back-link audits clean, in-container checker passes the book at 375/1600px.

## 2026-12-12 — topic watch added: MOAT agent-pipeline CUDA→HIP porting (AMD)

Cross-link note added to README.md (Cross-project references section): AMD MOAT
(https://rocm.blogs.amd.com/software-tools-optimization/moat-agent-ports/README.html,
2026-12-11, Jeff Daily; repo https://github.com/AMD-Ecosystem/moat) as a concrete instance of
the role-divided agent pipeline + human PR-approval fence this report's orchestration chapters
discuss. Key verified facts (`reported` — vendor blog, fetched 2026-12-12): five roles (intake,
planner, porter, reviewer, validator); 127 completed CUDA→HIP ports as of 2026-11-30 (587
candidates screened, 179 forks); 119 upstream PRs opened, 38 merged; ~111M agent tokens, 1,992
failed builds; wave64/wave32/Windows validation gates; 93 runtime fault patterns published as the
open moat-cuda-to-rocm skill; ≥70 latent project bugs, 45 ROCm issues, 8 LLVM bugs found.
Canonical kernel/backend home stays hwaccel (docs/drivers.md); this note is the pipeline-pattern
cross-link only. No book chapter regeneration required (note-level only).
