# 2. Library layer — the kernel that actually runs [#](#2-library-layer--the-kernel-that-actually-runs)
<div class="tablewrap">
| Library | Entry point | Selection mechanism | Source status |
|---|---|---|---|
| cuBLAS / cuBLASLt | cublasGemmEx, cublasLtMatmul | cublasLtMatmulAlgoGetHeuristic (pytorch CUDABlas.cpp:617) | binary only (NVIDIA ships no source for these) |
| cuDNN | frontend graph cudnnBackendExecute (pytorch Conv_v8.cpp:423); SDPA graph (cudnn/MHA.cpp) | plan cache + heuristic | binary only |
| CUTLASS FMHA (PyTorch flash) | run_mha_fwd (pytorch transformers/cuda/flash_attn/flash_api.cpp:292) | template dispatch run_mha_fwd_<elem_type, kHeadDim, Is_causal> (:297-299) | source-backed (call site + dispatch) |
| CK FMHA (PyTorch ROCm flash) | mha_fwd_ck (pytorch transformers/hip/flash_attn/ck/mha_fwd_ck.hip:245) | getROCmFAPreferredBackend() (attention.cu:118-138); CK codegen dispatcher/codegen/fmha/ | source-backed |
| AOTriton (PyTorch ROCm SDPA) | aotriton::v2::flash::check_gpu (pytorch attention.cu:1785) | GPU-arch gated (gfx90a/gfx942/gfx1100) | source-backed (adapter); AOT kernels prebuilt |
| rocBLAS | rocblas_gemm.cpp (rocBLAS defce20, library/src/blas3/) | Tensile logic tables (library/src/blas3/Tensile/Logic/<arch>/) | source-backed |
| hipBLASLt | hipblasLtMatmul (hipBLASLt 3a609b0, library/src/amd_detail/hipblaslt.cpp:444) | rocBLASLt underneath | source-backed |
| composable_kernel | template instances (CK f20c80c) | header-only kernel library; selected by MIOpen/hipBLASLt/Tensile callers | source-backed |
| MIOpen | miopenConvolutionForward (pytorch native/miopen/Conv_miopen.cpp:914) → GetSolutions (MIOpen 0697717, src/convolution.cpp:426) | solver finders (src/conv/solver_finders.cpp) + kernel DB; invokers in src/conv/invokers/ | source-backed |
| Triton (JIT) | generated launcher (pytorch triton_heuristics.py:3312) | autotune cache | source-backed (generator), JIT at runtime |
</div>
The launch configuration (grid/block/shared/register counts) for a hand-written kernel is fixed at compile time by the library author; for Tensile/MIOpen it is chosen from pre-tuned logic tables per architecture. PyTorch does not set grid dims for library GEMMs — the library does. This is the boundary the task asks to record: **framework chooses the library call; library chooses the kernel and launch config.**
