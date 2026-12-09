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
| 13. Backend snippet atlas | `docs/snippets.md` + Snippets tab | 🔄 subagent running (ses_da44b7d2effecUV2ESp5XCRd7h) |
| 14. Fused kernels | `docs/snippets.md` "Fused kernels" section | 🔄 same subagent |
| 15. Static analysis | `static-analysis/PROJECT/` trees + `docs/static-analysis.md` + tab | 🔄 C/C++/Rust half DONE (17 projects, 1,955 rows); Python/JS half running (ses_da44a84cfffeK883UqgqnraVKG) |
| agentic-ecosystem Ch 9 | optimization-targets analysis + table | ✅ DONE (10-row table + 3 cards; book re-verified 0 errors; committed 561d966, pushed) |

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
