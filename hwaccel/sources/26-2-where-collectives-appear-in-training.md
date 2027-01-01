# 2. Where collectives appear in training [#](#2-where-collectives-appear-in-training)
Training is where collectives were first unavoidable. Each parallelism strategy maps to a different collective, and real training runs use several at once.

<div class="tablewrap">
| Parallelism | What is communicated | Collective | Frequency | Sensitivity |
|---|---|---|---|---|
| Data parallel (DP) | Gradient buckets | All-reduce | Once per optimizer step, overlapped with backward | Bandwidth; bucket size ~25 MB |
| ZeRO-1/2 | Gradients and optimizer state | Reduce-scatter, all-gather | Per step | Bandwidth; overlaps with backward |
| ZeRO-3 / FSDP | Parameter shards before/after each layer | All-gather (forward), all-gather + reduce-scatter (backward) | Per layer | Latency and bandwidth; prefetch matters |
| Tensor parallel (TP) | Activations at column/row linear boundaries | All-gather (column input), all-reduce (row output) | Twice per transformer layer | Latency; usually kept inside NVLink |
| Pipeline parallel (PP) | Activations and activation gradients between stages | Send / recv | Per microbatch | Latency; schedule (1F1B, interleaved) hides it |
| Sequence / context parallel | KV or sequence shards | All-gather, reduce-scatter, ring send/recv | Per attention layer | Bandwidth and load balance |
| Expert parallel (EP) | Token hidden states routed to expert owners | All-to-all-v dispatch and combine | Twice per MoE layer in forward, more in backward | Bandwidth, imbalance, tail latency |
</div>
The key training pattern is **overlap**. DP all-reduce is issued as soon as a gradient bucket is ready, so communication hides under the remaining backward pass. FSDP prefetches the next layer's parameters while the current layer computes. TP and EP are harder to hide because they sit on the critical path of every layer. This is why large-model training stacks spend so much effort on communication kernels, CUDA-graph capture and topology-aware placement.
