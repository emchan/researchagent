# 22. NCCL — `git-repos/nccl` [#](#22-nccl--git-reposnccl)
- **Manifests:** `CMakeLists.txt`, `Makefile`, `bindings/` (`bindings/nccl4py` Python bindings,
`bindings/ir`), `plugins/` (net/tuner/graph event plugins), `pkg/`.

- **AI deps:** `find_package(CUDAToolkit REQUIRED)` ★; `NCCL_EMIT_LLVM_IR`, `NCCL_EXACT_KERNEL_NAMES`, `NCCL_EMIT_LTO_IR`, `BUILD_NCCL4PY`.- **Backend deps:** NVIDIA CUDA, NVLink/P2P, IB/RoCE (network plugins under `plugins/`).- **Kernel source:** ★ `src/device/` NCCL device kernels (all-reduce, all-gather, reduce-scatter, broadcast) and `src/transport/` (P2P, SHM, net).
<hr>
