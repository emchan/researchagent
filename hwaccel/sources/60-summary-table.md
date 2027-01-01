# Summary table [#](#summary-table)
<div class="tablewrap">
| Project | Principal AI dependencies (declared) | Source of embedded AI kernels/library | Backend evidence in findings.db |
|---|---|---|---|
| pytorch | CUTLASS, FlashAttention, Composable Kernel, AITER, NCCL, oneDNN, XNNPACK, cuDNN | vendored submodules + third_party/xpu.txt pin | cuda×14, rocm×11, cpu×8, xpu×6 |
| llama-cpp | torch (CPU tooling), transformers, sentencepiece; ggml is self-contained | 19 ggml-* backends, no external kernel dep | vulkan×20, opencl×15, amx×4, webgpu×3 |
| vllm | torch, FlashInfer, CUTLASS DSL, AITER, Marlin, tpu-inference, vllm-xpu-kernels | per-backend requirements/*.txt | rocm×9, cuda×8, xpu×6, amx×6 |
| sglang | torch, flashinfer, sglang-kernel / sgl-kernel, DeepEP/DeepGEMM, TileLang, NVSHMEM | AMD work via 3rdparty/amd + AITER | rocm×10, cuda×6, amx×6, musa×5 |
| tgi | transformers, tokenizers, kernels hub, bitsandbytes, flashinfer; Rust router | Gaudi/Neuron/ROCm/XPU backend crates | rocm×8, ipex×7, xpu×6, hpu×5 |
| tensorflow | XLA (vendored third_party/xla), cuDNN/cuBLAS, oneCCL, Triton codegen | TFLite Vulkan/OpenCL/Metal delegates | opencl×10, triton×7, vulkan×5, rocm×4 |
| deepspeed | torch, Triton, transformers, accelerate; per-accelerator op builders | CPU Adam + NPU/HPU/XPU builder kernels | npu×7, xpu×5, rocm×4, metal×3 |
| transformers | torch, accelerate, tokenizers, safetensors, kernels-community | flash-attn kernels resolved from the Hub | rocm×6, metal×4, xpu×4, ipex×4 |
| sycl-compiler | LLVM/MLIR, oneAPI SYCL runtime, Level Zero, IGC | compiler generates kernels + AMX/JM lowering | sycl×14, amx×11, cuda×1 |
| jax | jaxlib → XLA, libtpu, jax-cuda12/13-plugin, ml_dtypes | Pallas/Mosaic kernels live in jaxlib | rocm×6, cpu×5, cuda×5, tpu×4 |
| triton | LLVM/MLIR, nanobind, cmake, ninja | NVIDIA + AMD backends in third_party/ | rocm×17, cuda×4, cpu×1 |
| diffusers | transformers, torch, accelerate, peft, torchsde, onnx, safetensors | attention processors delegate to SDPA/flash-attn | cuda×6, xpu×4, rocm×3, neuron×3 |
| directml | microsoft.ai.directml 1.9.1 (NuGet), DirectMLX.h, gpgmm, pybind11 | metacommand kernels shipped in DirectML.dll | dml×20 |
| thunderkittens | CUDA Toolkit (C++20 header-only) | tile primitives for Hopper/Blackwell/Rubin | cuda×18, cpu×1 |
| rccl | ROCm, amd_smi/rocm_smi, rocSHMEM, mscclpp submodules | NCCL fork with GDA alltoall + MSCCL kernels | rocm×19 |
| xformers | torch >= 2.10, mslk, CUTLASS submodule | CUTLASS + triton_splitk attention kernels | rocm×7, cuda×6, triton×4, cpu×1 |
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
</div>
27 projects; full per-project resolution follows. Counts are findings per backend from [`findings.db`](findings.db).

<hr>
