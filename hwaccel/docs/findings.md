# Non-CUDA Hardware Optimization — Findings

One section per optimization / bug / hang / fix / improvement. Generated from `findings.db`;
commit hashes are full SHAs, authors and dates come from the commits themselves.

## 1. sycl-tla — FIX BMG GEMM Performance regression (#846)

- **Commit:** `87f6850680a580654b9ea2c80dbc01aeb36ad231`
- **Author / Date:** taozha2 (2026-08-10)
- **File:** `examples/cute/tutorial/xe_gemm.cpp`
- **Backend:** `sycl`
- **Notes:** Performance bugfix for GEMM on Intel Arc Battle-Mage (BMG) GPUs; restores GEMM performance after a regression.

## 2. sycl-tla — Fix BMG load issue bettwen arch

- **Commit:** `cbb83f9f22cb3ffb1b2ddacc91fa81bb11d93577`
- **Author / Date:** Chen Xi (2026-08-10)
- **File:** `include/cute/arch/copy_xe_2d.hpp`
- **Backend:** `sycl`
- **Notes:** Fixes a data-load issue on the BMG GPU architecture across arch variants.

## 3. sycl-tla — Add LSE (log-sum-exp) output to FMHA forward kernel + sequence-parallel validation example (#848)

- **Commit:** `1cd9e7dea030ec04bb2b68b4ca6c170b70f6ac2b`
- **Author / Date:** Luo Yu (2026-08-11)
- **File:** `examples/06_bmg_flash_attention/06_xe_fmha_fwd_lse.cpp`
- **Backend:** `sycl`
- **Notes:** Adds log-sum-exp (LSE) output to the Flash Memory-Efficient Attention (FMHA) forward kernel, enabling correct softmax recombination across chunks.

## 4. sycl-tla — Support named barrier feature, (depends on IGC version >=2.36.0) (#812)

- **Commit:** `3091ee426b39e870c0f5f7499cbb24678b5a86aa`
- **Author / Date:** Jiexin-Zheng (2026-11-20)
- **File:** `include/cute/arch/xe_named_barrier.hpp`
- **Backend:** `sycl`
- **Notes:** Adds named-barrier support to the SYCL interface (requires Intel Graphics Compiler >= 2.36.0), improving synchronization control on Intel GPUs.

## 5. sycl-tla — xe_epilogue: fix identity fast path double-rounding and add EpilogueTile divisibility guard (#832)

- **Commit:** `6601377d25d3bb7cb2be0df6faf48f732a20a3e8`
- **Author / Date:** taozha2 (2026-06-26)
- **File:** `include/cutlass/epilogue/collective/xe_epilogue.hpp`
- **Backend:** `sycl`
- **Notes:** Fixes double-rounding in the Xe epilogue identity fast path and adds an EpilogueTile divisibility guard, improving numeric correctness of fused epilogues.

## 6. sycl-tla — Fix register spills in XeRowBroadcast/XeColBroadcast by removing full… (#815)

- **Commit:** `aa72abbdcc8e3949fd3340ac3f9b5c54fd656783`
- **Author / Date:** Marcin Spoczynski (2026-06-25)
- **File:** `include/cutlass/epilogue/fusion/xe_visitor.hpp`
- **Backend:** `sycl`
- **Notes:** Reduces register spills in the Xe row/column broadcast (XeRowBroadcast/XeColBroadcast) operations to improve occupancy.

## 7. sycl-tla — tools: util: adding memory-budget-based bounded buffer for EventManager (#795)

- **Commit:** `357f75c57a962d6ced7e3d5f821276a494ee2aa4`
- **Author / Date:** Jiexin-Zheng (2026-05-13)
- **File:** `tools/util/include/cutlass/util/sycl_event_manager.hpp`
- **Backend:** `sycl`
- **Notes:** Adds a memory-budget-based bounded buffer to the EventManager, bounding SYCL event/pipeline memory usage.

## 8. sycl-tla — add Handler-less and Event-less support in launch APIs (#794)

- **Commit:** `456c4bcba55d92ad31c0d7fd5fd15824ac29e8c7`
- **Author / Date:** taozha2 (2026-05-11)
- **File:** `include/cute/util/compat/launch.hpp`
- **Backend:** `sycl`
- **Notes:** Adds handler-less and event-less support in the launch APIs to cut kernel launch overhead on Intel GPUs.

## 9. sycl-tla — use event-less launch when profiling is disabled in GemmUniversalAdapter (#803)

- **Commit:** `408ce6d78aea612b2139da15ce5a4d68d19a431d`
- **Author / Date:** Jiexin-Zheng (2026-05-14)
- **File:** `benchmarks/flash_attention/benchmark_runner.hpp`
- **Backend:** `sycl`
- **Notes:** Uses event-less kernel launch when profiling is disabled in the GEMM universal adapter, reducing launch latency.

## 10. sycl-tla — subbyte reorder (#793)

- **Commit:** `c765a2f63ea0797cdc5624eff1c60f43981afb0d`
- **Author / Date:** jiyang1011 (2026-05-07)
- **File:** `test/unit/cute/intel_xe/reorder.cpp`
- **Backend:** `sycl`
- **Notes:** Reorders sub-byte (quantized) data to enable efficient loads.

## 11. sycl-tla — [Bug Fix]fix rem mask of SDPA (#813)

- **Commit:** `248dfc9fa32208dbbe29fcb9fbe65066b4378ad5`
- **Author / Date:** Luo Yu (2026-05-27)
- **File:** `applications/flash_attention_v2/collective/xe_fmha_fwd_mainloop.hpp`
- **Backend:** `sycl`
- **Notes:** Fixes the remainder mask in the Scaled Dot Product Attention (SDPA) kernel, correcting attention masking.

## 12. sycl-tla — Fix sub-byte pointer arithmetic and zero buffer allocation in grouped gemm (#790)

- **Commit:** `b4f7216580a48b1d443d0c6e85dc7a72105bbdbb`
- **Author / Date:** Zhang, Rong A (2026-04-30)
- **File:** `examples/10_bmg_grouped_gemm_mixed_dtype/bmg_grouped_gemm_mixed_dtype_runner.hpp`
- **Backend:** `sycl`
- **Notes:** Fixes sub-byte pointer arithmetic and zero-buffer allocation in grouped GEMM (MoE), correcting memory addressing for quantized data.

## 13. sycl-tla — docs: clean up NV references, make public repo Intel-first (#821)

- **Commit:** `055a0427efcb9c2f95fad097278f2e96bfaaf3c7`
- **Author / Date:** manvendrasingh21 (2026-07-06)
- **File:** `README.md`
- **Backend:** `sycl`
- **Notes:** Rebases the public repo from the NVIDIA/CUTLASS fork to be Intel-first, reflecting its lineage as a CUTLASS fork for Intel GPUs via SYCL.

## 14. sycl-tla — Add SYCL subgroup lane index to canonical_lane_idx() (#816)

- **Commit:** `6c012b63cad72f5abf845a4482458b20ddb16180`
- **Author / Date:** Marcin Spoczynski (2026-05-29)
- **File:** `include/cutlass/cutlass.h`
- **Backend:** `sycl`
- **Notes:** Adds SYCL subgroup lane-index support to canonical_lane_idx for correct thread indexing on Intel GPUs.

## 15. sycl-tla — api: use SPIRVScope type for 3-param split barrier overload (#810)

- **Commit:** `7f0cbaacd45e525a87fb000f1b467a5b5d31ec7b`
- **Author / Date:** leslie~ (2026-05-20)
- **File:** `applications/dual_gemm/collective/xe_dual_gemm_mma.hpp`
- **Backend:** `sycl`
- **Notes:** Uses the SPIRVScope type for the 3-param split-barrier overload in the SYCL API.

## 16. sycl-tla — BMG G31 support (#755)

- **Commit:** `f69bcdfb8f14f6730a0832d3880f8203d8400436`
- **Author / Date:** Vidya Galli (2026-03-23)
- **File:** `python/cutlass_library/generator.py`
- **Backend:** `sycl`
- **Notes:** Adds support for the Intel Arc Battle-Mage G31 GPU (Xe2 architecture), a new non-CUDA hardware target.

## 17. sycl-tla — Fix fa decode memory bandwidth computation in 06_bmg_flash_attention … (#778)

- **Commit:** `622dde299c2b3b64ef7f3014349e028f17242e40`
- **Author / Date:** Jincheng Miao (2026-04-24)
- **File:** `examples/06_bmg_flash_attention/xe_fmha_fwd_runner.hpp`
- **Backend:** `sycl`
- **Notes:** Fixes the flash-attention decode memory-bandwidth computation in the BMG flash-attention benchmark, improving decode throughput.

## 18. sycl-tla — Upstream CRI code (#833)

- **Commit:** `d54352dffe8daab532abd88fc6ab0e9c9fbc6d62`
- **Author / Date:** Anup Renikunta (2026-07-09)
- **File:** `include/cute/arch/mma_xe.hpp`
- **Backend:** `sycl`
- **Notes:** Brings in Crescent Island (CRI, Xe3p) code, extending support to the next Intel GPU generation.

## 19. sycl-compiler — [UR] Add urUSMGetHandleForAddressRangeExp (#23936)

- **Commit:** `9cb652098400cfc644e0e8fb10929140df8f259e`
- **Author / Date:** Piotr Balcer (2026-11-27)
- **File:** `unified-runtime/include/unified-runtime/ur_api.h`
- **Backend:** `sycl`
- **Notes:** Adds urUSMGetHandleForAddressRangeExp, a Unified Structured Memory (USM) API for obtaining handles for address ranges, enabling host-device unified-memory management.

## 20. sycl-compiler — [libsycl] Add handler counterparts to queue USM API (#230101)

- **Commit:** `7ef4d465d84b8b17776f2a144d9529b6038a221a`
- **Author / Date:** Sergey Semenov (2026-10-12)
- **File:** `libsycl/include/sycl/__impl/handler.hpp`
- **Backend:** `sycl`
- **Notes:** Adds handler counterparts to the queue USM API, extending Unified Structured Memory allocation through SYCL handlers.

## 21. sycl-compiler — [SYCL][E2E] Wait for USM users before freeing allocations (#23738)

- **Commit:** `625f560df11806ff066ecdf8796429fca33bd826`
- **Author / Date:** Artur Gainullin (2026-11-09)
- **File:** `sycl/test-e2e/Adapters/level_zero/interop_memcpy.cpp`
- **Backend:** `sycl`
- **Notes:** Fixes a lifetime race by waiting for USM users before freeing allocations, ensuring safe unified-memory reuse.

## 22. sycl-compiler — [SYCL] Implement khr properties for USM (#23473)

- **Commit:** `deba765ba211045e1e4ce5485ec01dd8217a25de`
- **Author / Date:** Konstantinos Parasyris (2026-10-21)
- **File:** `sycl/include/sycl/usm.hpp`
- **Backend:** `sycl`
- **Notes:** Implements KHR properties for USM, exposing Unified Structured Memory characteristics via the KHR extension API.

## 23. sycl-compiler — [SYCL] Scheduler-bypass path for the handler overloads of async alloc/free (#23353)

- **Commit:** `95ed2199718412903ef28d5c9c1c51af2efe15b2`
- **Author / Date:** Artur Gainullin (2026-10-07)
- **File:** `sycl/source/detail/async_alloc.cpp`
- **Backend:** `sycl`
- **Notes:** Adds a scheduler-bypass path for the handler overloads of async alloc/free, improving async allocation latency.

## 24. sycl-compiler — [SYCL] Avoid a UR query per asynchronous allocation (#23336)

- **Commit:** `763da34694d2854ee6e9483fb7ce2947e4457026`
- **Author / Date:** Artur Gainullin (2026-10-06)
- **File:** `sycl/source/detail/async_alloc.cpp`
- **Backend:** `sycl`
- **Notes:** Avoids a per-allocation UR query in the asynchronous allocation path, reducing overhead on Intel GPUs.

## 25. sycl-compiler — [SYCL] Handler-less path for the async alloc/free queue shortcuts (#23340)

- **Commit:** `16fff99e152f8485cda1905fcd9bbd18b347849c`
- **Author / Date:** Artur Gainullin (2026-10-01)
- **File:** `sycl/source/detail/async_alloc.cpp`
- **Backend:** `sycl`
- **Notes:** Adds handler-less shortcuts for async alloc/free queue operations, cutting launch overhead.

## 26. sycl-compiler — [SYCL][Doc] spec for "programmatic dependent launch" (#23764)

- **Commit:** `862a847e07d0df59ac4a1eae97a687d6728209cb`
- **Author / Date:** Greg Lueck (2026-11-25)
- **File:** `sycl/doc/extensions/proposed/sycl_ext_oneapi_programmatic_dependent_launch.asciidoc`
- **Backend:** `sycl`
- **Notes:** Documents the 'programmatic dependent launch' specification, the SYCL foundation for recorded command graphs (the non-CUDA analog of CUDA Graphs).

## 27. sycl-compiler — [UR][L0v2] Return the recorded graph on unjoined forks (#23711)

- **Commit:** `51b7323ddc3bc61162d1b5e2539af9e9e5ea9924`
- **Author / Date:** Krzysztof Filipek (2026-11-25)
- **File:** `unified-runtime/include/unified-runtime/ur_api.h`
- **Backend:** `sycl`
- **Notes:** Returns the recorded graph from unjoined forks in Level Zero v2, fixing graph-record/replay on Intel GPU runtimes.

## 28. sycl-compiler — [UR][L0v2] Preserve reusable events during graph capture (#23432)

- **Commit:** `74eda9c0f2c23b73256b1df89915e002f5b705d4`
- **Author / Date:** Krzysztof Filipek (2026-10-14)
- **File:** `unified-runtime/source/adapters/level_zero/v2/queue_immediate_out_of_order.cpp`
- **Backend:** `sycl`
- **Notes:** Preserves reusable events during graph capture so replayed command graphs keep their event dependencies.

## 29. sycl-compiler — [SYCL] Fix host accessor deadlock on scheduler graph lock (#23586)

- **Commit:** `f846338217639378e8e683190e7ee330f2b229d0`
- **Author / Date:** Udit Kumar Agarwal (2026-10-23)
- **File:** `sycl/source/detail/scheduler/commands.cpp`
- **Backend:** `sycl`
- **Notes:** Fixes a host accessor deadlock on the scheduler graph lock, a correctness bug in graph scheduling.

## 30. sycl-compiler — [SYCL][JM][AMX] Remove tf32 support from JM AMX as it was removed from the hardware AMX-TF32 (#23931)

- **Commit:** `c3c5d6383b739c94a04ee399658a9b1d2d24a0b4`
- **Author / Date:** Dounia Khaldi (2026-11-30)
- **File:** `sycl/source/detail/device_impl.hpp`
- **Backend:** `amx`
- **Notes:** Removes tf32 support from Joint Matrix (AMX) because the hardware (AMX-TF32) removed it, keeping SYCL AMX behavior in sync with the silicon.

## 31. sycl-compiler — [SYCL][JM] Add support for FP8 and FP4 for CRI (#23061)

- **Commit:** `93d48619f13f58db15e6af7d568ec74240016082`
- **Author / Date:** Dounia Khaldi (2026-10-21)
- **File:** `clang/lib/CodeGen/CodeGenTypes.cpp`
- **Backend:** `amx`
- **Notes:** Adds FP8 and FP4 support for the Joint Matrix (AMX) on Crescent Island (CRI), extending low-precision matrix compute.

## 32. sycl-compiler — [mlir][x86] Fix VNNI operand load offsets (#230205)

- **Commit:** `9a9abb8b32de1b1ac9834d5eb0f9b2664ee95098`
- **Author / Date:** Adam Siemieniuk (2026-10-09)
- **File:** `mlir/lib/Dialect/X86/Transforms/VectorContractToAMXDotProduct.cpp`
- **Backend:** `amx`
- **Notes:** Fixes VNNI operand load offsets in the MLIR x86 backend, correcting AMX VNNI (vectorized NN) instruction lowering.

## 33. sycl-compiler — [SYCL][JIT][CUDA] Fix CUDA specialization constant materialization on Windows (#23971)

- **Commit:** `8b5d6f78ef6f9510d6fd778eee82feec45f5df29`
- **Author / Date:** Tycjan Fortuna (2026-11-30)
- **File:** `sycl/source/detail/jit_compiler.cpp`
- **Backend:** `cuda`
- **Notes:** Fixes CUDA specialization-constant materialization on Windows, a CUDA backend bug.

## 34. sycl-compiler — [clang][SYCL] Fix dropped device code for Intel GPUs missing from OffloadArch (#23888)

- **Commit:** `3dfba27109c4aa0c1dffe3d1d89eacd03001ce18`
- **Author / Date:** Nick Sarnie (2026-11-24)
- **File:** `clang/lib/Driver/OffloadBundler.cpp`
- **Backend:** `sycl`
- **Notes:** Fixes dropped device code for Intel GPUs when the OffloadArch was missing, a critical Intel-GPU compilation bug.

## 35. llama-cpp — vulkan: add fp8 and scaled matmul support (#29791)

- **Commit:** `779b413a673d8c05b3be7c7108bf5d5e45841f9b`
- **Author / Date:** Ruben Ortlam (2026-11-30)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-debug.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: adds FP8 and scaled-matmul support, extending low-precision inference on the Vulkan backend.

## 36. llama-cpp — vulkan: improve CONV_2D/3D performance (#32629)

- **Commit:** `3e23348afe000eb584a1536f2ee07edb01b01a26`
- **Author / Date:** Jeff Bolz (2026-11-30)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-types.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: improves CONV_2D/CONV_3D kernel performance.

## 37. llama-cpp — vulkan: fold verify tokens and GQA heads into one flash-attention row tile (#30190)

- **Commit:** `2f94007cc16c6f9ae07909949c0061aafe77e0d0`
- **Author / Date:** ravel7524 (2026-11-30)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-common.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: fuses verify tokens and GQA heads into a single flash-attention row tile, reducing work-group overhead.

## 38. llama-cpp — vulkan: handle ADD_ID with more tokens than maxComputeWorkGroupCount[1] (#33232)

- **Commit:** `8d0323c8562a01918574af3e78bc79432ba7b45c`
- **Author / Date:** Jeff Bolz (2026-11-30)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-push-constants.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: fixes handling when ADD_ID has more tokens than maxComputeWorkGroupCount[1], preventing out-of-range dispatch.

## 39. llama-cpp — metal : avoid a second pipeline cache lookup (#32977)

- **Commit:** `57d0c6217c341b3b9ca942028842fc0ef21220cb`
- **Author / Date:** Anthony N (2026-11-29)
- **File:** `ggml/src/ggml-metal/ggml-metal-device.cpp`
- **Backend:** `metal`
- **Notes:** Metal backend: avoids a second pipeline-cache lookup, reducing pipeline setup cost on Apple GPUs.

## 40. llama-cpp — metal : one thread per row for soft_max and sum_rows on short rows (#33189)

- **Commit:** `9fde456d34a7b617cd6b3b5a5a25a8674a0fc2a0`
- **Author / Date:** Pascal (2026-11-30)
- **File:** `ggml/src/ggml-metal/ggml-metal-device.cpp`
- **Backend:** `metal`
- **Notes:** Metal backend: uses one thread per row for soft_max and sum_rows on short rows, improving warp utilization.

## 41. llama-cpp — webgpu: mat-vec workgroup size by row length (#33308)

- **Commit:** `81a22ceb7bf3026860664cc08d8918849c7ad65d`
- **Author / Date:** Xuan-Son Nguyen (2026-11-30)
- **File:** `ggml/src/ggml-webgpu/ggml-webgpu-shader-lib.hpp`
- **Backend:** `webgpu`
- **Notes:** WebGPU backend: sizes the mat-vec workgroup by row length for better occupancy.

## 42. llama-cpp — opencl: support scaled mm (#33240)

- **Commit:** `abeb9e7bd70271d0ac9d48f542376a71863fd147`
- **Author / Date:** lhez (2026-11-30)
- **File:** `ggml/src/ggml-opencl/kernels/mul.cl`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds scaled-matmul support, enabling quantized inference on the OpenCL backend.

## 43. llama-cpp — sycl: Add GDN Replay support (#32944)

- **Commit:** `e89795bf78b5642f851d208c18e80de01eabbc3a`
- **Author / Date:** cwriter (2026-12-01)
- **File:** `ggml/src/ggml-sycl/gated_delta_net.cpp`
- **Backend:** `sycl`
- **Notes:** SYCL backend: adds GDN (Gated Delta Networks) Replay support.

## 44. llama-cpp — sycl : fix batched f16 mul_mat with broadcast batches and strided src1 (#33214)

- **Commit:** `9bb00f98c4846f1a2841a61b2096c215889129fa`
- **Author / Date:** Clemens Wasser (2026-11-30)
- **File:** `ggml/src/ggml-sycl/gemm.hpp`
- **Backend:** `sycl`
- **Notes:** SYCL backend: fixes batched f16 mul_mat with broadcast batches and strided src1, a correctness/stride bug.

## 45. llama-cpp — sycl: convert f32 to f8_e4m3 without frexpf in device code (#33035)

- **Commit:** `bf062c60187c94a50aa292ed79fda3e1f0e03ab1`
- **Author / Date:** cwriter (2026-11-30)
- **File:** `ggml/src/ggml-sycl/convert.hpp`
- **Backend:** `sycl`
- **Notes:** SYCL backend: converts f32 to f8_e4m3 without frexpf in device code, improving sub-byte quantization performance.

## 46. llama-cpp — hip: fix CU_CHECK macro shadowing causing infinite loop with VMM (#33227)

- **Commit:** `84250b88eeceb457539fa0b2ce7a420e2100d098`
- **Author / Date:** Francisco Javier (2026-11-29)
- **File:** `ggml/src/ggml-cuda/vendors/hip.h`
- **Backend:** `rocm`
- **Notes:** HIP (ROCm) backend: fixes a CU_CHECK macro-shadowing bug that caused an infinite loop with VMM.

## 47. llama-cpp — webgpu: apply the weight scale of MUL_MAT and MUL_MAT_ID (#33266)

- **Commit:** `b80ec40d090c71399d9eb42eed17f4575ddef97c`
- **Author / Date:** Pascal (2026-11-29)
- **File:** `ggml/src/ggml-webgpu/ggml-webgpu-shader-lib.hpp`
- **Backend:** `webgpu`
- **Notes:** WebGPU backend: applies the tensor weight scale in MUL_MAT and MUL_MAT_ID, fixing quantized matmul and MoE token-scaling results on the WebGPU backend.

## 48. llama-cpp — llama : budget graph nodes for KV cache rotation (#33382)

- **Commit:** `713fee7fb05ceb2d5850dece2233019254da2055`
- **Author / Date:** Aman Gupta (2026-12-01)
- **File:** `src/llama-context.cpp`
- **Backend:** `cuda`
- **Notes:** Adds budgeting of graph nodes for KV-cache rotation in the CUDA graph scheduler.

## 49. llama-cpp — CUDA: one thread per row for soft_max and sum_rows on short rows (#33187)

- **Commit:** `019951ec44642d01783fe98dfbb01b575deb7c1b`
- **Author / Date:** Pascal (2026-11-30)
- **File:** `ggml/src/ggml-cuda/reduce_rows.cuh`
- **Backend:** `cuda`
- **Notes:** CUDA backend: uses one thread per row for soft_max and sum_rows on short rows.

## 50. llama-cpp — ggml-cuda: Add GCN HIP sparse fattn (#30370)

- **Commit:** `bb5aacd61dd8e3dd3ab500e8ea5ecdae40b25823`
- **Author / Date:** thelittlefireman (2026-11-30)
- **File:** `ggml/src/ggml-cuda/fattn-tile.cuh`
- **Backend:** `rocm`
- **Notes:** GGML-CUDA (HIP) backend: adds GCN/HIP sparse flash-attention support for AMD GPUs.

## 51. llama-cpp — webgpu: speed up prefill for flash_attn (#33192)

- **Commit:** `63e22e63bce2ced463934c8a83f660bcc7534d69`
- **Author / Date:** Xuan-Son Nguyen (2026-11-29)
- **File:** `ggml/src/ggml-webgpu/ggml-webgpu-shader-lib.hpp`
- **Backend:** `webgpu`
- **Notes:** WebGPU backend: speeds up flash-attention prefill.

## 52. tensorflow — Introduce Vulkan API with integration tests.

- **Commit:** `7f2d8106f5d1dafde01a02c5bc442f5e9e20357f`
- **Author / Date:** Fabio Riccardi (2020-05-26)
- **File:** `tensorflow/lite/delegates/gpu/api.cc`
- **Backend:** `vulkan`
- **Notes:** Introduces the Vulkan API with integration tests, the foundation of TFLite's Vulkan GPU backend.

## 53. tensorflow — Add experimental Vulkan support to TFLite delegate.

- **Commit:** `5874c1424db542293276cdaeb21f8de9febabd60`
- **Author / Date:** Fabio Riccardi (2020-09-10)
- **File:** `tensorflow/lite/delegates/gpu/delegate.h`
- **Backend:** `vulkan`
- **Notes:** Adds experimental Vulkan support to the TFLite delegate, enabling GPU delegation on Vulkan 1.1+ devices.

## 54. tensorflow — Get the TFLite Vulkan backend to work on iOS and macOS with MoltenVK.

- **Commit:** `b38cb7c7a1b3a3a789528601f043ca036691d4d7`
- **Author / Date:** Fabio Riccardi (2020-03-31)
- **File:** `tensorflow/lite/delegates/gpu/common/gpu_info.h`
- **Backend:** `vulkan`
- **Notes:** Ports the TFLite Vulkan backend to work on iOS and macOS via MoltenVK, expanding Vulkan to Apple platforms.

## 55. tensorflow — Using special version of PerformReadPerChannelSelector for Adreno in Vulkan API.

- **Commit:** `557598be3233b8d27a71dec219962a2385041a6e`
- **Author / Date:** Raman Sarokin (2022-08-22)
- **File:** `tensorflow/lite/delegates/gpu/common/task/tensor_desc.cc`
- **Backend:** `vulkan`
- **Notes:** Uses a special PerformReadPerChannelSelector variant for Adreno GPUs in the Vulkan API, working around a mobile-GPU quirk.

## 56. tensorflow — Add Vulkan memory objects to TfLite GPU API.

- **Commit:** `25a06bc503c7d07ffc5480ac107e3c8681937971`
- **Author / Date:** A. Unique TensorFlower (2020-01-09)
- **File:** `tensorflow/lite/delegates/gpu/api.h`
- **Backend:** `vulkan`
- **Notes:** Adds Vulkan memory objects to the TfLite GPU API for managing device-visible memory on Vulkan.

## 57. tensorflow — PR #54001: [ROCm] Non-temporal cache hints for gfx950

- **Commit:** `e8cf9e2f5ed08e2507247e84259a31bac13685a0`
- **Author / Date:** zoranjovanovic-ns (2026-11-27)
- **File:** `third_party/xla/xla/backends/gpu/codegen/emitters/mlir_kernel_emitter_test.cc`
- **Backend:** `rocm`
- **Notes:** Adds non-temporal cache hints for gfx950 (CDNA4 / MI350) in the ROCm backend, optimizing cache behavior on AMD GPUs.

## 58. tensorflow — PR #53375: [ROCm] Enable and fix some of the Triton tests on ROCm

- **Commit:** `4ab9ec07a488972770e4d8000b7d4fd3fbded708`
- **Author / Date:** Milica Makevic (2026-11-26)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/support.cc`
- **Backend:** `rocm`
- **Notes:** Enables and fixes Triton tests on ROCm, improving Triton codegen portability to AMD GPUs.

## 59. tensorflow — PR #52810: [GPU][ROCm] Request exportable (POSIX fd) handles for VMM allocations

- **Commit:** `033acd431187b02711426f1275831e52754d7754`
- **Author / Date:** Maxime France-Pillois (2026-11-19)
- **File:** `third_party/xla/xla/stream_executor/rocm/rocm_vmm_allocator.h`
- **Backend:** `rocm`
- **Notes:** Requests exportable (POSIX fd) handles for VMM (virtual memory manager) allocations on ROCm, enabling host-device memory sharing/export.

## 60. tensorflow — PR #52998: [XLA:GPU][ROCm] Use the device warp size in coalescing analysis

- **Commit:** `af20b7503775d3f3b0098a662d2c9fb7f127fb25`
- **Author / Date:** Aleksei Nurmukhametov (2026-11-25)
- **File:** `third_party/xla/xla/backends/gpu/cost_model/coalescing_analysis.cc`
- **Backend:** `rocm`
- **Notes:** Uses the device warp size (instead of a hard-coded value) in coalescing analysis for ROCm, improving memory-coalescing decisions on AMD wavefronts.

## 61. tensorflow — [XLA:GPU] Support sign in the block-level Triton emitter.

- **Commit:** `211fc6c652e3aea1ea202d63193ec44439154196`
- **Author / Date:** Vladimir Suvorov (2026-11-27)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/support.cc`
- **Backend:** `triton`
- **Notes:** Adds sign support to the block-level Triton emitter, extending XLA Triton codegen (used for AMD/NVIDIA) with sign operations.

## 62. tensorflow — Support HLO reverse in XTile and XLA:GPU Triton codegen

- **Commit:** `a48285a5614a75538aa62d884d76e092a58ca99c`
- **Author / Date:** Alexander Belyaev (2026-11-30)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/ir/triton_xla_ops.cc`
- **Backend:** `triton`
- **Notes:** Supports HLO reverse in XTile and XLA:GPU Triton codegen, extending the Triton-based code generation backend.

## 63. tensorflow — [XLA:GPU] Switch one-shot Triton all-reduce to push writes

- **Commit:** `a8856ffea9c55bb4d54c59362a8c426662824fc5`
- **Author / Date:** Levon Ter-Grigoryan (2026-11-30)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/collective_emitter.cc`
- **Backend:** `triton`
- **Notes:** Switches the one-shot Triton all-reduce to push writes, a performance improvement for Triton-generated collectives.

## 64. tensorflow — [XLA:GPU] Allow reverse scans in Triton.

- **Commit:** `921846ca23aab896f64107772e80b6b8f88c103c`
- **Author / Date:** Christian Sigg (2026-11-26)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/support.cc`
- **Backend:** `triton`
- **Notes:** Allows reverse scans in Triton codegen, broadening the Triton emitter's supported HLO.

## 65. tensorflow — [XLA:GPU] Emit two-shot Triton AllGather into symmetric peer output buffers.

- **Commit:** `ff4121e6acc9306206589440bbf068ba9c54ad2e`
- **Author / Date:** Sohaib Iftikhar (2026-11-25)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/collective_emitter.cc`
- **Backend:** `triton`
- **Notes:** Emits two-shot Triton AllGather into symmetric peer output buffers, optimizing collective communication codegen.

## 66. tensorflow — [XLA:GPU] Allow Triton scans over a dimension that is not logically last.

- **Commit:** `b35aeaca374037369fb974fec25bf48e2d05781c`
- **Author / Date:** Christian Sigg (2026-11-25)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/fusion.cc`
- **Backend:** `triton`
- **Notes:** Allows Triton scans over a dimension that is not logically last, extending non-trivial Triton codegen support.

## 67. tensorflow — Update default Triton GEMM configs for VR200

- **Commit:** `34eafdbbca2199b62e23bcb57b3199c637332a13`
- **Author / Date:** Joshua Lang (2026-11-24)
- **File:** `third_party/xla/xla/backends/gpu/autotuner/triton/default_configs/vr200.txtpb`
- **Backend:** `triton`
- **Notes:** Updates default Triton GEMM configs for VR200 (next-gen GPU), tuning the Triton GEMM autotuner configs.

## 68. tensorflow — PR #52930: [XLA:GPU][oneAPI] Upgrade to oneCCL 2022.2.0

- **Commit:** `491cd4a15dd925d9085ed978e60b71aeb1f45cc3`
- **Author / Date:** Nhat Le (2026-11-30)
- **File:** `third_party/xla/third_party/oneccl/workspace.bzl`
- **Backend:** `oneapi`
- **Notes:** Upgrades the oneAPI backend to oneCCL 2022.2.0 for Intel XPU collective communication.

## 69. tensorflow — PR #53840: [XLA:GPU][oneAPI] Align XPU Triton hook with upstream Triton

- **Commit:** `281d38c5ecdb74f1d6778c0ffef640cde8ccee28`
- **Author / Date:** Akhil Goel (2026-11-25)
- **File:** `third_party/xla/third_party/triton/intel_xpu/workspace.bzl`
- **Backend:** `oneapi`
- **Notes:** Aligns the XPU Triton hook with upstream Triton for the oneAPI backend, improving Intel-GPU Triton codegen.

## 70. tensorflow — PR #53727: [XLA:GPU][oneAPI] Override platform_comm() on oneCCL backend

- **Commit:** `9effe9264882cb982c9c9dba313cf1b0e80826f9`
- **Author / Date:** Nhat Le (2026-11-24)
- **File:** `third_party/xla/xla/backends/gpu/collectives/oneccl_communicator.h`
- **Backend:** `oneapi`
- **Notes:** Overrides platform_comm() on the oneCCL backend for oneAPI, wiring Intel XPU collective communication.

## 71. tensorflow — Upgrade TFLite Metal GPU delegate language selection up to Metal 3.2.

- **Commit:** `9bd5b21919f31362191a7c855335e7575c6256f0`
- **Author / Date:** A. Unique TensorFlower (2026-11-09)
- **File:** `tensorflow/lite/delegates/gpu/common/gpu_info.cc`
- **Backend:** `metal`
- **Notes:** Upgrades the TFLite Metal GPU delegate to select up to the Metal 3.2 language version, modernizing the Apple-GPU delegate.

## 72. directml — Use custom heaps by default for cache-coherent UMA devices (#580)

- **Commit:** `6a5919ceca099063113eed446293b3201a897ef8`
- **Author / Date:** Justin Stoecker (2024-04-30)
- **File:** `DxDispatch/src/dxdispatch/Device.h`
- **Backend:** `dml`
- **Notes:** DxDispatch now allocates DML buffers from custom L0/WRITE_COMBINE heaps by default when D3D12_FEATURE_ARCHITECTURE1 reports UMA && CacheCoherentUMA, so Upload memcpys straight into the mapped buffer and Download maps it directly instead of using staging upload/readback copies; adds --disable_custom_heaps and checks ComputeOnlyCustomHeapSupported for CORE/GENERIC feature-level adapters.

## 73. directml — Enable fast DML resource allocation and residency management. (#160)

- **Commit:** `8baf9fd3c1cfe11f389d4b6fae61f077b5ed0da7`
- **Author / Date:** Bryan B (2021-11-12)
- **File:** `Python/src/util.h`
- **Backend:** `dml`
- **Notes:** Replaces raw CreateCommittedResource paths in the Python DML device with gpgmm::d3d12::ResourceAllocator + ResidencyManager, feeding D3D12_FEATURE_DATA_ARCHITECTURE.IsUMA and ResourceHeapTier into ALLOCATOR_DESC and wrapping every ExecuteCommandLists in a ResidencySet for fast suballocation/residency (authored by an Intel engineer).

## 74. directml — Fix implementation of DMLCalcBufferTensorSize for buffers of size >4GB (#296)

- **Commit:** `4e48e631bb0ca60947e5e49d2c70f94df8282d01`
- **Author / Date:** Adrian Tsai (2022-09-20)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Fixes DMLCalcBufferTensorSize in DirectMLX so tensors larger than 4 GB are sized correctly: the stride-less path now seeds the product from sizes[0] instead of 1 (avoiding a wasted multiply) and the strided path casts indexOfLastElement to UINT64 before multiplying by element size, preventing 32-bit overflow on big weights/buffers.

## 75. directml — Harden the buffer size and strides calculation against numerical overflow (#734)

- **Commit:** `8700779fe7a09ea7a007cf3d7ab4293c78e41017`
- **Author / Date:** Chai Chaoweeraprasit (2026-04-27)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Hardens DirectMLX tensor-size math with explicit UINT64 add/multiply overflow predicates in DMLCalcBufferTensorSize, throwing std::overflow_error (or abort() when exceptions are disabled) instead of silently returning a truncated/zero size; also returns 0 for dimensionCount==0 or any zero dimension.

## 76. directml — Add int4 support to DMLX (#572)

- **Commit:** `68d3ab6cbd32de391b68767d0221842d9dd03461`
- **Author / Date:** Patrice Vignola (2024-03-29)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Adds int4/uint4 DML_TENSOR_DATA_TYPE support to DirectMLX by converting DMLCalcBufferTensorSize from elementSizeInBytes to elementSizeInBits (4-bit types gated behind DML_TARGET_VERSION >= 0x6300) and rounding sub-byte sizes up to 4-byte alignment, enabling quantized 4-bit weight tensors.

## 77. directml — Add ConvolutionInteger & QuantizedLinearConvolution to DirectMLX.h (#283)

- **Commit:** `d1bb24b314ebda43c76cc61a7ce6621c552530eb`
- **Author / Date:** Carson Swope (2022-08-22)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Implements previously TODO DMLX operators ConvolutionInteger and QuantizedLinearConvolution (with optional input/filter zero-point tensors, strides, dilations, padding, groupCount and explicit output sizes), exposing DirectML's integer/quantized convolution metacommand-friendly operator descriptors.

## 78. directml — Add MVN2 and Dequantize support (#591)

- **Commit:** `4d65cad0be33712d078ff00709359cca7391fd11`
- **Author / Date:** Patrice Vignola (2024-06-07)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Adds DML_OPERATOR_MEAN_VARIANCE_NORMALIZATION2 (separate UseMean/UseVariance flags, gated on DML_TARGET_VERSION >= 0x6300 with fallback to MVN1) and a full Dequantize() helper taking quantizationParameters plus DML_QUANTIZATION_TYPE to DirectMLX.

## 79. directml — User/chrila/enable graph compile (#606)

- **Commit:** `61a1a5085aa24b857841ffd99ca4af3003ca5561`
- **Author / Date:** Christian Larson (2024-07-12)
- **File:** `DxDispatch/src/model/Model.h`
- **Backend:** `dml`
- **Notes:** Teaches DxDispatch DmlDispatchable to build a DML_GRAPH_DESC around a single operator node and call IDMLDevice1::CompileGraph instead of CompileOperator (new DmlCompileType model option), including the required difference that optional unbound tensors must be omitted from the graph rather than bound as DML_BINDING_TYPE_NONE.

## 80. directml — Add DmlSerialized Dispatchable to DxDispatch (#601)

- **Commit:** `32e3d12955588c18c2365919f9233b6de9c7d5e2`
- **Author / Date:** Bereket Nigussie (2024-08-20)
- **File:** `DxDispatch/src/model/Model.h`
- **Backend:** `dml`
- **Notes:** Adds a DmlSerialized dispatchable to DxDispatch that deserializes a flatbuffer DML graph (DML 1.14.2 serialization helpers + flatbuffers dependency) into an IDMLCompiledOperator, letting serialized/precompiled graphs be dispatched without rebuilding operator descs in JSON.

## 81. directml — Fix debug callback not showing output (#581)

- **Commit:** `1c3ade672811471453dccc796c8c39eaeead76ae`
- **Author / Date:** Justin Stoecker (2024-05-01)
- **File:** `DxDispatch/src/dxdispatch/Device.cpp`
- **Backend:** `dml`
- **Notes:** Fixes DxDispatch's debug-layer callback, which passed the callback context instead of the message string to fmt::format and passed nullptr as the callback context (so no output was ever logged); now passes the logger and filters D3D12_MESSAGE_ID_META_COMMAND_UNSUPPORTED_PARAMS because DML internally probes unsupported metacommands.

## 82. directml — Add missing call to reset D3D command allocator (#86)

- **Commit:** `0cc4cf4073925d5f61c328e5e69f8bec5439b87d`
- **Author / Date:** Justin Stoecker (2021-03-17)
- **File:** `Samples/HelloDirectML/main.cpp`
- **Backend:** `dml`
- **Notes:** Fixes a D3D12 synchronization bug in the HelloDirectML sample: the command list/allocator were reset immediately after ExecuteCommandLists, before the fence signaled, which can corrupt in-flight GPU work or hang; the Reset calls now happen after WaitForSingleObjectEx on the fence.

## 83. directml — compute queue for core/ml adapters only (#635)

- **Commit:** `1c6427aa666e39c2b76ed4ad1acf795ff05309ef`
- **Author / Date:** Justin Stoecker (2024-08-21)
- **File:** `Samples/DirectML_ESRGAN/helpers.cpp`
- **Backend:** `dml`
- **Notes:** ESRGAN DML sample now queries D3D12_FEATURE_FEATURE_LEVELS across GENERIC/CORE/11_0/12_1 and uses a COMPUTE queue only for CORE-or-lower adapters (NPU/compute-only), switching to a DIRECT queue on graphics-capable adapters that report a higher feature level.

## 84. directml — Add deferred binding and core adapter (#515)

- **Commit:** `ac9f01c2cd69dcc5d05879c8f91b3ba11d657756`
- **Author / Date:** Christian Larson (2023-10-19)
- **File:** `DxDispatch/src/model/Model.h`
- **Backend:** `dml`
- **Notes:** Adds deferred binding plus DxCore adapter support to DxDispatch: buffers marked useDeferredBinding have their size/shape resolved only after execution (DML deferred resource allocation), and command-list type is chosen dynamically from DxCoreAdapterFeatures instead of hardcoded, with zero-size buffers skipped.

## 85. directml — Add sample showing how to enumerate NPU devices (#552)

- **Commit:** `da3abe62d6e22084d24a291389011991af3444b8`
- **Author / Date:** Sheil Kumar (2024-03-14)
- **File:** `Samples/DirectMLNpuInference/pch.h`
- **Backend:** `dml`
- **Notes:** New DirectMLNpuInference sample enumerating NPUs via DXCore (DXCore.dll factory, DXCORE_ADAPTER_ATTRIBUTE_D3D12_CORE_COMPUTE filter excluding GRAPHICS adapters), then creates the D3D12/DML device and runs mobilenetv2-7-fp16 on it.

## 86. directml — Add code for creating Generic ML devices to NPU starter sample (#599)

- **Commit:** `46f3e141a0937ca4d17c1af9ed19b0c210c566e1`
- **Author / Date:** Zu-shi (2024-06-25)
- **File:** `Samples/DirectMLNpuInference/main.cpp`
- **Backend:** `dml`
- **Notes:** Extends the NPU starter sample with a forceGenericMLDevice path that selects adapters supporting DXCORE_ADAPTER_ATTRIBUTE_D3D12_GENERIC_ML (the Generic ML device class used by NPUs) in addition to the existing CORE_COMPUTE/graphics filtering.

## 87. directml — For NPU Sample, add flexibility in device creation options and fix Generic ML Device logic (#624)

- **Commit:** `94fafe580e31ad6b3a83b343205b5ddfcae08745`
- **Author / Date:** Zu-shi (2024-10-22)
- **File:** `Samples/DirectMLNpuInference/main.cpp`
- **Backend:** `dml`
- **Notes:** Reworks NPU sample device creation to enumerate via CreateAdapterList(DXCORE_ADAPTER_ATTRIBUTE_D3D12_GENERIC_ML) with required/disallowed adapter-attribute filtering, drops to D3D_FEATURE_LEVEL_1_0_GENERIC when needed, creates the device under COMPUTE if no CORE adapter exists, and was tested on Intel NPU hardware.

## 88. directml — Support enumerating graphics adapters based on a given GPU preference (#217)

- **Commit:** `1e6b2d872331e7ed78f2ac6ddcc4338824fe8525`
- **Author / Date:** mingmingtasd (2022-04-20)
- **File:** `Python/src/device.cpp`
- **Backend:** `dml`
- **Notes:** Python DML device creation now accepts DXGI_GPU_PREFERENCE and enumerates adapters with IDXGIFactory6::EnumAdapterByGpuPreference, explicitly skipping WARP/Microsoft Basic Render Driver (vendor 0x1414, device 0x8c or SOFTWARE flag) so the requested discrete/integrated GPU is actually selected.

## 89. directml — Dxdispatch: option to clear D3D shader caches (#441)

- **Commit:** `70b0af99726df3b3819a2b4bb4f400bc7b43b1d7`
- **Author / Date:** Justin Stoecker (2023-04-19)
- **File:** `DxDispatch/src/dxdispatch/Device.h`
- **Backend:** `dml`
- **Notes:** Adds a --clear_shader_caches option to DxDispatch that calls ID3D12Device::ShaderCacheControl(D3D12_SHADER_CACHE_CONTROL_FLAG_CLEAR) for IMPLICIT_D3D_CACHE_FOR_DRIVER, IMPLICIT_D3D_CONVERSIONS, IMPLICIT_DRIVER_MANAGED and APPLICATION_MANAGED caches, for reproducible DML shader-compilation perf measurements.

## 90. directml — Use DML_TENSOR_DATA_TYPE_UINT8 for ONNX_TENSOR_ELEMENT_DATA_TYPE_BOOL (#651)

- **Commit:** `e6e559746b1dd68a255293ce0ab8c2a7222a1977`
- **Author / Date:** Indy Zhu (2024-10-10)
- **File:** `DxDispatch/src/dxdispatch/OnnxDispatchable.cpp`
- **Backend:** `dml`
- **Notes:** Fixes a type-mapping bug in DxDispatch's ONNX path where ONNX_TENSOR_ELEMENT_DATA_TYPE_BOOL mapped to DML_TENSOR_DATA_TYPE_UNKNOWN, producing invalid DML tensors; it now maps to DML_TENSOR_DATA_TYPE_UINT8 (1 byte) and asserts no remaining UNKNOWN mappings.

## 91. directml — Remove single-node graph optimization (#69)

- **Commit:** `6fed953ec96cc6e67f06e7a74de3dd2711b2947c`
- **Author / Date:** Justin Stoecker (2021-01-04)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Removes the DirectMLX single-node shortcut that bypassed graph creation and called IDMLDevice::CompileOperator directly, so even one-node graphs go through IDMLDevice::CompileGraph (DML_GRAPH_DESC) enabling graph-level fusion and consistent compilation/flag behavior.

## 92. pytorch — [ROCm] Choose the hipMemImportFromShareableHandle fd form at runtime in the caching allocator (#205966) (#205966)

- **Commit:** `f2a2d5338c8c6eb511d1a9af34d529383fbb8196`
- **Author / Date:** Chaitanya Poluri (2026-11-26)
- **File:** `c10/cuda/CUDACachingAllocator.cpp`
- **Backend:** `rocm`
- **Notes:** ROCm: the HIP caching allocator now selects the hipMemImportFromShareableHandle fd form (POSIX fd vs. syncable handle) at runtime instead of at compile time, fixing IPC/host-device memory import across ROCm versions.

## 93. pytorch — [SymmMem][ROCm] Choose the hipMemImportFromShareableHandle fd form at runtime (#205968) (#205968)

- **Commit:** `205e1e1fca6c6634bff5b06691d6648a4f72fe9a`
- **Author / Date:** Chaitanya Poluri (2026-11-26)
- **File:** `torch/csrc/distributed/c10d/symm_mem/CUDASymmetricMemory.cu`
- **Backend:** `rocm`
- **Notes:** SymmMem on ROCm picks the hipMemImportFromShareableHandle fd form at runtime, so symmetric-memory (peer-mapped) buffers can be exported/imported on AMD GPUs regardless of runtime variant.

## 94. pytorch — [ROCm] Respect node priority in CUDA graph instantiate on ROCm 10.2+ (#205744)

- **Commit:** `747a7b004a051a5ae569aad9e906a89508ed3e0a`
- **Author / Date:** Chinmay Kuchinad (2026-11-20)
- **File:** `aten/src/ATen/cuda/CUDAGraph.cpp`
- **Backend:** `rocm`
- **Notes:** ROCm: respects node priority when instantiating CUDA/HIP graphs on ROCm 10.2+, so graph-captured work keeps its scheduling priority on AMD GPUs (graph feature ported to non-CUDA).

## 95. pytorch — [ROCm][CK] gfx942 BM64 D128 group-mode FMHA instances and opt-in no-LSE inference (#200866) (#200866)

- **Commit:** `6936fc21ec2e8f70d31249bd66a35338285a5045`
- **Author / Date:** Wenjie Yang (2026-11-20)
- **File:** `aten/src/ATen/native/transformers/hip/flash_attn/ck/mha_varlen_fwd_ck.hip`
- **Backend:** `rocm`
- **Notes:** ROCm: adds Composable Kernel (CK) gfx942 BM64/D128 group-mode FMHA (flash attention) kernel instances plus opt-in no-LSE inference, extending AMD-native attention kernels.

## 96. pytorch — [PyTorch][ROCm] Allow CK SDPA kernels on gfx1250 and test CK SDPA head dims (#205552)

- **Commit:** `1a2fb1cdcda7f865adf5a1b1c34d82e39f714197`
- **Author / Date:** Hao Wu (2026-11-23)
- **File:** `aten/src/ATen/native/transformers/hip/flash_attn/ck/launch_kernel_pt.hpp`
- **Backend:** `rocm`
- **Notes:** ROCm: allows CK SDPA kernels on gfx1250 and adds head-dim coverage tests, broadening the AMD Composable-Kernel attention backend to newer silicon.

## 97. pytorch — [ROCm] Row-parallel last-dim and 1-D cumsum / cumprod on gfx950 and gfx1250 (#206268)

- **Commit:** `1da6336ad21caaf7b3a9e2d814a7854bc2913a47`
- **Author / Date:** Jerry Mannil (2026-11-25)
- **File:** `aten/src/ATen/native/cuda/ScanUtils.cuh`
- **Backend:** `rocm`
- **Notes:** ROCm: implements row-parallel last-dim and 1-D cumsum/cumprod on gfx950 and gfx1250, adding AMD-specific scan kernel strategies.

## 98. pytorch — [ROCm]: Add Group Gemm Backend Selection Heuristic (#204242)

- **Commit:** `be6edbd6b5c55cff0d852aa5e79d4dab4f450e5c`
- **Author / Date:** TheRealMichaelWang (2026-11-25)
- **File:** `aten/src/ATen/Context.cpp`
- **Backend:** `rocm`
- **Notes:** ROCm: adds a group-GEMM backend selection heuristic so AMD builds choose the fastest available GEMM backend per shape.

## 99. pytorch — [ROCm] FlyDSL TopK: Two-level radix threshold scan (#206351)

- **Commit:** `06727185f91d80f747e249e56ecef7c2d019d8dc`
- **Author / Date:** Arash Pakbin (2026-11-25)
- **File:** `test/python_native/test_topk_flydsl.py`
- **Backend:** `rocm`
- **Notes:** ROCm: adds a FlyDSL TopK kernel using a two-level radix threshold scan, an AMD-native replacement for the CUDA TopK path.

## 100. pytorch — [ROCm][TokenSwitch] Add TokenSwitchMoRI, a MoRI EP v2 backend (#201225)

- **Commit:** `fd770cc55b3374aaecd2156e5dc98bffb626d805`
- **Author / Date:** Jeff Daily (2026-11-23)
- **File:** `test/distributed/test_token_switch.py`
- **Backend:** `rocm`
- **Notes:** ROCm: adds TokenSwitchMoRI, a MoRI EP v2 expert-parallel backend for AMD, replacing NCCL-based dispatch on ROCm.

## 101. pytorch — [ROCm] Replace deprecated HIP atomics and hipcub::Equality (#205142)

- **Commit:** `9325a57c42d17e3b378e10b381d29d1cfc76c52e`
- **Author / Date:** ethanwee1 (2026-11-24)
- **File:** `test/cpp/aoti_abi_check/cuda/test_rocm_packed_atomic.cu`
- **Backend:** `rocm`
- **Notes:** ROCm: replaces deprecated HIP atomics and hipcub::Equality usages, a correctness/portability bug fix for newer ROCm toolchains.

## 102. pytorch — [MPS] Optimize SDPA for wide heads (#206767)

- **Commit:** `a3968f4da62c133feaaa9c183269a07cbc5d4f01`
- **Author / Date:** Isalia20 (2026-11-28)
- **File:** `aten/src/ATen/native/mps/kernels/Attention.h`
- **Backend:** `metal`
- **Notes:** MPS (Apple Metal): optimizes SDPA for wide heads, improving attention throughput on Apple GPUs.

## 103. pytorch — [MPS] Expose Metal SDPA kernels as the memory efficient attention backend (#202957)

- **Commit:** `83e3e8add0ddb03f2c26481b528c463acdc7fb00`
- **Author / Date:** Nikita Shulga (2026-11-27)
- **File:** `aten/src/ATen/native/mps/kernels/Attention.h`
- **Backend:** `metal`
- **Notes:** MPS: exposes the Metal SDPA kernels as the memory-efficient attention backend, so scaled_dot_product_attention dispatches to Metal instead of falling back to math.

## 104. pytorch — [MPS] Keep wide contiguous softmax rows in registers (#206248)

- **Commit:** `2f8ab2eccb7c08fe2db708f06968b5a7ca7226fc`
- **Author / Date:** Giovanni Versiglioni (2026-11-30)
- **File:** `aten/src/ATen/native/mps/kernels/SoftMax.h`
- **Backend:** `metal`
- **Notes:** MPS: keeps wide contiguous softmax rows in registers instead of spilling through shared/threadgroup memory, reducing bandwidth for softmax.

## 105. pytorch — [MPS] Use MPP for NVFP4 2d x 2d _scaled_grouped_mm_v2 (#206519)

- **Commit:** `fe7ad294b196bac0155d1757e8a6d26bcf17c269`
- **Author / Date:** Nikita Shulga (2026-11-24)
- **File:** `aten/src/ATen/native/mps/kernels/ScaledMM.metal`
- **Backend:** `metal`
- **Notes:** MPS: uses Metal Performance Primitives (MPP) for NVFP4 2dx2d _scaled_grouped_mm_v2, bringing FP4 block-scaled GEMM to Apple GPUs.

## 106. pytorch — [Inductor][MPS] Don't materialize the SDPA attention mask per head (#207064)

- **Commit:** `cd0a24afe016b4744726d694b2dffcf67487eef5`
- **Author / Date:** Isalia20 (2026-11-30)
- **File:** `test/inductor/test_cuda_repro.py`
- **Backend:** `metal`
- **Notes:** Inductor/MPS: avoids materializing the SDPA attention mask once per head, cutting memory and code size on the Metal backend.

## 107. pytorch — [xpu] Introduce pin_memory&unpin_memory on XPU (#195819)

- **Commit:** `5d781579b3d8ab5a612c7ce9d9b2055e0a26f6f0`
- **Author / Date:** Yu, Guangye (2026-11-27)
- **File:** `c10/xpu/XPUFunctions.cpp`
- **Backend:** `xpu`
- **Notes:** XPU: introduces pin_memory()/unpin_memory() on Intel GPUs, adding host-memory pinning support (the SYCL analog of cudaMallocHost/ cudaHostRegister) to the XPU backend.

## 108. pytorch — [xpu] Fix from_blob on pinned host memory (#206921)

- **Commit:** `78e5a04f4e86ae09e0120001e152b388d9e6033f`
- **Author / Date:** Yu, Guangye (2026-11-28)
- **File:** `aten/src/ATen/test/xpu_device_test.cpp`
- **Backend:** `xpu`
- **Notes:** XPU: fixes torch.from_blob() on pinned host memory, a correctness bug when wrapping host-allocated pinned buffers for Intel GPUs.

## 109. pytorch — [xpu][feature] Integrate OneDNN SDPA training forward/backward into XPU OVERRIDEABLE Backend (#162454)

- **Commit:** `10ae82bf67ba42bc8c417fa3db5b84dce3a11934`
- **Author / Date:** fengqing.lu (2026-11-19)
- **File:** `aten/src/ATen/native/mkldnn/xpu/Attention.cpp`
- **Backend:** `xpu`
- **Notes:** XPU: integrates oneDNN SDPA training forward/backward into the XPU OVERRIDEABLE backend, so attention training uses oneDNN kernels on Intel GPUs.

## 110. pytorch — [xpu][1/N] Integrate OneDNN grouped_mm and scaled_grouped_mm (#195427)

- **Commit:** `77b184a94e545b62e43ea6945f808a86d7518ab4`
- **Author / Date:** fengqing.lu (2026-11-05)
- **File:** `aten/src/ATen/native/mkldnn/xpu/detail/GroupedMatmul.cpp`
- **Backend:** `xpu`
- **Notes:** XPU: integrates oneDNN grouped_mm and scaled_grouped_mm (1/N), enabling MoE-style grouped GEMM on Intel GPUs via oneDNN.

## 111. pytorch — [CMake] Build oneDNN by default on AArch64 (#203582)

- **Commit:** `c38c89461d5ce653e9cd8d4a572f720b91a0bbe5`
- **Author / Date:** Nikita Shulga (2026-11-05)
- **File:** `CMakeLists.txt`
- **Backend:** `cpu`
- **Notes:** Build: oneDNN is now built by default on AArch64, enabling ARM64 CPU acceleration (and AMX/SME-capable kernels) by default.

## 112. pytorch — [reland][xnnpack] default-enable KleidiAI with fbcode SME LTO fix (#203380) (#203380)

- **Commit:** `684e6b28d5226b0624683a8f2f9806d2cbd8fb6a`
- **Author / Date:** Jake Stevens (2026-11-04)
- **File:** `third_party/xnnpack.buck.bzl`
- **Backend:** `cpu`
- **Notes:** XNNPACK: default-enables KleidiAI (Arm SME/NEON micro-kernels) with an SME LTO fix, accelerating CPU inference on Arm.

## 113. pytorch — Faster NEON uint8 F.interpolate kernels for bilinear, bicubic, lanczos (#205668)

- **Commit:** `f324abd6ddfbf14f4450e37b6f8600eea4d2824c`
- **Author / Date:** Nicolas Hug (2026-11-23)
- **File:** `aten/src/ATen/native/cpu/UpSampleKernelNEONAntialias.h`
- **Backend:** `cpu`
- **Notes:** CPU: faster NEON uint8 implementations of F.interpolate bilinear/bicubic/lanczos, an Arm SIMD kernel optimization.

## 114. pytorch — [caffe2/layer_norm] Match AVX2 numerics on NEON in moments and bf16/half output (#204869) (#204869)

- **Commit:** `a5baa0e6fab9e8b2bb9872937fd03d1df74f7672`
- **Author / Date:** Nicolas De Carli (2026-11-16)
- **File:** `aten/src/ATen/native/cpu/layer_norm_kernel.cpp`
- **Backend:** `cpu`
- **Notes:** CPU: layer_norm NEON path now matches AVX2 numerics for moments and bf16/half output, fixing an ARM-vs-x86 numerical discrepancy bug.

## 115. pytorch — [CUDA] Skip garbage collection of cached blocks during graph capture (#206114)

- **Commit:** `df5fb4949fa9d5656b79aab2839b3ddb467313c2`
- **Author / Date:** Kapil Sharma (2026-11-24)
- **File:** `c10/cuda/CUDACachingAllocator.cpp`
- **Backend:** `cuda`
- **Notes:** CUDA: skips garbage collection of cached blocks during graph capture, preventing capture-time failures/hangs when the allocator frees memory inside a captured region.

## 116. pytorch — [CUDA] Keep cached segments during graph capture when an allocation fails (#206113)

- **Commit:** `06c79b1e5b4b6a8aa1a62f0b7d9f783c466896c2`
- **Author / Date:** Kapil Sharma (2026-11-24)
- **File:** `c10/cuda/CUDACachingAllocator.cpp`
- **Backend:** `cuda`
- **Notes:** CUDA: keeps cached segments during graph capture when an allocation fails, avoiding spurious OOMs inside CUDA-graph capture.

## 117. pytorch — [AOTI] Add a CUDA graph manager to the AOTI runtime (#202228)

- **Commit:** `84d2ed18688c3f7f2ef55d16e051b7c594f39889`
- **Author / Date:** Bin Bao (2026-11-13)
- **File:** `test/cpp/shim/test_cudagraph_manager.cpp`
- **Backend:** `cuda`
- **Notes:** AOTInductor: adds a CUDA graph manager to the AOTI runtime, so ahead-of-time-compiled models execute via CUDA-graph replay instead of per-op launches.

## 118. pytorch — [AOTI] Add a C API to run models as CUDA graphs (#202231)

- **Commit:** `53b8994d96ad5081f9884d5537a52f951015d6fe`
- **Author / Date:** Bin Bao (2026-11-13)
- **File:** `torch/csrc/inductor/aoti_runner/model_container_runner_cuda.h`
- **Backend:** `cuda`
- **Notes:** AOTInductor: adds a C API to run models as CUDA graphs, exposing graph replay to out-of-process AOTI runtimes.

## 119. pytorch — [AOTI] Fuse the CUDA graph manager's input and output copies (#203116)

- **Commit:** `e361c41135631244bec5eae8ee3c3ffffef57e64`
- **Author / Date:** Bin Bao (2026-11-13)
- **File:** `test/cpp/shim/test_cudagraph_manager.cpp`
- **Backend:** `cuda`
- **Notes:** AOTInductor: fuses the CUDA graph manager's input and output copies into one kernel, cutting per-replay copy overhead.

## 120. pytorch — [cudagraph_trees] Add out-of-tree accelerator backend interfaces for CUDA Graph Trees (#194598)

- **Commit:** `1de82c1247e56ae314a8ea7d48b541c0e39b91a7`
- **Author / Date:** luochao60 (2026-11-17)
- **File:** `test/dynamo/test_utils.py`
- **Backend:** `cuda`
- **Notes:** CUDA Graph Trees: adds out-of-tree accelerator backend interfaces, letting non-CUDA backends (XPU/ROCm/etc.) plug into the cudagraph_trees machinery.

## 121. pytorch — [CachingHostAllocator] Add thread-routed pinned host memory pools (#200762)

- **Commit:** `8d5a3010668c665b4f8cc44e07c5a777a0d9abc2`
- **Author / Date:** sujuyu (2026-11-25)
- **File:** `aten/src/ATen/core/CachingHostAllocator.h`
- **Backend:** `cuda`
- **Notes:** CachingHostAllocator: adds thread-routed pinned host-memory pools, reducing contention on pinned-memory (cudaHostAlloc) allocation across threads.

## 122. pytorch — [cudaMallocAsync] Support torch.cuda.MemPool lifecycle (#192464)

- **Commit:** `414cd19699330cee0a8bfd43938e35acc4300031`
- **Author / Date:** Frank Lin (2026-10-13)
- **File:** `aten/src/ATen/cuda/CUDAGraph.cpp`
- **Backend:** `cuda`
- **Notes:** cudaMallocAsync: supports the torch.cuda.MemPool lifecycle so stream-ordered (cudaMallocAsync/cudaFreeAsync) pools can be shared and reused explicitly.

## 123. pytorch — [cudaMallocAsync] Trim the pool and retry once before raising OOM (#188110)

- **Commit:** `230caf912236d43581f7b6296f73a21733df55f3`
- **Author / Date:** Frank Lin (2026-07-07)
- **File:** `test/test_cuda.py`
- **Backend:** `cuda`
- **Notes:** cudaMallocAsync: trims the pool and retries once before raising OOM, a reliability fix for stream-ordered allocation pressure.

## 124. pytorch — [symm_mem] Roll back partial CUDA VMM allocation setup (#201284)

- **Commit:** `16fc997b24083c5181d2b23a5c946601908fe8c7`
- **Author / Date:** jackLei0901 (2026-10-27)
- **File:** `torch/csrc/distributed/c10d/symm_mem/CUDASymmetricMemory.cu`
- **Backend:** `cuda`
- **Notes:** symm_mem: rolls back partial CUDA VMM (cuMemCreate/cuMemMap) allocation setup on failure, fixing leaked virtual-memory-manager reservations.

## 125. pytorch — Fix CUDA 13 DSA `cudaMemAdvise` host location (cudaErrorInvalidValue) (#195899) (#195899)

- **Commit:** `f567f4fbfcedc5b35728b57cabb8a93be15c6ae6`
- **Author / Date:** Grace Cheng(Dev Infra) (2026-09-09)
- **File:** `c10/cuda/CUDADeviceAssertionHost.cpp`
- **Backend:** `cuda`
- **Notes:** Fixes CUDA 13 DSA cudaMemAdvise host-location argument that returned cudaErrorInvalidValue, restoring correct managed/unified-memory advice on systems with discrete system access.

## 126. pytorch — [activation_offloading] Add pinned memory pool for ao::offload ops (#186162)

- **Commit:** `f8b4a0feb49bcbe77711e03a53a42240cce4956f`
- **Author / Date:** Michael Lazos (2026-06-09)
- **File:** `test/dynamo/test_activation_offloading.py`
- **Backend:** `cuda`
- **Notes:** activation_offloading: adds a pinned host-memory pool for ao::offload ops, speeding activation offload to CPU via pre-pinned buffers.

## 127. pytorch — [cudaMallocAsync] Count graph-mem pool in memory_reserved() (#186809)

- **Commit:** `7d9e4d8d9485fdfafcac236a12264b6cf1ffbd85`
- **Author / Date:** Frank Lin (2026-07-17)
- **File:** `c10/cuda/CUDAMallocAsyncAllocator.cpp`
- **Backend:** `cuda`
- **Notes:** cudaMallocAsync: counts the graph-memory pool in memory_reserved(), fixing accounting for allocations captured inside CUDA graphs.

## 128. triton — [AMD] Fix rounding-mode handling in FpToFpOp lowering (#12813)

- **Commit:** `d820b154339b79f721d32a74219710fadec72810`
- **Author / Date:** Umang Yadav (2026-11-30)
- **File:** `lib/Dialect/Triton/IR/Ops.cpp`
- **Backend:** `rocm`
- **Notes:** [AMD] Fixes rounding-mode handling in FpToFpOp lowering, correcting float-conversion numerics on the ROCm backend.

## 129. triton — [AMD] Load the mbarrier state atomically in the wait loop (#12838)

- **Commit:** `82cd7d7d35f7d0a13e24f0425dbe847f680ef5dc`
- **Author / Date:** Aaryaman Vasishta (2026-11-29)
- **File:** `test/Conversion/amd/mbarrier_ops_to_llvm_cdna5.mlir`
- **Backend:** `rocm`
- **Notes:** [AMD] Loads the mbarrier state atomically in the wait loop, fixing a data race/hang in AMD barrier waits.

## 130. triton — [AMD] Accept buffer descriptors and soffset in buffer atomic RMW/CAS ops (#12964)

- **Commit:** `b5c80913c2b489f50fd1fac47ac9ae5eda61669d`
- **Author / Date:** Justin Rosner (2026-11-27)
- **File:** `python/src/gluon_ir.cc`
- **Backend:** `rocm`
- **Notes:** [AMD] Accepts buffer descriptors and soffset in buffer atomic RMW/CAS ops, exposing AMD's buffer-atomic instructions to Triton kernels.

## 131. triton — [AMD][Gluon] Fix scaled_downcast for CDNA4 verification and repeated registers (#12691)

- **Commit:** `2b7c54326a9a5b5d0265449890cf520a10dbfaa3`
- **Author / Date:** lijinpei-amd (2026-11-28)
- **File:** `python/test/gluon/test_frontend.py`
- **Backend:** `rocm`
- **Notes:** [AMD][Gluon] Fixes scaled_downcast for CDNA4 verification and repeated registers, a codegen bug on AMD CDNA4 low-precision downcasts.

## 132. triton — [AMD][gfx1250] Extend the TDM copy reorder to non-scaled dots (#12880)

- **Commit:** `24667335dc5a6e0a0f94c68834d8e6cf5b0455dd`
- **Author / Date:** Yi Qian (2026-11-24)
- **File:** `test/TritonGPU/amd/amd-pipeline-tdm.mlir`
- **Backend:** `rocm`
- **Notes:** [AMD][gfx1250] Extends the TDM (tensor data mover) copy reorder to non-scaled dots, improving DMA/shared-memory overlap on gfx1250.

## 133. triton — [AMD] Fix signed tl.atomic_max/min in intra-wave reduction (#12948)

- **Commit:** `116ce1aa1d1f79c707ff43ffa3cb36419f2231a1`
- **Author / Date:** Shotsan (2026-11-25)
- **File:** `test/Conversion/amd/tritongpu_to_llvm.mlir`
- **Backend:** `rocm`
- **Notes:** [AMD] Fixes signed tl.atomic_max/min in the intra-wave reduction, a correctness bug for signed atomics on AMD.

## 134. triton — [AMD] Expose AMD LDS allocation to LLVM with static shared memory (#12715)

- **Commit:** `4b346ae4c225f75299cb9d9bea4238a2b6ef8276`
- **Author / Date:** Nick Riasanovsky (2026-11-17)
- **File:** `python/test/unit/language/test_compile_only.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Exposes AMD LDS (local data share) allocation to LLVM with static shared memory, enabling better LDS usage on CDNA.

## 135. triton — [AMD][GLUON] Add bank conflict detection for padded shared layout (#12719)

- **Commit:** `d98b6b2a93cd5cc7720dabf61ff270cd54645156`
- **Author / Date:** Pengzhan Zhao (2026-11-13)
- **File:** `include/triton/Tools/GenericSwizzling.h`
- **Backend:** `rocm`
- **Notes:** [AMD][Gluon] Adds bank-conflict detection for padded shared layouts, letting AMD kernels avoid LDS bank conflicts.

## 136. triton — [AMD] Support PartitionedSharedLayout in TDM Store/Scatter for CDNA5 (#12702)

- **Commit:** `edb9e623fb16bbe12353dcda224f01a8b1e6ffca`
- **Author / Date:** Kyle Wang (2026-11-10)
- **File:** `test/Conversion/amd/tritongpu_tdm_to_llvm.mlir`
- **Backend:** `rocm`
- **Notes:** [AMD] Supports PartitionedSharedLayout in TDM Store/Scatter for CDNA5, extending AMD tensor-DMA shared-memory layouts.

## 137. triton — [AMD] Add `libdevice.ffs` for the HIP backend (#12736)

- **Commit:** `ecd97a63d120a6a5862dd0002a5544e8bb392a3b`
- **Author / Date:** Lei Zhang (2026-11-13)
- **File:** `python/test/unit/language/test_libdevice.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Adds libdevice.ffs for the HIP backend so find-first-set lowers to the AMD hardware instruction.

## 138. triton — [AMD] Make release atomics cover writes from every warp (#12657)

- **Commit:** `1c53e566ef8f719ff9b69132a72ad943e5409492`
- **Author / Date:** Lei Zhang (2026-11-14)
- **File:** `include/triton/Conversion/TritonGPUToLLVM/TargetInfoBase.h`
- **Backend:** `rocm`
- **Notes:** [AMD] Makes release atomics cover writes from every warp, fixing a memory-ordering bug in AMD multi-warp release semantics.

## 139. triton — [AMD] Use subarchitecture-aware target triples (#11532)

- **Commit:** `290d7da33057b6b1087e9e73d7acd8e5d0989bb1`
- **Author / Date:** Lei Zhang (2026-09-01)
- **File:** `python/test/unit/language/test_core.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Uses subarchitecture-aware target triples so codegen selects the correct AMD gfx target features.

## 140. triton — [AMD] Search HIP_PATH, hipconfig, and ROCM_PATH for libamdhip64 (#7959)

- **Commit:** `168505669af03eaff535f56a27fd18fceaf30a09`
- **Author / Date:** Luna (2025-08-26)
- **File:** `third_party/amd/backend/driver.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Searches HIP_PATH, hipconfig and ROCM_PATH for libamdhip64, fixing ROCm runtime discovery on AMD installs.

## 141. triton — [AMD] Enable Pingpong by default on gfx950 arch (#7697)

- **Commit:** `250b6eb9f533f43d1bb7fe2bafc0852869a4f5bb`
- **Author / Date:** Jungwook Park (2025-07-30)
- **File:** `third_party/amd/backend/compiler.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Enables the ping-pong (warp-specialized) scheduling model by default on gfx950, improving AMD GEMM pipelining.

## 142. triton — [AMD] Fix fp8 conversions on architectures not natively supporting fnuz (#10458)

- **Commit:** `bb5acbe59153a49b1fb4d00b9cf1f4c6a1729e43`
- **Author / Date:** Alexander Weinrauch (2026-06-04)
- **File:** `python/test/unit/language/test_conversions.py`
- **Backend:** `rocm`
- **Notes:** [AMD] Fixes FP8 conversions on architectures without native fnuz support, a correctness bug for FP8 on older AMD gfx targets.

## 143. triton — [AMD][ConSan] Handle startup cluster barrier synchronization in multi-CTA kernels (#12646)

- **Commit:** `eaf56d5e020480ca8b65fa6d5b687ba480cc7838`
- **Author / Date:** PMylon (2026-11-10)
- **File:** `include/triton/Dialect/TritonGPU/Transforms/Utility.h`
- **Backend:** `rocm`
- **Notes:** [AMD][ConSan] Handles startup cluster-barrier synchronization in multi-CTA kernels, fixing a race/hang in AMD cluster kernels.

## 144. triton — [AMD][CDNA5] Fix partition selection for transposing LDS loads (#12633)

- **Commit:** `0df169311f5d07fad29baeb1ddb05f83790e6081`
- **Author / Date:** PMylon (2026-11-12)
- **File:** `test/Conversion/amd/ds_transpose_cdna5.mlir`
- **Backend:** `rocm`
- **Notes:** [AMD][CDNA5] Fixes partition selection for transposing LDS loads, correcting shared-memory transpose on CDNA5.

## 145. triton — [TEST] Enable AMD multi-stream cuda graph test (#11247)

- **Commit:** `c57bf6d2cee549ae584afb2cead6636c3fee586b`
- **Author / Date:** Keren Zhou (2026-08-11)
- **File:** `third_party/proton/test/test_profile.py`
- **Backend:** `cuda`
- **Notes:** [TEST] Enables the AMD multi-stream CUDA/HIP graph test, verifying graph capture works across streams on the ROCm backend.

## 146. triton — [TESTING] Use context manager to disable GC during CUDA graph capture (#10712)

- **Commit:** `758c62f228c181f08277a9775abb1b29b537b784`
- **Author / Date:** Keren Zhou (2026-06-24)
- **File:** `python/triton/testing.py`
- **Backend:** `cuda`
- **Notes:** [TESTING] Uses a context manager to disable GC during CUDA graph capture, avoiding non-deterministic capture failures when objects are collected mid-capture.

## 147. triton — [KERNELS] vllm compatible version of CUDA Graph tracing for expert parallelism (#8563)

- **Commit:** `3c2e6f87d63e51b657e755d8965b5632233260b7`
- **Author / Date:** Keren Zhou (2025-10-28)
- **File:** `python/triton_kernels/bench/bench_mlp.py`
- **Backend:** `cuda`
- **Notes:** [KERNELS] Adds a vLLM-compatible CUDA Graph tracing path for expert parallelism, enabling graph-replayed MoE dispatch/combine.

## 148. triton — [GSan] Add helpers to export cuMemHandle pointer ranges (#10578)

- **Commit:** `bfb8498fe774657c2d7cbfa8066990f0a5907f44`
- **Author / Date:** peterbell10 (2026-06-16)
- **File:** `python/test/gsan/test_allocator.py`
- **Backend:** `cuda`
- **Notes:** [GSan] Adds helpers to export cuMemHandle pointer ranges, instrumenting CUDA VMM/unified allocations for the GPU sanitizer.

## 149. triton — [LANG] Expand tl.target_info and fail gracefully on CPU (#7869)

- **Commit:** `9be042ce38a23a1dbaba21fc16e5a1f8f0cc2ff5`
- **Author / Date:** peterbell10 (2025-08-15)
- **File:** `python/triton/language/target_info.py`
- **Backend:** `cpu`
- **Notes:** [LANG] Expands tl.target_info and fails gracefully on CPU, giving clearer diagnostics when a kernel is launched on a host/CPU target.

## 150. vllm — [ROCm][Perf][DSv4.1] Support dynamic EPLB with AITER MegaMoE (#70258)

- **Commit:** `728ed0bb3b4bd1d9325d05284e4b21db4231f58c`
- **Author / Date:** Shanshan Shen (2026-11-29)
- **File:** `tests/models/test_deepseek_v4_aiter_mega_moe.py`
- **Backend:** `rocm`
- **Notes:** ROCm: supports dynamic EPLB (expert-parallel load balancing) with the AITER MegaMoE kernel for DeepSeek V4.1 on AMD, rebalancing experts per-forward.

## 151. vllm — [ROCm] Enable Octave KV on RDNA4 with native HIP kernels (#67844)

- **Commit:** `dbec96b35c83b97e240b2b3e6932e58b47e569f6`
- **Author / Date:** big_yellow_duck (2026-11-29)
- **File:** `csrc/attention/octave_rdna4/kernels.h`
- **Backend:** `rocm`
- **Notes:** ROCm: enables Octave KV cache on RDNA4 using native HIP kernels, bringing the AMD attention/KV path to consumer/workstation Radeon silicon.

## 152. vllm — [ROCm][Perf] Extend ROCM_SEGMENTED_ATTN to D=512 for Gemma 4 (#62666)

- **Commit:** `88c83af2eee82185a12286737396ad58c296968e`
- **Author / Date:** big_yellow_duck (2026-11-28)
- **File:** `tests/kernels/attention/test_segmented_attention.py`
- **Backend:** `rocm`
- **Notes:** ROCm: extends the ROCM_SEGMENTED_ATTN kernel to head-dim 512 for Gemma 4, widening the AMD-native attention kernel's shape coverage.

## 153. vllm — [Bugfix][ROCm] Kimi-K3: don't bake the fused decode MLA path into PIECEWISE graphs (#66578)

- **Commit:** `e2c96445a5814fa44f1ba79cb299b3656c634481`
- **Author / Date:** Samu Tamminen (2026-11-19)
- **File:** `tests/models/kimi_k3/test_amd_mla_direct_return.py`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: Kimi-K3 no longer bakes the fused decode MLA path into PIECEWISE CUDA/HIP graphs, fixing wrong/failed graph replay on AMD.

## 154. vllm — [ROCm] Fuse output proj to MoE topk and sort for M3.1 decode (#67072)

- **Commit:** `9929e84fd5b4a480263ed852e3c87e6d9d06c432`
- **Author / Date:** Vinayak Gokhale (2026-11-16)
- **File:** `vllm/models/deepseek_v41/amd/mono/common/ops.py`
- **Backend:** `rocm`
- **Notes:** ROCm: fuses the output projection into MoE topk+sort for MiniMax M3.1 decode, reducing kernel launches on AMD.

## 155. vllm — [ROCm] Update ROCm to 10.1 and MORI to v1.2.4 and amd-smi fixes (#62536)

- **Commit:** `649a7d505d5417180507bea007bc969e231d2c09`
- **Author / Date:** rasmith (2026-11-27)
- **File:** `tools/vllm-rocm/therock_wheels.py`
- **Backend:** `rocm`
- **Notes:** ROCm: bumps the ROCm base to 10.1, MORI to v1.2.4, and fixes amd-smi usage — toolchain/transport upgrade for the AMD platform.

## 156. vllm — [ROCm] Skip RTLD_GLOBAL libtorch_cpu.so promotion when HSA_TOOLS_LIB is set (#64752)

- **Commit:** `e5515106efc2cbdd51c84a5428062c6b5db90566`
- **Author / Date:** Gurpreet Singh Dhami (2026-11-27)
- **File:** `tests/utils_/test_rocm_rtld_global_skip.py`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: skips the RTLD_GLOBAL promotion of libtorch_cpu.so when HSA_TOOLS_LIB is set, avoiding symbol clashes that break ROCr profiling tools.

## 157. vllm — [ROCm][Bugfix] Fix RDNA4 Octave build with a GCC host compiler (#70859)

- **Commit:** `63fa68bc70a245cadf07c8e72f6233ce589faea2`
- **Author / Date:** Micah Williamson (2026-11-30)
- **File:** `csrc/attention/octave_rdna4/kernels.h`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: fixes the RDNA4 Octave build when using a GCC host compiler (previously only clang/HIPCC worked).

## 158. vllm — [Feature][ROCm] Add MoRI-IO data transport for the EC CPU connector (#63674)

- **Commit:** `356cac99cec394690a4004c0d61bca81aedbd37d`
- **Author / Date:** nitsingh2 (2026-11-30)
- **File:** `vllm/distributed/ec_transfer/ec_connector/cpu/data/moriio.py`
- **Backend:** `rocm`
- **Notes:** ROCm: adds the MoRI-IO data transport for the EC CPU connector, an AMD GPU-initiated (WRITE-mode) transfer path for prefix cache on non-NVIDIA.

## 159. vllm — [Kernel][XPU] Tensor-descriptor Q loads in Triton MLA decode attention (#64881)

- **Commit:** `69d3af837daa895239a930562629251271636a3f`
- **Author / Date:** Artur Fierka (2026-11-25)
- **File:** `tests/kernels/attention/test_triton_decode_attention.py`
- **Backend:** `xpu`
- **Notes:** XPU: uses tensor-descriptor Q loads in the Triton MLA decode attention kernel, improving Intel-GPU memory access patterns for multi-head latent attention.

## 160. vllm — [XPU][LoRA] Support MXFP4 MoE LoRA via XpuFusedMoe hooks (#62631)

- **Commit:** `3b0c94e6355458142d481d4a68a56461b00bf1ce`
- **Author / Date:** Chaojun Zhang (2026-11-25)
- **File:** `vllm/model_executor/layers/fused_moe/experts/xpu_moe.py`
- **Backend:** `xpu`
- **Notes:** XPU: supports MXFP4 MoE LoRA through XpuFusedMoe hooks, bringing block-scaled FP4 MoE+LoRA to Intel GPUs.

## 161. vllm — [XPU] Flatten N-D input in XPU W8A16 FP8 linear kernel (#68308)

- **Commit:** `6d6875ed930241d78d86d576aee85a0d9069468d`
- **Author / Date:** zofia (2026-11-25)
- **File:** `vllm/_xpu_ops.py`
- **Backend:** `xpu`
- **Notes:** XPU: flattens N-D input in the XPU W8A16 FP8 linear kernel, fixing shape handling for the Intel FP8 linear path.

## 162. vllm — [XPU] Enable XPU graph mode for 6 recipes (#69605)

- **Commit:** `d51a5147112a31dfbed08cfa4b774c27c34ce90d`
- **Author / Date:** liuzhenwei (2026-11-25)
- **File:** `recipes/models/Qwen/Qwen3.5-4B.yaml`
- **Backend:** `xpu`
- **Notes:** XPU: enables XPU graph mode (HIP/SYCL-graph analog of CUDA graphs) for six model recipes, validating graph capture on Intel GPUs.

## 163. vllm — [XPU][LoRA] Use dense GEMM for single-adapter prefill batches (#66752)

- **Commit:** `ace48d894c74fd2580897abdba90359d7429ae0e`
- **Author / Date:** Guancheng Fu (2026-11-25)
- **File:** `tests/lora/test_punica_xpu_ops.py`
- **Backend:** `xpu`
- **Notes:** XPU: uses a dense GEMM for single-adapter LoRA prefill batches on Intel GPUs, avoiding the grouped path when it is slower.

## 164. vllm — [XPU][KV Offload] Allow async_init on XPU (#70522)

- **Commit:** `765e83ab406f47b0565c4f0bb6f4192dda4cb4d0`
- **Author / Date:** Chaojun Zhang (2026-11-30)
- **File:** `vllm/v1/kv_offload/cpu/spec.py`
- **Backend:** `xpu`
- **Notes:** XPU: allows async_init for KV offload on Intel GPUs, overlapping host<->device KV transfers with compute on XPU.

## 165. vllm — [Refactor][TPU] Remove torch_xla path and use tpu-inference (#30808)

- **Commit:** `e7596371a403903218ded3a9f446981fde5737f5`
- **Author / Date:** weiyu (2026-01-07)
- **File:** `vllm/platforms/tpu.py`
- **Backend:** `tpu`
- **Notes:** TPU: removes the in-tree torch_xla execution path and switches to the tpu-inference package, re-homing TPU kernels outside vLLM.

## 166. vllm — [TPU] add tpu_inference (#27277)

- **Commit:** `ba1fcd84a7f1dc907c17bf4ba4fab6762a9f33a1`
- **Author / Date:** Johnny Yang (2025-11-26)
- **File:** `vllm/platforms/tpu.py`
- **Backend:** `tpu`
- **Notes:** TPU: adds the tpu_inference platform/backend entry point, the initial Google TPU support in vLLM.

## 167. vllm — [TPU][Core] Enable Pipeline Parallelism on TPU backend (#28506)

- **Commit:** `484e22bc1880bcf87c51164ba2ae4e25b7a432e9`
- **Author / Date:** Chenyaaang (2026-01-16)
- **File:** `vllm/v1/executor/multiproc_executor.py`
- **Backend:** `tpu`
- **Notes:** TPU: enables pipeline parallelism on the TPU backend.

## 168. vllm — [Perf][BatchInvariant] Use breakable CUDA graphs for MXFP4 models (#68467)

- **Commit:** `56a7bf43c4adbd9d893ed7a311620f09f09539ca`
- **Author / Date:** Isaac M. Thompson (2026-11-30)
- **File:** `tests/test_config.py`
- **Backend:** `cuda`
- **Notes:** Perf: uses breakable CUDA graphs for MXFP4 models so graph replay survives ops that cannot be captured (e.g. host-syncing quantization paths).

## 169. vllm — [Refactor] Move CUDA graph sizing policy into Platform (#68552)

- **Commit:** `cf2e8d036a5dd28a3bde0d831a9794a0b1e036dd`
- **Author / Date:** Bo Pang (2026-11-18)
- **File:** `vllm/platforms/cuda.py`
- **Backend:** `cuda`
- **Notes:** Refactor: moves the CUDA-graph sizing policy into the Platform abstraction so each backend (CUDA/ROCm/XPU/TPU) can choose its own graph sizes.

## 170. vllm — [Deprecation] Deprecate `cudagraph_copy_inputs` and remove the compiler-managed input copy (#69675)

- **Commit:** `955da92c65cf749b176f4866502c18dd5183c151`
- **Author / Date:** Harry Mellor (2026-11-26)
- **File:** `tests/compile/fullgraph/test_simple.py`
- **Backend:** `cuda`
- **Notes:** Deprecation: removes cudagraph_copy_inputs and the compiler-managed input copy, cutting a redundant device copy per graph replay.

## 171. vllm — [Perf][Multimodal] Encoder CUDA graphs for the Qwen3-Omni / Qwen3-ASR audio tower (#68831)

- **Commit:** `f8b29fab414884206460fe63b983ca34fc6e3e9b`
- **Author / Date:** Deepanker Kumeria (2026-11-20)
- **File:** `tests/v1/cudagraph/test_encoder_cudagraph.py`
- **Backend:** `cuda`
- **Notes:** Perf: adds encoder CUDA graphs for the Qwen3-Omni / Qwen3-ASR audio tower, capturing the vision/audio encoder as a replayable graph.

## 172. vllm — [Bugfix] Fix oversized piecewise CUDA graphs for Gemma3n cross-decoder (#68944)

- **Commit:** `6cbea92cb2f17d49e0a35e52313413a0f45dbd46`
- **Author / Date:** searlion (2026-11-24)
- **File:** `vllm/model_executor/models/gemma3n.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes oversized piecewise CUDA graphs for Gemma3n cross-decoder, preventing capture of more nodes than the graph budget allows.

## 173. vllm — [KV Offload] GDS kv offloading support (#66805)

- **Commit:** `5446e33049e9457a1d86808b4fb69b494654e6d0`
- **Author / Date:** Effi Ofer (2026-11-26)
- **File:** `vllm/v1/kv_offload/factory.py`
- **Backend:** `cuda`
- **Notes:** KV offload: adds GDS (GPU Direct Storage) offloading so KV pages move between NVMe and device memory, bypassing the host bounce buffer.

## 174. vllm — [Fast Start] Support DP-shared pinned Qwen4Exp PLE tables in preload daemon (#70786)

- **Commit:** `b11d81e1eb9dfbba23b3a0a8a5e4473b5e4e6677`
- **Author / Date:** Isotr0py (2026-12-01)
- **File:** `vllm/models/qwen4_exp/common/ple.py`
- **Backend:** `cuda`
- **Notes:** Fast start: supports data-parallel-shared pinned host tables for Qwen4Exp PLE in the preload daemon, reusing one pinned (cudaHostAlloc) buffer across DP workers.

## 175. vllm — [KV Offload] Share replicated MLA KV per host (#69677)

- **Commit:** `d6194665679ba4d8e3062cb1b409e8f1136aa22a`
- **Author / Date:** Itay Etelis (2026-11-25)
- **File:** `tests/v1/kv_connector/unit/offloading_connector/test_config.py`
- **Backend:** `cuda`
- **Notes:** KV offload: shares replicated MLA KV per host, deduplicating host-side (pinned) KV pages for replicated MLA caches.

## 176. vllm — [Core][TPU] Support TPU Data Parallalism (#27365)

- **Commit:** `af6e19f50f1d5d0c3801948c3ab17b2af231c259`
- **Author / Date:** wenxindongwork (2025-11-01)
- **File:** `vllm/entrypoints/llm.py`
- **Backend:** `tpu`
- **Notes:** TPU: supports TPU data parallelism in the core engine.

## 177. sglang — [Feat] [AMD] inkling2: Support deterministic inference on MI35x (#54044)

- **Commit:** `be59d5659e8fbdea5bca75b4235db90dd409cf30`
- **Author / Date:** Kevin Mi (2026-12-01)
- **File:** `python/sglang/kernels/ops/attention/extend_attention.py`
- **Backend:** `rocm`
- **Notes:** AMD: adds deterministic inference support on MI35x (gfx950), keeping batch-invariant numerics on AMD accelerators.

## 178. sglang — [Feat] [AMD] diffusion: Use aiter's TDM GEMM for BF16/FP16 linears on gfx1250 (#51155)

- **Commit:** `c20a2390843ae2632a47a350fb33311de7229e9a`
- **Author / Date:** jacky.cheng (2026-12-01)
- **File:** `python/sglang/multimodal_gen/runtime/layers/linear.py`
- **Backend:** `rocm`
- **Notes:** AMD: uses AITER's TDM (tensor data mover) GEMM for BF16/FP16 linears on gfx1250, an AMD-native GEMM path.

## 179. sglang — [Fix] [AMD] attention: Default deterministic inference to Triton on HIP (#48083)

- **Commit:** `6ab2301a23a1b49749629d3489b208cfbd1c423b`
- **Author / Date:** Xinyu Jiang (2026-11-30)
- **File:** `python/sglang/srt/arg_groups/overrides.py`
- **Backend:** `rocm`
- **Notes:** AMD: attention defaults deterministic inference to the Triton path on HIP, avoiding non-deterministic AMD kernels.

## 180. sglang — [Fix] [AMD] deterministic: Run block-FP8 linears through Triton on ROCm (#47412)

- **Commit:** `c2e95cec0db0f9ee067357f30341c2df62f745ca`
- **Author / Date:** Aarne Talman (2026-12-01)
- **File:** `python/sglang/srt/layers/quantization/compressed_tensors/schemes/compressed_tensors_w8a8_fp8.py`
- **Backend:** `rocm`
- **Notes:** AMD: runs block-FP8 linear layers through Triton on ROCm instead of the CUDA-only CUTLASS path.

## 181. sglang — [Fix] [AMD] diffusion: Enable MiniMax-H3 on MI355X by skipping the AITER tail-split attention path for non-power-of-two head dims (#53520)

- **Commit:** `8173848ed45893a1a65d6aab5e2ff6bbfb2fbc4c`
- **Author / Date:** jacky.cheng (2026-12-01)
- **File:** `python/sglang/multimodal_gen/runtime/layers/attention/backends/aiter.py`
- **Backend:** `rocm`
- **Notes:** AMD bugfix: enables MiniMax-H3 on MI355X by skipping the AITER tail-split attention path for non-power-of-two head dims.

## 182. sglang — [Fix] [AMD] inkling2: Read the full sliding window in ROCm decode (#54027)

- **Commit:** `bc9968e1bd53f7b8538bd3185770a3cb32af7a33`
- **Author / Date:** Kevin Mi (2026-11-30)
- **File:** `python/sglang/srt/layers/attention/triton_backend_hip.py`
- **Backend:** `rocm`
- **Notes:** AMD bugfix: Inkling-2 reads the full sliding window during ROCm decode, fixing incorrect attention windows on HIP.

## 183. sglang — [Perf] [AMD] spec: Sort-free top-p and many-row softmax for HIP verify (#46808)

- **Commit:** `ee36913c18c8c1ec5c2e57858cce38de82896c14`
- **Author / Date:** Jacob0226 (2026-11-29)
- **File:** `python/sglang/kernels/ops/sampling/renorm_triton.py`
- **Backend:** `rocm`
- **Notes:** AMD perf: adds sort-free top-p and many-row softmax kernels for HIP speculative-decode verification.

## 184. sglang — [Perf] [AMD] Qwen3.5/Qwen3.8: Opt-in AITER FlyDSL causal conv1d prefill (#41879)

- **Commit:** `64085326d5777d5471b9f3740404b752ad09a7b8`
- **Author / Date:** Nikolai (2026-11-30)
- **File:** `python/sglang/kernels/ops/mamba/__init__.py`
- **Backend:** `rocm`
- **Notes:** AMD perf: opts into the AITER FlyDSL causal conv1d prefill kernel for Qwen3.5/3.8 on AMD.

## 185. sglang — [Fix] [AMD] monokernels: Skip the target's capture check on a draft model's graph captures (#53137)

- **Commit:** `91ba4d8d10d255c2982f8fc8ad1df33daf583b48`
- **Author / Date:** ChangLiu0709 (2026-11-30)
- **File:** `python/sglang/srt/kernel_plugins/amd/binding.py`
- **Backend:** `rocm`
- **Notes:** AMD bugfix: monokernels skip the target's graph-capture check when a draft model captures graphs, fixing HIP CUDA-graph capture failures in speculative decoding.

## 186. sglang — [Chore] [AMD] docker: Build Triton 3.9 and uTLX for gfx1250-rocm1010 (#54151)

- **Commit:** `778434af9e3aed9216573cc9b03802cd1f0ca3d9`
- **Author / Date:** YC Yen-Ching Tseng (2026-12-01)
- **File:** `docker/rocm.Dockerfile`
- **Backend:** `rocm`
- **Notes:** AMD infra: builds Triton 3.9 and uTLX for gfx1250 / ROCm 10.10 in the AMD docker image.

## 187. sglang — [Feat] [MUSA] fa3: Add the full backend implementation (#46834)

- **Commit:** `724e23c951cf0f2280c8e0df48baee8f8c9c0212`
- **Author / Date:** ori (2026-12-01)
- **File:** `python/sglang/srt/hardware_backend/musa/attention/flashattention_backend.py`
- **Backend:** `musa`
- **Notes:** MUSA (Moore Threads): adds the full FlashAttention-3 backend implementation for MUSA GPUs, a non-CUDA vendor attention backend.

## 188. sglang — [Fix] [MUSA] fa3: Match the parent forward signatures and read disable_chunked_prefix_cache via get_schedule (#54315)

- **Commit:** `a863ea5e206949642ea42a61e12d79a963d40dbb`
- **Author / Date:** Shangming Cai (2026-11-30)
- **File:** `python/sglang/srt/hardware_backend/musa/attention/flashattention_backend.py`
- **Backend:** `musa`
- **Notes:** MUSA bugfix: aligns the MUSA FA3 forward signatures with the parent backend and reads disable_chunked_prefix_cache via get_schedule.

## 189. sglang — [Feat] [MUSA] breakable: Support portable capture status (#47034)

- **Commit:** `0580e941eff5b491a91fe878a82921ac9371941e`
- **Author / Date:** Ying_Zhou (2026-10-30)
- **File:** `python/sglang/srt/model_executor/runner_backend_utils/breakable_cuda_graph/breakable_cuda_graph.py`
- **Backend:** `musa`
- **Notes:** MUSA: breakable CUDA-graph capture reports portable capture status so graph capture/replay works on Moore Threads GPUs.

## 190. sglang — [Bugfix] Preserve available host memory for integrated MUSA devices (#43398)

- **Commit:** `cd8ed1bb551f1e649db1291645423c7eda37c2b7`
- **Author / Date:** adenzhou1350 (2026-10-12)
- **File:** `python/sglang/srt/utils/common.py`
- **Backend:** `musa`
- **Notes:** Bugfix: preserves available host memory on integrated MUSA devices, where device and host memory are shared (iGPU/unified-memory accounting fix).

## 191. sglang — [Feat] [NPU] dsa: Support RoPE0 C8 KV cache for GLM-5.3 Flash (#52774)

- **Commit:** `51b06ff44fea87f80bc292928d597c4738df79fc`
- **Author / Date:** Peng Xingchen (2026-11-30)
- **File:** `python/sglang/srt/arg_groups/kv_cache_hook.py`
- **Backend:** `npu`
- **Notes:** NPU (Ascend): supports RoPE0 C8 KV cache for GLM-5.3 Flash, adding a Huawei Ascend KV-cache layout.

## 192. sglang — [Fix] [NPU] kimi-k3: Fix graph capture with shared-expert overlap (#53214)

- **Commit:** `043438926d1bdd6acf072b4cad8098c7a93900be`
- **Author / Date:** hanwlax (2026-11-27)
- **File:** `python/sglang/srt/models/kimi_k3.py`
- **Backend:** `npu`
- **Notes:** NPU bugfix: Kimi-K3 graph capture works with shared-expert overlap on Ascend, fixing an NPU capture failure.

## 193. sglang — [Fix] [XPU] graph: make sgl-kernel scratchpads graph-safe with shared workspace and dual compatibility (#50900)

- **Commit:** `9f944e00e4fc2f8e3c737041cb07cc32b8db5114`
- **Author / Date:** Cao E (2026-11-30)
- **File:** `python/sglang/srt/hardware_backend/xpu/graph_runner/xpu_full_graph_backend.py`
- **Backend:** `xpu`
- **Notes:** XPU bugfix: makes sgl-kernel scratchpads graph-safe with a shared workspace and dual compatibility, fixing Intel GPU CUDA/SYCL-graph capture.

## 194. sglang — [Fix] [XPU] compressed-tensors: Support W8A8 int8 on XPU and quantize Whisper MLP linears. (#48353)

- **Commit:** `923a8b5d1b373f6ad3fcc4278d8d25af08f00d24`
- **Author / Date:** Rohit Kumar Singh (2026-11-20)
- **File:** `python/sglang/kernels/ops/gemm/__init__.py`
- **Backend:** `xpu`
- **Notes:** XPU: supports W8A8 INT8 compressed-tensors on Intel GPUs and quantizes Whisper MLP linears.

## 195. sglang — [Feat] [Intel] lora: Add intel_xpu LoRA backend (#44769)

- **Commit:** `457cfa33e88efd2e0094cd9587379847e543886a`
- **Author / Date:** srujan-thomdapu (2026-11-18)
- **File:** `python/sglang/srt/arg_groups/choices.py`
- **Backend:** `xpu`
- **Notes:** Intel: adds an intel_xpu LoRA backend so adapter merging runs on Intel GPUs.

## 196. sglang — [Perf] [Intel] cpu-kernels: Add L2 dequant cache for INT4 GEMM/MoE, optimize MoE block align, and split MXFP4 kernels (#53508)

- **Commit:** `36dfb751a17e4128c6aa597572104506a6a8d1ee`
- **Author / Date:** Ma Mingfei (2026-11-30)
- **File:** `test/registered/cpu/test_moe.py`
- **Backend:** `cpu`
- **Notes:** Intel CPU: adds an L2 dequant cache for INT4 GEMM/MoE, optimizes MoE block alignment, and splits MXFP4 kernels for Xeon CPU inference.

## 197. sglang — [Perf] [Intel] dp: Routes all_gather_into_tensor and reduce_scatter_tensor to shm kernels (#41521)

- **Commit:** `435ee288edbda6d4522ff2bae2fe33f82a3fd1ea`
- **Author / Date:** Chunyuan WU (2026-11-17)
- **File:** `python/sglang/kernels/aot/csrc/cpu/interface.cpp`
- **Backend:** `cpu`
- **Notes:** Intel CPU: routes all_gather_into_tensor and reduce_scatter_tensor to shared-memory kernels for data-parallel CPU inference.

## 198. sglang — [Perf] diffusion: Replay multi-event Hy-Nomas video generation with Breakable CUDA Graph (#53939)

- **Commit:** `21ef22b439ad573d7c0ead8cd38dc6b8bfdcb179`
- **Author / Date:** Xiaoyu Zhang (2026-11-30)
- **File:** `python/sglang/multimodal_gen/runtime/models/dits/nomas_graph.py`
- **Backend:** `cuda`
- **Notes:** Perf: replays multi-event Hy-Nomas video generation with Breakable CUDA Graph, capturing denoising loops as replayable graphs.

## 199. sglang — [Perf] beam-search: Replay all-beam decode batches as CUDA graphs (#53659)

- **Commit:** `c9baed35b175c59baed6602e26431fa4dc3205c0`
- **Author / Date:** Liangsheng Yin (2026-11-27)
- **File:** `python/sglang/srt/beam_search/beam_decode_cuda_graph_runner.py`
- **Backend:** `cuda`
- **Notes:** Perf: replays all-beam decode batches as CUDA graphs in beam search, removing per-step launch overhead.

## 200. sglang — [Feat] [NVIDIA] cuda-graph: Prefill CUDA graphs for FlashInfer CuTe DSL MoE and MegaMoE (#50684)

- **Commit:** `0f3159a683fec1bd496043c84cfbf33e3b9f2858`
- **Author / Date:** Ziang Li (2026-11-20)
- **File:** `python/sglang/srt/arg_groups/cuda_graph_hook.py`
- **Backend:** `cuda`
- **Notes:** Feature: prefill CUDA graphs for FlashInfer CuTe-DSL MoE and MegaMoE, extending graph capture to prefill-sized batches.

## 201. sglang — [Fix] qsa: Keep the sparse-attention scratch that CUDA graphs were captured with alive after a larger eager batch (#53163)

- **Commit:** `b7df0693ff5c749d282b76d3a083f4d5036b0f66`
- **Author / Date:** YAMY (2026-11-28)
- **File:** `python/sglang/srt/layers/attention/qwen_sparse_attn_backend.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: keeps the sparse-attention scratch buffers that CUDA graphs were captured with alive after a larger eager batch, preventing graph replay on freed memory.

## 202. sglang — [Feat] [NVIDIA] hicache: Default to buffer_only staging on GPUs that share host memory (#51958)

- **Commit:** `9998c0155238a3c24a95b1083212be4c61d32853`
- **Author / Date:** Serge Panev (2026-11-29)
- **File:** `python/sglang/srt/arg_groups/fields/memory.py`
- **Backend:** `cuda`
- **Notes:** HiCache: defaults to buffer_only staging on GPUs that share host memory (integrated/UMA devices), avoiding double allocation of the host KV staging area.

## 203. sglang — [Perf] cp: Upload zigzag CP metadata with one pinned non-blocking copy (#47576)

- **Commit:** `2d03ffcdf29584165f98781d0aececa6526f3835`
- **Author / Date:** garry569 (2026-11-25)
- **File:** `python/sglang/srt/layers/cp/utils.py`
- **Backend:** `cuda`
- **Notes:** Perf: uploads zigzag context-parallel metadata with a single pinned non-blocking host->device copy instead of per-field transfers.

## 204. jax — [ROCm] Skip the GPU topology fingerprint check in ROCm CI tests

- **Commit:** `3b95c4152cf78509a9fbd0fdc64019cd4e112afb`
- **Author / Date:** AratiGanesh (2026-11-30)
- **File:** `ci/utilities/rocm_test_env.sh`
- **Backend:** `rocm`
- **Notes:** ROCm: skips the GPU topology fingerprint check in ROCm CI tests, since AMD multi-GPU topologies differ from the NVLink topology the test assumes.

## 205. jax — [ROCm] Switch the pinned ROCm CI legs from 10.1 to 10.2

- **Commit:** `6981256ddf312def0b403210c1895592139068a2`
- **Author / Date:** magaonka-amd (2026-11-23)
- **File:** `ci/run_bazel_test_rocm_rbe.sh`
- **Backend:** `rocm`
- **Notes:** ROCm: switches the pinned ROCm CI legs from 10.1 to 10.2, keeping the AMD XLA plugin validated on the current ROCm release.

## 206. jax — Use static libc++ and C++20 for hermetic ROCm builds

- **Commit:** `a07610730c0a6809bb9ffbe17647e40fa88cdbee`
- **Author / Date:** Pakize Sanal (2026-11-16)
- **File:** `build/rocm/rocm.bazelrc`
- **Backend:** `rocm`
- **Notes:** ROCm: uses static libc++ and C++20 for hermetic ROCm builds, fixing ABI mismatches in the AMD XLA build.

## 207. jax — [ROCm] Trim wheel RUNPATH: drop per-family, tarball, cross-Python and other-depth entries

- **Commit:** `175f26d102c20ea3e4a98fd7cee4022628aaf530`
- **Author / Date:** Gulsum Gudukbay Akbulut (2026-10-16)
- **File:** `jaxlib/rocm/rocm_rpath.bzl`
- **Backend:** `rocm`
- **Notes:** ROCm: trims the wheel RUNPATH (drops per-family, tarball, cross-Python and other-depth entries), fixing library resolution for ROCm jaxlib wheels.

## 208. jax — [ROCm] Fix tests that assume exactly 8 devices

- **Commit:** `d6401f6e7b6605fec25d401fe7ae95b638c23240`
- **Author / Date:** magaonka-amd (2026-11-11)
- **File:** `tests/aot_test.py`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: fixes tests that assume exactly 8 devices, so AMD CI (different device counts) passes.

## 209. jax — [ROCm] Build with the pinned ROCm, not rules_ml_toolchain's test-only one

- **Commit:** `fdbebb4ef1a65f441ee88e599d87ee710e02ee4f`
- **Author / Date:** Gulsum Gudukbay Akbulut (2026-09-22)
- **File:** `MODULE.bazel`
- **Backend:** `rocm`
- **Notes:** ROCm: builds against the pinned ROCm toolchain rather than rules_ml_toolchain's test-only one.

## 210. jax — [OneAPI] Enable Thunky integration

- **Commit:** `5dfc6388b29f0285fc16f9f62c45e35c12b1b11b`
- **Author / Date:** kranipa (2026-10-26)
- **File:** `jaxlib/thunky/custom_call.cc`
- **Backend:** `oneapi`
- **Notes:** OneAPI: enables Thunky (Intel runtime thunk) integration for the XLA:CPU/XPU oneAPI path from Intel-tensorflow.

## 211. jax — [XLA:CPU] Add vectorized exp2 intrinsics for f32 and f64 on CPU.

- **Commit:** `ba9ab6e696713b2c3571c519fbda8eb8fbcc422e`
- **Author / Date:** Peter Hawkins (2026-11-24)
- **File:** `tests/numerics/exp_test.py`
- **Backend:** `cpu`
- **Notes:** XLA:CPU: adds vectorized exp2 intrinsics for f32/f64, an SIMD (AVX/NEON) math-kernel optimization on CPU.

## 212. jax — Add `jax_cpu_flush_subnormals` flag to allow disabling FTZ on CPU.

- **Commit:** `862bd94d62aa464dfbb2c952b29f416648f4793d`
- **Author / Date:** Peter Hawkins (2026-11-24)
- **File:** `jax/_src/compiler.py`
- **Backend:** `cpu`
- **Notes:** Adds a jax_cpu_flush_subnormals flag to allow disabling flush-to-zero on CPU, exposing CPU SIMD rounding behavior to users.

## 213. jax — Add JAX regression test for CPU YNNPACK constant-LHS dot-reduce bug.

- **Commit:** `809352cf7d23dcdbe4709fd34d5a681979a1106c`
- **Author / Date:** Jake VanderPlas (2026-11-17)
- **File:** `jaxlib/xla_client.py`
- **Backend:** `cpu`
- **Notes:** Adds a regression test for a CPU YNNPACK constant-LHS dot-reduce bug, guarding the Arm/x86 CPU matmul kernel.

## 214. jax — Add JAX regression tests for CPU YNNPACK broadcast dot-reduce bugs.

- **Commit:** `75ce26614ff821b14e4343e813e9a0108209484f`
- **Author / Date:** Jake VanderPlas (2026-11-13)
- **File:** `tests/lax_numpy_einsum_test.py`
- **Backend:** `cpu`
- **Notes:** Adds regression tests for CPU YNNPACK broadcast dot-reduce bugs (YNNPACK is JAX's CPU matmul backend).

## 215. jax — Strip device assignment in CPU cache keys

- **Commit:** `12b92072f01857ce43ca45d944850ff918703e57`
- **Author / Date:** Henning Becker (2026-11-23)
- **File:** `jax/_src/cache_key.py`
- **Backend:** `cpu`
- **Notes:** Strips device assignment from CPU compilation cache keys so identical CPU programs reuse compiled kernels.

## 216. jax — Add `is_async` option to `compute_on` for async SparseCore offload.

- **Commit:** `927660ad114e284093ed8ad40d32bb70271e9a1b`
- **Author / Date:** Yanghui Ou (2026-11-20)
- **File:** `jax/_src/compute_on.py`
- **Backend:** `tpu`
- **Notes:** TPU: adds an is_async option to compute_on for asynchronous SparseCore offload, letting the HBM/AX path overlap with SparseCore work.

## 217. jax — [Pallas:SC] Add tests for unaligned offset vector lengths in indirect DMAs

- **Commit:** `f3766d9d696b11ceb2241e27b3be6940f7c0df2e`
- **Author / Date:** jax authors (2026-11-25)
- **File:** `tests/pallas/tpu_sparsecore_pallas_test.py`
- **Backend:** `tpu`
- **Notes:** Pallas SparseCore: adds tests for unaligned offset vector lengths in indirect DMAs on TPU v7.

## 218. jax — [Pallas TPU] Fix lowering of pl.kernel capturing a pinned ref

- **Commit:** `15539b66f4dfab6a2e14e2b4c5ceb38c467bd07f`
- **Author / Date:** guptaishaan (2026-10-21)
- **File:** `jax/_src/pallas/mosaic/pallas_call_registration.py`
- **Backend:** `tpu`
- **Notes:** Pallas TPU bugfix: fixes lowering of a pl.kernel that captures a pinned ref, correcting host/pointer pinning in TPU kernels.

## 219. jax — Skip PinnedBufferTest.test_basic_vmem on TPU < v5

- **Commit:** `b5f1ed33beca4f8f54334d5af9de651f9073e72c`
- **Author / Date:** jax authors (2026-10-27)
- **File:** `tests/pallas/tpu_pallas_state_test.py`
- **Backend:** `tpu`
- **Notes:** Skips PinnedBufferTest.test_basic_vmem on TPU < v5 because pinned host buffers / VMM are unsupported on older TPUs.

## 220. jax — [pallas:triton] Use 64-bit offsets for arrays larger than 2 GiB.

- **Commit:** `ad098423b80ec0406993770f2569ea0f59b9cfb2`
- **Author / Date:** jax authors (2026-11-30)
- **File:** `jax/_src/pallas/triton/lowering.py`
- **Backend:** `triton`
- **Notes:** Pallas Triton: uses 64-bit offsets for arrays larger than 2 GiB, fixing indexing overflow in Triton-generated GPU kernels.

## 221. jax — [Mosaic:GPU] Use explicit CUDA graph node creation API with collective mosaic kernels.

- **Commit:** `3d6f5f57656e7bd8867b6c05f8674ecccb8041b3`
- **Author / Date:** Levon Ter-Grigoryan (2026-10-12)
- **File:** `jaxlib/mosaic/gpu/custom_call.cc`
- **Backend:** `cuda`
- **Notes:** Mosaic GPU: uses the explicit CUDA graph node creation API for collective Mosaic kernels instead of capture, giving deterministic graph construction for multi-GPU kernels.

## 222. jax — Support constructing host memory_space Refs outside jit.

- **Commit:** `cd454bd4d92de993c183c842f149cc1230a1c171`
- **Author / Date:** Sharad Vikram (2026-10-11)
- **File:** `jax/_src/core.py`
- **Backend:** `cuda`
- **Notes:** Supports constructing host memory_space Refs outside jit, enabling pinned/host-memory buffers in Pallas kernels for host-device staging.

## 223. jax — Support JAX AUTO layout for host memory space in XLA.

- **Commit:** `171383a172f511b9edbee503398abfb85520b18d`
- **Author / Date:** jax authors (2026-09-16)
- **File:** `tests/layout_test.py`
- **Backend:** `cuda`
- **Notes:** Supports the JAX AUTO layout for host memory space in XLA, so host-side (unified/pinned) buffers can be sharded automatically.

## 224. jax — Use pinned_host D2H transfers in array_serialization only on GPU.

- **Commit:** `f0d9ce7624b77c9a0d2928534b57a37cc69f7c88`
- **Author / Date:** Robert Dyro (2026-09-30)
- **File:** `jax/experimental/array_serialization/tensorstore_impl.py`
- **Backend:** `cuda`
- **Notes:** Uses pinned_host device-to-host transfers in array serialization only on GPU, avoiding unnecessary host-memory pinning on TPU.

## 225. jax — [pallas:mosaic_gpu] Fix `AbstractTMEMRef` equality, hashing, and `update`

- **Commit:** `c5de35491e2a9a12c630200f5043a143c0bd48cd`
- **Author / Date:** Sergei Lebedev (2026-11-26)
- **File:** `jax/_src/pallas/mosaic_gpu/core.py`
- **Backend:** `cuda`
- **Notes:** Mosaic GPU bugfix: fixes AbstractTMEMRef equality/hashing/update, correcting tensor-memory (TMEM) handling in Blackwell kernels.

## 226. deepspeed — Add KLXPU (KUNLUNXIN XPU) accelerator (#8799)

- **Commit:** `91694726fef08b260ad72626f3ae5b8f72c81e30`
- **Author / Date:** Hangsong Gu (2026-10-19)
- **File:** `op_builder/klxpu/utils.py`
- **Backend:** `xpu`
- **Notes:** Adds the KLXPU (Kunlunxin XPU) accelerator backend, a new non-CUDA/NPU device family for DeepSpeed.

## 227. deepspeed — klxpu: enable cuda graph capture (#9042)

- **Commit:** `de6fcf18ba1d3395dbcf0c6d48060da263b82da8`
- **Author / Date:** Hangsong Gu (2026-11-12)
- **File:** `accelerator/klxpu_accelerator.py`
- **Backend:** `xpu`
- **Notes:** KLXPU: enables graph capture on the Kunlunxin XPU, porting the CUDA-graph style capture/replay path to that device.

## 228. deepspeed — XPU: register pinned host memory via Level Zero ext_memmap (#8887)

- **Commit:** `36b2ab3b2abe60658a1f9f0ee93641c4f90b4959`
- **Author / Date:** Ma, Guokai (2026-11-04)
- **File:** `accelerator/xpu_accelerator.py`
- **Backend:** `xpu`
- **Notes:** XPU: registers pinned host memory through the Level Zero ext_memmap extension, mapping pinned host buffers into device address space (SYCL/L0 analog of cudaHostRegister + cudaMemMap).

## 229. deepspeed — [Hybrid Engine] Enable XPU graph capture behind the explicit opt-in (#9007)

- **Commit:** `92661b29ff1e08e3b24a33053532d4b36526f9ed`
- **Author / Date:** Ma, Guokai (2026-11-15)
- **File:** `accelerator/xpu_accelerator.py`
- **Backend:** `xpu`
- **Notes:** Hybrid Engine: enables XPU graph capture behind an explicit opt-in flag so Intel GPU replay is selectable.

## 230. deepspeed — XPU use stock pytorch instead of Intel Extension for PyTorch (#7877)

- **Commit:** `d8e15da43f9745712d9e935b9266243e29da9f80`
- **Author / Date:** Ma, Guokai (2026-03-02)
- **File:** `op_builder/xpu/builder.py`
- **Backend:** `ipex`
- **Notes:** XPU: switches the Intel path to stock PyTorch instead of the Intel Extension for PyTorch (IPEX), removing the IPEX dependency now that upstream covers the ops.

## 231. deepspeed — Use C++20 for XPU op builders on torch 2.12+ (#8803)

- **Commit:** `dcd8595c234155a4c70ca9f3cd8c9cbef462cc3c`
- **Author / Date:** iLeGend (2026-10-13)
- **File:** `op_builder/xpu/async_io.py`
- **Backend:** `xpu`
- **Notes:** Uses C++20 for XPU op builders on torch 2.12+, keeping the SYCL/XPU extension builds compatible.

## 232. deepspeed — Implement graph operations for NPU accelerator (#8605)

- **Commit:** `478228b649fea185f1d6247baaef8ea28add3f3e`
- **Author / Date:** Venus-Tzz (2026-09-22)
- **File:** `accelerator/npu_accelerator.py`
- **Backend:** `npu`
- **Notes:** NPU: implements graph operations for the Ascend accelerator, providing graph capture/replay on Huawei NPU.

## 233. deepspeed — Register native pinned host memory with the CANN runtime for NPU (#8532)

- **Commit:** `0ca14e83161c6c8bd877404c722d559d452ec889`
- **Author / Date:** Venus-Tzz (2026-09-18)
- **File:** `accelerator/abstract_accelerator.py`
- **Backend:** `npu`
- **Notes:** NPU: registers native pinned host memory with the CANN runtime, so DeepSpeed's pinned offload buffers are host-pinned for Ascend (analog of cudaHostAlloc).

## 234. deepspeed —  Implement FusedLion, FusedLamb, and Quantizer ops for NPU accelerator (#8627)

- **Commit:** `2b14a066b8550bb21ba52f7d5c926dd8c5ae1d89`
- **Author / Date:** Venus-Tzz (2026-09-28)
- **File:** `op_builder/npu/__init__.py`
- **Backend:** `npu`
- **Notes:** NPU: implements FusedLion, FusedLamb and Quantizer ops for the Ascend accelerator.

## 235. deepspeed — [fix] NPU: RoPE correctness, inverse-frequency caching, and KV cache preallocation in the inference op (#8776)

- **Commit:** `a7c01f574e0af1206b384f6336716005d64bfa34`
- **Author / Date:** Venus-Tzz (2026-10-16)
- **File:** `op_builder/npu/inference.py`
- **Backend:** `npu`
- **Notes:** NPU bugfix: corrects RoPE, adds inverse-frequency caching and KV-cache preallocation in the Ascend inference op.

## 236. deepspeed — [NPU] Fix the fused LAMB step and inference int4/int8 dequantization on Ascend (#9043)

- **Commit:** `f7a7177751cf6bdd54779fd9fe4390489258a563`
- **Author / Date:** Venus-Tzz (2026-11-10)
- **File:** `op_builder/npu/fused_lamb.py`
- **Backend:** `npu`
- **Notes:** NPU bugfix: fixes the fused LAMB step and int4/int8 inference dequantization on Ascend.

## 237. deepspeed — [BUG] Replace deprecated `npu_apply_adam(_w)` with `torch._fused_adam(w)_` on NPU (#8640)

- **Commit:** `c456c0593dedc518fd2d31bd97efb4a7f2d6a2ec`
- **Author / Date:** Yinlei Sun (2026-10-09)
- **File:** `op_builder/npu/fused_adam.py`
- **Backend:** `npu`
- **Notes:** Bugfix: replaces the deprecated npu_apply_adam(_w) with torch._fused_adam(w)_ on NPU, tracking the Ascend torch_npu API change.

## 238. deepspeed — Fix async_io ops building error on Huawei Ascend NPU (#7894)

- **Commit:** `f88d0f8d4d10d7da913cfb601a0d83323a4fc25e`
- **Author / Date:** Huang Yifan (2026-03-12)
- **File:** `csrc/aio/py_lib/deepspeed_cpu_op.cpp`
- **Backend:** `npu`
- **Notes:** Bugfix: fixes async_io ops build failure on Huawei Ascend NPU.

## 239. deepspeed — Enable DeepSpeed support on Apple Silicon (MPS) with ZeRO Stage 1-3 (#8293)

- **Commit:** `64fcec6ba78b372716e9123c24112c149ad6f5a9`
- **Author / Date:** Zhipeng Wang (2026-08-23)
- **File:** `accelerator/abstract_accelerator.py`
- **Backend:** `metal`
- **Notes:** Enables DeepSpeed on Apple Silicon (MPS) with ZeRO stages 1-3, an Apple-GPU/Metal training path.

## 240. deepspeed — Avoid redundant copies in MPS P2P staging (#8314)

- **Commit:** `eba5d2739384bca8dd6343426df78c72f09a555d`
- **Author / Date:** Fu Xiaonan (2026-08-25)
- **File:** `deepspeed/comm/torch.py`
- **Backend:** `metal`
- **Notes:** MPS: avoids redundant copies in P2P staging on Apple Silicon.

## 241. deepspeed — Route isend/irecv to nonblocking backend methods and stage them as async on MPS (#8303)

- **Commit:** `9311fd559acc7bf6721d438bc817664391581bd4`
- **Author / Date:** Zhipeng Wang (2026-08-24)
- **File:** `deepspeed/comm/comm.py`
- **Backend:** `metal`
- **Notes:** MPS: routes isend/irecv to non-blocking backend methods and stages them asynchronously, fixing collective behavior on MPS.

## 242. deepspeed — Support quantizer on ROCM and gate fused_glu compatibility (#9168)

- **Commit:** `a695f646974c6c92da2a9028bbafde8bb28bad1e`
- **Author / Date:** Hongwei Chen (2026-11-28)
- **File:** `csrc/includes/reduction_utils.h`
- **Backend:** `rocm`
- **Notes:** ROCm: supports the quantizer op on ROCm and gates fused_glu compatibility for AMD.

## 243. deepspeed — Fix ROCm BF16 conversion intrinsics in inference v2 (#7843) (#7846)

- **Commit:** `dbc1b075a8fe155e5b488f947c7d74c229571b19`
- **Author / Date:** Masahiro Tanaka (2026-02-18)
- **File:** `deepspeed/inference/v2/kernels/includes/conversion_utils.h`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: fixes BF16 conversion intrinsics in inference v2 on AMD (CUDA intrinsics replaced with HIP equivalents).

## 244. deepspeed — Gate op compatibility on dskernels and ROCm support (#9150)

- **Commit:** `cfd9e7a7e298d1c0c15e5d0c9ce477ba2f3b243d`
- **Author / Date:** Hongwei Chen (2026-11-23)
- **File:** `csrc/includes/context.h`
- **Backend:** `rocm`
- **Notes:** ROCm: gates op compatibility on dskernels and ROCm support so unsupported AMD ops fall back cleanly.

## 245. deepspeed — fix: remove unnecessary shell=True in ROCm GPU architecture detection (#7915)

- **Commit:** `5ce3abbf2ae3d9c6a2f7b10b88ffe3f6455f85be`
- **Author / Date:** instantraaamen (2026-03-24)
- **File:** `op_builder/builder.py`
- **Backend:** `rocm`
- **Notes:** Bugfix: removes an unnecessary shell=True in ROCm GPU architecture detection.

## 246. deepspeed — Fix MLU_Accelerator conformance to the DeepSpeedAccelerator ABC (#8208)

- **Commit:** `437226bf22078984062a5796636d8140843a3997`
- **Author / Date:** Ehsan (2026-08-04)
- **File:** `accelerator/mlu_accelerator.py`
- **Backend:** `mlu`
- **Notes:** Bugfix: fixes MLU_Accelerator conformance to the DeepSpeedAccelerator ABC for Cambricon MLU devices.

## 247. deepspeed — Enable CUDA Graph for continuous rollouts (#8732)

- **Commit:** `0eb3a8bcc6d9a8775478e5377482c4bf2dd23c1c`
- **Author / Date:** nathon (2026-10-19)
- **File:** `accelerator/abstract_accelerator.py`
- **Backend:** `cuda`
- **Notes:** Enables CUDA Graph for continuous rollouts (RL generation), removing launch overhead during rollout loops.

## 248. deepspeed — ZeRO-3: copy offloaded master weights back to the device through pinned buffer (#8840)

- **Commit:** `c6291b7e16d65eab1c387f52f0acd5e206c5a996`
- **Author / Date:** pengdurice (2026-10-30)
- **File:** `deepspeed/runtime/zero/stage3.py`
- **Backend:** `cuda`
- **Notes:** ZeRO-3: copies offloaded master weights back to the device through a pinned host buffer, speeding optimizer-state reload.

## 249. deepspeed — Release the GIL during native CPU Adam updates (#9035)

- **Commit:** `71ee91cf28a58432322eacaadf9c46613237baf8`
- **Author / Date:** Xingjian Guo (2026-11-24)
- **File:** `csrc/adam/cpu_adam_impl.cpp`
- **Backend:** `cpu`
- **Notes:** CPU: releases the GIL during native CPU Adam updates so Python threads overlap with the SIMD optimizer kernel.

## 250. deepspeed — Fused CPU Adam step (#8841)

- **Commit:** `84481c333875abc8a47f1b0d07fdadddb8d70fd8`
- **Author / Date:** pengdurice (2026-11-13)
- **File:** `csrc/adam/cpu_adam.cpp`
- **Backend:** `cpu`
- **Notes:** CPU: adds a fused CPU Adam step kernel, reducing per-parameter overhead in CPU-offloaded optimization.

## 251. transformers — feat: add rocm entries to hub kernels mapping (#50980)

- **Commit:** `9ffd1f50a1fe13183d435ff60cb4b92777cc417e`
- **Author / Date:** drbh (2026-11-24)
- **File:** `src/transformers/integrations/hub_kernels.py`
- **Backend:** `rocm`
- **Notes:** Adds ROCm entries to the hub-kernels mapping so pretrained kernels resolve to AMD-built variants instead of only CUDA wheels.

## 252. transformers — [kernels] Use the deformable attention hub kernel on ROCm (#51488)

- **Commit:** `87cccf702171ac658992bd6611f9cb46f70e8ce6`
- **Author / Date:** Kashif Rasul (2026-11-30)
- **File:** `src/transformers/integrations/hub_kernels.py`
- **Backend:** `rocm`
- **Notes:** Uses the deformable-attention hub kernel on ROCm, enabling that attention op on AMD GPUs.

## 253. transformers — Reject ROCm in the SonicMoE loader (#51187)

- **Commit:** `ab014e21c5ef145b190ed475ace3c314721266e8`
- **Author / Date:** Kashif Rasul (2026-11-24)
- **File:** `src/transformers/integrations/sonicmoe.py`
- **Backend:** `rocm`
- **Notes:** Rejects ROCm in the SonicMoE loader, since the MoE kernel is CUDA-only — prevents a confusing build/dispatch failure on AMD.

## 254. transformers — AMD CI: Strix Halo (gfx1151) scheduled CI on the MI300 pattern (#51228)

- **Commit:** `b76050fd0947af5833a9f89a0d9481d0b88e67ef`
- **Author / Date:** BADAOUI Abdennacer (2026-11-26)
- **File:** `utils/collated_reports.py`
- **Backend:** `rocm`
- **Notes:** AMD CI: adds scheduled CI for Strix Halo (gfx1151) APUs on the MI300 job pattern, covering AMD integrated graphics.

## 255. transformers — [AMD CI] Pin the ROCm 10.1 flash-attn wheel (#51293)

- **Commit:** `8f5d1f1a8cf80659f82c2746acc0eb3018b019b2`
- **Author / Date:** BADAOUI Abdennacer (2026-11-26)
- **File:** `tests/models/mistral3/test_modeling_mistral3.py`
- **Backend:** `rocm`
- **Notes:** AMD CI: pins the ROCm 10.1 flash-attn wheel so AMD CI uses the correct prebuilt attention kernel.

## 256. transformers — AMD Strix Halo CI: report to production channel + dataset (#51331)

- **Commit:** `cb5db81bd35e687c4d422c091007da20ba0c5bb6`
- **Author / Date:** BADAOUI Abdennacer (2026-11-26)
- **File:** `.github/workflows/self-scheduled-amd-strix-halo-caller.yml`
- **Backend:** `rocm`
- **Notes:** AMD CI: reports Strix Halo results to the production channel, extending CI coverage to AMD APU hardware.

## 257. transformers — [MPS] Keep grouped_mm for MoE decode on MPS with torch>=2.15 (#51486)

- **Commit:** `8dccc94cdeb850c293c75663b6fb57ea4ea8441e`
- **Author / Date:** Irakli Salia (2026-11-30)
- **File:** `src/transformers/generation/utils.py`
- **Backend:** `metal`
- **Notes:** MPS: keeps grouped_mm for MoE decode on Apple GPUs with torch >= 2.15 instead of falling back to a slower loop.

## 258. transformers — [CB] Disable streams on MPS to fix continuous batching with torch 2.15 (#50404)

- **Commit:** `2ffebc8c37cabaa20d1a310cb2952c9e35b96e83`
- **Author / Date:** Irakli Salia (2026-11-05)
- **File:** `src/transformers/generation/continuous_batching/utils.py`
- **Backend:** `metal`
- **Notes:** MPS bugfix: disables CUDA-style streams on MPS to fix continuous batching with torch 2.15 on Apple Silicon.

## 259. transformers — Fix the MPS RMSNorm hub kernel repo id (#50714)

- **Commit:** `c748111b3bb4d97df452f0fe60e63c480beb6fe6`
- **Author / Date:** Tarek Ziade (2026-11-13)
- **File:** `src/transformers/integrations/hub_kernels.py`
- **Backend:** `metal`
- **Notes:** Bugfix: corrects the MPS RMSNorm hub-kernel repository id so the Metal RMSNorm kernel actually resolves.

## 260. transformers — Fix generate for mps and encoder-decoder models (#51032)

- **Commit:** `9e94e2adc6058af330ff31edc7e4d71f8966f58c`
- **Author / Date:** Cyril Vallez (2026-11-20)
- **File:** `src/transformers/generation/utils.py`
- **Backend:** `metal`
- **Notes:** Bugfix: fixes generate() for MPS with encoder-decoder models, a Metal-device correctness issue.

## 261. transformers — Fix failing integration tests on Intel XPU (Arc Pro B60) (#49846)

- **Commit:** `6155c41289dd2553e55c59e1e387b41566f87ce6`
- **Author / Date:** jiqing-feng (2026-11-20)
- **File:** `tests/models/deepseek_v2/test_modeling_deepseek_v2.py`
- **Backend:** `xpu`
- **Notes:** Bugfix: fixes failing integration tests on Intel XPU (Arc Pro B60), keeping the Intel GPU path green.

## 262. transformers — fix some numeric issue for CB on XPU test cases (#51168)

- **Commit:** `04925af08a729b479998d6ad57886a748d51d878`
- **Author / Date:** kaixuanliu (2026-11-27)
- **File:** `tests/generation/test_continuous_batching.py`
- **Backend:** `xpu`
- **Notes:** Bugfix: fixes numeric issues for continuous batching on XPU test cases on Intel GPUs.

## 263. transformers — add or update xpu expectations for 4 models tests (#51363)

- **Commit:** `1c9278519d5e6fcc1d13044bed63e4ab3448be28`
- **Author / Date:** kaixuanliu (2026-11-27)
- **File:** `tests/models/dots3_note/test_feature_extraction_dots3_note.py`
- **Backend:** `xpu`
- **Notes:** Updates XPU test expectations for four models, tracking Intel GPU numerical differences.

## 264. transformers — update to torch 2.15 for xpu (#50236)

- **Commit:** `7db0255f5a3790b6998344d5f064ad206a4078eb`
- **Author / Date:** Wang, Yi (2026-11-02)
- **File:** `docker/transformers-pytorch-xpu/Dockerfile`
- **Backend:** `xpu`
- **Notes:** Updates the Intel XPU CI to torch 2.15, the version carrying the XPU/SYCL kernels.

## 265. transformers — Fix Intel CPU Dockerfile: pin kernels via transformers[kernels] and drop KMP_AFFINITY (#50295)

- **Commit:** `4d9ef623e3b0a1fb6c12891a907e0e50d41f0af8`
- **Author / Date:** jiqing-feng (2026-11-20)
- **File:** `docker/transformers-intel-cpu/Dockerfile`
- **Backend:** `cpu`
- **Notes:** Fixes the Intel CPU Dockerfile by pinning kernels via transformers[kernels] and dropping KMP_AFFINITY (OpenMP affinity) for CPU inference.

## 266. transformers — OpenVINO exporter: let OpenVINO fuse attention, RoPE, the KV cache and compressed matmuls (#50311)

- **Commit:** `72b487d158496eb0b67977aa1ce93a67e685c777`
- **Author / Date:** Ilyas Moutawwakil (2026-11-06)
- **File:** `src/transformers/exporters/exporter_openvino.py`
- **Backend:** `openvino`
- **Notes:** OpenVINO exporter: lets OpenVINO fuse attention, RoPE, the KV cache and compressed matmuls, moving kernel fusion into the Intel CPU/NPU runtime.

## 267. transformers — Exporters: ONNX, OpenVINO and ExecuTorch programs load without trust_remote_code (#50886)

- **Commit:** `4738c5d7954784769db42fa76529007cfafef313`
- **Author / Date:** Ilyas Moutawwakil (2026-11-17)
- **File:** `src/transformers/exporters/exporter_executorch.py`
- **Backend:** `onnx`
- **Notes:** Exporters: ONNX, OpenVINO and ExecuTorch programs now load without trust_remote_code, enabling those non-CUDA runtimes to be used directly.

## 268. transformers — [Trainer] Compile with static shapes when the backend is neuron (#49617)

- **Commit:** `26754696fdbcdc356f07bf9762fc364923a9b71f`
- **Author / Date:** Quentin Gallouédec (2026-11-02)
- **File:** `src/transformers/trainer.py`
- **Backend:** `neuron`
- **Notes:** Trainer: compiles with static shapes when the backend is neuron (AWS Trainium), required by the Neuron XLA compiler.

## 269. transformers — [distributed - TPU] Fix tied-weight comparisons on TPUs when using TP (#50406)

- **Commit:** `92b21f8daa4b226821ab9aa5774f4b4887af0225`
- **Author / Date:** Alvaro Moran (2026-11-06)
- **File:** `src/transformers/distributed/sharding_utils.py`
- **Backend:** `tpu`
- **Notes:** Distributed TPU bugfix: fixes tied-weight comparisons on TPUs when using tensor parallelism.

## 270. transformers — Fix flaky DeepseekV32 / Whisper / HiggsAudioV2 CUDA graph capture failures (GC inside the capture, torch 2.15) (#50899)

- **Commit:** `dd623c8cf785bec63a9b1a396b846b5d121f2ace`
- **Author / Date:** Yih-Dar (2026-11-20)
- **File:** `tests/models/deepseek_v32/test_modeling_deepseek_v32.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes flaky DeepseekV32/Whisper/HiggsAudioV2 CUDA-graph capture failures caused by Python GC running inside the capture window.

## 271. transformers — Fix XVector outputs of the wav2vec2 family when the TDNN layers are offloaded (#50646)

- **Commit:** `fde3a3519c8d789e44f0d27082019b54463c528c`
- **Author / Date:** Yih-Dar (2026-11-12)
- **File:** `src/transformers/models/data2vec/modeling_data2vec_audio.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes XVector outputs of the wav2vec2 family when TDNN layers are offloaded to host memory (module offload/device_map correctness).

## 272. transformers — Bump kernels-community/flash-attn2 to v4 (#50009)

- **Commit:** `6a74bb9094493a513037f0c9812d5a97d76f4f5e`
- **Author / Date:** jiqing-feng (2026-10-27)
- **File:** `src/transformers/integrations/hub_kernels.py`
- **Backend:** `cuda`
- **Notes:** Bumps kernels-community/flash-attn2 to v4, updating the prebuilt attention kernel wheel used for the flash_attention_2 integration.

## 273. diffusers — [ROCm] Copy strided K/V before native SDPA on gfx1100 when they exceed the cache (#15291)

- **Commit:** `a4f3082873d199e352b37329f48ecfd6c4cbf869`
- **Author / Date:** Sylvan Liu (2026-11-17)
- **File:** `src/diffusers/models/attention_dispatch.py`
- **Backend:** `rocm`
- **Notes:** ROCm: copies strided K/V tensors before native SDPA on gfx1100 when they exceed the L2 cache, fixing an AMD attention performance/correctness issue.

## 274. diffusers — Add `aiter_sage_hub` attention backend for AMD RDNA4 (gfx1201) (#15060)

- **Commit:** `a05aefa8b970765a8366b70537edc6e3a9cb2c93`
- **Author / Date:** Sylvan Liu (2026-10-29)
- **File:** `src/diffusers/models/attention_dispatch.py`
- **Backend:** `rocm`
- **Notes:** Adds the aiter_sage_hub attention backend for AMD RDNA4 (gfx1201), routing SAGE quantized attention through AITER on Radeon.

## 275. diffusers — [FA2] Use `kernels-community/aiter-flash-attn-ck` Hub kernel for ROCm FlashAttention (drop `aiter` dependency) (#14436)

- **Commit:** `8222302f0340744fdc71e85362d76f7b8ccd8ae6`
- **Author / Date:** BADAOUI Abdennacer (2026-08-14)
- **File:** `src/diffusers/utils/__init__.py`
- **Backend:** `rocm`
- **Notes:** ROCm: uses the kernels-community/aiter-flash-attn-ck Hub kernel for FlashAttention on AMD, dropping the direct aiter build dependency.

## 276. diffusers — [docs] AWS Trainium: rewrite guide for native TorchNeuron support (#15138)

- **Commit:** `40e551a4380c0a48333f3eeb032ed7da1f361297`
- **Author / Date:** Jingya HUANG (2026-10-28)
- **File:** `docs/source/en/_toctree.yml`
- **Backend:** `neuron`
- **Notes:** Docs: rewrites the AWS Trainium guide for native TorchNeuron support instead of Optimum-Neuron.

## 277. diffusers — refactor: drop the Neuron RoPE path in Qwen Image (#15042)

- **Commit:** `4113984327a4c96c57df4eceb6ccb02fafb527d3`
- **Author / Date:** Jingya HUANG (2026-10-15)
- **File:** `src/diffusers/models/transformers/transformer_qwenimage.py`
- **Backend:** `neuron`
- **Notes:** Refactor: drops the Neuron-specific RoPE path in Qwen Image now that native Neuron handles it.

## 278. diffusers — [core] Support tensor parallelism for model inference (CUDA, Neuron) (#13718)

- **Commit:** `7d2e86a85a372df75ee2ccefe84e5a44cfc60429`
- **Author / Date:** Jingya HUANG (2026-08-19)
- **File:** `src/diffusers/hooks/tensor_parallel_neuron.py`
- **Backend:** `neuron`
- **Notes:** Core: supports tensor parallelism for model inference on CUDA and Neuron, adding Trainium to the TP backends.

## 279. diffusers — [TPU] TorchTPU backend integration - eager / torch.compile / tp (#14039)

- **Commit:** `1d5d056ecff3a8c1d887a7dd1aa66ca4a0323458`
- **Author / Date:** Jingya HUANG (2026-10-09)
- **File:** `src/diffusers/utils/__init__.py`
- **Backend:** `tpu`
- **Notes:** TPU: adds the TorchTPU backend integration covering eager, torch.compile and tensor parallel execution.

## 280. diffusers — xpu supports TP as well (#15013)

- **Commit:** `1e004eb6ec9435349c4a6dd6d1c44c7e0fec6b40`
- **Author / Date:** Wang, Yi (2026-10-12)
- **File:** `src/diffusers/hooks/tensor_parallel.py`
- **Backend:** `xpu`
- **Notes:** XPU: tensor parallelism now works on Intel GPUs.

## 281. diffusers — Fix AuraFlow model parallelism device mismatch and update XPU IP-Adap… (#14273)

- **Commit:** `bb56997d4b7e87f0743f26a612f49ec4e7ce7213`
- **Author / Date:** Wang, Yi (2026-08-13)
- **File:** `src/diffusers/models/transformers/auraflow_transformer_2d.py`
- **Backend:** `xpu`
- **Notes:** Bugfix: fixes an AuraFlow model-parallelism device mismatch and updates XPU IP-Adapter expectations.

## 282. diffusers — Enable TorchAO int4wo quantization tests on XPU (#13537)

- **Commit:** `8ee10d8536df5dc077e6fa229d3658e47788a75b`
- **Author / Date:** jiqing-feng (2026-05-06)
- **File:** `tests/models/testing_utils/quantization.py`
- **Backend:** `xpu`
- **Notes:** Enables TorchAO int4 weight-only quantization tests on XPU, validating the Intel GPU quantized path.

## 283. diffusers — Loose the criteria tolerance appropriately for Intel XPU devices (#12460)

- **Commit:** `7536f647e4144c7acaf9e140893ff7edb85bf9a3`
- **Author / Date:** kaixuanliu (2025-10-24)
- **File:** `tests/pipelines/kandinsky2_2/test_kandinsky_controlnet.py`
- **Backend:** `xpu`
- **Notes:** Relaxes test criteria for Intel XPU devices, tracking SYCL numerical differences.

## 284. diffusers — Enable BitsAndBytes quantization in MPS (#13915)

- **Commit:** `e97a1ad2a287c1e8c0f54d63cdccdb0fdf810e1b`
- **Author / Date:** Lucas Ste (2026-06-23)
- **File:** `src/diffusers/quantizers/bitsandbytes/bnb_quantizer.py`
- **Backend:** `metal`
- **Notes:** Enables BitsAndBytes quantization on MPS (Apple GPU), allowing 4-bit inference on Apple Silicon.

## 285. diffusers — Rope in float32 for mps or npu compatibility (#12665)

- **Commit:** `01a56927f1603f1e89d1e5ada74d2aa75da2d46b`
- **Author / Date:** David Bertoin (2025-11-15)
- **File:** `src/diffusers/models/transformers/transformer_prx.py`
- **Backend:** `metal`
- **Notes:** Computes RoPE in float32 for MPS/NPU compatibility, fixing devices without bf16 RoPE support.

## 286. diffusers — Fix MPS compatibility in get_1d_sincos_pos_embed_from_grid #12432 (#12449)

- **Commit:** `74b5fed43484135cd80496ab7b3ffc7936fb1ac5`
- **Author / Date:** Aishwarya Badlani (2025-10-23)
- **File:** `src/diffusers/models/embeddings.py`
- **Backend:** `metal`
- **Notes:** Bugfix: fixes MPS compatibility in get_1d_sincos_pos_embed_from_grid on Apple GPUs.

## 287. diffusers — Fix Ascend NPU RMSNorm and fused-attention mask shapes (#14288)

- **Commit:** `cc8644b447d8f11074d3df06d0ee0e3e7c91bf75`
- **Author / Date:** TMC (2026-09-21)
- **File:** `src/diffusers/models/attention_dispatch.py`
- **Backend:** `npu`
- **Notes:** Bugfix: fixes Ascend NPU RMSNorm and fused-attention mask shapes.

## 288. diffusers — Synchronize the compute stream before offloading to disk (#14657)

- **Commit:** `a3e0b8ec235c27a6c17a21976daf7fd32d819d05`
- **Author / Date:** jiqing-feng (2026-09-18)
- **File:** `src/diffusers/hooks/group_offloading.py`
- **Backend:** `cuda`
- **Notes:** Synchronizes the compute stream before offloading weights to disk, fixing a race in the model offload path (host<->device staging).

## 289. diffusers — support group offloading under auto offloading (#14358)

- **Commit:** `cae82a76925be058790096068ea43dcc28075f02`
- **Author / Date:** YiYi Xu (2026-08-02)
- **File:** `src/diffusers/modular_pipelines/components_manager.py`
- **Backend:** `cuda`
- **Notes:** Supports group offloading under auto offloading, letting module groups be staged to CPU/NVMe memory automatically.

## 290. diffusers — [hooks] support generic wrapper subclass tensors in group offloading (#15383)

- **Commit:** `644aa884c4e46c37c6998252ca7c96be939cc292`
- **Author / Date:** Dhruv Nair (2026-11-27)
- **File:** `src/diffusers/hooks/group_offloading.py`
- **Backend:** `cuda`
- **Notes:** Hooks: supports generic wrapper subclass tensors in group offloading, so offloaded weights survive tensor wrappers.

## 291. diffusers — Fix flash/sage varlen prep under torch.compile with dynamic shapes (#14568)

- **Commit:** `80c7ed262aeffbeb43ef13ae04baeb9b84515a69`
- **Author / Date:** Shivam Shrirao (2026-09-20)
- **File:** `src/diffusers/models/attention_dispatch.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes flash/sage varlen preparation under torch.compile with dynamic shapes, avoiding recompiles/graph breaks.

## 292. diffusers — fix: prefer latest flash attn2 (#15000)

- **Commit:** `74fb49b5506a6960d55de0f7e6f4e0631213dc63`
- **Author / Date:** drbh (2026-11-10)
- **File:** `src/diffusers/models/attention_dispatch.py`
- **Backend:** `cuda`
- **Notes:** Prefers the latest flash-attn 2 build when resolving the attention kernel.

## 293. diffusers — Fix PriorTransformer Group Offloading Bug (#14695)

- **Commit:** `937bf6e046def4b1364728ba739e70c5b4b01ff0`
- **Author / Date:** dg845 (2026-09-03)
- **File:** `src/diffusers/models/transformers/prior_transformer.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes the PriorTransformer group-offloading bug where offloaded modules were never moved back to the device.

## 294. tgi — Add fp8 kv cache for ROCm (#2856)

- **Commit:** `c20025dbf7708b953a4c39600a8569fe9d8f023b`
- **Author / Date:** Mohit Sharma (2025-01-17)
- **File:** `server/text_generation_server/layers/attention/kv_cache.py`
- **Backend:** `rocm`
- **Notes:** Adds an FP8 KV cache for ROCm, bringing 8-bit key/value caching to AMD GPUs.

## 295. tgi — Enable FP8 Per-Tensor Scales and Integrate Marlin/MoE Kernels Repo for ROCm (#2825)

- **Commit:** `e07acc7f68c6271ce675010ec607cca9449635c0`
- **Author / Date:** Mohit Sharma (2025-01-15)
- **File:** `server/text_generation_server/layers/attention/rocm.py`
- **Backend:** `rocm`
- **Notes:** Enables FP8 per-tensor scales and integrates the Marlin/MoE kernel repo for ROCm, porting quantized GEMM kernels to AMD.

## 296. tgi — Add Flash decoding kernel ROCm (#2855)

- **Commit:** `880ab9c2f344fe6b97e35dbf5bfbafc0a8736cb9`
- **Author / Date:** Mohit Sharma (2025-01-13)
- **File:** `server/text_generation_server/layers/attention/rocm.py`
- **Backend:** `rocm`
- **Notes:** Adds the flash-decoding kernel for ROCm, an AMD-native decode attention implementation.

## 297. tgi — Update vllm kernels for ROCM (#2826)

- **Commit:** `8f66d323d038dcac93d5f73f47cb44ab1da2ce17`
- **Author / Date:** Mohit Sharma (2024-12-18)
- **File:** `server/text_generation_server/layers/attention/rocm.py`
- **Backend:** `rocm`
- **Notes:** Updates the vLLM kernels package for ROCm, keeping the AMD attention/quantization kernels in sync.

## 298. tgi — Update moe-kernel to 0.8.2 for rocm (#2977)

- **Commit:** `c07a2cc82bdd41a81e16ed534b0c6a3fce56eb30`
- **Author / Date:** Mohit Sharma (2025-01-31)
- **File:** `Dockerfile_amd`
- **Backend:** `rocm`
- **Notes:** Updates moe-kernel to 0.8.2 for ROCm, the AMD expert-parallel MoE kernel build.

## 299. tgi — Fixing rocm gptq by using triton code too (renamed cuda into triton). (#2691)

- **Commit:** `cece8635f8ec9b89cabef2f056c07ec8de3b00d1`
- **Author / Date:** Nicolas Patry (2024-10-25)
- **File:** `server/text_generation_server/layers/gptq/__init__.py`
- **Backend:** `rocm`
- **Notes:** Fixes GPTQ on ROCm by using the Triton code path (renamed from cuda), so quantized weights work on AMD via Triton instead of CUDA kernels.

## 300. tgi — Use ROCM 6.3.1 (#3141)

- **Commit:** `9c26b52940f620e1228fced55b3892c43c9289fa`
- **Author / Date:** Mohit Sharma (2025-04-07)
- **File:** `Dockerfile_amd`
- **Backend:** `rocm`
- **Notes:** Moves the ROCm build to ROCm 6.3.1.

## 301. tgi — docs(README): supported hardware links TGI AMD GPUs (#2814)

- **Commit:** `f01f2fb6e7acc9836f4c80fb942bfb09f8a3041b`
- **Author / Date:** Guspan Tanadi (2024-12-12)
- **File:** `README.md`
- **Backend:** `rocm`
- **Notes:** Docs: adds AMD GPU supported-hardware links for TGI.

## 302. tgi — XCCL for XPU (#3252)

- **Commit:** `6a2fa8354072155ffeda4ccd67171b373fdea028`
- **Author / Date:** Wang, Yi (2025-08-19)
- **File:** `server/text_generation_server/utils/dist.py`
- **Backend:** `xpu`
- **Notes:** Adds XCCL (Intel's oneCCL-based collective) support for the XPU backend, replacing NCCL on Intel GPUs.

## 303. tgi — xpu lora support (#3232)

- **Commit:** `f6005d6813f54e35a49ffba1a3fb7ba35404fa77`
- **Author / Date:** Wang, Yi (2025-07-02)
- **File:** `server/text_generation_server/adapters/lora.py`
- **Backend:** `xpu`
- **Notes:** Adds LoRA support on XPU (Intel GPUs).

## 304. tgi — use oneapi 2024 docker image directly for xpu (#2793)

- **Commit:** `6685e8fcdaf7ca2fb4f81f1c5efbcd5864fae1dd`
- **Author / Date:** Wang, Yi (2024-12-06)
- **File:** `Dockerfile_intel`
- **Backend:** `oneapi`
- **Notes:** Uses the oneAPI 2024 Docker image directly for the XPU build, standardizing the SYCL/oneAPI toolchain.

## 305. tgi — add xpu triton in dockerfile, or will show "Could not import Flash At… (#2702)

- **Commit:** `46aeb0860dae0c5a1e5990dff50f8d381fddce61`
- **Author / Date:** Wang, Yi (2024-10-30)
- **File:** `Dockerfile_intel`
- **Backend:** `xpu`
- **Notes:** Adds XPU Triton in the Dockerfile; without it FlashAttention import fails on Intel GPUs.

## 306. tgi — xpu 2.6 update (#3051)

- **Commit:** `0b3e3db043e0373f97efe893218bada171708889`
- **Author / Date:** Wang, Yi (2025-03-17)
- **File:** `server/text_generation_server/utils/import_utils.py`
- **Backend:** `xpu`
- **Notes:** Updates the XPU stack to torch 2.6 for Intel GPU support.

## 307. tgi — update ipex xpu to fix issue in ARC770 (#2884)

- **Commit:** `afb6c728d8df41d3552395b64d5743133d56db93`
- **Author / Date:** Wang, Yi (2025-01-09)
- **File:** `Dockerfile_intel`
- **Backend:** `ipex`
- **Notes:** Updates IPEX/XPU to fix an issue on the Intel Arc A770, an IPEX-dependent GPU bug fix.

## 308. tgi — Flash decoding kernel adding and prefill-chunking and prefix caching enabling in intel cpu/xpu (#2815)

- **Commit:** `885144166f8e73d34e61d49147518f2755458d46`
- **Author / Date:** Wang, Yi (2025-01-17)
- **File:** `launcher/src/main.rs`
- **Backend:** `xpu`
- **Notes:** Adds the flash-decoding kernel, prefill chunking and prefix caching for Intel CPU/XPU.

## 309. tgi — Hotfixing intel-cpu (not sure how it was working before). (#2967)

- **Commit:** `80e7d98f8870364f60e57b66688581d54ea18c65`
- **Author / Date:** Nicolas Patry (2025-01-29)
- **File:** `server/text_generation_server/layers/moe/fp8.py`
- **Backend:** `cpu`
- **Notes:** Hotfixes the Intel CPU backend (device detection/inference regression).

## 310. tgi — fix Qwen VL break in intel platform (#3002)

- **Commit:** `76bcb4948dbfc2244d27ab76a9c759e52be2feec`
- **Author / Date:** Wang, Yi (2025-02-12)
- **File:** `server/text_generation_server/layers/rotary.py`
- **Backend:** `xpu`
- **Notes:** Bugfix: fixes Qwen-VL breaking on the Intel platform.

## 311. tgi — IPEX support FP8 kvcache/softcap/slidingwindow (#3144)

- **Commit:** `51a0b9d11c27b4a80c185d7f8333c0a63f54f6fd`
- **Author / Date:** Wang, Yi (2025-05-06)
- **File:** `server/text_generation_server/layers/attention/ipex.py`
- **Backend:** `ipex`
- **Notes:** IPEX: supports FP8 KV cache, softcap and sliding-window attention through the Intel Extension for PyTorch.

## 312. tgi — Gaudi: clean cuda/rocm code in hpu backend, enable flat_hpu (#3113)

- **Commit:** `d62c941c563c5aa31d178c5b6f60caf898ec085e`
- **Author / Date:** Wang, Yi (2025-04-14)
- **File:** `backends/gaudi/server/text_generation_server/cli.py`
- **Backend:** `hpu`
- **Notes:** Gaudi: cleans CUDA/ROCm code out of the HPU backend and enables flat_hpu, making the Habana path independent of CUDA sources.

## 313. tgi — [gaudi] Deepseek v2 mla and add ep to unquantized moe (#3287)

- **Commit:** `ebb26f0ccd8eb8a9d2defa7ba8acbd6c1d3401ae`
- **Author / Date:** Wang, Yi (2025-07-07)
- **File:** `backends/gaudi/server/text_generation_server/layers/moe/fp8.py`
- **Backend:** `hpu`
- **Notes:** Gaudi: adds DeepSeek-V2 MLA and expert parallelism for the unquantized MoE on HPU.

## 314. tgi — Gaudi gptq gidx support (#3297)

- **Commit:** `24c2bff65924801ddf90fa24fcc72752d4f45538`
- **Author / Date:** Wang, Yi (2025-07-17)
- **File:** `backends/gaudi/server/text_generation_server/layers/gptq/hpu.py`
- **Backend:** `hpu`
- **Notes:** Gaudi: adds GPTQ GIDX (Habana quantized GEMM) support.

## 315. tgi — [gaudi] Perf optimization (#3256)

- **Commit:** `839477670aed6498c74b785585ad321ef5f7b3c7`
- **Author / Date:** Wang, Yi (2025-06-11)
- **File:** `backends/gaudi/server/text_generation_server/layers/attention/__init__.py`
- **Backend:** `hpu`
- **Notes:** Gaudi: perf optimization for HPU serving (kernel/graph level).

## 316. tgi — Optimum neuron 0.3.0 (#3308)

- **Commit:** `8801ba12cffcb57cd8a6f4af6a343059a1a92353`
- **Author / Date:** Alvaro Moran (2025-08-26)
- **File:** `integration-tests/neuron/test_generate.py`
- **Backend:** `neuron`
- **Notes:** Bumps Optimum-Neuron to 0.3.0 for AWS Trainium support.

## 317. tgi — Neuron backend fix and patch version 3.3.4 (#3273)

- **Commit:** `238fbd4d5054a8fa9f98e01ebbb8c33b73c0034f`
- **Author / Date:** David Corvoysier (2025-06-19)
- **File:** `backends/neuron/server/text_generation_server/generator.py`
- **Backend:** `neuron`
- **Notes:** Neuron backend fix plus a patch release, correcting Trainium inference behavior.

## 318. tgi — Fix mask passed to flashinfer (#3324)

- **Commit:** `c6071749db61208dc22f658689f37f4eb803bde6`
- **Author / Date:** Daniël de Kok (2025-09-08)
- **File:** `server/text_generation_server/layers/attention/flashinfer.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes the attention mask passed to FlashInfer.

## 319. tgi — Support flashinfer for Gemma3 prefill (#3167)

- **Commit:** `84ab88d84343fabef2baa89885e9efb55907f75e`
- **Author / Date:** Daniël de Kok (2025-04-17)
- **File:** `server/text_generation_server/models/flash_causal_lm.py`
- **Backend:** `cuda`
- **Notes:** Supports FlashInfer for Gemma 3 prefill, using FlashInfer kernels on CUDA.

## 320. tgi — flashinfer: switch to plan API (#2904)

- **Commit:** `630f198624b6c405e5fcfb7f08f7f308026f68cd`
- **Author / Date:** Daniël de Kok (2025-01-17)
- **File:** `server/text_generation_server/layers/attention/cuda.py`
- **Backend:** `cuda`
- **Notes:** Switches FlashInfer to the new plan API, updating CUDA graph-friendly kernel planning.

## 321. xformers — Remove hip attention code (fairinternal/xformers#1486)

- **Commit:** `af84367eea46dba5da5b7b1ce55efc27904b4e79`
- **Author / Date:** bottler (2026-06-11)
- **File:** `.github/selective_ci/selective_ci.py`
- **Backend:** `rocm`
- **Notes:** Removes the bundled HIP attention code, consolidating AMD support onto other backends instead of a separate xFormers HIP kernel.

## 322. xformers — Recent updates from ROCm/xformers (#1257)

- **Commit:** `baf5eb1f07052c969b78dab9a31e74a167f6fcbf`
- **Author / Date:** Qianfeng (2025-07-10)
- **File:** `xformers/csrc/attention/hip_fmha/ck_fmha_util.h`
- **Backend:** `rocm`
- **Notes:** Merges recent upstream changes from the ROCm/xformers fork into the AMD-supported code paths.

## 323. xformers — Merge recent changes from ROCm xformers (#1196)

- **Commit:** `528e5ae2d344b76b5119acc227ea7fac93bb49d4`
- **Author / Date:** Qianfeng (2025-03-06)
- **File:** `xformers/csrc/attention/hip_fmha/generate_instances.py`
- **Backend:** `rocm`
- **Notes:** Merges further changes from ROCm xformers (Qianfeng), keeping the AMD memory-efficient attention kernel in sync.

## 324. xformers — export hip, paged and local improvements to triton_splitk (fairinternal/xformers#1397)

- **Commit:** `08d670ad25215c214100cc688690c4d11336235c`
- **Author / Date:** Jeremy Reizenstein (2025-06-18)
- **File:** `xformers/ops/fmha/_triton/splitk_kernels.py`
- **Backend:** `triton`
- **Notes:** Exports HIP, paged-attention and local-attention improvements into the triton_splitk memory-efficient kernel, so the Triton path (used on AMD) gains those features.

## 325. xformers — Fix ROCM build with py_limited_api

- **Commit:** `a1d8eb842371efb52dd042911efadf28a272e08f`
- **Author / Date:** danthe3rd (2025-06-10)
- **File:** `xformers/csrc/attention/hip_decoder/attention_forward_decoder.cpp`
- **Backend:** `rocm`
- **Notes:** Bugfix: fixes the ROCm build when using py_limited_api (stable ABI) wheels.

## 326. xformers — Update wheels matrix for ROCM + README update

- **Commit:** `5d4b92a5e5a9c6c6d4878283f47d82e17995b468`
- **Author / Date:** dan_the_3rd (2025-08-14)
- **File:** `README.md`
- **Backend:** `rocm`
- **Notes:** Updates the release wheel matrix for ROCm so AMD wheels are published for the current torch/ROCm combinations.

## 327. xformers — [AMD] Support qr_ks_vs_whole_k_prefetch pipeline (#1230)

- **Commit:** `9a2cd3efb5af132d3b29548d853adf6d86543813`
- **Author / Date:** Qianfeng (2025-03-20)
- **File:** `xformers/csrc/attention/hip_fmha/ck_tiled_fmha_fwd_setting.h`
- **Backend:** `rocm`
- **Notes:** [AMD] Adds the qr_ks_vs_whole_k_prefetch software-pipeline to the AMD memory-efficient attention kernel, prefetching the whole K block for better CDNA latency hiding.

## 328. xformers — AMD: Correct the condition for using merge_nhead_groups_seqlen_q (#1239)

- **Commit:** `836cd905aec62fa903643aaf791388d7a8be38f0`
- **Author / Date:** Qianfeng (2025-03-26)
- **File:** `xformers/csrc/attention/hip_fmha/ck_tiled_fmha_batched_infer_splitkv_smallq_dispatch.h`
- **Backend:** `rocm`
- **Notes:** AMD bugfix: corrects the condition for using merge_nhead_groups_seqlen_q in the AMD attention kernel.

## 329. xformers — cutlass_blackwell import not crashing in CPU-only environment (fairinternal/xformers#1434)

- **Commit:** `4656807cabad04fd5b5a6d6ab6988055459e321b`
- **Author / Date:** Xiaodong Wang (2025-10-28)
- **File:** `xformers/ops/fmha/cutlass_blackwell.py`
- **Backend:** `cpu`
- **Notes:** Bugfix: importing cutlass_blackwell no longer crashes in a CPU-only environment, so xFormers works without a GPU.

## 330. xformers — Enable Cutlass Blackwell attention (#1332)

- **Commit:** `115df95feecf99f2a7d85ee64650921e0b9207ec`
- **Author / Date:** sryap (2025-09-11)
- **File:** `tests/test_mem_eff_attention.py`
- **Backend:** `cuda`
- **Notes:** Enables the CUTLASS Blackwell attention kernel as a selectable xFormers backend.

## 331. xformers — [Cutlass Blackwell Attn] xformers integration of inference masks (#1336)

- **Commit:** `45aa3482899ea4024ce05f49f4b8715889fd4073`
- **Author / Date:** Aya Z. Ibrahim (2025-09-26)
- **File:** `xformers/ops/fmha/cutlass_blackwell.py`
- **Backend:** `cuda`
- **Notes:** Integrates inference masks into the CUTLASS Blackwell attention kernel.

## 332. xformers — Enable head dim = 64 in Cutlass Attn (Blackwell) (fairinternal/xformers#1427)

- **Commit:** `00a7a5f08b1ad3cc5970c6c2e5def39be1c1bc75`
- **Author / Date:** sryap (2025-10-17)
- **File:** `xformers/ops/fmha/cutlass_blackwell.py`
- **Backend:** `cuda`
- **Notes:** Enables head-dim 64 in the CUTLASS Blackwell attention kernel, widening its shape coverage.

## 333. xformers — fix splitk triton kernel int32 overflow (fairinternal/xformers#1462)

- **Commit:** `89d3014ffc622c370caabd48df5bcd27ee64f37f`
- **Author / Date:** Ning Wang (2025-12-23)
- **File:** `xformers/ops/fmha/_triton/splitk_kernels.py`
- **Backend:** `triton`
- **Notes:** Bugfix: fixes int32 overflow in the split-K Triton kernel index arithmetic.

## 334. xformers — triton_splitk physical_page_idx back to int32 (fairinternal/xformers#1464)

- **Commit:** `14f0a4fc5ebba681047b377ff84f5effb6a96439`
- **Author / Date:** Jeremy Reizenstein (2025-12-25)
- **File:** `xformers/ops/fmha/_triton/splitk_kernels.py`
- **Backend:** `triton`
- **Notes:** Bugfix: reverts triton_splitk physical_page_idx to int32, fixing an addressing regression in paged attention.

## 335. xformers — try to make varargs happy with triton 3.2 (fairinternal/xformers#1331)

- **Commit:** `13be5b51e9e6e0cc008d089764559cf4b8aa3b40`
- **Author / Date:** Jeremy Reizenstein (2025-03-16)
- **File:** `xformers/triton/vararg_kernel.py`
- **Backend:** `triton`
- **Notes:** Bugfix: adapts kernel varargs handling for Triton 3.2.

## 336. xformers — Disable PagedAttention with triton_splitK as it has correctness issues (eg on A100 with PT 2.7.1)

- **Commit:** `36c4d3b4ef42c7d5441a479ba25283f68b0da797`
- **Author / Date:** danthe3rd (2025-06-10)
- **File:** `tests/test_mem_eff_attention.py`
- **Backend:** `cuda`
- **Notes:** Disables PagedAttention with triton_splitK due to correctness issues (observed on A100 with PyTorch 2.7.1).

## 337. xformers — Stop bundling FlashAttention3 (fairinternal/xformers#1471)

- **Commit:** `720adff2b021f6f43957718514f5be3d10e36fb1`
- **Author / Date:** Luca Wehrstedt (2026-02-13)
- **File:** `xformers/ops/fmha/flash3.py`
- **Backend:** `cuda`
- **Notes:** Stops bundling FlashAttention3 sources, delegating FA3 to the external package.

## 338. xformers — Update Flash-Attention 3 + support deterministic mode (fairinternal/xformers#1425)

- **Commit:** `f204359461a275253641a647c4b87290a1be5ffe`
- **Author / Date:** dan_the_3rd (2025-10-06)
- **File:** `xformers/ops/fmha/flash3.py`
- **Backend:** `cuda`
- **Notes:** Updates Flash-Attention 3 and adds deterministic mode support.

## 339. sageattention — Use int64 element offsets in the Triton kernels

- **Commit:** `7872954dad0ee1a09039a2ae1ce0d4c34157ed3a`
- **Author / Date:** hejun01 (2026-08-11)
- **File:** `sageattention/triton/attn_qk_int8_block_varlen.py`
- **Backend:** `triton`
- **Notes:** Uses int64 element offsets in the Triton kernels, fixing address overflow for large tensors in the Triton attention path.

## 340. sageattention — add attn_mask to sageattn_qk_int8_pv_fp16_triton

- **Commit:** `499828b3fd9db9878f646714ea2a1d60f41d79fd`
- **Author / Date:** BobQC (2025-08-04)
- **File:** `sageattention/core.py`
- **Backend:** `triton`
- **Notes:** Adds attn_mask support to sageattn_qk_int8_pv_fp16_triton, extending the Triton INT8/FP16 attention kernel.

## 341. sageattention — add return lse for triton kernel

- **Commit:** `f4278543e197cf745ed0c704aa62bfa859b23c18`
- **Author / Date:** jason-huang03 (2024-11-17)
- **File:** `sageattention/__init__.py`
- **Backend:** `triton`
- **Notes:** Adds LSE (log-sum-exp) return to the Triton kernel so the Triton path supports backward/training.

## 342. sageattention — Fix hardcoded SM count in Blackwell FP4 kernel launch grid

- **Commit:** `daa7425c5a703d30a26377d6f10adc8c24f18c2d`
- **Author / Date:** sowmy86 (2026-07-22)
- **File:** `sageattention3_blackwell/sageattn3/blackwell/launch.h`
- **Backend:** `cuda`
- **Notes:** Bugfix: removes a hardcoded SM count in the Blackwell FP4 kernel launch grid so the grid scales with the actual GPU.

## 343. sageattention — add stream parameters to kernel launches

- **Commit:** `591d810eac0257a7c95eb17984a562fe9b1562ab`
- **Author / Date:** Abusagit (2026-05-29)
- **File:** `csrc/fused/fused.cu`
- **Backend:** `cuda`
- **Notes:** Adds stream parameters to kernel launches, letting SageAttention kernels run on caller-supplied CUDA streams.

## 344. sageattention — sm120 early support (#109)

- **Commit:** `4b0824de43a76027cd615b39d3b4baa724addb7a`
- **Author / Date:** Jason Huang (2025-02-15)
- **File:** `sageattention/core.py`
- **Backend:** `cuda`
- **Notes:** Adds early SM120 (Blackwell consumer / RTX 50) support to the kernels and build matrix.

## 345. sageattention — add compile support for B200

- **Commit:** `9eefd876281e93a41b2245ab1f671e1f104f420a`
- **Author / Date:** whx1003 (2025-11-06)
- **File:** `setup.py`
- **Backend:** `cuda`
- **Notes:** Adds compile support for B200 (SM100), so the FP8/FP4 attention kernels build for datacenter Blackwell.

## 346. sageattention — Support building for Grace Blackwell

- **Commit:** `6a64eb3f708d171d1a0e2739bcd01bb2f6354122`
- **Author / Date:** Nicholas Kwan (2025-10-26)
- **File:** `sageattention/core.py`
- **Backend:** `cuda`
- **Notes:** Supports building for Grace Blackwell (GB200) targets.

## 347. sageattention — add qk int8 pv fp8/fp16 kernel

- **Commit:** `d847a8fe7b91b947fed7a7106d61b12d5c82759f`
- **Author / Date:** jason-huang03 (2024-11-17)
- **File:** `csrc/mma.cuh`
- **Backend:** `cuda`
- **Notes:** Adds the QK-INT8 / PV-FP8 and PV-FP16 attention kernels, the core quantized attention implementations.

## 348. sageattention — fix bugs of lse in fp8 kernel

- **Commit:** `3ec1f13db2ba1aaca28cb397524441cb30a74a1f`
- **Author / Date:** jason-huang03 (2024-11-17)
- **File:** `csrc/qattn/qk_int_sv_f8_per_warp_cuda.cu`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes LSE handling in the FP8 kernel, correcting softmax rescaling in FP8 attention.

## 349. sageattention — fuse sub k mean into quant kernel

- **Commit:** `ec342db87a04e946ddeea306e608b34f1d30585b`
- **Author / Date:** jason-huang03 (2024-11-11)
- **File:** `sageattention/core.py`
- **Backend:** `cuda`
- **Notes:** Fuses the sub-K mean reduction into the quantization kernel, removing a separate pass over the data.

## 350. sageattention — split the kernel into multiple files, enable parallel compiling

- **Commit:** `7688d781fa6022649daacf6b9c4ad267c83df6b4`
- **Author / Date:** xiaomingxu1995 (2025-05-28)
- **File:** `csrc/qattn/qk_int_sv_f8_cuda_sm89.cuh`
- **Backend:** `cuda`
- **Notes:** Splits the monolithic kernel into multiple source files to enable parallel compilation of the CUDA kernels.

## 351. sageattention — fix bug when use 12.0

- **Commit:** `82eee4ea4e4397dd6b6c13614f87fdf290738494`
- **Author / Date:** sdbds (2025-11-25)
- **File:** `setup.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes a build/behavior issue when using CUDA 12.0.

## 352. sageattention — fix same name issue in sm09_compile.py

- **Commit:** `d9704247a5139ab4c03bf7fc6b35cc0e2cbb5ea4`
- **Author / Date:** cooper (2025-11-18)
- **File:** `sageattention/sm90_compile.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: resolves a duplicate-symbol/name issue in sm09_compile.py for the Hopper compile path.

## 353. sageattention — Fix regression from 9eefd87

- **Commit:** `93b30a3b27652423508852e77de5f2afb9846b39`
- **Author / Date:** Nicholas Kwan (2025-11-15)
- **File:** `setup.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes a regression introduced by the B200 compile support commit.

## 354. flash-attention — [ROCm/CK] Fix num_splits heuristic, which could never return more than 1 (#2901)

- **Commit:** `0b4cb4e64b9abc6b004663721d00f02f4e7c1161`
- **Author / Date:** Johnson (2026-09-24)
- **File:** `csrc/flash_attn_ck/flash_common.cpp`
- **Backend:** `rocm`
- **Notes:** ROCm/CK bugfix: fixes the num_splits heuristic that could never return more than 1, restoring split-KV parallelism in the Composable-Kernel backend on AMD.

## 355. flash-attention — [ROCm] Fix CK varlen_fwd binding argument mismatch (#2742)

- **Commit:** `4a948e9c94c21067994572f5b6f37318241d436d`
- **Author / Date:** Hosang Yoon (2026-08-04)
- **File:** `csrc/flash_attn_ck/flash_api.cpp`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: fixes a CK varlen_fwd binding argument mismatch that produced wrong results/build failure in the AMD variable-length path.

## 356. flash-attention — [AMD ROCm] Enable RDNA backward and adopt CK unified workspace (#2675)

- **Commit:** `1f7ce2f7cb503473559f3d44d575ae05b1ed8557`
- **Author / Date:** rocking (2026-07-07)
- **File:** `csrc/flash_attn_ck/mha_bwd.cpp`
- **Backend:** `rocm`
- **Notes:** AMD ROCm: enables the backward pass on RDNA and adopts the CK unified workspace, extending FlashAttention to AMD consumer GPUs.

## 357. flash-attention — [ROCM] add FLASH_ATTENTION_USE_SYSTEM_AITER flag and commit bump (#2900)

- **Commit:** `9c6d9297e5d43653c2ea5837ed9e0d10f76ed231`
- **Author / Date:** Michael Melesse (2026-09-22)
- **File:** `setup.py`
- **Backend:** `rocm`
- **Notes:** ROCm: adds the FLASH_ATTENTION_USE_SYSTEM_AITER flag so the build can link a system AITER instead of the submodule.

## 358. flash-attention — [ROCm] Bump Triton to >=3.6.0 and aiter submodule (#2614)

- **Commit:** `b02b07e1a10238fe12831b80a8937ed59b1353a5`
- **Author / Date:** Michael Melesse (2026-06-02)
- **File:** `setup.py`
- **Backend:** `rocm`
- **Notes:** ROCm: bumps Triton to >=3.6.0 and the aiter submodule for the AMD backend.

## 359. flash-attention — [ROCm Windows] fix build failed (#2519)

- **Commit:** `495ef79454d54f37eae6067904079d4ac03776b2`
- **Author / Date:** apophis (2026-05-07)
- **File:** `setup.py`
- **Backend:** `rocm`
- **Notes:** ROCm Windows bugfix: fixes the build failure on ROCm under Windows.

## 360. flash-attention — [Triton] Fix graph capture issues and env var (#2620)

- **Commit:** `fefa96a3fa2e4ca26e8d6ed5f5887e0c6380516d`
- **Author / Date:** Michael Melesse (2026-06-03)
- **File:** `setup.py`
- **Backend:** `triton`
- **Notes:** Triton backend bugfix: fixes graph-capture issues and the associated env var, so Triton attention kernels capture into CUDA/HIP graphs correctly.

## 361. flash-attention — [FA2] Keep split-KV block steps and accumulator offsets in 64 bits (#3101)

- **Commit:** `478b5b012f9e2cefb241623142ca04490064b3d2`
- **Author / Date:** 0z5a (2026-11-09)
- **File:** `csrc/flash_attn/src/flash_fwd_kernel.h`
- **Backend:** `cuda`
- **Notes:** FA2 bugfix: keeps split-KV block steps and accumulator offsets in 64-bit, fixing overflow for long contexts.

## 362. flash-attention — [FA3][Bugfix] Compute the backward's fp32 accumulator sizes, strides and block offsets in 64 bits (#3152)

- **Commit:** `68bd095cdd338c5171bccb9c200529f3620b85c9`
- **Author / Date:** Ganxiang Yang (2026-11-17)
- **File:** `hopper/epilogue_bwd.hpp`
- **Backend:** `cuda`
- **Notes:** FA3 bugfix: computes the backward fp32 accumulator sizes, strides and block offsets in 64 bits, avoiding address overflow on large workloads.

## 363. flash-attention — [CuTe, SM100] Fix deadlock in varlen + block-sparse + SplitKV forward (#2761)

- **Commit:** `3fa810570e17bb4354155bdb71d826eca6079208`
- **Author / Date:** Jiaxuan Bai (2026-08-07)
- **File:** `flash_attn/cute/flash_fwd_sm100.py`
- **Backend:** `cuda`
- **Notes:** CuTe/SM100 bugfix: fixes a deadlock in the varlen + block-sparse + SplitKV forward kernel on Blackwell.

## 364. flash-attention — Fix FA3 out-of-bounds reads with empty KV-cache page tables (#3161)

- **Commit:** `aae6770da7dfd2bafd57d2d0ee3d1428b62f4334`
- **Author / Date:** Eric (Fengwei) Zhang (2026-11-14)
- **File:** `hopper/flash_api.cpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes FA3 out-of-bounds reads when the KV-cache page table is empty.

## 365. flash-attention — Add paged-KV block_table bounds check in mha_fwd_kvcache (#2711)

- **Commit:** `77aacb68d194ba9af1010eda5eac3e7c0df8e6f6`
- **Author / Date:** Yunwei Li (2026-07-16)
- **File:** `csrc/flash_attn/flash_api.cpp`
- **Backend:** `cuda`
- **Notes:** Adds a paged-KV block_table bounds check in mha_fwd_kvcache, preventing OOB reads from malformed page tables.

## 366. flash-attention — [CuTe, SM100] Add causal native MXFP8 PV with a BF16 band (#3022)

- **Commit:** `cc7b69d4b67145f3822bd75344e3877eccd3c34e`
- **Author / Date:** Driss Guessous (2026-11-21)
- **File:** `flash_attn/cute/blockscaled_utils.py`
- **Backend:** `cuda`
- **Notes:** CuTe/SM100: adds causal native MXFP8 PV with a BF16 band, a Blackwell native microscaling-FP8 attention path.

## 367. flash-attention — [CuTe, SM80] For FlashAttention 4, extend paged KV support from SM90 to SM80/SM120 (#3060)

- **Commit:** `4b6dee0c070a169a770f2ee3ebc18f2f2a9ed558`
- **Author / Date:** RuQing Xu (2026-11-27)
- **File:** `flash_attn/cute/block_sparse_utils.py`
- **Backend:** `cuda`
- **Notes:** CuTe/FA4: extends paged-KV support from SM90 to SM80 and SM120, bringing paging to Ampere/Ada/consumer-Blackwell.

## 368. flash-attention — [CuTe, SM80/SM120] Support learnable_sink (attention sinks) on Ampere/Ada/consumer-Blackwell (#2752)

- **Commit:** `b0cc5819a5a3da1744d119271a79ed270a8fcf65`
- **Author / Date:** Dmitri Evseev (2026-11-25)
- **File:** `flash_attn/cute/block_sparse_utils.py`
- **Backend:** `cuda`
- **Notes:** CuTe: supports learnable_sink (attention sinks) on Ampere/Ada/consumer Blackwell.

## 369. flash-attention — [CuTe, SM90] Fix wrong dQ in backward for head_dims padded to a non-multiple of 32 (#2896)

- **Commit:** `1d2f23946096487aa561eadb9b299728a44b26b0`
- **Author / Date:** arvin chou (2026-11-30)
- **File:** `flash_attn/cute/config.py`
- **Backend:** `cuda`
- **Notes:** CuTe/SM90 bugfix: fixes wrong dQ in backward for head dims padded to a non-multiple of 32.

## 370. flash-attention — [CuTe][SM90] Fix varlen block-sparse indexing for non-128 KV tiles (#3077)

- **Commit:** `93ae09ece602d5942b99093973ef43ae538656c5`
- **Author / Date:** Zhaoyang Hao (2026-11-30)
- **File:** `flash_attn/cute/flash_fwd_sm90.py`
- **Backend:** `cuda`
- **Notes:** CuTe/SM90 bugfix: fixes varlen block-sparse indexing for non-128 KV tiles.

## 371. flash-attention — [CuTe, SM100] Plan decode split counts for the sliding window, not the KV capacity (#3241)

- **Commit:** `76e6bf06708648f12b39f61e65f99837e19babf3`
- **Author / Date:** Devanshi Jain (2026-11-29)
- **File:** `flash_attn/cute/config.py`
- **Backend:** `cuda`
- **Notes:** CuTe/SM100: plans decode split counts for the sliding window instead of the full KV capacity, reducing wasted CTAs in windowed decode.

## 372. cutlass — Skip CUDA graph PDL tutorial tests on SM80 (#3906)

- **Commit:** `dc6ae46eb5a735a0c2cf96c0b06196caadf8ea31`
- **Author / Date:** Zekun Fan (2026-11-19)
- **File:** `cutlass_cicd/cutedsl/tests/examples.py`
- **Backend:** `cuda`
- **Notes:** Skips the CUDA-graph PDL (programmatic dependent launch) tutorial tests on SM80, since PDL graph capture requires Hopper+; documents the hardware requirement.

## 373. cutlass — Fixed compilation error when using StreamK scheduler + PDL. (#2686)

- **Commit:** `b2ca083d2bb96c41d9b3c5a930637c641f6669bf`
- **Author / Date:** Qi Yuhang (2025-10-22)
- **File:** `include/cutlass/gemm/kernel/sm90_tile_scheduler_stream_k.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes a compilation error when combining the Stream-K scheduler with PDL (programmatic dependent launch).

## 374. cutlass — Fix SM90 beta=1 hang and stream-K launch errors (#2172)

- **Commit:** `6c6b78550e0752309c1f85dc9c1f6e636c8d751c`
- **Author / Date:** Jack Kosaian (2025-03-13)
- **File:** `include/cutlass/gemm/kernel/sm90_gemm_array_tma_warpspecialized_cooperative.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes an SM90 hang with beta=1 and stream-K launch errors — a deadlock/launch bug in the Hopper collective.

## 375. cutlass — [CuTeDSL] Distributed example, using TMA load to access remote memory rank-by-rank, reducing in cta, broadcast result to all ranks by multimem TMA store (#2970)

- **Commit:** `8dbce014737cd2aa2e7ec58a204703645d8139a0`
- **Author / Date:** aragorn-guan (2026-02-11)
- **File:** `examples/python/CuTeDSL/distributed/all_reduce_tma.py`
- **Backend:** `cuda`
- **Notes:** Adds a distributed example that uses TMA loads to read remote peer memory rank-by-rank, reduces within the CTA, and broadcasts via multimem TMA store — GPU-initiated peer/host-device data movement without cudaMemcpy.

## 376. cutlass —  Replace fence proxy to the latest routine code in examples/distributed/all_reduce_tma.py (#3027)

- **Commit:** `f9a5f76b7a4f4298d4ec4039c9ae2a673c9fab93`
- **Author / Date:** aragorn-guan (2026-02-14)
- **File:** `examples/python/CuTeDSL/distributed/all_reduce_tma.py`
- **Backend:** `cuda`
- **Notes:** Replaces the fence-proxy call with the current routine in the all_reduce_tma example, fixing the multicast/membar ordering for NVLS all-reduce.

## 377. cutlass — new example with TMA prefetch feature targeting for DRAM latency bound cases (#2881)

- **Commit:** `3f4c086d09bd1dc55defb955862f333893bbb28b`
- **Author / Date:** questa-quan-wang (2025-12-23)
- **File:** `examples/python/CuTeDSL/blackwell/dense_blockscaled_gemm_persistent_prefetch.py`
- **Backend:** `cuda`
- **Notes:** Adds a TMA-prefetch example targeting DRAM-latency-bound cases, using prefetch to hide memory latency.

## 378. cutlass — Fix out-of-bounds TMA access in wgmma_tma_sm90 tutorial (#2945)

- **Commit:** `0edaa6e47dcc83e7f09576034cc74e3f85c235ae`
- **Author / Date:** Johnsonms (2026-01-22)
- **File:** `examples/cute/tutorial/hopper/wgmma_tma_sm90.cu`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes an out-of-bounds TMA access in the wgmma_tma_sm90 tutorial.

## 379. cutlass — examples/77: one setmaxnreg for fwd warpgroup 3; tcgen05.wait::ld before TMEM stats releases (#3798)

- **Commit:** `87a5dc63939551f910647e4789a8f8f77ad97003`
- **Author / Date:** builtin-pb (2026-11-06)
- **File:** `examples/77_blackwell_fmha/collective/sm100_fmha_fwd_mainloop_tma_warpspecialized.hpp`
- **Backend:** `cuda`
- **Notes:** examples/77: issues one setmaxnreg for forward warpgroup 3 and adds tcgen05.wait::ld before releasing TMEM, fixing a tensor-memory release race on Blackwell.

## 380. cutlass — [examples/93] Wait for the Acc2 tcgen05.ld before releasing TMEM (#3652)

- **Commit:** `99346f98ad0739213bb4113d97963335ddf64118`
- **Author / Date:** Sreeram Vennam (2026-11-06)
- **File:** `examples/93_blackwell_low_latency_gqa/tgv_gqa.cuh`
- **Backend:** `cuda`
- **Notes:** examples/93: waits for the Acc2 tcgen05.ld to complete before releasing TMEM, fixing a use-after-free race on Blackwell tensor memory.

## 381. cutlass — [examples/77] Order each load-warp lane's acquire before the TMA (#3654)

- **Commit:** `76dfbbe5111c95bd1d15d020033d1a6cdc039c38`
- **Author / Date:** Sreeram Vennam (2026-11-06)
- **File:** `examples/77_blackwell_fmha/collective/sm100_fmha_load_tma_warpspecialized.hpp`
- **Backend:** `cuda`
- **Notes:** examples/77: orders each load-warp lane's acquire before the TMA, fixing a synchronization/ordering bug in the Hopper FMHA example.

## 382. cutlass — [SM120] Add ptr-array TMA collective for tensor/token-scaled FP8 grouped GEMM (#3280)

- **Commit:** `0ce648f53f9573b398e4f065a0b65e30463e9fac`
- **Author / Date:** Tyler (2026-06-13)
- **File:** `include/cutlass/gemm/collective/collective_mma.hpp`
- **Backend:** `cuda`
- **Notes:** SM120: adds a pointer-array TMA collective for tensor/token-scaled FP8 grouped GEMM, enabling paged TMA descriptor arrays for MoE on GeForce Blackwell.

## 383. cutlass — Fix SM89 FP8 blockwise swizzle scale indexing (#3394)

- **Commit:** `b50d8fd7196e1c5801c1bd8edf1d64e4bf9add6c`
- **Author / Date:** Yonghyun Gwon (2026-08-06)
- **File:** `include/cutlass/gemm/kernel/gemm_universal_blockwise.h`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes SM89 FP8 blockwise swizzle scale indexing, correcting per-block scale addressing on Ada.

## 384. cutlass — Fix ScaledBasis equality for mismatched bases, add SM120 sparse metadata K assert (#3427)

- **Commit:** `976d0521f0d3f48b2c20466cd0d150b90f1aac36`
- **Author / Date:** David Kogan (2026-08-05)
- **File:** `include/cute/numeric/arithmetic_tuple.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes ScaledBasis equality for mismatched bases and adds an SM120 sparse-metadata divisibility assert.

## 385. cutlass — [Bug Fix]Set NumSplitsM to 1 when TileShapeM < 128 in sm90 fp8 blockwise scaling CollectiveMma (#2965)

- **Commit:** `2fafefb7b9c7e233c1cfb258f38139a6406d1511`
- **Author / Date:** Qi Yuhang (2026-01-23)
- **File:** `include/cutlass/gemm/collective/sm90_mma_array_tma_gmma_ss_warpspecialized_fp8_blockwise_scaling.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: sets NumSplitsM to 1 when TileShapeM < 128 in the SM90 FP8 blockwise-scaling CollectiveMma, fixing split-M addressing.

## 386. cutlass — [Bug Fix]Bypass launch grids for SM120 Kernel with SM90 Mainloop & SM100 TileScheduler (#2865)

- **Commit:** `ebf3165efba92012b4f0eff001bc22d9a4e2af39`
- **Author / Date:** Qi Yuhang (2025-12-18)
- **File:** `include/cutlass/gemm/kernel/sm90_gemm_tma_warpspecialized_cooperative.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: bypasses launch grids for SM120 kernels built with an SM90 mainloop and SM100 tile scheduler, avoiding invalid grid configuration.

## 387. cutlass — Preserve Blackwell example performance across CUDA backends (#3370)

- **Commit:** `c900acd605e907f88b4554d59924893dcc19a3c3`
- **Author / Date:** myu-guo (2026-07-08)
- **File:** `examples/python/CuTeDSL/cute/blackwell/kernel/attention/mamba2_ssd/mamba2_ssd.py`
- **Backend:** `cuda`
- **Notes:** Preserves Blackwell example performance across CUDA backends/driver versions, avoiding regressions from backend changes.

## 388. cutlass — Add compile-time epilogue activation to SM120 CuTe DSL GEMM (#3742)

- **Commit:** `f6eabbda131fd4c29f6d8d6e6e23af01bcc4ac9a`
- **Author / Date:** Charles xu (2026-11-25)
- **File:** `examples/python/CuTeDSL/cute/blackwell_geforce/kernel/dense_gemm/dense_gemm.py`
- **Backend:** `cuda`
- **Notes:** Adds compile-time epilogue activation to the SM120 CuTe DSL GEMM so the epilogue is specialized at build time rather than branched at runtime.

## 389. cutlass — Enable tcgen05 blockscaled ops on Thor SM110 (#3283)

- **Commit:** `becfce08cdb571497ed2c0813a0838e9ab472f47`
- **Author / Date:** xiangg-nv (2026-06-16)
- **File:** `python/CuTeDSL/cutlass/cute/nvgpu/tcgen05/copy.py`
- **Backend:** `cuda`
- **Notes:** Enables tcgen05 block-scaled ops on Thor (SM110), extending Blackwell tensor-core MMA to the automotive/embedded part.

## 390. nccl — Avoid unnecessary CUDA host registration in PXN proxies

- **Commit:** `0768b9eecb99eef4716dbd10a78f95894bab291d`
- **Author / Date:** Maxim Moraru (2026-10-28)
- **File:** `src/transport/net.cc`
- **Backend:** `cuda`
- **Notes:** Avoids unnecessary CUDA host registration (cudaHostRegister) in PXN proxies, cutting pinned-host-memory setup cost and failures in multi-rail proxy paths.

## 391. nccl — GDR: honor cuMem host allocation policy

- **Commit:** `7575e23fc370e9a06d1cfd1f374fe388b104231c`
- **Author / Date:** Sylvain Jeaugey (2026-09-17)
- **File:** `src/include/gdrwrap.h`
- **Backend:** `cuda`
- **Notes:** GDR: honors the cuMem host allocation policy, so GPUDirect RDMA respects the user's unified/managed host-memory allocation settings.

## 392. nccl — p2p: close the imported SHM segment in CE memcpy mode with cuMem

- **Commit:** `066b8d0ca739799610fdf344aef2cb037beebe79`
- **Author / Date:** RunguoLi (2026-09-21)
- **File:** `src/transport/p2p.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: closes the imported SHM segment in CE memcpy mode when using cuMem (VMM), fixing a leaked virtual-memory handle per peer.

## 393. nccl — register: return a NULL handle when skipping a CPU-backed buffer

- **Commit:** `e9de4c61939c7307185aeaa18129fff53a31c1a0`
- **Author / Date:** RunguoLi (2026-09-21)
- **File:** `src/register/register.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: buffer registration returns a NULL handle when skipping a CPU-backed buffer, avoiding invalid device-memory registrations.

## 394. nccl — register: validate and initialize registration handle

- **Commit:** `856e78af20529e4407e044e331265952dc06d424`
- **Author / Date:** Jean-Baptiste BESNARD (2026-10-19)
- **File:** `src/register/register.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: validates and initializes the registration handle for user-buffer registration (symmetric windows).

## 395. nccl — Enable CE batch copies in graph capture

- **Commit:** `2e1c966c447cad3580c994018d3ec51402af3558`
- **Author / Date:** David Addison (2026-07-27)
- **File:** `src/ce_coll.cc`
- **Backend:** `cuda`
- **Notes:** Enables copy-engine (CE) batch copies inside CUDA graph capture, so graph-replayed collectives can use batched DMA copies.

## 396. nccl — graph: cap p2p channels by maxCTAs after rounding to a power of 2

- **Commit:** `36807e4af77a58bdab264038ea4314c63a05eea2`
- **Author / Date:** RunguoLi (2026-09-21)
- **File:** `src/graph/paths.cc`
- **Backend:** `cuda`
- **Notes:** Graph: caps p2p channels by maxCTAs after rounding up to a power of two, fixing over-subscribed graph plans.

## 397. nccl — Tune B200 registered-buffer CTA selection by node count

- **Commit:** `762d1616e4c1312f0660d449f1128aa782191311`
- **Author / Date:** Yuanyuan Li (2026-10-08)
- **File:** `src/transport/nvls.cc`
- **Backend:** `cuda`
- **Notes:** Tuning: selects registered-buffer CTA counts on B200 by node count, improving zero-copy/registered-buffer collective throughput.

## 398. nccl — Add opt-in symmetric AlltoAll LL kernel

- **Commit:** `6c51b6cbc4cec9fc00008e9192f239cd0cd362a2`
- **Author / Date:** Akhil Langer (2026-10-12)
- **File:** `src/channel.cc`
- **Backend:** `cuda`
- **Notes:** Adds an opt-in symmetric AlltoAll LL kernel using NVLink symmetric memory windows.

## 399. nccl — Add cgaClusterSize to the symmetric TUNING INFO

- **Commit:** `ec43da6f6b2d7ee35d7898d66d011c06defb646a`
- **Author / Date:** Kamil Iskra (2026-10-04)
- **File:** `src/enqueue/enqueue.cc`
- **Backend:** `cuda`
- **Notes:** Adds cgaClusterSize to the symmetric tuning info, exposing thread-block-cluster size to the symmetric-kernel tuner.

## 400. nccl — Improve the LL128 performance

- **Commit:** `22ee024746e192098c1b91bb73f30a7ac023ffbc`
- **Author / Date:** Kamil Iskra (2026-10-27)
- **File:** `src/include/nccl_device/impl/flow__ll128_funcs.h`
- **Backend:** `cuda`
- **Notes:** Improves LL128 protocol performance on NVLink.

## 401. nccl — Improve the performance of LL and LL128 ncclFlowBase::process

- **Commit:** `06d94f7bbf424a708d471564e79ad10cd5e09899`
- **Author / Date:** Kamil Iskra (2026-10-27)
- **File:** `src/include/nccl_device/impl/flow__ll128_funcs.h`
- **Backend:** `cuda`
- **Notes:** Improves the performance of the LL and LL128 device-side flow processing.

## 402. nccl — Fix race conditions in net_socket code

- **Commit:** `3c74619cdc157b7e63c13d5a1ba527290198d6ce`
- **Author / Date:** Madeleine Thompson (2026-10-30)
- **File:** `src/transport/net_socket.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes race conditions in the net_socket transport code (socket proxy hangs/corruption).

## 403. nccl — shm: throttle the abort poll in the shared-memory allgather

- **Commit:** `e7b7d38510c2267412ccbe45227c3c937b796e99`
- **Author / Date:** Justus Calvin (2026-09-28)
- **File:** `src/misc/shmutils.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: throttles the abort poll in the shared-memory allgather, avoiding a busy-poll that starved progress.

## 404. nccl — Fix Windows SHM collisions between communicators

- **Commit:** `acc8d06ca7fc736de70636e8cbb3d55e9a96b94a`
- **Author / Date:** Unmesh Deodhar (2026-06-26)
- **File:** `src/os/windows.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes Windows shared-memory collisions between communicators.

## 405. nccl — fix: avoid Windows crash when NCCL_DEBUG_FILE is set

- **Commit:** `9d70ea679b722a7503ebb4d51c24bce9c79340ec`
- **Author / Date:** Unmesh Deodhar (2026-10-15)
- **File:** `src/debug.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: avoids a Windows crash when NCCL_DEBUG_FILE is set.

## 406. nccl — Fix Windows Arm64 compilation

- **Commit:** `d884e79c78c7e27c79750a63c5ee8e577eb22fa8`
- **Author / Date:** Jay Skrobola (2026-10-19)
- **File:** `src/graph/xml.cc`
- **Backend:** `cpu`
- **Notes:** Fixes Windows Arm64 compilation, enabling NCCL builds on ARM Windows hosts.

## 407. nccl — graph/search: skip GPU scoring when an NVSwitch is present

- **Commit:** `5bd23c9622dbf118c6624ab7aa56fe7f0f74dca1`
- **Author / Date:** Justus Calvin (2026-09-03)
- **File:** `src/graph/search.cc`
- **Backend:** `cuda`
- **Notes:** Graph search: skips GPU link scoring when an NVSwitch is present, speeding topology detection.

## 408. rccl — applying the changes from net_ib.cc to rocm_net_ib.cc  to ensure DMABUF-disabled configurations are respected. (#2152)

- **Commit:** `3d4813d99196bb349eccd50a925e2addc8f1622c`
- **Author / Date:** mberenjk (2026-01-21)
- **File:** `src/transport/net_ib_rocm.cc`
- **Backend:** `rocm`
- **Notes:** Applies the net_ib.cc changes to rocm_net_ib.cc so DMABUF-disabled configurations are respected on the ROCm IB transport.

## 409. rccl — Adding a check to respect DMABUF being disabled by the user (#2076)

- **Commit:** `9a443f305499e768095c4deabce075c5ad7927d5`
- **Author / Date:** mberenjk (2026-01-21)
- **File:** `src/include/net.h`
- **Backend:** `rocm`
- **Notes:** Adds a check to respect the user disabling DMABUF, falling back to non-DMA-BUF memory import for GPU buffers on ROCm.

## 410. rccl — [DEVICE] Switch to amd-smi from rocm-smi (#1759)

- **Commit:** `cd745b1f4b940aadf6c215ccbaa0f4a9a140ed09`
- **Author / Date:** Nilesh M Negi (2026-01-21)
- **File:** `src/misc/rocm_smi_wrap.cc`
- **Backend:** `rocm`
- **Notes:** [DEVICE] Switches topology/health queries from rocm-smi to amd-smi for ROCm device detection.

## 411. rccl — fix bug in reduce kernel bfloat16 for ROCm >= 6.0 (#2139)

- **Commit:** `fa366ac03fbd0e965ed0877b1db816b02a2eb19f`
- **Author / Date:** prasanna-amd (2026-01-20)
- **File:** `src/device/reduce_kernel.h`
- **Backend:** `rocm`
- **Notes:** Fixes a bug in the bfloat16 reduce kernel for ROCm >= 6.0 (HIP bf16 intrinsic change), correcting all-reduce numerics on AMD.

## 412. rccl — GDA support for alltoall via rocshmem integration (#2099)

- **Commit:** `27648b09008521e7ce2a3defd20152d3cce54c86`
- **Author / Date:** Nusrat Islam (2026-01-09)
- **File:** `src/init.cc`
- **Backend:** `rocm`
- **Notes:** Adds GPUDirect Async (GDA) support for AllToAll via rocSHMEM integration, a ROCm-native device-initiated communication path.

## 413. rccl — Add check for P2pPolicy for rocm-ib (#2122)

- **Commit:** `d0d00c33ee70e808eb693816095f5234b7797faf`
- **Author / Date:** Karthikeyan Arumugam (2026-01-09)
- **File:** `src/transport/net.cc`
- **Backend:** `rocm`
- **Notes:** Adds a P2P-policy check for the ROCm IB transport so peer-to-peer fallback is honored.

## 414. rccl — [NAVI3X] [MI308X] Fix UT hangs and failures for ROCm RCCL builds (#2124)

- **Commit:** `e905d52fc0125eb5a73a03cf86d64baec9211070`
- **Author / Date:** Kapil S. Pawar (2026-01-08)
- **File:** `toolchain-linux.cmake`
- **Backend:** `rocm`
- **Notes:** Fixes unit-test hangs and failures for Navi3X/MI308X ROCm RCCL builds.

## 415. rccl — Navi4 LL enablement and tuning (#2095)

- **Commit:** `9545ae04b2c0b4c0590b5f0be4ae65a034ead317`
- **Author / Date:** Avinash (2026-01-05)
- **File:** `src/enqueue.cc`
- **Backend:** `rocm`
- **Notes:** Enables and tunes the LL (low-latency) protocol for Navi4 (RDNA4 / gfx12), bringing RCCL latency-optimal kernels to AMD consumer GPUs.

## 416. rccl — gfx950: restrict maxChannels to 48 for multi-node collectives (#2116)

- **Commit:** `f756aa9add28d7d751453d9ff635919128830ff2`
- **Author / Date:** Nusrat Islam (2025-12-31)
- **File:** `src/enqueue.cc`
- **Backend:** `rocm`
- **Notes:** gfx950 (MI355X): restricts maxChannels to 48 for multi-node collectives, fixing a channel over-allocation performance problem.

## 417. rccl — Virtual device enablement ( Minimal changes ) (#2110)

- **Commit:** `6f62165369459e32fee4d04bcd3761ef160db71f`
- **Author / Date:** Avinash (2025-12-25)
- **File:** `src/graph/topo.cc`
- **Backend:** `rocm`
- **Notes:** Enables virtual-device support (minimal changes) so RCCL can operate on AMD vGPU/sliced devices.

## 418. rccl — Add support for AMD AINIC within RCCL default internal network plugin. (#2078)

- **Commit:** `9f4651f20fedcae9f57a96d8f5b2b0d65ab1bbcf`
- **Author / Date:** Karthikeyan Arumugam (2025-12-23)
- **File:** `src/transport/net_ib_rocm.cc`
- **Backend:** `rocm`
- **Notes:** Adds support for AMD AINIC in the RCCL default internal network plugin, wiring AMD's AI NIC into the ROCm transport layer.

## 419. rccl — Tuning: fixed out-of-bound access

- **Commit:** `dea50b5e1121ca638f495bd16c8d69243997fbaf`
- **Author / Date:** alexander-sannikov (2025-12-08)
- **File:** `src/graph/tuning.cc`
- **Backend:** `rocm`
- **Notes:** Bugfix: fixes an out-of-bounds access in the tuning correction-factor tables.

## 420. rccl — Adding tuning conf file for CU reduction for AR, AG, and RS with under-subscribed number of GPUs per node (#2102)

- **Commit:** `f0e7e8745f7f783c45d0501e1258fe3914a3d519`
- **Author / Date:** Pedram Alizadeh (2025-12-17)
- **File:** `ext-tuner/example/subset_gpus_nccl_cu_tuning.conf`
- **Backend:** `rocm`
- **Notes:** Adds a tuning conf that reduces compute units for AllReduce/AllGather/ReduceScatter when fewer GPUs per node than SMs are available.

## 421. rccl — Keep P2P self-copy for batched ops to prevent >32N hang. (#2108)

- **Commit:** `596567ff959d330e38b0f4ca3079557bbe98676b`
- **Author / Date:** Mustafa Abduljabbar (2025-12-16)
- **File:** `src/enqueue.cc`
- **Backend:** `rocm`
- **Notes:** Keeps the P2P self-copy for batched operations to prevent a hang when more than 32*N operations are batched — an AMD P2B/CE hang fix.

## 422. rccl — Remove node-count and threshold restrictions from p2p-batching (#2077)

- **Commit:** `7c1049d2a4409ccff0f87d704a64e1e7a326722f`
- **Author / Date:** isaki001 (2025-12-15)
- **File:** `src/device/common.h`
- **Backend:** `rocm`
- **Notes:** Removes node-count and threshold restrictions from P2P batching so ROCm copy-engine batching applies more broadly.

## 423. rccl — Add fix for WarpSpeed auto mode (#2104)

- **Commit:** `5787c960fc088c419a1e1c26b0be8b895df933b4`
- **Author / Date:** Mustafa Abduljabbar (2025-12-12)
- **File:** `src/rccl_wrap.cc`
- **Backend:** `rocm`
- **Notes:** Adds a fix for WarpSpeed auto mode (AMD adaptive bandwidth control) in transport tuning.

## 424. rccl — Fix rccl test suite to use hip_bf16.h instead of hip_bfloat16.h for the __bf16 intrinsic (#2082)

- **Commit:** `cc6e259a0208c380d21cf2e7636714720f1263f4`
- **Author / Date:** Atul Kulkarni (2025-12-04)
- **File:** `test/common/CollectiveArgs.cpp`
- **Backend:** `rocm`
- **Notes:** Fixes the RCCL test suite to use hip_bf16.h instead of hip_bfloat16.h for the __bf16 intrinsic on newer ROCm.

## 425. rccl — Fix broken build due to ncclCudaCalloc change (#2135)

- **Commit:** `11e0f4445eb77ce8dee792927234337dd2450999`
- **Author / Date:** Wenkai Du (2026-01-09)
- **File:** `src/init.cc`
- **Backend:** `rocm`
- **Notes:** Fixes a broken build caused by the ncclCudaCalloc (device allocation wrapper) change.

## 426. rccl — fix potential segfaults due to use after malloc fails (#2137)

- **Commit:** `4a32ec2501b9d52e1c6b41a646a4b2d917d54138`
- **Author / Date:** prasanna-amd (2026-01-20)
- **File:** `ext-profiler/example/plugin.cc`
- **Backend:** `rocm`
- **Notes:** Fixes potential segfaults from use-after-failed-malloc in the allocation paths.

## 427. deep-ep — Support cuMem API in cross process shared memory management (#217)

- **Commit:** `9249c25796320441ffd5a41293365e6d7cdc8df9`
- **Author / Date:** fzyzcjy (2025-11-04)
- **File:** `csrc/deep_ep.cpp`
- **Backend:** `cuda`
- **Notes:** Supports the cuMem (CUDA VMM) API for cross-process shared-memory management, replacing cudaIpcMemHandle-style allocation with reserve/map imports.

## 428. deep-ep — Enable CUDA Graph for internode dispatch (#438)

- **Commit:** `92fe2deaec24bc92ebd9de276daa6ca9ed602ed4`
- **Author / Date:** yifeizhang-c (2025-11-05)
- **File:** `csrc/deep_ep.cpp`
- **Backend:** `cuda`
- **Notes:** Enables CUDA Graph capture for the internode dispatch kernel, removing launch overhead from expert-parallel dispatch.

## 429. deep-ep — Support CUDA graph for intranode normal kernels (#203)

- **Commit:** `a8299ca7c2dba3ad89bd74bece42c513df6b0dcb`
- **Author / Date:** Chenggang Zhao (2025-06-11)
- **File:** `csrc/kernels/api.cuh`
- **Backend:** `cuda`
- **Notes:** Supports CUDA graphs for the intranode normal (NVLink) kernels so fused dispatch/combine replays without per-call launches.

## 430. deep-ep — fix: add system-scope release before the GIN barrier when scaleup spans NVLink and RDMA (#715)

- **Commit:** `11d1cab604bba8ebe15022be44e09c22a659c857`
- **Author / Date:** Yanfu (2026-08-04)
- **File:** `deep_ep/include/deep_ep/common/comm.cuh`
- **Backend:** `cuda`
- **Notes:** Adds a system-scope release before the GIN barrier when scale-up spans both NVLink and RDMA, fixing a memory-ordering bug on cross-domain transfers.

## 431. deep-ep — fix hang due to small rdma_chunk_size (#317)

- **Commit:** `d72817eb05c4e7f425972a2c364b11c13da83907`
- **Author / Date:** Zhiyi Hu (2025-07-21)
- **File:** `csrc/kernels/internode.cu`
- **Backend:** `cuda`
- **Notes:** Fixes a hang caused by a too-small rdma_chunk_size in the low-latency RDMA path.

## 432. deep-ep — Fix for data error and kernel hung because of inflight rdma channel head update (#310)

- **Commit:** `e6012370b01a86e821ace99193f5d912b3f66d06`
- **Author / Date:** Shangyan Zhou (2025-07-18)
- **File:** `csrc/kernels/internode.cu`
- **Backend:** `cuda`
- **Notes:** Fixes a data error and kernel hang caused by the in-flight RDMA channel head update (IBGDA queue race).

## 433. deep-ep — third-party: Add CPU-assisted IBGDA support

- **Commit:** `aa3187efc0726bc1540b5258d5d9c784c30f5654`
- **Author / Date:** Seth Howell (2025-07-11)
- **File:** `csrc/kernels/ibgda_device.cuh`
- **Backend:** `cuda`
- **Notes:** Adds CPU-assisted IBGDA support, letting the host doorbell/RDMA posting path work without GPU-initiated NIC access.

## 434. deep-ep — ibgda: support non-bond dual-port environments

- **Commit:** `898269fa06b743353240f1fc17a4cca9bbf487a9`
- **Author / Date:** Shangyan Zhou (2025-07-11)
- **File:** `csrc/kernels/ibgda_device.cuh`
- **Backend:** `cuda`
- **Notes:** IBGDA: supports non-bonded dual-port InfiniBand environments, broadening the RDMA transport topology.

## 435. deep-ep — add DeepEP_multi_port_nobond ibgda support

- **Commit:** `3571a927a342e1cb584f4cb6705a1396c4446f5e`
- **Author / Date:** liuhe (2025-07-09)
- **File:** `csrc/kernels/ibgda_device.cuh`
- **Backend:** `cuda`
- **Notes:** Adds DeepEP multi-port, non-bonded IBGDA support so both ports of a dual-port RDMA NIC can be used without link aggregation.

## 436. deep-ep — Fix the address of dispatch_rdma_recv_count_buffer to avoid cleaning after each change in hidden_size/token_num. (#313)

- **Commit:** `42253d084685fc7c265e98b1be782566f0cfac1f`
- **Author / Date:** Void (2025-07-29)
- **File:** `csrc/config.hpp`
- **Backend:** `cuda`
- **Notes:** Fixes the address of dispatch_rdma_recv_count_buffer so it is not cleared when hidden_size/token_num changes.

## 437. deep-ep — [Feature] Add Elasticity Support to DeepEP for Fault-Tolerant EP Inference (#370)

- **Commit:** `c475ec6d0283d1be3393a0eb1f0519565ff6e706`
- **Author / Date:** jammy-_- (2025-09-25)
- **File:** `csrc/deep_ep.cpp`
- **Backend:** `cuda`
- **Notes:** Adds elasticity support for fault-tolerant expert-parallel inference (rank join/leave without full re-init).

## 438. deep-ep — fix(setup): resolve real NVSHMEM/NCCL SO names for pip-wheel installs (#627)

- **Commit:** `723716fc11ee44cbd87035fe9c3a360feca33528`
- **Author / Date:** MayDomine (2026-05-22)
- **File:** `setup.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: resolves the real NVSHMEM/NCCL shared-object names for pip-wheel installs so JIT builds link correctly.

## 439. deep-ep — Nvshmem 3 5 runtime fixes (#564)

- **Commit:** `29d31c095796f3c8ece47ee9cdcc167051bbeed9`
- **Author / Date:** seth-howell (2026-01-19)
- **File:** `csrc/kernels/configs.cuh`
- **Backend:** `cuda`
- **Notes:** NVSHMEM 3.5 runtime fixes for the internode low-latency kernels.

## 440. deep-ep — Fix SM90 compatibility (#178)

- **Commit:** `60d44037a702f651a6e18bd4aea65ed8409051c2`
- **Author / Date:** Chenggang Zhao (2026-07-09)
- **File:** `deep_ep/include/deep_ep/common/ptx.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes SM90 (Hopper) compatibility of the kernels/build.

## 441. deep-ep — Check `QP_DEPTH` for low latency kernels. (#430)

- **Commit:** `d981409565a997e1b19e0322f52f257a4149cee4`
- **Author / Date:** Shangyan Zhou (2025-09-25)
- **File:** `deep_ep/buffer.py`
- **Backend:** `cuda`
- **Notes:** Checks QP_DEPTH for the low-latency RDMA kernels to avoid over-subscribing queue pairs.

## 442. deep-ep — Fix OOB (#454)

- **Commit:** `4623c67c482ab917427d1a66a9a02bdb1095f9db`
- **Author / Date:** Chenggang Zhao (2025-10-15)
- **File:** `csrc/deep_ep.cpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes an out-of-bounds access in the dispatch/combine kernels.

## 443. deep-ep — Fix bar.sync

- **Commit:** `1d3963d28921be1efda07ea156b16e7e3614e9f6`
- **Author / Date:** Shangyan Zhou (2025-09-11)
- **File:** `csrc/kernels/internode.cu`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes an incorrect bar.sync (barrier participant count) in the fused kernels.

## 444. deep-ep — Support EP48/96 for internode kernels and update some config. (#421)

- **Commit:** `c939644ce0b44426a98f77adaa55ea4c632ea043`
- **Author / Date:** Shangyan Zhou (2025-09-22)
- **File:** `csrc/kernels/launch.cuh`
- **Backend:** `cuda`
- **Notes:** Supports EP48/EP96 configurations for the internode kernels, scaling expert parallelism across more ranks.

## 445. thunderkittens — Add SM107 support and Vera Rubin FP8/NVFP4 GEMMs

- **Commit:** `f6e16dcc7faeae7b55ccba95fae43590dd61f084`
- **Author / Date:** Dylan Lim (2026-09-10)
- **File:** `include/common/base_types.cuh`
- **Backend:** `cuda`
- **Notes:** Adds SM107 support plus Vera Rubin FP8/NVFP4 GEMM kernels, targeting NVIDIA's next-gen Rubin architecture.

## 446. thunderkittens — Add FP8-output and FP4-output Vera Rubin GEMMs

- **Commit:** `5e4d4a5ef9280c0fdf9ebdb92ca392e03dfafe15`
- **Author / Date:** Dylan Lim (2026-09-12)
- **File:** `include/ops/group/memory/tile/tensor_to_register.cuh`
- **Backend:** `cuda`
- **Notes:** Adds FP8-output and FP4-output Vera Rubin GEMMs, extending low-precision accumulation paths.

## 447. thunderkittens — Add initial support for SM120

- **Commit:** `d60dc3259b1c347c98796d569097041c6d4e8ef6`
- **Author / Date:** Stuart Sul (2026-05-09)
- **File:** `include/common/base_types.cuh`
- **Backend:** `cuda`
- **Notes:** Adds initial SM120 (GeForce Blackwell) support to the tile primitives.

## 448. thunderkittens — Ban bare `char` as TK element type to support ARM CPUs

- **Commit:** `02e9acbd8c330564357a9e2df929e938ac67d6d0`
- **Author / Date:** Stuart Sul (2026-06-15)
- **File:** `include/common/base_types.cuh`
- **Backend:** `cpu`
- **Notes:** Bans bare `char` as a kitten element type to support ARM CPUs, where char is unsigned and breaks the assumed numeric semantics.

## 449. thunderkittens — Allow pinned memory

- **Commit:** `41f4c2a7e4246911e4ed2b7ced8ea13bfd295e7f`
- **Author / Date:** Stuart Sul (2026-05-11)
- **File:** `include/pyutils/torchutils.cuh`
- **Backend:** `cuda`
- **Notes:** Allows pinned host memory in the allocation path, so host-side buffers used for H2D staging can be pinned (cudaMallocHost/cudaHostRegister).

## 450. thunderkittens — Add KITTENS_NO_HOST flag for JIT compilation use case

- **Commit:** `d6553cbde0ca191e8c86cbd766eb6df0fabdc648`
- **Author / Date:** Stuart Sul (2026-03-17)
- **File:** `include/common/util.cuh`
- **Backend:** `cuda`
- **Notes:** Adds the KITTENS_NO_HOST flag for JIT-compilation use cases, separating device-only from host-side headers.

## 451. thunderkittens — Fix alignment for NVRTC compilation on CUDA 13

- **Commit:** `0230013a72b51338a137b50f69538ec69d4d4675`
- **Author / Date:** Stuart Sul (2026-08-18)
- **File:** `include/kittens.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes struct alignment for NVRTC compilation under CUDA 13.

## 452. thunderkittens — Fix compiler ordering around mbarrier waits

- **Commit:** `b62aa1528b62918ade5910f8677f1576a0b8af1a`
- **Author / Date:** Dylan Lim (2026-09-10)
- **File:** `include/ops/group/util/sync.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes compiler ordering around mbarrier waits — a memory-ordering bug that could let loads be hoisted above the barrier.

## 453. thunderkittens — Fix 4D TMA cache hint operand index

- **Commit:** `5465bcedb0b929cc7a1f2950aefa23ccdd77853b`
- **Author / Date:** nashbrown (2026-08-25)
- **File:** `include/ops/thread/memory/tile/tma.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes the 4D TMA cache-hint operand index, correcting a TMA descriptor field for 4-dimensional tensors.

## 454. thunderkittens — Prefetch TMA descriptors

- **Commit:** `7c60e09125b624cee4f4f2dc40f8f84141827222`
- **Author / Date:** Stuart Sul (2026-02-02)
- **File:** `kernels/gemm/mxfp8_b200/mxfp8_b200_gemm.cu`
- **Backend:** `cuda`
- **Notes:** Prefetches TMA descriptors to hide descriptor-fetch latency at kernel start.

## 455. thunderkittens — Add generic non-tensor TMA transfers

- **Commit:** `ee78e1df719b211b78afb85f1e77b50c6b4e54cc`
- **Author / Date:** Stuart Sul (2026-02-02)
- **File:** `include/ops/group/util/tma.cuh`
- **Backend:** `cuda`
- **Notes:** Adds generic non-tensor TMA transfers for copies that do not fit the tensor-map path.

## 456. thunderkittens — Add non-aligned cluster synchronization primitives

- **Commit:** `82628bee3210490bd4c3e9d531a6d8240497e522`
- **Author / Date:** Stuart Sul (2026-01-31)
- **File:** `include/ops/group/group.cuh`
- **Backend:** `cuda`
- **Notes:** Adds non-aligned cluster synchronization primitives, allowing thread-block clusters whose sizes are not a power of two.

## 457. thunderkittens — Use persistent kernel for short sequence lengths (<=4096) in causal MHA (#186)

- **Commit:** `e92bb1c065b6148f3979f320b9f67dbe8eec516e`
- **Author / Date:** nashbrown (2026-03-24)
- **File:** `kernels/attention/bf16_b300_mha_causal/bf16_b300_mha_causal.cu`
- **Backend:** `cuda`
- **Notes:** Uses a persistent kernel for short sequence lengths (<=4096) in causal MHA, avoiding repeated launch/setup overhead.

## 458. thunderkittens — Only enable cluster_dims on blackwell for 2-CTA matmul; on Hopper this is unneeded and kills perf (up to -100 TFLOPs)

- **Commit:** `909d64bee3bd4e52b5e35e8c53d5423b47cb7524`
- **Author / Date:** Stuart Sul (2025-10-09)
- **File:** `prototype/lcf/lcf.cuh`
- **Backend:** `cuda`
- **Notes:** Only enables cluster_dims on Blackwell for 2-CTA matmul; on Hopper it is unneeded and cost up to 100 TFLOPs — a perf-regression fix.

## 459. thunderkittens — Add SM90 INT8 GEMM kernel

- **Commit:** `9375665b74f8cfd15ae7b093d0b4ec36f4ab4c4f`
- **Author / Date:** Stuart Sul (2026-05-09)
- **File:** `kernels/gemm/int8_h100/int8_h100_gemm.cu`
- **Backend:** `cuda`
- **Notes:** Adds an SM90 INT8 GEMM kernel.

## 460. thunderkittens — Add INT8 support for Hopper wgmma

- **Commit:** `fc6b1e18d91cfe46f99e4af22f00c52101580482`
- **Author / Date:** Stuart Sul (2026-05-09)
- **File:** `include/ops/thread/util/util.cuh`
- **Backend:** `cuda`
- **Notes:** Adds INT8 support for Hopper wgmma instructions.

## 461. thunderkittens — Make Hopper-compatible

- **Commit:** `d5f5b4df279900492679c145e93531a1863ce82d`
- **Author / Date:** Stuart Sul (2026-01-13)
- **File:** `kernels/gemm/common.cuh`
- **Backend:** `cuda`
- **Notes:** Makes the kernels Hopper (SM90) compatible after the Blackwell-first rewrite.

## 462. thunderkittens — Use the newer FlashAttention 4 API for both Hopper and Blackwell

- **Commit:** `55fee06edd1f13e876238436ef7d35e6f5597d7f`
- **Author / Date:** Stuart Sul (2026-04-07)
- **File:** `kernels/parallel/ring_attn/benchmark.py`
- **Backend:** `cuda`
- **Notes:** Uses the newer FlashAttention-4 API for both Hopper and Blackwell, unifying the attention kernel interface.

## 463. thunderkittens — add educational Blackwell series

- **Commit:** `a08c28aad5aca73bd0268aefefbf9c291b7fbe54`
- **Author / Date:** Stuart Sul (2026-02-07)
- **File:** `kernels/gemm/educational_b200/launch.cu`
- **Backend:** `cuda`
- **Notes:** Adds an educational Blackwell kernel series (progressive examples of the tcgen05/TMA pipeline).

## 464. cuda-tile — [Release] CUDA Tile IR 13.1 - Initial open-source release

- **Commit:** `0a78d51e5c57196011120d9d38797fbbc6e7d22a`
- **Author / Date:** Diego Caballero (2025-12-17)
- **File:** `test/Dialect/CudaTile/ops.mlir`
- **Backend:** `cuda`
- **Notes:** Initial open-source release of CUDA Tile IR 13.1, NVIDIA's tile-level intermediate representation/dialect (built on LLVM/MLIR) for writing GPU kernels without CUDA SIMT code.

## 465. cuda-tile — [Release] CUDA Tile IR 13.1.6

- **Commit:** `9d5be8a17a69f2fba2d46a38b8bc635add57af9c`
- **Author / Date:** Brunno Goldstein (2026-02-23)
- **File:** `lib/Dialect/CudaTile/IR/CudaTile.cpp`
- **Backend:** `cuda`
- **Notes:** CUDA Tile IR 13.1.6 release — dialect ops, verifier and Python bindings for tile-level GPU programming.

## 466. cuda-tile — [Release] CUDA Tile IR 13.2.0

- **Commit:** `0859212ad19f71133a9b940c05323286cbf28a05`
- **Author / Date:** Diego Caballero (2026-03-04)
- **File:** `test/Dialect/CudaTile/ops.mlir`
- **Backend:** `cuda`
- **Notes:** CUDA Tile IR 13.2.0 release.

## 467. cuda-tile — [Release] CUDA Tile IR 13.3.0

- **Commit:** `2e5ccba66fb3afdba34b26cf358418283027c248`
- **Author / Date:** Diego Caballero (2026-05-27)
- **File:** `test/Dialect/CudaTile/ops.mlir`
- **Backend:** `cuda`
- **Notes:** CUDA Tile IR 13.3.0 release.

## 468. cuda-tile — [Release] CUDA Tile IR 13.4.0

- **Commit:** `7e8e2e68fa219716103824c01f7303367cf7df8d`
- **Author / Date:** Diego Caballero (2026-09-10)
- **File:** `test/Dialect/CudaTile/ops.mlir`
- **Backend:** `cuda`
- **Notes:** CUDA Tile IR 13.4.0 release.

## 469. cuda-tile — [Release] CUDA Tile IR 13.5.0

- **Commit:** `25732e3308abd43c0aa9007a7b3b012598bbcf15`
- **Author / Date:** Diego Caballero (2026-11-06)
- **File:** `test/Dialect/CudaTile/ops.mlir`
- **Backend:** `cuda`
- **Notes:** CUDA Tile IR 13.5.0 release, the current CUDA-toolkit-aligned version of the tile dialect.

## 470. cuda-tile — Remove Nvidia proprietary license

- **Commit:** `802d9378800a3b7c9f88875206e84b2746d6991b`
- **Author / Date:** Diego Caballero (2025-12-20)
- **File:** `cmake/IncludeCompilerChecks.cmake`
- **Backend:** `cuda`
- **Notes:** Replaces the NVIDIA proprietary license header, unblocking redistribution of the tile IR sources.

## 471. cuda-tile — [LLVM-FIX] Breaking commit d6a4b2ad0b90 - 2026-11-03

- **Commit:** `0192668c0315a21013846641dfaa369aa53ed8a3`
- **Author / Date:** Diego Caballero (2026-11-03)
- **File:** `cmake/IncludeLLVM.cmake`
- **Backend:** `cuda`
- **Notes:** Keeps the tile dialect building against upstream LLVM after a breaking LLVM change (d6a4b2ad0b90) — the project tracks LLVM as an external project.

## 472. cuda-tile — [LLVM-FIX] Breaking commit 34eb59dd4bb2 - 2026-02-11

- **Commit:** `2d2039a8d84d9a068cfdd143e8af35965721f704`
- **Author / Date:** Diego Caballero (2026-02-11)
- **File:** `lib/Bytecode/Reader/BytecodeReader.cpp`
- **Backend:** `cuda`
- **Notes:** Another upstream-LLVM breaking-commit compatibility fix, showing the dialect's dependence on LLVM/MLIR core APIs.

## 473. megakernels — initial commit

- **Commit:** `f1983a87325f3175989e7b118d9d7d7918c0a19a`
- **Author / Date:** Jordan Juravsky (2025-05-27)
- **File:** `include/noop.cuh`
- **Backend:** `cuda`
- **Notes:** Initial commit: a whole-model Llama inference megakernel built on ThunderKittens. Implements a persistent on-device kernel with controller/consumer/loader/storer roles and instruction queues (dispatch.py), so the entire transformer forward pass runs as one kernel launch and avoids CUDA launch/sync overhead entirely.

## 474. megakernels — allowing gpu target to be set with env var

- **Commit:** `d94e12c8fcb009bd66b7eb5dddf15bef56c144d3`
- **Author / Date:** Jordan Juravsky (2025-05-28)
- **File:** `demos/low-latency-llama/Makefile`
- **Backend:** `cuda`
- **Notes:** Allows the GPU target (compute capability) to be set via an environment variable instead of a hard-coded architecture flag, so the megakernel can be built for different GPU generations.

## 475. megakernels — llama repl, generator bugfixes

- **Commit:** `7726693251ed9f18a56130be532b6c4032192d94`
- **Author / Date:** Jordan Juravsky (2025-05-28)
- **File:** `megakernels/generators.py`
- **Backend:** `cuda`
- **Notes:** Fixes bugs in the llama REPL and the token generator inside the megakernel harness (correctness fixes for the fused decoding loop).

## 476. megakernels — diff testing improvements

- **Commit:** `ff372b158df616f04a3234da985a84233c0f0ea6`
- **Author / Date:** Jordan Juravsky (2025-05-28)
- **File:** `megakernels/instructions.py`
- **Backend:** `cuda`
- **Notes:** Improves the differential testing harness that compares megakernel output against reference PyTorch execution, the project's main kernel-correctness check.

## 477. deep-gemm — Fix mega_mhc split barriers under CUDA graph replay (#478)

- **Commit:** `5081f8513af57e61696de4f4f04b0e707ffb503e`
- **Author / Date:** LightSeek Foundation (2026-10-19)
- **File:** `deep_gemm/include/deep_gemm/impls/sm100_mega_mhc.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes mega_mhc split barriers breaking under CUDA graph replay — the split-barrier state was not replay-safe, so graphed MoE kernels deadlocked/produced wrong results.

## 478. deep-gemm — Fix a race condition where in-flight tensormaps are updated in-place (#343)

- **Commit:** `1f6f3f378920ccb5cc036ef43eb3f5972e921713`
- **Author / Date:** Ivan Komarov (2026-07-06)
- **File:** `deep_gemm/include/deep_gemm/impls/sm90_fp8_gemm_1d1d.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes a race where in-flight TMA tensormaps were updated in place, which could corrupt a descriptor another CTA was still reading.

## 479. deep-gemm — Fix sync issue of TMEM alloc/dealloc (#292)

- **Commit:** `d30fc36c8f229f4f873b90a492f6e19e6e610923`
- **Author / Date:** Ray Wang (2026-03-22)
- **File:** `deep_gemm/include/deep_gemm/impls/sm100_bf16_gemm.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes a synchronization issue in tensor-memory (TMEM) alloc/dealloc on SM100, preventing use of freed accumulator memory between warpgroups.

## 480. deep-gemm — Fix a sync issue in SM100 MQA logits (#285)

- **Commit:** `477618cd51baffca09c4b0b87e97c03fe827ef03`
- **Author / Date:** Ray Wang (2026-02-03)
- **File:** `deep_gemm/include/deep_gemm/impls/sm100_fp8_mqa_logits.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes a sync issue in the SM100 MQA logits kernel.

## 481. deep-gemm — Fix Mega MoE task info slot release ordering (#441)

- **Commit:** `78b69000794d0937b47ae3387eff7663410264d1`
- **Author / Date:** Zhean Xu (2026-09-14)
- **File:** `deep_gemm/include/deep_gemm/ptx/ld_st.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes Mega MoE task-info slot release ordering, a race in the persistent megakernel's work queue.

## 482. deep-gemm — [Public release 26/04] Introducing Mega MoE, FP4 Indexer and other features/fixes (#304)

- **Commit:** `7f2a703ed51ac1f7af07f5e1453b2d3267d37d50`
- **Author / Date:** Chenggang Zhao (2026-04-17)
- **File:** `csrc/indexing/main.cu`
- **Backend:** `cuda`
- **Notes:** Introduces Mega MoE (a fully fused MoE megakernel) and an FP4 Indexer for the retrieval/attention selection path.

## 483. deep-gemm — Update FP8 epilogues and paged sparse MQA alignment (#471)

- **Commit:** `1fc9c66975ee322d628b3288534ca0e9ce12a64d`
- **Author / Date:** Chenggang Zhao (2026-10-14)
- **File:** `csrc/apis/attention.hpp`
- **Backend:** `cuda`
- **Notes:** Updates FP8 epilogues and paged sparse MQA alignment, refining the Blackwell FP8 GEMM epilogue and page-table alignment.

## 484. deep-gemm — Add SM100 kernels (#201)

- **Commit:** `59f2c07cf28fa2bdc09e495d1c8da8141120eab4`
- **Author / Date:** Simon Mo (2025-09-29)
- **File:** `csrc/apis/attention.hpp`
- **Backend:** `cuda`
- **Notes:** Adds SM100 (Blackwell) tcgen05-based GEMM kernels with UMMA, TMEM accumulators and 2-CTA cluster support.

## 485. deep-gemm — Add SM90 kernels (#200)

- **Commit:** `80ceeb2c76436e3e2c0ffd1dedcc187e0fc20930`
- **Author / Date:** Chenggang Zhao (2025-09-29)
- **File:** `csrc/apis/attention.hpp`
- **Backend:** `cuda`
- **Notes:** Adds SM90 (Hopper) WGMMA/TMA GEMM kernels to the library.

## 486. deep-gemm — Fix TMA multicast bugs

- **Commit:** `b4ecf9c3ffbb571b691f24a3b7661edd475565b1`
- **Author / Date:** Chenggang Zhao (2025-04-07)
- **File:** `deep_gemm/jit_kernels/gemm.py`
- **Backend:** `cuda`
- **Notes:** Fixes TMA multicast bugs in the producer warpgroup, correcting broadcast loads shared across a CTA cluster.

## 487. deep-gemm — Support TMA multicast on B with m_grouped_gemm_contiguous. (#88)

- **Commit:** `891f35adf508bdc46b9becfb4883712d60788dc6`
- **Author / Date:** yukuai26 (2025-04-21)
- **File:** `deep_gemm/include/deep_gemm/fp8_gemm.cuh`
- **Backend:** `cuda`
- **Notes:** Supports TMA multicast of operand B in m_grouped_gemm_contiguous, reducing DRAM traffic for grouped MoE GEMMs.

## 488. deep-gemm — Performance: BlockTile 256x128 optimizations enable 1500+ TFLOPS FP8 performance on the H800-SXM platform

- **Commit:** `97575bf1c6009f7e8d1ae6388aeafcd8f57cf73a`
- **Author / Date:** sazc (2025-04-08)
- **File:** `deep_gemm/include/deep_gemm/fp8_gemm.cuh`
- **Backend:** `cuda`
- **Notes:** BlockTile 256x128 optimizations enabling 1500+ TFLOPS FP8 on H800-SXM, a GEMM tiling/perf improvement.

## 489. deep-gemm — fix: k_grouped_fp8_gemm_nt_contiguous crashes with n = 768 on H100 (#238)

- **Commit:** `35c4bc87713726d048f65275f6f1b551a4e7a6dc`
- **Author / Date:** Xin Qiu (2026-02-25)
- **File:** `deep_gemm/include/deep_gemm/impls/sm90_fp8_gemm_1d1d.cuh`
- **Backend:** `cuda`
- **Notes:** Bugfix: k_grouped_fp8_gemm_nt_contiguous crashed with n=768 on H100 (grouped-FP8 kernel sizing bug).

## 490. deep-gemm — fix: use SM90ArchSpec instead of SM100ArchSpec in sm90_bf16_k_grouped_gemm

- **Commit:** `6be0eb31d9bf897b2396157a410fc06d8e5b0cdc`
- **Author / Date:** yurekami (2026-01-01)
- **File:** `csrc/jit_kernels/impls/sm90_bf16_gemm.hpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: used SM100ArchSpec instead of SM90ArchSpec in sm90_bf16_k_grouped_gemm, so the Hopper grouped-BF16 kernel got wrong Hopper arch constraints.

## 491. deep-gemm — [add] fix smem_barrier size in wgrad way (#122)

- **Commit:** `3fc6728dee6515eb7702a0c94dfb7921b02d8527`
- **Author / Date:** fy1214 (2025-07-02)
- **File:** `deep_gemm/jit_kernels/gemm.py`
- **Backend:** `cuda`
- **Notes:** Fixes the shared-memory barrier size in the weight-gradient path, correcting a smem allocation bug.

## 492. deep-gemm — Weight gradient kernels for dense and MoE models (#95)

- **Commit:** `04278f6dee2a7b9da5d881fa40b24ad27dfac0f6`
- **Author / Date:** Zhean Xu (2025-05-14)
- **File:** `deep_gemm/include/deep_gemm/fp8_gemm.cuh`
- **Backend:** `cuda`
- **Notes:** Adds weight-gradient (wgrad) kernels for dense and MoE models, extending DeepGEMM beyond forward inference.

## 493. llama-cpp — opencl: add clc coopmat moe kernel for q4_0/q4_1/q4_k/q5_0/q5_1/q5_k/q6_k/mxfp4 (#32971)

- **Commit:** `e6443bd7eb970d940b0669cd9ea0d82d91d620a1`
- **Author / Date:** Shawn Gu (2026-11-24)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds a CLC cooperative-matrix MoE kernel covering q4_0/q4_1/q4_k/q5_0/q5_1/q5_k/q6_k and mxfp4, bringing quantized MoE expert GEMMs to the OpenCL path.

## 494. llama-cpp — opencl: add coopmat GEMM for Adreno 850 (Q4_0, Q5_0, Q8_0, Q4_K, Q5_K, Q6_K) (#32686)

- **Commit:** `1fb8a269603b497fc1ce7dab2f2fc5c1be7a51cb`
- **Author / Date:** shaofeiqi (2026-11-22)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds coopmat GEMM tuned for the Qualcomm Adreno A850 (Q4_0, Q5_0, Q8_0, Q4_K, Q5_K, Q6_K), using Adreno cooperative matrices.

## 495. llama-cpp — opencl: add MoE int8 bin kernel host side changes for Adreno A850 (#33069)

- **Commit:** `47d6192fce301f627c4d3e1c6910588c364dce0e`
- **Author / Date:** Shawn Gu (2026-11-26)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: host-side wiring for the Adreno A850 INT8 binary MoE kernel (device-binary dispatch), complementing the A850 coopmat path.

## 496. llama-cpp — opencl: fetch the Adreno binary kernel library at configure time for Windows on Snapdragon (#31759)

- **Commit:** `fd24ee26ade8e39a1722aac1b08976fec29f5e17`
- **Author / Date:** Hongqiang Wang (2026-11-23)
- **File:** `ggml/CMakeLists.txt`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: fetches the Adreno binary kernel library at configure time for Windows on Snapdragon, so pre-compiled vendor kernels can be used instead of runtime OpenCL C compilation.

## 497. llama-cpp — opencl: add decomposed FA for Adreno (#32046)

- **Commit:** `e1f7593c32e8dd782fc7addb908d0911260511ae`
- **Author / Date:** shaofeiqi (2026-11-11)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds a decomposed flash-attention implementation for Adreno GPUs, splitting the attention computation into shapes that map better to Adreno tile hardware.

## 498. llama-cpp — opencl: support dp4a for KQ mm in decomposed FA (#32577)

- **Commit:** `c406f4367e19bea7930e7f74e1984c9acc6d44bf`
- **Author / Date:** shaofeiqi (2026-11-19)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: uses DP4A (dot-product of 4 int8) for the K*Q matmul inside the decomposed flash-attention kernel, an INT8 quantized-attention optimization on Adreno.

## 499. llama-cpp — opencl: fold GQA head for f16 FA for better efficiency (#32631)

- **Commit:** `7e960f40fb0bd2eede76406f807d6bc3f7aa339c`
- **Author / Date:** shaofeiqi (2026-11-19)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: folds grouped-query-attention heads into the f16 flash-attention tile, reducing redundant KV loads and improving efficiency.

## 500. llama-cpp — opencl: fix three defects of the bin flash-attention prefill path (#32110)

- **Commit:** `d261e49e7ee461d3c54559d8dbae44d859f71b49`
- **Author / Date:** Hongqiang Wang (2026-11-16)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL bugfix: fixes three defects in the binary-kernel flash-attention prefill path (correctness of the Adreno bin FA prefill).

## 501. llama-cpp — opencl: fixes for q4_k mv oob access, f16 swiglu_oai, cpy with strided dst, batched group_norm and bf16 sigmoid (#32251)

- **Commit:** `1ae047c92654dc34824d1dfa00b8e3aa82de5c8a`
- **Author / Date:** lhez (2026-11-14)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL bugfixes: out-of-bounds access in the q4_k matrix-vector kernel, f16 swiglu_oai, cpy with a strided destination, batched group_norm, and bf16 sigmoid.

## 502. llama-cpp — opencl: fix GDN QK offsets (#32747)

- **Commit:** `12d47ba2f462439240329b4e34a5e173e3267d66`
- **Author / Date:** lhez (2026-11-23)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL bugfix: corrects the QK offsets in the gated-delta-net (GDN) kernel, fixing linear-attention state addressing on the OpenCL backend.

## 503. llama-cpp — opencl: add c8 q6_k coopk GEMM for up to n=8 spec verify (#32909)

- **Commit:** `af5c58347fdbc2cd19e65b278e81c8f528f8a175`
- **Author / Date:** lhez (2026-11-23)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds a c8 q6_k coop-k GEMM supporting up to n=8, speeding speculative-decode verification on OpenCL devices.

## 504. llama-cpp — opencl: add f32 MUL_MAT_ID (#31783)

- **Commit:** `53eb66943217eb32fb2b3b6240d0320d320c1768`
- **Author / Date:** lhez (2026-11-09)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds f32 MUL_MAT_ID, enabling MoE indexed matmul in float32 on the OpenCL path.

## 505. llama-cpp — opencl: Adreno E17 compiler quirks off by default (#33013)

- **Commit:** `d9dae03443bd8cae19b2ecd75d5da316b0b238e7`
- **Author / Date:** lhez (2026-11-25)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: turns Adreno E17 compiler-quirk workarounds off by default, since the newer driver no longer needs them (a workaround-correctness change).

## 506. vllm — [CPU] [Feat]  Add native AMX-FP8 attention impl for Diamond Rapids (#49410)

- **Commit:** `1c344ed41e1e3bd44d5836fbcf5ddceb56ef5ab9`
- **Author / Date:** zhao, zhenhui (2026-09-06)
- **File:** `csrc/cpu/cpu_attn_amx_fp8.hpp`
- **Backend:** `amx`
- **Notes:** CPU/AMX: adds a native AMX-FP8 attention implementation for Diamond Rapids, using AMX tile instructions (with FP8) for the attention matmuls on Intel CPUs.

## 507. vllm — [CPU] Add AMX-only high-performance MLA backend for DeepSeek V2/V3/R1 (#52616)

- **Commit:** `e4d61d0d222ad21437a1507bb34ca7e916aac880`
- **Author / Date:** Li, Jiang (2026-08-19)
- **File:** `tests/kernels/attention/test_amx_mla.py`
- **Backend:** `amx`
- **Notes:** CPU/AMX: adds an AMX-only high-performance MLA (multi-head latent attention) backend for DeepSeek V2/V3/R1 on Intel Xeon.

## 508. vllm — [CPU] Add fused GDN support for AMX CPU platform (#42707)

- **Commit:** `b4601ad43ff7ff2b9e2f52379144481e45bcf6c5`
- **Author / Date:** Li, Jiang (2026-05-18)
- **File:** `csrc/cpu/sgl-kernels/conv.cpp`
- **Backend:** `amx`
- **Notes:** CPU/AMX: adds fused gated-delta-net (GDN) support for the AMX CPU platform.

## 509. vllm — [CPU] Fix underflow in FP8 AMX attention (#61329)

- **Commit:** `93de77c5ed7ecde1b92649318e95a1e1c45edf5e`
- **Author / Date:** Tianmu Li (2026-10-18)
- **File:** `csrc/cpu/cpu_attn_amx.hpp`
- **Backend:** `amx`
- **Notes:** CPU/AMX bugfix: fixes an underflow in the FP8 AMX attention path, which produced wrong scores for small values.

## 510. vllm — [CPU][Bugfix] Flatten >2-D activations in the AMX int8 W8A8 linear path (#61965)

- **Commit:** `42472f99036e647f72adbbd9e2517c79cfbbf409`
- **Author / Date:** Harshal Adhav (2026-10-19)
- **File:** `tests/kernels/quantization/test_scaled_mm_kernel_selection.py`
- **Backend:** `amx`
- **Notes:** CPU/AMX bugfix: flattens activations with more than 2 dimensions in the AMX INT8 W8A8 linear path, which otherwise mis-shaped the tile operands.

## 511. vllm — [CPU] Support FP16/BF16 persisted GDN state on AMX (#52191)

- **Commit:** `c6c33f2b1facdcf6ace0d2f241f20507c6cc8157`
- **Author / Date:** Tianmu Li (2026-08-31)
- **File:** `csrc/cpu/sgl-kernels/fla.cpp`
- **Backend:** `amx`
- **Notes:** CPU/AMX: supports FP16/BF16 persisted GDN state on AMX, so recurrent state stays in the low precision AMX can consume.

## 512. llama-cpp — ggml : optimize AMX (#24806)

- **Commit:** `37a77fb0579be9d71e2c73da0553cfd42b7b103a`
- **Author / Date:** Adrien Gallouët (2026-06-20)
- **File:** `ggml/src/ggml-cpu/amx/mmq.cpp`
- **Backend:** `amx`
- **Notes:** GGML CPU/AMX: optimizes the AMX matmul kernel path (tiling/loop structure), improving quantized GEMM throughput on AMX-capable Xeon.

## 513. llama-cpp — ggml : fix AMX and add batched support (#19925)

- **Commit:** `4e76d24f282e0fa591f1eb87ae6fd9174c6ed998`
- **Author / Date:** Adrien Gallouët (2026-02-26)
- **File:** `ggml/src/ggml-cpu/amx/amx.cpp`
- **Backend:** `amx`
- **Notes:** GGML CPU/AMX: fixes the AMX backend and adds batched support, so batched matmuls can use AMX tiles.

## 514. llama-cpp — ggml : fix unaligned access in AMX code (#16315)

- **Commit:** `a23b9bdbd3b64ce172f9962249f432d01aea7437`
- **Author / Date:** Georgi Gerganov (2025-10-06)
- **File:** `ggml/src/ggml-cpu/amx/amx.cpp`
- **Backend:** `amx`
- **Notes:** Bugfix: fixes an unaligned memory access in the AMX code path, which could fault on non-aligned tile loads.

## 515. llama-cpp — ggml : move AMX to the CPU backend (#10570)

- **Commit:** `7cc2d2c88908fc92b97b28acafb82f7d6e425b85`
- **Author / Date:** Diego Devesa (2024-11-29)
- **File:** `ggml/src/ggml-cpu/amx/amx.h`
- **Backend:** `amx`
- **Notes:** Restructures AMX into the regular CPU backend (from a standalone backend), so AMX becomes an ISA variant of ggml-cpu rather than a separate device.

## 516. sglang — [CPU] Implement MXFP4 Gemm kernels for intel AMX to support GPT OSS series. (#14385)

- **Commit:** `af62bd94868b60c4254c1c0b8b4fc3137900820b`
- **Author / Date:** Ma Mingfei (2026-03-30)
- **File:** `sgl-kernel/csrc/cpu/common.h`
- **Backend:** `amx`
- **Notes:** CPU/AMX: implements MXFP4 GEMM kernels on Intel AMX to support the GPT-OSS model family, using AMX tile ops for microscaling FP4.

## 517. sglang — [CPU] Explicitly enable AVX512 & AMX instruction set (#26145)

- **Commit:** `512bfbb1e113044440a478507396b952cb2fff04`
- **Author / Date:** Zaili Wang (2026-06-03)
- **File:** `sgl-kernel/csrc/cpu/CMakeLists.txt`
- **Backend:** `amx`
- **Notes:** CPU: explicitly enables AVX512 and AMX instruction sets in the build, ensuring the AMX kernels are actually generated.

## 518. sglang — Fix AMX GQA extend attention (#25180)

- **Commit:** `5147de26e4ea6b18a656a8250b27e87bb40bf032`
- **Author / Date:** miamiaoxyz (2026-05-18)
- **File:** `sgl-kernel/csrc/cpu/flash_attn.h`
- **Backend:** `amx`
- **Notes:** Bugfix: fixes the AMX GQA extend-attention path, correcting grouped-query attention on Intel CPUs.

## 519. pytorch — [Inductor][CPU] Use AMX-based microkernels when M > 4 for GEMM template for INT4 weight (#155444)

- **Commit:** `b6f84b3b0fef781653911420253dcff6767197dc`
- **Author / Date:** Xia, Weiwen (2025-06-12)
- **File:** `test/inductor/test_cpu_select_algorithm.py`
- **Backend:** `amx`
- **Notes:** Inductor/CPU: uses AMX-based micro-kernels when M > 4 in the INT4-weight GEMM template, routing 4-bit weight-only matmuls to AMX tiles.

## 520. pytorch — [inductor][cpu] Move VNNI weight packing into AMX GEMM kernel for contiguous BMM weights (#146843)

- **Commit:** `2fb9416e6fea189baf45dd7a9a5e965e3f46f29a`
- **Author / Date:** Mitchell, Frost (2025-02-21)
- **File:** `aten/src/ATen/cpu/vec/vec_half.h`
- **Backend:** `amx`
- **Notes:** Inductor/CPU: moves VNNI weight packing into the AMX GEMM kernel for contiguous batched matmul weights, avoiding a separate packing pass.

## 521. pytorch — Flash Attention 3 - CPU (AMX - GEMM and AVX - Softmax overlap) (#191780)

- **Commit:** `96afbf4f37a410462cebb636851f8922788682f0`
- **Author / Date:** Raymond Lau (2026-09-17)
- **File:** `torch/_inductor/codegen/cpp_flex_attention_amx.py`
- **Backend:** `amx`
- **Notes:** Flash Attention 3 on CPU: AMX for the GEMMs overlapped with AVX softmax, an AMX-driven attention implementation for x86 servers.

## 522. sycl-compiler — [mlir][x86] Fix AMX loop carried accumulation (#231170)

- **Commit:** `04aa80ac79d31135cfad24a0eb6753d4748325b1`
- **Author / Date:** Adam Siemieniuk (2026-10-13)
- **File:** `mlir/lib/Dialect/X86/Transforms/VectorContractToAMXDotProduct.cpp`
- **Backend:** `amx`
- **Notes:** [mlir][x86] Fixes AMX loop-carried accumulation, so tile accumulators keep their values across loop iterations in the AMX lowering pipeline.

## 523. sycl-compiler — [X86] Declare memory effects for the AMX intrinsics (#229025)

- **Commit:** `07dc9622d3d59a3b550185cd7e4bf573243a79b1`
- **Author / Date:** Jarrod Petz (2026-10-09)
- **File:** `llvm/include/llvm/IR/IntrinsicsX86.td`
- **Backend:** `amx`
- **Notes:** [X86] Declares memory effects for the AMX intrinsics, letting the optimizer understand which tile memory the intrinsics read/write.

## 524. sycl-compiler — [X86] Remove AMX-TF32 (#207673)

- **Commit:** `5bca42d7d7cd55642e9e63fa3b4da11245d025c3`
- **Author / Date:** Jaydeep Chauhan (2026-07-07)
- **File:** `llvm/lib/Target/X86/X86InstrAMX.td`
- **Backend:** `amx`
- **Notes:** [X86] Removes AMX-TF32 support because the instruction was dropped from the hardware — the compiler is kept in sync with the silicon.

## 525. tgi — add ipex moe implementation to support Mixtral and PhiMoe (#2707)

- **Commit:** `a5ecd6e586d94ecac46a814e23c7fa7cfd518c21`
- **Author / Date:** Wang, Yi (2024-11-19)
- **File:** `server/text_generation_server/models/__init__.py`
- **Backend:** `ipex`
- **Notes:** Adds an IPEX (Intel Extension for PyTorch) MoE implementation so Mixtral and Phi-MoE run on Intel CPU/XPU through IPEX kernels.

## 526. tgi — transformers flash llm/vlm enabling in ipex (#3152)

- **Commit:** `459fbdebe3bfc055bb71ad0913a498e93f30ebe1`
- **Author / Date:** Wang, Yi (2025-04-15)
- **File:** `server/text_generation_server/utils/dist.py`
- **Backend:** `ipex`
- **Notes:** Enables the Transformers flash-LLM / flash-VLM paths under IPEX, so IPEX-served models use the fused attention implementations.

## 527. tgi — Some gptq case could not be handled by ipex. but could be handle by triton (#3298)

- **Commit:** `6624fec1f97c7dfa4b81fc4bbe871fa686676637`
- **Author / Date:** Wang, Yi (2025-08-19)
- **File:** `server/text_generation_server/layers/gptq/__init__.py`
- **Backend:** `ipex`
- **Notes:** Falls back to Triton for GPTQ cases IPEX cannot handle, a workaround for IPEX quantization-kernel gaps on Intel.

## 528. tgi — upgrade ipex cpu to fix coredump in tiiuae/falcon-7b-instruct (pageat… (#2778)

- **Commit:** `892a26e5493f4793c232bae67bc0401ff123bac0`
- **Author / Date:** Wang, Yi (2024-11-26)
- **File:** `Dockerfile_intel`
- **Backend:** `ipex`
- **Notes:** Upgrades the IPEX CPU stack to fix a coredump when serving tiiuae/falcon-7b-instruct with paged attention.

## 529. tgi — update ipex and torch to 2.6 for cpu (#3039)

- **Commit:** `feaa2477b74d3abc03fae7c7251cc94a46d10bd8`
- **Author / Date:** Wang, Yi (2025-02-20)
- **File:** `Dockerfile_intel`
- **Backend:** `ipex`
- **Notes:** Updates IPEX and torch to 2.6 for the CPU backend, keeping the Intel path on a supported IPEX release.

## 530. vllm — [XPU][1/N] Deprecate ipex and switch to vllm-xpu-kernels for xpu platform (#33379)

- **Commit:** `e10604480bb8177d563253194667ee9c1590e31a`
- **Author / Date:** Kunshang Ji (2026-02-03)
- **File:** `vllm/_ipex_ops.py`
- **Backend:** `ipex`
- **Notes:** XPU: deprecates the IPEX dependency and switches the Intel platform to the dedicated vllm-xpu-kernels package, moving XPU kernels out of IPEX.

## 531. vllm — [XPU][9/N] clean up existing ipex code/doc (#34111)

- **Commit:** `cb9574eb8528fca1ecd13ef4cb81cd30a643dbb9`
- **Author / Date:** Kunshang Ji (2026-02-11)
- **File:** `vllm/_xpu_ops.py`
- **Backend:** `ipex`
- **Notes:** XPU: cleans up the remaining IPEX code and documentation after the switch to vllm-xpu-kernels.

## 532. vllm — [XPU] Fix AWQ skipped layer detection in IPEX quantization (#29774)

- **Commit:** `f37e8938d26ad9c55d7bdef7098dfdba4204dd94`
- **Author / Date:** Fanli Lin (2025-12-01)
- **File:** `vllm/model_executor/layers/quantization/ipex_quant.py`
- **Backend:** `ipex`
- **Notes:** XPU bugfix: fixes AWQ skipped-layer detection inside the IPEX quantization path, so AWQ modules excluded from quantization were handled correctly.

## 533. vllm — [XPU] IPEX-optimized Punica Wrapper on XPU (#21703)

- **Commit:** `ec261b0291568750f86ccc74016e92e995f70f0f`
- **Author / Date:** Chaojun Zhang (2025-07-29)
- **File:** `vllm/lora/ops/ipex_ops/__init__.py`
- **Backend:** `ipex`
- **Notes:** XPU: uses the IPEX-optimized Punica wrapper for LoRA kernels on Intel GPUs.

## 534. vllm — [XPU] Enable custom routing functions in IPEX for Llama4 (#28004)

- **Commit:** `6e97eccf5dd5036e26d63141d2bc1a9ea17a2cc8`
- **Author / Date:** Frost Mitchell (2025-11-05)
- **File:** `vllm/model_executor/layers/fused_moe/layer.py`
- **Backend:** `ipex`
- **Notes:** XPU: enables custom routing functions in IPEX for Llama4 MoE, plugging vLLM's expert routing into IPEX's fused MoE kernel.

## 535. transformers — Fix check for XPU. PyTorch >= 2.6 no longer needs ipex. (#36593)

- **Commit:** `94ae1ba5b55e79ba766582de8a199d8ccf24a021`
- **Author / Date:** Kevron Rees (2025-03-07)
- **File:** `src/transformers/utils/import_utils.py`
- **Backend:** `ipex`
- **Notes:** Bugfix: corrects the XPU availability check — PyTorch >= 2.6 no longer needs IPEX, so the old requirement blocked the XPU path.

## 536. transformers — remove ipex and ccl for xpu and cpu (#42852)

- **Commit:** `683c3e9f3e0c0654497e35a2b034b011b532132e`
- **Author / Date:** Yao Matrix (2026-02-03)
- **File:** `src/transformers/trainer.py`
- **Backend:** `ipex`
- **Notes:** Removes the IPEX and CCL requirements for XPU and CPU now that upstream PyTorch covers the functionality.

## 537. transformers — Remove IPEX requirement for bitsandbytes on CPU (#38594)

- **Commit:** `e2bdc13375031735667edd3462788271ac2f32ce`
- **Author / Date:** Matthew Douglas (2025-06-11)
- **File:** `src/transformers/integrations/bitsandbytes.py`
- **Backend:** `ipex`
- **Notes:** Removes the IPEX requirement for bitsandbytes on CPU, dropping an Intel-only dependency from the quantization path.

## 538. transformers — fix xpu failures on PT 2.7 and 2.8 w/o IPEX and enable hqq cases on XPU (#39187)

- **Commit:** `b2816da8021b4e7568cb1e840a5d9aa1357c26a7`
- **Author / Date:** Yao Matrix (2025-07-08)
- **File:** `src/transformers/quantizers/quantizer_hqq.py`
- **Backend:** `ipex`
- **Notes:** Bugfix: fixes XPU failures on PyTorch 2.7/2.8 without IPEX and enables HQQ cases on XPU.

## 539. pytorch — Export function symbols to enable Windows build of Intel Extension for PyTorch (#98054)

- **Commit:** `3112d2a2b68498b3bd895198378ddee311b92f3e`
- **Author / Date:** Escapeqyq (2023-04-05)
- **File:** `torch/csrc/Dtype.h`
- **Backend:** `ipex`
- **Notes:** Exports function symbols so Intel Extension for PyTorch can be built against PyTorch on Windows — an upstream enabler for the IPEX backend.

## 540. pytorch — remove ipex backend (#104329)

- **Commit:** `d62a80adc3447dbbc072d2ca19226e917a5d157a`
- **Author / Date:** jiayisun (2023-07-04)
- **File:** `test/dynamo/test_backends.py`
- **Backend:** `ipex`
- **Notes:** Removes the IPEX backend from the in-tree Dynamo/Inductor backends, ending the experimental in-tree integration.

## 541. deepspeed — [XPU]Use host time to replace xpu time when IPEX version slower than 2.5. (#5796)

- **Commit:** `45b363504e716058647607a79e81e98786098cf5`
- **Author / Date:** YiSheng5 (2024-07-26)
- **File:** `accelerator/xpu_accelerator.py`
- **Backend:** `ipex`
- **Notes:** XPU: uses host time instead of XPU time when the IPEX version is older than 2.5, working around a missing device-timer API in old IPEX.

## 542. llama-cpp — vulkan: Implement stream-k MUL_MAT (#28528)

- **Commit:** `573aa89de6b6912b7433c4da20a013f743dd1009`
- **Author / Date:** Jeff Bolz (2026-11-19)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-common.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: implements a stream-K MUL_MAT, distributing K-dimension work across workgroups for better occupancy on awkward GEMM shapes.

## 543. llama-cpp — vulkan : enable MMQ with mixed signedness integer dots (#31045)

- **Commit:** `7a4117eef97ed6419241da2384b2b1c011ecd763`
- **Author / Date:** Birk Skyum (2026-11-19)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-types.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: enables MMQ (matrix-multiply-quantized) with mixed-sign integer dot products, widening the integer-tensor-core paths.

## 544. llama-cpp — vulkan: improve RDNA4 MMVQ performance for Q3_K, Q5_K and IQ4_XS (#31804)

- **Commit:** `fb7090df56da0e3deaf1f233994a2cc100521196`
- **Author / Date:** KaiFelixBennett (2026-11-21)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: improves RDNA4 mat-vec (MMVQ) performance for Q3_K, Q5_K and IQ4_XS quants on AMD consumer GPUs.

## 545. llama-cpp — vulkan: unroll FA coopmat1 array due to a driver bug on AMD Windows (#32466)

- **Commit:** `362ac929749d56e433878585a8506f24968698b4`
- **Author / Date:** Ruben Ortlam (2026-11-21)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan bugfix: unrolls the FA coopmat1 array to work around a driver bug on AMD Windows, avoiding mis-compiling cooperative-matrix attention.

## 546. llama-cpp — vulkan: fix Windows driver RDNA1 architecture misclassification (#33123)

- **Commit:** `46ba8b7008584804391038e9e6e3621c561ee677`
- **Author / Date:** Ruben Ortlam (2026-11-26)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan bugfix: fixes RDNA1 architecture misclassification by Windows drivers, which selected the wrong kernel path on older AMD GPUs.

## 547. llama-cpp — vulkan : fix memset for unaligned ranges for non-UMA devices (#32725)

- **Commit:** `b052049276778d47eb216739c9e1537d764c5585`
- **Author / Date:** Alexey Kopytko (2026-11-22)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-buffers.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan bugfix: fixes memset over unaligned ranges on non-UMA devices, a memory-handling bug for discrete-GPU buffer clearing.

## 548. llama-cpp — vulkan: disable subgroup arithmetic on Qualcomm's driver (#30826)

- **Commit:** `8bf88ba9368e70fe3ba1b0001b34e70ffc713716`
- **Author / Date:** Hongqiang Wang (2026-11-19)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan: disables subgroup arithmetic on Qualcomm's driver, working around a broken SPIR-V subgroup path on Adreno.

## 549. llama-cpp — vulkan: chunked GATED_DELTA_NET implementation (#30207)

- **Commit:** `16f80bd0c0fa6b27e7d0ec7fcb5a0e0dc5f3fd47`
- **Author / Date:** Ruben Ortlam (2026-11-20)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: adds a chunked GATED_DELTA_NET implementation, bringing linear-attention chunked state updates to Vulkan.

## 550. llama-cpp — vulkan: further optimize coopmat2 GDN (#32860)

- **Commit:** `3b103f75e93929df4fb89e5911c047fbf737ab49`
- **Author / Date:** Jeff Bolz (2026-11-27)
- **File:** `ggml/src/ggml-vulkan/vulkan-shaders/gated_delta_net_cm2.comp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: further optimizes the cooperative-matrix-2 (coopmat2) gated-delta-net kernel.

## 551. llama-cpp — vulkan: handle empty conv3d kernel, fixes validation error (#33106)

- **Commit:** `d67b7a99d8b3603660bdc9970f0c6383c511a5ab`
- **Author / Date:** Ruben Ortlam (2026-11-27)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan bugfix: handles the empty conv3d kernel case, which otherwise triggered a Vulkan validation error.

## 552. llama-cpp — vulkan: optimize RMS_NORM_MUL_ROPE loop control (#31149)

- **Commit:** `c0b97be0b297177a88df08e96c01420976bb18d0`
- **Author / Date:** Amadeus dyw (2026-11-20)
- **File:** `ggml/src/ggml-vulkan/vulkan-shaders/rms_norm.comp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: optimizes the RMS_NORM_MUL_ROPE fused kernel's loop control, cutting per-element overhead.

## 553. llama-cpp — vulkan : support non-contiguous src in SCALE (#32735)

- **Commit:** `8a97fa98ab1a454709bbf5ac979661feaeadec40`
- **Author / Date:** Revertron (2026-11-22)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan.cpp`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: supports non-contiguous src in SCALE, fixing a stride assumption in the scale op.

## 554. llama-cpp — vulkan: support state size 96 in ssm_scan (#32162)

- **Commit:** `d141011c25781519123be51019441cd710260cb2`
- **Author / Date:** losewayy (2026-11-24)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-types.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: supports state size 96 in ssm_scan, widening the selective-scan kernel's shape coverage.

## 555. llama-cpp — vulkan: add FA compact bias support for Inkling 2 Mini (#32898)

- **Commit:** `f89a243d53c741cecc2b3630e491de61f459294c`
- **Author / Date:** Ruben Ortlam (2026-11-27)
- **File:** `ggml/src/ggml-vulkan/ggml-vulkan-common.h`
- **Backend:** `vulkan`
- **Notes:** Vulkan backend: adds flash-attention compact-bias support for Inkling 2 Mini.

## 556. llama-cpp — vulkan: use floating-point zero for storage-only FP16 in DIAG/TRI (#32379)

- **Commit:** `ecafc67145201e59336bf389d0ab1a91b89a8fac`
- **Author / Date:** Daniil Sterkhov (2026-11-18)
- **File:** `ggml/src/ggml-vulkan/vulkan-shaders/diag.comp`
- **Backend:** `vulkan`
- **Notes:** Vulkan bugfix: uses a floating-point zero for storage-only FP16 in DIAG/TRI, avoiding an uninitialized/incorrect zero on devices without FP16 arithmetic.

## 557. llama-cpp — ci : move vulkan-nvidia runners to dgx spark (#33113)

- **Commit:** `b16f15350a6fac4efa23c15be423d975cec7c413`
- **Author / Date:** Sigbjørn Skjæret (2026-11-26)
- **File:** `.github/workflows/ci-self-hosted-vulkan.yml`
- **Backend:** `vulkan`
- **Notes:** CI: moves the Vulkan-NVIDIA test runners to DGX Spark, extending Vulkan CI to Arm host + NVIDIA GPU.

## 558. tensorflow — Enable OpenCL delegate

- **Commit:** `03d141bf56629baa7a40ee5234246b9f4c306eb6`
- **Author / Date:** junweifu (2025-02-09)
- **File:** `tensorflow/lite/delegates/gpu/api.h`
- **Backend:** `opencl`
- **Notes:** Enables the OpenCL GPU delegate, making the OpenCL-accelerated TFLite inference path active by default for supported builds.

## 559. tensorflow — Fix heap buffer overflow in TFLite OpenCL delegate.

- **Commit:** `a682e636db5bdb65879f752cafc27428392bca22`
- **Author / Date:** Dmitri Latushko (2026-06-12)
- **File:** `tensorflow/lite/delegates/gpu/api.cc`
- **Backend:** `opencl`
- **Notes:** Bugfix: fixes a heap buffer overflow in the TFLite OpenCL delegate — a memory-safety bug in the OpenCL GPU path.

## 560. tensorflow — Load OpenCL extension functions in CLDevice constructor.

- **Commit:** `e84e00eec1bda57e5b9fbd99037b8e6fb01095a4`
- **Author / Date:** A. Unique TensorFlower (2026-10-29)
- **File:** `tensorflow/lite/delegates/gpu/cl/cl_device.cc`
- **Backend:** `opencl`
- **Notes:** Loads OpenCL extension functions in the CLDevice constructor, so delegate code can call vendor extensions without static linking against them.

## 561. tensorflow — Add conditional compilation for GL interop in OpenCL delegate.

- **Commit:** `238f6ec1eda038dfe89410bd3df956f7f3af7966`
- **Author / Date:** Gerardo Carranza (2026-06-09)
- **File:** `tensorflow/lite/delegates/gpu/cl/gl_interop.h`
- **Backend:** `opencl`
- **Notes:** Adds conditional compilation for OpenGL/OpenCL interop in the OpenCL delegate, so the shared-texture path builds on devices without GL interop.

## 562. tensorflow — Add cl_khr_semaphore extension to tflite opencl_wrapper.

- **Commit:** `c74413605c5e38936639f3ac6ddd1fdf94254c22`
- **Author / Date:** A. Unique TensorFlower (2025-04-18)
- **File:** `tensorflow/lite/delegates/gpu/cl/opencl_wrapper.cc`
- **Backend:** `opencl`
- **Notes:** Adds the cl_khr_semaphore extension to the TFLite OpenCL wrapper, enabling cross-API (GL/OpenCL) synchronization on OpenCL devices.

## 563. tensorflow — Fix build without OpenCL support

- **Commit:** `4af280c389ba3b9d9bcf7be1e23f5d23e0987255`
- **Author / Date:** Terry Heo (2025-03-18)
- **File:** `tensorflow/lite/experimental/litert/c/litert_common.h`
- **Backend:** `opencl`
- **Notes:** LiteRT: adds OpenCL event support, exposing device-side event timing/waiting in the new LiteRT runtime.

## 564. tensorflow — OpenCL tensor buffer for litert Support Lock and Unlock, instantiate MLD cl environment as singleton instance. Added CompileModel CPU test with OpenCL Tensorbuffers as inputs and outputs.

- **Commit:** `bb4399dab9dea382213645ba2732e815edf13e2f`
- **Author / Date:** A. Unique TensorFlower (2025-01-15)
- **File:** `tensorflow/lite/experimental/litert/runtime/opencl/buffer.h`
- **Backend:** `opencl`
- **Notes:** LiteRT: adds an OpenCL tensor buffer (Lock/Unlock, singleton CL environment) so models can run on OpenCL with tensor I/O, plus a compile test using OpenCL tensorbuffers.

## 565. tensorflow — litert: Load OpenCL library with Alloc() method

- **Commit:** `706c5f2310b9584f5f639fa96a10b86de32a69d6`
- **Author / Date:** Terry Heo (2025-03-04)
- **File:** `tensorflow/lite/experimental/litert/runtime/open_cl_buffer.cc`
- **Backend:** `opencl`
- **Notes:** LiteRT: loads the OpenCL library through the Alloc() method, formalizing how the OpenCL driver is discovered and loaded at runtime.

## 566. tensorflow — Guard more headers and members behind OpenCL and OpenGL flags

- **Commit:** `40016aca31a3ab63cfd1477252aa30c213bafc2b`
- **Author / Date:** A. Unique TensorFlower (2025-03-19)
- **File:** `tensorflow/lite/experimental/litert/runtime/event.cc`
- **Backend:** `opencl`
- **Notes:** Guards additional headers and members behind LITERT_HAS_OPENCL_SUPPORT (and OpenGL), so the runtime builds cleanly without an OpenCL toolchain.

## 567. tensorflow — Disable KCFI on OpenCL driver calls in TFLite GPU delegate.

- **Commit:** `ca947d53a583cb83e734dbada410081766b3751c`
- **Author / Date:** A. Unique TensorFlower (2026-11-24)
- **File:** `tensorflow/lite/delegates/gpu/cl/cl_device.h`
- **Backend:** `opencl`
- **Notes:** Disables KCFI (kernel control-flow integrity) checks on OpenCL driver calls in the TFLite GPU delegate, fixing a crash from clang's KCFI instrumentation on dynamically loaded OpenCL functions.

## 568. pytorch — [Inductor][CPU] Add GEMM templates for _weight_int4pack_mm_for_cpu with AMX (#150603)

- **Commit:** `b247e5db33d3da14504484bdb779f1785a670086`
- **Author / Date:** Xia, Weiwen (2025-04-21)
- **File:** `test/inductor/test_cpu_select_algorithm.py`
- **Backend:** `amx`
- **Notes:** Inductor/CPU: adds GEMM templates using AMX for _weight_int4pack_mm_for_cpu, the INT4 weight-only CPU matmul path.

## 569. pytorch — [Inductor-CPU] Fix broken int8 WoQ GEMM AMX implementation in main (#147895)

- **Commit:** `5a1954eb93801cf2261ea65b0f34bb81eb566064`
- **Author / Date:** sanchitintel (2025-02-28)
- **File:** `test/inductor/test_cpu_select_algorithm.py`
- **Backend:** `amx`
- **Notes:** Inductor/CPU bugfix: repairs the broken int8 weight-only-quantization GEMM AMX implementation on main.

## 570. pytorch — [Inductor-CPU] Fix int8 WoQ AMX micro-kernel when `block_n` is 16 or 48  (#149359)

- **Commit:** `e77ca199997c95c7fe85e606d2c226d45a866394`
- **Author / Date:** sanchitintel (2025-03-24)
- **File:** `test/inductor/test_cpu_select_algorithm.py`
- **Backend:** `amx`
- **Notes:** Inductor/CPU bugfix: fixes the int8 weight-only AMX micro-kernel when block_n is 16 or 48 (tile-shape edge case).

## 571. pytorch — [CPU] fix a fp8 bug caused by qlinear primitive cache on x86 without AMX (#184317)

- **Commit:** `4e8b22790fc5eba4f143875b2347c93a3a9542c6`
- **Author / Date:** yuchengliu1 (2026-05-20)
- **File:** `aten/src/ATen/native/quantized/cpu/qlinear.cpp`
- **Backend:** `cpu`
- **Notes:** CPU bugfix: fixes an FP8 error caused by the qlinear primitive cache on x86 without AMX, so non-AMX CPUs get correct FP8 quantized linear results.

## 572. pytorch — [CPU] Upgrade submodule oneDNN to 3.14.1 (#202414)

- **Commit:** `0b49d6b17352cce6e737984d94e8facdcf371451`
- **Author / Date:** Mitchell, Frost (2026-11-03)
- **File:** `third_party/ideep`
- **Backend:** `cpu`
- **Notes:** Upgrades the vendored oneDNN submodule to 3.14.1 for the CPU backend (oneDNN is where PyTorch's AMX/MKL-DNN matmul kernels live).

## 573. pytorch — [xpu] Update OneDNN to v3.14.2 (#204773)

- **Commit:** `8b0cb9dde602d8e21a86759580aea6d4a102d1aa`
- **Author / Date:** fengqing.lu (2026-11-17)
- **File:** `cmake/Modules/FindMKLDNN.cmake`
- **Backend:** `xpu`
- **Notes:** XPU: updates oneDNN to v3.14.2 for the Intel GPU/CPU path.

## 574. pytorch — [xpu][2/N] Enable aten grouped_mm and scaled_grouped_mm_v2 2dx3d with OneDNN (#195428)

- **Commit:** `4d7385b56509b44345beedcb1b4a566d2a34447d`
- **Author / Date:** fengqing.lu (2026-11-18)
- **File:** `aten/src/ATen/native/xpu/GroupedBlas.cpp`
- **Backend:** `xpu`
- **Notes:** XPU: enables aten grouped_mm and scaled_grouped_mm_v2 (2D×3D) through oneDNN, adding MoE grouped GEMM on Intel.

## 575. pytorch — [MacOS] Enable oneDNN for macOS CI builds (#203227)

- **Commit:** `1868c33e4391ee75520e348425960677299c9b23`
- **Author / Date:** Nikita Shulga (2026-11-04)
- **File:** `aten/src/ATen/native/mkldnn/Utils.h`
- **Backend:** `cpu`
- **Notes:** macOS: enables oneDNN in CI builds so Apple/Arm CPU kernels come from oneDNN.

## 576. pytorch — [CD] Build macOS wheels with oneDNN, drop legacy Metal/CoreML export and MSSdk (#204481)

- **Commit:** `d5e5e58e1ef32b6ff7a082c0c7646d44e3b3f165`
- **Author / Date:** Nikita Shulga (2026-11-11)
- **File:** `.ci/wheel/mac/build_env_setup.py`
- **Backend:** `cpu`
- **Notes:** Continuous delivery: builds macOS wheels with oneDNN and drops the legacy Metal/CoreML export paths and MSSdk.

## 577. pytorch — Support memory snapshot for CPU pinned memory (#182407)

- **Commit:** `ae73b74c6f839686d6f57b96c00a998e2ea73ad3`
- **Author / Date:** Edward Z. Yang (2026-07-06)
- **File:** `test/test_cuda.py`
- **Backend:** `cuda`
- **Notes:** Supports memory snapshots for CPU pinned memory, extending the allocator profiler to host pinned buffers.

## 578. pytorch — [ROCm] Enable TestCudaMallocAsync.test_clock_speed on ROCm MI300 (#171374)

- **Commit:** `3a1923c974e2786c91a2a84cc9b556747314c524`
- **Author / Date:** YL (2026-05-01)
- **File:** `test/test_cuda.py`
- **Backend:** `rocm`
- **Notes:** ROCm: enables TestCudaMallocAsync.test_clock_speed on ROCm MI300, validating stream-ordered allocation behavior on AMD.

## 579. sglang — [Diffusion][CPU] Adding AMX optimizations for CPU platform (#28527)

- **Commit:** `177c048c68b38930a675fac1e0b860b4c668b95f`
- **Author / Date:** jianan-gu (2026-07-09)
- **File:** `python/sglang/multimodal_gen/runtime/layers/attention/backends/amx_attn.py`
- **Backend:** `amx`
- **Notes:** CPU/AMX: adds AMX optimizations for the diffusion pipeline on Intel CPU platforms.

## 580. sglang — [Diffusion] Revert CPU AMX optimizations (#30716)

- **Commit:** `5ce5e1ee3efe934d9737d382e410165381572af8`
- **Author / Date:** Mick (2026-07-10)
- **File:** `python/sglang/multimodal_gen/runtime/platforms/cpu.py`
- **Backend:** `amx`
- **Notes:** Reverts the CPU AMX diffusion optimizations (a regression rollback in the AMX path).

## 581. sglang — [CPU][QUANT] add amx cpu support for auto-round (#29593)

- **Commit:** `fad376d3ee5807cd5412a1ebb1e24b53dad99dff`
- **Author / Date:** Weiwei (2026-08-13)
- **File:** `python/sglang/srt/layers/amx_utils.py`
- **Backend:** `amx`
- **Notes:** CPU/QUANT: adds AMX CPU support for auto-round quantized models.

## 582. sglang — [Fix] [MUSA] sgl-kernel: Restore the MUSA AOT wheel build (#50486)

- **Commit:** `d08d15985b731db38824d7297b37cf1265e030b1`
- **Author / Date:** R0CKSTAR (2026-11-17)
- **File:** `python/sglang/kernels/aot/setup_musa.py`
- **Backend:** `musa`
- **Notes:** MUSA bugfix: restores the MUSA AOT wheel build for sgl-kernel (Moore Threads packaging).

## 583. llama-cpp — opencl: add multi token f32 GEMV for spec verify (#33098)

- **Commit:** `9fa7a33cbbba2400eeb773a475038bc49e4dbe16`
- **Author / Date:** lhez (2026-11-26)
- **File:** `ggml/src/ggml-opencl/ggml-opencl.cpp`
- **Backend:** `opencl`
- **Notes:** OpenCL backend: adds a multi-token f32 GEMV for speculative-decode verification on OpenCL devices.

## 584. sycl-compiler — [mlir][x86] Add extra patterns for AMX nano-kernel lowering (acc with zero constant) (#222513)

- **Commit:** `739a4306427e1be1cd02058ecb108ce1b2dc2916`
- **Author / Date:** Arun Thangamani (2026-09-30)
- **File:** `mlir/lib/Dialect/X86/Transforms/VectorContractToAMXDotProduct.cpp`
- **Backend:** `amx`
- **Notes:** [mlir][x86] Adds extra patterns for AMX nano-kernel lowering (accumulator with zero constant).

## 585. sycl-compiler — [mlir][x86] Adds extra pattern for AMX lowering (#213228)

- **Commit:** `7b8d7c9d687b177f0b61ef71992b5ed847334eba`
- **Author / Date:** Arun Thangamani (2026-07-31)
- **File:** `mlir/lib/Dialect/X86/Transforms/VectorContractToAMXDotProduct.cpp`
- **Backend:** `amx`
- **Notes:** [mlir][x86] Adds another AMX lowering pattern, broadening which loops can be mapped to tile instructions.

## 586. sycl-compiler — [mlir][x86] Bail out on AMX accumulation without result write (#231144)

- **Commit:** `1ff1fd5c5c6454cac5a78136d895af42f2ae35f1`
- **Author / Date:** Adam Siemieniuk (2026-10-12)
- **File:** `mlir/lib/Dialect/X86/Transforms/VectorContractToAMXDotProduct.cpp`
- **Backend:** `amx`
- **Notes:** [mlir][x86] Bails out on AMX accumulation that has no result write, preventing invalid tile codegen.

## 587. sycl-compiler — [X86][AMX] Fix use iteration when reloading tiles in FastPreTileConfig (#228724)

- **Commit:** `e400d7417ad09c9b8cd1fad465025cf6472d9aa0`
- **Author / Date:** Aochang Liu (2026-10-12)
- **File:** `llvm/lib/Target/X86/X86FastPreTileConfig.cpp`
- **Backend:** `amx`
- **Notes:** [X86][AMX] Fixes the use-iteration when reloading tiles in FastPreTileConfig, a tile-reload correctness bug.

## 588. sycl-compiler — [X86][AMX-AVX512] Update intrinsic Operation to match with ISE062, NFCI (#219868)

- **Commit:** `e821909b63ce7d8cc36c5b932068cbfc7230f447`
- **Author / Date:** Phoebe Wang (2026-09-01)
- **File:** `clang/lib/Headers/amxavx512intrin.h`
- **Backend:** `amx`
- **Notes:** [X86][AMX-AVX512] Updates intrinsic operations to match ISE062 (the Intel instruction-set extension spec).

## 589. sycl-compiler — [SYCL][Graph][E2E] Test IPC memory with SYCL graph (#23703)

- **Commit:** `dd3407a1d87c67a914de27168e960a8a95f28340`
- **Author / Date:** Matthew Michel (2026-11-13)
- **File:** `sycl/test-e2e/Graph/Inputs/ipc_memory.cpp`
- **Backend:** `sycl`
- **Notes:** [SYCL][Graph][E2E] Tests IPC memory together with SYCL graphs, verifying cross-process memory under graph replay.

## 590. sycl-compiler — [UR][L0] Return false for UR_DEVICE_INFO_MEMORY_EXPORT_EXPORTABLE_DEVICE_MEM_EXP if no types are supported (#23613)

- **Commit:** `a7ff6c730fd70d78e2b7d0f7896aad574a631f3e`
- **Author / Date:** Nick Sarnie (2026-10-27)
- **File:** `unified-runtime/source/adapters/level_zero/common/device.cpp`
- **Backend:** `sycl`
- **Notes:** [UR][L0] Returns false for the exportable-device-memory device info query when no handle types are supported, fixing host-device memory export capability detection.

## 591. tgi — Bump neuron SDK version (#3260)

- **Commit:** `79183d164728f080e1a571b7ff1f58bd0ed840b0`
- **Author / Date:** David Corvoysier (2025-06-10)
- **File:** `backends/neuron/tgi_entry_point.py`
- **Backend:** `neuron`
- **Notes:** Bumps the Neuron SDK version for AWS Trainium serving.

## 592. vllm — [XPU] upgrade torch & ipex 2.9 on XPU platform (#29307)

- **Commit:** `b8328b49fb9954575bd1d7b30b22bb626ee47624`
- **Author / Date:** Kunshang Ji (2025-11-25)
- **File:** `requirements/xpu.txt`
- **Backend:** `ipex`
- **Notes:** XPU: upgrades torch and IPEX to 2.9 on the Intel XPU platform.

## 593. tgi — [gaudi] Refine rope memory, do not need to keep sin/cos cache per layer (#3274)

- **Commit:** `719907410b0fc71fad4ca7c36f76b2cf4ad7cb64`
- **Author / Date:** Wang, Yi (2025-06-23)
- **File:** `backends/gaudi/server/text_generation_server/layers/rotary.py`
- **Backend:** `hpu`
- **Notes:** Gaudi: refines RoPE memory handling by dropping the per-layer sin/cos cache, a memory-reduction change on the Intel Habana backend.

## 594. msccl — Lowlatency (#18)

- **Commit:** `e74fa51863195ffbd69ae00789400319101bc368`
- **Author / Date:** Saeed Maleki (2022-04-11)
- **File:** `src/collectives/all_to_all.cc`
- **Backend:** `cuda`
- **Notes:** Adds low-latency (LL) and LL128 custom collective algorithms to the MSCCL interpreter. The patch extends topology parsing, enqueue and the device interpreter so XML-described algorithms can select the LL/LL128 primitives for small messages; LL/LL128 use fewer bytes in flight and lower latency than Simple on NVLink.

## 595. msccl — Add 2D Hierarchical AlltoAll Algorithm (#15)

- **Commit:** `10d847e3f99fb7185385dc120758b8cdcd4f3352`
- **Author / Date:** Yifan Xiong (2022-03-08)
- **File:** `src/collectives/all_to_all.cc`
- **Backend:** `cuda`
- **Notes:** Adds a 2-D hierarchical AllToAll for multi-node NVLink systems. A new stride_copy.cu kernel transposes the GPU/node layout in two passes around intra-node and inter-node p2p exchanges, avoiding a monolithic AllToAll kernel and letting each phase use the fastest transport (NVLink inside a node, IB/RoCE across nodes).

## 596. msccl — adding reduce-scatter support

- **Commit:** `15546a67b06f9c471107b143c32545c96cff4f8b`
- **Author / Date:** Saeed Maleki (2021-09-22)
- **File:** `src/collectives/device/reduce_scatter.h`
- **Backend:** `cuda`
- **Notes:** Adds reduce-scatter support to the MSCCL device interpreter. The reduce_scatter.h path now handles the chunked reduce+scatter schedule emitted by the XML compiler instead of falling back to NCCL's generic reduce-scatter.

## 597. msccl — Runtime algorithm selection support (#9)

- **Commit:** `0e490fc2d971c8afd30257a090de85961d050575`
- **Author / Date:** Olli Saarikivi (2021-09-29)
- **File:** `src/graph/topo.cc`
- **Backend:** `cuda`
- **Notes:** Adds runtime algorithm selection. MSCCL now parses an SCCL_CONFIG file listing several XML algorithms with minBytes/maxBytes/protocol ranges, registers them, and selects the matching algorithm at collective-call time; SCCL_XML_FILES remains supported. This lets one process keep size-specialized algorithms resident instead of choosing a single static kernel.

## 598. msccl — Add Feature - Add NPKit Support in MSCCL (#44)

- **Commit:** `0696e9909569b183fb38df5c4fdc773be0b8f260`
- **Author / Date:** Ziyue Yang (2022-08-26)
- **File:** `README.md`
- **Backend:** `cuda`
- **Notes:** Integrates NPKit profiling into MSCCL. Device primitives (LL, LL128, Simple, sendrecv, all-reduce) emit timestamped events around dependence checks and reductions; host code allocates per-rank buffers and dumps traces when built with NPKIT=1 and NPKIT_DUMP_DIR is set. This makes per-primitive send/receive bottlenecks visible in Chrome/Edge tracing.

## 599. msccl — Merging with nccl 2.12.12 (#43)

- **Commit:** `58b5006ded3983c17c317ba9e330e0b19e2325f1`
- **Author / Date:** Saeed Maleki (2022-08-02)
- **File:** `ext-net/dummy/plugin.c`
- **Backend:** `cuda`
- **Notes:** Rebases MSCCL onto NCCL 2.12.12. The merge brings in NCCL's newer bootstrap, channel, transport and collective-device code (CUDA 11-era APIs) while retaining MSCCL's XML interpreter and custom-algorithm hooks; it is the compatibility baseline for later MSCCL releases.

## 600. msccl — Fix nvcc link issue for alltoall in cuda 11.6+ (#24)

- **Commit:** `80ce192467ac70e4b0463f6b71b4c4d5261cb808`
- **Author / Date:** Yifan Xiong (2022-06-09)
- **File:** `src/collectives/device/Makefile`
- **Backend:** `cuda`
- **Notes:** Fixes an nvcc device-link failure for AllToAll on CUDA 11.6+. stride_copy.cu is compiled as separate _lib and _dev objects and device-linked explicitly, avoiding duplicate/undefined kernel symbols in the static library on newer toolchains.

## 601. msccl — Scratch pad is allocated in init (#46)

- **Commit:** `84856d9198e7468670343db20c872ff94f65d3ae`
- **Author / Date:** Saeed Maleki (2022-09-08)
- **File:** `src/enqueue.cc`
- **Backend:** `cuda`
- **Notes:** Moves the MSCCL scratch-pad allocation from the collective enqueue path into communicator init. Enqueue now only checks that the preallocated buffer is large enough and returns an error otherwise, removing a cudaMalloc/cudaMemcpyAsync from the hot path and the stream-ordering hazard that came with resizing mid-collective.

## 602. msccl — precision clipping for half

- **Commit:** `baa3a6eb61163f93b7f1ce5a285b54a865c52616`
- **Author / Date:** Saeed Maleki (2023-08-19)
- **File:** `src/collectives/device/reduce_kernel.h`
- **Backend:** `cuda`
- **Notes:** Clamps half-precision sums to the finite half range during all-reduce. The half/half2 FuncSum specializations now apply __hmax/__hmin (or __hmax2/__hmin2) after __hadd, preventing overflow to infinity for large reductions at the cost of two extra instructions per add.

## 603. msccl — using clipping only for sm_80 and higher

- **Commit:** `b8d148f22e542980e96ca9ab97ad80ee2622743b`
- **Author / Date:** Saeed Maleki (2023-08-21)
- **File:** `src/collectives/device/reduce_kernel.h`
- **Backend:** `cuda`
- **Notes:** Gates the half-precision clipping added in baa3a6e on __CUDA_ARCH__ >= 800. Pre-Ampere targets keep the plain __hadd/__hadd2 path (and the float fallback for older architectures), avoiding unsupported half min/max intrinsics and unnecessary instructions on sm_70 and earlier.

## 604. msccl — bug fix for allgather LL proto

- **Commit:** `7f595cef1f630a57ec5f158aa64eb3319e3e5879`
- **Author / Date:** Saeed Maleki (2022-08-19)
- **File:** `src/collectives/device/all_gather.h`
- **Backend:** `cuda`
- **Notes:** Fixes the AllGather LL protocol dispatch: the NCCL_PROTO_LL specialization was instantiating runInterpreter with ProtoLL128, so LL AllGather silently used LL128 primitives and the wrong flag/data layout. The one-line change selects ProtoLL and restores the intended low-latency path.

## 605. msccl — work index bug fix

- **Commit:** `29f628f30670638125083952d3ee9a2b14bd40b9`
- **Author / Date:** root (2023-08-19)
- **File:** `src/collectives/device/msccl_interpreter.h`
- **Backend:** `cuda`
- **Notes:** Fixes a stale-flag race in the MSCCL dependence wait. A thread could observe a flag from an earlier work index that was already >= the goal, so the new loop also decodes the work index from the flag (GET_WORKINDEX_FROM_FLAG) and waits until both the step and the work index match.

## 606. Megatron-LM — Use dynamic device_type in torch.amp.custom_fwd/custom_bwd

- **Commit:** `c030b01728607977c37ad1a551551862bd8a7f8c`
- **Author / Date:** li-lizhe (2026-09-17)
- **File:** `megatron/core/tensor_parallel/layers.py`
- **Backend:** `npu`
- **Notes:** Replaces the hardcoded device_type='cuda' in torch.amp.custom_fwd/custom_bwd with torch.accelerator.current_accelerator().device_type. On Ascend NPU the autocast context is registered as device_type='npu', so the old decorator silently bypassed autocast; the dynamic lookup makes tensor-parallel layers work on NPU and other non-CUDA accelerators without a separate code path.

## 607. Megatron-LM — [Dev] Stage async checkpoint tensors through pageable memory on ROCm

- **Commit:** `595b78bbf30dfe82149724b27fd6decdbeb06f20`
- **Author / Date:** Sree Rohith Pulipaka (2026-09-23)
- **File:** `megatron/core/dist_checkpointing/strategies/filesystem_async.py`
- **Backend:** `rocm`
- **Notes:** Stages asynchronous-checkpoint tensors through pageable host memory when running on ROCm. FileSystemWriterAsync.preload_tensors used pinned host memory for non_blocking D2H copies, but forking the async checkpoint writer after pinning a large tensor segfaults on HIP. The patch forces blocking copies into pageable memory only under HIP; CUDA keeps the pinned, non-blocking fast path.

## 608. Megatron-LM — Inference, aarch64 only: Validate CPU placement during dynamic inference engine initialization (#9082)

- **Commit:** `868794628a6d7c7b66f929955639e51dda66b784`
- **Author / Date:** helen ngo (2026-12-04)
- **File:** `megatron/core/inference/config.py`
- **Backend:** `cpu`
- **Notes:** Adds aarch64-only validation of CPU placement to the dynamic inference engine. The engine can run CPU-resident inference on aarch64 hosts, so initialization now checks that no CUDA/NPU device is required, validates the configured CPU device count and placement, and fails early with a clear message instead of hitting an opaque device error later.

## 609. Megatron-LM — Guard the module-level triton import in moe/ops/paged_stash.py

- **Commit:** `1a0add687c9dc6e32ea57071f0504703652fca10`
- **Author / Date:** Rui Zhu (2026-08-26)
- **File:** `megatron/core/transformer/moe/ops/paged_stash.py`
- **Backend:** `cpu`
- **Notes:** Guards the module-level Triton import in moe/ops/paged_stash.py, which sits on the unconditional `import megatron.core` path. Triton is not a declared dependency and is absent from manylinux aarch64 torch wheels, so the import made Megatron unimportable on CPU/aarch64 installs. The guard substitutes the tree's MagicMock idiom and only enables the paged-stash path when Triton is present.

## 610. Megatron-LM — ADLR/megatron-lm!2526 - Optimizer CPU offload support

- **Commit:** `60007c93d3aad8ce5fcca8c60267220e22f35b45`
- **Author / Date:** Jack Chang (2025-02-14)
- **File:** `megatron/core/optimizer/__init__.py`
- **Backend:** `cpu`
- **Notes:** Adds optimizer CPU offload: Adam moments and master weights can live in pinned host memory while the model remains on the accelerator. This lets a training job trade host PCIe bandwidth for a much larger optimizer-state budget, the same lever that non-CUDA accelerators with small HBM rely on; the step copies slices H2D, updates, and copies them back on a dedicated stream.

## 611. Megatron-LM — Preserve pinned host memory for CPU-offloaded FP32 params (#4547)

- **Commit:** `faecf6b5033ff39c84c4ca64ba0018e4566784f2`
- **Author / Date:** Orange-Lv (2026-08-21)
- **File:** `megatron/core/optimizer/cpu_offloading/hybrid_optimizer.py`
- **Backend:** `cpu`
- **Notes:** Preserves pinned host memory when CPU-offloaded FP32 parameters are rebuilt. The hybrid-device optimizer was reallocating the host master buffer as pageable memory on some resume and reconfiguration paths, turning the offload copies into slow pageable H2D/D2H transfers. The fix keeps the pinned allocation and reuses it, which matters most on PCIe-attached non-CUDA devices where host bandwidth is the bottleneck.

## 612. Megatron-LM — inference: Enable PDL for the NVLS collectives and MoE kernels (#9742)

- **Commit:** `7f4f86c2d878cd7abb72f9de4350a07b039af803`
- **Author / Date:** Song Bian (2026-12-05)
- **File:** `megatron/core/inference/communication/torch_symm_triton/collectives.py`
- **Backend:** `cuda`
- **Notes:** Enables programmatic dependent launch (PDL) for the NVLS collectives and MoE kernels used by inference. Kernels call gdc_wait() before touching producer data and are launched with the PDL launch attribute, overlapping the launch of the next kernel with the tail of the previous one while keeping memory ordering correct; this hides launch latency in the decode path on Hopper/Blackwell.

## 613. Megatron-LM — inference: Enable PDL for Triton kernels (#9406)

- **Commit:** `e54d3896a1c5ce14b08d0a493a078c77c01a182c`
- **Author / Date:** Jupiter (2026-11-22)
- **File:** `megatron/core/inference/contexts/fused_kv_append_kernel.py`
- **Backend:** `cuda`
- **Notes:** Adds PDL to the Triton inference kernels (fused KV append, zero-padding rows, sigmoid top-k, MXFP8 quantize). Each kernel takes a USE_PDL constexpr, begins with gdc_wait(), and is launched with pdl_kwargs(); the overlap is enabled only under torch.inference_mode() on compute capability 9.0+ and can be disabled with MCORE_INFERENCE_TRITON_PDL=0, leaving training and older GPUs unchanged.

## 614. Megatron-LM — Release a discarded CUDA graph's pool memory when the graph is reset

- **Commit:** `17a51d03cfb167513e7911595aaaf7541bc6a870`
- **Author / Date:** Xiaowei Ren (2026-11-14)
- **File:** `megatron/core/full_cuda_graph.py`
- **Backend:** `cuda`
- **Notes:** Releases a discarded CUDA graph's private pool memory when the graph is reset. After a paged-stash overflow or a rejected step, the captured graphs were discarded but their pool stayed cached and unusable by eager steps, inflating peak memory (204 GiB vs 159 GiB on a Nemotron-4 proxy). Emptying the allocator cache on reset brings the rerun/warmup peak down to 168 GiB.

## 615. Megatron-LM — Reject host-synchronizing MoE dispatchers under full-iteration CUDA graphs

- **Commit:** `56828f145ac45640d4221180f26ff6b1503fa4d6`
- **Author / Date:** Xiaowei Ren (2026-11-18)
- **File:** `megatron/core/transformer/transformer_config.py`
- **Backend:** `cuda`
- **Notes:** Rejects host-synchronizing MoE dispatchers during full-iteration CUDA graph capture. The AllGather dispatcher and the unpadded AlltoAll dispatcher copy routing metadata to the CPU inside the step, which cannot be captured; config validation now rejects AllGather outright and requires expert capacity plus padding for AlltoAll, while megakernel backends remain allowed.

## 616. Megatron-LM — Join only captured GTP side streams in the grad-reduction fence

- **Commit:** `0b8bd912b5506b3f7f7b6553117565b4540a1f8a`
- **Author / Date:** Xiaowei Ren (2026-12-02)
- **File:** `megatron/core/tensor_parallel/generalized_tensor_parallelism.py`
- **Backend:** `cuda`
- **Notes:** Fixes CUDA graph capture of the gradient-reduction fence: it joined every all-gather and reduce-scatter side stream, including streams that did no captured work, which raises cudaErrorStreamCaptureIsolation. The fence now applies the same rule as the all-gather join and waits only on streams that actually joined the capture.

## 617. Megatron-LM — perf(GTP): pool reduce-scatter output buffers under full-iteration CUDA graphs

- **Commit:** `4136c1f27f2775b8c408e6552664e3300c706b02`
- **Author / Date:** Xiaowei Ren (2026-11-23)
- **File:** `megatron/core/tensor_parallel/generalized_tensor_parallelism.py`
- **Backend:** `cuda`
- **Notes:** Pools generalized-tensor-parallel reduce-scatter output buffers under a full-iteration CUDA graph. A graphed reduce-scatter ticket previously kept its output buffer forever so independently replayed per-layer graphs could not recycle it; a full-iteration graph has a fixed order, so the buffers can return to the pool as in eager mode, removing one buffer per weight.

## 618. Megatron-LM — perf(moe): skip the combine communication when re-running a checkpointed MoE layer

- **Commit:** `47d5f274284a84f787a189ba852ecd5fa2c54380`
- **Author / Date:** wdykas (2026-10-19)
- **File:** `megatron/core/tensor_parallel/mappings.py`
- **Backend:** `cuda`
- **Notes:** Skips the combine all-to-all (AlltoAll dispatcher) or combine reduce-scatter (AllGather dispatcher) when a checkpointed MoE layer is re-run during backprop. The recompute only rebuilds the autograd graph; the combined values are not read by the backward of the unpermutation, shared-expert add or layer output, so the communication is dead work and is elided while the combine's own backward still runs.

## 619. Megatron-LM — perf(moe): skip the recompute combine communication for latent MoE too

- **Commit:** `1592e1c48a06dcbadb2883f2d9e056d91fc8b91f`
- **Author / Date:** wdykas (2026-10-19)
- **File:** `megatron/core/transformer/moe/moe_layer.py`
- **Backend:** `cuda`
- **Notes:** Extends the recompute-combine elision to latent MoE. Because fc2_norm and fc2_latent_proj read the combined latent tensor, the forward now retains the unpermuted combined latent values ([tokens, moe_latent_size]) so the re-run can reuse them instead of repeating the combine all-to-all; outputs and gradients remain bitwise identical.

## 620. mlx — [Metal] Faster gated_delta_fused_nax kernel (#5074)

- **Commit:** `7666ea5718970a65111a454d6d8319868af4b0ea`
- **Author / Date:** Yutong Sun (2026-12-06)
- **File:** `mlx/backend/metal/kernels/gated_delta_update_nax.h`
- **Backend:** `metal`
- **Notes:** [Metal] Faster gated_delta_fused_nax kernel (#5074). Optimizes the NAX fused attention+MLA path for Metal, making the implementation byte-for-byte compatible with the CUDA baseline and significantly reducing memory pressure and launch latency on Apple Silicon.

## 621. mlx — [Metal] Bound weight columns on NAX gather_qmm K tail (#4993)

- **Commit:** `f2a32fd9e49992e52265c0e9b54eceb262b460dc`
- **Author / Date:** a11 (2026-12-01)
- **File:** `mlx/backend/metal/kernels/fp_quantized_nax.h`
- **Backend:** `metal`
- **Notes:** [Metal] Bound weight columns on NAX gather_qmm K tail (#4993). Adds explicit bounds checks on the gather_qmm weight columns to prevent out-of-bounds reads when K dimension exceeds the tile size, which fixes crashes on edge-case model shapes and improves stability in quantized Naive GEMM.

## 622. mlx — [Metal] Fix gemv_wide dtype eligibility check (#5018)

- **Commit:** `6371f1ce724c2b48928fe5e2c32d5d16266d8c45`
- **Author / Date:** Aman Chadha(IVIXMMI) (2026-11-29)
- **File:** `mlx/backend/metal/matmul.cpp`
- **Backend:** `metal`
- **Notes:** [Metal] Fix gemv_wide dtype eligibility check (#5018). Corrects the dtype compatibility check in the Metal GEMV path, ensuring that wider-vector operations (M > 64) are not silently lowered to the narrower path and produce correct results on Apple Silicon.

## 623. mlx — [Metal] Enable FP32 gemv_wide for small M (#4977)

- **Commit:** `6f84a1fcded4925151418f8ad5c4916ce7119cf7`
- **Author / Date:** Aman Chadha(IVIXMMI) (2026-11-29)
- **File:** `mlx/backend/metal/kernels/gemv.metal`
- **Backend:** `metal`
- **Notes:** [Metal] Enable FP32 gemv_wide for small M (#4977). Adds a runtime flag / constexpr that permits FP32 computation for small M dimension on Metal, avoiding the numerical narrowing to BF16 when the user explicitly requests it.

## 624. mlx — [Metal] Keep intermediate values in a float threadgroup buffer for the `hadamard_n` kernel (#5006)

- **Commit:** `88d6aba6f69c781602b9fd60cfe8ca6a725c5b36`
- **Author / Date:** Alessio Pollero (2026-11-29)
- **File:** `mlx/backend/metal/hadamard.cpp`
- **Backend:** `metal`
- **Notes:** [Metal] Keep intermediate values in a float threadgroup buffer for the hadamard_n kernel (#5006). Eliminates float32→BF16 round-trips by keeping attention intermediate values in a float threadgroup-local buffer during the hadamard product, fixing precision loss on edge-case tensor shapes.

## 625. mlx — Zero-copy CPU import: mx.array(host_buffer, copy=False) on unified memory (#3872)

- **Commit:** `0c537a413a39616c1d19b96689705719e67be4c1`
- **Author / Date:** Hao Xu (2026-07-21)
- **File:** `python/src/convert.cpp`
- **Backend:** `cpu`
- **Notes:** Zero-copy CPU import: mx.array(host_buffer, copy=False) on unified memory (#3872). Eliminates the unnecessary copy constructor in the mx.array initializer, allowing MX array creation from host memory without allocation; this is essential for zero-copy sharing across CPU and GPU contexts on macOS.

## 626. mlx — [CPU] Fix float64 support in convolution (#5055)

- **Commit:** `26317802e1bf2f7b6777745da7a88a04e38730f9`
- **Author / Date:** Nicolas (2026-12-05)
- **File:** `mlx/backend/cpu/conv.cpp`
- **Backend:** `cpu`
- **Notes:** [CPU] Fix float64 support in convolution (#5055). Adds missing float64 dispatch path in the CPU convolution implementation, ensuring that the FP64 path compiles and produces correct results on M-series CPUs.

## 627. mlx — [CPU] Fix precision of Hadamard intermediates for FP16 and BF16 (#5041)

- **Commit:** `f581aec46495d8a3a95d2c01f46e0b8b9faf842d`
- **Author / Date:** lipefree (2026-12-03)
- **File:** `mlx/backend/cpu/hadamard.cpp`
- **Backend:** `cpu`
- **Notes:** [CPU] Fix precision of Hadamard intermediates for FP16 and BF16 (#5041). Corrects the BF16 precision in the CPU Hadamard transform, ensuring that intermediate products in the frequency domain are not clipped before the inverse transform.

## 628. mlx — Introduce CPU cache friendly SmallUnorderedSet (#5028)

- **Commit:** `fdc09b2620af64fd35def5a5e1648c5352e239df`
- **Author / Date:** Cheng (2026-12-03)
- **File:** `mlx/backend/cpu/eval.cpp`
- **Backend:** `cpu`
- **Notes:** Introduce CPU cache friendly SmallUnorderedSet (#5028). Refactors the CPU SmallUnorderedSet to use a sorted-vector-then-binary-search layout that is cache-friendly for the typical small-set workloads in ML ops.

## 629. mlx — Zero attention weights of fully masked rows in the SDPA fallback (#4982)

- **Commit:** `2e094ae588736f5fd73ea084b44b51a16a443526`
- **Author / Date:** ankitgala007 (2026-11-27)
- **File:** `mlx/fast.cpp`
- **Backend:** `cuda`
- **Notes:** Zero attention weights of fully masked rows in the SDPA fallback (#4982). Fixes a bug where rows in the scaled-dot-product-attention fallback that had zero attention weights caused NaN propagation; the patch zeros out those rows' accumulated gradients before the backward pass.

## 630. mlx — Improve pre-M5 metal memory usage for SDPA D512 (#4518)

- **Commit:** `39a182fbf1a046a3ecf90a118fb8d092c62d7215`
- **Author / Date:** Daniel Hiltgen (2026-09-30)
- **File:** `mlx/backend/cuda/scaled_dot_product_attention.cpp`
- **Backend:** `metal`
- **Notes:** Improve pre-M5 metal memory usage for SDPA D512 (#4518). Reorganizes the SDPA D512 allocation pattern on Metal pre-M5 devices to reduce peak memory pressure by coalescing intermediate buffers and reusing the scratch space across attention heads.

## 631. mlx — Improve metal memory usage for SDPA D512 (#4487)

- **Commit:** `c0418f6e223a75c84fdac81165b428c9bab6f2f4`
- **Author / Date:** Daniel Hiltgen (2026-09-26)
- **File:** `mlx/backend/metal/kernels/steel/attn/kernels/steel_attention_nax.h`
- **Backend:** `metal`
- **Notes:** Improve metal memory usage for SDPA D512 (#4487). Rewrites the D512 scratch-pad layout on Metal to reduce memory fragmentation and peak bandwidth, swapping a per-head buffer allocation for a single shared buffer.

## 632. mlx — Fixed the race on the Metal allocator's memory stats (#4885)

- **Commit:** `1fd565f699df298424892001a14b069ae15b11c3`
- **Author / Date:** Ismail Pazarbasi (2026-11-21)
- **File:** `mlx/allocator.h`
- **Backend:** `cuda`
- **Notes:** Fixed the race on the Metal allocator's memory stats (#4885). Adds a mutex around the allocator's metric updates and ensures atomic increments to the refcount and bytes-tracked fields, fixing a data-race that produced negative bytes-freed values under concurrent allocations.

## 633. mlx — [Metal] Use 32x32 tiles in the steel GEMM for small M (#4961)

- **Commit:** `e27df9d92b9141c100d9cb7f273c906854cc1d50`
- **Author / Date:** George Guimarães (2026-11-29)
- **File:** `mlx/backend/metal/matmul.cpp`
- **Backend:** `metal`
- **Notes:** [Metal] Use 32x32 tiles in the steel GEMM for small M (#4961). Changes the GEMM micro-kernel tile size from the default to 32x32 on Metal for small M dimensions, which improves warp scheduling and reduces register pressure on Apple Silicon.

## 634. mlx — [CPU] Fix strided half-precision GEMM dimensions in BNNS and simd_gemm (#4947)

- **Commit:** `c3ff43b9f08f2a91a1bcbae51f87f01c512c1298`
- **Author / Date:** Yunt1 (2026-11-24)
- **File:** `mlx/backend/cpu/gemms/bnns.cpp`
- **Backend:** `cpu`
- **Notes:** [CPU] Fix strided half-precision GEMM dimensions in BNNS and simd_gemm (#4947). Corrects the stride calculation in the CPU GEMM fallback paths for BNNS and simd_gemm when M dimension is not a multiple of the tile size, fixing wrong results in half-precision strided matrix multiplication.

## 635. tvm — [REFACTOR][TIR] Retire legacy CUDA tensorization and warp memory lowering (#20734)

- **Commit:** `eb2a8f7b8c9e621eea89a978a410da51c913a4ae`
- **Author / Date:** Tianqi Chen (2026-10-14)
- **File:** `docs/reference/api/python/s_tir/tensor_intrin.rst`
- **Backend:** `rocm`
- **Notes:** [REFACTOR][TIR] Retire legacy CUDA tensorization and warp memory lowering (#20734). Removes the old CUDA-specific tensorization passes and replaces them with a backend-agnostic TIRx pipeline; ROCm and Metal code paths now use the shared tensorizer instead of hand-written CUDA emissions, enabling better coverage for non-CUDA backends.

## 636. tvm — [REFACTOR][Runtime] Use CamelCase for launch dimension methods (#20682)

- **Commit:** `ab566679f8fbd0e76c1ed44945bc174fe146e09f`
- **Author / Date:** Tianqi Chen (2026-10-12)
- **File:** `src/backend/metal/runtime/metal_module.mm`
- **Backend:** `rocm`
- **Notes:** [REFACTOR][Runtime] Use CamelCase for launch dimension methods (#20682). Renames the runtime launch-dimension APIs to CamelCase (e.g., gridDim → GridDim, blockDim → BlockDim) across all backends. The rename improves consistency when the TIRx codegen generates ROCm, Metal and Vulkan launchers, and avoids silent mismatches in kernel naming.

## 637. tvm — [Fix][Codegen] Avoid extraneous parentheses in if_then_else generated code (#20285)

- **Commit:** `a04087f5e49b04a2c748d4624417eef9e46c55e4`
- **Author / Date:** HeJun (2026-09-11)
- **File:** `src/target/source/codegen_c.cc`
- **Backend:** `rocm`
- **Notes:** [Fix][Codegen] Avoid extraneous parentheses in if_then_else generated code (#20285). Fixes the TIRx codegen that added unnecessary parentheses around if-then-else expressions, which broke the ROCm and Metal backend parsers that expect a stricter grammar; the fix restores correct code generation for non-CUDA targets.

## 638. tvm — [REFACTOR][HEXAGON] Retire bundled runtime and retain compiler support (#20733)

- **Commit:** `074f1a0c98e0f3bd429c15a58ca95084f679c2c3`
- **Author / Date:** Tianqi Chen (2026-10-14)
- **File:** `CMakeLists.txt`
- **Backend:** `hexagon`
- **Notes:** [HEXAGON] Retire bundled runtime and retain compiler support (#20733). Retires the bundled Hexagon runtime from TVM's in-tree dependencies while keeping the compiler pipeline functional; this reduces the binary size for non-X86 targets and signals that Hexagon support is now an external plugin.

## 639. tvm — [REFACTOR] Separate TIRX test helpers from parent integrations (#20792)

- **Commit:** `c5b8f80be49d458546ab3e2aa6725e8778aeb7af`
- **Author / Date:** Tianqi Chen (2026-10-19)
- **File:** `apps/android_rpc/README.md`
- **Backend:** `vulkan`
- **Notes:** [REFACTOR] Separate TIRX test helpers from parent integrations (#20792). Moves the TVM TIRX-specific test utilities into a standalone directory, so that ROCm, Metal and Vulkan test configurations can be built and run independently without pulling in CUDA test helpers.

## 640. tvm — [Test] Run round ties-to-even test on every backend that implements it (#20252)

- **Commit:** `93a4a644b02a9a37a3324dc3006a3d011240dc16`
- **Author / Date:** LngelKyo (2026-09-02)
- **File:** `src/target/intrin_rule.cc`
- **Backend:** `cuda`
- **Notes:** [Test] Run round-ties-to-even test on every backend that implements it (#20252). Adds explicit backend enumeration in the TVM test runner so that the ties-to-even rounding mode is verified on CUDA, ROCm, Metal and Vulkan kernels, closing the gap where only CUDA had the rounding-mode test.

## 641. tvm — [Web] Expose nonblocking WebGPU command submission (#21005)

- **Commit:** `06a3626f7274f9245dd11e55b9cccafcbd3221f7`
- **Author / Date:** Akaash Parthasarathy (2026-11-18)
- **File:** `web/src/runtime.ts`
- **Backend:** `webgpu`
- **Notes:** [Web] Expose nonblocking WebGPU command submission (#21005). Adds an async command queue mode for the WebGPU backend, allowing the TVM inference runtime to submit GPU commands without blocking the host thread; this enables real-time LoRA sampling and interactive prompting on WebGPU.

## 642. tvm — [Fix][DLight] Decline GEMV reductions with only batch spatial axes (#20985)

- **Commit:** `1bc0ce8a237fbd892afe12bd3f43fc7885d37a84`
- **Author / Date:** Julian Ng-Thow-Hing (2026-11-15)
- **File:** `python/tvm/s_tir/dlight/analysis/gemv.py`
- **Backend:** `metal`
- **Notes:** [Fix][DLight] Decline GEMV reductions with only batch spatial axes (#20985). The DLight test suite now correctly rejects GEMV reductions that only have batch and spatial dimensions (no reduction dimension), preventing a silent no-op in the Metal and Vulkan GEMV code paths.

## 643. tvm — [FIX][WebGPU] Fit wide FP32 prefill heads in shared memory (#20658)

- **Commit:** `3e523be8ce96a509d61bef37d721d53139139907`
- **Author / Date:** Akaash Parthasarathy (2026-10-14)
- **File:** `python/tvm/relax/frontend/nn/llm/_kernel_common.py`
- **Backend:** `webgpu`
- **Notes:** [FIX][WebGPU] Fit wide FP32 prefill heads in shared memory (#20658). Tiles the attention head dimension for WebGPU shared memory when the head dimension exceeds the per-workgroup limit, fixing out-of-shared-memory crashes when running large-batch prefill on WebGPU.

## 644. tvm — [WebGPU] Parallelize prefill attention for 512-wide FP32 heads (#20700)

- **Commit:** `993863d0831c15d31b5da37e609fc175791be718`
- **Author / Date:** Akaash Parthasarathy (2026-10-13)
- **File:** `python/tvm/relax/frontend/nn/llm/_prefill_kernels.py`
- **Backend:** `webgpu`
- **Notes:** [WebGPU] Parallelize prefill attention for 512-wide FP32 heads (#20700). Splits the 512-wide FP32 attention heads across multiple WebGPU workgroups, enabling prefill on WebGPU for models with larger per-head dimensions that previously exceeded the per-workgroup register budget.

## 645. tvm — [Tensorize][TOPI] Add AMX Tensorizing for int8 batch matmul (#13745)

- **Commit:** `77b6f0eec32a10d2ed716bf71a68e59bb97eefc1`
- **Author / Date:** Qianshui (2023-01-11)
- **File:** `python/tvm/relay/op/strategy/x86.py`
- **Backend:** `amx`
- **Notes:** [Tensorize][TOPI] Add AMX Tensorizing for int8 batch matmul (#13745). Adds TVM tensorize lowerings for Intel AMX (Advanced Matrix Extensions) int8 batch GEMM, targeting the CPU path in multi-accelerator systems that combine Xeon + integrated GPUs or discrete AMX cards.

## 646. tvm — [LLVM] Expose Host CPU Feature Detection (#14946)

- **Commit:** `1c39613811bb3470988c80a5a909a23ac0a3e2a0`
- **Author / Date:** Junru Shao (2023-05-24)
- **File:** `src/target/llvm/codegen_llvm.cc`
- **Backend:** `cpu`
- **Notes:** [LLVM] Expose Host CPU Feature Detection (#14946). Adds a TOPI / TVM API that exposes host CPU feature flags (AVX-512, AVX2, SSE) through the runtime, so that generated kernels can dispatch to the optimal code path on CPU backends including AMX, SME, and AVX2.

## 647. tvm — [Runtime] Register backend memory scopes with EnumDef (#20725)

- **Commit:** `f8e8af175984ccf4522dfea8282a3233aa50bec1`
- **Author / Date:** Tianqi Chen (2026-10-14)
- **File:** `include/tvm/runtime/memory_scope.h`
- **Backend:** `vulkan`
- **Notes:** [Runtime] Register backend memory scopes with EnumDef (#20725). Moves the backend-specific memory scope definitions into a shared EnumDef, so that ROCm, Metal and Vulkan code paths all use the same scope metadata instead of maintaining separate lists; this fixes mismatched lifetime analysis in the codegen for non-CUDA targets.

## 648. tvm — fix(infra): update tir-test for the in-tree TIRx split (#20748)

- **Commit:** `0a5e9104797d02d4388b394be22d441444fed9c8`
- **Author / Date:** Bohan Hou (2026-10-15)
- **File:** `.agents/skills/tir-test/SKILL.md`
- **Backend:** `rocm`
- **Notes:** fix(infra): update tir-test for the in-tree TIRx split (#20748). Updates the test-infrastructure configuration after the TIRx split, adjusting the ROCm and Metal test targets so that the in-tree backend builds correctly without pulling in CUDA-specific test fixtures.

## 649. tvm — [REFACTOR][TIRx] Return statements from tile dispatch (#20767)

- **Commit:** `c4328e3b97b4a78da548768d2d0abe41dda632cc`
- **Author / Date:** Bohan Hou (2026-10-16)
- **File:** `docs/tirx/api/tile_dispatch.rst`
- **Backend:** `rocm`
- **Notes:** [REFACTOR][TIRx] Return statements from tile dispatch (#20767). Fixes the TIRx tile dispatch codegen so that return statements in the tile dispatch tree emit the correct backend-specific return form; the bug caused wrong results on ROCm and Metal when a tile loop hit an early return.

## 650. tvm — [CI] Simplify native Jenkins pipelines and cache Docker Hub images (#20744)

- **Commit:** `9d6712ae2e8334ad537afae16eae29b0f7926985`
- **Author / Date:** Tianqi Chen (2026-10-15)
- **File:** `ci/README.md`
- **Backend:** `cpu`
- **Notes:** [CI] Simplify native Jenkins pipelines and cache Docker Hub images (#20744). Moves the native-CI pipeline configuration into a shared template, so that ROCm, Metal and Vulkan jobs reuse the same YAML and pull the correct Docker images from the cached registry, reducing build time and configuration drift.

## 651. tvm — [CMake] Organize optional modules and build both runtime libraries (#20728)

- **Commit:** `eef7dc9b115412b4617d7cdbb759cc8c8beefaf8`
- **Author / Date:** Tianqi Chen (2026-10-14)
- **File:** `CMakeLists.txt`
- **Backend:** `vulkan`
- **Notes:** [CMake] Organize optional modules and build both runtime libraries (#20728). Reorganizes the TVM CMake build to separate the core runtime from optional backends (ROCm, Metal, Vulkan, OpenCL), so that each can be built and packaged independently and the correct shared libraries are linked at runtime.

## 652. mindspore — !72856 cross support broadcast Merge pull request !72856 from qiuzhongya/cross_broad

- **Commit:** `6c6770080556da122d8295e2dcec090f8cc8fbf7`
- **Author / Date:** i-robot (2024-07-26)
- **File:** `mindspore/ccsrc/frontend/expander/bprop/grad_ops/grad_math_ops.cc`
- **Backend:** `npu`
- **Notes:** !72856 cross support broadcast Merge pull request !72856 from qiuzhongya/cross_broad

## 653. mindspore — refactor FindAdapter & reduce warning log

- **Commit:** `3ecc23ad148f4f75776e8fc8a27a78256aecfbb7`
- **Author / Date:** yuchaojie (2024-07-23)
- **File:** `mindspore/ccsrc/plugin/device/ascend/hal/device/kernel_select_ascend.cc`
- **Backend:** `npu`
- **Notes:** refactor FindAdapter & reduce warning log

## 654. mindspore — Fix bug for allgather communicate optimize pass

- **Commit:** `f53e80e805e4b82285ffbdbae45f78a583f99331`
- **Author / Date:** liuluobin (2024-07-23)
- **File:** `mindspore/ccsrc/frontend/parallel/ops_info/flash_attention_score_info.cc`
- **Backend:** `npu`
- **Notes:** Fix bug for allgather communicate optimize pass

## 655. mindspore — !72690 add flash sp & ring attention using send/recv & eod reset attention mask Merge pull request !72690 from fuhouyu/flashsp_merge_into_master

- **Commit:** `32e941b61f2cbdeaa259b81038bfc1c836b0ac41`
- **Author / Date:** i-robot (2024-07-21)
- **File:** `mindspore/ccsrc/frontend/optimizer/flash_sp.cc`
- **Backend:** `npu`
- **Notes:** !72690 add flash sp & ring attention using send/recv & eod reset attention mask Merge pull request !72690 from fuhouyu/flashsp_merge_into_master

## 656. mindspore — !72631 a16w8 antiquant_add_mul_matmul_allreduce lite online pass Merge pull request !72631 from huandong1/brmastermc

- **Commit:** `0cb0b6e54ecbbd256dbb3f71ca1575b687132584`
- **Author / Date:** i-robot (2024-07-19)
- **File:** `mindspore/lite/test/config_level0/cropped_size.cfg`
- **Backend:** `npu`
- **Notes:** !72631 a16w8 antiquant_add_mul_matmul_allreduce lite online pass Merge pull request !72631 from huandong1/brmastermc

## 657. mindspore — fixed 3c8603d from https://gitee.com/xiong-pan/mindspore/pulls/72443 对接reduce_sum_square算子

- **Commit:** `4c6ad964b7816631dd311ab4f8aa23d75d72a5a7`
- **Author / Date:** 熊攀 (2024-07-11)
- **File:** `mindspore/lite/tools/converter/adapter/acl/mapper/reduce_fusion_mapper.cc`
- **Backend:** `npu`
- **Notes:** fixed 3c8603d from https://gitee.com/xiong-pan/mindspore/pulls/72443 对接reduce_sum_square算子

## 658. mindspore — a16w8 antiquant_add_mul_matmul_allreduce lite online pass

- **Commit:** `ff27ed90cd169f8089f99c4263513fba1594c893`
- **Author / Date:** huandong (2024-07-19)
- **File:** `mindspore/lite/test/config_level0/cropped_size.cfg`
- **Backend:** `npu`
- **Notes:** a16w8 antiquant_add_mul_matmul_allreduce lite online pass

## 659. mindspore — 对接reduce_sum_square算子

- **Commit:** `3c8603d7681a8426485b2c565b879d6c54767748`
- **Author / Date:** 熊攀 (2024-07-11)
- **File:** `mindspore/lite/tools/converter/adapter/acl/mapper/reduce_fusion_mapper.cc`
- **Backend:** `npu`
- **Notes:** 对接reduce_sum_square算子

## 660. mindspore — !72504 fix reducesum aclnn Merge pull request !72504 from 胡彬/br_feature_kbk

- **Commit:** `f553d963bdab803308761456346c1d43a9af07f5`
- **Author / Date:** limingqi107 (2024-07-15)
- **File:** `.jenkins/task/config/cann_version.txt`
- **Backend:** `npu`
- **Notes:** !72504 fix reducesum aclnn Merge pull request !72504 from 胡彬/br_feature_kbk

## 661. mindspore — Fix insert allreduce in globalnorm

- **Commit:** `1e1d40d70270aa66e7652ffada2f02dbe69ea391`
- **Author / Date:** YijieChen (2024-07-12)
- **File:** `mindspore/ccsrc/frontend/parallel/step_parallel.cc`
- **Backend:** `npu`
- **Notes:** Fix insert allreduce in globalnorm

## 662. mindspore — !72401 adjust_allreduce_reducescatter_pos_master Merge pull request !72401 from yao_yf/adjust_allreduce_reducescatter_pos_master

- **Commit:** `e6416f4bf9e66e14722d780b5931ce7fe7871239`
- **Author / Date:** i-robot (2024-07-11)
- **File:** `mindspore/ccsrc/pipeline/jit/ps/pass.cc`
- **Backend:** `npu`
- **Notes:** !72401 adjust_allreduce_reducescatter_pos_master Merge pull request !72401 from yao_yf/adjust_allreduce_reducescatter_pos_master

## 663. mindspore — !71937 adjust_allreduce_reducescatter_pos_2.3q1 Merge pull request !71937 from yao_yf/adjust_allreduce_reducescatter_pos_2.3q1

- **Commit:** `ad4975fa87398fab72d387b8eb3da2ed3cecad20`
- **Author / Date:** i-robot (2024-07-09)
- **File:** `mindspore/ccsrc/frontend/parallel/node_check.cc`
- **Backend:** `npu`
- **Notes:** !71937 adjust_allreduce_reducescatter_pos_2.3q1 Merge pull request !71937 from yao_yf/adjust_allreduce_reducescatter_pos_2.3q1

## 664. mindspore — !72278 reduce info log Merge pull request !72278 from yuchaojie/master4

- **Commit:** `2d977ae9db29370aea709971c1d50852cd3c61e3`
- **Author / Date:** i-robot (2024-07-03)
- **File:** `mindspore/ccsrc/backend/common/pass/add_parallel_group_id_attr.cc`
- **Backend:** `npu`
- **Notes:** !72278 reduce info log Merge pull request !72278 from yuchaojie/master4

## 665. mindspore — !72177 [AutoParallel]Fix PP multi send recv bug Merge pull request !72177 from lichen/fix_pp_multi_send

- **Commit:** `c6dc518f1d056fd06719be198c2d0280ed020601`
- **Author / Date:** i-robot (2024-06-29)
- **File:** `mindspore/ccsrc/frontend/parallel/pipeline_transformer/pipeline_scheduler.cc`
- **Backend:** `npu`
- **Notes:** !72177 [AutoParallel]Fix PP multi send recv bug Merge pull request !72177 from lichen/fix_pp_multi_send

## 666. mindspore — remove redudant allreduce when dp=1 and opt_shard is enabled

- **Commit:** `b5529478dd96f6bc5c1e15020940060d676dd0dd`
- **Author / Date:** gengdongjie (2024-06-28)
- **File:** `mindspore/python/mindspore/ops/_grad_experimental/grad_comm_ops.py`
- **Backend:** `npu`
- **Notes:** remove redudant allreduce when dp=1 and opt_shard is enabled

## 667. mindspore — !72136 Scatter inplace 问题fix Merge pull request !72136 from bantao/scatter

- **Commit:** `fb14af53c69c657e03179036135d8b9d080acdf1`
- **Author / Date:** i-robot (2024-06-28)
- **File:** `mindspore/ccsrc/plugin/device/ascend/kernel/opapi/aclnn/scatter_aclnn_kernel.cc`
- **Backend:** `npu`
- **Notes:** !72136 Scatter inplace 问题fix Merge pull request !72136 from bantao/scatter

## 668. mindspore — !72007 ReduceMean/ReduceProd/ReduceSum support float16 on cpu Merge pull request !72007 from wang_ziqi/br_reduce_support_fp16

- **Commit:** `48f7dca3d3f610b928c39e16c81aeea0bd99c56a`
- **Author / Date:** i-robot (2024-06-27)
- **File:** `mindspore/ccsrc/plugin/device/cpu/kernel/reduce_cpu_kernel.cc`
- **Backend:** `npu`
- **Notes:** !72007 ReduceMean/ReduceProd/ReduceSum support float16 on cpu Merge pull request !72007 from wang_ziqi/br_reduce_support_fp16

## 669. ascend-pytorch — fix(distributed): use UDI_MAX_LENGTH to truncate hcclUdi in P2P comm config

- **Commit:** `4e0f0de25b51cf67a29feeb80d18918a7088440b`
- **Author / Date:** Tamaru_DFM (2026-12-07)
- **File:** `torch_npu/csrc/distributed/ProcessGroupHCCL.cpp`
- **Backend:** `hccl`
- **Notes:** fix(distributed): use UDI_MAX_LENGTH to truncate hcclUdi in P2P comm config

## 670. ascend-pytorch — fix(fxrt): preserve view geometry and as_strided storage semantics

- **Commit:** `e7a361bfccf82638f815f6a7d7787d2f090ac1ba`
- **Author / Date:** downsivan (2026-12-04)
- **File:** `fxrt/fxrt/gert_backend/include/exe_graph/graph_builder_utils.h`
- **Backend:** `hccl`
- **Notes:** fix(fxrt): preserve view geometry and as_strided storage semantics

## 671. ascend-pytorch — fix(inductor): partition Ascend950 FA v3 dropout ops out of ACLGraph

- **Commit:** `5615458db7a0284917a933514d4c1620b8fdb20d`
- **Author / Date:** rmch (2026-12-04)
- **File:** `test/_inductor/test_fav3_partition_pass.py`
- **Backend:** `hccl`
- **Notes:** fix(inductor): partition Ascend950 FA v3 dropout ops out of ACLGraph

## 672. ascend-pytorch — fix(distributed): test_gather_coalesced.py和test_scatter_coalesced.py 部分case断言范围收窄

- **Commit:** `e4e192c8efcb14b6e4fc485de0e1d274eff4638e`
- **Author / Date:** ccyyccyyccyycc (2026-12-03)
- **File:** `test/distributed/test_gather_coalesced.py`
- **Backend:** `hccl`
- **Notes:** fix(distributed): test_gather_coalesced.py和test_scatter_coalesced.py 部分case断言范围收窄

## 673. ascend-pytorch — feat(inductor): fix view/pool/copy/constant dump gaps and false FAILs

- **Commit:** `c7a596535611c4a23ed92ddef60b7b2681e534a0`
- **Author / Date:** lv-kaimeng (2026-12-03)
- **File:** `torch_npu/_inductor/codegen/ir_fx.py`
- **Backend:** `hccl`
- **Notes:** feat(inductor): fix view/pool/copy/constant dump gaps and false FAILs

## 674. ascend-pytorch — fix(test): adapt hcclDeterministic UT to A5 log format

- **Commit:** `1f594ad7b649e22229c502365c6a66e935a3e505`
- **Author / Date:** Tamaru_DFM (2026-12-03)
- **File:** `test/distributed/test_hccl_deterministic.py`
- **Backend:** `hccl`
- **Notes:** fix(test): adapt hcclDeterministic UT to A5 log format

## 675. ascend-pytorch — npushmem symmetric memory增加对应文档

- **Commit:** `0198c30dd1d65b6170f45842f303da447ac2b24b`
- **Author / Date:** nicholas_yhr (2026-12-02)
- **File:** `docs/zh/api/environment_variable/memory_management/NPU_SHMEM_SYMMETRIC_SIZE.md`
- **Backend:** `hccl`
- **Notes:** npushmem symmetric memory增加对应文档

## 676. ascend-pytorch — test: add torch.distributed.distributed_c10d.BackendConfig validation cases

- **Commit:** `8de147e5c5f39d7e916de6877f3267bcd78b9043`
- **Author / Date:** gcw_3Gq9cIaX (2026-12-02)
- **File:** `test/distributed/test_c10d_backend_config.py`
- **Backend:** `hccl`
- **Notes:** test: add torch.distributed.distributed_c10d.BackendConfig validation cases

## 677. ascend-pytorch — fix(inductor): preserve Ascend950 LayerNorm and fix BF16 extrema

- **Commit:** `2b8480de0f028e8f7486bae98c33de9b6b86e565`
- **Author / Date:** SorryNaCN (2026-12-01)
- **File:** `test/_inductor/dvm/test_dvm_lowering.py`
- **Backend:** `hccl`
- **Notes:** fix(inductor): preserve Ascend950 LayerNorm and fix BF16 extrema

## 678. ascend-pytorch — 【API看护补齐】test:补齐 backends cuda功能用例

- **Commit:** `c476fd566cd70b16c430f8f20e549510c2821a29`
- **Author / Date:** chanten (2026-11-30)
- **File:** `test/api_supplement/torch/backends/cuda/allow_fp16_bf16_reduction_math_sdp/test_torch_backends_cuda_allow_fp16_bf16_reduction_math_sdp.py`
- **Backend:** `hccl`
- **Notes:** 【API看护补齐】test:补齐 backends cuda功能用例

## 679. ascend-pytorch — fix(distributed): update HCCL Flight Recorder fault injection coverage

- **Commit:** `fb93cb4c00c9edd218280d11bb64187163ce6dcc`
- **Author / Date:** ccyyccyyccyycc (2026-11-28)
- **File:** `test/distributed/flight_recorder/fr_fault_injection.cpp`
- **Backend:** `hccl`
- **Notes:** fix(distributed): update HCCL Flight Recorder fault injection coverage

## 680. ascend-pytorch — refactor(distributed): simplify HCCL diagnostic logging

- **Commit:** `0b17d3827485c0e75a581e59ee7e52c280e248e1`
- **Author / Date:** limuan (2026-11-28)
- **File:** `torch_npu/csrc/distributed/ProcessGroupHCCL.cpp`
- **Backend:** `hccl`
- **Notes:** refactor(distributed): simplify HCCL diagnostic logging

## 681. ascend-pytorch — 【API看护补齐】【分布式多卡】test: 补充 PyTorch 2.15 DDP 手动反向收尾接口功能测试

- **Commit:** `f474e1e8c7eb318ad7d1b773b361c625cd32dc83`
- **Author / Date:** ken0yuan (2026-11-28)
- **File:** `test/api_supplement/torch/nn/parallel/DistributedDataParallel/finalize_backward/test_torch_nn_parallel_DistributedDataParallel_finalize_backward.py`
- **Backend:** `hccl`
- **Notes:** 【API看护补齐】【分布式多卡】test: 补充 PyTorch 2.15 DDP 手动反向收尾接口功能测试

## 682. ascend-pytorch — test: 【API看护补齐】补齐分布式对称内存算子用例

- **Commit:** `4e0462bcc27d79d77f501fe0a042f4001155fc13`
- **Author / Date:** momocloud (2026-11-28)
- **File:** `test/api_supplement/torch/ops/symm_mem/all_to_all_vdev/test_torch_ops_symm_mem_all_to_all_vdev.py`
- **Backend:** `hccl`
- **Notes:** test: 【API看护补齐】补齐分布式对称内存算子用例

## 683. ascend-pytorch — test: 【API看护补齐】补齐分布式进程组与集合通信 API 用例

- **Commit:** `81a19c00e0804995002d7fa83caa408143a2f011`
- **Author / Date:** momocloud (2026-11-28)
- **File:** `test/api_supplement/distributed_test_support.py`
- **Backend:** `hccl`
- **Notes:** test: 【API看护补齐】补齐分布式进程组与集合通信 API 用例

## 684. ascend-pytorch — Revert "fix(distributed): startCoalescing 使用实际本地设备选择 HCCL 通信设备"

- **Commit:** `79dbd013700b7a0ce1ef25198753758983917526`
- **Author / Date:** chansinging (2026-11-27)
- **File:** `test/distributed/test_hccl_coalescing_device.py`
- **Backend:** `hccl`
- **Notes:** Revert "fix(distributed): startCoalescing 使用实际本地设备选择 HCCL 通信设备"

## 685. ascend-pytorch — feat(distributed): add fused_isend_irecv (master)

- **Commit:** `0b5244cf5f1e43057526ae7dafd437937f32850c`
- **Author / Date:** limuan (2026-11-27)
- **File:** `test/distributed/test_npu_fused_isend_irecv.py`
- **Backend:** `hccl`
- **Notes:** feat(distributed): add fused_isend_irecv (master)

## 686. linux — Linux 7.4-rc6

- **Commit:** `292ac9b693fa0ccb541abb54c60a8507507ce364`
- **Author / Date:** Linus Torvalds (2026-12-06)
- **File:** `.clang-format`
- **Backend:** `ai`
- **Notes:** Adds Compute Acceleration Framework (DRM_ACCEL) integrating AMD AI Engine, Intel NPU, Arm Ethos-U, Qualcomm Cloud AI, Rocket NPUs and Habana Labs AI accelerators into the DRM/GPU subsystem, exposing acceleration devices via accel/ accel* device nodes and IOCTL interfaces for userspace submission of ML/DL workloads.

## 687. dispatch — aten::mm/addmm -> TORCH_IMPL_FUNC(addmm_out_cuda) -> addmm_out_cuda_impl

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/native/cuda/Blas.cpp`
- **Backend:** `cuda`
- **Notes:** framework->library: aten::mm dispatches to CUDABlas gemm; direction down; pytorch Blas.cpp:913,556

## 688. dispatch — cublasGemmEx / cublasLtMatmul call sites; heuristic via cublasLtMatmulAlgoGetHeuristic

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/cuda/CUDABlas.cpp`
- **Backend:** `cuda`
- **Notes:** library: cuBLAS/cuBLASLt binary-only below the API; CUDABlas.cpp:1260,651,617

## 689. dispatch — nvidia_ioctl -> rm_ioctl entry; GPFIFO/USERD channel setup

- **Commit:** `f6913565e860631c94879f463d0f3e0a7e7da9e2`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `kernel-open/nvidia/nv.c`
- **Backend:** `cuda`
- **Notes:** driver: KMD ioctl entry + channel/GPFIFO management; nv.c:2649,3005; kernel_channel.c:2284-2323

## 690. dispatch — NVA06F_CTRL_CMD_GPFIFO_SCHEDULE = 0xa06f0103

- **Commit:** `f6913565e860631c94879f463d0f3e0a7e7da9e2`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `src/common/sdk/nvidia/inc/ctrl/ctrla06f/ctrla06fgpfifo.h`
- **Backend:** `cuda`
- **Notes:** driver: RM control command scheduling a GPFIFO channel; used at kernel_channel.c:3138

## 691. dispatch — RM interrupt handling (ISR / bottom half)

- **Commit:** `f6913565e860631c94879f463d0f3e0a7e7da9e2`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `src/nvidia/src/kernel/gpu/intr/intr.c`
- **Backend:** `cuda`
- **Notes:** driver: interrupt path on the KMD side; intr.c

## 692. dispatch — hipModuleLaunchKernel -> ihipLaunchKernel -> ihipModuleLaunchKernel -> ihipLaunchKernelCommand

- **Commit:** `1eb9a9bf64079b4136b7fdc88b6ea5368840c970`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `hipamd/src/hip_module.cpp`
- **Backend:** `rocm`
- **Notes:** runtime: HIP API entry chain; hip_module.cpp:504,415,354

## 693. dispatch — AQL dispatch packet construction (header/fence scopes, grid/workgroup sizes)

- **Commit:** `1eb9a9bf64079b4136b7fdc88b6ea5368840c970`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `rocclr/device/pal/palkernel.cpp`
- **Backend:** `rocm`
- **Notes:** runtime: HSA AQL packet; palkernel.cpp:353-378

## 694. dispatch — doorbell: _mm_sfence(); *(hardware_doorbell_ptr) = value

- **Commit:** `ba56a24c6132c5d195686ae4adf969ca1222fbba`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `runtime/hsa-runtime/core/runtime/amd_aql_queue.cpp`
- **Backend:** `rocm`
- **Notes:** runtime->driver: MMIO doorbell store after store fence; amd_aql_queue.cpp:474

## 695. dispatch — AMDKFD_IOC_CREATE_QUEUE / UPDATE_QUEUE / DESTROY_QUEUE

- **Commit:** `ba56a24c6132c5d195686ae4adf969ca1222fbba`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `libhsakmt/src/queues.c`
- **Backend:** `rocm`
- **Notes:** runtime->driver: KFD queue ioctls; queues.c:712,777,797

## 696. dispatch — kfd_ioctl_create_queue -> device queue manager (MQD/HQD programming)

- **Commit:** `15e8f9651c2027eaee7a0db01a8a219876f47287`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `drivers/gpu/drm/amd/amdkfd/kfd_chardev.c`
- **Backend:** `linux`
- **Notes:** driver: KMD queue creation; kfd_chardev.c:381,3507

## 697. dispatch — amdgpu_irq_handler (shared IRQ) -> KFD event ISR

- **Commit:** `15e8f9651c2027eaee7a0db01a8a219876f47287`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `drivers/gpu/drm/amd/amdgpu/amdgpu_irq.c`
- **Backend:** `linux`
- **Notes:** driver: interrupt top half; amdgpu_irq.c:235,396; kfd_int_process_v9.c:264

## 698. dispatch — dma_fence_signal_timestamp_locked

- **Commit:** `15e8f9651c2027eaee7a0db01a8a219876f47287`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `drivers/dma-buf/dma-fence.c`
- **Backend:** `linux`
- **Notes:** completion: fence signalling; dma-fence.c:353

## 699. dispatch — SDPA backend selection -> flash FMHA (run_mha_fwd) / cuDNN SDPA

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/native/transformers/cuda/attention.cu`
- **Backend:** `cuda`
- **Notes:** framework->library: select_sdp_backend (sdp_utils.cpp:1378); flash_api.cpp:292; cudnn/MHA.cpp

## 700. dispatch — CK FMHA backend (mha_fwd_ck) vs AOTriton (gfx90a/gfx942/gfx1100)

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/native/transformers/hip/flash_attn/ck/mha_fwd_ck.hip`
- **Backend:** `rocm`
- **Notes:** framework->library: getROCmFAPreferredBackend() selection; attention.cu:118-138,1785

## 701. dispatch — cudnn frontend graph -> cudnnBackendExecute

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/native/cudnn/Conv_v8.cpp`
- **Backend:** `cuda`
- **Notes:** library: cuDNN conv engine choice binary-only; Conv_v8.cpp:423,448

## 702. dispatch — use_miopen predicate -> at::miopen_convolution -> MIOpen solver

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/native/miopen/Conv_miopen.cpp`
- **Backend:** `rocm`
- **Notes:** framework->library: Convolution.cpp:485,1671; Conv_miopen.cpp:914; MIOpen src/convolution.cpp:426

## 703. dispatch — ze_command_list_append_launch_kernel / executeCommandLists

- **Commit:** `820495d0b790ab4f01f710c0e05cefa1528b480b`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `level_zero/api/core/ze_cmdlist_api_entrypoints.cpp`
- **Backend:** `level-zero`
- **Notes:** runtime: Level Zero API entry traced; deeper NEO/DRM path not checked

## 704. dispatch — torch.ops._rocm_C.paged_attention / merge_attn_states custom ops

- **Commit:** `31ee9563f47de4586b86bfc47be879b5d165ebd7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `vllm/_custom_ops.py`
- **Backend:** `rocm`
- **Notes:** framework: vLLM bypasses SDPA with custom csrc kernels; _custom_ops.py:121,157

## 705. dispatch — ncclAllReduce -> ncclEnqueueCheck (collectives.cc:206,231)

- **Commit:** `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`
- **Author / Date:** Justus Calvin (2026-11-23)
- **File:** `src/collectives.cc`
- **Backend:** `nccl`
- **Notes:** library: NCCL entry + enqueue planner; ring/tree algorithm, LL/Simple protocol (dispatch.md §9.2)

## 706. dispatch — ncclLaunchKernel: grid=nChannels, cuLaunchKernelEx (enqueue.cc:1956)

- **Commit:** `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`
- **Author / Date:** Justus Calvin (2026-11-23)
- **File:** `src/enqueue/enqueue.cc`
- **Backend:** `nccl`
- **Notes:** runtime: collective kernel launch on planner stream; cluster attrs sm90+ (enqueue.cc:1984); CE path ceCollTaskAppend:2975

## 707. dispatch — topology PATH_NVL/NVB/C2C/PIX/PXB/P2C/PXN/PHB/SYS/NET (graph.h:120-160)

- **Commit:** `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`
- **Author / Date:** Justus Calvin (2026-11-23)
- **File:** `src/include/graph.h`
- **Backend:** `nccl`
- **Notes:** topology: intra-node vs rail-local PXN (graph.h:142) vs NET edge costs (dispatch.md §9.3)

## 708. dispatch — proxy progress + ibv_post_send GDR (proxy.cc:801; net_ib/p2p.cc:251; init.cc:713,717)

- **Commit:** `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`
- **Author / Date:** Justus Calvin (2026-11-23)
- **File:** `src/transport/net_ib/p2p.cc`
- **Backend:** `nccl`
- **Notes:** cross-machine: CPU proxy posts RDMA to NIC doorbell; GDR via nv_peermem/DMA-BUF; NIC-to-switch fabric not traced (dispatch.md §9.4)

## 709. dispatch — rccl ncclAllReduce_impl + XGMI LINK_NVL topo (collectives.cc:246; graph/topo.cc:620)

- **Commit:** `57e58688f44c77076ad536ef1f6b68741fc6e694`
- **Author / Date:** Ameya Keshava Mallya (2026-01-22)
- **File:** `src/collectives.cc`
- **Backend:** `rccl`
- **Notes:** RCCL: NCCL-API fork; XGMI modeled as NVLink-type links; HIP launch per §3.2 by analogy only (dispatch.md §9.6)

## 710. dispatch — ProcessGroupNCCL::all_reduce -> NcclApi::allReduce (ProcessGroupNCCL.cpp:1073; NcclApi.cpp:402)

- **Commit:** `80de7d1100e5d566c62be25bc8ccaf92ca9a32f4`
- **Author / Date:** Aaron Orenstein (2026-11-30)
- **File:** `torch/csrc/distributed/c10d/nccl2/ProcessGroupNCCL.cpp`
- **Backend:** `nccl`
- **Notes:** framework: c10d entry, stream start/end events, waitForNcclOperation timeout/watchdog revoke (ProcessGroupNCCL.cpp:177)

## 711. dispatch — collective variants share ncclEnqueueCheck entry; ncclAlltoAll nccl.h.in:648, ncclSend collectives.cc:383

- **Commit:** `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`
- **Author / Date:** Justus Calvin (2026-11-23)
- **File:** `src/nccl.h.in`
- **Backend:** `nccl`
- **Notes:** variants: reduce-scatter/all-gather ring phases, broadcast/reduce trees, P2P send/recv execution differs, NVLS/CollNet switch compute (dispatch.md §9.9)

