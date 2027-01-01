# 5. Who provides collectives [#](#5-who-provides-collectives)
For the traced end-to-end NCCL/RCCL call path — framework (c10d) → enqueue/planner → proxy threads → NIC doorbell → fabric switch → remote NIC/GPU → completion — see the Dispatch path tab, §9 ([`docs/dispatch.html`](docs/dispatch.html)) and its Figure 0.1 swimlane (All-reduce × NCCL/RCCL toggles). This section remains the provider/cost survey; the dispatch tab is canonical for the path.

<div class="tablewrap">
| Provider | Owner / origin | Backends | What it provides | Used by in this survey |
|---|---|---|---|---|
| NCCL | NVIDIA | CUDA, NVLink, IB/RoCE | Ring/tree/CollNet/NVLS algorithms; LL, LL128, Simple protocols; all-reduce, all-gather, reduce-scatter, broadcast, send/recv, all-to-all; symmetric memory; CUDA-graph capture | PyTorch, DeepSpeed, vLLM, SGLang, TGI, JAX (GPU), TensorFlow, llama.cpp (optional) |
| RCCL | AMD | ROCm/HIP, XGMI, IB/RoCE | NCCL-compatible API and shared device primitives; AMD AINIC, DMABUF, rocSHMEM GDA all-to-all, MSCCL++ integration, Navi4 LL tuning | PyTorch ROCm, vLLM ROCm, SGLang ROCm, llama.cpp ROCm (GGML_HIP_RCCL) |
| MSCCL / MSCCL++ | Microsoft | CUDA (MSCCL), ROCm via RCCL (MSCCL++) | XML/MSCCLang custom algorithms executed on NCCL primitives; MSCCL++ adds a lower-level, language-agnostic primitive layer | MSCCL runtime, RCCL ext-src/mscclpp |
| oneCCL | Intel | Intel CPU, GPU/XPU | CPU/GPU collectives; integrated into XLA's oneAPI backend | TensorFlow/XLA oneAPI |
| XCCL | Intel (oneCCL-based) | Intel XPU | Collective backend replacing NCCL on Intel GPUs | TGI XPU |
| HCCL | Huawei | Ascend NPU via CANN | Ascend collective communication | PyTorch Ascend (torch_npu), TGI/vLLM/SGLang NPU paths |
| Habana CCL | Intel/Habana | Gaudi HPU | Gaudi collective communication | TGI Gaudi, Habana PyTorch bridge |
| Gloo | Meta | CPU (TCP/IB), some GPU staging | CPU all-reduce, all-gather, broadcast, barrier; the PyTorch CPU fallback | PyTorch c10d, DeepSpeed CPU, JAX CPU |
| MPI | Open MPI, MPICH, Intel MPI, MVAPICH | CPU, GPU-aware transports | Full MPI collective set; MPI_Allreduce, MPI_Alltoallv, etc. | DeepSpeed, PyTorch ProcessGroupMPI, HPC stacks |
| UCC | OpenUCX community | CPU and accelerators | Vendor-neutral collective API with NCCL/ROCm/InfiniBand transports | PyTorch ProcessGroupUCC deployments |
| NVSHMEM | NVIDIA | CUDA, NVLink, IB | One-sided PGAS and symmetric memory; GPU-initiated put/get and barriers | DeepEP, SGLang (nvshmem4py-cu13), custom EP kernels |
| rocSHMEM | AMD | ROCm, XGMI, IB | AMD one-sided/symmetric memory; GPUDirect-Async | RCCL all-to-all GDA, ROCm EP experiments |
| DeepEP | DeepSeek | CUDA + NVLink + RDMA | MoE dispatch/combine, high-throughput and low-latency kernels, IBGDA, CUDA graphs | vLLM, SGLang (sgl-deep-ep), DeepSeek serving |
| DeepSpeed comm | Microsoft | CUDA, ROCm, XPU, NPU, CPU | Communication ops and overlap on top of torch.distributed/NCCL/MPI | DeepSpeed ZeRO, MoE, inference |
| vLLM custom collectives | vLLM project | CUDA, ROCm | Custom all-reduce, all-gather/reduce-scatter, quickreduce for small decode messages | vLLM TP/PP |
| SGLang shm | SGLang project | CPU, GPU staging | Shared-memory all-gather/reduce-scatter for CPU and small messages | SGLang data parallel |
| PyTorch c10d | Meta/PyTorch | CUDA, ROCm, CPU, XPU, others | Process groups over NCCL/RCCL/Gloo/MPI/UCC; symmetric memory; FSDP/DTensor | PyTorch, DeepSpeed, Transformers, Diffusers, vLLM, SGLang |
| XLA collectives | Google/OpenXLA | GPU, TPU, CPU | CollectiveOps lowered to NCCL/oneCCL/RCCL or TPU ICI; Triton all-reduce/all-gather emitters | JAX, TensorFlow |
| Neuron collectives | AWS | Trainium/Inferentia, EFA | Neuron SDK collective primitives exposed through PyTorch/XLA | TGI Neuron, Transformers Neuron, Diffusers Neuron |
</div>
A useful distinction: **NCCL, RCCL, oneCCL, HCCL and Habana CCL are libraries you link**; **MSCCL is a modified NCCL runtime**, not a drop-in library; **DeepEP and NVSHMEM are communication runtimes for expert dispatch and one-sided memory**; **Gloo, MPI and UCC are host-first fallbacks**; **PyTorch c10d and XLA are the framework-level abstraction** above all of them.
