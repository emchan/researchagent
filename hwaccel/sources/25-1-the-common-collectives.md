# 1. The common collectives [#](#1-the-common-collectives)
<div class="tablewrap">
| Collective | Semantics | Typical message | Ring cost per rank | Typical use |
|---|---|---|---|---|
| All-reduce | Combine one buffer on every rank (sum, max, …); every rank gets the result | 1 MB–1 GB per step | 2(N-1)/N · S bytes, ~2(N-1)α latency | Data-parallel gradient sync, tensor-parallel row-linear output |
| All-gather | Every rank contributes a shard; every rank receives all shards | 1 MB–100 MB | (N-1)/N · S bytes, ~(N-1)α | FSDP/ZeRO parameter gather, tensor-parallel input gather, expert token gather |
| Reduce-scatter | Reduce across ranks, then scatter one reduced chunk to each rank | 1 MB–1 GB | (N-1)/N · S bytes, ~(N-1)α | ZeRO/FSDP gradient sharding, tensor-parallel input gradient |
| All-to-all | Every rank sends a distinct chunk to every other rank | 1 MB–1 GB, often uneven | (N-1)/N · S bytes, ~(N-1)α direct | MoE token dispatch/combine, expert parallelism, some tensor-parallel layouts |
| All-to-all-v | All-to-all with per-destination counts | uneven, token-dependent | same order plus metadata | MoE with hot experts and variable tokens per expert |
| Broadcast | One rank sends the same buffer to all | KB–GB | S bytes, ~log N or N-1 steps | Weight/metadata initialization, config propagation |
| Send / recv | Point-to-point transfer between two ranks | activations, KV blocks | S bytes, one hop | Pipeline-parallel stage handoff, disaggregated prefill/decode KV transfer |
| Barrier | Wait until all ranks arrive | tiny | ~log N latency | Phase boundaries, debugging, graph capture setup |
</div>
Two cost regimes matter. **Latency-bound** messages (decode-time tensor parallelism, small gradients) are dominated by the `α` term and by the number of dependent steps, so tree or low-latency protocols win. **Bandwidth-bound** messages (large prefill batches, gradient buckets) are dominated by `S/β`, so ring, hierarchical and NVLink/NVLS paths win. `N` is the number of participating devices, `S` the buffer size, `α` the per-message latency and `β` the link bandwidth.

Protocol families in NVIDIA-style libraries follow the same split:

- **LL (low latency)** — small messages, few bytes in flight, minimal per-step latency.- **LL128** — 128-byte atomic granularity, a middle ground on NVLink.- **Simple** — bandwidth-optimized for large messages.- **Symmetric / NVLS / multicast** — use switch or symmetric-memory reduction for very large
all-reduce and all-to-all.

- **Tree vs ring vs CollNet** — tree lowers latency at small/medium sizes; ring maximizes
bandwidth; CollNet/NVLS offloads reduction to the network.
