# IOCTL Usage Patterns [#](#ioctl-usage-patterns)
<div class="tablewrap">
| IOCTL Target | Typical Commands | Projects |
|---|---|---|
| /dev/nvidia0 | NV_DEVICE_GET_ATTRIBUTES, NV_GFX_GET_SCRATCH_SIZE | pytorch, vllm, cutlass, nccl, msccl |
| /dev/dri/card0 | DRM_IOCTL_MODE_GETRESOURCES, DRM_IOCTL_GETCAPS | llama-cpp, sglang, tvm, xformers, flash-attention |
| /dev/rocm/hsa | HSA_IOCTL_QUERY_DEVICE, HSA_IOCTL_MODULE_LOAD | pytorch, rccl, sglang, tvm, deepspeed |
| /dev/xpu | XPU_IOCTL_ALLOC, XPU_IOCTL_FREE | deepspeed, diffusers, pytorch (ixpu) |
| /dev/neuron | NEURON_IOCTL_LOAD_GRAPH, NEURON_IOCTL_SET_CONFIG | tgi, transformers, diffusers |
| /dev/musa | MUSA_IOCTL_ALLOC, MUSA_IOCTL_FREE | sglang, llama-cpp |
</div>
