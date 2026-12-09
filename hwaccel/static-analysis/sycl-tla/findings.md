# sycl-tla — findings (2026-12-09)

Pinned revision `6274f15daf19370d50ee803cf9676f88ef05151f`. 8 finding rows recorded. AI-generated — may have mistakes; verify against source.

All snippets ≤200 chars; `abridged` where trimmed. Secret values `[REDACTED]`. Status vocabulary: `reported` = tool emitted it, NOT manually verified; `false positive` = re-verified as artifact. `no findings` is claimed only where coverage+logs support it (see unscanned.md).

## Counts by rule

| Rule | Count |
|---|---|
| gcc-warning | 6 |
| secret-pattern-hit | 2 |

## Finding rows

| id | file:line | tool | rule | severity | status | message (abridged) |
|---|---|---|---|---|---|---|
| `sycl-tla-2b675177a0` | `.github/workflows/scorecard.yml:24` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `sycl-tla-709a6e3be6` | `docs/jquery.js:23` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `sycl-tla-e3729e2b95` | `include/cute/algorithm/axpby.hpp:31` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `sycl-tla-ef23e47dd4` | `include/cute/underscore.hpp:31` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `sycl-tla-c308a8b152` | `include/cutlass/conv/threadblock/depthwise_fprop_activation_tile_access_iterator_direct_conv_optimized.h:38` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `sycl-tla-dc5aa4d91d` | `include/cutlass/epilogue/threadblock/predicated_tile_iterator_affine_layout_params.h:35` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `sycl-tla-7bfccea4c0` | `include/cutlass/gemm/kernel/default_gemm_sparse_universal.h:43` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `sycl-tla-62e62fd1ae` | `include/cutlass/gemm/threadblock/mma_layernorm_mainloop_fusion_multistage.h:41` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |

Cross-links: [index.md](index.md) · [checks.md](checks.md) · [unscanned.md](unscanned.md) · [languages.md](languages.md) · [tools.md](tools.md) · aggregate [../_partial-cc-cpp-rust.md](../_partial-cc-cpp-rust.md)
