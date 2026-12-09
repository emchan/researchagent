# directml — language inventory (2026-12-09, HEAD `8700779fe7a0`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .npy | 593 |
| .inc | 270 |
| .py | 184 |
| .h | 159 |
| .cpp | 144 |
| .md | 38 |
| (none) | 34 |
| .json | 32 |
| .txt | 27 |
| .png | 22 |
| .fx | 22 |
| .cmake | 16 |
| .hlsl | 13 |
| .fxh | 12 |
| .jpg | 11 |
| .vcxproj | 8 |
| .spritefont | 8 |
| .yaml | 6 |
| .filters | 5 |
| .bin | 4 |
| .onnx | 4 |
| .in | 4 |
| .sh | 4 |
| .sln | 4 |
| .config | 4 |
| .hlsli | 4 |
| .names | 4 |
| .mp4 | 3 |
| .hpp | 2 |
| .ps1 | 2 |
| .yml | 2 |
| .tiktoken | 2 |
| .ico | 2 |
| .inl | 2 |
| .cmd | 2 |
| .rc | 2 |
| .manifest | 2 |
| .dat | 1 |
| .def | 1 |
| .wav | 1 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 0 |
| cuda_kernel_launch(<<<) | 2 |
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
