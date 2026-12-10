# mindspore — checks run

Generated 2026-12-09 by Qwen4 35B A3B (hwaccel README step 15).

- **ruff check**: exit 1, 9.1s — whole-repo; JSON in raw/ruff-check.json
- **bandit -r**: exit 1, 121.2s — whole-repo; JSON in raw/bandit.json
- **python -m compileall -q**: exit None, 305.8s (TIMED OUT) — whole-repo syntax check; failures may be version/extension mismatches
- **node --check**: exit mixed, Nones — 0 .js files sampled; see raw/node-check.json
- **mypy (bounded subset)**: exit 2, Nones — 20 files subset; full-repo mypy not run (runtime)
- **secret-pattern git grep**: exit ran, Nones — 0 raw hits (capped 300); values redacted

Not run (recorded, not faked): clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, CUDA/HIP/SYCL/Metal device compilation (no toolchains/GPUs in this environment), full-repo mypy, tests/examples compiler coverage.
