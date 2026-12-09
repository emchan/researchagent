# thunderkittens — language inventory (2026-12-09, HEAD `67845f5fa48d`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .cuh | 173 |
| .cu | 130 |
| .py | 111 |
| (none) | 49 |
| .impl | 26 |
| .png | 9 |
| .md | 6 |
| .yaml | 3 |
| .sh | 3 |
| .json | 1 |
| .txt | 1 |
| .mk | 1 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 178 |
| cuda_kernel_launch(<<<) | 66 |
| cuda_runtime_api(cudaXxx() calls) | 88 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 0 |
| opencl(clXxx API) | 0 |
| metal(MTL/MTLCommand) | 0 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 7 |
| rust_unsafe(unsafe blocks) | 0 |
| capability_api(make_callgraph CAP_RE subset) | 4 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
