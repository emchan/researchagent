# mlx — findings (2026-12-09)

Pinned revision `85e9a4ea9b9d9b2fe6f5d0a382f86671d30dea69`. 17 finding rows recorded. AI-generated — may have mistakes; verify against source.

All snippets ≤200 chars; `abridged` where trimmed. Secret values `[REDACTED]`. Status vocabulary: `reported` = tool emitted it, NOT manually verified; `false positive` = re-verified as artifact. `no findings` is claimed only where coverage+logs support it (see unscanned.md).

## Counts by rule

| Rule | Count |
|---|---|
| secret-pattern-hit | 7 |
| gcc-error | 6 |
| gcc-warning | 2 |
| js-syntax-error | 2 |

## Finding rows

| id | file:line | tool | rule | severity | status | message (abridged) |
|---|---|---|---|---|---|---|
| `mlx-2681095ed4` | `.github/scripts/find-eligible-contributors.js:-` | node 18 --check | js-syntax-error | info | false positive (node --check parsed ESM .js as CommonJS; re-verified PASS as .mjs in /tmp/opencode/esm-recheck; clone untouched) | [false positive] (node:516446) Warning: To load an ES module, set "type": "module" in the package.json or use the .mjs extension. \| (Use `node --trace-warnings |
| `mlx-7c5369f7e8` | `.github/scripts/update-bypass-list.js:-` | node 18 --check | js-syntax-error | info | false positive (node --check parsed ESM .js as CommonJS; re-verified PASS as .mjs in /tmp/opencode/esm-recheck; clone untouched) | [false positive] (node:516445) Warning: To load an ES module, set "type": "module" in the package.json or use the .mjs extension. \| (Use `node --trace-warnings |
| `mlx-563af24c62` | `.github/workflows/documentation.yml:20` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `mlx-c726e009d1` | `.github/workflows/release.yml:45` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `mlx-c118b84784` | `.github/workflows/release.yml:237` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `mlx-2d2202f51e` | `.github/workflows/release.yml:260` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `mlx-9f1b11ba18` | `.github/workflows/release.yml:283` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `mlx-55a53e0408` | `.github/workflows/release.yml:306` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `mlx-3495e0e6b6` | `benchmarks/python/qqmm_bench.py:51` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `mlx-f446e5e26e` | `mlx/3rdparty/pocketfft.h:43` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | #error This file is C++ and requires a C++ compiler. |
| `mlx-648ea5f04a` | `mlx/3rdparty/pocketfft.h:47` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | #error This file requires at least C++11 support. |
| `mlx-b885c8a862` | `mlx/backend/cuda/device/config.h:5` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `mlx-d261d0a4f8` | `mlx/backend/metal/kernels/indexing/gather.h:3` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `mlx-36b968bd4d` | `mlx/backend/metal/kernels/steel/gemm/kernels/steel_gemm_splitk_nax.h:3` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘mlx’ |
| `mlx-197033d7f2` | `mlx/backend/metal/kernels/steel/gemm/kernels/steel_gemm_splitk_nax.h:5` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘align_M’ |
| `mlx-3a7d0e9324` | `mlx/backend/metal/kernels/steel/gemm/kernels/steel_gemm_splitk_nax.h:6` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘align_N’ |
| `mlx-49a8dc1843` | `mlx/backend/metal/kernels/steel/gemm/kernels/steel_gemm_splitk_nax.h:13` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘<’ token |

Cross-links: [index.md](index.md) · [checks.md](checks.md) · [unscanned.md](unscanned.md) · [languages.md](languages.md) · [tools.md](tools.md) · aggregate [../_partial-cc-cpp-rust.md](../_partial-cc-cpp-rust.md)
