# Overview [#](#overview)
<div class="tablewrap">
| Project | Primary Kernel Backends | Key /dev Nodes & Interfaces | Notable Driver APIs | Tools |
|---|---|---|---|---|
| pytorch | cuda, rocm, metal, xpu, cpu, amx, ipex | /dev/nvidia*, /dev/dri/card*, /dev/kfd, /dev/hsa, /dev/xpu, /dev/intel-ipc | cudaMalloc, cudaMemAdvise, cudaMemPool, hipMalloc, hipMemImportFromShareableHandle, clGetPlatformIDs, clCreateContext, usm_allocator | nvidia-smi, rocm-smi, rocminfo, gpustat, xpu-smi |
| llama-cpp | cuda, rocm, metal, vulkan, opencl, sycl, amx | /dev/nvidia*, /dev/dri/card*, /dev/vulkan*, /dev/cl*, /dev/sycl*, /dev/intel-fpga* | ggml-cuda, ggml-hip, ggml-metal, ggml-vulkan, ggml-opencl, ggml-sycl, ggml-amx | nvidia-smi, rocm-smi, rocminfo, vulkaninfo, clinfo, sycl-info |
| vllm | cuda, rocm, xpu, tpu, amx, ipex | /dev/nvidia*, /dev/dri/card*, /dev/xpu*, /dev/tpu* | cudaMalloc, cudaMemPool, hipMalloc, vllm custom kernels | nvidia-smi, rocm-smi, rocminfo, xpu-smi |
| sglang | rocm, musa, npu, xpu, cpu, cuda, amx | /dev/dri/card*, /dev/rocm*, /dev/musa*, /dev/npu* | hipMalloc, rocSHMEM, DeepEP, DeepGEMM, custom kernel dispatch | rocm-smi, rocminfo, musa-info |
| tgi | rocm, xpu, ipex, hpu, neuron, cuda | /dev/dri/card*, /dev/rocm*, /dev/xpu*, /dev/hpu*, /dev/neuron*, /dev/nvidia* | hipMalloc, CCL, Gaudi CCL, Neuron | rocm-smi, rocminfo, hpu-smi, neuron-info |
| tensorflow | vulkan, rocm, triton, oneapi, metal, opencl, cpu | /dev/vulkan*, /dev/dri/card*, /dev/rocm*, /dev/oneapi*, /dev/cl* | XLA, rocSHMEM, oneCCL, Vulkan compute, OpenCL API | vulkaninfo, rocm-smi, rocminfo, clinfo, xla-trace |
| deepspeed | xpu, ipex, npu, metal, rocm, cuda, mlu | /dev/xpu*, /dev/intel-ipc*, /dev/rocm*, /dev/hpu*, /dev/npu*, /dev/cuda* | Level Zero, hipMalloc, xpu APIs, Gaudi CCL, NCCL, MSCCL | xpu-smi, rocm-smi, rocminfo, hpu-smi, mlu-smi |
| transformers | rocm, metal, xpu, openvino, neuron, tpu, cpu, ipex | /dev/dri/card*, /dev/rocm*, /dev/xpu*, /dev/openvino*, /dev/neuron*, /dev/tpu* | oneDNN, Vulkan, OpenCL, XLA | rocm-smi, rocminfo, clinfo, vulkaninfo, openvino-info |
| diffusers | rocm, neuron, tpu, xpu, cpu | /dev/dri/card*, /dev/rocm*, /dev/neuron*, /dev/xpu* | SDE, oneDNN, XLA, Vulkan | rocm-smi, rocminfo, neuron-info, vulkaninfo |
| directml | dml | /dev/dx*, /dev/d3d12*, Direct3D device | ID3D12Device, DirectML.dll, gpgmm | DirectML control panel, DXDiag |
| xformers | rocm, cuda, triton, cpu | /dev/dri/card*, /dev/nvidia*, /dev/rocm* | Triton kernels, rocSHMEM, custom dispatch | nvidia-smi, rocm-smi, rocminfo |
| flash-attention | cuda, rocm, triton | /dev/nvidia*, /dev/dri/card*, /dev/rocm* | Custom CUDA/HIP kernels, HCCL, GDR | nvidia-smi, rocm-smi |
| cutlass | cuda | /dev/nvidia*, CUDA driver | cudaMalloc, cuDNN, cuBLAS, TMA | nvidia-smi, nvidia-smi |
| deep-ep | cuda | /dev/nvidia*, NCCL primitives | NCCL backend, GPU direct, NVLink | nvidia-smi |
| deep-gemm | cuda | /dev/nvidia*, CUDA Toolkit | GEMM kernels, FP8/FP4 | nvidia-smi |
| msccl | cuda | /dev/nvidia*, NCCL base, NPKit (optional) | MSCCL interpreter, XML algorithms | nvidia-smi |
| nccl | cuda | /dev/nvidia*, NCCL | Collective primitives, GDR | nvidia-smi |
| rccl | rocm | /dev/dri/card*, /dev/rocm* | RCCL, HCCL, rocSHMEM | rocm-smi, rocminfo |
| sycl-compiler | sycl, amx | /dev/intel-fpga*, Level Zero, ur* | SYCL compiler, USM, JM AMX | sycl-info, ltrace |
| sycl-tla | sycl | /dev/dri/card*, Level Zero, ur* | SYCL TLA kernel embedding, CuTe/Xe | sycl-info |
| triton | rocm, cuda, cpu | /dev/dri/card*, /dev/nvidia*, /dev/rocm* | Triton GPU DSL, kernel launch, JIT compilation | nvidia-smi, rocm-smi, rocminfo |
| tvm | rocm, metal, vulkan, opencl, amx, cpu, webgpu | /dev/dri/card*, /dev/rocm*, /dev/vulkan*, /dev/cl*, /dev/amx*, /dev/webgpu* | TIRx codegen, codegen backends, ROCm/Metal/Vulkan/OpenCL codegen | vulkaninfo, rocm-smi, rocminfo, clinfo, sycl-info |
| megakernels | cuda | /dev/nvidia* | MegaKernel demos, tile primitives | nvidia-smi |
| cuda-tile | cuda | /dev/nvidia* | CUDA Tile IR, CAPI/Python bindings | nvidia-smi |
</div>
