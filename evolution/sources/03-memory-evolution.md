# Chapter 3 — Memory evolution: HBM, pooling, tiering

## What today's architectures constrain

Memory is usually the binding constraint, not FLOPs: attention and matmul at inference are
memory-bandwidth-bound (see [academy Ch. 6](../../academy/sources/06-kernels-and-systems.md)).
The hierarchy — registers → SRAM → HBM/GDDR → host DRAM → remote/NVMe — sets the cost of every
path in `disruptive` that moves work across the stack.

Observable today (`verified`):

- **HBM generations set the throughput ceiling.** HBM2e→HBM3→HBM3e raises per-stack bandwidth;
  JEDEC standards (JESD238 JESD27-4 lineage) and vendor stacks are the canonical record
  ([aihw](../../aihw/index.html) memory-controller section). The HBM4 step is now documented:
  JEDEC published JESD270-4 in April 2025 (2,048-bit interface, 32 channels, 8 Gb/s baseline
  → ~2 TB/s per stack), and all three DRAM makers ship or sample faster parts — Samsung claims
  up to 13 Gb/s (~3.3 TB/s per stack, 24–36 GB 12-high), SK hynix reports >10 Gb/s, Micron
  reports >2.8 TB/s with 36 GB 12-high volume shipment in Q1 2026 designed for NVIDIA Vera Rubin
  (all `reported`; canonical tier table:
  [agentic-ecosystem Ch. 12](../../agentic-ecosystem/index.html#ch12-tiers)).
- **KV cache is a first-class memory object.** Paged attention ([vLLM, arXiv:2309.06180](https://arxiv.org/abs/2309.06180))
  made KV residency a scheduler concern; offload/tiering to host DRAM and remote memory is already
  shipping (ZeRO-Infinity style offload; [DeepSpeed](https://github.com/deepspeedai/DeepSpeed)).
  The capacity math is the constraint: for a 34B model at 50K context on A100-NVLink, the KV cache
  causes four coupled bottlenecks (slow prefill, restricted concurrency, repeated HBM→SM reads,
  DDR-swap context switches), and HBM holds only ~30 concurrent requests at 8192 context
  ([arXiv:2405.01814](https://arxiv.org/abs/2405.01814), via
  [disruptive topic 10](../../disruptive/index.html#deepdive-10-workload-hardware-co-evolution)) —
  memory capacity, not compute, caps the served batch.
- **Pooling exists but is niche.** CXL-attached memory pools ship in small volumes; the binding
  constraints are switch ecosystem, latency budget, and price of pooled vs local DRAM. 2026 moved
  pooling from demo to purchasable category: Marvell's Structera S 30260 (260-lane CXL 3.0
  switch, up to 4 TB/s aggregate) began sampling in Q3 2026, and Penguin Solutions shipped an
  11 TB CXL-based KV-cache appliance (NVIDIA Dynamo compatible) — all `reported`; measured
  reality is more nuanced (software-enforced cross-host locks cost 3–5 µs median, 132 µs p95
  under contention; a BFS graph benchmark was 35% slower on four hosts while a hash-table
  workload scaled ~4× — pooled memory helps partitioned workloads like KV caches and hurts
  shared-mutable-state ones; SC26 presentation, canonical detail:
  [agentic-ecosystem Ch. 12](../../agentic-ecosystem/index.html#ch12-pooled)).
- **Memory prices are now a load-bearing input to every tiering decision.** 16Gb DDR5 chips went
  from $8.70 (Oct 2025) to $48 (Sep 2026), +451%; TrendForce forecasts HBM bits +40–55% in 2027 A2027-01-01 industry-observation note frames
  the HBM4E production race as the cycle's observation window (TrendForce: HBM
  prices may nearly double in 2027; JPMorgan: momentum may persist into 2028) [see
  References].
  with blended ASP +121–122% YoY to $3.70/Gb, and vendors are downgrading HBM capacity per
  device (MI450X 288 GB vs MI455X 432 GB) — which is exactly why KV-cache offload to cheaper
  tiers became a product category in 2026 (all `reported`;
  [agentic-ecosystem Ch. 12](../../agentic-ecosystem/index.html#ch12-tiers)).
- **HBM bit demand is concentrating on two buyers.** DigiTimes Research forecasts Nvidia + Google at
  **71.9%** of global HBM bit demand in 2027 (Nvidia 69.9%→38.6%, Google 8.6%→33.3%, 2025→2027), as custom
  AI ASICs outship AI GPUs for the first time (>25M cloud accelerators); these are *bit-demand* shares, not unit
  or revenue share, and HBM + advanced substrates are forecast to constrain 2027 shipments (DigiTimes via Tom's
  Hardware, accessed 2026-12-22; Morgan Stanley Aug-2026 estimate 37.3%/36.0% corroborates the near-tie).

## Preconditions that must be true

| Path | Preconditions (what must be true) | Status |
|---|---|---|
| Pooled/disaggregated memory becomes mainstream | **Memory prices stay high enough that pooling pays**; large models dominate workloads so capacity > locality; CXL switch ecosystem reaches ≥2 vendors; latency budget tolerates +100s ns | speculative |
| KV tiering becomes standard | Inference stacks treat KV as a managed object across HBM/DRAM/SSD; schedulers migrate KV by priority | announced |
| Near-memory compute ships | Logic-in-DRAM/HBM-logic stacks exist; compilers/targets expose them | speculative |

The user-stated boundary for pooled memory is the key falsifiable pair: *pooled memory requires
memory prices to stay high and large models to dominate*. If DRAM prices fall or workloads shift to
small models, the pooling path weakens; if both hold, pooling becomes a supply-chain hedge.

**Pair status as of 2026-12 (observables, each sourced above):** leg 1 (prices stay high) is
currently *true and accelerating* — DDR5 +451% Oct-2025→Sep-2026, HBM ASP forecast +121–122%
into 2027; leg 2 (large models dominate) is *contested* — the MoE tiering wave (total params
climbing, activated params modest; see Ch. 2 and the [llm Ch. 2 timeline](../../llm/index.html))
keeps per-token compute bounded even as capacity grows, which sustains demand for *aggregate*
HBM/KV capacity rather than per-device locality. The pair is the watch item, not the conclusion.

## Co-optimization opportunities

- **Memory pooling ↔ interconnect (Ch. 4):** pooled memory over CXL/Ethernet only changes the
  economics if the fabric latency is low enough — memory evolution and interconnect evolution are
  co-preconditions, not independent ones.
- **Quantization ↔ memory:** lower-precision KV (FP8/INT8) multiplies effective capacity;
  `tensorverify` defines the correctness bar for quantized KV paths.
- **Memory pricing ↔ tiering product design:** when HBM ASPs rise faster than capacity per device
  keeps pace, vendors downgrade on-device HBM and sell KV offload tiers instead — the memory
  layer's price signal directly shapes the application layer's storage architecture
  ([agentic-ecosystem Ch. 12](../../agentic-ecosystem/index.html#ch12-pooled)).

## References

- vLLM / PagedAttention — https://arxiv.org/abs/2309.06180
- DeepSpeed ZeRO / offload — https://github.com/deepspeedai/DeepSpeed
- KV-cache concurrency capacity (H100-class, ~30 requests @ 8192 ctx) — https://arxiv.org/abs/2405.01814 (via [disruptive topic 10](../../disruptive/index.html#deepdive-10-workload-hardware-co-evolution))
- CXL Consortium (spec + members) — https://www.computeexpresslink.org/
- JEDEC (HBM standards; JESD270-4 HBM4, April 2025) — https://www.jedec.org/
- HBM4E mass-production race as the memory-cycle observation window: HBM average
  prices forecast to nearly double in 2027 (TrendForce), NAND rolling over first
  and HBM momentum potentially lasting into 2028 (JPMorgan) — semiconductor-
  industry-observation via 36kr EU, 2027-01-01 —
  https://eu.36kr.com/en/p/4136948707239430
- Memory tier table + pooled-memory shipping record (canonical home): [agentic-ecosystem Ch. 12](../../agentic-ecosystem/index.html#ch12-tiers)
- Memory hierarchy basics: [academy Ch. 1/6](../../academy/index.html)