# Findings — sycl-tla

Generated from [`findings.db`](../../findings.db) — 18 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `sycl` | 18 | `3091ee426b39` (2026-11-20) | Support named barrier feature, (depends on IGC version >=2.36.0) (#812) |
| **all** | **18** | | |

## Findings

### 1. FIX BMG GEMM Performance regression (#846)

- **Commit:** `87f6850680a580654b9ea2c80dbc01aeb36ad231`
- **Author / Date:** taozha2 (2026-08-10)
- **File:** `examples/cute/tutorial/xe_gemm.cpp`
- **Backend:** `sycl`
- **Notes:** Performance bugfix for GEMM on Intel Arc Battle-Mage (BMG) GPUs; restores GEMM performance after a regression.

### 2. Fix BMG load issue bettwen arch

- **Commit:** `cbb83f9f22cb3ffb1b2ddacc91fa81bb11d93577`
- **Author / Date:** Chen Xi (2026-08-10)
- **File:** `include/cute/arch/copy_xe_2d.hpp`
- **Backend:** `sycl`
- **Notes:** Fixes a data-load issue on the BMG GPU architecture across arch variants.

### 3. Add LSE (log-sum-exp) output to FMHA forward kernel + sequence-parallel validation example (#848)

- **Commit:** `1cd9e7dea030ec04bb2b68b4ca6c170b70f6ac2b`
- **Author / Date:** Luo Yu (2026-08-11)
- **File:** `examples/06_bmg_flash_attention/06_xe_fmha_fwd_lse.cpp`
- **Backend:** `sycl`
- **Notes:** Adds log-sum-exp (LSE) output to the Flash Memory-Efficient Attention (FMHA) forward kernel, enabling correct softmax recombination across chunks.

### 4. Support named barrier feature, (depends on IGC version >=2.36.0) (#812)

- **Commit:** `3091ee426b39e870c0f5f7499cbb24678b5a86aa`
- **Author / Date:** Jiexin-Zheng (2026-11-20)
- **File:** `include/cute/arch/xe_named_barrier.hpp`
- **Backend:** `sycl`
- **Notes:** Adds named-barrier support to the SYCL interface (requires Intel Graphics Compiler >= 2.36.0), improving synchronization control on Intel GPUs.

### 5. xe_epilogue: fix identity fast path double-rounding and add EpilogueTile divisibility guard (#832)

- **Commit:** `6601377d25d3bb7cb2be0df6faf48f732a20a3e8`
- **Author / Date:** taozha2 (2026-06-26)
- **File:** `include/cutlass/epilogue/collective/xe_epilogue.hpp`
- **Backend:** `sycl`
- **Notes:** Fixes double-rounding in the Xe epilogue identity fast path and adds an EpilogueTile divisibility guard, improving numeric correctness of fused epilogues.

### 6. Fix register spills in XeRowBroadcast/XeColBroadcast by removing full… (#815)

- **Commit:** `aa72abbdcc8e3949fd3340ac3f9b5c54fd656783`
- **Author / Date:** Marcin Spoczynski (2026-06-25)
- **File:** `include/cutlass/epilogue/fusion/xe_visitor.hpp`
- **Backend:** `sycl`
- **Notes:** Reduces register spills in the Xe row/column broadcast (XeRowBroadcast/XeColBroadcast) operations to improve occupancy.

### 7. tools: util: adding memory-budget-based bounded buffer for EventManager (#795)

- **Commit:** `357f75c57a962d6ced7e3d5f821276a494ee2aa4`
- **Author / Date:** Jiexin-Zheng (2026-05-13)
- **File:** `tools/util/include/cutlass/util/sycl_event_manager.hpp`
- **Backend:** `sycl`
- **Notes:** Adds a memory-budget-based bounded buffer to the EventManager, bounding SYCL event/pipeline memory usage.

### 8. add Handler-less and Event-less support in launch APIs (#794)

- **Commit:** `456c4bcba55d92ad31c0d7fd5fd15824ac29e8c7`
- **Author / Date:** taozha2 (2026-05-11)
- **File:** `include/cute/util/compat/launch.hpp`
- **Backend:** `sycl`
- **Notes:** Adds handler-less and event-less support in the launch APIs to cut kernel launch overhead on Intel GPUs.

### 9. use event-less launch when profiling is disabled in GemmUniversalAdapter (#803)

- **Commit:** `408ce6d78aea612b2139da15ce5a4d68d19a431d`
- **Author / Date:** Jiexin-Zheng (2026-05-14)
- **File:** `benchmarks/flash_attention/benchmark_runner.hpp`
- **Backend:** `sycl`
- **Notes:** Uses event-less kernel launch when profiling is disabled in the GEMM universal adapter, reducing launch latency.

### 10. subbyte reorder (#793)

- **Commit:** `c765a2f63ea0797cdc5624eff1c60f43981afb0d`
- **Author / Date:** jiyang1011 (2026-05-07)
- **File:** `test/unit/cute/intel_xe/reorder.cpp`
- **Backend:** `sycl`
- **Notes:** Reorders sub-byte (quantized) data to enable efficient loads.

### 11. [Bug Fix]fix rem mask of SDPA (#813)

- **Commit:** `248dfc9fa32208dbbe29fcb9fbe65066b4378ad5`
- **Author / Date:** Luo Yu (2026-05-27)
- **File:** `applications/flash_attention_v2/collective/xe_fmha_fwd_mainloop.hpp`
- **Backend:** `sycl`
- **Notes:** Fixes the remainder mask in the Scaled Dot Product Attention (SDPA) kernel, correcting attention masking.

### 12. Fix sub-byte pointer arithmetic and zero buffer allocation in grouped gemm (#790)

- **Commit:** `b4f7216580a48b1d443d0c6e85dc7a72105bbdbb`
- **Author / Date:** Zhang, Rong A (2026-04-30)
- **File:** `examples/10_bmg_grouped_gemm_mixed_dtype/bmg_grouped_gemm_mixed_dtype_runner.hpp`
- **Backend:** `sycl`
- **Notes:** Fixes sub-byte pointer arithmetic and zero-buffer allocation in grouped GEMM (MoE), correcting memory addressing for quantized data.

### 13. docs: clean up NV references, make public repo Intel-first (#821)

- **Commit:** `055a0427efcb9c2f95fad097278f2e96bfaaf3c7`
- **Author / Date:** manvendrasingh21 (2026-07-06)
- **File:** `README.md`
- **Backend:** `sycl`
- **Notes:** Rebases the public repo from the NVIDIA/CUTLASS fork to be Intel-first, reflecting its lineage as a CUTLASS fork for Intel GPUs via SYCL.

### 14. Add SYCL subgroup lane index to canonical_lane_idx() (#816)

- **Commit:** `6c012b63cad72f5abf845a4482458b20ddb16180`
- **Author / Date:** Marcin Spoczynski (2026-05-29)
- **File:** `include/cutlass/cutlass.h`
- **Backend:** `sycl`
- **Notes:** Adds SYCL subgroup lane-index support to canonical_lane_idx for correct thread indexing on Intel GPUs.

### 15. api: use SPIRVScope type for 3-param split barrier overload (#810)

- **Commit:** `7f0cbaacd45e525a87fb000f1b467a5b5d31ec7b`
- **Author / Date:** leslie~ (2026-05-20)
- **File:** `applications/dual_gemm/collective/xe_dual_gemm_mma.hpp`
- **Backend:** `sycl`
- **Notes:** Uses the SPIRVScope type for the 3-param split-barrier overload in the SYCL API.

### 16. BMG G31 support (#755)

- **Commit:** `f69bcdfb8f14f6730a0832d3880f8203d8400436`
- **Author / Date:** Vidya Galli (2026-03-23)
- **File:** `python/cutlass_library/generator.py`
- **Backend:** `sycl`
- **Notes:** Adds support for the Intel Arc Battle-Mage G31 GPU (Xe2 architecture), a new non-CUDA hardware target.

### 17. Fix fa decode memory bandwidth computation in 06_bmg_flash_attention … (#778)

- **Commit:** `622dde299c2b3b64ef7f3014349e028f17242e40`
- **Author / Date:** Jincheng Miao (2026-04-24)
- **File:** `examples/06_bmg_flash_attention/xe_fmha_fwd_runner.hpp`
- **Backend:** `sycl`
- **Notes:** Fixes the flash-attention decode memory-bandwidth computation in the BMG flash-attention benchmark, improving decode throughput.

### 18. Upstream CRI code (#833)

- **Commit:** `d54352dffe8daab532abd88fc6ab0e9c9fbc6d62`
- **Author / Date:** Anup Renikunta (2026-07-09)
- **File:** `include/cute/arch/mma_xe.hpp`
- **Backend:** `sycl`
- **Notes:** Brings in Crescent Island (CRI, Xe3p) code, extending support to the next Intel GPU generation.

