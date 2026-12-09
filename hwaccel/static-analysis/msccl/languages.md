# msccl — language inventory (2026-12-09, HEAD `ed4d30a87e95`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .h | 73 |
| .cc | 42 |
| (none) | 17 |
| .cu | 11 |
| .in | 9 |
| .mk | 3 |
| .patch | 3 |
| .yml | 2 |
| .md | 2 |
| .txt | 1 |
| .c | 1 |
| .conf | 1 |
| .sh | 1 |
| .hpp | 1 |
| .py | 1 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 23 |
| cuda_kernel_launch(<<<) | 1 |
| cuda_runtime_api(cudaXxx() calls) | 24 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 1 |
| opencl(clXxx API) | 1 |
| metal(MTL/MTLCommand) | 0 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 0 |
| capability_api(make_callgraph CAP_RE subset) | 2 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
