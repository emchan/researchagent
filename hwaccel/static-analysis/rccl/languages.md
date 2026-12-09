# rccl — language inventory (2026-12-09, HEAD `57e58688f44c`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .h | 247 |
| .cc | 113 |
| .xml | 79 |
| .cpp | 64 |
| (none) | 42 |
| .py | 34 |
| .txt | 29 |
| .hpp | 29 |
| .md | 27 |
| .sh | 15 |
| .rst | 14 |
| .yml | 13 |
| .cmake | 13 |
| .patch | 13 |
| .in | 12 |
| .conf | 11 |
| .c | 6 |
| .cuh | 5 |
| .png | 3 |
| .mk | 3 |
| .cu | 3 |
| .json | 3 |
| .yaml | 1 |
| .ubuntu | 1 |
| .csv | 1 |
| .ini | 1 |
| .awk | 1 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 45 |
| cuda_kernel_launch(<<<) | 5 |
| cuda_runtime_api(cudaXxx() calls) | 45 |
| hip_api(hipXxx() calls) | 61 |
| sycl(sycl::/nd_range/kernel_handler) | 1 |
| opencl(clXxx API) | 1 |
| metal(MTL/MTLCommand) | 0 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 1 |
| capability_api(make_callgraph CAP_RE subset) | 56 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
