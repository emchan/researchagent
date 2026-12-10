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
| 16. Dispatch path | `docs/dispatch.md` + Dispatch-path tab | ✅ DONE (2026-12-10) — `docs/dispatch.md` (+ HTML mirror), Dispatch-path tab in `index.html`, interactive swimlane infographic (12 op×backend chains, SVG lanes + arrows, evidence-status colours, hover citations, click-to-section); CUDA + ROCm chains traced end-to-end for GEMM/attention/convolution; 15 clones pinned in `git-repos/` (f691356, ba56a24, 1eb9a9b, 52639fe, defce20, 3a609b0, f20c80c, 0697717, 820495d, 15e8f96, d2bf5f9, bec0283, fbc4b68, 31ee956); closed/binary stages marked honestly |
| agentic-ecosystem Ch 9 | optimization-targets analysis + table | ✅ DONE (10-row table + 3 cards; book re-verified 0 errors; committed 561d966, pushed) |

Step 16 sources cloned 2026-12-10 (shallow, pinned in `git-repos/`, gitignored):
`NVIDIA/open-gpu-kernel-modules` (f691356), `ROCm/ROCR-Runtime` (ba56a24),
`ROCm/clr` hipamd (1eb9a9b) + legacy `ROCclr` (52639fe), `ROCm/rocBLAS` (defce20),
`ROCm/hipBLASLt` (3a609b0), `ROCm/composable_kernel` (f20c80c), `ROCm/MIOpen` (0697717),
`intel/compute-runtime` (820495d), `torvalds/linux` sparse (15e8f96: `amdgpu`/`amdkfd`,
`drivers/accel/*`, `dma-fence`), plus sparse `pytorch` (d2bf5f9), `jax` (bec0283),
`openxla/xla` (fbc4b68), `vllm` (31ee956). The ROCm path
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
