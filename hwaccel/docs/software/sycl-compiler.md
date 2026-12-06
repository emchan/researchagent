# Findings — sycl-compiler

Generated from [`findings.db`](../../findings.db) — 26 findings across 3 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `sycl` | 14 | `9cb652098400` (2026-11-27) | [UR] Add urUSMGetHandleForAddressRangeExp (#23936) |
| `amx` | 11 | `c3c5d6383b73` (2026-11-30) | [SYCL][JM][AMX] Remove tf32 support from JM AMX as it was removed from the hardware AMX-TF |
| `cuda` | 1 | `8b5d6f78ef6f` (2026-11-30) | [SYCL][JIT][CUDA] Fix CUDA specialization constant materialization on Windows (#23971) |
| **all** | **26** | | |

## Findings

### 1. [UR] Add urUSMGetHandleForAddressRangeExp (#23936)

- **Commit:** `9cb652098400cfc644e0e8fb10929140df8f259e`
- **Author / Date:** Piotr Balcer (2026-11-27)
- **File:** `unified-runtime/include/unified-runtime/ur_api.h`
- **Backend:** `sycl`
- **Notes:** Adds urUSMGetHandleForAddressRangeExp, a Unified Structured Memory (USM) API for obtaining handles for address ranges, enabling host-device unified-memory management.

### 2. [libsycl] Add handler counterparts to queue USM API (#230101)

- **Commit:** `7ef4d465d84b8b17776f2a144d9529b6038a221a`
- **Author / Date:** Sergey Semenov (2026-10-12)
- **File:** `libsycl/include/sycl/__impl/handler.hpp`
- **Backend:** `sycl`
- **Notes:** Adds handler counterparts to the queue USM API, extending Unified Structured Memory allocation through SYCL handlers.

### 3. [SYCL][E2E] Wait for USM users before freeing allocations (#23738)

- **Commit:** `625f560df11806ff066ecdf8796429fca33bd826`
- **Author / Date:** Artur Gainullin (2026-11-09)
- **File:** `sycl/test-e2e/Adapters/level_zero/interop_memcpy.cpp`
- **Backend:** `sycl`
- **Notes:** Fixes a lifetime race by waiting for USM users before freeing allocations, ensuring safe unified-memory reuse.

### 4. [SYCL] Implement khr properties for USM (#23473)

- **Commit:** `deba765ba211045e1e4ce5485ec01dd8217a25de`
- **Author / Date:** Konstantinos Parasyris (2026-10-21)
- **File:** `sycl/include/sycl/usm.hpp`
- **Backend:** `sycl`
- **Notes:** Implements KHR properties for USM, exposing Unified Structured Memory characteristics via the KHR extension API.

### 5. [SYCL] Scheduler-bypass path for the handler overloads of async alloc/free (#23353)

- **Commit:** `95ed2199718412903ef28d5c9c1c51af2efe15b2`
- **Author / Date:** Artur Gainullin (2026-10-07)
- **File:** `sycl/source/detail/async_alloc.cpp`
- **Backend:** `sycl`
- **Notes:** Adds a scheduler-bypass path for the handler overloads of async alloc/free, improving async allocation latency.

### 6. [SYCL] Avoid a UR query per asynchronous allocation (#23336)

- **Commit:** `763da34694d2854ee6e9483fb7ce2947e4457026`
- **Author / Date:** Artur Gainullin (2026-10-06)
- **File:** `sycl/source/detail/async_alloc.cpp`
- **Backend:** `sycl`
- **Notes:** Avoids a per-allocation UR query in the asynchronous allocation path, reducing overhead on Intel GPUs.

### 7. [SYCL] Handler-less path for the async alloc/free queue shortcuts (#23340)

- **Commit:** `16fff99e152f8485cda1905fcd9bbd18b347849c`
- **Author / Date:** Artur Gainullin (2026-10-01)
- **File:** `sycl/source/detail/async_alloc.cpp`
- **Backend:** `sycl`
- **Notes:** Adds handler-less shortcuts for async alloc/free queue operations, cutting launch overhead.

### 8. [SYCL][Doc] spec for "programmatic dependent launch" (#23764)

- **Commit:** `862a847e07d0df59ac4a1eae97a687d6728209cb`
- **Author / Date:** Greg Lueck (2026-11-25)
- **File:** `sycl/doc/extensions/proposed/sycl_ext_oneapi_programmatic_dependent_launch.asciidoc`
- **Backend:** `sycl`
- **Notes:** Documents the 'programmatic dependent launch' specification, the SYCL foundation for recorded command graphs (the non-CUDA analog of CUDA Graphs).

### 9. [UR][L0v2] Return the recorded graph on unjoined forks (#23711)

- **Commit:** `51b7323ddc3bc61162d1b5e2539af9e9e5ea9924`
- **Author / Date:** Krzysztof Filipek (2026-11-25)
- **File:** `unified-runtime/include/unified-runtime/ur_api.h`
- **Backend:** `sycl`
- **Notes:** Returns the recorded graph from unjoined forks in Level Zero v2, fixing graph-record/replay on Intel GPU runtimes.

### 10. [UR][L0v2] Preserve reusable events during graph capture (#23432)

- **Commit:** `74eda9c0f2c23b73256b1df89915e002f5b705d4`
- **Author / Date:** Krzysztof Filipek (2026-10-14)
- **File:** `unified-runtime/source/adapters/level_zero/v2/queue_immediate_out_of_order.cpp`
- **Backend:** `sycl`
- **Notes:** Preserves reusable events during graph capture so replayed command graphs keep their event dependencies.

### 11. [SYCL] Fix host accessor deadlock on scheduler graph lock (#23586)

- **Commit:** `f846338217639378e8e683190e7ee330f2b229d0`
- **Author / Date:** Udit Kumar Agarwal (2026-10-23)
- **File:** `sycl/source/detail/scheduler/commands.cpp`
- **Backend:** `sycl`
- **Notes:** Fixes a host accessor deadlock on the scheduler graph lock, a correctness bug in graph scheduling.

### 12. [SYCL][JM][AMX] Remove tf32 support from JM AMX as it was removed from the hardware AMX-TF32 (#23931)

- **Commit:** `c3c5d6383b739c94a04ee399658a9b1d2d24a0b4`
- **Author / Date:** Dounia Khaldi (2026-11-30)
- **File:** `sycl/source/detail/device_impl.hpp`
- **Backend:** `amx`
- **Notes:** Removes tf32 support from Joint Matrix (AMX) because the hardware (AMX-TF32) removed it, keeping SYCL AMX behavior in sync with the silicon.

### 13. [SYCL][JM] Add support for FP8 and FP4 for CRI (#23061)

- **Commit:** `93d48619f13f58db15e6af7d568ec74240016082`
- **Author / Date:** Dounia Khaldi (2026-10-21)
- **File:** `clang/lib/CodeGen/CodeGenTypes.cpp`
- **Backend:** `amx`
- **Notes:** Adds FP8 and FP4 support for the Joint Matrix (AMX) on Crescent Island (CRI), extending low-precision matrix compute.

### 14. [mlir][x86] Fix VNNI operand load offsets (#230205)

- **Commit:** `9a9abb8b32de1b1ac9834d5eb0f9b2664ee95098`
- **Author / Date:** Adam Siemieniuk (2026-10-09)
- **File:** `mlir/lib/Dialect/X86/Transforms/VectorContractToAMXDotProduct.cpp`
- **Backend:** `amx`
- **Notes:** Fixes VNNI operand load offsets in the MLIR x86 backend, correcting AMX VNNI (vectorized NN) instruction lowering.

### 15. [SYCL][JIT][CUDA] Fix CUDA specialization constant materialization on Windows (#23971)

- **Commit:** `8b5d6f78ef6f9510d6fd778eee82feec45f5df29`
- **Author / Date:** Tycjan Fortuna (2026-11-30)
- **File:** `sycl/source/detail/jit_compiler.cpp`
- **Backend:** `cuda`
- **Notes:** Fixes CUDA specialization-constant materialization on Windows, a CUDA backend bug.

### 16. [clang][SYCL] Fix dropped device code for Intel GPUs missing from OffloadArch (#23888)

- **Commit:** `3dfba27109c4aa0c1dffe3d1d89eacd03001ce18`
- **Author / Date:** Nick Sarnie (2026-11-24)
- **File:** `clang/lib/Driver/OffloadBundler.cpp`
- **Backend:** `sycl`
- **Notes:** Fixes dropped device code for Intel GPUs when the OffloadArch was missing, a critical Intel-GPU compilation bug.

### 17. [mlir][x86] Fix AMX loop carried accumulation (#231170)

- **Commit:** `04aa80ac79d31135cfad24a0eb6753d4748325b1`
- **Author / Date:** Adam Siemieniuk (2026-10-13)
- **File:** `mlir/lib/Dialect/X86/Transforms/VectorContractToAMXDotProduct.cpp`
- **Backend:** `amx`
- **Notes:** [mlir][x86] Fixes AMX loop-carried accumulation, so tile accumulators keep their values across loop iterations in the AMX lowering pipeline.

### 18. [X86] Declare memory effects for the AMX intrinsics (#229025)

- **Commit:** `07dc9622d3d59a3b550185cd7e4bf573243a79b1`
- **Author / Date:** Jarrod Petz (2026-10-09)
- **File:** `llvm/include/llvm/IR/IntrinsicsX86.td`
- **Backend:** `amx`
- **Notes:** [X86] Declares memory effects for the AMX intrinsics, letting the optimizer understand which tile memory the intrinsics read/write.

### 19. [X86] Remove AMX-TF32 (#207673)

- **Commit:** `5bca42d7d7cd55642e9e63fa3b4da11245d025c3`
- **Author / Date:** Jaydeep Chauhan (2026-07-07)
- **File:** `llvm/lib/Target/X86/X86InstrAMX.td`
- **Backend:** `amx`
- **Notes:** [X86] Removes AMX-TF32 support because the instruction was dropped from the hardware — the compiler is kept in sync with the silicon.

### 20. [mlir][x86] Add extra patterns for AMX nano-kernel lowering (acc with zero constant) (#222513)

- **Commit:** `739a4306427e1be1cd02058ecb108ce1b2dc2916`
- **Author / Date:** Arun Thangamani (2026-09-30)
- **File:** `mlir/lib/Dialect/X86/Transforms/VectorContractToAMXDotProduct.cpp`
- **Backend:** `amx`
- **Notes:** [mlir][x86] Adds extra patterns for AMX nano-kernel lowering (accumulator with zero constant).

### 21. [mlir][x86] Adds extra pattern for AMX lowering (#213228)

- **Commit:** `7b8d7c9d687b177f0b61ef71992b5ed847334eba`
- **Author / Date:** Arun Thangamani (2026-07-31)
- **File:** `mlir/lib/Dialect/X86/Transforms/VectorContractToAMXDotProduct.cpp`
- **Backend:** `amx`
- **Notes:** [mlir][x86] Adds another AMX lowering pattern, broadening which loops can be mapped to tile instructions.

### 22. [mlir][x86] Bail out on AMX accumulation without result write (#231144)

- **Commit:** `1ff1fd5c5c6454cac5a78136d895af42f2ae35f1`
- **Author / Date:** Adam Siemieniuk (2026-10-12)
- **File:** `mlir/lib/Dialect/X86/Transforms/VectorContractToAMXDotProduct.cpp`
- **Backend:** `amx`
- **Notes:** [mlir][x86] Bails out on AMX accumulation that has no result write, preventing invalid tile codegen.

### 23. [X86][AMX] Fix use iteration when reloading tiles in FastPreTileConfig (#228724)

- **Commit:** `e400d7417ad09c9b8cd1fad465025cf6472d9aa0`
- **Author / Date:** Aochang Liu (2026-10-12)
- **File:** `llvm/lib/Target/X86/X86FastPreTileConfig.cpp`
- **Backend:** `amx`
- **Notes:** [X86][AMX] Fixes the use-iteration when reloading tiles in FastPreTileConfig, a tile-reload correctness bug.

### 24. [X86][AMX-AVX512] Update intrinsic Operation to match with ISE062, NFCI (#219868)

- **Commit:** `e821909b63ce7d8cc36c5b932068cbfc7230f447`
- **Author / Date:** Phoebe Wang (2026-09-01)
- **File:** `clang/lib/Headers/amxavx512intrin.h`
- **Backend:** `amx`
- **Notes:** [X86][AMX-AVX512] Updates intrinsic operations to match ISE062 (the Intel instruction-set extension spec).

### 25. [SYCL][Graph][E2E] Test IPC memory with SYCL graph (#23703)

- **Commit:** `dd3407a1d87c67a914de27168e960a8a95f28340`
- **Author / Date:** Matthew Michel (2026-11-13)
- **File:** `sycl/test-e2e/Graph/Inputs/ipc_memory.cpp`
- **Backend:** `sycl`
- **Notes:** [SYCL][Graph][E2E] Tests IPC memory together with SYCL graphs, verifying cross-process memory under graph replay.

### 26. [UR][L0] Return false for UR_DEVICE_INFO_MEMORY_EXPORT_EXPORTABLE_DEVICE_MEM_EXP if no types are supported (#23613)

- **Commit:** `a7ff6c730fd70d78e2b7d0f7896aad574a631f3e`
- **Author / Date:** Nick Sarnie (2026-10-27)
- **File:** `unified-runtime/source/adapters/level_zero/common/device.cpp`
- **Backend:** `sycl`
- **Notes:** [UR][L0] Returns false for the exportable-device-memory device info query when no handle types are supported, fixing host-device memory export capability detection.

