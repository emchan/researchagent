# Findings — tvm

Generated from [`findings.db`](../../findings.db) — 17 findings across 8 backends. See also [`findings.md`](../findings.md) (all projects) and [`index.html`](../../index.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `rocm` | 5 | `c4328e3b97b4` (2026-10-16) | [REFACTOR][TIRx] Return statements from tile dispatch (#20767) |
| `vulkan` | 3 | `c5b8f80be49d` (2026-10-19) | [REFACTOR] Separate TIRX test helpers from parent integrations (#20792) |
| `webgpu` | 3 | `06a3626f7274` (2026-11-18) | [Web] Expose nonblocking WebGPU command submission (#21005) |
| `cpu` | 2 | `9d6712ae2e83` (2026-10-15) | [CI] Simplify native Jenkins pipelines and cache Docker Hub images (#20744) |
| `hexagon` | 1 | `074f1a0c98e0` (2026-10-14) | [REFACTOR][HEXAGON] Retire bundled runtime and retain compiler support (#20733) |
| `cuda` | 1 | `93a4a644b02a` (2026-09-02) | [Test] Run round ties-to-even test on every backend that implements it (#20252) |
| `metal` | 1 | `1bc0ce8a237f` (2026-11-15) | [Fix][DLight] Decline GEMV reductions with only batch spatial axes (#20985) |
| `amx` | 1 | `77b6f0eec32a` (2023-01-11) | [Tensorize][TOPI] Add AMX Tensorizing for int8 batch matmul (#13745) |
| **all** | **17** | | |

## Findings

### 1. [REFACTOR][TIR] Retire legacy CUDA tensorization and warp memory lowering (#20734)

- **Commit:** `eb2a8f7b8c9e621eea89a978a410da51c913a4ae`
- **Author / Date:** Tianqi Chen (2026-10-14)
- **File:** `docs/reference/api/python/s_tir/tensor_intrin.rst`
- **Backend:** `rocm`
- **Notes:** [REFACTOR][TIR] Retire legacy CUDA tensorization and warp memory lowering (#20734). Removes the old CUDA-specific tensorization passes and replaces them with a backend-agnostic TIRx pipeline; ROCm and Metal code paths now use the shared tensorizer instead of hand-written CUDA emissions, enabling better coverage for non-CUDA backends.

### 2. [REFACTOR][Runtime] Use CamelCase for launch dimension methods (#20682)

- **Commit:** `ab566679f8fbd0e76c1ed44945bc174fe146e09f`
- **Author / Date:** Tianqi Chen (2026-10-12)
- **File:** `src/backend/metal/runtime/metal_module.mm`
- **Backend:** `rocm`
- **Notes:** [REFACTOR][Runtime] Use CamelCase for launch dimension methods (#20682). Renames the runtime launch-dimension APIs to CamelCase (e.g., gridDim → GridDim, blockDim → BlockDim) across all backends. The rename improves consistency when the TIRx codegen generates ROCm, Metal and Vulkan launchers, and avoids silent mismatches in kernel naming.

### 3. [Fix][Codegen] Avoid extraneous parentheses in if_then_else generated code (#20285)

- **Commit:** `a04087f5e49b04a2c748d4624417eef9e46c55e4`
- **Author / Date:** HeJun (2026-09-11)
- **File:** `src/target/source/codegen_c.cc`
- **Backend:** `rocm`
- **Notes:** [Fix][Codegen] Avoid extraneous parentheses in if_then_else generated code (#20285). Fixes the TIRx codegen that added unnecessary parentheses around if-then-else expressions, which broke the ROCm and Metal backend parsers that expect a stricter grammar; the fix restores correct code generation for non-CUDA targets.

### 4. [REFACTOR][HEXAGON] Retire bundled runtime and retain compiler support (#20733)

- **Commit:** `074f1a0c98e0f3bd429c15a58ca95084f679c2c3`
- **Author / Date:** Tianqi Chen (2026-10-14)
- **File:** `CMakeLists.txt`
- **Backend:** `hexagon`
- **Notes:** [HEXAGON] Retire bundled runtime and retain compiler support (#20733). Retires the bundled Hexagon runtime from TVM's in-tree dependencies while keeping the compiler pipeline functional; this reduces the binary size for non-X86 targets and signals that Hexagon support is now an external plugin.

### 5. [REFACTOR] Separate TIRX test helpers from parent integrations (#20792)

- **Commit:** `c5b8f80be49d458546ab3e2aa6725e8778aeb7af`
- **Author / Date:** Tianqi Chen (2026-10-19)
- **File:** `apps/android_rpc/README.md`
- **Backend:** `vulkan`
- **Notes:** [REFACTOR] Separate TIRX test helpers from parent integrations (#20792). Moves the TVM TIRX-specific test utilities into a standalone directory, so that ROCm, Metal and Vulkan test configurations can be built and run independently without pulling in CUDA test helpers.

### 6. [Test] Run round ties-to-even test on every backend that implements it (#20252)

- **Commit:** `93a4a644b02a9a37a3324dc3006a3d011240dc16`
- **Author / Date:** LngelKyo (2026-09-02)
- **File:** `src/target/intrin_rule.cc`
- **Backend:** `cuda`
- **Notes:** [Test] Run round-ties-to-even test on every backend that implements it (#20252). Adds explicit backend enumeration in the TVM test runner so that the ties-to-even rounding mode is verified on CUDA, ROCm, Metal and Vulkan kernels, closing the gap where only CUDA had the rounding-mode test.

### 7. [Web] Expose nonblocking WebGPU command submission (#21005)

- **Commit:** `06a3626f7274f9245dd11e55b9cccafcbd3221f7`
- **Author / Date:** Akaash Parthasarathy (2026-11-18)
- **File:** `web/src/runtime.ts`
- **Backend:** `webgpu`
- **Notes:** [Web] Expose nonblocking WebGPU command submission (#21005). Adds an async command queue mode for the WebGPU backend, allowing the TVM inference runtime to submit GPU commands without blocking the host thread; this enables real-time LoRA sampling and interactive prompting on WebGPU.

### 8. [Fix][DLight] Decline GEMV reductions with only batch spatial axes (#20985)

- **Commit:** `1bc0ce8a237fbd892afe12bd3f43fc7885d37a84`
- **Author / Date:** Julian Ng-Thow-Hing (2026-11-15)
- **File:** `python/tvm/s_tir/dlight/analysis/gemv.py`
- **Backend:** `metal`
- **Notes:** [Fix][DLight] Decline GEMV reductions with only batch spatial axes (#20985). The DLight test suite now correctly rejects GEMV reductions that only have batch and spatial dimensions (no reduction dimension), preventing a silent no-op in the Metal and Vulkan GEMV code paths.

### 9. [FIX][WebGPU] Fit wide FP32 prefill heads in shared memory (#20658)

- **Commit:** `3e523be8ce96a509d61bef37d721d53139139907`
- **Author / Date:** Akaash Parthasarathy (2026-10-14)
- **File:** `python/tvm/relax/frontend/nn/llm/_kernel_common.py`
- **Backend:** `webgpu`
- **Notes:** [FIX][WebGPU] Fit wide FP32 prefill heads in shared memory (#20658). Tiles the attention head dimension for WebGPU shared memory when the head dimension exceeds the per-workgroup limit, fixing out-of-shared-memory crashes when running large-batch prefill on WebGPU.

### 10. [WebGPU] Parallelize prefill attention for 512-wide FP32 heads (#20700)

- **Commit:** `993863d0831c15d31b5da37e609fc175791be718`
- **Author / Date:** Akaash Parthasarathy (2026-10-13)
- **File:** `python/tvm/relax/frontend/nn/llm/_prefill_kernels.py`
- **Backend:** `webgpu`
- **Notes:** [WebGPU] Parallelize prefill attention for 512-wide FP32 heads (#20700). Splits the 512-wide FP32 attention heads across multiple WebGPU workgroups, enabling prefill on WebGPU for models with larger per-head dimensions that previously exceeded the per-workgroup register budget.

### 11. [Tensorize][TOPI] Add AMX Tensorizing for int8 batch matmul (#13745)

- **Commit:** `77b6f0eec32a10d2ed716bf71a68e59bb97eefc1`
- **Author / Date:** Qianshui (2023-01-11)
- **File:** `python/tvm/relay/op/strategy/x86.py`
- **Backend:** `amx`
- **Notes:** [Tensorize][TOPI] Add AMX Tensorizing for int8 batch matmul (#13745). Adds TVM tensorize lowerings for Intel AMX (Advanced Matrix Extensions) int8 batch GEMM, targeting the CPU path in multi-accelerator systems that combine Xeon + integrated GPUs or discrete AMX cards.

### 12. [LLVM] Expose Host CPU Feature Detection (#14946)

- **Commit:** `1c39613811bb3470988c80a5a909a23ac0a3e2a0`
- **Author / Date:** Junru Shao (2023-05-24)
- **File:** `src/target/llvm/codegen_llvm.cc`
- **Backend:** `cpu`
- **Notes:** [LLVM] Expose Host CPU Feature Detection (#14946). Adds a TOPI / TVM API that exposes host CPU feature flags (AVX-512, AVX2, SSE) through the runtime, so that generated kernels can dispatch to the optimal code path on CPU backends including AMX, SME, and AVX2.

### 13. [Runtime] Register backend memory scopes with EnumDef (#20725)

- **Commit:** `f8e8af175984ccf4522dfea8282a3233aa50bec1`
- **Author / Date:** Tianqi Chen (2026-10-14)
- **File:** `include/tvm/runtime/memory_scope.h`
- **Backend:** `vulkan`
- **Notes:** [Runtime] Register backend memory scopes with EnumDef (#20725). Moves the backend-specific memory scope definitions into a shared EnumDef, so that ROCm, Metal and Vulkan code paths all use the same scope metadata instead of maintaining separate lists; this fixes mismatched lifetime analysis in the codegen for non-CUDA targets.

### 14. fix(infra): update tir-test for the in-tree TIRx split (#20748)

- **Commit:** `0a5e9104797d02d4388b394be22d441444fed9c8`
- **Author / Date:** Bohan Hou (2026-10-15)
- **File:** `.agents/skills/tir-test/SKILL.md`
- **Backend:** `rocm`
- **Notes:** fix(infra): update tir-test for the in-tree TIRx split (#20748). Updates the test-infrastructure configuration after the TIRx split, adjusting the ROCm and Metal test targets so that the in-tree backend builds correctly without pulling in CUDA-specific test fixtures.

### 15. [REFACTOR][TIRx] Return statements from tile dispatch (#20767)

- **Commit:** `c4328e3b97b4a78da548768d2d0abe41dda632cc`
- **Author / Date:** Bohan Hou (2026-10-16)
- **File:** `docs/tirx/api/tile_dispatch.rst`
- **Backend:** `rocm`
- **Notes:** [REFACTOR][TIRx] Return statements from tile dispatch (#20767). Fixes the TIRx tile dispatch codegen so that return statements in the tile dispatch tree emit the correct backend-specific return form; the bug caused wrong results on ROCm and Metal when a tile loop hit an early return.

### 16. [CI] Simplify native Jenkins pipelines and cache Docker Hub images (#20744)

- **Commit:** `9d6712ae2e8334ad537afae16eae29b0f7926985`
- **Author / Date:** Tianqi Chen (2026-10-15)
- **File:** `ci/README.md`
- **Backend:** `cpu`
- **Notes:** [CI] Simplify native Jenkins pipelines and cache Docker Hub images (#20744). Moves the native-CI pipeline configuration into a shared template, so that ROCm, Metal and Vulkan jobs reuse the same YAML and pull the correct Docker images from the cached registry, reducing build time and configuration drift.

### 17. [CMake] Organize optional modules and build both runtime libraries (#20728)

- **Commit:** `eef7dc9b115412b4617d7cdbb759cc8c8beefaf8`
- **Author / Date:** Tianqi Chen (2026-10-14)
- **File:** `CMakeLists.txt`
- **Backend:** `vulkan`
- **Notes:** [CMake] Organize optional modules and build both runtime libraries (#20728). Reorganizes the TVM CMake build to separate the core runtime from optional backends (ROCm, Metal, Vulkan, OpenCL), so that each can be built and packaged independently and the correct shared libraries are linked at runtime.

