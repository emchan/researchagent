# tensorrt-llm — language inventory (2026-12-09, HEAD `1cebe64b2480`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .zst | 10698 |
| .py | 9870 |
| .h | 939 |
| .yaml | 738 |
| .md | 675 |
| .cpp | 624 |
| .cu | 518 |
| .png | 228 |
| .cuh | 127 |
| .txt | 120 |
| .json | 117 |
| .yml | 110 |
| .sh | 108 |
| (none) | 93 |
| .svg | 77 |
| .toml | 29 |
| .j2 | 24 |
| .hpp | 21 |
| .proto | 19 |
| .patch | 16 |
| .jpg | 15 |
| .lock | 15 |
| .cmake | 13 |
| .gif | 12 |
| .pyi | 12 |
| .rst | 11 |
| .js | 10 |
| .zip | 10 |
| .groovy | 9 |
| .inl | 8 |
| .npy | 8 |
| .csv | 8 |
| .slurm | 7 |
| .sbatch | 6 |
| .ini | 4 |
| .version | 4 |
| .a | 4 |
| .gz | 4 |
| .env | 3 |
| .css | 3 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 611 |
| cuda_kernel_launch(<<<) | 182 |
| cuda_runtime_api(cudaXxx() calls) | 679 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 2 |
| opencl(clXxx API) | 0 |
| metal(MTL/MTLCommand) | 0 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 0 |
| triton(@triton.jit/tl.) | 432 |
| rust_unsafe(unsafe blocks) | 62 |
| capability_api(make_callgraph CAP_RE subset) | 1586 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
