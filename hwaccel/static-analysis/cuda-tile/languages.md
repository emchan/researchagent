# cuda-tile — language inventory (2026-12-09, HEAD `25732e3308ab`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .mlir | 196 |
| .tileirbc | 91 |
| .cpp | 50 |
| .h | 39 |
| .txt | 32 |
| .td | 21 |
| .py | 11 |
| .cmake | 4 |
| .sh | 3 |
| (none) | 2 |
| .bc | 2 |
| .cfg | 2 |
| .md | 1 |
| .c | 1 |
| .in | 1 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 0 |
| cuda_kernel_launch(<<<) | 0 |
| cuda_runtime_api(cudaXxx() calls) | 2 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 2 |
| opencl(clXxx API) | 0 |
| metal(MTL/MTLCommand) | 0 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 0 |
| capability_api(make_callgraph CAP_RE subset) | 1 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
