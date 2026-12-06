# Findings — cutlass

Generated from [`findings.db`](../../findings.db) — 18 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 18 | `f6eabbda131f` (2026-11-25) | Add compile-time epilogue activation to SM120 CuTe DSL GEMM (#3742) |
| **all** | **18** | | |

## Findings

### 1. Skip CUDA graph PDL tutorial tests on SM80 (#3906)

- **Commit:** `dc6ae46eb5a735a0c2cf96c0b06196caadf8ea31`
- **Author / Date:** Zekun Fan (2026-11-19)
- **File:** `cutlass_cicd/cutedsl/tests/examples.py`
- **Backend:** `cuda`
- **Notes:** Skips the CUDA-graph PDL (programmatic dependent launch) tutorial tests on SM80, since PDL graph capture requires Hopper+; documents the hardware requirement.

### 2. Fixed compilation error when using StreamK scheduler + PDL. (#2686)

- **Commit:** `b2ca083d2bb96c41d9b3c5a930637c641f6669bf`
- **Author / Date:** Qi Yuhang (2025-10-22)
- **File:** `include/cutlass/gemm/kernel/sm90_tile_scheduler_stream_k.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes a compilation error when combining the Stream-K scheduler with PDL (programmatic dependent launch).

### 3. Fix SM90 beta=1 hang and stream-K launch errors (#2172)

- **Commit:** `6c6b78550e0752309c1f85dc9c1f6e636c8d751c`
- **Author / Date:** Jack Kosaian (2025-03-13)
- **File:** `include/cutlass/gemm/kernel/sm90_gemm_array_tma_warpspecialized_cooperative.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes an SM90 hang with beta=1 and stream-K launch errors — a deadlock/launch bug in the Hopper collective.

### 4. [CuTeDSL] Distributed example, using TMA load to access remote memory rank-by-rank, reducing in cta, broadcast result to all ranks by multimem TMA store (#2970)

- **Commit:** `8dbce014737cd2aa2e7ec58a204703645d8139a0`
- **Author / Date:** aragorn-guan (2026-02-11)
- **File:** `examples/python/CuTeDSL/distributed/all_reduce_tma.py`
- **Backend:** `cuda`
- **Notes:** Adds a distributed example that uses TMA loads to read remote peer memory rank-by-rank, reduces within the CTA, and broadcasts via multimem TMA store — GPU-initiated peer/host-device data movement without cudaMemcpy.

### 5.  Replace fence proxy to the latest routine code in examples/distributed/all_reduce_tma.py (#3027)

- **Commit:** `f9a5f76b7a4f4298d4ec4039c9ae2a673c9fab93`
- **Author / Date:** aragorn-guan (2026-02-14)
- **File:** `examples/python/CuTeDSL/distributed/all_reduce_tma.py`
- **Backend:** `cuda`
- **Notes:** Replaces the fence-proxy call with the current routine in the all_reduce_tma example, fixing the multicast/membar ordering for NVLS all-reduce.

### 6. new example with TMA prefetch feature targeting for DRAM latency bound cases (#2881)

- **Commit:** `3f4c086d09bd1dc55defb955862f333893bbb28b`
- **Author / Date:** questa-quan-wang (2025-12-23)
- **File:** `examples/python/CuTeDSL/blackwell/dense_blockscaled_gemm_persistent_prefetch.py`
- **Backend:** `cuda`
- **Notes:** Adds a TMA-prefetch example targeting DRAM-latency-bound cases, using prefetch to hide memory latency.

### 7. Fix out-of-bounds TMA access in wgmma_tma_sm90 tutorial (#2945)

- **Commit:** `0edaa6e47dcc83e7f09576034cc74e3f85c235ae`
- **Author / Date:** Johnsonms (2026-01-22)
- **File:** `examples/cute/tutorial/hopper/wgmma_tma_sm90.cu`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes an out-of-bounds TMA access in the wgmma_tma_sm90 tutorial.

### 8. examples/77: one setmaxnreg for fwd warpgroup 3; tcgen05.wait::ld before TMEM stats releases (#3798)

- **Commit:** `87a5dc63939551f910647e4789a8f8f77ad97003`
- **Author / Date:** builtin-pb (2026-11-06)
- **File:** `examples/77_blackwell_fmha/collective/sm100_fmha_fwd_mainloop_tma_warpspecialized.hpp`
- **Backend:** `cuda`
- **Notes:** examples/77: issues one setmaxnreg for forward warpgroup 3 and adds tcgen05.wait::ld before releasing TMEM, fixing a tensor-memory release race on Blackwell.

### 9. [examples/93] Wait for the Acc2 tcgen05.ld before releasing TMEM (#3652)

- **Commit:** `99346f98ad0739213bb4113d97963335ddf64118`
- **Author / Date:** Sreeram Vennam (2026-11-06)
- **File:** `examples/93_blackwell_low_latency_gqa/tgv_gqa.cuh`
- **Backend:** `cuda`
- **Notes:** examples/93: waits for the Acc2 tcgen05.ld to complete before releasing TMEM, fixing a use-after-free race on Blackwell tensor memory.

### 10. [examples/77] Order each load-warp lane's acquire before the TMA (#3654)

- **Commit:** `76dfbbe5111c95bd1d15d020033d1a6cdc039c38`
- **Author / Date:** Sreeram Vennam (2026-11-06)
- **File:** `examples/77_blackwell_fmha/collective/sm100_fmha_load_tma_warpspecialized.hpp`
- **Backend:** `cuda`
- **Notes:** examples/77: orders each load-warp lane's acquire before the TMA, fixing a synchronization/ordering bug in the Hopper FMHA example.

### 11. [SM120] Add ptr-array TMA collective for tensor/token-scaled FP8 grouped GEMM (#3280)

- **Commit:** `0ce648f53f9573b398e4f065a0b65e30463e9fac`
- **Author / Date:** Tyler (2026-06-13)
- **File:** `include/cutlass/gemm/collective/collective_mma.hpp`
- **Backend:** `cuda`
- **Notes:** SM120: adds a pointer-array TMA collective for tensor/token-scaled FP8 grouped GEMM, enabling paged TMA descriptor arrays for MoE on GeForce Blackwell.

### 12. Fix SM89 FP8 blockwise swizzle scale indexing (#3394)

- **Commit:** `b50d8fd7196e1c5801c1bd8edf1d64e4bf9add6c`
- **Author / Date:** Yonghyun Gwon (2026-08-06)
- **File:** `include/cutlass/gemm/kernel/gemm_universal_blockwise.h`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes SM89 FP8 blockwise swizzle scale indexing, correcting per-block scale addressing on Ada.

### 13. Fix ScaledBasis equality for mismatched bases, add SM120 sparse metadata K assert (#3427)

- **Commit:** `976d0521f0d3f48b2c20466cd0d150b90f1aac36`
- **Author / Date:** David Kogan (2026-08-05)
- **File:** `include/cute/numeric/arithmetic_tuple.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes ScaledBasis equality for mismatched bases and adds an SM120 sparse-metadata divisibility assert.

### 14. [Bug Fix]Set NumSplitsM to 1 when TileShapeM < 128 in sm90 fp8 blockwise scaling CollectiveMma (#2965)

- **Commit:** `2fafefb7b9c7e233c1cfb258f38139a6406d1511`
- **Author / Date:** Qi Yuhang (2026-01-23)
- **File:** `include/cutlass/gemm/collective/sm90_mma_array_tma_gmma_ss_warpspecialized_fp8_blockwise_scaling.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: sets NumSplitsM to 1 when TileShapeM < 128 in the SM90 FP8 blockwise-scaling CollectiveMma, fixing split-M addressing.

### 15. [Bug Fix]Bypass launch grids for SM120 Kernel with SM90 Mainloop & SM100 TileScheduler (#2865)

- **Commit:** `ebf3165efba92012b4f0eff001bc22d9a4e2af39`
- **Author / Date:** Qi Yuhang (2025-12-18)
- **File:** `include/cutlass/gemm/kernel/sm90_gemm_tma_warpspecialized_cooperative.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: bypasses launch grids for SM120 kernels built with an SM90 mainloop and SM100 tile scheduler, avoiding invalid grid configuration.

### 16. Preserve Blackwell example performance across CUDA backends (#3370)

- **Commit:** `c900acd605e907f88b4554d59924893dcc19a3c3`
- **Author / Date:** myu-guo (2026-07-08)
- **File:** `examples/python/CuTeDSL/cute/blackwell/kernel/attention/mamba2_ssd/mamba2_ssd.py`
- **Backend:** `cuda`
- **Notes:** Preserves Blackwell example performance across CUDA backends/driver versions, avoiding regressions from backend changes.

### 17. Add compile-time epilogue activation to SM120 CuTe DSL GEMM (#3742)

- **Commit:** `f6eabbda131fd4c29f6d8d6e6e23af01bcc4ac9a`
- **Author / Date:** Charles xu (2026-11-25)
- **File:** `examples/python/CuTeDSL/cute/blackwell_geforce/kernel/dense_gemm/dense_gemm.py`
- **Backend:** `cuda`
- **Notes:** Adds compile-time epilogue activation to the SM120 CuTe DSL GEMM so the epilogue is specialized at build time rather than branched at runtime.

### 18. Enable tcgen05 blockscaled ops on Thor SM110 (#3283)

- **Commit:** `becfce08cdb571497ed2c0813a0838e9ab472f47`
- **Author / Date:** xiangg-nv (2026-06-16)
- **File:** `python/CuTeDSL/cutlass/cute/nvgpu/tcgen05/copy.py`
- **Backend:** `cuda`
- **Notes:** Enables tcgen05 block-scaled ops on Thor (SM110), extending Blackwell tensor-core MMA to the automotive/embedded part.

