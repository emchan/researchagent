# Findings — pytorch

Generated from [`findings.db`](../../findings.db) — 52 findings across 7 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 14 | `8d5a3010668c` (2026-11-25) | [CachingHostAllocator] Add thread-routed pinned host memory pools (#200762) |
| `rocm` | 11 | `f2a2d5338c8c` (2026-11-26) | [ROCm] Choose the hipMemImportFromShareableHandle fd form at runtime in the caching alloca |
| `cpu` | 8 | `f324abd6ddfb` (2026-11-23) | Faster NEON uint8 F.interpolate kernels for bilinear, bicubic, lanczos (#205668) |
| `xpu` | 6 | `78e5a04f4e86` (2026-11-28) | [xpu] Fix from_blob on pinned host memory (#206921) |
| `amx` | 6 | `96afbf4f37a4` (2026-09-17) | Flash Attention 3 - CPU (AMX - GEMM and AVX - Softmax overlap) (#191780) |
| `metal` | 5 | `2f8ab2eccb7c` (2026-11-30) | [MPS] Keep wide contiguous softmax rows in registers (#206248) |
| `ipex` | 2 | `d62a80adc344` (2023-07-04) | remove ipex backend (#104329) |
| **all** | **52** | | |

## Findings

### 1. [ROCm] Choose the hipMemImportFromShareableHandle fd form at runtime in the caching allocator (#205966) (#205966)

- **Commit:** `f2a2d5338c8c6eb511d1a9af34d529383fbb8196`
- **Author / Date:** Chaitanya Poluri (2026-11-26)
- **File:** `c10/cuda/CUDACachingAllocator.cpp`
- **Backend:** `rocm`
- **Notes:** ROCm: the HIP caching allocator now selects the hipMemImportFromShareableHandle fd form (POSIX fd vs. syncable handle) at runtime instead of at compile time, fixing IPC/host-device memory import across ROCm versions.

### 2. [SymmMem][ROCm] Choose the hipMemImportFromShareableHandle fd form at runtime (#205968) (#205968)

- **Commit:** `205e1e1fca6c6634bff5b06691d6648a4f72fe9a`
- **Author / Date:** Chaitanya Poluri (2026-11-26)
- **File:** `torch/csrc/distributed/c10d/symm_mem/CUDASymmetricMemory.cu`
- **Backend:** `rocm`
- **Notes:** SymmMem on ROCm picks the hipMemImportFromShareableHandle fd form at runtime, so symmetric-memory (peer-mapped) buffers can be exported/imported on AMD GPUs regardless of runtime variant.

### 3. [ROCm] Respect node priority in CUDA graph instantiate on ROCm 10.2+ (#205744)

- **Commit:** `747a7b004a051a5ae569aad9e906a89508ed3e0a`
- **Author / Date:** Chinmay Kuchinad (2026-11-20)
- **File:** `aten/src/ATen/cuda/CUDAGraph.cpp`
- **Backend:** `rocm`
- **Notes:** ROCm: respects node priority when instantiating CUDA/HIP graphs on ROCm 10.2+, so graph-captured work keeps its scheduling priority on AMD GPUs (graph feature ported to non-CUDA).

### 4. [ROCm][CK] gfx942 BM64 D128 group-mode FMHA instances and opt-in no-LSE inference (#200866) (#200866)

- **Commit:** `6936fc21ec2e8f70d31249bd66a35338285a5045`
- **Author / Date:** Wenjie Yang (2026-11-20)
- **File:** `aten/src/ATen/native/transformers/hip/flash_attn/ck/mha_varlen_fwd_ck.hip`
- **Backend:** `rocm`
- **Notes:** ROCm: adds Composable Kernel (CK) gfx942 BM64/D128 group-mode FMHA (flash attention) kernel instances plus opt-in no-LSE inference, extending AMD-native attention kernels.

### 5. [PyTorch][ROCm] Allow CK SDPA kernels on gfx1250 and test CK SDPA head dims (#205552)

- **Commit:** `1a2fb1cdcda7f865adf5a1b1c34d82e39f714197`
- **Author / Date:** Hao Wu (2026-11-23)
- **File:** `aten/src/ATen/native/transformers/hip/flash_attn/ck/launch_kernel_pt.hpp`
- **Backend:** `rocm`
- **Notes:** ROCm: allows CK SDPA kernels on gfx1250 and adds head-dim coverage tests, broadening the AMD Composable-Kernel attention backend to newer silicon.

### 6. [ROCm] Row-parallel last-dim and 1-D cumsum / cumprod on gfx950 and gfx1250 (#206268)

- **Commit:** `1da6336ad21caaf7b3a9e2d814a7854bc2913a47`
- **Author / Date:** Jerry Mannil (2026-11-25)
- **File:** `aten/src/ATen/native/cuda/ScanUtils.cuh`
- **Backend:** `rocm`
- **Notes:** ROCm: implements row-parallel last-dim and 1-D cumsum/cumprod on gfx950 and gfx1250, adding AMD-specific scan kernel strategies.

### 7. [ROCm]: Add Group Gemm Backend Selection Heuristic (#204242)

- **Commit:** `be6edbd6b5c55cff0d852aa5e79d4dab4f450e5c`
- **Author / Date:** TheRealMichaelWang (2026-11-25)
- **File:** `aten/src/ATen/Context.cpp`
- **Backend:** `rocm`
- **Notes:** ROCm: adds a group-GEMM backend selection heuristic so AMD builds choose the fastest available GEMM backend per shape.

### 8. [ROCm] FlyDSL TopK: Two-level radix threshold scan (#206351)

- **Commit:** `06727185f91d80f747e249e56ecef7c2d019d8dc`
- **Author / Date:** Arash Pakbin (2026-11-25)
- **File:** `test/python_native/test_topk_flydsl.py`
- **Backend:** `rocm`
- **Notes:** ROCm: adds a FlyDSL TopK kernel using a two-level radix threshold scan, an AMD-native replacement for the CUDA TopK path.

### 9. [ROCm][TokenSwitch] Add TokenSwitchMoRI, a MoRI EP v2 backend (#201225)

- **Commit:** `fd770cc55b3374aaecd2156e5dc98bffb626d805`
- **Author / Date:** Jeff Daily (2026-11-23)
- **File:** `test/distributed/test_token_switch.py`
- **Backend:** `rocm`
- **Notes:** ROCm: adds TokenSwitchMoRI, a MoRI EP v2 expert-parallel backend for AMD, replacing NCCL-based dispatch on ROCm.

### 10. [ROCm] Replace deprecated HIP atomics and hipcub::Equality (#205142)

- **Commit:** `9325a57c42d17e3b378e10b381d29d1cfc76c52e`
- **Author / Date:** ethanwee1 (2026-11-24)
- **File:** `test/cpp/aoti_abi_check/cuda/test_rocm_packed_atomic.cu`
- **Backend:** `rocm`
- **Notes:** ROCm: replaces deprecated HIP atomics and hipcub::Equality usages, a correctness/portability bug fix for newer ROCm toolchains.

### 11. [MPS] Optimize SDPA for wide heads (#206767)

- **Commit:** `a3968f4da62c133feaaa9c183269a07cbc5d4f01`
- **Author / Date:** Isalia20 (2026-11-28)
- **File:** `aten/src/ATen/native/mps/kernels/Attention.h`
- **Backend:** `metal`
- **Notes:** MPS (Apple Metal): optimizes SDPA for wide heads, improving attention throughput on Apple GPUs.

### 12. [MPS] Expose Metal SDPA kernels as the memory efficient attention backend (#202957)

- **Commit:** `83e3e8add0ddb03f2c26481b528c463acdc7fb00`
- **Author / Date:** Nikita Shulga (2026-11-27)
- **File:** `aten/src/ATen/native/mps/kernels/Attention.h`
- **Backend:** `metal`
- **Notes:** MPS: exposes the Metal SDPA kernels as the memory-efficient attention backend, so scaled_dot_product_attention dispatches to Metal instead of falling back to math.

### 13. [MPS] Keep wide contiguous softmax rows in registers (#206248)

- **Commit:** `2f8ab2eccb7c08fe2db708f06968b5a7ca7226fc`
- **Author / Date:** Giovanni Versiglioni (2026-11-30)
- **File:** `aten/src/ATen/native/mps/kernels/SoftMax.h`
- **Backend:** `metal`
- **Notes:** MPS: keeps wide contiguous softmax rows in registers instead of spilling through shared/threadgroup memory, reducing bandwidth for softmax.

### 14. [MPS] Use MPP for NVFP4 2d x 2d _scaled_grouped_mm_v2 (#206519)

- **Commit:** `fe7ad294b196bac0155d1757e8a6d26bcf17c269`
- **Author / Date:** Nikita Shulga (2026-11-24)
- **File:** `aten/src/ATen/native/mps/kernels/ScaledMM.metal`
- **Backend:** `metal`
- **Notes:** MPS: uses Metal Performance Primitives (MPP) for NVFP4 2dx2d _scaled_grouped_mm_v2, bringing FP4 block-scaled GEMM to Apple GPUs.

### 15. [Inductor][MPS] Don't materialize the SDPA attention mask per head (#207064)

- **Commit:** `cd0a24afe016b4744726d694b2dffcf67487eef5`
- **Author / Date:** Isalia20 (2026-11-30)
- **File:** `test/inductor/test_cuda_repro.py`
- **Backend:** `metal`
- **Notes:** Inductor/MPS: avoids materializing the SDPA attention mask once per head, cutting memory and code size on the Metal backend.

### 16. [xpu] Introduce pin_memory&unpin_memory on XPU (#195819)

- **Commit:** `5d781579b3d8ab5a612c7ce9d9b2055e0a26f6f0`
- **Author / Date:** Yu, Guangye (2026-11-27)
- **File:** `c10/xpu/XPUFunctions.cpp`
- **Backend:** `xpu`
- **Notes:** XPU: introduces pin_memory()/unpin_memory() on Intel GPUs, adding host-memory pinning support (the SYCL analog of cudaMallocHost/ cudaHostRegister) to the XPU backend.

### 17. [xpu] Fix from_blob on pinned host memory (#206921)

- **Commit:** `78e5a04f4e86ae09e0120001e152b388d9e6033f`
- **Author / Date:** Yu, Guangye (2026-11-28)
- **File:** `aten/src/ATen/test/xpu_device_test.cpp`
- **Backend:** `xpu`
- **Notes:** XPU: fixes torch.from_blob() on pinned host memory, a correctness bug when wrapping host-allocated pinned buffers for Intel GPUs.

### 18. [xpu][feature] Integrate OneDNN SDPA training forward/backward into XPU OVERRIDEABLE Backend (#162454)

- **Commit:** `10ae82bf67ba42bc8c417fa3db5b84dce3a11934`
- **Author / Date:** fengqing.lu (2026-11-19)
- **File:** `aten/src/ATen/native/mkldnn/xpu/Attention.cpp`
- **Backend:** `xpu`
- **Notes:** XPU: integrates oneDNN SDPA training forward/backward into the XPU OVERRIDEABLE backend, so attention training uses oneDNN kernels on Intel GPUs.

### 19. [xpu][1/N] Integrate OneDNN grouped_mm and scaled_grouped_mm (#195427)

- **Commit:** `77b184a94e545b62e43ea6945f808a86d7518ab4`
- **Author / Date:** fengqing.lu (2026-11-05)
- **File:** `aten/src/ATen/native/mkldnn/xpu/detail/GroupedMatmul.cpp`
- **Backend:** `xpu`
- **Notes:** XPU: integrates oneDNN grouped_mm and scaled_grouped_mm (1/N), enabling MoE-style grouped GEMM on Intel GPUs via oneDNN.

### 20. [CMake] Build oneDNN by default on AArch64 (#203582)

- **Commit:** `c38c89461d5ce653e9cd8d4a572f720b91a0bbe5`
- **Author / Date:** Nikita Shulga (2026-11-05)
- **File:** `CMakeLists.txt`
- **Backend:** `cpu`
- **Notes:** Build: oneDNN is now built by default on AArch64, enabling ARM64 CPU acceleration (and AMX/SME-capable kernels) by default.

### 21. [reland][xnnpack] default-enable KleidiAI with fbcode SME LTO fix (#203380) (#203380)

- **Commit:** `684e6b28d5226b0624683a8f2f9806d2cbd8fb6a`
- **Author / Date:** Jake Stevens (2026-11-04)
- **File:** `third_party/xnnpack.buck.bzl`
- **Backend:** `cpu`
- **Notes:** XNNPACK: default-enables KleidiAI (Arm SME/NEON micro-kernels) with an SME LTO fix, accelerating CPU inference on Arm.

### 22. Faster NEON uint8 F.interpolate kernels for bilinear, bicubic, lanczos (#205668)

- **Commit:** `f324abd6ddfbf14f4450e37b6f8600eea4d2824c`
- **Author / Date:** Nicolas Hug (2026-11-23)
- **File:** `aten/src/ATen/native/cpu/UpSampleKernelNEONAntialias.h`
- **Backend:** `cpu`
- **Notes:** CPU: faster NEON uint8 implementations of F.interpolate bilinear/bicubic/lanczos, an Arm SIMD kernel optimization.

### 23. [caffe2/layer_norm] Match AVX2 numerics on NEON in moments and bf16/half output (#204869) (#204869)

- **Commit:** `a5baa0e6fab9e8b2bb9872937fd03d1df74f7672`
- **Author / Date:** Nicolas De Carli (2026-11-16)
- **File:** `aten/src/ATen/native/cpu/layer_norm_kernel.cpp`
- **Backend:** `cpu`
- **Notes:** CPU: layer_norm NEON path now matches AVX2 numerics for moments and bf16/half output, fixing an ARM-vs-x86 numerical discrepancy bug.

### 24. [CUDA] Skip garbage collection of cached blocks during graph capture (#206114)

- **Commit:** `df5fb4949fa9d5656b79aab2839b3ddb467313c2`
- **Author / Date:** Kapil Sharma (2026-11-24)
- **File:** `c10/cuda/CUDACachingAllocator.cpp`
- **Backend:** `cuda`
- **Notes:** CUDA: skips garbage collection of cached blocks during graph capture, preventing capture-time failures/hangs when the allocator frees memory inside a captured region.

### 25. [CUDA] Keep cached segments during graph capture when an allocation fails (#206113)

- **Commit:** `06c79b1e5b4b6a8aa1a62f0b7d9f783c466896c2`
- **Author / Date:** Kapil Sharma (2026-11-24)
- **File:** `c10/cuda/CUDACachingAllocator.cpp`
- **Backend:** `cuda`
- **Notes:** CUDA: keeps cached segments during graph capture when an allocation fails, avoiding spurious OOMs inside CUDA-graph capture.

### 26. [AOTI] Add a CUDA graph manager to the AOTI runtime (#202228)

- **Commit:** `84d2ed18688c3f7f2ef55d16e051b7c594f39889`
- **Author / Date:** Bin Bao (2026-11-13)
- **File:** `test/cpp/shim/test_cudagraph_manager.cpp`
- **Backend:** `cuda`
- **Notes:** AOTInductor: adds a CUDA graph manager to the AOTI runtime, so ahead-of-time-compiled models execute via CUDA-graph replay instead of per-op launches.

### 27. [AOTI] Add a C API to run models as CUDA graphs (#202231)

- **Commit:** `53b8994d96ad5081f9884d5537a52f951015d6fe`
- **Author / Date:** Bin Bao (2026-11-13)
- **File:** `torch/csrc/inductor/aoti_runner/model_container_runner_cuda.h`
- **Backend:** `cuda`
- **Notes:** AOTInductor: adds a C API to run models as CUDA graphs, exposing graph replay to out-of-process AOTI runtimes.

### 28. [AOTI] Fuse the CUDA graph manager's input and output copies (#203116)

- **Commit:** `e361c41135631244bec5eae8ee3c3ffffef57e64`
- **Author / Date:** Bin Bao (2026-11-13)
- **File:** `test/cpp/shim/test_cudagraph_manager.cpp`
- **Backend:** `cuda`
- **Notes:** AOTInductor: fuses the CUDA graph manager's input and output copies into one kernel, cutting per-replay copy overhead.

### 29. [cudagraph_trees] Add out-of-tree accelerator backend interfaces for CUDA Graph Trees (#194598)

- **Commit:** `1de82c1247e56ae314a8ea7d48b541c0e39b91a7`
- **Author / Date:** luochao60 (2026-11-17)
- **File:** `test/dynamo/test_utils.py`
- **Backend:** `cuda`
- **Notes:** CUDA Graph Trees: adds out-of-tree accelerator backend interfaces, letting non-CUDA backends (XPU/ROCm/etc.) plug into the cudagraph_trees machinery.

### 30. [CachingHostAllocator] Add thread-routed pinned host memory pools (#200762)

- **Commit:** `8d5a3010668c665b4f8cc44e07c5a777a0d9abc2`
- **Author / Date:** sujuyu (2026-11-25)
- **File:** `aten/src/ATen/core/CachingHostAllocator.h`
- **Backend:** `cuda`
- **Notes:** CachingHostAllocator: adds thread-routed pinned host-memory pools, reducing contention on pinned-memory (cudaHostAlloc) allocation across threads.

### 31. [cudaMallocAsync] Support torch.cuda.MemPool lifecycle (#192464)

- **Commit:** `414cd19699330cee0a8bfd43938e35acc4300031`
- **Author / Date:** Frank Lin (2026-10-13)
- **File:** `aten/src/ATen/cuda/CUDAGraph.cpp`
- **Backend:** `cuda`
- **Notes:** cudaMallocAsync: supports the torch.cuda.MemPool lifecycle so stream-ordered (cudaMallocAsync/cudaFreeAsync) pools can be shared and reused explicitly.

### 32. [cudaMallocAsync] Trim the pool and retry once before raising OOM (#188110)

- **Commit:** `230caf912236d43581f7b6296f73a21733df55f3`
- **Author / Date:** Frank Lin (2026-07-07)
- **File:** `test/test_cuda.py`
- **Backend:** `cuda`
- **Notes:** cudaMallocAsync: trims the pool and retries once before raising OOM, a reliability fix for stream-ordered allocation pressure.

### 33. [symm_mem] Roll back partial CUDA VMM allocation setup (#201284)

- **Commit:** `16fc997b24083c5181d2b23a5c946601908fe8c7`
- **Author / Date:** jackLei0901 (2026-10-27)
- **File:** `torch/csrc/distributed/c10d/symm_mem/CUDASymmetricMemory.cu`
- **Backend:** `cuda`
- **Notes:** symm_mem: rolls back partial CUDA VMM (cuMemCreate/cuMemMap) allocation setup on failure, fixing leaked virtual-memory-manager reservations.

### 34. Fix CUDA 13 DSA `cudaMemAdvise` host location (cudaErrorInvalidValue) (#195899) (#195899)

- **Commit:** `f567f4fbfcedc5b35728b57cabb8a93be15c6ae6`
- **Author / Date:** Grace Cheng(Dev Infra) (2026-09-09)
- **File:** `c10/cuda/CUDADeviceAssertionHost.cpp`
- **Backend:** `cuda`
- **Notes:** Fixes CUDA 13 DSA cudaMemAdvise host-location argument that returned cudaErrorInvalidValue, restoring correct managed/unified-memory advice on systems with discrete system access.

### 35. [activation_offloading] Add pinned memory pool for ao::offload ops (#186162)

- **Commit:** `f8b4a0feb49bcbe77711e03a53a42240cce4956f`
- **Author / Date:** Michael Lazos (2026-06-09)
- **File:** `test/dynamo/test_activation_offloading.py`
- **Backend:** `cuda`
- **Notes:** activation_offloading: adds a pinned host-memory pool for ao::offload ops, speeding activation offload to CPU via pre-pinned buffers.

### 36. [cudaMallocAsync] Count graph-mem pool in memory_reserved() (#186809)

- **Commit:** `7d9e4d8d9485fdfafcac236a12264b6cf1ffbd85`
- **Author / Date:** Frank Lin (2026-07-17)
- **File:** `c10/cuda/CUDAMallocAsyncAllocator.cpp`
- **Backend:** `cuda`
- **Notes:** cudaMallocAsync: counts the graph-memory pool in memory_reserved(), fixing accounting for allocations captured inside CUDA graphs.

### 37. [Inductor][CPU] Use AMX-based microkernels when M > 4 for GEMM template for INT4 weight (#155444)

- **Commit:** `b6f84b3b0fef781653911420253dcff6767197dc`
- **Author / Date:** Xia, Weiwen (2025-06-12)
- **File:** `test/inductor/test_cpu_select_algorithm.py`
- **Backend:** `amx`
- **Notes:** Inductor/CPU: uses AMX-based micro-kernels when M > 4 in the INT4-weight GEMM template, routing 4-bit weight-only matmuls to AMX tiles.

### 38. [inductor][cpu] Move VNNI weight packing into AMX GEMM kernel for contiguous BMM weights (#146843)

- **Commit:** `2fb9416e6fea189baf45dd7a9a5e965e3f46f29a`
- **Author / Date:** Mitchell, Frost (2025-02-21)
- **File:** `aten/src/ATen/cpu/vec/vec_half.h`
- **Backend:** `amx`
- **Notes:** Inductor/CPU: moves VNNI weight packing into the AMX GEMM kernel for contiguous batched matmul weights, avoiding a separate packing pass.

### 39. Flash Attention 3 - CPU (AMX - GEMM and AVX - Softmax overlap) (#191780)

- **Commit:** `96afbf4f37a410462cebb636851f8922788682f0`
- **Author / Date:** Raymond Lau (2026-09-17)
- **File:** `torch/_inductor/codegen/cpp_flex_attention_amx.py`
- **Backend:** `amx`
- **Notes:** Flash Attention 3 on CPU: AMX for the GEMMs overlapped with AVX softmax, an AMX-driven attention implementation for x86 servers.

### 40. Export function symbols to enable Windows build of Intel Extension for PyTorch (#98054)

- **Commit:** `3112d2a2b68498b3bd895198378ddee311b92f3e`
- **Author / Date:** Escapeqyq (2023-04-05)
- **File:** `torch/csrc/Dtype.h`
- **Backend:** `ipex`
- **Notes:** Exports function symbols so Intel Extension for PyTorch can be built against PyTorch on Windows — an upstream enabler for the IPEX backend.

### 41. remove ipex backend (#104329)

- **Commit:** `d62a80adc3447dbbc072d2ca19226e917a5d157a`
- **Author / Date:** jiayisun (2023-07-04)
- **File:** `test/dynamo/test_backends.py`
- **Backend:** `ipex`
- **Notes:** Removes the IPEX backend from the in-tree Dynamo/Inductor backends, ending the experimental in-tree integration.

### 42. [Inductor][CPU] Add GEMM templates for _weight_int4pack_mm_for_cpu with AMX (#150603)

- **Commit:** `b247e5db33d3da14504484bdb779f1785a670086`
- **Author / Date:** Xia, Weiwen (2025-04-21)
- **File:** `test/inductor/test_cpu_select_algorithm.py`
- **Backend:** `amx`
- **Notes:** Inductor/CPU: adds GEMM templates using AMX for _weight_int4pack_mm_for_cpu, the INT4 weight-only CPU matmul path.

### 43. [Inductor-CPU] Fix broken int8 WoQ GEMM AMX implementation in main (#147895)

- **Commit:** `5a1954eb93801cf2261ea65b0f34bb81eb566064`
- **Author / Date:** sanchitintel (2025-02-28)
- **File:** `test/inductor/test_cpu_select_algorithm.py`
- **Backend:** `amx`
- **Notes:** Inductor/CPU bugfix: repairs the broken int8 weight-only-quantization GEMM AMX implementation on main.

### 44. [Inductor-CPU] Fix int8 WoQ AMX micro-kernel when `block_n` is 16 or 48  (#149359)

- **Commit:** `e77ca199997c95c7fe85e606d2c226d45a866394`
- **Author / Date:** sanchitintel (2025-03-24)
- **File:** `test/inductor/test_cpu_select_algorithm.py`
- **Backend:** `amx`
- **Notes:** Inductor/CPU bugfix: fixes the int8 weight-only AMX micro-kernel when block_n is 16 or 48 (tile-shape edge case).

### 45. [CPU] fix a fp8 bug caused by qlinear primitive cache on x86 without AMX (#184317)

- **Commit:** `4e8b22790fc5eba4f143875b2347c93a3a9542c6`
- **Author / Date:** yuchengliu1 (2026-05-20)
- **File:** `aten/src/ATen/native/quantized/cpu/qlinear.cpp`
- **Backend:** `cpu`
- **Notes:** CPU bugfix: fixes an FP8 error caused by the qlinear primitive cache on x86 without AMX, so non-AMX CPUs get correct FP8 quantized linear results.

### 46. [CPU] Upgrade submodule oneDNN to 3.14.1 (#202414)

- **Commit:** `0b49d6b17352cce6e737984d94e8facdcf371451`
- **Author / Date:** Mitchell, Frost (2026-11-03)
- **File:** `third_party/ideep`
- **Backend:** `cpu`
- **Notes:** Upgrades the vendored oneDNN submodule to 3.14.1 for the CPU backend (oneDNN is where PyTorch's AMX/MKL-DNN matmul kernels live).

### 47. [xpu] Update OneDNN to v3.14.2 (#204773)

- **Commit:** `8b0cb9dde602d8e21a86759580aea6d4a102d1aa`
- **Author / Date:** fengqing.lu (2026-11-17)
- **File:** `cmake/Modules/FindMKLDNN.cmake`
- **Backend:** `xpu`
- **Notes:** XPU: updates oneDNN to v3.14.2 for the Intel GPU/CPU path.

### 48. [xpu][2/N] Enable aten grouped_mm and scaled_grouped_mm_v2 2dx3d with OneDNN (#195428)

- **Commit:** `4d7385b56509b44345beedcb1b4a566d2a34447d`
- **Author / Date:** fengqing.lu (2026-11-18)
- **File:** `aten/src/ATen/native/xpu/GroupedBlas.cpp`
- **Backend:** `xpu`
- **Notes:** XPU: enables aten grouped_mm and scaled_grouped_mm_v2 (2D×3D) through oneDNN, adding MoE grouped GEMM on Intel.

### 49. [MacOS] Enable oneDNN for macOS CI builds (#203227)

- **Commit:** `1868c33e4391ee75520e348425960677299c9b23`
- **Author / Date:** Nikita Shulga (2026-11-04)
- **File:** `aten/src/ATen/native/mkldnn/Utils.h`
- **Backend:** `cpu`
- **Notes:** macOS: enables oneDNN in CI builds so Apple/Arm CPU kernels come from oneDNN.

### 50. [CD] Build macOS wheels with oneDNN, drop legacy Metal/CoreML export and MSSdk (#204481)

- **Commit:** `d5e5e58e1ef32b6ff7a082c0c7646d44e3b3f165`
- **Author / Date:** Nikita Shulga (2026-11-11)
- **File:** `.ci/wheel/mac/build_env_setup.py`
- **Backend:** `cpu`
- **Notes:** Continuous delivery: builds macOS wheels with oneDNN and drops the legacy Metal/CoreML export paths and MSSdk.

### 51. Support memory snapshot for CPU pinned memory (#182407)

- **Commit:** `ae73b74c6f839686d6f57b96c00a998e2ea73ad3`
- **Author / Date:** Edward Z. Yang (2026-07-06)
- **File:** `test/test_cuda.py`
- **Backend:** `cuda`
- **Notes:** Supports memory snapshots for CPU pinned memory, extending the allocator profiler to host pinned buffers.

### 52. [ROCm] Enable TestCudaMallocAsync.test_clock_speed on ROCm MI300 (#171374)

- **Commit:** `3a1923c974e2786c91a2a84cc9b556747314c524`
- **Author / Date:** YL (2026-05-01)
- **File:** `test/test_cuda.py`
- **Backend:** `rocm`
- **Notes:** ROCm: enables TestCudaMallocAsync.test_clock_speed on ROCm MI300, validating stream-ordered allocation behavior on AMD.

