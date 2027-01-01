# Backend index [#](#backend-index)
<div class="tablewrap">
| Backend | Projects carrying kernels | Kernel location (verified) |
|---|---|---|
| CUDA (NVIDIA) | pytorch, tensorflow, vllm, sglang, xformers, flash-attention, sageattention, cutlass, deep-ep, deep-gemm, nccl, msccl, thunderkittens, megakernels, cuda-tile, llama-cpp | pytorch/aten/src/ATen/native/cuda/ (222 .cu), llama-cpp/ggml/src/ggml-cuda/ (309 .cu/.cuh), vllm/csrc/, cutlass/examples/ |
| ROCm / HIP (AMD) | pytorch, vllm, sglang, xformers, flash-attention, tensorflow, llama-cpp, rccl, triton, directml | pytorch/aten/src/ATen/native/hip/, vllm/csrc/rocm/, triton/third_party/amd/, rccl/src/device/, tensorflow/third_party/xla/xla/stream_executor/rocm/ |
| SYCL / oneAPI (Intel) | sycl-tla, sycl-compiler, llama-cpp, pytorch (XPU), vllm (XPU), sglang, tensorflow | sycl-tla/examples/, llama-cpp/ggml/src/ggml-sycl/ (179), sycl-compiler/sycl/, pytorch/aten/src/ATen/native/xpu/ |
| Vulkan | llama-cpp, pytorch, tensorflow (API level) | llama-cpp/ggml/src/ggml-vulkan/vulkan-shaders/ (206), pytorch/aten/src/ATen/native/vulkan/glsl/ (120) |
| OpenCL | llama-cpp, tensorflow (TFLite) | llama-cpp/ggml/src/ggml-opencl/kernels/ (295 .cl), tensorflow/tensorflow/lite/delegates/gpu/cl/kernels/ |
| Metal / MPS (Apple) | pytorch, llama-cpp, tensorflow | pytorch/aten/src/ATen/native/mps/operations/ (77 .mm), llama-cpp/ggml/src/ggml-metal/kernels/ (39 .metal), tensorflow/tensorflow/lite/delegates/gpu/metal/ |
| DirectML / DirectX 12 | directml | directml/Libraries/DirectMLX.h, directml/DxDispatch/, directml/Python/, directml/Samples/ |
| Triton (portable GPU DSL) | triton, pytorch, xformers, vllm, sglang, jax, tensorflow | triton/python/triton_kernels/triton_kernels/, xformers/xformers/ops/_triton/, vllm/vllm/kernels/triton/ |
| CPU / SIMD (AVX, AMX, NEON/SME, RVV, VSX, VXE) | pytorch, llama-cpp, vllm, sglang, tensorflow, deepspeed | pytorch/aten/src/ATen/native/cpu/ (64), llama-cpp/ggml/src/ggml-cpu/ (incl. amx/), vllm/csrc/cpu/ |
| TPU / XLA (Google) | jax, vllm, transformers | jax/jax/experimental/pallas/ops/tpu/, vllm/vllm/platforms/tpu.py |
| NPU / CANN (Huawei) | llama-cpp, sglang, deepspeed | llama-cpp/ggml/src/ggml-cann/, deepspeed/op_builder/npu/, deepspeed/csrc/ |
| HPU / Gaudi (Habana) | deepspeed, tgi | deepspeed/op_builder/hpu/, tgi/server/ Gaudi backend |
| Neuron / Trainium (AWS) | transformers, diffusers, vllm, tgi | vllm/vllm/platforms/, transformers neuron compile path |
| MUSA (Moore Threads) | llama-cpp, sglang | llama-cpp/ggml/src/ggml-musa/mudnn.cu |
| WebGPU | llama-cpp | llama-cpp/ggml/src/ggml-webgpu/ (53 .wgsl + .tmpl) |
| Hexagon / Ethos-U / zDNN | llama-cpp | llama-cpp/ggml/src/ggml-hexagon/htp/, ggml-et/et-kernels/src/, ggml-zdnn/ |
| Collectives | nccl, rccl, msccl, deep-ep, deepspeed | nccl/src/device/, rccl/src/device/, msccl/src/collectives/device/, deep-ep/csrc/, deepspeed/csrc/comm/ |
</div>
<hr>
