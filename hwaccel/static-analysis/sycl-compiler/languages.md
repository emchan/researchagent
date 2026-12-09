# sycl-compiler — language inventory (2026-12-09, HEAD `aee9e285a9a0`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .ll | 50349 |
| .cpp | 45032 |
| .h | 18357 |
| .c | 14555 |
| .s | 13653 |
| .mir | 5532 |
| .test | 4977 |
| .txt | 4596 |
| .f90 | 4275 |
| .mlir | 3361 |
| .py | 3250 |
| (none) | 3213 |
| .cl | 2613 |
| .m | 1981 |
| .td | 1869 |
| .hpp | 1678 |
| .yaml | 1577 |
| .md | 1565 |
| .o | 1498 |
| .hlsl | 994 |
| .cfg | 954 |
| .gn | 763 |
| .inc | 624 |
| .fir | 598 |
| .mm | 590 |
| .bc | 512 |
| .json | 509 |
| .in | 475 |
| .modulemap | 400 |
| .cu | 364 |
| .cir | 359 |
| .cmake | 349 |
| .cppm | 315 |
| .proftext | 234 |
| .hip | 231 |
| .def | 225 |
| .rst | 219 |
| .st | 198 |
| .png | 185 |
| .expected | 184 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 362 |
| cuda_kernel_launch(<<<) | 157 |
| cuda_runtime_api(cudaXxx() calls) | 87 |
| hip_api(hipXxx() calls) | 54 |
| sycl(sycl::/nd_range/kernel_handler) | 4014 |
| opencl(clXxx API) | 340 |
| metal(MTL/MTLCommand) | 33 |
| vulkan(vkCmd/VkDevice) | 15 |
| drm_accel(drm/DRM_ACCEL/accel_) | 1 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 424 |
| capability_api(make_callgraph CAP_RE subset) | 318 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
