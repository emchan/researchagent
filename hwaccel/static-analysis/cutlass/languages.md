# cutlass — language inventory (2026-12-09, HEAD `3e81d0d41f87`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .html | 2218 |
| .md5 | 1279 |
| .cu | 1109 |
| .py | 1033 |
| .h | 752 |
| .hpp | 461 |
| .mlir | 322 |
| .txt | 232 |
| .js | 173 |
| .png | 141 |
| .rst | 107 |
| .md | 103 |
| .cpp | 95 |
| .ipynb | 54 |
| .inl | 45 |
| .svg | 20 |
| .nblink | 15 |
| .cmake | 13 |
| .css | 13 |
| .yml | 10 |
| (none) | 9 |
| .td | 8 |
| .cuh | 8 |
| .in | 7 |
| .sh | 7 |
| .toml | 4 |
| .map | 3 |
| .json | 2 |
| .cff | 1 |
| .csv | 1 |
| .bin | 1 |
| .inc | 1 |
| .pyi | 1 |
| .typed | 1 |
| .inv | 1 |
| .bat | 1 |
| .cfg | 1 |
| .license | 1 |
| .sig | 1 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 145 |
| cuda_kernel_launch(<<<) | 137 |
| cuda_runtime_api(cudaXxx() calls) | 371 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 1 |
| opencl(clXxx API) | 0 |
| metal(MTL/MTLCommand) | 1 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 1 |
| rust_unsafe(unsafe blocks) | 6 |
| capability_api(make_callgraph CAP_RE subset) | 683 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
