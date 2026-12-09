# msccl — findings (2026-12-09)

Pinned revision `ed4d30a87e955bdf76116242574908eb85dad32a`. 3 finding rows recorded. AI-generated — may have mistakes; verify against source.

All snippets ≤200 chars; `abridged` where trimmed. Secret values `[REDACTED]`. Status vocabulary: `reported` = tool emitted it, NOT manually verified; `false positive` = re-verified as artifact. `no findings` is claimed only where coverage+logs support it (see unscanned.md).

## Counts by rule

| Rule | Count |
|---|---|
| gcc-error | 3 |

## Finding rows

| id | file:line | tool | rule | severity | status | message (abridged) |
|---|---|---|---|---|---|---|
| `msccl-4b9bebc817` | `src/include/align.h:28` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘<’ token |
| `msccl-2251954716` | `src/include/align.h:33` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘<’ token |
| `msccl-6d675b504e` | `src/include/align.h:39` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | expected ‘=’, ‘,’, ‘;’, ‘asm’ or ‘__attribute__’ before ‘<’ token |

Cross-links: [index.md](index.md) · [checks.md](checks.md) · [unscanned.md](unscanned.md) · [languages.md](languages.md) · [tools.md](tools.md) · aggregate [../_partial-cc-cpp-rust.md](../_partial-cc-cpp-rust.md)
