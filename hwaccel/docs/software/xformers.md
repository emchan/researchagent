# Findings — xformers

Generated from [`findings.db`](../../findings.db) — 18 findings across 4 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `rocm` | 7 | `af84367eea46` (2026-06-11) | Remove hip attention code (fairinternal/xformers#1486) |
| `cuda` | 6 | `720adff2b021` (2026-02-13) | Stop bundling FlashAttention3 (fairinternal/xformers#1471) |
| `triton` | 4 | `14f0a4fc5ebb` (2025-12-25) | triton_splitk physical_page_idx back to int32 (fairinternal/xformers#1464) |
| `cpu` | 1 | `4656807cabad` (2025-10-28) | cutlass_blackwell import not crashing in CPU-only environment (fairinternal/xformers#1434) |
| **all** | **18** | | |

## Findings

### 1. Remove hip attention code (fairinternal/xformers#1486)

- **Commit:** `af84367eea46dba5da5b7b1ce55efc27904b4e79`
- **Author / Date:** bottler (2026-06-11)
- **File:** `.github/selective_ci/selective_ci.py`
- **Backend:** `rocm`
- **Notes:** Removes the bundled HIP attention code, consolidating AMD support onto other backends instead of a separate xFormers HIP kernel.

### 2. Recent updates from ROCm/xformers (#1257)

- **Commit:** `baf5eb1f07052c969b78dab9a31e74a167f6fcbf`
- **Author / Date:** Qianfeng (2025-07-10)
- **File:** `xformers/csrc/attention/hip_fmha/ck_fmha_util.h`
- **Backend:** `rocm`
- **Notes:** Merges recent upstream changes from the ROCm/xformers fork into the AMD-supported code paths.

### 3. Merge recent changes from ROCm xformers (#1196)

- **Commit:** `528e5ae2d344b76b5119acc227ea7fac93bb49d4`
- **Author / Date:** Qianfeng (2025-03-06)
- **File:** `xformers/csrc/attention/hip_fmha/generate_instances.py`
- **Backend:** `rocm`
- **Notes:** Merges further changes from ROCm xformers (Qianfeng), keeping the AMD memory-efficient attention kernel in sync.

### 4. export hip, paged and local improvements to triton_splitk (fairinternal/xformers#1397)

- **Commit:** `08d670ad25215c214100cc688690c4d11336235c`
- **Author / Date:** Jeremy Reizenstein (2025-06-18)
- **File:** `xformers/ops/fmha/_triton/splitk_kernels.py`
- **Backend:** `triton`
- **Notes:** Exports HIP, paged-attention and local-attention improvements into the triton_splitk memory-efficient kernel, so the Triton path (used on AMD) gains those features.

### 5. Fix ROCM build with py_limited_api

- **Commit:** `a1d8eb842371efb52dd042911efadf28a272e08f`
- **Author / Date:** danthe3rd (2025-06-10)
- **File:** `xformers/csrc/attention/hip_decoder/attention_forward_decoder.cpp`
- **Backend:** `rocm`
- **Notes:** Bugfix: fixes the ROCm build when using py_limited_api (stable ABI) wheels.

### 6. Update wheels matrix for ROCM + README update

- **Commit:** `5d4b92a5e5a9c6c6d4878283f47d82e17995b468`
- **Author / Date:** dan_the_3rd (2025-08-14)
- **File:** `README.md`
- **Backend:** `rocm`
- **Notes:** Updates the release wheel matrix for ROCm so AMD wheels are published for the current torch/ROCm combinations.

### 7. [AMD] Support qr_ks_vs_whole_k_prefetch pipeline (#1230)

- **Commit:** `9a2cd3efb5af132d3b29548d853adf6d86543813`
- **Author / Date:** Qianfeng (2025-03-20)
- **File:** `xformers/csrc/attention/hip_fmha/ck_tiled_fmha_fwd_setting.h`
- **Backend:** `rocm`
- **Notes:** [AMD] Adds the qr_ks_vs_whole_k_prefetch software-pipeline to the AMD memory-efficient attention kernel, prefetching the whole K block for better CDNA latency hiding.

### 8. AMD: Correct the condition for using merge_nhead_groups_seqlen_q (#1239)

- **Commit:** `836cd905aec62fa903643aaf791388d7a8be38f0`
- **Author / Date:** Qianfeng (2025-03-26)
- **File:** `xformers/csrc/attention/hip_fmha/ck_tiled_fmha_batched_infer_splitkv_smallq_dispatch.h`
- **Backend:** `rocm`
- **Notes:** AMD bugfix: corrects the condition for using merge_nhead_groups_seqlen_q in the AMD attention kernel.

### 9. cutlass_blackwell import not crashing in CPU-only environment (fairinternal/xformers#1434)

- **Commit:** `4656807cabad04fd5b5a6d6ab6988055459e321b`
- **Author / Date:** Xiaodong Wang (2025-10-28)
- **File:** `xformers/ops/fmha/cutlass_blackwell.py`
- **Backend:** `cpu`
- **Notes:** Bugfix: importing cutlass_blackwell no longer crashes in a CPU-only environment, so xFormers works without a GPU.

### 10. Enable Cutlass Blackwell attention (#1332)

- **Commit:** `115df95feecf99f2a7d85ee64650921e0b9207ec`
- **Author / Date:** sryap (2025-09-11)
- **File:** `tests/test_mem_eff_attention.py`
- **Backend:** `cuda`
- **Notes:** Enables the CUTLASS Blackwell attention kernel as a selectable xFormers backend.

### 11. [Cutlass Blackwell Attn] xformers integration of inference masks (#1336)

- **Commit:** `45aa3482899ea4024ce05f49f4b8715889fd4073`
- **Author / Date:** Aya Z. Ibrahim (2025-09-26)
- **File:** `xformers/ops/fmha/cutlass_blackwell.py`
- **Backend:** `cuda`
- **Notes:** Integrates inference masks into the CUTLASS Blackwell attention kernel.

### 12. Enable head dim = 64 in Cutlass Attn (Blackwell) (fairinternal/xformers#1427)

- **Commit:** `00a7a5f08b1ad3cc5970c6c2e5def39be1c1bc75`
- **Author / Date:** sryap (2025-10-17)
- **File:** `xformers/ops/fmha/cutlass_blackwell.py`
- **Backend:** `cuda`
- **Notes:** Enables head-dim 64 in the CUTLASS Blackwell attention kernel, widening its shape coverage.

### 13. fix splitk triton kernel int32 overflow (fairinternal/xformers#1462)

- **Commit:** `89d3014ffc622c370caabd48df5bcd27ee64f37f`
- **Author / Date:** Ning Wang (2025-12-23)
- **File:** `xformers/ops/fmha/_triton/splitk_kernels.py`
- **Backend:** `triton`
- **Notes:** Bugfix: fixes int32 overflow in the split-K Triton kernel index arithmetic.

### 14. triton_splitk physical_page_idx back to int32 (fairinternal/xformers#1464)

- **Commit:** `14f0a4fc5ebba681047b377ff84f5effb6a96439`
- **Author / Date:** Jeremy Reizenstein (2025-12-25)
- **File:** `xformers/ops/fmha/_triton/splitk_kernels.py`
- **Backend:** `triton`
- **Notes:** Bugfix: reverts triton_splitk physical_page_idx to int32, fixing an addressing regression in paged attention.

### 15. try to make varargs happy with triton 3.2 (fairinternal/xformers#1331)

- **Commit:** `13be5b51e9e6e0cc008d089764559cf4b8aa3b40`
- **Author / Date:** Jeremy Reizenstein (2025-03-16)
- **File:** `xformers/triton/vararg_kernel.py`
- **Backend:** `triton`
- **Notes:** Bugfix: adapts kernel varargs handling for Triton 3.2.

### 16. Disable PagedAttention with triton_splitK as it has correctness issues (eg on A100 with PT 2.7.1)

- **Commit:** `36c4d3b4ef42c7d5441a479ba25283f68b0da797`
- **Author / Date:** danthe3rd (2025-06-10)
- **File:** `tests/test_mem_eff_attention.py`
- **Backend:** `cuda`
- **Notes:** Disables PagedAttention with triton_splitK due to correctness issues (observed on A100 with PyTorch 2.7.1).

### 17. Stop bundling FlashAttention3 (fairinternal/xformers#1471)

- **Commit:** `720adff2b021f6f43957718514f5be3d10e36fb1`
- **Author / Date:** Luca Wehrstedt (2026-02-13)
- **File:** `xformers/ops/fmha/flash3.py`
- **Backend:** `cuda`
- **Notes:** Stops bundling FlashAttention3 sources, delegating FA3 to the external package.

### 18. Update Flash-Attention 3 + support deterministic mode (fairinternal/xformers#1425)

- **Commit:** `f204359461a275253641a647c4b87290a1be5ffe`
- **Author / Date:** dan_the_3rd (2025-10-06)
- **File:** `xformers/ops/fmha/flash3.py`
- **Backend:** `cuda`
- **Notes:** Updates Flash-Attention 3 and adds deterministic mode support.

