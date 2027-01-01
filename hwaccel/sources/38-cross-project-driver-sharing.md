# Cross-Project Driver Sharing [#](#cross-project-driver-sharing)
<div class="tablewrap">
| Kernel Backend | Projects Sharing This Driver | Shared /dev Node Pattern |
|---|---|---|
| /dev/nvidia* | pytorch, vllm, cutlass, deep-ep, nccl, msccl, cuda-tile, megakernels, triton, tensorflow (API ref) | CUDA driver shared across all CUDA-using projects |
| /dev/dri/card* | llama-cpp, sglang, tvm, xformers, flash-attention, directml | DRM/KMS framebuffer, used by GPU-accelerated stacks |
| /dev/rocm* | pytorch, rccl, sglang, tvm, deepspeed, diffusers, triton | ROCm HIP driver, amdgpu backend |
| /dev/vulkan* | tensorflow, llama-cpp, tvm | Vulkan ICD driver, used for GPU and CPU validation |
| /dev/xpu* | deepspeed, diffusers, pytorch (via ipex), jax | Intel XPU driver, typically /dev/xpu0 |
| /dev/neuron* | tgi, transformers, diffusers | AWS Neuron driver, specific to Trainium/Inferentia |
| /dev/musa* | sglang, llama-cpp | Moore Threads MUSA driver |
| /dev/hpu* | tgi | Habana Gaudi driver |
| /dev/openvino* | transformers | Intel OpenVINO plugin driver |
</div>
