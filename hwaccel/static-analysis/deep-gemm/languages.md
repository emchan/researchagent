# deep-gemm — language inventory (2026-12-09, HEAD `09e7d8e7edfb`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .cuh | 65 |
| .hpp | 57 |
| .py | 50 |
| (none) | 5 |
| .sh | 4 |
| .yml | 3 |
| .md | 2 |
| .txt | 1 |
| .cu | 1 |
| .cpp | 1 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 30 |
| cuda_kernel_launch(<<<) | 0 |
| cuda_runtime_api(cudaXxx() calls) | 30 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 0 |
| opencl(clXxx API) | 0 |
| metal(MTL/MTLCommand) | 0 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 4 |
| rust_unsafe(unsafe blocks) | 0 |
| capability_api(make_callgraph CAP_RE subset) | 87 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
