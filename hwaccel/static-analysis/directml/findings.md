# directml — findings (2026-12-09)

Pinned revision `8700779fe7a09ea7a007cf3d7ab4293c78e41017`. 54 finding rows recorded. AI-generated — may have mistakes; verify against source.

All snippets ≤200 chars; `abridged` where trimmed. Secret values `[REDACTED]`. Status vocabulary: `reported` = tool emitted it, NOT manually verified; `false positive` = re-verified as artifact. `no findings` is claimed only where coverage+logs support it (see unscanned.md).

## Counts by rule

| Rule | Count |
|---|---|
| gcc-error | 30 |
| secret-pattern-hit | 23 |
| gcc-warning | 1 |

## Finding rows

| id | file:line | tool | rule | severity | status | message (abridged) |
|---|---|---|---|---|---|---|
| `directml-0f3705a1b5` | `DxDispatch/src/model/JsonParsersGenerated.cpp:7` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_TENSOR_DATA_TYPE’ does not name a type |
| `directml-9b3d8311a6` | `DxDispatch/src/model/JsonParsersGenerated.cpp:31` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_TENSOR_DATA_TYPE’ does not name a type |
| `directml-f54c1a6a93` | `DxDispatch/src/model/JsonParsersGenerated.cpp:38` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_TENSOR_TYPE’ does not name a type |
| `directml-06c6a2dd5b` | `DxDispatch/src/model/JsonParsersGenerated.cpp:50` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_TENSOR_TYPE’ does not name a type |
| `directml-b67cabe9c3` | `DxDispatch/src/model/JsonParsersGenerated.cpp:57` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_OPERATOR_TYPE’ does not name a type |
| `directml-c661349f52` | `DxDispatch/src/model/JsonParsersGenerated.cpp:241` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_OPERATOR_TYPE’ does not name a type |
| `directml-8a2f01e629` | `DxDispatch/src/model/JsonParsersGenerated.cpp:248` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_BINDING_TYPE’ does not name a type |
| `directml-894c0286a0` | `DxDispatch/src/model/JsonParsersGenerated.cpp:261` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_BINDING_TYPE’ does not name a type |
| `directml-0a6876c16e` | `DxDispatch/src/model/JsonParsersGenerated.cpp:268` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_REDUCE_FUNCTION’ does not name a type |
| `directml-ab5cb2dd54` | `DxDispatch/src/model/JsonParsersGenerated.cpp:290` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_REDUCE_FUNCTION’ does not name a type |
| `directml-847d42fe74` | `DxDispatch/src/model/JsonParsersGenerated.cpp:297` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_MATRIX_TRANSFORM’ does not name a type |
| `directml-79e36bfae6` | `DxDispatch/src/model/JsonParsersGenerated.cpp:309` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_MATRIX_TRANSFORM’ does not name a type |
| `directml-1babc33df9` | `DxDispatch/src/model/JsonParsersGenerated.cpp:316` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_CONVOLUTION_MODE’ does not name a type |
| `directml-9970befcb6` | `DxDispatch/src/model/JsonParsersGenerated.cpp:328` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_CONVOLUTION_MODE’ does not name a type |
| `directml-b44a6282f5` | `DxDispatch/src/model/JsonParsersGenerated.cpp:335` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_CONVOLUTION_DIRECTION’ does not name a type |
| `directml-b56af3e747` | `DxDispatch/src/model/JsonParsersGenerated.cpp:347` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_CONVOLUTION_DIRECTION’ does not name a type |
| `directml-20cbc42e91` | `DxDispatch/src/model/JsonParsersGenerated.cpp:354` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_PADDING_MODE’ does not name a type |
| `directml-4421658df8` | `DxDispatch/src/model/JsonParsersGenerated.cpp:368` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_PADDING_MODE’ does not name a type |
| `directml-630ec9f1f9` | `DxDispatch/src/model/JsonParsersGenerated.cpp:375` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_INTERPOLATION_MODE’ does not name a type |
| `directml-de42edc0bd` | `DxDispatch/src/model/JsonParsersGenerated.cpp:387` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_INTERPOLATION_MODE’ does not name a type |
| `directml-4963581afe` | `DxDispatch/src/model/JsonParsersGenerated.cpp:394` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_RECURRENT_NETWORK_DIRECTION’ does not name a type |
| `directml-df8a6973ac` | `DxDispatch/src/model/JsonParsersGenerated.cpp:407` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_RECURRENT_NETWORK_DIRECTION’ does not name a type |
| `directml-39e4f1feb2` | `DxDispatch/src/model/JsonParsersGenerated.cpp:414` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_FEATURE’ does not name a type |
| `directml-6fb293e34d` | `DxDispatch/src/model/JsonParsersGenerated.cpp:426` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_FEATURE’ does not name a type |
| `directml-057694477b` | `DxDispatch/src/model/JsonParsersGenerated.cpp:433` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_FEATURE_LEVEL’ does not name a type |
| `directml-436eab306d` | `DxDispatch/src/model/JsonParsersGenerated.cpp:457` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_FEATURE_LEVEL’ does not name a type |
| `directml-e114d6a615` | `DxDispatch/src/model/JsonParsersGenerated.cpp:464` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_IS_INFINITY_MODE’ does not name a type |
| `directml-c67bf67867` | `DxDispatch/src/model/JsonParsersGenerated.cpp:477` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_IS_INFINITY_MODE’ does not name a type |
| `directml-86ef2614e4` | `DxDispatch/src/model/JsonParsersGenerated.cpp:484` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_DEPTH_SPACE_ORDER’ does not name a type |
| `directml-506285a9ea` | `DxDispatch/src/model/JsonParsersGenerated.cpp:496` | gcc 13.3.0 -fsyntax-only | gcc-error | high | reported (unverified; environment-limited check) | ‘DML_DEPTH_SPACE_ORDER’ does not name a type |
| `directml-b04cc0a834` | `PyTorch/audio/whisper/whisper/decoding.py:107` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-656798da65` | `PyTorch/audio/whisper/whisper/decoding.py:426` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-16f5e0b62f` | `PyTorch/audio/whisper/whisper/decoding.py:527` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-565ec3c5b1` | `PyTorch/audio/whisper/whisper/model.py:301` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-0bcff58c8a` | `PyTorch/audio/whisper/whisper/model.py:305` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-75544db407` | `PyTorch/audio/whisper/whisper/normalizers/english.py:380` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-d21ce96f4c` | `PyTorch/audio/whisper/whisper/normalizers/english.py:383` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-2c63a8ca1f` | `PyTorch/audio/whisper/whisper/tokenizer.py:140` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-a623cc24e4` | `PyTorch/audio/whisper/whisper/tokenizer.py:156` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-b1506c3f61` | `PyTorch/audio/whisper/whisper/tokenizer.py:362` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-e4f0ddefef` | `PyTorch/audio/whisper/whisper/transcribe.py:225` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-e97a322bd6` | `PyTorch/audio/whisper/whisper/transcribe.py:237` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-32bf9e9ad8` | `PyTorch/audio/whisper/whisper/transcribe.py:323` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-32085a56c3` | `PyTorch/audio/whisper/whisper/transcribe.py:347` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-370a4f9f17` | `PyTorch/llm/app.py:32` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-efff7aa234` | `PyTorch/llm/app.py:120` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-3021364a3d` | `PyTorch/llm/scripts/download_and_convert.py:30` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-d53b67c391` | `PyTorch/llm/scripts/download_and_convert.py:38` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-22e326f4ab` | `PyTorch/llm/scripts/download_and_convert.py:46` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-ce671535ce` | `PyTorch/transformer/attention_is_all_you_need/util/torchtext_legacy/field.py:73` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-8f526bf7e6` | `PyTorch/transformer/attention_is_all_you_need/util/torchtext_legacy/field.py:75` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-07e1f65426` | `PyTorch/transformer/attention_is_all_you_need/util/torchtext_legacy/pipeline.py:5` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-0f7ffbf6e8` | `PyTorch/transformer/attention_is_all_you_need/util/torchtext_legacy/pipeline.py:13` | git grep (secret pattern) | secret-pattern-hit | high | reported (unverified; possible false positive; redacted) | possible secret/credential assignment (value REDACTED); manual verification NOT performed |
| `directml-637180806b` | `Samples/DirectMLSuperResolution/Kits/DirectXTK12/Inc/DirectXHelpers.h:10` | gcc 13.3.0 -fsyntax-only | gcc-warning | medium | reported (unverified; environment-limited check) | #pragma once in main file |

Cross-links: [index.md](index.md) · [checks.md](checks.md) · [unscanned.md](unscanned.md) · [languages.md](languages.md) · [tools.md](tools.md) · aggregate [../_partial-cc-cpp-rust.md](../_partial-cc-cpp-rust.md)
