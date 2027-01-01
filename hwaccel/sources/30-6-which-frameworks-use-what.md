# 6. Which frameworks use what [#](#6-which-frameworks-use-what)
<div class="tablewrap">
| Framework | Distributed entry point | Collectives used | Provider(s) | Notes |
|---|---|---|---|---|
| PyTorch | torch.distributed / c10d process groups; FSDP, DTensor | All-reduce, all-gather, reduce-scatter, all-to-all, broadcast, send/recv | NCCL (CUDA), RCCL (ROCm), Gloo (CPU), MPI, UCC | Vendors third_party/nccl and nccl_ep; symmetric-memory paths in c10d/symm_mem |
| DeepSpeed | torch.distributed plus deepspeed/csrc/comm/ | All-reduce, reduce-scatter, all-gather, send/recv, MoE all-to-all | NCCL, RCCL, oneCCL, HCCL, MPI | ZeRO stages change the mix; overlaps communication with backward |
| Transformers | accelerate / torch.distributed, FSDP, DeepSpeed | Whatever the chosen backend uses | NCCL, RCCL, Gloo, vendor | No collective kernels of its own |
| Diffusers | accelerate for multi-GPU | All-reduce/all-gather via torch.distributed | NCCL, RCCL, Gloo | Inference-oriented; usually DP only |
| vLLM | torch.distributed, Ray, custom kernels | All-reduce, all-gather/reduce-scatter, all-to-all for EP | NCCL/RCCL, DeepEP, custom all-reduce, XLA on TPU | Custom kernels target small decode messages; MoRI EP on ROCm |
| SGLang | torch.distributed, sgl-deep-ep, nvshmem4py | All-reduce, all-gather, reduce-scatter, EP all-to-all | NCCL/RCCL, DeepEP, NVSHMEM, shm kernels | sgl-deep-ep and sgl-deep-gemm are pinned packages |
| TGI | torch.distributed and backend-specific collectives | All-reduce, all-gather, EP all-to-all | NCCL (CUDA), RCCL (ROCm), XCCL (XPU), Habana CCL, HCCL (Ascend), Neuron | XCCL finding 6a2fa835 replaces NCCL on XPU |
| TensorFlow | XLA CollectiveOps, tf.distribute | All-reduce, all-gather, reduce-scatter, all-to-all | NCCL, oneCCL, RCCL, TPU runtime | XLA:GPU emits Triton all-reduce (a8856ffe) and AllGather (ff4121e6) |
| JAX | jax.shard_map / pjit, XLA | All-reduce, all-gather, reduce-scatter, all-to-all | NCCL (GPU plugin), TPU ICI, Gloo/MPI (CPU) | Collectives are compiler-inserted, not user calls |
| llama.cpp | Optional GGML_CUDA_NCCL / GGML_HIP_RCCL; RPC for tensor splitting | All-reduce where enabled | NCCL, RCCL | Most multi-GPU use is layer splitting, not collectives |
| CUTLASS | examples/distributed/ | Device-initiated all-reduce over TMA/NVLink | Hand-written NVLink/TMA path | Not a general collective library; shows the primitive |
</div>
