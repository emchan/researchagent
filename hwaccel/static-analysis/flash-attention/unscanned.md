# flash-attention — unscanned / not covered

- Device-code compilation (CUDA/HIP/SYCL/Metal): unsupported in this environment (no toolchains/GPUs) — inventoried via extension counts + symbol index only.
- clang-tidy/cppcheck/semgrep/CodeQL/shellcheck: not installed — recorded as tool-availability gaps.
- Full-repo mypy: not run (runtime); bounded subset only.
- Tests/examples/benchmarks compiler coverage: inventoried, not compiled.
- Secret-pattern scan capped at 300 hits/project (raw totals in normalized/).
