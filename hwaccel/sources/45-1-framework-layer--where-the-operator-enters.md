# 1. Framework layer — where the operator enters [#](#1-framework-layer--where-the-operator-enters)
<a id="11-pytorch-eager-atenmm--atenaddmm"></a>
## 1.1 PyTorch (eager): `aten::mm` / `aten::addmm` [#](#11-pytorch-eager-atenmm--atenaddmm)
The Python call `torch.mm(a, b)` enters the dispatcher as `aten::mm`, which lands on the CUDA implementation registered by `TORCH_IMPL_FUNC`. In pytorch d2bf5f9, `aten/src/ATen/native/cuda/Blas.cpp:913` defines `TORCH_IMPL_FUNC(addmm_out_cuda)`, and `aten/src/ATen/native/cuda/Blas.cpp:556` defines `addmm_out_cuda_impl`, the single funnel that selects the BLAS backend. The eager path does **not** contain a GEMM kernel: it calls into the vendor library through `aten/src/ATen/cuda/CUDABlas.cpp` — `cublasGemmEx` at line 1260, `cublasLtMatmul` at lines 651 and 1997, `cublasGemmStridedBatchedEx` at line 743 — after `cublasLtMatmulAlgoGetHeuristic` (lines 617/629) picks an algorithm. The same file carries the HIP-equivalent cache keys (`HipblasltCacheKey`, line 313), which is how one source tree reaches both cuBLASLt and hipBLASLt.

Plain English: PyTorch decides *which library call* to make, not *which kernel runs*. The kernel selection happens inside the closed (CUDA) or open (ROCm) math library.

Stream selection is explicit: `at::cuda::getCurrentCUDAStream` is declared in `c10/cuda/CUDAStream.h:226` (pytorch d2bf5f9) and forwarded from `aten/src/ATen/cuda/CUDAContext.h`; every library call below receives that stream handle.

<a id="12-pytorch-eager-convolution-and-sdpa"></a>
## 1.2 PyTorch eager: convolution and SDPA [#](#12-pytorch-eager-convolution-and-sdpa)
- Convolution: `aten/src/ATen/native/cudnn/Conv_v8.cpp` uses the cuDNN frontend graph API —
`cudnnBackendExecute` at lines 423 and 448 (pytorch d2bf5f9). The plan/engine choice is made by cuDNN (**binary only**); PyTorch only supplies descriptors (`ConvDescBuilder`, `aten/src/ATen/native/cudnn/Conv_v8.cpp:117-127`).

- Scaled dot-product attention: `aten/src/ATen/native/transformers/cuda/attention.cu` dispatches
among backends via `sdp_utils.cpp` (`select_sdp_backend`, `sdp_utils.cpp:1378`; backend enum use at `attention.cu:800`). The flash path calls `at::_flash_attention_forward` at `attention.cu:942` (impl `_scaled_dot_product_flash_attention_cuda` at `:908`, `_flash_attention_forward_impl` at `:476`). The FMHA kernel bodies are compiled into libtorch from `aten/src/ATen/native/transformers/cuda/flash_attn/` (`flash_api.cpp:292` `run_mha_fwd` → `run_mha_fwd_<elem_type, kHeadDim, Is_causal>` template dispatch at `:297-299`) — source-backed for the *call site and dispatch*, but the CUTLASS kernel selection logic lives in `sdp_utils.cpp`. The cuDNN SDPA backend is `aten/src/ATen/native/cudnn/MHA.cpp` (cudnn_frontend graph; `check_cudnn_sdpa_execution` at `:201`) — **binary only** below the cuDNN API.

- **ROCm attention backends** (same `attention.cu`, guarded by `__HIP_PLATFORM_AMD__`): the
wrapper also includes `<ATen/native/cudnn/hip/MHA.h>` under that guard (`attention.cu:65-69`); that header is **not present in the upstream pytorch tree at this revision** (it ships with the ROCm fork of PyTorch — `not checked` here). The `mha_fwd` wrapper (`attention.cu:118`) branches on `USE_ROCM_CK_SDPA` + `getROCmFAPreferredBackend()`: the **CK backend** calls `mha_fwd_ck` (`attention.cu:138`; kernel source `aten/src/ATen/native/transformers/hip/flash_attn/ck/mha_fwd_ck.hip`, which includes `<fmha_fwd.hpp>` from composable_kernel), otherwise the **AOTriton backend** is used (`attention.cu:1783-1790`: `aotriton::v2::flash::check_gpu`, restricted to gfx90a/gfx942/gfx1100 — MI200/MI300X/Navi31). The AOT FMHA source is `aten/src/ATen/native/transformers/hip/flash_attn/aot/mha_all_aot.hip`. Composable Kernel's FMHA code generator lives in `composable_kernel/dispatcher/codegen/fmha/` (`codegen.py`, `instance_gen.py`, `fmha_arch_specs.json`) with runtime dispatch in `composable_kernel/dispatcher/include/ck_tile/dispatcher/fmha_dispatcher.hpp`.

<a id="13-pytorch-compiled-torchcompile--inductor"></a>
## 1.3 PyTorch compiled: torch.compile / Inductor [#](#13-pytorch-compiled-torchcompile--inductor)
`torch.compile` replaces the ATen call with generated code. Two shapes matter for dispatch:

- **Extern kernels**: `torch/_inductor/kernel/mm.py:198` (pytorch d2bf5f9) defines
`aten_mm = ExternKernelChoice(torch.mm, "at::mm_out", ...)` — the compiled graph calls straight back into the ATen op (→ §1.1 → cuBLAS/cuBLASLt). The generated wrapper imports `extern_kernels` from `torch._inductor.select_algorithm` (`torch/_inductor/codegen/wrapper.py:2761`).

- **Triton**: Inductor generates a Triton launcher; `torch/_inductor/runtime/triton_heuristics.py:3312`
emits `def launcher(...)` Python source that eventually calls the Triton runtime, which invokes `cuLaunchKernel` (CUDA) or the HIP equivalent. The generated-code path is distinct from the hand-written library path: same runtime submission, different kernel author.

<a id="14-jax--xla"></a>
## 1.4 JAX → XLA [#](#14-jax--xla)
`jax.lax.dot_general` is defined in `jax/jax/_src/lax/lax.py:3195` (jax bec0283). It lowers to the HLO `dot` operation; XLA:GPU then emits either a generated kernel or a library call. In openxla/xla fbc4b68 the GPU codegen emitters live under `xla/backends/gpu/codegen/emitters/` (e.g. `mlir_kernel_emitter.cc`), and the cuBLASLt matmul algorithm selection is in `xla/stream_executor/cuda/cublas_lt_matmul_algorithm.cc`. The HLO→kernel boundary inside XLA is **not checked** here beyond these entry points; the JAX→XLA client boundary itself crosses into jaxlib (binary).

<a id="15-serving-stacks-vllm-example"></a>
## 1.5 Serving stacks (vLLM example) [#](#15-serving-stacks-vllm-example)
vLLM 31ee956 calls framework ops and custom kernels through `vllm/vllm/_custom_ops.py`: `torch.ops._rocm_C.paged_attention` at line 121 and `torch.ops._C.merge_attn_states` at line 157. The `torch.ops._C` / `_rocm_C` namespaces are registered from `csrc/` (e.g. `csrc/attention/merge_attn_states.cu`). So a vLLM attention call is: Python `_custom_ops` → custom C++/CUDA op → (for paged attention) a hand-written kernel in `csrc/`, **not** the PyTorch SDPA path of §1.2. This is the "custom kernel" branch the task asks to separate.
