# nccl — language inventory (2026-12-09, HEAD `351f33fd087e`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .h | 471 |
| .cc | 237 |
| .py | 172 |
| .md | 138 |
| (none) | 88 |
| .txt | 80 |
| .rst | 63 |
| .cu | 51 |
| .cuh | 46 |
| .cpp | 40 |
| .hpp | 19 |
| .rs | 16 |
| .toml | 15 |
| .png | 15 |
| .svg | 15 |
| .in | 12 |
| .sh | 12 |
| .c | 8 |
| .lock | 5 |
| .pxd | 4 |
| .pyx | 4 |
| .mk | 4 |
| .yaml | 3 |
| .json | 2 |
| .conf | 2 |
| .jpg | 2 |
| .yml | 1 |
| .typed | 1 |
| .css | 1 |
| .html | 1 |
| .csv | 1 |
| .cmake | 1 |
| .map | 1 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 141 |
| cuda_kernel_launch(<<<) | 36 |
| cuda_runtime_api(cudaXxx() calls) | 132 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 1 |
| opencl(clXxx API) | 1 |
| metal(MTL/MTLCommand) | 0 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 18 |
| capability_api(make_callgraph CAP_RE subset) | 20 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
