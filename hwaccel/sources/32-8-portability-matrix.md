# 8. Portability matrix [#](#8-portability-matrix)
<div class="tablewrap">
| Backend | Collective provider(s) | All-reduce | All-to-all / EP | Status in this survey |
|---|---|---|---|---|
| NVIDIA CUDA | NCCL, MSCCL, DeepEP, NVSHMEM, Gloo, MPI, UCC | Yes | Yes (DeepEP) | Complete: reference implementation for every collective |
| AMD ROCm | RCCL, rocSHMEM, MSCCL++ (in RCCL), MoRI EP | Yes | Yes (RCCL GDA, MoRI) | Complete but younger; Navi4/gfx950 tuning is active |
| Intel GPU / XPU | oneCCL, XCCL | Yes | Partial / framework-dependent | XLA oneCCL and TGI XCCL are the concrete paths |
| Intel CPU / AMX | oneCCL, Gloo, MPI, SGLang shm | Yes | CPU shm all-gather/reduce-scatter | Works, but bandwidth-limited by host memory and interconnect |
| Habana Gaudi | Habana CCL | Yes | Framework-dependent | TGI Gaudi path |
| Huawei Ascend | HCCL via CANN | Yes | Framework-dependent | torch_npu / TGI / vLLM / SGLang NPU paths |
| AWS Trainium / Inferentia | Neuron SDK collectives over EFA | Yes | Framework-dependent | TGI/Transformers/Diffusers Neuron paths |
| Google TPU | XLA collectives over ICI | Yes | Yes (XLA all-to-all) | JAX/TensorFlow/PyTorch/XLA |
| Apple Metal / MPS | None dedicated; PyTorch/DeepSpeed stage isend/irecv | CPU fallback | No | DeepSpeed MPS point-to-point work (9311fd55), no NCCL equivalent |
| Vulkan | None | No | No | Only a compile-time NCCL CI check; no collective kernels |
| OpenCL | None | No | No | TFLite CL delegate has no collectives |
| DirectML | None | No | No | DirectML has device graphs, not NCCL-style collectives |
| WebGPU | None | No | No | Listed as a coverage gap |
| MUSA (Moore Threads) | None dedicated | No | No | Delegates to muDNN; no collective kernels |
</div>
The practical conclusion is that **CUDA and ROCm have mature, actively tuned collective stacks** (NCCL/RCCL plus MSCCL and DeepEP for custom/MoE paths). Intel has a real but narrower path (oneCCL/XCCL), Huawei and AWS ship vendor collectives behind their frameworks, and the GPU-API-only backends (Metal, Vulkan, OpenCL, DirectML, WebGPU) have no collective layer at all. For those, multi-device training falls back to CPU Gloo/MPI or is simply not supported; the survey treats that as a first-class portability gap, not an implementation detail.
