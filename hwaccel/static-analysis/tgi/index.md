# Static analysis — tgi

Generated 2026-12-09 by Qwen4 35B A3B (hwaccel README step 15). Clone `tgi` @ `b4adbf2f6e2e`; license: LICENSE.

**Findings:** 6056 rows — info: 5765, medium: 291.

**Tools run:** ruff (whole repo), bandit (whole repo), compileall (whole repo), node --check (sample), mypy (bounded subset), secret-pattern git grep (capped, redacted).

**Not run (honest):** clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, device-code compilation (no GPU toolchains), full-repo mypy.

Cross-references: [docs/kernels.md](../../docs/kernels.md) · [docs/findings.md](../../docs/findings.md) · [docs/callgraph.md](../../docs/callgraph.md) · [docs/authors.md](../../docs/authors.md) · [docs/dependencies.md](../../docs/dependencies.md) · [docs/drivers.md](../../docs/drivers.md) · [Academy](../../../academy/index.html)
