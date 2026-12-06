# Findings — deepspeed

Generated from [`findings.db`](../../findings.db) — 26 findings across 8 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `npu` | 7 | `f7a7177751cf` (2026-11-10) | [NPU] Fix the fused LAMB step and inference int4/int8 dequantization on Ascend (#9043) |
| `xpu` | 5 | `92661b29ff1e` (2026-11-15) | [Hybrid Engine] Enable XPU graph capture behind the explicit opt-in (#9007) |
| `rocm` | 4 | `a695f646974c` (2026-11-28) | Support quantizer on ROCM and gate fused_glu compatibility (#9168) |
| `metal` | 3 | `eba5d2739384` (2026-08-25) | Avoid redundant copies in MPS P2P staging (#8314) |
| `ipex` | 2 | `d8e15da43f97` (2026-03-02) | XPU use stock pytorch instead of Intel Extension for PyTorch (#7877) |
| `cuda` | 2 | `c6291b7e16d6` (2026-10-30) | ZeRO-3: copy offloaded master weights back to the device through pinned buffer (#8840) |
| `cpu` | 2 | `71ee91cf28a5` (2026-11-24) | Release the GIL during native CPU Adam updates (#9035) |
| `mlu` | 1 | `437226bf2207` (2026-08-04) | Fix MLU_Accelerator conformance to the DeepSpeedAccelerator ABC (#8208) |
| **all** | **26** | | |

## Findings

### 1. Add KLXPU (KUNLUNXIN XPU) accelerator (#8799)

- **Commit:** `91694726fef08b260ad72626f3ae5b8f72c81e30`
- **Author / Date:** Hangsong Gu (2026-10-19)
- **File:** `op_builder/klxpu/utils.py`
- **Backend:** `xpu`
- **Notes:** Adds the KLXPU (Kunlunxin XPU) accelerator backend, a new non-CUDA/NPU device family for DeepSpeed.

### 2. klxpu: enable cuda graph capture (#9042)

- **Commit:** `de6fcf18ba1d3395dbcf0c6d48060da263b82da8`
- **Author / Date:** Hangsong Gu (2026-11-12)
- **File:** `accelerator/klxpu_accelerator.py`
- **Backend:** `xpu`
- **Notes:** KLXPU: enables graph capture on the Kunlunxin XPU, porting the CUDA-graph style capture/replay path to that device.

### 3. XPU: register pinned host memory via Level Zero ext_memmap (#8887)

- **Commit:** `36b2ab3b2abe60658a1f9f0ee93641c4f90b4959`
- **Author / Date:** Ma, Guokai (2026-11-04)
- **File:** `accelerator/xpu_accelerator.py`
- **Backend:** `xpu`
- **Notes:** XPU: registers pinned host memory through the Level Zero ext_memmap extension, mapping pinned host buffers into device address space (SYCL/L0 analog of cudaHostRegister + cudaMemMap).

### 4. [Hybrid Engine] Enable XPU graph capture behind the explicit opt-in (#9007)

- **Commit:** `92661b29ff1e08e3b24a33053532d4b36526f9ed`
- **Author / Date:** Ma, Guokai (2026-11-15)
- **File:** `accelerator/xpu_accelerator.py`
- **Backend:** `xpu`
- **Notes:** Hybrid Engine: enables XPU graph capture behind an explicit opt-in flag so Intel GPU replay is selectable.

### 5. XPU use stock pytorch instead of Intel Extension for PyTorch (#7877)

- **Commit:** `d8e15da43f9745712d9e935b9266243e29da9f80`
- **Author / Date:** Ma, Guokai (2026-03-02)
- **File:** `op_builder/xpu/builder.py`
- **Backend:** `ipex`
- **Notes:** XPU: switches the Intel path to stock PyTorch instead of the Intel Extension for PyTorch (IPEX), removing the IPEX dependency now that upstream covers the ops.

### 6. Use C++20 for XPU op builders on torch 2.12+ (#8803)

- **Commit:** `dcd8595c234155a4c70ca9f3cd8c9cbef462cc3c`
- **Author / Date:** iLeGend (2026-10-13)
- **File:** `op_builder/xpu/async_io.py`
- **Backend:** `xpu`
- **Notes:** Uses C++20 for XPU op builders on torch 2.12+, keeping the SYCL/XPU extension builds compatible.

### 7. Implement graph operations for NPU accelerator (#8605)

- **Commit:** `478228b649fea185f1d6247baaef8ea28add3f3e`
- **Author / Date:** Venus-Tzz (2026-09-22)
- **File:** `accelerator/npu_accelerator.py`
- **Backend:** `npu`
- **Notes:** NPU: implements graph operations for the Ascend accelerator, providing graph capture/replay on Huawei NPU.

### 8. Register native pinned host memory with the CANN runtime for NPU (#8532)

- **Commit:** `0ca14e83161c6c8bd877404c722d559d452ec889`
- **Author / Date:** Venus-Tzz (2026-09-18)
- **File:** `accelerator/abstract_accelerator.py`
- **Backend:** `npu`
- **Notes:** NPU: registers native pinned host memory with the CANN runtime, so DeepSpeed's pinned offload buffers are host-pinned for Ascend (analog of cudaHostAlloc).

### 9.  Implement FusedLion, FusedLamb, and Quantizer ops for NPU accelerator (#8627)

- **Commit:** `2b14a066b8550bb21ba52f7d5c926dd8c5ae1d89`
- **Author / Date:** Venus-Tzz (2026-09-28)
- **File:** `op_builder/npu/__init__.py`
- **Backend:** `npu`
- **Notes:** NPU: implements FusedLion, FusedLamb and Quantizer ops for the Ascend accelerator.

### 10. [fix] NPU: RoPE correctness, inverse-frequency caching, and KV cache preallocation in the inference op (#8776)

- **Commit:** `a7c01f574e0af1206b384f6336716005d64bfa34`
- **Author / Date:** Venus-Tzz (2026-10-16)
- **File:** `op_builder/npu/inference.py`
- **Backend:** `npu`
- **Notes:** NPU bugfix: corrects RoPE, adds inverse-frequency caching and KV-cache preallocation in the Ascend inference op.

### 11. [NPU] Fix the fused LAMB step and inference int4/int8 dequantization on Ascend (#9043)

- **Commit:** `f7a7177751cf6bdd54779fd9fe4390489258a563`
- **Author / Date:** Venus-Tzz (2026-11-10)
- **File:** `op_builder/npu/fused_lamb.py`
- **Backend:** `npu`
- **Notes:** NPU bugfix: fixes the fused LAMB step and int4/int8 inference dequantization on Ascend.

### 12. [BUG] Replace deprecated `npu_apply_adam(_w)` with `torch._fused_adam(w)_` on NPU (#8640)

- **Commit:** `c456c0593dedc518fd2d31bd97efb4a7f2d6a2ec`
- **Author / Date:** Yinlei Sun (2026-10-09)
- **File:** `op_builder/npu/fused_adam.py`
- **Backend:** `npu`
- **Notes:** Bugfix: replaces the deprecated npu_apply_adam(_w) with torch._fused_adam(w)_ on NPU, tracking the Ascend torch_npu API change.

### 13. Fix async_io ops building error on Huawei Ascend NPU (#7894)

- **Commit:** `f88d0f8d4d10d7da913cfb601a0d83323a4fc25e`
- **Author / Date:** Huang Yifan (2026-03-12)
- **File:** `csrc/aio/py_lib/deepspeed_cpu_op.cpp`
- **Backend:** `npu`
- **Notes:** Bugfix: fixes async_io ops build failure on Huawei Ascend NPU.

### 14. Enable DeepSpeed support on Apple Silicon (MPS) with ZeRO Stage 1-3 (#8293)

- **Commit:** `64fcec6ba78b372716e9123c24112c149ad6f5a9`
- **Author / Date:** Zhipeng Wang (2026-08-23)
- **File:** `accelerator/abstract_accelerator.py`
- **Backend:** `metal`
- **Notes:** Enables DeepSpeed on Apple Silicon (MPS) with ZeRO stages 1-3, an Apple-GPU/Metal training path.

### 15. Avoid redundant copies in MPS P2P staging (#8314)

- **Commit:** `eba5d2739384bca8dd6343426df78c72f09a555d`
- **Author / Date:** Fu Xiaonan (2026-08-25)
- **File:** `deepspeed/comm/torch.py`
- **Backend:** `metal`
- **Notes:** MPS: avoids redundant copies in P2P staging on Apple Silicon.

### 16. Route isend/irecv to nonblocking backend methods and stage them as async on MPS (#8303)

- **Commit:** `9311fd559acc7bf6721d438bc817664391581bd4`
- **Author / Date:** Zhipeng Wang (2026-08-24)
- **File:** `deepspeed/comm/comm.py`
- **Backend:** `metal`
- **Notes:** MPS: routes isend/irecv to non-blocking backend methods and stages them asynchronously, fixing collective behavior on MPS.

### 17. Support quantizer on ROCM and gate fused_glu compatibility (#9168)

- **Commit:** `a695f646974c6c92da2a9028bbafde8bb28bad1e`
- **Author / Date:** Hongwei Chen (2026-11-28)
- **File:** `csrc/includes/reduction_utils.h`
- **Backend:** `rocm`
- **Notes:** ROCm: supports the quantizer op on ROCm and gates fused_glu compatibility for AMD.

### 18. Fix ROCm BF16 conversion intrinsics in inference v2 (#7843) (#7846)

- **Commit:** `dbc1b075a8fe155e5b488f947c7d74c229571b19`
- **Author / Date:** Masahiro Tanaka (2026-02-18)
- **File:** `deepspeed/inference/v2/kernels/includes/conversion_utils.h`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: fixes BF16 conversion intrinsics in inference v2 on AMD (CUDA intrinsics replaced with HIP equivalents).

### 19. Gate op compatibility on dskernels and ROCm support (#9150)

- **Commit:** `cfd9e7a7e298d1c0c15e5d0c9ce477ba2f3b243d`
- **Author / Date:** Hongwei Chen (2026-11-23)
- **File:** `csrc/includes/context.h`
- **Backend:** `rocm`
- **Notes:** ROCm: gates op compatibility on dskernels and ROCm support so unsupported AMD ops fall back cleanly.

### 20. fix: remove unnecessary shell=True in ROCm GPU architecture detection (#7915)

- **Commit:** `5ce3abbf2ae3d9c6a2f7b10b88ffe3f6455f85be`
- **Author / Date:** instantraaamen (2026-03-24)
- **File:** `op_builder/builder.py`
- **Backend:** `rocm`
- **Notes:** Bugfix: removes an unnecessary shell=True in ROCm GPU architecture detection.

### 21. Fix MLU_Accelerator conformance to the DeepSpeedAccelerator ABC (#8208)

- **Commit:** `437226bf22078984062a5796636d8140843a3997`
- **Author / Date:** Ehsan (2026-08-04)
- **File:** `accelerator/mlu_accelerator.py`
- **Backend:** `mlu`
- **Notes:** Bugfix: fixes MLU_Accelerator conformance to the DeepSpeedAccelerator ABC for Cambricon MLU devices.

### 22. Enable CUDA Graph for continuous rollouts (#8732)

- **Commit:** `0eb3a8bcc6d9a8775478e5377482c4bf2dd23c1c`
- **Author / Date:** nathon (2026-10-19)
- **File:** `accelerator/abstract_accelerator.py`
- **Backend:** `cuda`
- **Notes:** Enables CUDA Graph for continuous rollouts (RL generation), removing launch overhead during rollout loops.

### 23. ZeRO-3: copy offloaded master weights back to the device through pinned buffer (#8840)

- **Commit:** `c6291b7e16d65eab1c387f52f0acd5e206c5a996`
- **Author / Date:** pengdurice (2026-10-30)
- **File:** `deepspeed/runtime/zero/stage3.py`
- **Backend:** `cuda`
- **Notes:** ZeRO-3: copies offloaded master weights back to the device through a pinned host buffer, speeding optimizer-state reload.

### 24. Release the GIL during native CPU Adam updates (#9035)

- **Commit:** `71ee91cf28a58432322eacaadf9c46613237baf8`
- **Author / Date:** Xingjian Guo (2026-11-24)
- **File:** `csrc/adam/cpu_adam_impl.cpp`
- **Backend:** `cpu`
- **Notes:** CPU: releases the GIL during native CPU Adam updates so Python threads overlap with the SIMD optimizer kernel.

### 25. Fused CPU Adam step (#8841)

- **Commit:** `84481c333875abc8a47f1b0d07fdadddb8d70fd8`
- **Author / Date:** pengdurice (2026-11-13)
- **File:** `csrc/adam/cpu_adam.cpp`
- **Backend:** `cpu`
- **Notes:** CPU: adds a fused CPU Adam step kernel, reducing per-parameter overhead in CPU-offloaded optimization.

### 26. [XPU]Use host time to replace xpu time when IPEX version slower than 2.5. (#5796)

- **Commit:** `45b363504e716058647607a79e81e98786098cf5`
- **Author / Date:** YiSheng5 (2024-07-26)
- **File:** `accelerator/xpu_accelerator.py`
- **Backend:** `ipex`
- **Notes:** XPU: uses host time instead of XPU time when the IPEX version is older than 2.5, working around a missing device-timer API in old IPEX.

