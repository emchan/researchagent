# hwaccel — progress log

Checkpoint log per REPORTING.md. Snapshot: 2026-12-08/09. New tasks from user commit b41f0ae
("docs: add research analysis tasks"): steps 13 (backend snippet atlas → `snippets.md` + Snippets
tab), 14 (fused-kernel study → snippets.md section), 15 (broad per-project static analysis →
`static-analysis/PROJECT/` + `docs/static-analysis.md` + Static analysis tab). Plus
agentic-ecosystem Ch 9 optimization-targets analysis + `Ch 9 / Optimization-targets table`.

## Pre-existing state (verified)

- `findings.db`: 686 rows, 32 projects, 25 backend values.
- `git-repos` symlink → /mnt/f/git-repos: 44 entries (32 repos + logs/scripts).
- `helpers/make_findings_html.py` runs clean: index.html 2,994 KB, 7 doc panels, exec summary
  (23 kernel families × 14 backends, 19 vendor SWOT blocks).
- Docs present: kernels.md (689 L), findings.md (5,493 L), callgraph.md (233 L), collectives.md,
  drivers.md, authors.md, dependencies.md, academy.md + academy/*.svg, infographic.png/svg,
  software/*.md (32), *.html mirrors.

## New-task status

| Task | Output | Status |
|---|---|---|
| 13. Backend snippet atlas | `docs/snippets.md` + Snippets tab | ✅ DONE (356 KB, 169 snippets, 23 families, 35 repos cited w/ commits; Snippets tab renders 343K chars) |
| 14. Fused kernels | `docs/snippets.md` "Fused kernels" section | ✅ DONE (FUSE-1..12; source/vendor-primitive/compiler/graph/persistent/claimed-only separated; fusion-can-hurt evidence: sycl-tla spills, vLLM TODO) |
| 15. Static analysis | `static-analysis/PROJECT/` trees + aggregate + `static.html` | ✅ DONE (31 projects, 143,761 rows; C/C++ 17 + Python/JS 14; per-project index.html via make_sa_html.py; aggregate in separate static.html per user directive — 25 MB kept out of index.html) |
| 16. Dispatch path | `docs/dispatch.md` + Dispatch-path tab | ✅ DONE (2026-12-10) — `docs/dispatch.md` (+ HTML mirror), Dispatch-path tab in `index.html`, interactive swimlane infographic (14 op×backend chains incl. All-reduce × NCCL/RCCL, SVG lanes + arrows, evidence-status colours, hover citations, click-to-section); CUDA + ROCm chains traced end-to-end for GEMM/attention/convolution; §9 traces NCCL/RCCL cross-machine all-reduce (c10d → enqueue/planner → proxy → ibv_post_send → fabric → completion) with every line citation verified against the clones; 17 clones pinned in `git-repos/` (f691356, ba56a24, 1eb9a9b, 52639fe, defce20, 3a609b0, f20c80c, 0697717, 820495d, 15e8f96, d2bf5f9, bec0283, fbc4b68, 31ee956, 351f33f nccl v2.32.7-1, 57e5868 rccl); closed/binary stages marked honestly |
| agentic-ecosystem Ch 9 | optimization-targets analysis + table | ✅ DONE (10-row table + 3 cards; book re-verified 0 errors; committed 561d966, pushed) |

Step 16 sources cloned 2026-12-10 (shallow, pinned in `git-repos/`, gitignored):
`NVIDIA/open-gpu-kernel-modules` (f691356), `ROCm/ROCR-Runtime` (ba56a24),
`ROCm/clr` hipamd (1eb9a9b) + legacy `ROCclr` (52639fe), `ROCm/rocBLAS` (defce20),
`ROCm/hipBLASLt` (3a609b0), `ROCm/composable_kernel` (f20c80c), `ROCm/MIOpen` (0697717),
`intel/compute-runtime` (820495d), `torvalds/linux` sparse (15e8f96: `amdgpu`/`amdkfd`,
`drivers/accel/*`, `dma-fence`), plus sparse `pytorch` (d2bf5f9), `jax` (bec0283),
`openxla/xla` (fbc4b68), `vllm` (31ee956); collective trace adds `NVIDIA/nccl`
(351f33f, v2.32.7-1) and `ROCm/rccl` (57e5868). The ROCm path
also uses AMD's machine-readable GPU ISA XML + `IsaDecoder` API
(<https://gpuopen.com/machine-readable-isa/>; tools:
<https://github.com/GPUOpen-Tools/isa_spec_manager>) for the ISA-level cross-check; the NVIDIA
path uses the official PTX ISA (<https://docs.nvidia.com/cuda/parallel-thread-execution/index.html>,
PTX ISA 9.5) with instructionsets.com's PTX integer-arithmetic index, Bit-Field Extract
compare, and the PTX-basics tutorial as secondary references (`tensorverify` ISA References
is canonical); `aihw/README.md` holds the canonical source entry. No `docs/dispatch.md`, tab, or findings rows exist until the
task is executed and separately requested.

## Static analysis — Python/JS half (done 2026-12-09)

14 projects scanned via `helpers/sa_py_scan.py` (deterministic, in main context after the
subagent died of context overflow): ascend-pytorch, deepspeed, diffusers, flash-attention, jax,
megatron-lm, mindspore, mlc-llm, sageattention, sglang, tensorflow, tgi, transformers, vllm.
Tools: ruff (whole repo), bandit (whole repo), compileall, node --check (sample), mypy (bounded
subset), secret-pattern git grep (capped 300, redacted). 136,783 + vllm 5,011 rows. Raw outputs
>10 MB gzipped (GitHub GH001 100 MB limit). Per-project trees complete (9 mandated files + raw/
logs/ normalized/ artifacts/). Aggregate: `docs/static-analysis.md` (25 MB) rendered to the
separate **`static.html`** (16 KB, 31-project sortable/filterable summary + tool availability +
severity convention + links to per-project pages) per user directive — the 25 MB aggregate is kept
out of `index.html` (which stays 3.4 MB, 11 tabs + Static analysis link).


## Static analysis — C/C++/Rust half (done 2026-12-09)

17 projects: llama-cpp, cutlass, sycl-compiler, sycl-tla, directml, nccl, rccl, msccl, deep-gemm,
cuda-tile, thunderkittens, megakernels, mlx, openvino, pytorch (bounded aten/c10), tensorrt-llm
(bounded cpp/), linux (DRM/accel classified DRIVER). 1,955 finding rows: high 1,912 (secret-pattern
matches, values [REDACTED], status "reported (unverified; possible false positive)"), medium 38
(gcc warnings), info 5 (node --check ESM-in-CJS false positives, reclassified). gcc -fsyntax-only:
106 files attempted, passes rare (missing CUDA/SYCL/system headers) — recorded as environment-
limited, not code defects. cargo check (nccl4rust): failed offline (cuda-oxide git dep) — recorded,
not faked. NOT run (honest): CUDA/HIP/SYCL/Metal device compilation (no toolchains/GPUs),
clang-tidy/cppcheck/semgrep/CodeQL/shellcheck (not installed), full-tree compilation. Aggregates:
`static-analysis/_partial-cc-cpp-rust.md` (2,026 lines), `_all-findings.json`, `_all-summaries.json`,
`_driver/` scripts. Per-project index.html rendered via `helpers/make_sa_html.py` (25 trees at the
time of writing; re-run after Python/JS half lands).

Open questions from the C/C++ half: linux clone has pre-existing uncommitted changes (dated
2026-12-06, before the run — user work, left untouched); secret-scan capped 300/project (raw
totals kept); nccl4rust needs network/vendored dep for Rust analysis; kernel-device findings
unverifiable without GPU toolchains.

## Execution notes

- Subagent cap 3 concurrent (REPORTING.md). Tasks 13+14 share `snippets.md` (one owner).
- Task 15 split: static-analysis tooling availability probe first, then per-project scans.
- All snippet/finding claims must carry: project, file, revision, URL, access date, evidence tags;
  `no snippet found` / `not checked` / `unverified` recorded honestly; no invented snippets.

## 2026-12-10 — user decision: delete orphaned docs/static-analysis.html (32 MB)

User option 1: `hwaccel/docs/static-analysis.html` (32 MB, 143,782-row full render) was orphaned
(nothing linked to it; duplicated the 31 per-project pages + docs/static-analysis.md source +
findings.db). Removed per user decision (commit 41406af) — deviates from README step 15's
"render docs/static-analysis.html" line by user choice (repo size over that mirror). Row-level
data remains available via static-analysis/<PROJECT>/index.html (sortable/filterable),
findings.csv/json, findings.db, and the docs/static-analysis.md source. Per-project page
footers now link the aggregate as ../static.html (generator fixed + all 31 pages regenerated).
The blob remains in git history (8ec8f55); HEAD no longer carries it.

{% raw %}
## 2026-12-10 — GitHub Pages Liquid error fixed in docs/snippets.md

Pages build failed: `Liquid syntax error (line 5161): Tag '{%' was not properly terminated` — the
NCCL LL snippet contains inline PTX operand syntax `"ld.volatile.global.v4.u32 {%0,%1,%2,%3}, [%4];"`,
and Jekyll (jekyll-optional-front-matter) runs every `docs/*.md` through Liquid. Fix: wrapped the
whole atlas in a Liquid raw block (docs/snippets.md), the only Liquid-tag split in any md
in the repo. `make_findings_html.py` now strips those two marker lines when embedding the same
source into index.html (so the Snippets tab is unchanged), and its docs/*.md→html mirror loop skips
`static-analysis.md` (previously recreated the 32 MB `docs/static-analysis.html` that was
deliberately deleted; now also gitignored).
{% endraw %}

## 2026-12-10 — step 16 extension: NCCL/RCCL cross-machine dispatch trace

Added `docs/dispatch.md` §9 "Collective dispatch across machines: NCCL / RCCL all-reduce"
(same Dispatch-path tab; honest-gaps renumbered §8 → §10) on user request. Traces one
in-place all_reduce end-to-end: PyTorch c10d `ProcessGroupNCCL::all_reduce` → NcclApi →
`ncclAllReduce`/`ncclEnqueueCheck` → ring/tree plan + LL/Simple protocol → `ncclLaunchKernel`
(one launch per channel set) → proxy-thread RDMA progress → stream-event completion back
through `WorkNCCL`. The five boundaries are called out explicitly: GPU↔GPU intra-node
(NVLink/NVSwitch/C2C/PCIe/XGMI), GPU→host/NIC staging (PCIe PATH_P2C, rail aggregation
PATH_PXN, GDR via nv_peermem/DMA-BUF), CPU proxy→NIC doorbell (ibv_post_send — a different
doorbell from the GPU doorbell in §4.1), NIC→fabric-switch→remote-NIC wire (endpoint-only
in source; switch internals not checked), and remote NIC→GPU + kernel completion. RCCL
deltas sourced separately (ncclAllReduce_impl, XGMI-as-NVL topo links, HIP launch by
analogy only). Sources: nccl 351f33fd, rccl 57e58688, pytorch 80de7d1100e (2026-12-10).
Findings rows 705–710 inserted (project=dispatch; backends nccl/rccl); findings.md +
software/dispatch.md re-rendered (710 rows); index.html + dispatch.html mirror regenerated.
No measured numbers; device-kernel inner loops, switch firmware/congestion, and PXN
aggregation detail marked not checked.

## 2026-12-10 — responsive figures + section-based numbering; wider dispatch swimlane

- REPORTING.md (global): added "Responsive sizing — adapt to page size" directive (fluid
  max-width:100%/height:auto or viewBox scaling, aspect ratio preserved, wide diagrams scale
  to a widened container instead of scrolling, narrow+wide viewport checks) and strengthened
  the numbering bullet (generators must enforce per-section counters automatically).
- make_findings_html.py: number_figures() rewritten heading-aware — section from numeric
  heading prefix or data-sec, else h1.h2.h3 ordinals; per-section counters, never
  document-global. Verified: index.html 29 section-numbered figures / 0 global-style;
  academy.html Figure 1.1, 2.1, 3.1... per concept section.
- Dispatch swimlane widened: #dispatch .doc max-width 1200px -> 1720px; SVG fluid
  (width:100%;height:auto, min-width:860px only below 860px viewport as scroll fallback);
  swimlane now carries Figure 0.1 caption (data-sec="0" on its heading).

## 2026-12-10 — NCCL/RCCL chains added to the dispatch swimlane (Dispatch tab)

Per user decision (Dispatch tab over Collectives tab; Collectives keeps the survey +
reciprocal pointer): swimlane extended in place — new lanes "Proxy / transport" (4) and
"NIC / fabric" (7) inserted, existing stage lanes remapped (driver 4->5, hardware 5->6,
completion 6->8, interrupt 7->9, wake-up 8->10); new operation toggle "All-reduce
(collective)" and backend toggles NCCL/RCCL with chains allreduce|nccl (11 stages:
c10d -> ncclAllReduce/enqueue -> ncclLaunchKernel -> plan -> proxyOps -> ibv_post_send ->
collective kernel -> NIC/switch (unchecked) -> stream event -> CQ polling -> WorkNCCL)
and allreduce|rccl (9 stages, HIP launch + completion inferred by ROCm analogy).
Node clicks jump to dispatch.md §9.1/9.2/9.4/9.5/9.6. Collectives §5 now points to
dispatch §9 + Figure 0.1 instead of duplicating the path. Verified: regen, node --check
on the swimlane script, chain-id integrity (all ids defined, lanes 0-10), diff-check clean.

## 2026-12-10 — Infographics tab now lists every infographic in the report

Audit found the tab listed only its 4 dependency/coverage views. It now opens with an
"All infographics in this report" registry (30 rows): the 4 views in place (PNG, lineage
SVG, coverage table, Mermaid source — registry buttons reuse the .iv view toggles), the
framework→library→driver→hardware chain (Executive summary, #driverchain), the dispatch
swimlane Figure 0.1 incl. All-reduce × NCCL/RCCL (Dispatch tab, #dsw), and one row per
Academy concept diagram (24, auto-built in the generator from the rendered Academy panel
heading ids so links always resolve). The chain infographic also gained its missing
caption/number (now Figure 2.1.1 via the SECTION placeholder). Verified: all 27 registry
anchors resolve, placeholder fully replaced, diff-check clean.

## 2026-12-10 — dispatch swimlane rendered as a real flow diagram (browser-verified)

User reported the dispatch swimlane (and its NCCL/RCCL views) "looks more like a PPT than a
flow diagram". Playwright/browser inspection found the cause: the responsive-figure CSS
(`.dsw svg{width:100%}`) squashed the 1868-2000px-wide SVG into the ~863px container
(~2.3x downscale), rendering node labels at ~4.8px and arrows at sub-pixel width — boxes
read as decorative stamps, not a flow. Fixes in make_findings_html.py: swimlane SVG now
renders at natural size (width:auto/height:auto/max-width:none + flex:0 0 auto so flex
doesn't shrink it) inside the horizontal-scroll box; lane labels moved to a sticky HTML
column pinned to the left edge (in-SVG lane <text> removed, PAD 148→16); arrow stroke
1.6→2 (#334155). Verified in browser: SVG 1868x726 natural, nodes 178x52 legible,
scrollable (scrollW 2007 > 863), sticky lane column pinned while panning, GEMM/All-reduce×
NCCL/All-reduce×RCCL views all render as flow diagrams, 0 console errors.

## 2026-12-10 — swimlane shows explicit N/A for undefined operation × backend combinations

Undefined toggle combinations (e.g. NCCL/RCCL with GEMM/attention/convolution/elementwise —
collective libraries have no such chains) previously rendered a blank swimlane. render() now
draws an explicit N/A placeholder (large "N/A" + reason, lane bands/labels retained):
"N/A — NCCL/RCCL is a collective communication library; select the All-reduce operation" for
collective backends, generic "no traced dispatch chain for this operation × backend" otherwise.
Browser-verified: GEMM×NCCL and Attention×RCCL show the collective-specific N/A, All-reduce×CUDA
shows the generic N/A, All-reduce×NCCL still renders its 11-node chain; node --check + chain
integrity clean. Directive generalized to REPORTING.md (Figures: "No blank combinations") and
noted in root README Crosscutting conventions per user request.

## 2026-12-11 — root-README review fixes applied; HTML link audit + mirror/SA link rebasing

Follow-up to the directive review of the root README (review-2026-12-11-root-readme.md):
all suggestions applied to README.md (directives trimmed to pointer bullets, Boundaries
column reduced to links, relative project links, intro/Purpose differentiated, duplicate
prompt-location statement removed, two index.html concepts distinguished, subproject
checklist added, About section renamed + LICENSE line).

HTML audit of all 262 tracked .html files (parser: tag balance, duplicate ids, unresolved
anchors, missing local targets) found systematic broken relative links in generated mirrors:
docs/*.html and docs/software/*.html links authored for hwaccel/ depth, and static-analysis
per-project pages authored for static-analysis/ depth. Fixed at the generators:
rebase_relative_links() in make_findings_html.py (mirror loop) and make_sa_html.py (page
write; footer literals corrected to ../../../REPORTING.md + ../../static.html), resolving
each relative URL against [page dir, hwaccel/docs, hwaccel, repo root]. Also fixed the
snippets.md placeholder cell `kernel[grid](...)` that rendered as a bogus docs/... link.
Result on the 154 generated/report files: dup ids 0, unresolved anchors 0, tag errors 0,
bad local links 332 -> 4 (remaining: stale .infographic/compose.html hm_trim.png build
artifact, one copied Ascend docs path in findings data, one snapshot link in
llm/example-outputs — all archival/stale, flagged in the report, left untouched).
tensorverify index/findings ../notes|references links also corrected (off-by-one level).
Regenerated: hwaccel index.html + mirrors, 31 static-analysis pages, root index.html.

## 2026-12-11 — container gains Playwright render checker; remaining HTML links + narrow-viewport overflow fixed

- researchagent-podman.sh: image now includes Playwright (Python, optional
  RESEARCHAGENT_PLAYWRIGHT_VERSION pin) + bundled Chromium (/ms-playwright) and a baked-in
  `researchagent-check-html` checker (console/page errors, duplicate ids, unresolved
  anchors, horizontal overflow at 375px+1600px viewports, optional screenshots). Real build
  verified (Chromium headless shell downloaded, import OK); checker smoke-tested in-container.
- Remaining audit links fixed: stale hwaccel/docs/.infographic/compose.html removed (referenced
  deleted hm_trim.png intermediate; recoverable from git history); llm example-outputs README
  link corrected to ../README.md; mirror generator's docs/*.md code-span link rewrite now
  requires the target to exist (fixes the bogus docs/zh/... Ascend path link in findings mirrors).
- Formatting issues found by the new checker at 375px and fixed per the responsive directive:
  wide tables in hwaccel (doc tables, findings grid, exec-summary tables, coverage table) and
  in tensorverify/agentic/applications/disruptive/aihw/llm static reports now sit in contained
  .tablewrap scroll containers; long unbreakable inline code paths and slash-joined prose tokens
  overflow page width — fixed with overflow-wrap:anywhere at container level (.doc/body;
  pre exempt, pre scrolls internally); llm grid blowout fixed with .content-area{min-width:0}.
  Checker offenders exclude tablewrap/pre descendants (contained overflow is by design).
  Final state: all 12 main entry pages pass the checker at 375px and 1600px (exit 0);
  parser audit of generated files: 0 dup ids / 0 unresolved anchors / 0 tag errors / 0 bad links.

## 2026-12-11 — dispatch §9.9: other collectives/variants noted

Added §9.9 variants table to docs/dispatch.md (all-reduce remains the only stage-by-stage
trace): reduce-scatter/all-gather (ring phases, same boundaries), broadcast/reduce (root
trees), send/recv (same enqueue entry, pairwise proxy-progressed execution — detail inferred,
not line-traced), all-to-all/-v (ncclAlltoAll nccl.h.in:648 in both NCCL and RCCL; DeepEP
specialised transport cross-ref collectives.md §4), barrier (no library entry point —
framework-built from all-reduce/broadcast), NVLS/CollNet/symmetric variants (fabric becomes
compute site; vendor-doc-only), grouped already covered §9.1-9.2. Findings row 711 added;
index + dispatch mirror regenerated; in-container checker passes both files (exit 0).

## 2026-12-11 — mirror back-links (REPORTING.md subpage directive)

Per new REPORTING.md directive (every subpage back-links to the main report page),
make_findings_html.py mirrors now emit a depth-relative "← Back to main report" header
(docs/*.html → ../index.html, docs/software/*.html → ../../index.html). Verified by
regeneration + parser audit (still 0 bad links) and in-container checker on mirrors.
Also registered the new isagent subproject in the root index (build_index.py).

## 2026-12-11 — step 13 MoE family: SSD/NVMe expert-streaming check added

Prompt-level addition only (no findings rows): step 13 Grouped/MoE GEMM bullet now also
asks for SSD/NVMe-resident expert streaming evidence where source-present (serving-stack
offload paths, GPU-direct storage, expert caching), else `not checked`. Prior coverage audit:
collectives.md §4 covers DeepEP GPU-GPU dispatch/combine; no SSD/NVMe expert-streaming
findings existed (kernels.md "ssd" hits are kernel names). Technique home: llm; economics:
agentic-ecosystem memory tiers.

## 2026-12-11 — UVM/HMM memory management now covered (drivers.md section + dispatch §3.4)

Audit: aihw already catalogues UVM/HMM thoroughly (page sizes, Linux HMM internals ref,
ROCm unified-memory docs); hwaccel had only device/API table rows. Added canonical
mechanism section to docs/drivers.md ("Unified / heterogeneous memory management —
NVIDIA UVM and Linux HMM (AMD)": UVA/managed faults/advise/prefetch, vendor-doc-only
kernel internals; HMM core hmm_range_fault/migrate_vma, amdgpu_hmm_register
amdgpu_hmm.c:130/:202 in linux 15e8f96, ROCm SVM Vega+/CDNA2 XNACK; comparison table)
and dispatch.md §3.4 (memory-stage variants: submission unchanged, residency differs).
Regenerated; parser audit still 0 problems; in-container checker passes index/dispatch/
drivers mirrors. tensorverify aihw bullet now names managed-memory migration/coherence
semantics; isagent memory-ops scope notes UVM/HMM as driver-level cross-ref.

## 2026-12-11 — AMD ROCm Programming Guide noted in drivers.md

AMD ROCm/HIP subsection intro now links the official AMD ROCm Programming Guide
(handbook v10.2.0, rocm-handbook.amd.com/projects/amd-rocm-programming-guide) alongside
ROCm/Instinct docs — HIP programming model, runtime/memory management, graphs.
Canonical cataloguing in aihw; tensorverify ISA References notes it too.

## 2026-12-11 — QEMU CXL emulation noted in drivers.md UVM/HMM section

Added emulation/testbed pointer (QEMU CXL device model: CXL 2.0+ hosts/switches/Type 3,
CFMW/HDM interleaving) after the UVM-vs-HMM comparison table: single-host functional
emulation only (no coherency/fabric emulation), useful for driver/software bring-up of
host-managed memory paths, not hardware coherence evidence. Canonical refs in aihw.

## 2026-12-12T00:00:00Z — isagent back-link (additive)
- Added an isagent entry to README.md "Shared scaffolding" (additive; no existing content
  changed): hwaccel remains canonical for real kernel usage and dispatch evidence per backend;
  isagent cheat sheets cite hwaccel snippets/kernels where a family is actually used, instead of
  restating them.
- Back-link: isagent report published at ../isagent/index.html (isagent-qwen4-35B-A3B-2026-12-12.html).

## 2026-12-12 09:20 UTC — doubleagent-pass clarification: "9 doc panels" vs 11 docs HTML files
- make_findings_html.py's stdout count "9 doc panels" is its embedded tab-panel list (kernels,
  collectives, drivers, dispatch, academy, authors, dependencies, callgraph, snippets). The
  docs/ folder additionally carries findings.html + infographic.html, which are mirror copies of
  findings.md / infographic.md written by the same mirror loop and linked from the report but
  embedded via separate mechanisms (findings table tab / infographic tab). Not a back-link or
  duplication defect; consistency note only. (hwaccel/docs/software/*.html mirrors likewise
  exist as 33 sibling mirrors.)
- 2026-12-22 (host): research note docs/network-isolation.md (NVIDIA Grace/Vera host CPU +
  BlueField DPU container-level network isolation: modes of operation, ECPF/representors,
  SF-per-pod via DPF/Multus, per-VPC VRF/VNI HBN, OVS-DOCA/Astra, offload economics);
  wired as a hwaccel index doc panel (make_findings_html.py docs list + tab_ids); index regenerated.
- 2026-12-22 (host): research note docs/container-agent-path.md (containerized secure agent
  path CPU→NIC→GPU: sandbox substrates runc/gVisor/Kata/Firecracker/CoCo, CVM+attestation,
  DPU/eBPF container egress, GPU CC bounce buffers vs TDISP/IDE, PPCIe vs NVLink-encrypted
  multi-GPU, composite attestation key release); wired as hwaccel index panel; index regenerated;
  cross-linked with network-isolation.md.
- 2026-12-22 (host): research note docs/hygon-xpu.md (Hygon x86 CPUs + DCU/深算 accelerator
  line: DCU-4G S4000 specs, HSL/HySwitch interconnect, DTK/DAS/DAP stack, migration cost vs
  Ascend/Cambricon, ecosystem); wired as hwaccel index panel; index regenerated.
- 2026-12-22 (host): research note docs/dpu-ipu-nic-containers.md (BlueField vs Intel IPU vs AMD
  Pensando NICs for agentic containers: three deployment models; BF modes/SF/DPF/HBN; IPU E2000
  P4 Calico offload + DPU Operator/OPI; AMD Pollara AINIC + Network Operator Host-Device CNI +
  Elba enforcer); wired as hwaccel index panel; index regenerated.
- 2026-12-22 (host): research note docs/containerization-open-problems.md (open problems in
  agentic containerization; non-isolation container benefits; snapshot-vs-race verdict:
  state debugging + fork/join substrate, not interleaving replay); wired as hwaccel index panel;
  index regenerated.
- 2026-12-22 (host): research note docs/hw-dependent-bugs-agent-discovery.md (hardware-conditional
  bug taxonomy: rounding/errata/alignment/timing/offload/simulator/miscompile; agent discovery
  mechanisms: HeteroBugDetect, SearchSYS, ISAAC, StepStone, FuzzGPU/cuFuzz, DiffSpec, swarms;
  practical discovery recipe for this repo's workloads); wired as hwaccel index panel; index
  regenerated.
- 2026-12-23 (host): new doc panel training-collapse-hardware-causes.md — hardware reasons a
  run dies/diverges: Llama 3 405B census (466 interruptions/54d, 419 unexpected, 78% hardware,
  17.3%/GPU-year floor, MegaScale stragglers); numerics/rounding (attention entropy collapse,
  BF16 FlashAttention gradient blow-up + broken row-sum conservation, MX-format multiplicative
  gradient bias, quantization time-bomb spikes, fp16 loss-scaler overflow); SDC (AEGIS 35M
  GPU-hours 18 incidents/13 GPUs/0.86% overhead, only 3/18 observable; SDCHUNTER aging +
  data-dependent + unit-specific, microbenchmarks miss >60%; PinDrop 0.035% lifetime; Meta
  Fleetscanner/Ripple/Hardware Sentinel; SpareTrain DMR 3-14%; AWS check-boundary table);
  communication failures (NCCL watchdog catch-all, vendor err 249 flapping vs 129 retry
  exhaustion + 3-bit NCCL_IB_RETRY_CNT truncation, dataloader starvation most common, ECN/PFC
  mismatch hangs-under-load, flight recorder, stragglers, NVLink load/store stalls with no error
  code); thermal/power/voltage droop/cosmic rays; collapse taxonomy table; index regenerated
  (15 doc panels), gate 0 FAIL.
