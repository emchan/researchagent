# 4. MoE, DeepSeek and DeepEP [#](#4-moe-deepseek-and-deepep)
<a id="41-how-an-moe-layer-communicates"></a>
## 4.1 How an MoE layer communicates [#](#41-how-an-moe-layer-communicates)
A mixture-of-experts layer replaces one dense feed-forward network with a router plus many experts. For each token the router selects the top-k experts (plus shared experts in DeepSeek models), and only those experts run. With expert parallelism, different ranks own different experts, so the layer needs a data-dependent permutation:

- **Route** — compute gate logits, top-k indices and weights on every rank.- **Dispatch (all-to-all-v)** — send each token's hidden state to the rank that owns its selected
expert. Counts differ per destination, and a token selected by k experts is duplicated k times.

- **Grouped GEMM** — each rank runs its local experts on the tokens it received.- **Combine (all-to-all-v)** — send results back to the originating ranks, weighted by the gate
scores.

- **Reduce** — sum the k expert outputs for each token.
The all-to-all is therefore not a fixed-size buffer exchange. It needs a metadata exchange (counts/offsets), variable-size transfers, and a plan for hot experts. This is why MoE stacks use dedicated dispatch/combine kernels rather than a generic `all_to_all`.

<a id="42-deepseeks-model-and-systems-stack"></a>
## 4.2 DeepSeek's model and systems stack [#](#42-deepseeks-model-and-systems-stack)
DeepSeek's open models made MoE a mainstream serving target:

- **DeepSeek-V2** used 160 routed experts with top-6 routing plus 2 shared experts, 236B total
parameters and 21B active per token, with Multi-head Latent Attention (MLA).

- **DeepSeek-V3 / R1** scaled to 256 routed experts with top-8 routing plus 1 shared expert,
671B total parameters and 37B active per token, still with MLA. The exact expert count and active-parameter figure vary by checkpoint; the communication pattern does not.

- **DualPipe** overlaps forward and backward computation with communication across pipeline
stages, reducing pipeline bubbles.

- **EPLB** (expert-parallel load balancer) rebalances hot experts across ranks so the all-to-all
does not develop a tail.

- **DeepGEMM** provides the grouped/MoE GEMMs, including a fused "Mega MoE" megakernel in the
2026 releases. Its TMA multicast and grouped-GEMM paths reduce operand traffic for expert batches.

- **3FS / Fire-Flyer** supplies the storage path; **FlashMLA** supplies the attention kernel.
DeepSeek open-sourced **DeepEP** as the communication layer for MoE training and inference. DeepEP is not a general collective library; it is a dispatch/combine runtime with two operating points:

- **High-throughput (prefill/training)** — uses NVLink peer-to-peer inside a node and RDMA
(InfiniBand/RoCE) across nodes, with many channels and large in-flight windows.

- **Low-latency (decode)** — uses a small number of SMs, one queue pair per peer and tight
buffering so a decode step's dispatch/combine does not dominate latency.

- **Transport** — NVSHMEM for symmetric memory and GPU-initiated communication; IBGDA for
GPU-initiated RDMA; optional CPU-assisted IBGDA when GPU-initiated doorbells are unavailable.

- **Topology** — intranode NVLink kernels plus internode RDMA kernels; non-bonded dual-port NIC
support lets both ports of a dual-port adapter be used without link aggregation.

- **Scale** — EP48 and EP96 configurations for large expert counts.- **Robustness** — CUDA-graph capture, elasticity (ranks can join/leave without a full restart),
NVSHMEM 3.5 runtime fixes, cuMem cross-process shared memory, and memory-ordering fixes when scale-up spans NVLink and RDMA.

- **Dependencies** — PyTorch, CUDA Toolkit, NCCL and NVSHMEM. It has no ROCm or SYCL backend in
this survey; the AMD counterpart is MoRI/MoRI-IO, which PyTorch and vLLM integrate.

<a id="43-why-moe-collectives-are-harder-than-all-reduce"></a>
## 4.3 Why MoE collectives are harder than all-reduce [#](#43-why-moe-collectives-are-harder-than-all-reduce)
- **Data-dependent volume.** The all-to-all size depends on routing, so buffers and graphs must be
sized for the worst case or use dynamic shapes.

- **Imbalance.** A few hot experts can make one rank the straggler. EPLB and capacity factors
exist to bound this.

- **Duplication.** Top-k routing sends the same token to k experts, multiplying traffic.- **Two directions.** Dispatch and combine are both all-to-all-v; the combine also needs a
weighted reduction.

- **Layer frequency.** An MoE layer does this every layer, so per-layer latency and launch
overhead add up, especially at decode.

- **Topology mismatch.** Experts are placed to balance load, but the network is hierarchical
(NVLink domains, rails, leaf/spine). A good EP planner respects both.
