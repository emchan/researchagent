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

## 2026-12-19 — TCO calculator garbage-result fix (user-reported; localStorage hardening)

User report: on the published GitHub Pages site the Appendix E / TCO calculator showed
garbage results ($0, —, absurd magnitudes) in the user's browser while clean profiles
showed correct defaults. Root cause: the calculator's `restore()` accepted ANY finite
number stored under `agenticRack.tcoCalc.v1`, so stale entries from older calculator
iterations (different units/semantics, e.g. capex in raw dollars, zeroed fields) were
replayed into every result cell on every load. Fix, applied identically to the source
(`chapters/appE.html`) and both generated/published copies (`index.html`,
`agentic-rack-MagicNUC-qwen4-35B-A3B-2026-12-08.html`):
storage key bumped `tcoCalc.v1` -> `tcoCalc.v2` (orphans stale entries) plus per-field
`BOUNDS` validation in `restore()` (out-of-range values fall back to defaults per field).
Verified in-browser: planted garbage under both keys -> page loads with defaults for
out-of-range fields, in-range values kept, 0 console errors; input/recompute/reset/save
re-verified.

Pipeline caveat discovered while regenerating: `rebuild_index.py` output is NOT the
committed `index.html` — the committed file carries extra baked host fixes
(`ra-palette-align`, `ra-font-consistency`, tablewrap scripts, back-link rewrite) that
exist only in `index.html` and not in `book-skeleton.html`/`chapters/`. Regenerating
from sources drops/reorders them. Patch `index.html` surgically; do not blind-regenerate.

## 2026-12-19 — Added Ch 7b: multi-datacenter KV caching & data placement under regulation (user request)

New chapter `ch7b` inserted between ch7 (compliance by region) and ch8: sources in
`chapters/ch7b.html` + `book-skeleton.html`; published section inserted directly into
`index.html` (body + one table-wrap script, palette style left to the single global block).
Contents: why KV cache blocks are user data at rest (transfer/retention/erasure exposure);
regulation→cache-topology consequence table (GDPR Ch. V, PIPL/DSL, HIPAA/BAA, PCI,
sovereign/air-gap, erasure rights, TTL); recurring design consequences (jurisdiction-scoped
pools, placement-aware routing, content-light keys, crypto-erasure propagation, TTL alignment);
mermaid flow of jurisdiction-scoped pools; open questions; takeaways. Cross-links:
`../applications/index.html#compliance-regulation-design` and in-book `#tco-calc`; the
applications residency bullet now links back to `#ch7b` (both applications copies).
Verified: gate 0 FAIL (wrap WARN class only), no duplicate ids, outline picks up Ch 7b,
0 console errors.

NOTE (open item): `rebuild_index.py` no longer reproduces the committed `index.html` from
sources — the committed output carries host-side additions that exist only in it (the App E
TCO calculator script, deduped ra-twrap/wrapfix/stickhead/font-consistency blocks). A rebuild
from sources drops those. Fix by folding the host-side blocks back into the chapter sources
(appE/ch7 etc.) or by making the pipeline post-process them; until then edit `index.html`
directly and keep sources in sync by hand.

## 2026-12-19 — Added Ch 7c: sovereign AI infrastructure deltas (user request)

New chapter `ch7c` inserted after Ch 7b (regulation cluster): sources in
`chapters/ch7c.html` + `book-skeleton.html`; published section inserted directly into
`index.html` (pipeline divergence open item still applies: rebuild_index.py drops
host-side dedupe blocks, so index.html is edited by hand and sources kept in sync).
Contents: what sovereignty commits a stack to (residency as scheduling dimension,
trust boundaries as hardware features); hardware-delta table by layer (site/facility,
TEE compute, memory/cache, egress network, storage/keys, attestation roots);
software-delta table by layer (placement, control plane, compliance-as-code,
provenance/audit, CC runtime, key management, model strategy, egress/DLP); what
changes in the reference racks (residency-pinned pod, TEE node, air-gapped profile,
egress-gated leaf, key-custody unit); cost consequences (duplication multiplier stack,
cross-ref App E calculator); open questions + takeaways. Cross-links: pointer sentences
added at the end of Ch 7, Ch 7b, Ch 11 (sources + published); Ch 7c links to #tco-calc.
Verified: gate 0 FAIL (wrap WARN class only), no duplicate ids, no unresolved anchors.
- 2026-12-22 (host): added Ch 8 subsection "Who rents from SpaceX" (Starlink/Starshield/
  launch renters with 2026 sources: AA/Lufthansa/Vietjet aviation, Angelicoussis/Maersk
  maritime, Starshield+NRO+COMSUBLANT government, SoftBank/NTT/Spark mobile, NASA CCtCap +
  391-operator rideshare census); rebuilt index.html via rebuild_index.py.
- 2026-12-22 (host): Ch 20 harness census gains "Container lifecycle" column
  (per-task ephemeral vs long-running session container): OpenHands = long-running per
  conversation w/ idle-TTL+resume; SWE-agent/Terminal-Bench = short-lived per task/trial;
  Codex CLI cloud = ephemeral per task; Claude Code cloud = session VM; rest n/a.
- 2026-12-22 (host): appendix E TCO calculator moved to agentomics/tco-calculator.html (cost model
  ownership); appE chapter replaced with pointer stub keeping the appendix sequence/anchors.
