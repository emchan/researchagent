# rccl — findings (2026-12-09)

Pinned revision `57e58688f44c77076ad536ef1f6b68741fc6e694`. 36 finding rows recorded. AI-generated — may have mistakes; verify against source.

All snippets ≤200 chars; `abridged` where trimmed. Secret values `[REDACTED]`. Status vocabulary: `reported` = tool emitted it, NOT manually verified; `false positive` = re-verified as artifact. `no findings` is claimed only where coverage+logs support it (see unscanned.md).

## Counts by rule

| Rule | Count |
|---|---|
| gcc-error | 30 |
| secret-pattern-hit | 6 |

## Finding rows

| id | file:line | tool | rule | severity | status | message (abridged) |
|---|---|---|---|---|---|---|
| `rccl-f2a326a19e` | `.github/workflows/therock-ci-linux.yml:21` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `rccl-25b0b469ca` | `.github/workflows/therock-ci-linux.yml:129` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `rccl-c620a2afb7` | `.github/workflows/therock-ci.yml:51` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `rccl-537689fa9c` | `.github/workflows/therock-ci.yml:57` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `rccl-8f3fb1e53e` | `.github/workflows/therock-test-packages-multi-node.yml:27` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `rccl-c8d8bfe56f` | `.github/workflows/therock-test-packages-multi-node.yml:38` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `rccl-e5d7b92d9e` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:9` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `rccl-e5d7b92d9e` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:9` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxMarkEx’ |
| `rccl-bc1b2d7050` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:18` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `rccl-bc1b2d7050` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:18` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxMarkA’ |
| `rccl-d8b3fdb557` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:27` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `rccl-d8b3fdb557` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:27` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxMarkW’ |
| `rccl-baab247fbe` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:36` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_API’ |
| `rccl-d33f70f424` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:47` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_API’ |
| `rccl-e1a4a99f51` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:58` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_API’ |
| `rccl-0f20979cf4` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:69` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `rccl-0f20979cf4` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:69` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxRangeEnd’ |
| `rccl-4640ac3f25` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:78` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘int’ |
| `rccl-4640ac3f25` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:78` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxRangePushEx’ |
| `rccl-a78dc9f5f3` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:89` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘int’ |
| `rccl-a78dc9f5f3` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:89` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxRangePushA’ |
| `rccl-899c218d33` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:100` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘int’ |
| `rccl-899c218d33` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:100` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxRangePushW’ |
| `rccl-ee63d1815e` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:111` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘int’ |
| `rccl-ee63d1815e` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:111` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxRangePop’ |
| `rccl-a6cc129ebe` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:122` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `rccl-a6cc129ebe` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:122` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxNameCategoryA’ |
| `rccl-4185c19b0b` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:131` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `rccl-4185c19b0b` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:131` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxNameCategoryW’ |
| `rccl-c6a43d8dcc` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:140` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `rccl-c6a43d8dcc` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:140` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxNameOsThreadA’ |
| `rccl-4de18c7092` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:149` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `rccl-4de18c7092` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:149` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxNameOsThreadW’ |
| `rccl-a03cd3b810` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:158` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘;’ before ‘void’ |
| `rccl-a03cd3b810` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:158` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘nvtxDomainMarkEx’ |
| `rccl-f94f3d5ef3` | `src/include/nvtx3/nvtxDetail/nvtxImplCore.h:167` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘NVTX_API’ |

Cross-links: [index.md](index.md) · [checks.md](checks.md) · [unscanned.md](unscanned.md) · [languages.md](languages.md) · [tools.md](tools.md) · aggregate [../_partial-cc-cpp-rust.md](../_partial-cc-cpp-rust.md)
