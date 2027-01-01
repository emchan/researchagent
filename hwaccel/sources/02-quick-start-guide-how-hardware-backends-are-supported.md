# Quick start guide: how hardware backends are supported [#](#quick-start-guide-how-hardware-backends-are-supported)
Each row names the abstraction the surveyed projects use, the dispatch path from framework to
device, and the knobs that enable it. Flags are the ones used by the cloned trees (llama.cpp
`GGML_*`, PyTorch `USE_*`, vLLM platform selection, vendor SDKs).

<div class="tablewrap">
| Backend / vendor | Abstraction & API | How kernels are dispatched | Enable from a clean checkout |
|---|---|---|---|
| NVIDIA CUDA | CUDA Runtime/Driver API + cuBLAS, cuDNN, CUTLASS | nvcc compiles __global__ kernels; streams and CUDA graphs launch them | GGML_CUDA=ON · CUDA_VISIBLE_DEVICES · CMAKE_CUDA_ARCHITECTURES · TORCH_CUDA_ARCH_LIST |
| AMD ROCm | HIP + rocBLAS, MIOpen, Composable Kernel (CK) | hipcc builds HIP sources; hipify ports CUDA sources; HIP streams/graphs launch | GGML_HIP=ON · HIP_VISIBLE_DEVICES · PYTORCH_ROCM_ARCH · ROCM_PATH |
| Intel SYCL/oneAPI + AMX | SYCL 2020 + oneDNN/oneMKL for GPU; oneDNN + AMX tiles for CPU | DPC++ (icpx -fsycl) queues dispatch SYCL kernels; oneDNN primitives call AMX/AVX paths | source /opt/intel/oneapi/setvars.sh · GGML_SYCL=ON · ONEAPI_DEVICE_SELECTOR · ONEDNN_MAX_CPU_ISA=AVX512_CORE_AMX |
| Apple Metal/MPS | Metal Shading Language + MPS/MPSGraph | .metal kernels compiled into pipelines; MPS ops wrap vendor graph primitives | GGML_METAL=ON · PYTORCH_ENABLE_MPS_FALLBACK=1 (macOS only) |
| Microsoft DirectML | DirectML metacommands over DirectX 12 compute | IDMLDevice compiles operator graphs; DML dispatches to the installed driver | pip install torch-directml · torch_directml.device() · Windows + DX12 driver |
| Google TPU/XLA | XLA + Pallas kernels, lowered through Mosaic to the TPU runtime | Pallas kernel bodies lower to Mosaic; PJRT executes compiled executables | PJRT_DEVICE=TPU · pip install libtpu · XLA_USE_BF16=1 |
| AWS Trainium/Neuron | AWS Neuron SDK (torch-neuronx, neuronx-cc) + NxD runtime | Graphs are compiled ahead of time by neuronx-cc; NxD executes on Trainium/Inferentia | pip install torch-neuronx · NEURON_RT_VISIBLE_CORES · NEURON_COMPILE_CACHE_URL |
| Habana/Gaudi | SynapseAI + habana_frameworks.torch + vendor GEMM/attention ops | Eager or lazy graph capture; Habana runtime executes fused ops on Gaudi | HABANA_VISIBLE_DEVICES · PT_HPU_LAZY_MODE=1 · SynapseAI container |
| Huawei Ascend/CANN | CANN + ACLNN graph operators + torch_npu | ACLNN graph calls replace hand-written kernels; CANN schedules them on Ascend cores | ASCEND_HOME_PATH · source set_env.sh · GGML_CANN=ON · pip install torch_npu |
| Moore Threads MUSA | MUSA toolchain + muDNN (a cuDNN-compatible shim) | mcc builds MUSA sources; muDNN serves GEMM/conv/attention | MUSA_HOME · mcc on PATH · pip install torch_musa · MUSA_VISIBLE_DEVICES |
| Qualcomm Hexagon | Hexagon SDK + HTP NN library (ggml-hexagon/htp) | HTP graphs/kernels run on the Hexagon NPU; CPU fallback for missing ops | GGML_HEXAGON=ON · HEXAGON_SDK_ROOT · ADSP_LIBRARY_PATH |
| Arm Ethos-U/SME | Ethos-U Vela/ExecuTorch for NPU; Arm SME intrinsics for CPU | Vela compiles NPU command streams; SME tiles execute on Armv9 CPU cores | GGML_CPU_ARM_ARCH · -march=armv9-a+sme · ExecuTorch Ethos-U delegate |
| WebGPU | WGSL + the WebGPU API (Dawn/wgpu implementations) | WGSL compute shaders are compiled by the browser/dawn driver and dispatched in workgroups | GGML_WEBGPU=ON · navigator.gpu in a WebGPU-capable browser |
| CPU/SIMD | ATen/oneDNN CPU kernels + AVX-512/AMX, NEON/SVE/SME, RVV, VSX, VXE | Compiled intrinsics and vector loops; oneDNN selects the widest ISA at runtime | GGML_CPU=ON · -march=native · ONEDNN_MAX_CPU_ISA=AVX512_CORE_AMX |
| Khronos Vulkan | GLSL compute shaders compiled to SPIR-V | Vulkan compute pipelines dispatch workgroups through the vendor ICD | GGML_VULKAN=ON · VULKAN_SDK · VK_ICD_FILENAMES |
| Khronos OpenCL | OpenCL C kernels | clBuildProgram compiles kernels; command queues dispatch them through the ICD | GGML_OPENCL=ON · OCL_ICD_VENDORS · clinfo |
| Triton (portable GPU DSL) | Triton language/IR (MLIR) + tl primitives | JIT lowers Triton IR to PTX (NVIDIA) or HSACO/AMDGCN (AMD) | TRITON_CACHE_DIR · AMD: TRITON_HIP_* · Python package triton |
| Cambricon MLU | BANG C + CNNL via torch_mlu | DeepSpeed op_builder/mlu and torch_mlu dispatch to CNNL kernels | pip install torch_mlu · MLU_VISIBLE_DEVICES · BANG toolkit |
| IBM zDNN | IBM zDNN library on IBM Z | zDNN graph API executes NNPA instructions; CPU fallback for missing families | GGML_ZDNN=ON · zDNN runtime libraries on IBM Z |
</div>
