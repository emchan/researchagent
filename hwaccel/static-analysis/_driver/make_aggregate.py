#!/usr/bin/env python3
"""Build the partial aggregate _partial-cc-cpp-rust.md from per-project outputs."""
import json, os, csv

OUT = "/mnt/f/researchagent/hwaccel/static-analysis"
PROJECTS = ["llama-cpp", "cutlass", "sycl-compiler", "sycl-tla", "directml",
            "nccl", "rccl", "msccl", "deep-gemm", "cuda-tile", "thunderkittens",
            "megakernels", "mlx", "openvino", "pytorch", "tensorrt-llm", "linux"]
TODAY = "2026-12-09"

summaries = {}
findings = []
for p in PROJECTS:
    with open(os.path.join(OUT, p, "summary.json")) as fh:
        summaries[p] = json.load(fh)
    with open(os.path.join(OUT, p, "findings.json")) as fh:
        findings.extend(json.load(fh))

lines = []
w = lines.append
w("# Static analysis — partial aggregate (C/C++/CUDA/HIP/SYCL/Rust/other), hwaccel README step 15")
w("")
w(f"Generated {TODAY}. **AI-generated — may have mistakes.** Verify claims against source at the pinned revisions.")
w("")
w("Scope: 17 cloned repos under `/mnt/f/git-repos/`. Clones kept unmodified; all outputs under "
  "`hwaccel/static-analysis/`. No network. Secret values REDACTED. "
  "Distinguish: no-findings ≠ not-checked ≠ failed ≠ timed-out ≠ unsupported ≠ excluded.")
w("")
w("## Tool availability (this environment)")
w("")
w("| Tool | Status |")
w("|---|---|")
w("| gcc/g++ 13.3.0 | available; used `-fsyntax-only` (bounded samples) and `-fanalyzer` (passed-syntax subset) |")
w("| cargo 1.93.1 / rustc 1.93.1 | available; used for nccl `contrib/nccl4rust` only (only repo with Cargo.toml) |")
w("| clippy 0.1.93 | installed; `cargo clippy --offline` FAILED for nccl4rust (git dep cuda-oxide unreachable offline) — recorded, not faked |")
w("| node 18.19.1 | available; `node --check` bounded samples |")
w("| python3 3.14.10 | available; in-memory `compile()` bounded samples |")
w("| clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, go, miri, sanitizers | NOT installed — not run |")
w("| nvcc / hipcc / icx (CUDA/HIP/SYCL) + GPUs | NOT available — hardware-dependent compilation unsupported here |")
w("")
w("## Per-project summary")
w("")
w("| Project | HEAD (pinned) | Tracked files | Findings | high | medium | low | gcc syntax samples (outcomes) | node | py | cargo |")
w("|---|---|---|---|---|---|---|---|---|---|---|")
for p in PROJECTS:
    s = summaries[p]
    sev = s["findings_by_severity"]
    g = s["gcc_syntax_samples"]
    w(f"| [{p}](./{p}/index.md) | `{s['head'][:12]}` | {s['tracked_files']} | {s['findings_total']} "
             f"| {sev.get('high',0)} | {sev.get('medium',0)} | {sev.get('low',0)} "
             f"| {g['attempted']} ({json.dumps(g['outcomes'])}) | {s['node_checked']} | {s['python_checked']} | {s['cargo'][:60]} |")
w("")
w("## Finding rows (all projects)")
w("")
w("| id | project | file:line | tool | rule | severity | status |")
w("|---|---|---|---|---|---|---|")
for f in sorted(findings, key=lambda x: (x["project"], x["file"] or "", x["line"] or 0)):
    line = f["line"] if f["line"] else "-"
    msg = (f["message"] or "")[:100].replace("|", "\\|")
    w(f"| `{f['id']}` | {f['project']} | `{f['file']}:{line}` | {f['tool']} | {f['rule']} | {f['severity']} | {f['status']} |")
w("")
w("## Redaction notes")
w("")
w("- Secret-pattern hits (`password|passwd|api_key|secret|token` assignments) were found via `git grep`; "
  "all values replaced with `[REDACTED]` in findings.json/csv, normalized/secret-pattern-hits.json, and this file. "
  "Hits are recorded as `reported (unverified; possible false positive)` — manual verification NOT performed.")
w("- No private/licensed material published; snippets ≤200 chars, marked abridged where trimmed.")
w("")
w("## What was NOT run (and why)")
w("")
w("- CUDA/HIP/SYCL/Metal/OpenCL/Vulkan device compilation: no vendor toolchains or GPUs in this environment (unsupported).")
w("- clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, go, miri, sanitizer builds: not installed.")
w("- Full-tree compilation: bounded samples only (per-project counts in each summary.json / checks.md).")
w("- Tests/examples/benchmarks excluded from compiler sampling to bound runtime (inventoried only).")
w("- linux `rust/kernel` (568 .rs): not run — requires kernel build system + nightly; no Cargo.toml (Kbuild+bindgen).")
w("- nccl4rust cargo check/clippy: failed offline (git dependency unreachable; no network).")
w("")
w("## Limitations / methodology artifacts (honest recording)")
w("")
w("- `#pragma once in main file` gcc warnings arise from checking headers standalone with `-fsyntax-only`; "
  "they are methodology artifacts, not necessarily code defects. Recorded as `reported (unverified)`.")
w("- `#error \"This header is for C++ only\"`-style guards trigger when headers are compiled as C; intentional upstream guards.")
w("- gcc `failed-env` outcomes (missing CUDA/SYCL/system headers) are environment limits, recorded in checks.md, "
  "not counted as code findings.")
w("- Secret-pattern hits include test fixtures/placeholder values; none manually verified (would require human review).")
w("")
w("## Cross-links")
w("")
w("docs/findings.md (686 commit-derived findings — different provenance), docs/kernels.md, docs/drivers.md, "
  "docs/callgraph.md, docs/authors.md, docs/dependencies.md, the root Academy. "
  "Orchestrator merges this partial into `docs/static-analysis.md`.")
w("")
w("AI-generated — may have mistakes. Verify claims; see per-project `unscanned.md` for coverage gaps.")

with open(os.path.join(OUT, "_partial-cc-cpp-rust.md"), "w") as fh:
    fh.write("\n".join(lines) + "\n")
print("wrote", os.path.join(OUT, "_partial-cc-cpp-rust.md"), len(findings), "finding rows")