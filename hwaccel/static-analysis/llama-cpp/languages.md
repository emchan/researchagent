# llama-cpp — language inventory (2026-12-09, HEAD `713fee7fb05c`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .cpp | 812 |
| .ts | 745 |
| .svelte | 621 |
| .h | 371 |
| .cl | 295 |
| .py | 272 |
| .cu | 212 |
| .comp | 173 |
| .md | 148 |
| .txt | 112 |
| .c | 109 |
| .cuh | 99 |
| .hpp | 92 |
| .yml | 84 |
| .jinja | 83 |
| .sh | 74 |
| (none) | 60 |
| .wgsl | 53 |
| .metal | 39 |
| .json | 33 |
| .glsl | 33 |
| .cmake | 24 |
| .js | 22 |
| .gguf | 19 |
| .xml | 18 |
| .csv | 16 |
| .inp | 15 |
| .out | 15 |
| .in | 13 |
| .css | 13 |
| .schema | 12 |
| .dockerfile | 11 |
| .nix | 11 |
| .kt | 11 |
| .svg | 11 |
| .webp | 10 |
| .loom | 10 |
| .swift | 9 |
| .gbnf | 8 |
| .png | 8 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 100 |
| cuda_kernel_launch(<<<) | 61 |
| cuda_runtime_api(cudaXxx() calls) | 27 |
| hip_api(hipXxx() calls) | 2 |
| sycl(sycl::/nd_range/kernel_handler) | 77 |
| opencl(clXxx API) | 44 |
| metal(MTL/MTLCommand) | 11 |
| vulkan(vkCmd/VkDevice) | 5 |
| drm_accel(drm/DRM_ACCEL/accel_) | 2 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 12 |
| capability_api(make_callgraph CAP_RE subset) | 88 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
