# Notes on equivalence [#](#notes-on-equivalence)
- **What "kernel location" means here.** Paths are grouped by *origin*: source files that exist in
the clone (`aten/src/ATen/native/…`, `ggml/src/ggml-*/…`, `csrc/…`, `src/device/…`), versus dependencies declared by the build but shipped by their own repository — `third_party/*` submodules (PyTorch's CUTLASS / Composable Kernel / AITER / XNNPACK / fbgemm / ideep, xFormers' `third_party/cutlass`, FlashAttention's `csrc/{cutlass,composable_kernel}` and `third_party/aiter`, MegaKernels' `ThunderKittens`, DeepGEMM's `third-party/cutlass` + `third-party/deep_jit`, RCCL's `ext-src/{rocSHMEM,mscclpp}`, DirectML's `Python/gpgmm`). The submodules were **not** checked out for this analysis, so kernel *names* for those come from the parent repo's build files and commit messages, while the rest is read from the files themselves.

- **Shared-source backends dominate.** llama.cpp's ROCm backend has no kernels of its own —
`ggml/src/ggml-hip/` is just a CMakeLists that recompiles the 309 CUDA files with hipcc, so "equivalent kernels" there differ by instruction mapping (WGMMA→MFMA, `cp.async`→buffer global load, warp→wavefront) rather than by file. PyTorch's `native/hip/` mixes hipified CUDA with CK `.hip` kernels.

- **Triton is the portable middle layer.** AMD (`third_party/amd`), Intel XPU
(`triton==3.9.0+xpu`) and CPU (`triton-cpu` wheels) obtain kernels from the same Python sources; the AMD-specific findings in §2/§8 show where separate lowering is still required (TDM copies, LDS layouts, WMMA, CDNA5 partitioning, `libdevice.ffs`).

- **Non-CUDA projects feed CUDA concepts back.** `sycl-compiler` documents programmatic
dependent launch (`862a847e07`) — the SYCL analog of CUDA graph/PDL behaviour — while `cuda-tile` and ThunderKittens push tile/`tcgen05` abstractions (Rubin/Blackwell) that other backends then re-implement (`thunderkittens f6e16dcc`, `cutlass 121_rubin_*`).
