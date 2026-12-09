# megakernels — language inventory (2026-12-09, HEAD `7309cec80153`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .py | 27 |
| .cuh | 17 |
| .cu | 8 |
| (none) | 5 |
| .md | 2 |
| .toml | 2 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 17 |
| cuda_kernel_launch(<<<) | 0 |
| cuda_runtime_api(cudaXxx() calls) | 0 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 0 |
| opencl(clXxx API) | 0 |
| metal(MTL/MTLCommand) | 0 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 0 |
| capability_api(make_callgraph CAP_RE subset) | 1 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
