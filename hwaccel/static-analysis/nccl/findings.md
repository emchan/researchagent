# nccl — findings (2026-12-09)

Pinned revision `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`. 48 finding rows recorded. AI-generated — may have mistakes; verify against source.

All snippets ≤200 chars; `abridged` where trimmed. Secret values `[REDACTED]`. Status vocabulary: `reported` = tool emitted it, NOT manually verified; `false positive` = re-verified as artifact. `no findings` is claimed only where coverage+logs support it (see unscanned.md).

## Counts by rule

| Rule | Count |
|---|---|
| gcc-error | 29 |
| secret-pattern-hit | 18 |
| gcc-warning | 1 |

## Finding rows

| id | file:line | tool | rule | severity | status | message (abridged) |
|---|---|---|---|---|---|---|
| `nccl-c7b9b60f5f` | `contrib/nccl_ubx/bench/ubx_bench/collectives/a2av_combine.py:316` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-6c19c5f32a` | `contrib/nccl_ubx/bench/ubx_bench/collectives/a2av_token_dispatch.py:498` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-97002ba607` | `contrib/nccl_ubx/bench/ubx_bench/configs.py:55` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-ed1f8c0acc` | `contrib/nccl_ubx/bench/ubx_bench/configs.py:56` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-adca4e3fbc` | `contrib/nccl_ubx/examples/moe_combine.py:102` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-d6442c1af4` | `contrib/nccl_ubx/tests/distributed/_workers/_run_a2av_bf16.py:144` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-2e1e7589f7` | `contrib/nccl_ubx/tests/distributed/_workers/_run_a2av_bf16.py:201` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-b92fd46aac` | `contrib/nccl_ubx/tests/distributed/_workers/_run_a2av_mxfp8.py:225` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-88f3eba608` | `contrib/nccl_ubx/tests/distributed/_workers/_run_a2av_mxfp8.py:283` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-31aae35996` | `contrib/nccl_ubx/tests/distributed/test_ubx_a2av_bf16.py:47` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-2f41b71fcc` | `contrib/nccl_ubx/tests/distributed/test_ubx_a2av_bf16.py:81` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-92421b0a22` | `contrib/nccl_ubx/tests/distributed/test_ubx_a2av_mxfp8.py:48` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-b51f0971e5` | `contrib/nccl_ubx/tests/distributed/test_ubx_combine.py:35` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-91280f4be1` | `contrib/nccl_ubx/tests/distributed/test_ubx_combine.py:82` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-cf2d5bcabd` | `contrib/nccl_ubx/tests/test_routing.py:126` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-e9930a9017` | `contrib/nccl_ubx/ubx/allocator.py:1333` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-16d5dbe0a4` | `contrib/nccl_ubx/ubx/allocator.py:2058` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-1bc22980d9` | `contrib/nccl_ubx/ubx/ops.py:332` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `nccl-c64ef48e9a` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:10` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | #error Never include this file directly -- it is automatically included by nvToolsExt.h (except when NVTX_NO_IMPL is defined). |
| `nccl-c64ef48e9a` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:10` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | #error Never include this file directly -- it is automatically included by nvToolsExt.h (except when NVTX_NO_IMPL is defined). |
| `nccl-c121eb8840` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:13` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `nccl-c121eb8840` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:13` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |
| `nccl-56a0f9e284` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:14` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `nccl-56a0f9e284` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:14` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |
| `nccl-f1f4f6bfdc` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:15` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `nccl-f1f4f6bfdc` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:15` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |
| `nccl-cb640de28a` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:16` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_API’ |
| `nccl-57fe913505` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:17` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_API’ |
| `nccl-3abaccc99c` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:18` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_API’ |
| `nccl-2bafc550e3` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:19` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `nccl-2bafc550e3` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:19` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |
| `nccl-72b0d2c5e3` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:20` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘int’ |
| `nccl-72b0d2c5e3` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:20` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |
| `nccl-0f1ecefc9f` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:21` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘int’ |
| `nccl-0f1ecefc9f` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:21` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |
| `nccl-ab9293e11a` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:22` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘int’ |
| `nccl-ab9293e11a` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:22` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |
| `nccl-b1c7017dc9` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:23` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘int’ |
| `nccl-b1c7017dc9` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:23` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |
| `nccl-12c74bb29f` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:75` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `nccl-12c74bb29f` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:75` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘NVTX_VERSIONED_IDENTIFIER’ declared as function returning a function |
| `nccl-12c74bb29f` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:75` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | parameter names (without types) in function declaration |
| `nccl-f26085952d` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:76` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘int’ |
| `nccl-f26085952d` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:76` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |
| `nccl-795dc38e53` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:80` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `nccl-795dc38e53` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:80` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |
| `nccl-f5a0a17c5f` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:82` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘const’ |
| `nccl-f5a0a17c5f` | `src/include/nvtx3/nvtxDetail/nvtxImpl.h:82` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_VERSIONED_IDENTIFIER’ |

Cross-links: [index.md](index.md) · [checks.md](checks.md) · [unscanned.md](unscanned.md) · [languages.md](languages.md) · [tools.md](tools.md) · aggregate [../_partial-cc-cpp-rust.md](../_partial-cc-cpp-rust.md)
