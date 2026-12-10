# Collectives in AI Systems — Analysis

Collectives are the data-movement primitives that let many devices behave like one model. This
document is the communication companion to `docs/kernels.md`: it explains the common collectives,
where training and inference use them, how mixture-of-experts (MoE) changes the pattern, what
DeepSeek and DeepEP contribute, which frameworks consume which provider, and how the picture
changes on non-CUDA hardware. Evidence is drawn from the 26 repositories in this survey, with
commit hashes from `findings.db`.

**AI-generated — may have errors.** Verify topology, version and performance claims against the
cited source trees and primary vendor documentation before relying on them.

## 1. The common collectives

| Collective | Semantics | Typical message | Ring cost per rank | Typical use |
|---|---|---|---|---|
| All-reduce | Combine one buffer on every rank (sum, max, …); every rank gets the result | 1 MB–1 GB per step | `2(N-1)/N · S` bytes, `~2(N-1)α` latency | Data-parallel gradient sync, tensor-parallel row-linear output |
| All-gather | Every rank contributes a shard; every rank receives all shards | 1 MB–100 MB | `(N-1)/N · S` bytes, `~(N-1)α` | FSDP/ZeRO parameter gather, tensor-parallel input gather, expert token gather |
| Reduce-scatter | Reduce across ranks, then scatter one reduced chunk to each rank | 1 MB–1 GB | `(N-1)/N · S` bytes, `~(N-1)α` | ZeRO/FSDP gradient sharding, tensor-parallel input gradient |
| All-to-all | Every rank sends a distinct chunk to every other rank | 1 MB–1 GB, often uneven | `(N-1)/N · S` bytes, `~(N-1)α` direct | MoE token dispatch/combine, expert parallelism, some tensor-parallel layouts |
| All-to-all-v | All-to-all with per-destination counts | uneven, token-dependent | same order plus metadata | MoE with hot experts and variable tokens per expert |
| Broadcast | One rank sends the same buffer to all | KB–GB | `S` bytes, `~log N` or `N-1` steps | Weight/metadata initialization, config propagation |
| Send / recv | Point-to-point transfer between two ranks | activations, KV blocks | `S` bytes, one hop | Pipeline-parallel stage handoff, disaggregated prefill/decode KV transfer |
| Barrier | Wait until all ranks arrive | tiny | `~log N` latency | Phase boundaries, debugging, graph capture setup |

Two cost regimes matter. **Latency-bound** messages (decode-time tensor parallelism, small
gradients) are dominated by the `α` term and by the number of dependent steps, so tree or
low-latency protocols win. **Bandwidth-bound** messages (large prefill batches, gradient buckets)
are dominated by `S/β`, so ring, hierarchical and NVLink/NVLS paths win. `N` is the number of
participating devices, `S` the buffer size, `α` the per-message latency and `β` the link bandwidth.

Protocol families in NVIDIA-style libraries follow the same split:

- **LL (low latency)** — small messages, few bytes in flight, minimal per-step latency.
- **LL128** — 128-byte atomic granularity, a middle ground on NVLink.
- **Simple** — bandwidth-optimized for large messages.
- **Symmetric / NVLS / multicast** — use switch or symmetric-memory reduction for very large
  all-reduce and all-to-all.
- **Tree vs ring vs CollNet** — tree lowers latency at small/medium sizes; ring maximizes
  bandwidth; CollNet/NVLS offloads reduction to the network.

## 2. Where collectives appear in training

Training is where collectives were first unavoidable. Each parallelism strategy maps to a
different collective, and real training runs use several at once.

| Parallelism | What is communicated | Collective | Frequency | Sensitivity |
|---|---|---|---|---|
| Data parallel (DP) | Gradient buckets | All-reduce | Once per optimizer step, overlapped with backward | Bandwidth; bucket size ~25 MB |
| ZeRO-1/2 | Gradients and optimizer state | Reduce-scatter, all-gather | Per step | Bandwidth; overlaps with backward |
| ZeRO-3 / FSDP | Parameter shards before/after each layer | All-gather (forward), all-gather + reduce-scatter (backward) | Per layer | Latency and bandwidth; prefetch matters |
| Tensor parallel (TP) | Activations at column/row linear boundaries | All-gather (column input), all-reduce (row output) | Twice per transformer layer | Latency; usually kept inside NVLink |
| Pipeline parallel (PP) | Activations and activation gradients between stages | Send / recv | Per microbatch | Latency; schedule (1F1B, interleaved) hides it |
| Sequence / context parallel | KV or sequence shards | All-gather, reduce-scatter, ring send/recv | Per attention layer | Bandwidth and load balance |
| Expert parallel (EP) | Token hidden states routed to expert owners | All-to-all-v dispatch and combine | Twice per MoE layer in forward, more in backward | Bandwidth, imbalance, tail latency |

The key training pattern is **overlap**. DP all-reduce is issued as soon as a gradient bucket is
ready, so communication hides under the remaining backward pass. FSDP prefetches the next layer's
parameters while the current layer computes. TP and EP are harder to hide because they sit on the
critical path of every layer. This is why large-model training stacks spend so much effort on
communication kernels, CUDA-graph capture and topology-aware placement.

## 3. Where collectives appear in inference

Inference uses fewer collectives than training but is more latency-sensitive.

- **Tensor-parallel decode** — one all-reduce (or reduce-scatter + all-gather) per transformer
  layer, on a batch that may be only a few tokens. The message is small, so latency and launch
  overhead dominate. vLLM ships custom all-reduce and all-gather/reduce-scatter kernels for this
  reason; SGLang does the same and routes CPU collectives to shared-memory kernels.
- **Expert-parallel MoE decode** — an all-to-all dispatch and combine per MoE layer. Decode has
  few tokens but many layers, so the low-latency EP path matters more than peak bandwidth.
- **Prefill** — larger batches make the same collectives bandwidth-bound; high-throughput EP
  paths and hierarchical all-to-all are appropriate.
- **Disaggregated prefill/decode** — KV cache moves between pools with point-to-point transfers
  (often RDMA), not with a collective.
- **CUDA graphs** — collectives must be capturable to remove per-layer launch cost. NCCL added
  copy-engine batch copies in graph capture; DeepEP added CUDA-graph support for both intranode
  and internode dispatch.
- **Multi-node decode** — DP attention plus EP is common; attention heads are replicated or
  sharded while experts are distributed, so the collective mix is all-gather/reduce-scatter for
  attention state and all-to-all for experts.

## 4. MoE, DeepSeek and DeepEP

### 4.1 How an MoE layer communicates

A mixture-of-experts layer replaces one dense feed-forward network with a router plus many
experts. For each token the router selects the top-k experts (plus shared experts in DeepSeek
models), and only those experts run. With expert parallelism, different ranks own different
experts, so the layer needs a data-dependent permutation:

1. **Route** — compute gate logits, top-k indices and weights on every rank.
2. **Dispatch (all-to-all-v)** — send each token's hidden state to the rank that owns its selected
   expert. Counts differ per destination, and a token selected by k experts is duplicated k times.
3. **Grouped GEMM** — each rank runs its local experts on the tokens it received.
4. **Combine (all-to-all-v)** — send results back to the originating ranks, weighted by the gate
   scores.
5. **Reduce** — sum the k expert outputs for each token.

The all-to-all is therefore not a fixed-size buffer exchange. It needs a metadata exchange
(counts/offsets), variable-size transfers, and a plan for hot experts. This is why MoE stacks use
dedicated dispatch/combine kernels rather than a generic `all_to_all`.

### 4.2 DeepSeek's model and systems stack

DeepSeek's open models made MoE a mainstream serving target:

- **DeepSeek-V2** used 160 routed experts with top-6 routing plus 2 shared experts, 236B total
  parameters and 21B active per token, with Multi-head Latent Attention (MLA).
- **DeepSeek-V3 / R1** scaled to 256 routed experts with top-8 routing plus 1 shared expert,
  671B total parameters and 37B active per token, still with MLA. The exact expert count and
  active-parameter figure vary by checkpoint; the communication pattern does not.
- **DualPipe** overlaps forward and backward computation with communication across pipeline
  stages, reducing pipeline bubbles.
- **EPLB** (expert-parallel load balancer) rebalances hot experts across ranks so the all-to-all
  does not develop a tail.
- **DeepGEMM** provides the grouped/MoE GEMMs, including a fused "Mega MoE" megakernel in the
  2026 releases. Its TMA multicast and grouped-GEMM paths reduce operand traffic for expert
  batches.
- **3FS / Fire-Flyer** supplies the storage path; **FlashMLA** supplies the attention kernel.

DeepSeek open-sourced **DeepEP** as the communication layer for MoE training and inference.
DeepEP is not a general collective library; it is a dispatch/combine runtime with two operating
points:

- **High-throughput (prefill/training)** — uses NVLink peer-to-peer inside a node and RDMA
  (InfiniBand/RoCE) across nodes, with many channels and large in-flight windows.
- **Low-latency (decode)** — uses a small number of SMs, one queue pair per peer and tight
  buffering so a decode step's dispatch/combine does not dominate latency.
- **Transport** — NVSHMEM for symmetric memory and GPU-initiated communication; IBGDA for
  GPU-initiated RDMA; optional CPU-assisted IBGDA when GPU-initiated doorbells are unavailable.
- **Topology** — intranode NVLink kernels plus internode RDMA kernels; non-bonded dual-port NIC
  support lets both ports of a dual-port adapter be used without link aggregation.
- **Scale** — EP48 and EP96 configurations for large expert counts.
- **Robustness** — CUDA-graph capture, elasticity (ranks can join/leave without a full restart),
  NVSHMEM 3.5 runtime fixes, cuMem cross-process shared memory, and memory-ordering fixes when
  scale-up spans NVLink and RDMA.
- **Dependencies** — PyTorch, CUDA Toolkit, NCCL and NVSHMEM. It has no ROCm or SYCL backend in
  this survey; the AMD counterpart is MoRI/MoRI-IO, which PyTorch and vLLM integrate.

### 4.3 Why MoE collectives are harder than all-reduce

- **Data-dependent volume.** The all-to-all size depends on routing, so buffers and graphs must be
  sized for the worst case or use dynamic shapes.
- **Imbalance.** A few hot experts can make one rank the straggler. EPLB and capacity factors
  exist to bound this.
- **Duplication.** Top-k routing sends the same token to k experts, multiplying traffic.
- **Two directions.** Dispatch and combine are both all-to-all-v; the combine also needs a
  weighted reduction.
- **Layer frequency.** An MoE layer does this every layer, so per-layer latency and launch
  overhead add up, especially at decode.
- **Topology mismatch.** Experts are placed to balance load, but the network is hierarchical
  (NVLink domains, rails, leaf/spine). A good EP planner respects both.

## 5. Who provides collectives

For the traced end-to-end NCCL/RCCL call path — framework (c10d) → enqueue/planner → proxy threads → NIC doorbell → fabric switch → remote NIC/GPU → completion — see the Dispatch path tab, §9 (`docs/dispatch.md`) and its Figure 0.1 swimlane (All-reduce × NCCL/RCCL toggles). This section remains the provider/cost survey; the dispatch tab is canonical for the path.

| Provider | Owner / origin | Backends | What it provides | Used by in this survey |
|---|---|---|---|---|
| NCCL | NVIDIA | CUDA, NVLink, IB/RoCE | Ring/tree/CollNet/NVLS algorithms; LL, LL128, Simple protocols; all-reduce, all-gather, reduce-scatter, broadcast, send/recv, all-to-all; symmetric memory; CUDA-graph capture | PyTorch, DeepSpeed, vLLM, SGLang, TGI, JAX (GPU), TensorFlow, llama.cpp (optional) |
| [RCCL](https://rocm.docs.amd.com/projects/rccl/en/latest/what-is-rccl.html) | AMD | ROCm/HIP, XGMI, IB/RoCE | NCCL-compatible API and shared device primitives; AMD AINIC, DMABUF, rocSHMEM GDA all-to-all, MSCCL++ integration, Navi4 LL tuning | PyTorch ROCm, vLLM ROCm, SGLang ROCm, llama.cpp ROCm (`GGML_HIP_RCCL`) |
| MSCCL / MSCCL++ | Microsoft | CUDA (MSCCL), ROCm via RCCL (MSCCL++) | XML/MSCCLang custom algorithms executed on NCCL primitives; MSCCL++ adds a lower-level, language-agnostic primitive layer | MSCCL runtime, RCCL `ext-src/mscclpp` |
| oneCCL | Intel | Intel CPU, GPU/XPU | CPU/GPU collectives; integrated into XLA's oneAPI backend | TensorFlow/XLA oneAPI |
| XCCL | Intel (oneCCL-based) | Intel XPU | Collective backend replacing NCCL on Intel GPUs | TGI XPU |
| HCCL | Huawei | Ascend NPU via CANN | Ascend collective communication | PyTorch Ascend (`torch_npu`), TGI/vLLM/SGLang NPU paths |
| Habana CCL | Intel/Habana | Gaudi HPU | Gaudi collective communication | TGI Gaudi, Habana PyTorch bridge |
| Gloo | Meta | CPU (TCP/IB), some GPU staging | CPU all-reduce, all-gather, broadcast, barrier; the PyTorch CPU fallback | PyTorch c10d, DeepSpeed CPU, JAX CPU |
| MPI | Open MPI, MPICH, Intel MPI, MVAPICH | CPU, GPU-aware transports | Full MPI collective set; `MPI_Allreduce`, `MPI_Alltoallv`, etc. | DeepSpeed, PyTorch `ProcessGroupMPI`, HPC stacks |
| UCC | OpenUCX community | CPU and accelerators | Vendor-neutral collective API with NCCL/ROCm/InfiniBand transports | PyTorch `ProcessGroupUCC` deployments |
| NVSHMEM | NVIDIA | CUDA, NVLink, IB | One-sided PGAS and symmetric memory; GPU-initiated put/get and barriers | DeepEP, SGLang (`nvshmem4py-cu13`), custom EP kernels |
| rocSHMEM | AMD | ROCm, XGMI, IB | AMD one-sided/symmetric memory; GPUDirect-Async | RCCL all-to-all GDA, ROCm EP experiments |
| DeepEP | DeepSeek | CUDA + NVLink + RDMA | MoE dispatch/combine, high-throughput and low-latency kernels, IBGDA, CUDA graphs | vLLM, SGLang (`sgl-deep-ep`), DeepSeek serving |
| DeepSpeed comm | Microsoft | CUDA, ROCm, XPU, NPU, CPU | Communication ops and overlap on top of torch.distributed/NCCL/MPI | DeepSpeed ZeRO, MoE, inference |
| vLLM custom collectives | vLLM project | CUDA, ROCm | Custom all-reduce, all-gather/reduce-scatter, quickreduce for small decode messages | vLLM TP/PP |
| SGLang shm | SGLang project | CPU, GPU staging | Shared-memory all-gather/reduce-scatter for CPU and small messages | SGLang data parallel |
| PyTorch c10d | Meta/PyTorch | CUDA, ROCm, CPU, XPU, others | Process groups over NCCL/RCCL/Gloo/MPI/UCC; symmetric memory; FSDP/DTensor | PyTorch, DeepSpeed, Transformers, Diffusers, vLLM, SGLang |
| XLA collectives | Google/OpenXLA | GPU, TPU, CPU | `CollectiveOps` lowered to NCCL/oneCCL/RCCL or TPU ICI; Triton all-reduce/all-gather emitters | JAX, TensorFlow |
| Neuron collectives | AWS | Trainium/Inferentia, EFA | Neuron SDK collective primitives exposed through PyTorch/XLA | TGI Neuron, Transformers Neuron, Diffusers Neuron |

A useful distinction: **NCCL, RCCL, oneCCL, HCCL and Habana CCL are libraries you link**;
**MSCCL is a modified NCCL runtime**, not a drop-in library; **DeepEP and NVSHMEM are
communication runtimes for expert dispatch and one-sided memory**; **Gloo, MPI and UCC are
host-first fallbacks**; **PyTorch c10d and XLA are the framework-level abstraction** above all of
them.

## 6. Which frameworks use what

| Framework | Distributed entry point | Collectives used | Provider(s) | Notes |
|---|---|---|---|---|
| PyTorch | `torch.distributed` / c10d process groups; FSDP, DTensor | All-reduce, all-gather, reduce-scatter, all-to-all, broadcast, send/recv | NCCL (CUDA), RCCL (ROCm), Gloo (CPU), MPI, UCC | Vendors `third_party/nccl` and `nccl_ep`; symmetric-memory paths in `c10d/symm_mem` |
| DeepSpeed | `torch.distributed` plus `deepspeed/csrc/comm/` | All-reduce, reduce-scatter, all-gather, send/recv, MoE all-to-all | NCCL, RCCL, oneCCL, HCCL, MPI | ZeRO stages change the mix; overlaps communication with backward |
| Transformers | `accelerate` / `torch.distributed`, FSDP, DeepSpeed | Whatever the chosen backend uses | NCCL, RCCL, Gloo, vendor | No collective kernels of its own |
| Diffusers | `accelerate` for multi-GPU | All-reduce/all-gather via torch.distributed | NCCL, RCCL, Gloo | Inference-oriented; usually DP only |
| vLLM | `torch.distributed`, Ray, custom kernels | All-reduce, all-gather/reduce-scatter, all-to-all for EP | NCCL/RCCL, DeepEP, custom all-reduce, XLA on TPU | Custom kernels target small decode messages; MoRI EP on ROCm |
| SGLang | `torch.distributed`, `sgl-deep-ep`, `nvshmem4py` | All-reduce, all-gather, reduce-scatter, EP all-to-all | NCCL/RCCL, DeepEP, NVSHMEM, shm kernels | `sgl-deep-ep` and `sgl-deep-gemm` are pinned packages |
| TGI | `torch.distributed` and backend-specific collectives | All-reduce, all-gather, EP all-to-all | NCCL (CUDA), RCCL (ROCm), XCCL (XPU), Habana CCL, HCCL (Ascend), Neuron | XCCL finding `6a2fa835` replaces NCCL on XPU |
| TensorFlow | XLA `CollectiveOps`, `tf.distribute` | All-reduce, all-gather, reduce-scatter, all-to-all | NCCL, oneCCL, RCCL, TPU runtime | XLA:GPU emits Triton all-reduce (`a8856ffe`) and AllGather (`ff4121e6`) |
| JAX | `jax.shard_map` / `pjit`, XLA | All-reduce, all-gather, reduce-scatter, all-to-all | NCCL (GPU plugin), TPU ICI, Gloo/MPI (CPU) | Collectives are compiler-inserted, not user calls |
| llama.cpp | Optional `GGML_CUDA_NCCL` / `GGML_HIP_RCCL`; RPC for tensor splitting | All-reduce where enabled | NCCL, RCCL | Most multi-GPU use is layer splitting, not collectives |
| CUTLASS | `examples/distributed/` | Device-initiated all-reduce over TMA/NVLink | Hand-written NVLink/TMA path | Not a general collective library; shows the primitive |

## 7. What this survey found

The survey contains 12 MSCCL, 18 NCCL, 19 RCCL and 18 DeepEP findings, plus collective-related
work in PyTorch, vLLM, SGLang, TGI, TensorFlow and DeepGEMM.

**NCCL (CUDA).** The runtime is actively tuned for newer fabrics and graphs: copy-engine batch
copies inside graph capture (`2e1c966c`), an opt-in symmetric AllToAll LL kernel using NVLink
symmetric windows (`6c51b6cb`), B200 registered-buffer CTA tuning (`762d1616`), LL128 performance
(`22ee0247`, `06d94f7b`), GDR host-allocation policy (`7575e23f`) and PXN proxy host-registration
avoidance (`0768b9ee`). These are the low-level levers that determine whether large all-reduce and
all-to-all hit link peak.

**RCCL (ROCm).** RCCL keeps NCCL's `prims_ll/ll128/simple` structure and adds AMD-specific
transport and kernels: rocSHMEM GPUDirect-Async all-to-all (`27648b09`), AMD AINIC in the internal
network plugin (`9f4651f2`), DMABUF handling (`9a443f3`, `3d4813d`), Navi4 LL enablement
(`9545ae04`), gfx950 channel limiting (`f756aa9a`) and a bfloat16 reduce fix for ROCm 6.0
(`fa366ac0`). The `ext-src/mscclpp` submodule shows MSCCL++ is the custom-algorithm path on AMD.

**MSCCL (CUDA).** The original MSCCL is an algorithm laboratory on top of NCCL: LL/LL128 custom
collectives (`e74fa518`), a 2-D hierarchical AllToAll that transposes GPU/node layout in two
passes (`10d847e3`), reduce-scatter support (`15546a67`), runtime algorithm selection from an
`SCCL_CONFIG` file (`0e490fc2`), NPKit tracing (`0696e990`), rebase onto NCCL 2.12.12
(`58b5006d`), scratch-pad preallocation (`84856d91`), half-precision clipping (`baa3a6eb`,
`b8d148f2`), AllGather LL fix (`7f595cef`) and a work-index race fix (`29f628f3`). It has no
non-CUDA backend; it is included as the CUDA communication baseline.

**DeepEP (CUDA).** The MoE transport is hardened for production: CUDA graphs for intranode and
internode dispatch (`a8299ca7`, `92fe2dea`), IBGDA queue-pair and head-update fixes
(`e6012370`, `d9814095`), non-bonded dual-port support (`898269fa`, `3571a927`), CPU-assisted
IBGDA (`aa3187ef`), NVSHMEM 3.5 fixes (`29d31c09`), cuMem cross-process memory (`9249c257`),
elasticity (`c475ec6d`), EP48/96 (`c939644c`) and a system-scope release before the GIN barrier
when scale-up spans NVLink and RDMA (`11d1cab6`). These map directly to the failure modes that
make MoE training and serving flaky.

**Framework-level work.** PyTorch added a MoRI EP v2 backend for ROCm (`fd770cc55b3`) and
symmetric-memory/allocator work that affects collectives. SGLang routes CPU all-gather and
reduce-scatter to shared-memory kernels (`435ee288`) and added CUDA-graph prefill for FlashInfer
MoE and MegaMoE (`0f3159a6`). TGI added XCCL for XPU (`6a2fa835`). TensorFlow/XLA moved the
one-shot Triton all-reduce to push writes (`a8856ffe`), emits two-shot Triton AllGather into
symmetric peer buffers (`ff4121e6`), and upgraded oneCCL for oneAPI (`491cd4a1`). DeepGEMM fixed
Mega MoE task-slot ordering (`78b69000`) and TMA multicast (`b4ecf9c3`), both of which affect
expert-batch traffic.

## 8. Portability matrix

| Backend | Collective provider(s) | All-reduce | All-to-all / EP | Status in this survey |
|---|---|---|---|---|
| NVIDIA CUDA | NCCL, MSCCL, DeepEP, NVSHMEM, Gloo, MPI, UCC | Yes | Yes (DeepEP) | Complete: reference implementation for every collective |
| AMD ROCm | RCCL, rocSHMEM, MSCCL++ (in RCCL), MoRI EP | Yes | Yes (RCCL GDA, MoRI) | Complete but younger; Navi4/gfx950 tuning is active |
| Intel GPU / XPU | oneCCL, XCCL | Yes | Partial / framework-dependent | XLA oneCCL and TGI XCCL are the concrete paths |
| Intel CPU / AMX | oneCCL, Gloo, MPI, SGLang shm | Yes | CPU shm all-gather/reduce-scatter | Works, but bandwidth-limited by host memory and interconnect |
| Habana Gaudi | Habana CCL | Yes | Framework-dependent | TGI Gaudi path |
| Huawei Ascend | HCCL via CANN | Yes | Framework-dependent | `torch_npu` / TGI / vLLM / SGLang NPU paths |
| AWS Trainium / Inferentia | Neuron SDK collectives over EFA | Yes | Framework-dependent | TGI/Transformers/Diffusers Neuron paths |
| Google TPU | XLA collectives over ICI | Yes | Yes (XLA all-to-all) | JAX/TensorFlow/PyTorch/XLA |
| Apple Metal / MPS | None dedicated; PyTorch/DeepSpeed stage isend/irecv | CPU fallback | No | DeepSpeed MPS point-to-point work (`9311fd55`), no NCCL equivalent |
| Vulkan | None | No | No | Only a compile-time NCCL CI check; no collective kernels |
| OpenCL | None | No | No | TFLite CL delegate has no collectives |
| DirectML | None | No | No | DirectML has device graphs, not NCCL-style collectives |
| WebGPU | None | No | No | Listed as a coverage gap |
| MUSA (Moore Threads) | None dedicated | No | No | Delegates to muDNN; no collective kernels |

The practical conclusion is that **CUDA and ROCm have mature, actively tuned collective stacks**
(NCCL/RCCL plus MSCCL and DeepEP for custom/MoE paths). Intel has a real but narrower path
(oneCCL/XCCL), Huawei and AWS ship vendor collectives behind their frameworks, and the
GPU-API-only backends (Metal, Vulkan, OpenCL, DirectML, WebGPU) have no collective layer at all.
For those, multi-device training falls back to CPU Gloo/MPI or is simply not supported; the
survey treats that as a first-class portability gap, not an implementation detail.

## 9. Choosing a collective path

A rough decision guide:

1. **Single node, tensor parallel, small messages** — use NCCL/RCCL LL or LL128; if the framework
   ships a custom all-reduce (vLLM, SGLang), prefer it for decode-sized buffers.
2. **Single node, large gradients** — ring or NVLS/NVSwitch-accelerated all-reduce; bucket to
   overlap with backward.
3. **Multi-node, large messages** — hierarchical all-reduce: reduce inside the node, then across
   nodes; keep the inter-node message count low.
4. **FSDP/ZeRO** — reduce-scatter plus all-gather; prefetch the next layer's shard.
5. **MoE training or prefill** — high-throughput DeepEP dispatch/combine over NVLink + RDMA;
   plan expert placement with EPLB-style balancing.
6. **MoE decode** — low-latency DeepEP path; keep the number of SMs and queue pairs small; capture
   the layer in a CUDA graph if the framework supports it.
7. **Pipeline parallel** — send/recv, not a collective; use a schedule that overlaps stage
   transfer with compute.
8. **CPU or mixed CPU/GPU** — Gloo/MPI/oneCCL; avoid pretending a GPU collective library will
   handle host buffers efficiently.

Tuning knobs that recur across the surveyed stacks:

- **Protocol/algorithm selection** — NCCL's `NCCL_ALGO` (Ring/Tree/CollNet/NVLS) and
  `NCCL_PROTO` (LL/LL128/Simple); RCCL mirrors these and adds AMD-specific tuning tables.
- **Transport** — `NCCL_IB_*`, `NCCL_NET_GDR_LEVEL`, `NCCL_P2P_LEVEL`, `NCCL_SHM_*`; RCCL adds
  `RCCL_*` and DMABUF/AINIC switches.
- **Topology** — `NCCL_TOPO_FILE`, `NCCL_TOPO_DUMP_FILE`; place ranks so NVLink domains and rails
  are respected.
- **Graphs** — capture collectives only after warm-up and with stable buffer addresses; NCCL's CE
  batch copies and DeepEP's graph support are the enablers.
- **Symmetric memory** — NVSHMEM/rocSHMEM windows avoid per-call registration and enable
  device-initiated transfers; DeepEP and SGLang use them.
- **Message size** — benchmark LL vs LL128 vs Simple at the actual bucket size; the crossover is
  hardware- and topology-specific.

## 10. Checklist for adding a backend

- Does the vendor ship a collective library, or only point-to-point copies?
- Is there a PyTorch/XLA process-group plugin, or only a standalone C API?
- Which collectives are native (all-reduce, all-gather, reduce-scatter, all-to-all) and which are
  emulated?
- Is there a device-initiated path (NVSHMEM/rocSHMEM-style), or must the host post every transfer?
- Can the library be captured in a CUDA/HIP graph, or does it allocate on every call?
- Does it support variable-size all-to-all for MoE, or only fixed-size buffers?
- What is the fallback when the interconnect is PCIe/Ethernet instead of NVLink/IB?
- Are there topology-aware algorithms, or only a flat ring?
- Does the framework's MoE path (DeepEP, MoRI, custom) have a backend implementation?
- Is there a profiling/tracing hook (NPKit, NCCL debug, rocprof) to find the straggler?

## Sources

- Per-project evidence: `docs/software/nccl.md`, `docs/software/rccl.md`,
  `docs/software/msccl.md`, `docs/software/deep-ep.md`, `docs/software/pytorch.md`,
  `docs/software/vllm.md`, `docs/software/sglang.md`, `docs/software/tgi.md`,
  `docs/software/tensorflow.md`, `docs/software/deep-gemm.md`.
- Kernel inventory: `docs/kernels.md` (Collectives row, section F and the backend gap summary).
- Dependency and lineage evidence: `docs/dependencies.md` (NCCL, RCCL, MSCCL, DeepEP, DeepGEMM).
- Call graph: `docs/callgraph.md`.
- Raw rows: `findings.db` (`project`, `commit_id`, `message`, `notes`).
