# linux — language inventory (2026-12-09, HEAD `292ac9b693fa`)

Extension counts from `git ls-files` (tracked files only):

| Ext | Files |
|---|---|
| .c | 37803 |
| .h | 27305 |
| (none) | 7516 |
| .yaml | 5964 |
| .rst | 4121 |
| .dts | 3782 |
| .dtsi | 2864 |
| .s | 1348 |
| .sh | 1271 |
| .json | 1084 |
| .txt | 898 |
| .rs | 568 |
| .dtso | 486 |
| .py | 456 |
| .pkt | 172 |
| .j2 | 161 |
| .tc | 157 |
| .config | 104 |
| .x86-64 | 103 |
| .mca | 103 |
| .svg | 87 |
| .cocci | 79 |
| .bconf | 55 |
| .litmus | 47 |
| .pl | 46 |
| .dot | 41 |
| .boot | 37 |
| .tbl | 33 |
| .xml | 32 |
| .debug | 31 |
| .conf | 24 |
| .log | 24 |
| .awk | 16 |
| .asn1 | 15 |
| .cfg | 15 |
| .fuc | 14 |
| .1 | 13 |
| .xpm | 13 |
| .fuc3 | 12 |
| .csv | 11 |

Kernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):

| Pattern | Files matched |
|---|---|
| cuda_kernel_marker(__global__/__device__) | 1 |
| cuda_kernel_launch(<<<) | 45 |
| cuda_runtime_api(cudaXxx() calls) | 0 |
| hip_api(hipXxx() calls) | 0 |
| sycl(sycl::/nd_range/kernel_handler) | 59 |
| opencl(clXxx API) | 465 |
| metal(MTL/MTLCommand) | 273 |
| vulkan(vkCmd/VkDevice) | 0 |
| drm_accel(drm/DRM_ACCEL/accel_) | 3150 |
| triton(@triton.jit/tl.) | 0 |
| rust_unsafe(unsafe blocks) | 587 |
| capability_api(make_callgraph CAP_RE subset) | 1082 |

CUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** (no vendor toolchains/GPUs in this environment — see unscanned.md). Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.
