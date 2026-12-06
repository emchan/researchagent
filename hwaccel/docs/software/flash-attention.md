# Findings — flash-attention

Generated from [`findings.db`](../../findings.db) — 18 findings across 3 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 11 | `1d2f23946096` (2026-11-30) | [CuTe, SM90] Fix wrong dQ in backward for head_dims padded to a non-multiple of 32 (#2896) |
| `rocm` | 6 | `0b4cb4e64b9a` (2026-09-24) | [ROCm/CK] Fix num_splits heuristic, which could never return more than 1 (#2901) |
| `triton` | 1 | `fefa96a3fa2e` (2026-06-03) | [Triton] Fix graph capture issues and env var (#2620) |
| **all** | **18** | | |

## Findings

### 1. [ROCm/CK] Fix num_splits heuristic, which could never return more than 1 (#2901)

- **Commit:** `0b4cb4e64b9abc6b004663721d00f02f4e7c1161`
- **Author / Date:** Johnson (2026-09-24)
- **File:** `csrc/flash_attn_ck/flash_common.cpp`
- **Backend:** `rocm`
- **Notes:** ROCm/CK bugfix: fixes the num_splits heuristic that could never return more than 1, restoring split-KV parallelism in the Composable-Kernel backend on AMD.

### 2. [ROCm] Fix CK varlen_fwd binding argument mismatch (#2742)

- **Commit:** `4a948e9c94c21067994572f5b6f37318241d436d`
- **Author / Date:** Hosang Yoon (2026-08-04)
- **File:** `csrc/flash_attn_ck/flash_api.cpp`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: fixes a CK varlen_fwd binding argument mismatch that produced wrong results/build failure in the AMD variable-length path.

### 3. [AMD ROCm] Enable RDNA backward and adopt CK unified workspace (#2675)

- **Commit:** `1f7ce2f7cb503473559f3d44d575ae05b1ed8557`
- **Author / Date:** rocking (2026-07-07)
- **File:** `csrc/flash_attn_ck/mha_bwd.cpp`
- **Backend:** `rocm`
- **Notes:** AMD ROCm: enables the backward pass on RDNA and adopts the CK unified workspace, extending FlashAttention to AMD consumer GPUs.

### 4. [ROCM] add FLASH_ATTENTION_USE_SYSTEM_AITER flag and commit bump (#2900)

- **Commit:** `9c6d9297e5d43653c2ea5837ed9e0d10f76ed231`
- **Author / Date:** Michael Melesse (2026-09-22)
- **File:** `setup.py`
- **Backend:** `rocm`
- **Notes:** ROCm: adds the FLASH_ATTENTION_USE_SYSTEM_AITER flag so the build can link a system AITER instead of the submodule.

### 5. [ROCm] Bump Triton to >=3.6.0 and aiter submodule (#2614)

- **Commit:** `b02b07e1a10238fe12831b80a8937ed59b1353a5`
- **Author / Date:** Michael Melesse (2026-06-02)
- **File:** `setup.py`
- **Backend:** `rocm`
- **Notes:** ROCm: bumps Triton to >=3.6.0 and the aiter submodule for the AMD backend.

### 6. [ROCm Windows] fix build failed (#2519)

- **Commit:** `495ef79454d54f37eae6067904079d4ac03776b2`
- **Author / Date:** apophis (2026-05-07)
- **File:** `setup.py`
- **Backend:** `rocm`
- **Notes:** ROCm Windows bugfix: fixes the build failure on ROCm under Windows.

### 7. [Triton] Fix graph capture issues and env var (#2620)

- **Commit:** `fefa96a3fa2e4ca26e8d6ed5f5887e0c6380516d`
- **Author / Date:** Michael Melesse (2026-06-03)
- **File:** `setup.py`
- **Backend:** `triton`
- **Notes:** Triton backend bugfix: fixes graph-capture issues and the associated env var, so Triton attention kernels capture into CUDA/HIP graphs correctly.

### 8. [FA2] Keep split-KV block steps and accumulator offsets in 64 bits (#3101)

- **Commit:** `478b5b012f9e2cefb241623142ca04490064b3d2`
- **Author / Date:** 0z5a (2026-11-09)
- **File:** `csrc/flash_attn/src/flash_fwd_kernel.h`
- **Backend:** `cuda`
- **Notes:** FA2 bugfix: keeps split-KV block steps and accumulator offsets in 64-bit, fixing overflow for long contexts.

### 9. [FA3][Bugfix] Compute the backward's fp32 accumulator sizes, strides and block offsets in 64 bits (#3152)

- **Commit:** `68bd095cdd338c5171bccb9c200529f3620b85c9`
- **Author / Date:** Ganxiang Yang (2026-11-17)
- **File:** `hopper/epilogue_bwd.hpp`
- **Backend:** `cuda`
- **Notes:** FA3 bugfix: computes the backward fp32 accumulator sizes, strides and block offsets in 64 bits, avoiding address overflow on large workloads.

### 10. [CuTe, SM100] Fix deadlock in varlen + block-sparse + SplitKV forward (#2761)

- **Commit:** `3fa810570e17bb4354155bdb71d826eca6079208`
- **Author / Date:** Jiaxuan Bai (2026-08-07)
- **File:** `flash_attn/cute/flash_fwd_sm100.py`
- **Backend:** `cuda`
- **Notes:** CuTe/SM100 bugfix: fixes a deadlock in the varlen + block-sparse + SplitKV forward kernel on Blackwell.

### 11. Fix FA3 out-of-bounds reads with empty KV-cache page tables (#3161)

- **Commit:** `aae6770da7dfd2bafd57d2d0ee3d1428b62f4334`
- **Author / Date:** Eric (Fengwei) Zhang (2026-11-14)
- **File:** `hopper/flash_api.cpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes FA3 out-of-bounds reads when the KV-cache page table is empty.

### 12. Add paged-KV block_table bounds check in mha_fwd_kvcache (#2711)

- **Commit:** `77aacb68d194ba9af1010eda5eac3e7c0df8e6f6`
- **Author / Date:** Yunwei Li (2026-07-16)
- **File:** `csrc/flash_attn/flash_api.cpp`
- **Backend:** `cuda`
- **Notes:** Adds a paged-KV block_table bounds check in mha_fwd_kvcache, preventing OOB reads from malformed page tables.

### 13. [CuTe, SM100] Add causal native MXFP8 PV with a BF16 band (#3022)

- **Commit:** `cc7b69d4b67145f3822bd75344e3877eccd3c34e`
- **Author / Date:** Driss Guessous (2026-11-21)
- **File:** `flash_attn/cute/blockscaled_utils.py`
- **Backend:** `cuda`
- **Notes:** CuTe/SM100: adds causal native MXFP8 PV with a BF16 band, a Blackwell native microscaling-FP8 attention path.

### 14. [CuTe, SM80] For FlashAttention 4, extend paged KV support from SM90 to SM80/SM120 (#3060)

- **Commit:** `4b6dee0c070a169a770f2ee3ebc18f2f2a9ed558`
- **Author / Date:** RuQing Xu (2026-11-27)
- **File:** `flash_attn/cute/block_sparse_utils.py`
- **Backend:** `cuda`
- **Notes:** CuTe/FA4: extends paged-KV support from SM90 to SM80 and SM120, bringing paging to Ampere/Ada/consumer-Blackwell.

### 15. [CuTe, SM80/SM120] Support learnable_sink (attention sinks) on Ampere/Ada/consumer-Blackwell (#2752)

- **Commit:** `b0cc5819a5a3da1744d119271a79ed270a8fcf65`
- **Author / Date:** Dmitri Evseev (2026-11-25)
- **File:** `flash_attn/cute/block_sparse_utils.py`
- **Backend:** `cuda`
- **Notes:** CuTe: supports learnable_sink (attention sinks) on Ampere/Ada/consumer Blackwell.

### 16. [CuTe, SM90] Fix wrong dQ in backward for head_dims padded to a non-multiple of 32 (#2896)

- **Commit:** `1d2f23946096487aa561eadb9b299728a44b26b0`
- **Author / Date:** arvin chou (2026-11-30)
- **File:** `flash_attn/cute/config.py`
- **Backend:** `cuda`
- **Notes:** CuTe/SM90 bugfix: fixes wrong dQ in backward for head dims padded to a non-multiple of 32.

### 17. [CuTe][SM90] Fix varlen block-sparse indexing for non-128 KV tiles (#3077)

- **Commit:** `93ae09ece602d5942b99093973ef43ae538656c5`
- **Author / Date:** Zhaoyang Hao (2026-11-30)
- **File:** `flash_attn/cute/flash_fwd_sm90.py`
- **Backend:** `cuda`
- **Notes:** CuTe/SM90 bugfix: fixes varlen block-sparse indexing for non-128 KV tiles.

### 18. [CuTe, SM100] Plan decode split counts for the sliding window, not the KV capacity (#3241)

- **Commit:** `76e6bf06708648f12b39f61e65f99837e19babf3`
- **Author / Date:** Devanshi Jain (2026-11-29)
- **File:** `flash_attn/cute/config.py`
- **Backend:** `cuda`
- **Notes:** CuTe/SM100: plans decode split counts for the sliding window instead of the full KV capacity, reducing wasted CTAs in windowed decode.

