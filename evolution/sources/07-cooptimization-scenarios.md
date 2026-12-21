# Chapter 7 — Co-optimization matrix and scenario boundaries

## How to read this chapter

Each row is a path from [`disruptive`](../../disruptive/README.md). Columns are the stack layers
whose **preconditions must co-hold** for the path to materialize. A cell states the minimum true
statement at that layer; `—` means the layer is not a binding precondition. Labels:
`V` verified today, `A` announced, `S` speculative.

| Path | Compute | Memory | Interconnect | Apps/agents | Ecosystem |
|---|---|---|---|---|---|
| Quantization (FP8/FP4/INT8) | Numerics in ISA/engines — V | KV capacity ×2–4 — V | — | Latency/cost wins — V | — |
| RL post-training at scale | Rollout+train co-scheduling — A | Rollout KV residency — A | Rollout fan-out fabric — S | Reward/eval pipelines — A | — |
| Kernel generation (Triton/Mojo-class) | Portability lowers ISA switching cost — V | — | — | — | Opens multi-vendor supply — A |
| World models / physical AI | Real-time inference envelopes — A | Scene-state memory — S | Sensor fusion bandwidth — S | Embodied apps — S | — |
| Explainability / interpretability | On-chip probe hooks — S | — | — | Trust/compliance pull — V | Regulation — A |
| AI safety sandbox escape / security | Isolation primitives (ISA/OS) — V | — | — | Runtime hardening — V | Standards — A |
| AI finds bugs / sec of AI code | Formal methods enter toolchain — A | — | — | Verified contracts (tensorverify) — V | — |
| Pooled memory mainstream | — | **Prices stay high; large models dominate** — S | Low-latency fabric — S | — | Supply-chain hedge — S |
| Optical mainstream fabric | — | — | **Huge transfer volumes; shoreline limits; multi-DC cooperation** — A→S | — | Power/land scarcity — S |
| Agentic racks | Many-small-sessions shape — V | Per-node memory — V | East-west fabric — A | Orchestration maturity — A | Power/land — A |

## Co-optimization pairs that unlock paths

1. **Kernel generation ↔ ISA convergence:** portable kernels make multi-vendor accelerators
   viable; multi-vendor supply then pressures prices (Ch. 2 ↔ Ch. 6).
2. **Memory pooling ↔ fabric latency:** pooling economics die if fabric latency exceeds the
   workload budget; the two evolve together or neither does (Ch. 3 ↔ Ch. 4).
3. **Optical ↔ multi-DC cooperation:** optical reach is only justified when siting forces
   cross-site designs (Ch. 4 ↔ Ch. 6).
4. **Quantization ↔ verification:** lower precision raises the correctness bar; verified kernels
   (tensorverify) are the precondition for trusting quantized production paths (Ch. 2).
5. **Agentic racks ↔ east-west fabric:** rack-scale agent capacity is a network-shape decision as
   much as a compute decision (Ch. 5 ↔ Ch. 4).

## Falsification watchlist

Each `S` cell above is a watch item: pooled-memory pricing, CXL switch vendor count, UALink
silicon, multi-DC campuses, NPU penetration, consortium revision cadence. When a watch item
flips, the corresponding path's probability moves; `disruptive` re-scores, evolution re-grounds.

## References

- Paths and timeframes: [disruptive](../../disruptive/README.md)
- Verified correctness bar: [tensorverify](../../tensorverify/README.md)
- Collectives/fabric primer: [academy Ch. 8](../../academy/sources/08-networking-and-collectives.md)