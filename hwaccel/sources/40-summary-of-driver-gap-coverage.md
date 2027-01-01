# Summary of Driver-Gap Coverage [#](#summary-of-driver-gap-coverage)
<div class="tablewrap">
| Backend | Projects with Dedicated Kernel | Projects Delegating to Runtime | Missing Kernel Families |
|---|---|---|---|
| CUDA | 12 projects (pytorch, vllm, cutlass, deep-ep, nccl, msccl, cuda-tile, megakernels, triton, flash-attention, deep-gemm, ms ccl) | 2 (directml delegates to DML.dll, ROCm backends use HIP) | — |
| ROCm / HIP | 10 projects (pytorch, rccl, sglang, triton, tvm, deepspeed, diffusers) | 4 (llama-cpp uses HIP fallback, opencl, metal, webgpu) | Vulkan, OpenCL, Metal dedicated kernels |
| Metal / MPS | 6 projects (pytorch, llama-cpp, transformers, xformers, tvm) | 3 (directml, rocm, cuda primary) | CUDA-optimized kernels not ported |
| Vulkan | 4 projects (tensorflow, llama-cpp, tvm) | 8 (most backends lack vulkan kernels) | GEMM, attention, MoE, optimizer step |
| OpenCL | 3 projects (llama-cpp, tensorflow) | 9 (most backends lack opencl kernels) | Most kernel families |
| SYCL / oneAPI | 3 projects (sycl-compiler, sycl-tla, llama-cpp) | 9 (most backends lack sycl kernels) | GEMM, attention, MoE |
| XPU / oneAPI | 3 projects (deepspeed, diffusers, pytorch via ipex) | 5 (cpu, metal, vulkan, opencl primary) | Full kernel catalog not ported |
| NPU / CANN | 3 projects (deepspeed, sglang, llm-cpp) | 5 (cpu, cuda, rocm, metal, vulkan) | ACLNN graph calls dominate |
| TPU / XLA | 3 projects (jax, vllm, transformers) | 6 (most backends use custom kernels) | XLA compiler gaps |
| Neuron | 3 projects (tgi, transformers, diffusers) | 8 (runtime-delegated) | Kernel catalog not applicable |
| MUSA | 2 projects (sglang, llama-cpp) | 7 (most backends) | Most kernel families |
| WebGPU | 1 project (llama-cpp) | 10 (most backends) | Almost no dedicated kernels |
| DirectML | 1 project (directml) | 11 (all others) | DML device graph only |
</div>
