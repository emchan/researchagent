# Chapter 3 — Memory evolution: HBM, pooling, tiering

## What today's architectures constrain

Memory is usually the binding constraint, not FLOPs: attention and matmul at inference are
memory-bandwidth-bound (see [academy Ch. 6](../../academy/sources/06-kernels-and-systems.md)).
The hierarchy — registers → SRAM → HBM/GDDR → host DRAM → remote/NVMe — sets the cost of every
path in `disruptive` that moves work across the stack.

Observable today (`verified`):

- **HBM generations set the throughput ceiling.** HBM2e→HBM3→HBM3e raises per-stack bandwidth;
  JEDEC standards (JESD238 JESD27-4 lineage) and vendor stacks are the canonical record
  ([aihw](../../aihw/README.md) memory-controller section).
- **KV cache is a first-class memory object.** Paged attention ([vLLM, arXiv:2309.06180](https://arxiv.org/abs/2309.06180))
  made KV residency a scheduler concern; offload/tiering to host DRAM and remote memory is already
  shipping (ZeRO-Infinity style offload; [DeepSpeed](https://github.com/deepspeedai/DeepSpeed)).
- **Pooling exists but is niche.** CXL-attached memory pools ship in small volumes; the binding
  constraints are switch ecosystem, latency budget, and price of pooled vs local DRAM.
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

## Co-optimization opportunities

- **Memory pooling ↔ interconnect (Ch. 4):** pooled memory over CXL/Ethernet only changes the
  economics if the fabric latency is low enough — memory evolution and interconnect evolution are
  co-preconditions, not independent ones.
- **Quantization ↔ memory:** lower-precision KV (FP8/INT8) multiplies effective capacity;
  `tensorverify` defines the correctness bar for quantized KV paths.

## References

- vLLM / PagedAttention — https://arxiv.org/abs/2309.06180
- DeepSpeed ZeRO / offload — https://github.com/deepspeedai/DeepSpeed
- CXL Consortium (spec + members) — https://www.computeexpresslink.org/
- JEDEC (HBM standards) — https://www.jedec.org/
- Memory hierarchy basics: [academy Ch. 1/6](../../academy/README.md)