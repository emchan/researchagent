# AI Dependency Resolution

This document resolves, for each cloned project, the declared dependency tree and records the **AI-related** projects in it. For every project it notes the manifest(s) inspected, the relevant version constraints, and which dependency (or vendored subtree) is the source of the embedded AI kernels/library.

All paths are relative to the repository root. Repositories are cloned under `git-repos/`.
The commit-level evidence for each dependency claim is in [`findings.db`](../findings.db) /
[`findings.md`](findings.md); the kernel files each dependency contributes are catalogued in
[`kernels.md`](kernels.md).

Legend: **★** = dependency that supplies the project's embedded AI kernels; **backend** = the non-CUDA (or CUDA) runtime it targets.

---

## Summary table

| Project | Principal AI dependencies (declared) | Source of embedded AI kernels/library | Backend evidence in `findings.db` |
|---|---|---|---|
| pytorch | CUTLASS, FlashAttention, Composable Kernel, AITER, NCCL, oneDNN, XNNPACK, cuDNN | vendored submodules + `third_party/xpu.txt` pin | cuda×14, rocm×11, cpu×8, xpu×6 |
| llama-cpp | torch (CPU tooling), transformers, sentencepiece; ggml is self-contained | 19 `ggml-*` backends, no external kernel dep | vulkan×20, opencl×15, amx×4, webgpu×3 |
| vllm | torch, FlashInfer, CUTLASS DSL, AITER, Marlin, tpu-inference, vllm-xpu-kernels | per-backend `requirements/*.txt` | rocm×9, cuda×8, xpu×6, amx×6 |
| sglang | torch, flashinfer, sglang-kernel / sgl-kernel, DeepEP/DeepGEMM, TileLang, NVSHMEM | AMD work via `3rdparty/amd` + AITER | rocm×10, cuda×6, amx×6, musa×5 |
| tgi | transformers, tokenizers, kernels hub, bitsandbytes, flashinfer; Rust router | Gaudi/Neuron/ROCm/XPU backend crates | rocm×8, ipex×7, xpu×6, hpu×5 |
| tensorflow | XLA (vendored `third_party/xla`), cuDNN/cuBLAS, oneCCL, Triton codegen | TFLite Vulkan/OpenCL/Metal delegates | opencl×10, triton×7, vulkan×5, rocm×4 |
| deepspeed | torch, Triton, transformers, accelerate; per-accelerator op builders | CPU Adam + NPU/HPU/XPU builder kernels | npu×7, xpu×5, rocm×4, metal×3 |
| transformers | torch, accelerate, tokenizers, safetensors, kernels-community | flash-attn kernels resolved from the Hub | rocm×6, metal×4, xpu×4, ipex×4 |
| sycl-compiler | LLVM/MLIR, oneAPI SYCL runtime, Level Zero, IGC | compiler generates kernels + AMX/JM lowering | sycl×14, amx×11, cuda×1 |
| jax | jaxlib → XLA, libtpu, jax-cuda12/13-plugin, ml_dtypes | Pallas/Mosaic kernels live in jaxlib | rocm×6, cpu×5, cuda×5, tpu×4 |
| triton | LLVM/MLIR, nanobind, cmake, ninja | NVIDIA + AMD backends in `third_party/` | rocm×17, cuda×4, cpu×1 |
| diffusers | transformers, torch, accelerate, peft, torchsde, onnx, safetensors | attention processors delegate to SDPA/flash-attn | cuda×6, xpu×4, rocm×3, neuron×3 |
| directml | microsoft.ai.directml 1.9.1 (NuGet), DirectMLX.h, gpgmm, pybind11 | metacommand kernels shipped in DirectML.dll | dml×20 |
| thunderkittens | CUDA Toolkit (C++20 header-only) | tile primitives for Hopper/Blackwell/Rubin | cuda×18, cpu×1 |
| rccl | ROCm, amd_smi/rocm_smi, rocSHMEM, mscclpp submodules | NCCL fork with GDA alltoall + MSCCL kernels | rocm×19 |
| xformers | torch >= 2.10, `mslk`, CUTLASS submodule | CUTLASS + `triton_splitk` attention kernels | rocm×7, cuda×6, triton×4, cpu×1 |
| flash-attention | torch, CUDA Toolkit; submodules CUTLASS + composable_kernel + AITER | FA2 CUDA / FA3 Hopper / FA4 CuTe / ROCm CK+Triton | cuda×11, rocm×6, triton×1 |
| cutlass | cuda-python >= 11.8, CUDA Toolkit, NumPy, SciPy | header-only CuTe/CUTLASS templates | cuda×18 |
| sycl-tla | SYCL/oneAPI DPC++, NumPy, SciPy; CUTLASS fork | CuTe/Xe kernels for PVC, BMG, CRI | sycl×18 |
| nccl | CUDA Toolkit, IB/RoCE plugins, NCCL4PY bindings | LL/LL128/simple/symmetric device kernels | cuda×17, cpu×1 |
| deep-ep | torch, NVSHMEM, NCCL, CUDA Toolkit, DeepJIT submodule | NVLink/IBGDA dispatch-combine kernels | cuda×18 |
| deep-gemm | torch, CUDA Toolkit, CUTLASS + DeepJIT submodules | SM90/SM100 FP8/FP4 grouped GEMM kernels | cuda×16 |
| sageattention | torch + CUDAExtension, Triton kernels | SM80/SM89/SM90 quantized attention | cuda×12, triton×3 |
| msccl | NCCL (base runtime), CUDA Toolkit; optional NPKit and GDRCopy | XML/MSCCLang custom collective algorithms interpreted on NCCL primitives | cuda×12 |
| cuda-tile | CUDA Toolkit, LLVM external project | CUDA Tile IR dialect + CAPI/Python bindings | cuda×9 |
| megakernels | transformers==4.48.3, accelerate, pybind11, ThunderKittens submodule | persistent megakernel demos | cuda×4 |
| linux | Linux kernel DRM/DMA-BUF/MDL frameworks, GPU driver ABI | DRM_ACCEL AI accelerator drivers, DRM compute, DMA-BUF shared memory | ai×1 |

27 projects; full per-project resolution follows. Counts are findings per backend from [`findings.db`](../findings.db).

---

## 1. TensorFlow — `git-repos/tensorflow`

- **Manifests:** `requirements_lock_3_10.txt` … `requirements_lock_3_14.txt`, Bazel `WORKSPACE`/`third_party/`, `tensorflow/compiler/`.
- **AI deps (locked):**
  - `nvidia-cublas==13.7.0.27` / `nvidia-cublas-cu12==12.5.3.2`
  - `nvidia-cudnn-cu12==9.10.2.21`, `nvidia-cudnn-cu13==9.12.0.46`
  - `nvidia-cuda-runtime==13.4.49` / `-cu12==12.5.82`, `nvidia-cuda-nvcc`, `nvidia-cuda-nvrtc`, `nvidia-cuda-cupti`, `nvidia-cufft`, `nvidia-curand`, `nvidia-cusolver`, `nvidia-cusparse`, `nvidia-nccl`
  - `jax==0.4.7` (test-only), `numpy==2.1.3`
- **Backend deps:**
  - **ROCm/HIP:** `tensorflow/stream_executor/rocm/`, `cuda/` and `rocm/` mirror trees; `tensorflow/core/platform/rocm*`.
  - **Vulkan:** TFLite GPU delegate, `tensorflow/lite/delegates/gpu/vulkan/`, Vulkan headers pinned in `third_party/vulkan_headers`.
  - **oneAPI:** `tensorflow/core/platform/oneapi*`, oneCCL backend, XPU (Intel GPU) support.
  - **Triton codegen:** `tensorflow/compiler/xla/backends/gpu/codegen/triton/`, `xla/service/gpu/triton_*`.
- **Kernel source:** ★ XLA codegen emits **Triton** kernels for GPU targets; ★ ROCm MIOpen/hipBLAS libraries; ★ TFLite Vulkan/OpenCL delegates compile GLSL/SPIR-V shaders at runtime; ★ oneDNN/oneCCL for XPU.

---

## 2. PyTorch — `git-repos/pytorch`

- **Manifests:** `CMakeLists.txt`, `pyproject.toml`, `setup.py`, `requirements.txt`.
- **CMake backend switches:** `USE_CUDA`, `USE_ROCM`, `USE_ROCM_CK_GEMM`, `USE_ROCM_CK_SDPA`, `USE_ROCM_CK_SDPA_GFX11`, `USE_ROCM_CK_SDPA_GFX12`, `USE_CUDNN`, `USE_CUSPARSELT`.
- **Vendored kernel/library sources (`third_party/`):**
  - ★ `third_party/cutlass` — CUTLASS GEMM/attention templates (CUDA).
  - ★ `third_party/flash-attention` — FlashAttention kernels.
  - ★ `third_party/composable_kernel` (CK) — AMD ROCm GEMM + SDPA kernels (**non-CUDA**).
  - ★ `third_party/aiter` — AMD AI tensor-engine kernels.
  - ★ `third_party/nccl_ep` / `nccl` — collectives.
  - ★ `third_party/cudnn_frontend` — cuDNN frontend.
  - ★ `third_party/xnnpack`, `fbgemm`, `ideep` (oneDNN), `kleidiai`, `pocketfft`, `sleef`, `cpuinfo` — CPU/SIMD kernels.
  - ★ `third_party/VulkanMemoryAllocator` (→ `GPUOpen-LibrariesAndSDKs/VulkanMemoryAllocator.git`) — Vulkan allocator.
  - ★ `third_party/mslk` (→ `meta-pytorch/MSLK.git`) — MoE/system kernel library.
  - ★ `third_party/kleidiai` (→ `ARM-software/kleidiai.git`) — Arm SME/NEON micro-kernels.
  - ★ `third_party/xpu.txt` — pins the `torch-xpu-ops` commit supplying XPU/SYCL ops.
- **Kernel source:** ★ `aten/src/ATen/native/cuda/` (CUDA), `aten/src/ATen/native/hip/` (ROCm), `aten/src/ATen/native/mps/` (Apple Metal), `aten/src/ATen/native/vulkan/` (Vulkan), `aten/src/ATen/native/cpu/` (CPU). Inductor lowers to Triton (`torch/_inductor/codegen/triton*`).

---

## 3. JAX — `git-repos/jax`

- **Manifests:** `pyproject.toml`, `setup.py`.
- **AI deps:**
  - `jaxlib >= min, <= jax_version` ★ (XLA runtime — source of compiled kernels)
  - `ml_dtypes>=0.7.0`, `numpy>=2.2`, `opt_einsum`
- **Backend extras:**
  - `[tpu]`: `libtpu`, `requests`
  - `[cuda]`: `jax-cuda12-plugin[with-cuda]`; `[cuda12]` / `[cuda13]`: `jax-cuda12-plugin` /
    `jax-cuda13-plugin` (+ `-pyexe` variants), each pinned to the same `jaxlib` version
  - `[cpu]`: no extras (CPU needs nothing beyond `jaxlib`)
- **Kernel source:** ★ `jaxlib` bundles **XLA** (GPU/TPU/CPU backends) and **Pallas/Triton** lowering (`jax/_src/pallas/`, `jax/experimental/pallas/`). No kernels are in the Python `jax` package itself.

---

## 4. DeepSpeed — `git-repos/deepspeed`

- **Manifests:** `setup.py`, `requirements/requirements*.txt`.
- **AI deps:**
  - `torch>=2.0.0` ★, `triton>=2.1.0` ★ (retained for backward compatibility; PyTorch owns Triton)
  - `transformers>=4.45.0` / `>=4.51.3`, `accelerate`, `qtorch==0.3.0`, `torchembed>=0.3.1`, `torchvision`
  - `nvidia-ml-py` (CUDA-only extra)
- **Backend deps:** `setup.py` branches on `OpBuilder.is_rocm_pytorch()` and `get_accelerator().device_name()`; supports CUDA, ROCm, Intel XPU, NPU (Ascend), CPU via the `accelerator` abstraction.
- **Kernel source:** ★ `deepspeed/ops/` JIT/CUDA kernels (Adam, transformer, sparse attention, quantization) + Triton kernels; ★ ROCm-compatible builds of the same ops.

---

## 5. Transformers — `git-repos/transformers`

- **Manifests:** `pyproject.toml`, `setup.py`.
- **AI deps (extras):**
  - `torch>=2.6`, `torchaudio`, `torchvision`, `accelerate>=1.1.0`
  - `deepspeed>=0.9.3`, `optimum-benchmark>=0.3.0`
  - `safetensors>=0.8.0`, `tokenizers>=0.23.1,<0.24.0`, `huggingface-hub`, `numpy>=1.17`
  - Optional runtime integrations: `mlx`, `torch_npu`, `habana_frameworks`, `flash_attn`, `bitsandbytes`, `peft`, `kernels`
- **Kernel source:** ★ attention backends dispatch to `flash_attn` (CUDA/ROCm), `flash_attention_3/4`, SDPA (PyTorch native), and `kernels-community` hub kernels; the Python package itself vendors no device kernels.

---

## 6. Text Generation Inference (TGI) — `git-repos/tgi`

- **Manifests:** Rust `Cargo.toml` (router/launcher/benchmark), Python `server/pyproject.toml`, `server/requirements_cuda.txt`, `server/requirements_gen.txt`.
- **AI deps (Python server):**
  - `transformers>=4.51.0`, `tokenizers>=0.20.3`, `safetensors>=0.4.5`, `huggingface-hub>=0.30.1`, `hf-xet`, `kernels>=0.2.1`
  - `accelerate==1.6.0`, `bitsandbytes==0.45.5`, `compressed-tensors==0.9.4`, `peft`, `outlines`, `datasets`
  - `numpy>=1.26,<3`, `scipy>=1.13.1`, `protobuf>=5.28.3`
- **Backend deps:** kernel selection is dynamic (`--kernel`/backend autodetect); supports CUDA, ROCm, Intel XPU, Habana Gaudi, Neuron, TPU through `kernels` and optional backends.
- **Kernel source:** ★ `kernels` hub package downloads prebuilt attention/quantization kernels per backend; ★ `bitsandbytes`/`compressed-tensors` supply quantized GEMM kernels.

---

## 7. vLLM — `git-repos/vllm`

- **Manifests:** `pyproject.toml`, `setup.py`, `CMakeLists.txt`, `requirements/{common,cuda,rocm,tpu,xpu,cpu}.txt`.
- **AI deps (common):**
  - `torch==2.14.0` ★, `triton` ★, `flashinfer-python==0.7.6` ★
  - `nvidia-cutlass-dsl[cu13]==4.8.0`, `nvidia-cudnn-frontend>=1.33.0`, `cuda-python`
  - `transformers>=5.16.1,<5.25.0`, `tokenizers>=0.23.3`, `safetensors>=0.6.2`
  - `ray>=2.9`, `numba==0.65.0`, `numpy`, `protobuf`, `outlines_core`
- **Per-backend requirements:**
  - **CUDA** `requirements/cuda.txt`: `torch==2.14.0`, CUDA wheels + `flashinfer`.
  - **ROCm** `requirements/rocm.txt` (**non-CUDA**): `amd-quark==0.12.post1`, `tilelang==0.1.10`, `conch-triton-kernels==1.2.1`, `mooncake-transfer-engine-rocm==0.3.14`, `fastsafetensors`.
  - **TPU** `requirements/tpu.txt`: `tpu-inference==0.32.0`, `nixl==0.3.0`.
  - **XPU** `requirements/xpu.txt` (**non-CUDA**): `triton==3.9.0+xpu`, `torch==2.15.0` (XPU wheel), `auto_round_lib==0.16.0`, `vllm-xpu-kernels`.
  - **CPU** `requirements/cpu.txt`: `torch==2.14.0+cpu`, `triton-cpu==3.8.0`, `intel-openmp==2024.2.1`.
- **Kernel source:** ★ `vllm/attention/ops/`, `vllm/model_executor/layers/` custom CUDA/Triton kernels; ★ FlashInfer for attention; ★ ROCm uses `triton`/CK and `amd-quark`; ★ XPU uses `vllm-xpu-kernels`; ★ TPU uses `tpu-inference`/Pallas.

---

## 8. SGLang — `git-repos/sglang`

- **Manifests:** `python/pyproject.toml`, `python/setup.py`.
- **AI deps:**
  - `torch==2.14.1` ★, `cuda-python>=13.0`
  - `flashinfer_python[cu13]==0.7.5.post1` ★, `sglang-kernel==0.4.11` ★, `sgl-flash-mla==1.0.5`, `sgl-fa3==0.1.0`, `sgl-deep-ep==0.1.3`, `sgl-deep-gemm==0.2.9`, `sgl-deepseek-recipe==0.2.1`
  - `nvidia-cutlass-dsl[cu13]==4.8.0`, `tilelang==0.1.12`, `nvshmem4py-cu13`, `nvidia-mathdx==25.6.0`
  - `torch_memory_saver>=0.0.9.post1`, `torchaudio`, `torchvision`, `transformers`, `timm==1.0.25`
- **Kernel source:** ★ `sgl-kernel` / `sglang-kernel` wheels embed CUDA kernels; ★ FlashInfer attention; ★ `sgl-deep-gemm`, `sgl-flash-mla`, `sgl-fa3` are dedicated attention/MoE kernel packages; ★ `tilelang` for tile-level codegen; ★ `nvshmem4py` for NVSHMEM collectives.

---

## 9. Diffusers — `git-repos/diffusers`

- **Manifests:** `pyproject.toml`, `setup.py`.
- **AI deps:**
  - **Runtime:** `huggingface-hub`, `numpy`, `safetensors`, `Pillow`, `regex`, `requests`, `filelock`, `importlib_metadata`
  - **Extras:** `torch>=2.6`, `accelerate>=0.31.0`, `peft>=0.17.0`, `torchsde`, `onnx`, `sentencepiece`, `protobuf`
- **Backend deps:** optional `torch_npu` (Ascend), `habana_frameworks` (Gaudi), Intel XPU, MPS — resolved dynamically in `src/diffusers/utils/import_utils.py`.
- **Kernel source:** ★ upstream attention processors delegate to PyTorch SDPA / `flash_attn` / xFormers; the package vendors no device kernels of its own.

---

## 10. llama.cpp — `git-repos/llama-cpp`

- **Manifests:** `pyproject.toml`, `requirements.txt`, `ggml/CMakeLists.txt`.
- **AI deps (Python tooling):** `torch>=2.6.0,<3.0.0` (CPU wheel `2.11.0+cpu` / `2.15.0+cpu`), `transformers==4.57.6`, `numpy`, `sentencepiece`, `protobuf`.
- **Backend CMake options (`GGML_*`):**
  - `GGML_CUDA`, `GGML_CUDA_GRAPHS`, `GGML_CUDA_FA`, `GGML_CUDA_NCCL`, `GGML_CUDA_NO_VMM`
  - `GGML_HIP`, `GGML_HIP_GRAPHS`, `GGML_HIP_RCCL`, `GGML_HIP_MMQ_MFMA` (**ROCm**)
  - `GGML_VULKAN`, `GGML_VULKAN_*` (**Vulkan**)
  - `GGML_SYCL` (**SYCL**), `GGML_METAL` (**Metal**), `GGML_OPENCL`, `GGML_WEBGPU`
  - `GGML_BLAS`, `GGML_CPU_KLEIDIAI`, `GGML_CPU_HBM`
- **Kernel source:** ★ `ggml/src/ggml-cuda/`, `ggml/src/ggml-hip/`, `ggml/src/ggml-vulkan/`, `ggml/src/ggml-sycl/`, `ggml/src/ggml-metal/`, `ggml/src/ggml-opencl/`, `ggml/src/ggml-cpu/` — one hand-written kernel family per backend.

---

## 11. DirectML — `git-repos/directml`

- **Manifests:** `python/setup.py`, `CMakeLists.txt`, NuGet `microsoft.ai.directml`.
- **AI deps:**
  - ★ `microsoft.ai.directml` **1.9.1** (NuGet, Windows x64) — DirectX 12 compute runtime
  - ★ `DirectMLX.h` (header-only C++ operator DSL, vendored/copied at build)
- **Backend deps:** Direct3D 12 / DXCore; runs on AMD, Intel, Qualcomm and NVIDIA GPUs (vendor-agnostic), plus NPUs exposed through DML.
- **Kernel source:** ★ DirectML metacommands + shaders are provided by the closed-source `DirectML.dll`; this repo supplies the open-source operator/device plumbing and samples.

---

## 12. xFormers — `git-repos/xformers`

- **Manifests:** `pyproject.toml`, `setup.py`, `requirements.txt`.
- **AI deps:** `torch >= 2.10` ★ (build-system requirement), `numpy`,
  `mslk` (from the `meta-pytorch/MSLK` kernel library, also vendored by PyTorch).
- **Backend deps:** CUDA and ROCm builds (`XFORMERS_BUILD_TYPE`, CUDA version detection); attention dispatch selects `cutlass`, `flash`, `triton`, or `small_k` backends.
- **Kernel source:** ★ `xformers/csrc/attention/` and `xformers/csrc/swiglu/` hand-written + CUTLASS-based CUDA kernels; ★ Triton kernels under `xformers/ops/`.

---

## 13. SageAttention — `git-repos/sageattention`

- **Manifests:** `pyproject.toml`, `setup.py`.
- **AI deps:** `torch` ★ (build-time via `torch.utils.cpp_extension.CUDAExtension`, `CUDA_HOME`,
  and `torch._C._GLIBCXX_USE_CXX11_ABI`), `triton` ★ for the Triton kernels under
  `sageattention/triton/`; `SAGEATTN_SKIP_CUDA_BUILD` disables the CUDA extension build.
- **Backend deps:** NVIDIA CUDA (SM80/SM89/SM90/SM120); optional Triton path; Windows build support.
- **Kernel source:** ★ `csrc/` quantized attention kernels (`qattn`, INT8/FP8/FP4) compiled via `CUDAExtension`.

---

## 14. FlashAttention — `git-repos/flash-attention`

- **Manifests:** `setup.py` (there is no `pyproject.toml` at HEAD — the build is driven entirely
  by `setup.py`, which resolves wheels from GitHub releases unless `FLASH_ATTENTION_FORCE_BUILD`).
- **AI deps:** `torch` ★, `triton` ★ (Hopper/AMD path); build uses `CUDAExtension`/`CUDA_HOME` and `ROCM_HOME` + `IS_HIP_EXTENSION`.
- **Backend deps:**
  - `BUILD_TARGET=cuda` (default) — SM80/SM90/SM100 kernels.
  - `BUILD_TARGET=rocm` — `ROCM_BACKEND` chooses `triton` or `ck` (**Composable Kernel**) (**non-CUDA**).
- **Kernel source:** ★ `csrc/flash_attn/` CUDA kernels; ★ `hopper/` (FA3) and Blackwell (FA4) kernels; ★ ROCm path uses Triton or CK kernels from `csrc/composable_kernel/`.

---

## 15. CUTLASS — `git-repos/cutlass`

- **Manifests:** `pyproject.toml`, `CMakeLists.txt`.
- **AI deps:** `cuda-python>=11.8.0` ★, `numpy`, `scipy`; CUDA Toolkit ≥ 11.x; C++17.
- **Backend deps:** NVIDIA CUDA (SM70–SM100); `CUTLASS_LIBRARY_IGNORE_KERNELS`/`CUTLASS_LIBRARY_EXCLUDE_KERNELS` control the built kernel set.
- **Kernel source:** ★ header-only C++ templates in `include/cutlass/` and `include/cute/` — the canonical GEMM/conv/attention building blocks reused by PyTorch, xFormers, FlashAttention, vLLM, SGLang, and forked by SYCL-TLA.

---

## 16. SYCL-TLA (CUTLASS fork for SYCL) — `git-repos/sycl-tla`

- **Manifests:** `pyproject.toml`, `CMakeLists.txt`.
- **AI deps:** `numpy`, `scipy`; **Intel oneAPI DPC++/SYCL** runtime; C++17.
- **CMake switches:** `CUTLASS_ENABLE_SYCL`, `CUTLASS_SYCL_PROFILING_ENABLED`, `CUTLASS_SYCL_BUILTIN_ENABLE`, `CUTLASS_TEST_FOR_CRI`.
- **Lineage:** ★ direct fork of NVIDIA **CUTLASS** (`project(CUTLASS …)` retained) retargeted from CUDA to **SYCL/Intel GPUs** (PVC, BMG, CRI).
- **Kernel source:** ★ `include/cute/arch/` Xe (Intel GPU) copy/MMA atoms, `include/cutlass/` SYCL kernels; ★ SYCL-TLA's kernels are the SYCL re-implementation of CUTLASS kernels.

---

## 17. Triton — `git-repos/triton`

- **Manifests:** `pyproject.toml`, `setup.py`, `CMakeLists.txt`, `python/requirements.txt`.
- **AI deps / build deps:** `setuptools`, `wheel`, `cmake>=3.20,<4.0`, `ninja>=1.11.1`, `nanobind==2.10.2`, `lit`; bundled **LLVM/MLIR** ★.
- **Backend deps:** NVIDIA CUDA (`third_party/nvidia`), AMD ROCm (`third_party/amd`), and pluggable backends via `TRITON_PLUGIN_DIRS`; `find_therock_rocm_include_dir` in `setup.py`.
- **Kernel source:** ★ Triton compiles Python DSL to PTX/AMDGCN through LLVM; backends in `third_party/{nvidia,amd}/` supply target-specific lowering and runtime drivers.

---

## 18. CUDA Tile — `git-repos/cuda-tile`

- **Manifests:** `CMakeLists.txt`.
- **AI deps:** CUDA Toolkit + **LLVM** (external project); C++.
- **CMake switches:** `CUDA_TILE_BUILD_IN_LLVM`, `CUDA_TILE_ENABLE_CAPI`, `CUDA_TILE_ENABLE_BINDINGS_PYTHON`.
- **Kernel source:** ★ `cuda-tile` dialect/compiler for tile-level GPU programming, built as an LLVM external project; generates CUDA tile kernels.

---

## 19. ThunderKittens — `git-repos/thunderkittens`

- **Manifests:** none at the root (header-only C++/CUDA); per-kernel makefiles in `kernels/`
  (`kernels/common.mk`, where `NVCC := nvcc` sets the arch flags) and `tests/Makefile`.
- **AI deps:** CUDA Toolkit ★; C++20; CUTLASS headers (optional).
- **Kernel source:** ★ `include/tk/` tile primitives (TMA, TMEM, warp specialization, MMA) and `kernels/` attention/GEMM kernels for Hopper/Blackwell.

---

## 20. MegaKernels — `git-repos/megakernels`

- **Manifests:** `pyproject.toml`.
- **AI deps:** `transformers==4.48.3`, `accelerate`, `einops`, `pydra-config>=0.0.13`, `pybind11`, `openai`, `tabulate`, `tqdm`, `matplotlib`, `psutil`.
- **Kernel source:** ★ megakernel fusion examples built on CUDA/C++ (`pybind11` extensions) and Transformer inference; benchmark/test suite rather than a library.

---

## 21. SYCL Compiler (Intel LLVM) — `git-repos/sycl-compiler`

- **Manifests:** `pyproject.toml` (hatchling), LLVM CMake.
- **AI deps:** **LLVM/MLIR** ★, **oneAPI DPC++ SYCL runtime**, Level Zero loader (`UR`), Intel Graphics Compiler (IGC).
- **Backend deps:** SYCL/SPIR-V for Intel GPUs (PVC/BMG/CRI), plus CUDA/HIP/Level-Zero adapters in the Unified Runtime (`sycl/`, `unified-runtime/`).
- **Kernel source:** ★ the compiler itself generates device code; MLIR dialects (`sycl`, `x86` AMX/Joint-Matrix lowering, `gpu`) and `libomptarget`/offload produce the kernels other projects run.

---

## 22. NCCL — `git-repos/nccl`

- **Manifests:** `CMakeLists.txt`, `Makefile`, `bindings/` (`bindings/nccl4py` Python bindings,
  `bindings/ir`), `plugins/` (net/tuner/graph event plugins), `pkg/`.
- **AI deps:** `find_package(CUDAToolkit REQUIRED)` ★; `NCCL_EMIT_LLVM_IR`, `NCCL_EXACT_KERNEL_NAMES`, `NCCL_EMIT_LTO_IR`, `BUILD_NCCL4PY`.
- **Backend deps:** NVIDIA CUDA, NVLink/P2P, IB/RoCE (network plugins under `plugins/`).
- **Kernel source:** ★ `src/device/` NCCL device kernels (all-reduce, all-gather, reduce-scatter, broadcast) and `src/transport/` (P2P, SHM, net).

---

## 23. RCCL (ROCm Communication Collectives Library) — `git-repos/rccl`

- **Manifests:** `CMakeLists.txt`, ROCm toolchain.
- **AI deps:** ★ **ROCm** (`ROCM_PATH`), `amd_smi`, `rocm_smi`, `rocprofiler-register`; `ENABLE_ROCSHMEM`, `RCCL_ROCPROFILER_REGISTER`.
- **Lineage:** ★ fork of **NCCL** retargeted to **AMD ROCm/HIP** (`Migrating rccl` root commit).
- **Backend deps:** AMD GPUs (gfx9/CDNA), XGMI, IB/RoCE, DMABUF, P2P; rocSHMEM optional.
- **Kernel source:** ★ `src/device/` HIP collectives kernels; `src/transport/` ROCm transports.

---

## 24. DeepEP — `git-repos/deep-ep`

- **Manifests:** `setup.py`, `CMakeLists.txt`.
- **AI deps:** `torch` ★ (`CUDAExtension`), `find_package(CUDAToolkit REQUIRED)`, NCCL root/include/lib; env knobs `EP_NCCL_ROOT_DIR`, `EP_DEFAULT_RDMA_SL`.
- **Backend deps:** NVIDIA CUDA, NVLink, IBGDA/RDMA (InfiniBand GPUDirect Async).
- **Kernel source:** ★ `csrc/` expert-parallel dispatch/combine kernels and low-latency CUDA kernels.

---

## 25. DeepGEMM — `git-repos/deep-gemm`

- **Manifests:** `setup.py`, `CMakeLists.txt`, `csrc/`, `deep_gemm/include/`,
  `third-party/cutlass` (git submodule).
- **AI deps:** `torch` ★ (required at build time for version/arch detection), CUDA Toolkit (nvcc,
  per-SM arch flags from `torch.version.cuda`), ★ `third-party/cutlass/include/{cute,cutlass}` —
  the setup.py adds CUTLASS include dirs to every extension, so DeepGEMM is a CUTLASS-dependent
  kernel library.
- **Backend deps:** NVIDIA only — SM90 (Hopper WGMMA) and SM100/SM10x (Blackwell `tcgen05`,
  TMEM, TMA multicast, 2-CTA clusters). `tilelang` appears in one experimental test, not as a
  build dep.
- **Kernel source:** ★ `deep_gemm/include/deep_gemm/impls/` (19 `.cuh`: `sm90_bf16_gemm`,
  `sm100_fp8_fp4_gemm_1d1d`, `sm100_fp8_fp4_mega_moe_inference`, `sm100_mega_mhc_inference`,
  `sm100_mqa_logits`, `sm100_sparse_mqa_logits`, `sm100_tf32_hc_prenorm_gemm`, …) plus
  `csrc/jit_kernels/` — compiled just-in-time at import (DeepJIT), which is why CUTLASS is needed
  as headers rather than a linked library.

## 26. MSCCL (Microsoft Collective Communication Library) — `git-repos/msccl`

- **Manifests:** top-level `Makefile`, `makefiles/common.mk` (CUDA paths, `NVCC_GENCODE`,
  `NPKIT`, `NVTX`), `src/Makefile`, `ext-net/{dummy,google-fastsocket}/Makefile`,
  `dockerfiles/Dockerfile`, and `patches/` for replacing PyTorch's bundled NCCL.
- **AI deps:** ★ **NCCL** — MSCCL is a modified NCCL runtime, not a standalone library: the
  device primitives (`prims_ll.h`, `prims_ll128.h`, `prims_simple.h`), transports and
  bootstrap are inherited from NCCL, and MSCCL adds an XML/MSCCLang algorithm interpreter
  (`src/collectives/device/msccl_interpreter.h`). ★ CUDA Toolkit (`nvcc`, `cudart`) is the
  only required build dependency; `NPKIT=1` enables optional NPKit tracing, and GDRCopy is
  probed at runtime for the work FIFO.
- **Backend deps:** NVIDIA CUDA + NVLink, IB/RoCE, GDRCopy, Google FastSocket (optional
  external net plugin). **No ROCm, SYCL, or other non-CUDA backend** — the code calls
  `cudaLaunchCooperativeKernelMultiDevice`, `cudaOccupancyMaxPotentialBlockSize` and CUDA
  graphs directly, so MSCCL is included here as a CUDA communication baseline rather than a
  portability target.
- **Kernel source:** ★ `src/collectives/device/` — LL/LL128/Simple primitives, the MSCCL
  interpreter, `reduce_kernel.h`, `stride_copy.cu`; host side `src/graph/` and
  `src/enqueue.cc` select and launch the algorithm.

## Provenance note

Dependency statements come from each project's own manifests (`pyproject.toml`, `setup.py`,
`requirements*`, `CMakeLists.txt`, `WORKSPACE`/Bazel, `Cargo.toml`, `.gitmodules`, and pin files
such as `pytorch/third_party/xpu.txt`). Where a kernel library is a **git submodule**
(e.g. `pytorch/third_party/composable_kernel`, `flash-attention/csrc/composable_kernel`,
`xformers/third_party/cutlass`, `megakernels/ThunderKittens`, `deep-gemm/third-party/cutlass`,
`rccl/ext-src/rocSHMEM`, `directml/Python/gpgmm`), the submodule was *declared* but not checked out
in these clones — the dependency is real, its file bodies live in the upstream project. Version
constraints are quoted as declared, not as resolved by a package manager.

## Cross-cutting observations

- **Shared kernel lineage:** CUTLASS is the common ancestor for PyTorch (`third_party/cutlass`), xFormers, FlashAttention, vLLM/SGLang (`nvidia-cutlass-dsl`) and **SYCL-TLA** (fork retargeted to SYCL).
- **Attention kernels** are the most forked layer: FlashAttention (CUDA + ROCm/CK), FlashInfer (vLLM/SGLang), xFormers, SageAttention, and `kernels-community` wheels used by Transformers/TGI.
- **Non-CUDA coverage in dependencies:** vLLM ships explicit `rocm.txt`, `tpu.txt`, `xpu.txt`, `cpu.txt` requirement sets; JAX exposes `[tpu]` and `[cuda]` extras; llama.cpp exposes one `GGML_*` CMake option per backend; FlashAttention switches to CK/Triton for ROCm; RCCL is a first-class ROCm fork of NCCL.
- **25 folders for 24 requested items**: "DeepSeek Kernels" resolves to `deep-gemm`
  (`deepseek-ai/DeepGEMM`) and "DeepEP" to `deep-ep` (`deepseek-ai/DeepEP`) — two distinct
  upstream projects, both cloned and both resolved above. See `git-repos/README.md`.
- **Collective lineage** is the clearest non-CUDA dependency pair: `nccl` (CUDA,
  `find_package(CUDAToolkit REQUIRED)`) and `rccl` (ROCm, `find_package(amd_smi/rocm_smi)`,
  `ENABLE_ROCSHMEM`), with `deep-ep` depending on NCCL/NVSHMEM and the AMD equivalents supplied by
  MoRI/MoRI-IO inside `vllm`/`pytorch`.
- **No project in this set depends on ONNX Runtime**; it is not part of the requested repository
  list, so it is not cloned or resolved here.
