# deep-gemm — findings (2026-12-09)

Pinned revision `09e7d8e7edfb12b84042526bff814844b2c1dbbf`. 19 finding rows recorded. AI-generated — may have mistakes; verify against source.

All snippets ≤200 chars; `abridged` where trimmed. Secret values `[REDACTED]`. Status vocabulary: `reported` = tool emitted it, NOT manually verified; `false positive` = re-verified as artifact. `no findings` is claimed only where coverage+logs support it (see unscanned.md).

## Counts by rule

| Rule | Count |
|---|---|
| secret-pattern-hit | 11 |
| gcc-warning | 8 |

## Finding rows

| id | file:line | tool | rule | severity | status | message (abridged) |
|---|---|---|---|---|---|---|
| `deep-gemm-fead6f4bab` | `csrc/apis/attention.hpp:1` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `deep-gemm-ffdd6b385a` | `csrc/apis/layout.hpp:1` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `deep-gemm-d7576c6f2e` | `csrc/experimental/sm100_bf16_gemm_nt_with_swiglu_n5632_k1024.hpp:1` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `deep-gemm-6037ed8966` | `csrc/jit_kernels/heuristics/mega_gate.hpp:1` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `deep-gemm-ac8cb5252e` | `csrc/jit_kernels/heuristics/mega_gate.hpp:39` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `deep-gemm-b76e26359a` | `csrc/jit_kernels/heuristics/mega_moe_inference.hpp:57` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `deep-gemm-61d2dacbae` | `csrc/jit_kernels/heuristics/mega_moe_inference.hpp:58` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `deep-gemm-d5913927d5` | `csrc/jit_kernels/heuristics/mega_moe_inference.hpp:65` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `deep-gemm-af05693860` | `csrc/jit_kernels/impls/runtime_utils.hpp:1` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `deep-gemm-6b63e9fc4a` | `csrc/jit_kernels/impls/sm100_locality_domain.hpp:1` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `deep-gemm-e22550613c` | `csrc/jit_kernels/impls/sm90_fp8_gemm_1d1d.hpp:1` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `deep-gemm-c2795cc3be` | `csrc/runtime/jit.hpp:1` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |
| `deep-gemm-2306480fe8` | `tests/test_attention.py:651` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `deep-gemm-db17436dcf` | `tests/test_mega_mhc.py:368` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `deep-gemm-fbd0ce7dba` | `tests/test_mega_moe_inference.py:70` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `deep-gemm-5a0f9cfafe` | `tests/test_mega_moe_inference.py:383` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `deep-gemm-5317780ca6` | `third-party/tilelang_ops/swiglu_apply_weight_to_fp8.py:57` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `deep-gemm-8d0c004fec` | `third-party/tilelang_ops/swiglu_apply_weight_to_fp8.py:127` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `deep-gemm-c98238c556` | `third-party/tilelang_ops/swiglu_apply_weight_to_fp8.py:153` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |

Cross-links: [index.md](index.md) · [checks.md](checks.md) · [unscanned.md](unscanned.md) · [languages.md](languages.md) · [tools.md](tools.md) · aggregate [../_partial-cc-cpp-rust.md](../_partial-cc-cpp-rust.md)
