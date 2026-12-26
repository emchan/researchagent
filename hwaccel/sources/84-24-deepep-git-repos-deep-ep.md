# 24. DeepEP — `git-repos/deep-ep` [#](#24-deepep--git-reposdeep-ep)
- **Manifests:** `setup.py`, `CMakeLists.txt`.- **AI deps:** `torch` ★ (`CUDAExtension`), `find_package(CUDAToolkit REQUIRED)`, NCCL root/include/lib; env knobs `EP_NCCL_ROOT_DIR`, `EP_DEFAULT_RDMA_SL`.- **Backend deps:** NVIDIA CUDA, NVLink, IBGDA/RDMA (InfiniBand GPUDirect Async).- **Kernel source:** ★ `csrc/` expert-parallel dispatch/combine kernels and low-latency CUDA kernels.
<hr>
