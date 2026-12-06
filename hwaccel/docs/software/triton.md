# Findings — triton

Generated from [`findings.db`](../../findings.db) — 22 findings across 3 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `rocm` | 17 | `d820b154339b` (2026-11-30) | [AMD] Fix rounding-mode handling in FpToFpOp lowering (#12813) |
| `cuda` | 4 | `c57bf6d2cee5` (2026-08-11) | [TEST] Enable AMD multi-stream cuda graph test (#11247) |
| `cpu` | 1 | `9be042ce38a2` (2025-08-15) | [LANG] Expand tl.target_info and fail gracefully on CPU (#7869) |
| **all** | **22** | | |

## Findings

### 1. [AMD] Fix rounding-mode handling in FpToFpOp lowering (#12813)

- **Commit:** `d820b154339b79f721d32a74219710fadec72810`
- **Author / Date:** Umang Yadav (2026-11-30)
- **File:** `lib/Dialect/Triton/IR/Ops.cpp`
- **Backend:** `rocm`
- **Notes:** [AMD] Fixes rounding-mode handling in FpToFpOp lowering, correcting float-conversion numerics on the ROCm backend.

### 2. [AMD] Load the mbarrier state atomically in the wait loop (#12838)

- **Commit:** `82cd7d7d35f7d0a13e24f0425dbe847f680ef5dc`
- **Author / Date:** Aaryaman Vasishta (2026-11-29)
- **File:** `test/Conversion/amd/mbarrier_ops_to_llvm_cdna5.mlir`
- **Backend:** `rocm`
- **Notes:** [AMD] Loads the mbarrier state atomically in the wait loop, fixing a data race/hang in AMD barrier waits.

### 3. [AMD] Accept buffer descriptors and soffset in buffer atomic RMW/CAS ops (#12964)

- **Commit:** `b5c80913c2b489f50fd1fac47ac9ae5eda61669d`
- **Author / Date:** Justin Rosner (2026-11-27)
- **File:** `python/src/gluon_ir.cc`
- **Backend:** `rocm`
- **Notes:** [AMD] Accepts buffer descriptors and soffset in buffer atomic RMW/CAS ops, exposing AMD's buffer-atomic instructions to Triton kernels.

### 4. [AMD][Gluon] Fix scaled_downcast for CDNA4 verification and repeated registers (#12691)

- **Commit:** `2b7c54326a9a5b5d0265449890cf520a10dbfaa3`
- **Author / Date:** lijinpei-amd (2026-11-28)
- **File:** `python/test/gluon/test_frontend.py`
- **Backend:** `rocm`
- **Notes:** [AMD][Gluon] Fixes scaled_downcast for CDNA4 verification and repeated registers, a codegen bug on AMD CDNA4 low-precision downcasts.

### 5. [AMD][gfx1250] Extend the TDM copy reorder to non-scaled dots (#12880)

- **Commit:** `24667335dc5a6e0a0f94c68834d8e6cf5b0455dd`
- **Author / Date:** Yi Qian (2026-11-24)
- **File:** `test/TritonGPU/amd/amd-pipeline-tdm.mlir`
- **Backend:** `rocm`
- **Notes:** [AMD][gfx1250] Extends the TDM (tensor data mover) copy reorder to non-scaled dots, improving DMA/shared-memory overlap on gfx1250.

### 6. [AMD] Fix signed tl.atomic_max/min in intra-wave reduction (#12948)

- **Commit:** `116ce1aa1d1f79c707ff43ffa3cb36419f2231a1`
- **Author / Date:** Shotsan (2026-11-25)
- **File:** `test/Conversion/amd/tritongpu_to_llvm.mlir`
- **Backend:** `rocm`
- **Notes:** [AMD] Fixes signed tl.atomic_max/min in the intra-wave reduction, a correctness bug for signed atomics on AMD.

### 7. [AMD] Expose AMD LDS allocation to LLVM with static shared memory (#12715)

- **Commit:** `4b346ae4c225f75299cb9d9bea4238a2b6ef8276`
- **Author / Date:** Nick Riasanovsky (2026-11-17)
- **File:** `python/test/unit/language/test_compile_only.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Exposes AMD LDS (local data share) allocation to LLVM with static shared memory, enabling better LDS usage on CDNA.

### 8. [AMD][GLUON] Add bank conflict detection for padded shared layout (#12719)

- **Commit:** `d98b6b2a93cd5cc7720dabf61ff270cd54645156`
- **Author / Date:** Pengzhan Zhao (2026-11-13)
- **File:** `include/triton/Tools/GenericSwizzling.h`
- **Backend:** `rocm`
- **Notes:** [AMD][Gluon] Adds bank-conflict detection for padded shared layouts, letting AMD kernels avoid LDS bank conflicts.

### 9. [AMD] Support PartitionedSharedLayout in TDM Store/Scatter for CDNA5 (#12702)

- **Commit:** `edb9e623fb16bbe12353dcda224f01a8b1e6ffca`
- **Author / Date:** Kyle Wang (2026-11-10)
- **File:** `test/Conversion/amd/tritongpu_tdm_to_llvm.mlir`
- **Backend:** `rocm`
- **Notes:** [AMD] Supports PartitionedSharedLayout in TDM Store/Scatter for CDNA5, extending AMD tensor-DMA shared-memory layouts.

### 10. [AMD] Add `libdevice.ffs` for the HIP backend (#12736)

- **Commit:** `ecd97a63d120a6a5862dd0002a5544e8bb392a3b`
- **Author / Date:** Lei Zhang (2026-11-13)
- **File:** `python/test/unit/language/test_libdevice.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Adds libdevice.ffs for the HIP backend so find-first-set lowers to the AMD hardware instruction.

### 11. [AMD] Make release atomics cover writes from every warp (#12657)

- **Commit:** `1c53e566ef8f719ff9b69132a72ad943e5409492`
- **Author / Date:** Lei Zhang (2026-11-14)
- **File:** `include/triton/Conversion/TritonGPUToLLVM/TargetInfoBase.h`
- **Backend:** `rocm`
- **Notes:** [AMD] Makes release atomics cover writes from every warp, fixing a memory-ordering bug in AMD multi-warp release semantics.

### 12. [AMD] Use subarchitecture-aware target triples (#11532)

- **Commit:** `290d7da33057b6b1087e9e73d7acd8e5d0989bb1`
- **Author / Date:** Lei Zhang (2026-09-01)
- **File:** `python/test/unit/language/test_core.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Uses subarchitecture-aware target triples so codegen selects the correct AMD gfx target features.

### 13. [AMD] Search HIP_PATH, hipconfig, and ROCM_PATH for libamdhip64 (#7959)

- **Commit:** `168505669af03eaff535f56a27fd18fceaf30a09`
- **Author / Date:** Luna (2025-08-26)
- **File:** `third_party/amd/backend/driver.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Searches HIP_PATH, hipconfig and ROCM_PATH for libamdhip64, fixing ROCm runtime discovery on AMD installs.

### 14. [AMD] Enable Pingpong by default on gfx950 arch (#7697)

- **Commit:** `250b6eb9f533f43d1bb7fe2bafc0852869a4f5bb`
- **Author / Date:** Jungwook Park (2025-07-30)
- **File:** `third_party/amd/backend/compiler.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Enables the ping-pong (warp-specialized) scheduling model by default on gfx950, improving AMD GEMM pipelining.

### 15. [AMD] Fix fp8 conversions on architectures not natively supporting fnuz (#10458)

- **Commit:** `bb5acbe59153a49b1fb4d00b9cf1f4c6a1729e43`
- **Author / Date:** Alexander Weinrauch (2026-06-04)
- **File:** `python/test/unit/language/test_conversions.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Fixes FP8 conversions on architectures without native fnuz support, a correctness bug for FP8 on older AMD gfx targets.

### 16. [AMD][ConSan] Handle startup cluster barrier synchronization in multi-CTA kernels (#12646)

- **Commit:** `eaf56d5e020480ca8b65fa6d5b687ba480cc7838`
- **Author / Date:** PMylon (2026-11-10)
- **File:** `include/triton/Dialect/TritonGPU/Transforms/Utility.h`
- **Backend:** `rocm`
- **Notes:** [AMD][ConSan] Handles startup cluster-barrier synchronization in multi-CTA kernels, fixing a race/hang in AMD cluster kernels.

### 17. [AMD][CDNA5] Fix partition selection for transposing LDS loads (#12633)

- **Commit:** `0df169311f5d07fad29baeb1ddb05f83790e6081`
- **Author / Date:** PMylon (2026-11-12)
- **File:** `test/Conversion/amd/ds_transpose_cdna5.mlir`
- **Backend:** `rocm`
- **Notes:** [AMD][CDNA5] Fixes partition selection for transposing LDS loads, correcting shared-memory transpose on CDNA5.

### 18. [TEST] Enable AMD multi-stream cuda graph test (#11247)

- **Commit:** `c57bf6d2cee549ae584afb2cead6636c3fee586b`
- **Author / Date:** Keren Zhou (2026-08-11)
- **File:** `third_party/proton/test/test_profile.py`
- **Backend:** `cuda`
- **Notes:** [TEST] Enables the AMD multi-stream CUDA/HIP graph test, verifying graph capture works across streams on the ROCm backend.

### 19. [TESTING] Use context manager to disable GC during CUDA graph capture (#10712)

- **Commit:** `758c62f228c181f08277a9775abb1b29b537b784`
- **Author / Date:** Keren Zhou (2026-06-24)
- **File:** `python/triton/testing.py`
- **Backend:** `cuda`
- **Notes:** [TESTING] Uses a context manager to disable GC during CUDA graph capture, avoiding non-deterministic capture failures when objects are collected mid-capture.

### 20. [KERNELS] vllm compatible version of CUDA Graph tracing for expert parallelism (#8563)

- **Commit:** `3c2e6f87d63e51b657e755d8965b5632233260b7`
- **Author / Date:** Keren Zhou (2025-10-28)
- **File:** `python/triton_kernels/bench/bench_mlp.py`
- **Backend:** `cuda`
- **Notes:** [KERNELS] Adds a vLLM-compatible CUDA Graph tracing path for expert parallelism, enabling graph-replayed MoE dispatch/combine.

### 21. [GSan] Add helpers to export cuMemHandle pointer ranges (#10578)

- **Commit:** `bfb8498fe774657c2d7cbfa8066990f0a5907f44`
- **Author / Date:** peterbell10 (2026-06-16)
- **File:** `python/test/gsan/test_allocator.py`
- **Backend:** `cuda`
- **Notes:** [GSan] Adds helpers to export cuMemHandle pointer ranges, instrumenting CUDA VMM/unified allocations for the GPU sanitizer.

### 22. [LANG] Expand tl.target_info and fail gracefully on CPU (#7869)

- **Commit:** `9be042ce38a23a1dbaba21fc16e5a1f8f0cc2ff5`
- **Author / Date:** peterbell10 (2025-08-15)
- **File:** `python/triton/language/target_info.py`
- **Backend:** `cpu`
- **Notes:** [LANG] Expands tl.target_info and fails gracefully on CPU, giving clearer diagnostics when a kernel is launched on a host/CPU target.

