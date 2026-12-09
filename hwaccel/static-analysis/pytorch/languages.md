# pytorch — language inventory (2026-12-09, HEAD `80de7d1100e5`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .py | 4957 |
| .h | 2477 |
| .cpp | 2296 |
| .md | 532 |
| .cu | 365 |
| .txt | 310 |
| .yml | 204 |
| .c | 194 |
| .sh | 175 |
| .mm | 131 |
| .glsl | 116 |
| (none) | 110 |
| .hpp | 103 |
| .cc | 95 |
| .diff | 91 |
| .png | 87 |
| .cmake | 83 |
| .cuh | 70 |
| .pt | 69 |
| .metal | 66 |
| .csv | 61 |
| .expect | 58 |
| .ptl | 54 |
| .bzl | 50 |
| .s | 42 |
| .hip | 39 |
| .pyi | 38 |
| .json | 37 |
| .bat | 36 |
| .test_pickle | 30 |
| .jinja | 30 |
| .test_attribute_deletion | 24 |
| .test_changing_member_fails | 24 |
| .test_dir_on_item | 24 |
| .test_empty_enum_has_no_values | 24 |
| .test_overridden_format | 24 |
| .test_overridden_str_format | 24 |
| .test_overridden_str_format_inherited | 24 |
| .in | 23 |
| .java | 21 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 295 |
| cuda_kernel_launch(<<<) | 161 |
| cuda_runtime_api(cudaXxx() calls) | 160 |
| hip_api(hipXxx() calls) | 29 |
| sycl(sycl::/nd_range/kernel_handler) | 99 |
| opencl(clXxx API) | 3 |
| metal(MTL/MTLCommand) | 29 |
| vulkan(vkCmd/VkDevice) | 17 |
| drm_accel(drm/DRM_ACCEL/accel_) | 1 |
| triton(@triton.jit/tl.) | 264 |
| rust_unsafe(unsafe blocks) | 175 |
| capability_api(make_callgraph CAP_RE subset) | 388 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
