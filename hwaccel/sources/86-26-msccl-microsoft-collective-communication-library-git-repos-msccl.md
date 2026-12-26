# 26. MSCCL (Microsoft Collective Communication Library) — `git-repos/msccl` [#](#26-msccl-microsoft-collective-communication-library--git-reposmsccl)
- **Manifests:** top-level `Makefile`, `makefiles/common.mk` (CUDA paths, `NVCC_GENCODE`,
`NPKIT`, `NVTX`), `src/Makefile`, `ext-net/{dummy,google-fastsocket}/Makefile`, `dockerfiles/Dockerfile`, and `patches/` for replacing PyTorch's bundled NCCL.

- **AI deps:** ★ **NCCL** — MSCCL is a modified NCCL runtime, not a standalone library: the
device primitives (`prims_ll.h`, `prims_ll128.h`, `prims_simple.h`), transports and bootstrap are inherited from NCCL, and MSCCL adds an XML/MSCCLang algorithm interpreter (`src/collectives/device/msccl_interpreter.h`). ★ CUDA Toolkit (`nvcc`, `cudart`) is the only required build dependency; `NPKIT=1` enables optional NPKit tracing, and GDRCopy is probed at runtime for the work FIFO.

- **Backend deps:** NVIDIA CUDA + NVLink, IB/RoCE, GDRCopy, Google FastSocket (optional
external net plugin). **No ROCm, SYCL, or other non-CUDA backend** — the code calls `cudaLaunchCooperativeKernelMultiDevice`, `cudaOccupancyMaxPotentialBlockSize` and CUDA graphs directly, so MSCCL is included here as a CUDA communication baseline rather than a portability target.

- **Kernel source:** ★ `src/collectives/device/` — LL/LL128/Simple primitives, the MSCCL
interpreter, `reduce_kernel.h`, `stride_copy.cu`; host side `src/graph/` and `src/enqueue.cc` select and launch the algorithm.
