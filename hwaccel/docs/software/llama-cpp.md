# Findings — llama-cpp

Generated from [`findings.db`](../../findings.db) — 51 findings across 8 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `vulkan` | 20 | `779b413a673d` (2026-11-30) | vulkan: add fp8 and scaled matmul support (#29791) |
| `opencl` | 15 | `abeb9e7bd702` (2026-11-30) | opencl: support scaled mm (#33240) |
| `amx` | 4 | `37a77fb0579b` (2026-06-20) | ggml : optimize AMX (#24806) |
| `webgpu` | 3 | `81a22ceb7bf3` (2026-11-30) | webgpu: mat-vec workgroup size by row length (#33308) |
| `sycl` | 3 | `e89795bf78b5` (2026-12-01) | sycl: Add GDN Replay support (#32944) |
| `metal` | 2 | `9fde456d34a7` (2026-11-30) | metal : one thread per row for soft_max and sum_rows on short rows (#33189) |
| `rocm` | 2 | `bb5aacd61dd8` (2026-11-30) | ggml-cuda: Add GCN HIP sparse fattn (#30370) |
| `cuda` | 2 | `713fee7fb05c` (2026-12-01) | llama : budget graph nodes for KV cache rotation (#33382) |
| **all** | **51** | | |

## Findings

### 1. vulkan: add fp8 and scaled matmul support (#29791)

- **Commit:** `779b413a673d8c05b3be7c7108bf5d5e45841f9b`
- **Author / Date:** Ruben Ortlam (2026-11-30)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-debug.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: adds FP8 and scaled-matmul support, extending low-precision inference on the Vulkan backend.

### 2. vulkan: improve CONV_2D/3D performance (#32629)

- **Commit:** `3e23348afe000eb584a1536f2ee07edb01b01a26`
- **Author / Date:** Jeff Bolz (2026-11-30)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-types.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: improves CONV_2D/CONV_3D kernel performance.

### 3. vulkan: fold verify tokens and GQA heads into one flash-attention row tile (#30190)

- **Commit:** `2f94007cc16c6f9ae07909949c0061aafe77e0d0`
- **Author / Date:** ravel7524 (2026-11-30)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-common.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: fuses verify tokens and GQA heads into a single flash-attention row tile, reducing work-group overhead.

### 4. vulkan: handle ADD_ID with more tokens than maxComputeWorkGroupCount[1] (#33232)

- **Commit:** `8d0323c8562a01918574af3e78bc79432ba7b45c`
- **Author / Date:** Jeff Bolz (2026-11-30)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-push-constants.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: fixes handling when ADD_ID has more tokens than maxComputeWorkGroupCount[1], preventing out-of-range dispatch.

### 5. metal : avoid a second pipeline cache lookup (#32977)

- **Commit:** `57d0c6217c341b3b9ca942028842fc0ef21220cb`
- **Author / Date:** Anthony N (2026-11-29)
- **File:** `ggml/src/ggml-metal/ggml-metal-device.cpp`
- **Backend:** `metal`
- **Notes:** Metal backend: avoids a second pipeline-cache lookup, reducing pipeline setup cost on Apple GPUs.

### 6. metal : one thread per row for soft_max and sum_rows on short rows (#33189)

- **Commit:** `9fde456d34a7b617cd6b3b5a5a25a8674a0fc2a0`
- **Author / Date:** Pascal (2026-11-30)
- **File:** `ggml/src/ggml-metal/ggml-metal-device.cpp`
- **Backend:** `metal`
- **Notes:** Metal backend: uses one thread per row for soft_max and sum_rows on short rows, improving warp utilization.

### 7. webgpu: mat-vec workgroup size by row length (#33308)

- **Commit:** `81a22ceb7bf3026860664cc08d8918849c7ad65d`
- **Author / Date:** Xuan-Son Nguyen (2026-11-30)
- **File:** `ggml/src/ggml-webgpu/ggml-webgpu-shader-lib.hpp`
- **Backend:** `webgpu`
- **Notes:** WebGPU backend: sizes the mat-vec workgroup by row length for better occupancy.

### 8. opencl: support scaled mm (#33240)

- **Commit:** `abeb9e7bd70271d0ac9d48f542376a71863fd147`
- **Author / Date:** lhez (2026-11-30)
- **File:** `ggml/src/ggml-opencl/kernels/mul.cl`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds scaled-matmul support, enabling quantized inference on the OpenCL backend.

### 9. sycl: Add GDN Replay support (#32944)

- **Commit:** `e89795bf78b5642f851d208c18e80de01eabbc3a`
- **Author / Date:** cwriter (2026-12-01)
- **File:** `ggml/src/ggml-sycl/gated_delta_net.cpp`
- **Backend:** `sycl`
- **Notes:** SYCL backend: adds GDN (Gated Delta Networks) Replay support.

### 10. sycl : fix batched f16 mul_mat with broadcast batches and strided src1 (#33214)

- **Commit:** `9bb00f98c4846f1a2841a61b2096c215889129fa`
- **Author / Date:** Clemens Wasser (2026-11-30)
- **File:** `ggml/src/ggml-sycl/gemm.hpp`
- **Backend:** `sycl`
- **Notes:** SYCL backend: fixes batched f16 mul_mat with broadcast batches and strided src1, a correctness/stride bug.

### 11. sycl: convert f32 to f8_e4m3 without frexpf in device code (#33035)

- **Commit:** `bf062c60187c94a50aa292ed79fda3e1f0e03ab1`
- **Author / Date:** cwriter (2026-11-30)
- **File:** `ggml/src/ggml-sycl/convert.hpp`
- **Backend:** `sycl`
- **Notes:** SYCL backend: converts f32 to f8_e4m3 without frexpf in device code, improving sub-byte quantization performance.

### 12. hip: fix CU_CHECK macro shadowing causing infinite loop with VMM (#33227)

- **Commit:** `84250b88eeceb457539fa0b2ce7a420e2100d098`
- **Author / Date:** Francisco Javier (2026-11-29)
- **File:** `ggml/src/ggml-cuda/vendors/hip.h`
- **Backend:** `rocm`
- **Notes:** HIP (ROCm) backend: fixes a CU_CHECK macro-shadowing bug that caused an infinite loop with VMM.

### 13. webgpu: apply the weight scale of MUL_MAT and MUL_MAT_ID (#33266)

- **Commit:** `b80ec40d090c71399d9eb42eed17f4575ddef97c`
- **Author / Date:** Pascal (2026-11-29)
- **File:** `ggml/src/ggml-webgpu/ggml-webgpu-shader-lib.hpp`
- **Backend:** `webgpu`
- **Notes:** WebGPU backend: applies the tensor weight scale in MUL_MAT and MUL_MAT_ID, fixing quantized matmul and MoE token-scaling results on the WebGPU backend.

### 14. llama : budget graph nodes for KV cache rotation (#33382)

- **Commit:** `713fee7fb05ceb2d5850dece2233019254da2055`
- **Author / Date:** Aman Gupta (2026-12-01)
- **File:** `src/llama-context.cpp`
- **Backend:** `cuda`
- **Notes:** Adds budgeting of graph nodes for KV-cache rotation in the CUDA graph scheduler.

### 15. CUDA: one thread per row for soft_max and sum_rows on short rows (#33187)

- **Commit:** `019951ec44642d01783fe98dfbb01b575deb7c1b`
- **Author / Date:** Pascal (2026-11-30)
- **File:** `ggml/src/ggml-cuda/reduce_rows.cuh`
- **Backend:** `cuda`
- **Notes:** CUDA backend: uses one thread per row for soft_max and sum_rows on short rows.

### 16. ggml-cuda: Add GCN HIP sparse fattn (#30370)

- **Commit:** `bb5aacd61dd8e3dd3ab500e8ea5ecdae40b25823`
- **Author / Date:** thelittlefireman (2026-11-30)
- **File:** `ggml/src/ggml-cuda/fattn-tile.cuh`
- **Backend:** `rocm`
- **Notes:** GGML-CUDA (HIP) backend: adds GCN/HIP sparse flash-attention support for AMD GPUs.

### 17. webgpu: speed up prefill for flash_attn (#33192)

- **Commit:** `63e22e63bce2ced463934c8a83f660bcc7534d69`
- **Author / Date:** Xuan-Son Nguyen (2026-11-29)
- **File:** `ggml/src/ggml-webgpu/ggml-webgpu-shader-lib.hpp`
- **Backend:** `webgpu`
- **Notes:** WebGPU backend: speeds up flash-attention prefill.

### 18. opencl: add clc coopmat moe kernel for q4_0/q4_1/q4_k/q5_0/q5_1/q5_k/q6_k/mxfp4 (#32971)

- **Commit:** `e6443bd7eb970d940b0669cd9ea0d82d91d620a1`
- **Author / Date:** Shawn Gu (2026-11-24)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds a CLC cooperative-matrix MoE kernel covering q4_0/q4_1/q4_k/q5_0/q5_1/q5_k/q6_k and mxfp4, bringing quantized MoE expert GEMMs to the OpenCL path.

### 19. opencl: add coopmat GEMM for Adreno 850 (Q4_0, Q5_0, Q8_0, Q4_K, Q5_K, Q6_K) (#32686)

- **Commit:** `1fb8a269603b497fc1ce7dab2f2fc5c1be7a51cb`
- **Author / Date:** shaofeiqi (2026-11-22)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds coopmat GEMM tuned for the Qualcomm Adreno A850 (Q4_0, Q5_0, Q8_0, Q4_K, Q5_K, Q6_K), using Adreno cooperative matrices.

### 20. opencl: add MoE int8 bin kernel host side changes for Adreno A850 (#33069)

- **Commit:** `47d6192fce301f627c4d3e1c6910588c364dce0e`
- **Author / Date:** Shawn Gu (2026-11-26)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: host-side wiring for the Adreno A850 INT8 binary MoE kernel (device-binary dispatch), complementing the A850 coopmat path.

### 21. opencl: fetch the Adreno binary kernel library at configure time for Windows on Snapdragon (#31759)

- **Commit:** `fd24ee26ade8e39a1722aac1b08976fec29f5e17`
- **Author / Date:** Hongqiang Wang (2026-11-23)
- **File:** `ggml/CMakeLists.txt`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: fetches the Adreno binary kernel library at configure time for Windows on Snapdragon, so pre-compiled vendor kernels can be used instead of runtime OpenCL C compilation.

### 22. opencl: add decomposed FA for Adreno (#32046)

- **Commit:** `e1f7593c32e8dd782fc7addb908d0911260511ae`
- **Author / Date:** shaofeiqi (2026-11-11)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds a decomposed flash-attention implementation for Adreno GPUs, splitting the attention computation into shapes that map better to Adreno tile hardware.

### 23. opencl: support dp4a for KQ mm in decomposed FA (#32577)

- **Commit:** `c406f4367e19bea7930e7f74e1984c9acc6d44bf`
- **Author / Date:** shaofeiqi (2026-11-19)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: uses DP4A (dot-product of 4 int8) for the K*Q matmul inside the decomposed flash-attention kernel, an INT8 quantized-attention optimization on Adreno.

### 24. opencl: fold GQA head for f16 FA for better efficiency (#32631)

- **Commit:** `7e960f40fb0bd2eede76406f807d6bc3f7aa339c`
- **Author / Date:** shaofeiqi (2026-11-19)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: folds grouped-query-attention heads into the f16 flash-attention tile, reducing redundant KV loads and improving efficiency.

### 25. opencl: fix three defects of the bin flash-attention prefill path (#32110)

- **Commit:** `d261e49e7ee461d3c54559d8dbae44d859f71b49`
- **Author / Date:** Hongqiang Wang (2026-11-16)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL bugfix: fixes three defects in the binary-kernel flash-attention prefill path (correctness of the Adreno bin FA prefill).

### 26. opencl: fixes for q4_k mv oob access, f16 swiglu_oai, cpy with strided dst, batched group_norm and bf16 sigmoid (#32251)

- **Commit:** `1ae047c92654dc34824d1dfa00b8e3aa82de5c8a`
- **Author / Date:** lhez (2026-11-14)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL bugfixes: out-of-bounds access in the q4_k matrix-vector kernel, f16 swiglu_oai, cpy with a strided destination, batched group_norm, and bf16 sigmoid.

### 27. opencl: fix GDN QK offsets (#32747)

- **Commit:** `12d47ba2f462439240329b4e34a5e173e3267d66`
- **Author / Date:** lhez (2026-11-23)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL bugfix: corrects the QK offsets in the gated-delta-net (GDN) kernel, fixing linear-attention state addressing on the OpenCL backend.

### 28. opencl: add c8 q6_k coopk GEMM for up to n=8 spec verify (#32909)

- **Commit:** `af5c58347fdbc2cd19e65b278e81c8f528f8a175`
- **Author / Date:** lhez (2026-11-23)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds a c8 q6_k coop-k GEMM supporting up to n=8, speeding speculative-decode verification on OpenCL devices.

### 29. opencl: add f32 MUL_MAT_ID (#31783)

- **Commit:** `53eb66943217eb32fb2b3b6240d0320d320c1768`
- **Author / Date:** lhez (2026-11-09)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds f32 MUL_MAT_ID, enabling MoE indexed matmul in float32 on the OpenCL path.

### 30. opencl: Adreno E17 compiler quirks off by default (#33013)

- **Commit:** `d9dae03443bd8cae19b2ecd75d5da316b0b238e7`
- **Author / Date:** lhez (2026-11-25)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: turns Adreno E17 compiler-quirk workarounds off by default, since the newer driver no longer needs them (a workaround-correctness change).

### 31. ggml : optimize AMX (#24806)

- **Commit:** `37a77fb0579be9d71e2c73da0553cfd42b7b103a`
- **Author / Date:** Adrien Gallouët (2026-06-20)
- **File:** `ggml/src/ggml-cpu/amx/mmq.cpp`
- **Backend:** `amx`
- **Notes:** GGML CPU/AMX: optimizes the AMX matmul kernel path (tiling/loop structure), improving quantized GEMM throughput on AMX-capable Xeon.

### 32. ggml : fix AMX and add batched support (#19925)

- **Commit:** `4e76d24f282e0fa591f1eb87ae6fd9174c6ed998`
- **Author / Date:** Adrien Gallouët (2026-02-26)
- **File:** `ggml/src/ggml-cpu/amx/amx.cpp`
- **Backend:** `amx`
- **Notes:** GGML CPU/AMX: fixes the AMX backend and adds batched support, so batched matmuls can use AMX tiles.

### 33. ggml : fix unaligned access in AMX code (#16315)

- **Commit:** `a23b9bdbd3b64ce172f9962249f432d01aea7437`
- **Author / Date:** Georgi Gerganov (2025-10-06)
- **File:** `ggml/src/ggml-cpu/amx/amx.cpp`
- **Backend:** `amx`
- **Notes:** Bugfix: fixes an unaligned memory access in the AMX code path, which could fault on non-aligned tile loads.

### 34. ggml : move AMX to the CPU backend (#10570)

- **Commit:** `7cc2d2c88908fc92b97b28acafb82f7d6e425b85`
- **Author / Date:** Diego Devesa (2024-11-29)
- **File:** `ggml/src/ggml-cpu/amx/amx.h`
- **Backend:** `amx`
- **Notes:** Restructures AMX into the regular CPU backend (from a standalone backend), so AMX becomes an ISA variant of ggml-cpu rather than a separate device.

### 35. vulkan: Implement stream-k MUL_MAT (#28528)

- **Commit:** `573aa89de6b6912b7433c4da20a013f743dd1009`
- **Author / Date:** Jeff Bolz (2026-11-19)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-common.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: implements a stream-K MUL_MAT, distributing K-dimension work across workgroups for better occupancy on awkward GEMM shapes.

### 36. vulkan : enable MMQ with mixed signedness integer dots (#31045)

- **Commit:** `7a4117eef97ed6419241da2384b2b1c011ecd763`
- **Author / Date:** Birk Skyum (2026-11-19)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-types.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: enables MMQ (matrix-multiply-quantized) with mixed-sign integer dot products, widening the integer-tensor-core paths.

### 37. vulkan: improve RDNA4 MMVQ performance for Q3_K, Q5_K and IQ4_XS (#31804)

- **Commit:** `fb7090df56da0e3deaf1f233994a2cc100521196`
- **Author / Date:** KaiFelixBennett (2026-11-21)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: improves RDNA4 mat-vec (MMVQ) performance for Q3_K, Q5_K and IQ4_XS quants on AMD consumer GPUs.

### 38. vulkan: unroll FA coopmat1 array due to a driver bug on AMD Windows (#32466)

- **Commit:** `362ac929749d56e433878585a8506f24968698b4`
- **Author / Date:** Ruben Ortlam (2026-11-21)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan bugfix: unrolls the FA coopmat1 array to work around a driver bug on AMD Windows, avoiding mis-compiling cooperative-matrix attention.

### 39. vulkan: fix Windows driver RDNA1 architecture misclassification (#33123)

- **Commit:** `46ba8b7008584804391038e9e6e3621c561ee677`
- **Author / Date:** Ruben Ortlam (2026-11-26)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan bugfix: fixes RDNA1 architecture misclassification by Windows drivers, which selected the wrong kernel path on older AMD GPUs.

### 40. vulkan : fix memset for unaligned ranges for non-UMA devices (#32725)

- **Commit:** `b052049276778d47eb216739c9e1537d764c5585`
- **Author / Date:** Alexey Kopytko (2026-11-22)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-buffers.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan bugfix: fixes memset over unaligned ranges on non-UMA devices, a memory-handling bug for discrete-GPU buffer clearing.

### 41. vulkan: disable subgroup arithmetic on Qualcomm's driver (#30826)

- **Commit:** `8bf88ba9368e70fe3ba1b0001b34e70ffc713716`
- **Author / Date:** Hongqiang Wang (2026-11-19)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan: disables subgroup arithmetic on Qualcomm's driver, working around a broken SPIR-V subgroup path on Adreno.

### 42. vulkan: chunked GATED_DELTA_NET implementation (#30207)

- **Commit:** `16f80bd0c0fa6b27e7d0ec7fcb5a0e0dc5f3fd47`
- **Author / Date:** Ruben Ortlam (2026-11-20)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: adds a chunked GATED_DELTA_NET implementation, bringing linear-attention chunked state updates to Vulkan.

### 43. vulkan: further optimize coopmat2 GDN (#32860)

- **Commit:** `3b103f75e93929df4fb89e5911c047fbf737ab49`
- **Author / Date:** Jeff Bolz (2026-11-27)
- **File:** `ggml/src/ggml-vulkan/vulkan-shaders/gated_delta_net_cm2.comp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: further optimizes the cooperative-matrix-2 (coopmat2) gated-delta-net kernel.

### 44. vulkan: handle empty conv3d kernel, fixes validation error (#33106)

- **Commit:** `d67b7a99d8b3603660bdc9970f0c6383c511a5ab`
- **Author / Date:** Ruben Ortlam (2026-11-27)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan bugfix: handles the empty conv3d kernel case, which otherwise triggered a Vulkan validation error.

### 45. vulkan: optimize RMS_NORM_MUL_ROPE loop control (#31149)

- **Commit:** `c0b97be0b297177a88df08e96c01420976bb18d0`
- **Author / Date:** Amadeus dyw (2026-11-20)
- **File:** `ggml/src/ggml-vulkan/vulkan-shaders/rms_norm.comp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: optimizes the RMS_NORM_MUL_ROPE fused kernel's loop control, cutting per-element overhead.

### 46. vulkan : support non-contiguous src in SCALE (#32735)

- **Commit:** `8a97fa98ab1a454709bbf5ac979661feaeadec40`
- **Author / Date:** Revertron (2026-11-22)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: supports non-contiguous src in SCALE, fixing a stride assumption in the scale op.

### 47. vulkan: support state size 96 in ssm_scan (#32162)

- **Commit:** `d141011c25781519123be51019441cd710260cb2`
- **Author / Date:** losewayy (2026-11-24)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-types.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: supports state size 96 in ssm_scan, widening the selective-scan kernel's shape coverage.

### 48. vulkan: add FA compact bias support for Inkling 2 Mini (#32898)

- **Commit:** `f89a243d53c741cecc2b3630e491de61f459294c`
- **Author / Date:** Ruben Ortlam (2026-11-27)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-common.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: adds flash-attention compact-bias support for Inkling 2 Mini.

### 49. vulkan: use floating-point zero for storage-only FP16 in DIAG/TRI (#32379)

- **Commit:** `ecafc67145201e59336bf389d0ab1a91b89a8fac`
- **Author / Date:** Daniil Sterkhov (2026-11-18)
- **File:** `ggml/src/ggml-vulkan/vulkan-shaders/diag.comp`
- **Backend:** `vulkan`
- **Notes:** Vulkan bugfix: uses a floating-point zero for storage-only FP16 in DIAG/TRI, avoiding an uninitialized/incorrect zero on devices without FP16 arithmetic.

### 50. ci : move vulkan-nvidia runners to dgx spark (#33113)

- **Commit:** `b16f15350a6fac4efa23c15be423d975cec7c413`
- **Author / Date:** Sigbjørn Skjæret (2026-11-26)
- **File:** `.github/workflows/ci-self-hosted-vulkan.yml`
- **Backend:** `vulkan`
- **Notes:** CI: moves the Vulkan-NVIDIA test runners to DGX Spark, extending Vulkan CI to Arm host + NVIDIA GPU.

### 51. opencl: add multi token f32 GEMV for spec verify (#33098)

- **Commit:** `9fa7a33cbbba2400eeb773a475038bc49e4dbe16`
- **Author / Date:** lhez (2026-11-26)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds a multi-token f32 GEMV for speculative-decode verification on OpenCL devices.

