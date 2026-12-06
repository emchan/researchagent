# Findings — deep-gemm

Generated from [`findings.db`](../../findings.db) — 16 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 16 | `5081f8513af5` (2026-10-19) | Fix mega_mhc split barriers under CUDA graph replay (#478) |
| **all** | **16** | | |

## Findings

### 1. Fix mega_mhc split barriers under CUDA graph replay (#478)

- **Commit:** `5081f8513af57e61696de4f4f04b0e707ffb503e`
- **Author / Date:** LightSeek Foundation (2026-10-19)
- **File:** `deep_gemm/include/deep_gemm/impls/sm100_mega_mhc.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes mega_mhc split barriers breaking under CUDA graph replay — the split-barrier state was not replay-safe, so graphed MoE kernels deadlocked/produced wrong results.

### 2. Fix a race condition where in-flight tensormaps are updated in-place (#343)

- **Commit:** `1f6f3f378920ccb5cc036ef43eb3f5972e921713`
- **Author / Date:** Ivan Komarov (2026-07-06)
- **File:** `deep_gemm/include/deep_gemm/impls/sm90_fp8_gemm_1d1d.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes a race where in-flight TMA tensormaps were updated in place, which could corrupt a descriptor another CTA was still reading.

### 3. Fix sync issue of TMEM alloc/dealloc (#292)

- **Commit:** `d30fc36c8f229f4f873b90a492f6e19e6e610923`
- **Author / Date:** Ray Wang (2026-03-22)
- **File:** `deep_gemm/include/deep_gemm/impls/sm100_bf16_gemm.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes a synchronization issue in tensor-memory (TMEM) alloc/dealloc on SM100, preventing use of freed accumulator memory between warpgroups.

### 4. Fix a sync issue in SM100 MQA logits (#285)

- **Commit:** `477618cd51baffca09c4b0b87e97c03fe827ef03`
- **Author / Date:** Ray Wang (2026-02-03)
- **File:** `deep_gemm/include/deep_gemm/impls/sm100_fp8_mqa_logits.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes a sync issue in the SM100 MQA logits kernel.

### 5. Fix Mega MoE task info slot release ordering (#441)

- **Commit:** `78b69000794d0937b47ae3387eff7663410264d1`
- **Author / Date:** Zhean Xu (2026-09-14)
- **File:** `deep_gemm/include/deep_gemm/ptx/ld_st.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes Mega MoE task-info slot release ordering, a race in the persistent megakernel's work queue.

### 6. [Public release 26/04] Introducing Mega MoE, FP4 Indexer and other features/fixes (#304)

- **Commit:** `7f2a703ed51ac1f7af07f5e1453b2d3267d37d50`
- **Author / Date:** Chenggang Zhao (2026-04-17)
- **File:** `csrc/indexing/main.cu`
- **Backend:** `cuda`
- **Notes:** Introduces Mega MoE (a fully fused MoE megakernel) and an FP4 Indexer for the retrieval/attention selection path.

### 7. Update FP8 epilogues and paged sparse MQA alignment (#471)

- **Commit:** `1fc9c66975ee322d628b3288534ca0e9ce12a64d`
- **Author / Date:** Chenggang Zhao (2026-10-14)
- **File:** `csrc/apis/attention.hpp`
- **Backend:** `cuda`
- **Notes:** Updates FP8 epilogues and paged sparse MQA alignment, refining the Blackwell FP8 GEMM epilogue and page-table alignment.

### 8. Add SM100 kernels (#201)

- **Commit:** `59f2c07cf28fa2bdc09e495d1c8da8141120eab4`
- **Author / Date:** Simon Mo (2025-09-29)
- **File:** `csrc/apis/attention.hpp`
- **Backend:** `cuda`
- **Notes:** Adds SM100 (Blackwell) tcgen05-based GEMM kernels with UMMA, TMEM accumulators and 2-CTA cluster support.

### 9. Add SM90 kernels (#200)

- **Commit:** `80ceeb2c76436e3e2c0ffd1dedcc187e0fc20930`
- **Author / Date:** Chenggang Zhao (2025-09-29)
- **File:** `csrc/apis/attention.hpp`
- **Backend:** `cuda`
- **Notes:** Adds SM90 (Hopper) WGMMA/TMA GEMM kernels to the library.

### 10. Fix TMA multicast bugs

- **Commit:** `b4ecf9c3ffbb571b691f24a3b7661edd475565b1`
- **Author / Date:** Chenggang Zhao (2025-04-07)
- **File:** `deep_gemm/jit_kernels/gemm.py`
- **Backend:** `cuda`
- **Notes:** Fixes TMA multicast bugs in the producer warpgroup, correcting broadcast loads shared across a CTA cluster.

### 11. Support TMA multicast on B with m_grouped_gemm_contiguous. (#88)

- **Commit:** `891f35adf508bdc46b9becfb4883712d60788dc6`
- **Author / Date:** yukuai26 (2025-04-21)
- **File:** `deep_gemm/include/deep_gemm/fp8_gemm.cuh`
- **Backend:** `cuda`
- **Notes:** Supports TMA multicast of operand B in m_grouped_gemm_contiguous, reducing DRAM traffic for grouped MoE GEMMs.

### 12. Performance: BlockTile 256x128 optimizations enable 1500+ TFLOPS FP8 performance on the H800-SXM platform

- **Commit:** `97575bf1c6009f7e8d1ae6388aeafcd8f57cf73a`
- **Author / Date:** sazc (2025-04-08)
- **File:** `deep_gemm/include/deep_gemm/fp8_gemm.cuh`
- **Backend:** `cuda`
- **Notes:** BlockTile 256x128 optimizations enabling 1500+ TFLOPS FP8 on H800-SXM, a GEMM tiling/perf improvement.

### 13. fix: k_grouped_fp8_gemm_nt_contiguous crashes with n = 768 on H100 (#238)

- **Commit:** `35c4bc87713726d048f65275f6f1b551a4e7a6dc`
- **Author / Date:** Xin Qiu (2026-02-25)
- **File:** `deep_gemm/include/deep_gemm/impls/sm90_fp8_gemm_1d1d.cuh`
- **Backend:** `cuda`
- **Notes:** Bugfix: k_grouped_fp8_gemm_nt_contiguous crashed with n=768 on H100 (grouped-FP8 kernel sizing bug).

### 14. fix: use SM90ArchSpec instead of SM100ArchSpec in sm90_bf16_k_grouped_gemm

- **Commit:** `6be0eb31d9bf897b2396157a410fc06d8e5b0cdc`
- **Author / Date:** yurekami (2026-01-01)
- **File:** `csrc/jit_kernels/impls/sm90_bf16_gemm.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: used SM100ArchSpec instead of SM90ArchSpec in sm90_bf16_k_grouped_gemm, so the Hopper grouped-BF16 kernel got wrong Hopper arch constraints.

### 15. [add] fix smem_barrier size in wgrad way (#122)

- **Commit:** `3fc6728dee6515eb7702a0c94dfb7921b02d8527`
- **Author / Date:** fy1214 (2025-07-02)
- **File:** `deep_gemm/jit_kernels/gemm.py`
- **Backend:** `cuda`
- **Notes:** Fixes the shared-memory barrier size in the weight-gradient path, correcting a smem allocation bug.

### 16. Weight gradient kernels for dense and MoE models (#95)

- **Commit:** `04278f6dee2a7b9da5d881fa40b24ad27dfac0f6`
- **Author / Date:** Zhean Xu (2025-05-14)
- **File:** `deep_gemm/include/deep_gemm/fp8_gemm.cuh`
- **Backend:** `cuda`
- **Notes:** Adds weight-gradient (wgrad) kernels for dense and MoE models, extending DeepGEMM beyond forward inference.

