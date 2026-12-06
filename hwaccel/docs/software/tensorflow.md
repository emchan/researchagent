# Findings — tensorflow

Generated from [`findings.db`](../../findings.db) — 30 findings across 6 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `opencl` | 10 | `ca947d53a583` (2026-11-24) | Disable KCFI on OpenCL driver calls in TFLite GPU delegate. |
| `triton` | 7 | `a48285a5614a` (2026-11-30) | Support HLO reverse in XTile and XLA:GPU Triton codegen |
| `vulkan` | 5 | `557598be3233` (2022-08-22) | Using special version of PerformReadPerChannelSelector for Adreno in Vulkan API. |
| `rocm` | 4 | `e8cf9e2f5ed0` (2026-11-27) | PR #54001: [ROCm] Non-temporal cache hints for gfx950 |
| `oneapi` | 3 | `491cd4a15dd9` (2026-11-30) | PR #52930: [XLA:GPU][oneAPI] Upgrade to oneCCL 2022.2.0 |
| `metal` | 1 | `9bd5b21919f3` (2026-11-09) | Upgrade TFLite Metal GPU delegate language selection up to Metal 3.2. |
| **all** | **30** | | |

## Findings

### 1. Introduce Vulkan API with integration tests.

- **Commit:** `7f2d8106f5d1dafde01a02c5bc442f5e9e20357f`
- **Author / Date:** Fabio Riccardi (2020-05-26)
- **File:** `tensorflow/lite/delegates/gpu/api.cc`
- **Backend:** `vulkan`
- **Notes:** Introduces the Vulkan API with integration tests, the foundation of TFLite's Vulkan GPU backend.

### 2. Add experimental Vulkan support to TFLite delegate.

- **Commit:** `5874c1424db542293276cdaeb21f8de9febabd60`
- **Author / Date:** Fabio Riccardi (2020-09-10)
- **File:** `tensorflow/lite/delegates/gpu/delegate.h`
- **Backend:** `vulkan`
- **Notes:** Adds experimental Vulkan support to the TFLite delegate, enabling GPU delegation on Vulkan 1.1+ devices.

### 3. Get the TFLite Vulkan backend to work on iOS and macOS with MoltenVK.

- **Commit:** `b38cb7c7a1b3a3a789528601f043ca036691d4d7`
- **Author / Date:** Fabio Riccardi (2020-03-31)
- **File:** `tensorflow/lite/delegates/gpu/common/gpu_info.h`
- **Backend:** `vulkan`
- **Notes:** Ports the TFLite Vulkan backend to work on iOS and macOS via MoltenVK, expanding Vulkan to Apple platforms.

### 4. Using special version of PerformReadPerChannelSelector for Adreno in Vulkan API.

- **Commit:** `557598be3233b8d27a71dec219962a2385041a6e`
- **Author / Date:** Raman Sarokin (2022-08-22)
- **File:** `tensorflow/lite/delegates/gpu/common/task/tensor_desc.cc`
- **Backend:** `vulkan`
- **Notes:** Uses a special PerformReadPerChannelSelector variant for Adreno GPUs in the Vulkan API, working around a mobile-GPU quirk.

### 5. Add Vulkan memory objects to TfLite GPU API.

- **Commit:** `25a06bc503c7d07ffc5480ac107e3c8681937971`
- **Author / Date:** A. Unique TensorFlower (2020-01-09)
- **File:** `tensorflow/lite/delegates/gpu/api.h`
- **Backend:** `vulkan`
- **Notes:** Adds Vulkan memory objects to the TfLite GPU API for managing device-visible memory on Vulkan.

### 6. PR #54001: [ROCm] Non-temporal cache hints for gfx950

- **Commit:** `e8cf9e2f5ed08e2507247e84259a31bac13685a0`
- **Author / Date:** zoranjovanovic-ns (2026-11-27)
- **File:** `third_party/xla/xla/backends/gpu/codegen/emitters/mlir_kernel_emitter_test.cc`
- **Backend:** `rocm`
- **Notes:** Adds non-temporal cache hints for gfx950 (CDNA4 / MI350) in the ROCm backend, optimizing cache behavior on AMD GPUs.

### 7. PR #53375: [ROCm] Enable and fix some of the Triton tests on ROCm

- **Commit:** `4ab9ec07a488972770e4d8000b7d4fd3fbded708`
- **Author / Date:** Milica Makevic (2026-11-26)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/support.cc`
- **Backend:** `rocm`
- **Notes:** Enables and fixes Triton tests on ROCm, improving Triton codegen portability to AMD GPUs.

### 8. PR #52810: [GPU][ROCm] Request exportable (POSIX fd) handles for VMM allocations

- **Commit:** `033acd431187b02711426f1275831e52754d7754`
- **Author / Date:** Maxime France-Pillois (2026-11-19)
- **File:** `third_party/xla/xla/stream_executor/rocm/rocm_vmm_allocator.h`
- **Backend:** `rocm`
- **Notes:** Requests exportable (POSIX fd) handles for VMM (virtual memory manager) allocations on ROCm, enabling host-device memory sharing/export.

### 9. PR #52998: [XLA:GPU][ROCm] Use the device warp size in coalescing analysis

- **Commit:** `af20b7503775d3f3b0098a662d2c9fb7f127fb25`
- **Author / Date:** Aleksei Nurmukhametov (2026-11-25)
- **File:** `third_party/xla/xla/backends/gpu/cost_model/coalescing_analysis.cc`
- **Backend:** `rocm`
- **Notes:** Uses the device warp size (instead of a hard-coded value) in coalescing analysis for ROCm, improving memory-coalescing decisions on AMD wavefronts.

### 10. [XLA:GPU] Support sign in the block-level Triton emitter.

- **Commit:** `211fc6c652e3aea1ea202d63193ec44439154196`
- **Author / Date:** Vladimir Suvorov (2026-11-27)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/support.cc`
- **Backend:** `triton`
- **Notes:** Adds sign support to the block-level Triton emitter, extending XLA Triton codegen (used for AMD/NVIDIA) with sign operations.

### 11. Support HLO reverse in XTile and XLA:GPU Triton codegen

- **Commit:** `a48285a5614a75538aa62d884d76e092a58ca99c`
- **Author / Date:** Alexander Belyaev (2026-11-30)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/ir/triton_xla_ops.cc`
- **Backend:** `triton`
- **Notes:** Supports HLO reverse in XTile and XLA:GPU Triton codegen, extending the Triton-based code generation backend.

### 12. [XLA:GPU] Switch one-shot Triton all-reduce to push writes

- **Commit:** `a8856ffea9c55bb4d54c59362a8c426662824fc5`
- **Author / Date:** Levon Ter-Grigoryan (2026-11-30)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/collective_emitter.cc`
- **Backend:** `triton`
- **Notes:** Switches the one-shot Triton all-reduce to push writes, a performance improvement for Triton-generated collectives.

### 13. [XLA:GPU] Allow reverse scans in Triton.

- **Commit:** `921846ca23aab896f64107772e80b6b8f88c103c`
- **Author / Date:** Christian Sigg (2026-11-26)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/support.cc`
- **Backend:** `triton`
- **Notes:** Allows reverse scans in Triton codegen, broadening the Triton emitter's supported HLO.

### 14. [XLA:GPU] Emit two-shot Triton AllGather into symmetric peer output buffers.

- **Commit:** `ff4121e6acc9306206589440bbf068ba9c54ad2e`
- **Author / Date:** Sohaib Iftikhar (2026-11-25)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/collective_emitter.cc`
- **Backend:** `triton`
- **Notes:** Emits two-shot Triton AllGather into symmetric peer output buffers, optimizing collective communication codegen.

### 15. [XLA:GPU] Allow Triton scans over a dimension that is not logically last.

- **Commit:** `b35aeaca374037369fb974fec25bf48e2d05781c`
- **Author / Date:** Christian Sigg (2026-11-25)
- **File:** `third_party/xla/xla/backends/gpu/codegen/triton/fusion.cc`
- **Backend:** `triton`
- **Notes:** Allows Triton scans over a dimension that is not logically last, extending non-trivial Triton codegen support.

### 16. Update default Triton GEMM configs for VR200

- **Commit:** `34eafdbbca2199b62e23bcb57b3199c637332a13`
- **Author / Date:** Joshua Lang (2026-11-24)
- **File:** `third_party/xla/xla/backends/gpu/autotuner/triton/default_configs/vr200.txtpb`
- **Backend:** `triton`
- **Notes:** Updates default Triton GEMM configs for VR200 (next-gen GPU), tuning the Triton GEMM autotuner configs.

### 17. PR #52930: [XLA:GPU][oneAPI] Upgrade to oneCCL 2022.2.0

- **Commit:** `491cd4a15dd925d9085ed978e60b71aeb1f45cc3`
- **Author / Date:** Nhat Le (2026-11-30)
- **File:** `third_party/xla/third_party/oneccl/workspace.bzl`
- **Backend:** `oneapi`
- **Notes:** Upgrades the oneAPI backend to oneCCL 2022.2.0 for Intel XPU collective communication.

### 18. PR #53840: [XLA:GPU][oneAPI] Align XPU Triton hook with upstream Triton

- **Commit:** `281d38c5ecdb74f1d6778c0ffef640cde8ccee28`
- **Author / Date:** Akhil Goel (2026-11-25)
- **File:** `third_party/xla/third_party/triton/intel_xpu/workspace.bzl`
- **Backend:** `oneapi`
- **Notes:** Aligns the XPU Triton hook with upstream Triton for the oneAPI backend, improving Intel-GPU Triton codegen.

### 19. PR #53727: [XLA:GPU][oneAPI] Override platform_comm() on oneCCL backend

- **Commit:** `9effe9264882cb982c9c9dba313cf1b0e80826f9`
- **Author / Date:** Nhat Le (2026-11-24)
- **File:** `third_party/xla/xla/backends/gpu/collectives/oneccl_communicator.h`
- **Backend:** `oneapi`
- **Notes:** Overrides platform_comm() on the oneCCL backend for oneAPI, wiring Intel XPU collective communication.

### 20. Upgrade TFLite Metal GPU delegate language selection up to Metal 3.2.

- **Commit:** `9bd5b21919f31362191a7c855335e7575c6256f0`
- **Author / Date:** A. Unique TensorFlower (2026-11-09)
- **File:** `tensorflow/lite/delegates/gpu/common/gpu_info.cc`
- **Backend:** `metal`
- **Notes:** Upgrades the TFLite Metal GPU delegate to select up to the Metal 3.2 language version, modernizing the Apple-GPU delegate.

### 21. Enable OpenCL delegate

- **Commit:** `03d141bf56629baa7a40ee5234246b9f4c306eb6`
- **Author / Date:** junweifu (2025-02-09)
- **File:** `tensorflow/lite/delegates/gpu/api.h`
- **Backend:** `opencl`
- **Notes:** Enables the OpenCL GPU delegate, making the OpenCL-accelerated TFLite inference path active by default for supported builds.

### 22. Fix heap buffer overflow in TFLite OpenCL delegate.

- **Commit:** `a682e636db5bdb65879f752cafc27428392bca22`
- **Author / Date:** Dmitri Latushko (2026-06-12)
- **File:** `tensorflow/lite/delegates/gpu/api.cc`
- **Backend:** `opencl`
- **Notes:** Bugfix: fixes a heap buffer overflow in the TFLite OpenCL delegate — a memory-safety bug in the OpenCL GPU path.

### 23. Load OpenCL extension functions in CLDevice constructor.

- **Commit:** `e84e00eec1bda57e5b9fbd99037b8e6fb01095a4`
- **Author / Date:** A. Unique TensorFlower (2026-10-29)
- **File:** `tensorflow/lite/delegates/gpu/cl/cl_device.cc`
- **Backend:** `opencl`
- **Notes:** Loads OpenCL extension functions in the CLDevice constructor, so delegate code can call vendor extensions without static linking against them.

### 24. Add conditional compilation for GL interop in OpenCL delegate.

- **Commit:** `238f6ec1eda038dfe89410bd3df956f7f3af7966`
- **Author / Date:** Gerardo Carranza (2026-06-09)
- **File:** `tensorflow/lite/delegates/gpu/cl/gl_interop.h`
- **Backend:** `opencl`
- **Notes:** Adds conditional compilation for OpenGL/OpenCL interop in the OpenCL delegate, so the shared-texture path builds on devices without GL interop.

### 25. Add cl_khr_semaphore extension to tflite opencl_wrapper.

- **Commit:** `c74413605c5e38936639f3ac6ddd1fdf94254c22`
- **Author / Date:** A. Unique TensorFlower (2025-04-18)
- **File:** `tensorflow/lite/delegates/gpu/cl/opencl_wrapper.cc`
- **Backend:** `opencl`
- **Notes:** Adds the cl_khr_semaphore extension to the TFLite OpenCL wrapper, enabling cross-API (GL/OpenCL) synchronization on OpenCL devices.

### 26. Fix build without OpenCL support

- **Commit:** `4af280c389ba3b9d9bcf7be1e23f5d23e0987255`
- **Author / Date:** Terry Heo (2025-03-18)
- **File:** `tensorflow/lite/experimental/litert/c/litert_common.h`
- **Backend:** `opencl`
- **Notes:** LiteRT: adds OpenCL event support, exposing device-side event timing/waiting in the new LiteRT runtime.

### 27. OpenCL tensor buffer for litert Support Lock and Unlock, instantiate MLD cl environment as singleton instance. Added CompileModel CPU test with OpenCL Tensorbuffers as inputs and outputs.

- **Commit:** `bb4399dab9dea382213645ba2732e815edf13e2f`
- **Author / Date:** A. Unique TensorFlower (2025-01-15)
- **File:** `tensorflow/lite/experimental/litert/runtime/opencl/buffer.h`
- **Backend:** `opencl`
- **Notes:** LiteRT: adds an OpenCL tensor buffer (Lock/Unlock, singleton CL environment) so models can run on OpenCL with tensor I/O, plus a compile test using OpenCL tensorbuffers.

### 28. litert: Load OpenCL library with Alloc() method

- **Commit:** `706c5f2310b9584f5f639fa96a10b86de32a69d6`
- **Author / Date:** Terry Heo (2025-03-04)
- **File:** `tensorflow/lite/experimental/litert/runtime/open_cl_buffer.cc`
- **Backend:** `opencl`
- **Notes:** LiteRT: loads the OpenCL library through the Alloc() method, formalizing how the OpenCL driver is discovered and loaded at runtime.

### 29. Guard more headers and members behind OpenCL and OpenGL flags

- **Commit:** `40016aca31a3ab63cfd1477252aa30c213bafc2b`
- **Author / Date:** A. Unique TensorFlower (2025-03-19)
- **File:** `tensorflow/lite/experimental/litert/runtime/event.cc`
- **Backend:** `opencl`
- **Notes:** Guards additional headers and members behind LITERT_HAS_OPENCL_SUPPORT (and OpenGL), so the runtime builds cleanly without an OpenCL toolchain.

### 30. Disable KCFI on OpenCL driver calls in TFLite GPU delegate.

- **Commit:** `ca947d53a583cb83e734dbada410081766b3751c`
- **Author / Date:** A. Unique TensorFlower (2026-11-24)
- **File:** `tensorflow/lite/delegates/gpu/cl/cl_device.h`
- **Backend:** `opencl`
- **Notes:** Disables KCFI (kernel control-flow integrity) checks on OpenCL driver calls in the TFLite GPU delegate, fixing a crash from clang's KCFI instrumentation on dynamically loaded OpenCL functions.

