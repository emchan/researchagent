# sycl-tla — language inventory (2026-12-09, HEAD `6274f15daf19`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .html | 2218 |
| .md5 | 1279 |
| .h | 629 |
| .hpp | 467 |
| .cpp | 225 |
| .js | 173 |
| .py | 150 |
| .png | 104 |
| .in | 90 |
| .txt | 83 |
| .cu | 80 |
| .md | 67 |
| .inl | 40 |
| .yml | 29 |
| .cmake | 13 |
| .css | 13 |
| .rst | 13 |
| .ipynb | 8 |
| (none) | 5 |
| .svg | 5 |
| .json | 4 |
| .map | 3 |
| .nblink | 3 |
| .cff | 1 |
| .toml | 1 |
| .inv | 1 |
| .bat | 1 |
| .cfg | 1 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 42 |
| cuda_kernel_launch(<<<) | 61 |
| cuda_runtime_api(cudaXxx() calls) | 119 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 110 |
| opencl(clXxx API) | 0 |
| metal(MTL/MTLCommand) | 0 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 1 |
| capability_api(make_callgraph CAP_RE subset) | 184 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
