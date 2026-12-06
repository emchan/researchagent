# Findings — sageattention

Generated from [`findings.db`](../../findings.db) — 15 findings across 2 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 12 | `daa7425c5a70` (2026-07-22) | Fix hardcoded SM count in Blackwell FP4 kernel launch grid |
| `triton` | 3 | `7872954dad0e` (2026-08-11) | Use int64 element offsets in the Triton kernels |
| **all** | **15** | | |

## Findings

### 1. Use int64 element offsets in the Triton kernels

- **Commit:** `7872954dad0ee1a09039a2ae1ce0d4c34157ed3a`
- **Author / Date:** hejun01 (2026-08-11)
- **File:** `sageattention/triton/attn_qk_int8_block_varlen.py`
- **Backend:** `triton`
- **Notes:** Uses int64 element offsets in the Triton kernels, fixing address overflow for large tensors in the Triton attention path.

### 2. add attn_mask to sageattn_qk_int8_pv_fp16_triton

- **Commit:** `499828b3fd9db9878f646714ea2a1d60f41d79fd`
- **Author / Date:** BobQC (2025-08-04)
- **File:** `sageattention/core.py`
- **Backend:** `triton`
- **Notes:** Adds attn_mask support to sageattn_qk_int8_pv_fp16_triton, extending the Triton INT8/FP16 attention kernel.

### 3. add return lse for triton kernel

- **Commit:** `f4278543e197cf745ed0c704aa62bfa859b23c18`
- **Author / Date:** jason-huang03 (2024-11-17)
- **File:** `sageattention/__init__.py`
- **Backend:** `triton`
- **Notes:** Adds LSE (log-sum-exp) return to the Triton kernel so the Triton path supports backward/training.

### 4. Fix hardcoded SM count in Blackwell FP4 kernel launch grid

- **Commit:** `daa7425c5a703d30a26377d6f10adc8c24f18c2d`
- **Author / Date:** sowmy86 (2026-07-22)
- **File:** `sageattention3_blackwell/sageattn3/blackwell/launch.h`
- **Backend:** `cuda`
- **Notes:** Bugfix: removes a hardcoded SM count in the Blackwell FP4 kernel launch grid so the grid scales with the actual GPU.

### 5. add stream parameters to kernel launches

- **Commit:** `591d810eac0257a7c95eb17984a562fe9b1562ab`
- **Author / Date:** Abusagit (2026-05-29)
- **File:** `csrc/fused/fused.cu`
- **Backend:** `cuda`
- **Notes:** Adds stream parameters to kernel launches, letting SageAttention kernels run on caller-supplied CUDA streams.

### 6. sm120 early support (#109)

- **Commit:** `4b0824de43a76027cd615b39d3b4baa724addb7a`
- **Author / Date:** Jason Huang (2025-02-15)
- **File:** `sageattention/core.py`
- **Backend:** `cuda`
- **Notes:** Adds early SM120 (Blackwell consumer / RTX 50) support to the kernels and build matrix.

### 7. add compile support for B200

- **Commit:** `9eefd876281e93a41b2245ab1f671e1f104f420a`
- **Author / Date:** whx1003 (2025-11-06)
- **File:** `setup.py`
- **Backend:** `cuda`
- **Notes:** Adds compile support for B200 (SM100), so the FP8/FP4 attention kernels build for datacenter Blackwell.

### 8. Support building for Grace Blackwell

- **Commit:** `6a64eb3f708d171d1a0e2739bcd01bb2f6354122`
- **Author / Date:** Nicholas Kwan (2025-10-26)
- **File:** `sageattention/core.py`
- **Backend:** `cuda`
- **Notes:** Supports building for Grace Blackwell (GB200) targets.

### 9. add qk int8 pv fp8/fp16 kernel

- **Commit:** `d847a8fe7b91b947fed7a7106d61b12d5c82759f`
- **Author / Date:** jason-huang03 (2024-11-17)
- **File:** `csrc/mma.cuh`
- **Backend:** `cuda`
- **Notes:** Adds the QK-INT8 / PV-FP8 and PV-FP16 attention kernels, the core quantized attention implementations.

### 10. fix bugs of lse in fp8 kernel

- **Commit:** `3ec1f13db2ba1aaca28cb397524441cb30a74a1f`
- **Author / Date:** jason-huang03 (2024-11-17)
- **File:** `csrc/qattn/qk_int_sv_f8_per_warp_cuda.cu`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes LSE handling in the FP8 kernel, correcting softmax rescaling in FP8 attention.

### 11. fuse sub k mean into quant kernel

- **Commit:** `ec342db87a04e946ddeea306e608b34f1d30585b`
- **Author / Date:** jason-huang03 (2024-11-11)
- **File:** `sageattention/core.py`
- **Backend:** `cuda`
- **Notes:** Fuses the sub-K mean reduction into the quantization kernel, removing a separate pass over the data.

### 12. split the kernel into multiple files, enable parallel compiling

- **Commit:** `7688d781fa6022649daacf6b9c4ad267c83df6b4`
- **Author / Date:** xiaomingxu1995 (2025-05-28)
- **File:** `csrc/qattn/qk_int_sv_f8_cuda_sm89.cuh`
- **Backend:** `cuda`
- **Notes:** Splits the monolithic kernel into multiple source files to enable parallel compilation of the CUDA kernels.

### 13. fix bug when use 12.0

- **Commit:** `82eee4ea4e4397dd6b6c13614f87fdf290738494`
- **Author / Date:** sdbds (2025-11-25)
- **File:** `setup.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes a build/behavior issue when using CUDA 12.0.

### 14. fix same name issue in sm09_compile.py

- **Commit:** `d9704247a5139ab4c03bf7fc6b35cc0e2cbb5ea4`
- **Author / Date:** cooper (2025-11-18)
- **File:** `sageattention/sm90_compile.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: resolves a duplicate-symbol/name issue in sm09_compile.py for the Hopper compile path.

### 15. Fix regression from 9eefd87

- **Commit:** `93b30a3b27652423508852e77de5f2afb9846b39`
- **Author / Date:** Nicholas Kwan (2025-11-15)
- **File:** `setup.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes a regression introduced by the B200 compile support commit.

