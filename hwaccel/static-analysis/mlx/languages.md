# mlx — language inventory (2026-12-09, HEAD `85e9a4ea9b9d`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .h | 262 |
| .cpp | 245 |
| .py | 135 |
| .cu | 101 |
| .rst | 61 |
| .metal | 52 |
| .cuh | 39 |
| .txt | 35 |
| .yml | 15 |
| .md | 14 |
| .png | 12 |
| (none) | 7 |
| .cmake | 5 |
| .sh | 4 |
| .toml | 3 |
| .js | 2 |
| .in | 2 |
| .pdf | 2 |
| .svg | 2 |
| .lock | 1 |
| .yaml | 1 |
| .cff | 1 |
| .html | 1 |
| .ps1 | 1 |
| .typed | 1 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 74 |
| cuda_kernel_launch(<<<) | 1 |
| cuda_runtime_api(cudaXxx() calls) | 15 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 0 |
| opencl(clXxx API) | 0 |
| metal(MTL/MTLCommand) | 53 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 1 |
| capability_api(make_callgraph CAP_RE subset) | 10 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
