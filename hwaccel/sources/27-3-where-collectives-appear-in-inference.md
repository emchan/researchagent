# 3. Where collectives appear in inference [#](#3-where-collectives-appear-in-inference)
Inference uses fewer collectives than training but is more latency-sensitive.

- **Tensor-parallel decode** — one all-reduce (or reduce-scatter + all-gather) per transformer
layer, on a batch that may be only a few tokens. The message is small, so latency and launch overhead dominate. vLLM ships custom all-reduce and all-gather/reduce-scatter kernels for this reason; SGLang does the same and routes CPU collectives to shared-memory kernels.

- **Expert-parallel MoE decode** — an all-to-all dispatch and combine per MoE layer. Decode has
few tokens but many layers, so the low-latency EP path matters more than peak bandwidth.

- **Prefill** — larger batches make the same collectives bandwidth-bound; high-throughput EP
paths and hierarchical all-to-all are appropriate.

- **Disaggregated prefill/decode** — KV cache moves between pools with point-to-point transfers
(often RDMA), not with a collective.

- **CUDA graphs** — collectives must be capturable to remove per-layer launch cost. NCCL added
copy-engine batch copies in graph capture; DeepEP added CUDA-graph support for both intranode and internode dispatch.

- **Multi-node decode** — DP attention plus EP is common; attention heads are replicated or
sharded while experts are distributed, so the collective mix is all-gather/reduce-scatter for attention state and all-to-all for experts.
