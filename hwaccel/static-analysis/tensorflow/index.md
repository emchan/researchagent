# Static analysis — tensorflow

Generated 2026-12-09 by Qwen4 35B A3B (hwaccel README step 15). Clone `tensorflow` @ `9ba2fdcec7c9`; license: LICENSE.

**Findings:** 8001 rows — info: 6736, medium: 1129, high: 136.

**Tools run:** ruff (whole repo), bandit (whole repo), compileall (whole repo), node --check (sample), mypy (bounded subset), secret-pattern git grep (capped, redacted).

**Not run (honest):** clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, device-code compilation (no GPU toolchains), full-repo mypy.

Cross-references: [docs/kernels.md](../../docs/kernels.md) · [docs/findings.md](../../docs/findings.md) · [docs/callgraph.md](../../docs/callgraph.md) · [docs/authors.md](../../docs/authors.md) · [docs/dependencies.md](../../docs/dependencies.md) · [docs/drivers.md](../../docs/drivers.md) · [Academy](../../../academy/index.html)
