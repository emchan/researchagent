# openvino — language inventory (2026-12-09, HEAD `06bc815e5a4d`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .cpp | 8346 |
| .hpp | 4315 |
| .py | 1677 |
| .prototxt | 1297 |
| .h | 795 |
| .rst | 555 |
| .md | 432 |
| .cl | 356 |
| .txt | 330 |
| .cmake | 194 |
| .npz | 155 |
| (none) | 140 |
| .yml | 130 |
| .pyi | 113 |
| .svg | 87 |
| .js | 79 |
| .json | 61 |
| .png | 57 |
| .npy | 54 |
| .pbtxt | 47 |
| .xml | 39 |
| .proto | 38 |
| .html | 27 |
| .bin | 26 |
| .css | 18 |
| .in | 17 |
| .csv | 15 |
| .cm | 15 |
| .c | 14 |
| .gif | 13 |
| .cc | 12 |
| .data | 10 |
| .onnx | 9 |
| .blob | 9 |
| .sh | 7 |
| .nnb | 7 |
| .lst | 7 |
| .patch | 6 |
| .ini | 5 |
| .pdf | 4 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 2 |
| cuda_kernel_launch(<<<) | 1 |
| cuda_runtime_api(cudaXxx() calls) | 0 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 46 |
| opencl(clXxx API) | 50 |
| metal(MTL/MTLCommand) | 9 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 18 |
| capability_api(make_callgraph CAP_RE subset) | 200 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
