# Chapter 7 — Co-optimization matrix and scenario boundaries

## How to read this chapter

Each row is a path from [`disruptive`](../../disruptive/index.html). Columns are the stack layers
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

**Where each watch item is observable today (indicator → canonical home → latest reading):**

| Watch item | Indicator to plot | Canonical home | Latest reading (dated) |
|---|---|---|---|
| Pooled-memory pricing | DDR5/HBM spot+contract ASP trend; the falsifiable pair's leg 1 | [agentic-ecosystem Ch. 12](../../agentic-ecosystem/index.html#ch12-tiers) | 16Gb DDR5 $8.70→$48 (+451%) Oct-2025→Sep-2026; TrendForce HBM ASP +121–122% forecast into 2027 (`reported`) |
| CXL switch ecosystem | ≥2 vendors shipping switch silicon/samples | [agentic-ecosystem Ch. 12](../../agentic-ecosystem/index.html#ch12-pooled) | Marvell Structera S 30260 (260-lane CXL 3.0) sampling Q3 2026; Montage live CXL 3.2 pooling demo; measured lock overhead 3–5 µs median (SC26) |
| UALink silicon | spec → first products (consortium guidance: 1–2 years post-spec) | UALink consortium FAQ (accessed 2026-12-29) | 200G 1.0 ratified 2025-04-08 (≤1,024 accelerators/pod) → first-product window ≈ 2026–2027 |
| Ethernet scale-up share | UEC spec revisions + compliant NIC/switch announcements | [UEC spec history](https://ultraethernet.org/specification-history/) | 1.0 (2025-06-11) → 1.0.2 (2026-01-28) → 1.1 (2026-10-12) — cadence is ~2 revisions/yr |
| Multi-DC campuses | energized interconnect vs queued GW; realization rates | [agentic-ecosystem Ch. 14](../../agentic-ecosystem/index.html#ch14-checklist) | ERCOT ~420.5 GW requested vs ~8.9 GW energized (Jun 2026); realization ERCOT ~7% vs PJM ~49% (Modo, `reported`) |
| NPU penetration | unified-memory device tiers shipping at 96–128 GB class | [agentic-ecosystem Ch. 12](../../agentic-ecosystem/index.html#ch12-tiers) | DGX Spark GB10 128 GB unified; Strix Halo ≤96 GB GPU-allocatable (`reported`) |
| MoE fabric dependence | expert traffic staying inside scale-up domains | [disruptive topic 10](../../disruptive/index.html#deepdive-10-workload-hardware-co-evolution) | GB200 NVL72 rated 10× Hopper for MoE (NVIDIA); consumer-PCIe MoE at ~1/6 NVLink bandwidth (arXiv:2610.09424) |

The watchlist is deliberately indicator-shaped, not forecast-shaped: each row names the number
that would move a matrix cell, where it is published, and its latest dated reading. No cell
above is re-scored here — scoring stays in `disruptive`.

## References

- Paths and timeframes: [disruptive](../../disruptive/index.html)
- Verified correctness bar: [tensorverify](../../tensorverify/index.html)
- Collectives/fabric primer: [appendix Ch. 9](../../appendix/index.html#9-networking-and-collectives-how-many-gpus-act-like-one)