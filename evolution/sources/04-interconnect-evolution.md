# Chapter 4 — Interconnect evolution: scale-up, scale-out, optical

## What today's architectures constrain

Interconnect sets the *shape* of compute: scale-up domains (NVLink-class, UALink-class,
Infinity-Fabric-class) define the largest coherent/fast domain; scale-out fabrics (InfiniBand,
Ethernet/RoCE, Ultra Ethernet) define multi-rack and multi-site reach. The canonical mechanism
inventory is in [`aihw`](../../aihw/index.html) (interconnect bandwidth & bottlenecks) and
[`hwaccel`](../../hwaccel/index.html) (collectives: all-reduce/all-gather/reduce-scatter/all-to-all;
see the [aihw interconnect chapter](../aihw/index.html#interconnect)).

Observable today (`verified`):

- **Scale-up domains keep widening.** NVLink-class domains grew from 8 to dozens of accelerators;
  open scale-up efforts (UALink-class) target the same topology across vendors. The open spec now
  exists with a date: UALink 200G 1.0 was ratified 2025-04-08 — 200G/lane (212.5 GT/s
  signaling), up to 1,024 accelerators per pod, 800 Gbps per 4-lane station, <4 m copper reach,
  <1 µs round-trip (consortium announcement, accessed 2026-12-29). Proprietary domains keep
  widening too: NVIDIA rates GB200 NVL72 (72-GPU NVLink domain) at 10× Hopper performance for MoE
  largely because expert traffic stays on NVLink (via
  [disruptive topic 10](../../disruptive/index.html#deepdive-10-workload-hardware-co-evolution)).
- **Scale-out is converging on Ethernet.** Ultra Ethernet Consortium (UEC) work targets AI
  fabrics; RoCE/InfiniBand remain deployed bases. UEC Specification 1.0 shipped 2025-06-11 with
  v1.1 following 2026-10-12 (consortium [specification history](https://ultraethernet.org/specification-history/),
  accessed 2026-12-29) — a modern RDMA transport over standard Ethernet PHY, with congestion
  control that does not assume a lossless fabric.
- **MoE puts a new traffic shape on every fabric.** Expert parallelism forces two all-to-all
  collectives per MoE layer (dispatch + combine) — among the hardest scale-out patterns; the
  quantified fabric consequences (NVLink-domain sizing, one-sided collectives 1.2–3.0× faster
  than DeepEP on Blackwell, arXiv:2611.13188) live in
  [disruptive topic 10](../../disruptive/index.html#deepdive-10-workload-hardware-co-evolution).
  This is the interconnect layer's newest precondition: fabric shape now follows model shape.
- **Optical is entering the package and the campus.** Co-packaged optics and optical circuit
  switching appear in flagship systems (e.g., reconfigurable-optical supercomputer designs);
  shoreline/reticle limits and multi-site training push optical reach.
- **Server I/O is going cable-first.** PCIe 6.0 (64 GT/s PAM4) exceeds clean board-trace reach,
  so machines like the ASUS RS720A-E14B-R32U route 192 lanes over copper (MCIO/MXIO, SFF-TA-
  1016/1033) with no onboard slots — a distinct axis from fabric; see Ch. 9.

## Preconditions that must be true

| Path | Preconditions (what must be true) | Status |
|---|---|---|
| Optical becomes mainstream fabric | **Very large data-transfer volumes** (collective traffic grows superlinearly with domain); **shoreline/reticle limits** make electrical I/O the bottleneck; **multi-datacenter cooperation** (shared power/land) makes long-reach links economical | announced→speculative |
| Open scale-up (multi-vendor) succeeds | ≥2 vendor ecosystems adopt one link/protocol spec; switch silicon ships | announced |
| Multi-DC training becomes routine | Power/land scarcity in single sites; fabric + scheduling tolerate cross-site latency | speculative |

The user-stated boundary for optical is the falsifiable triple: *optical requires very large data
transfer volumes, limited shorelines, and multi-datacenter cooperation*. Each element is
observable: transfer volumes (collective traffic per job), shoreline (I/O density per package
edge), cooperation (co-located multi-site campuses).

## Co-optimization opportunities

- **Interconnect ↔ memory pooling (Ch. 3):** pooled memory only pays if fabric latency is low;
  optical/CXL evolution and memory tiering are joint preconditions.
- **Interconnect ↔ parallelism strategy:** tensor vs pipeline vs expert parallel maps onto which
  fabric dimension carries traffic (all-to-all for MoE dispatch vs all-reduce for DP);
  the [aihw interconnect chapter](../aihw/index.html#interconnect) is the primer.

## References

- Ultra Ethernet Consortium — https://ultraethernet.org/ ; spec history (1.0 2025-06-11 → 1.1 2026-10-12) — https://ultraethernet.org/specification-history/
- UALink Consortium — https://www.ualink.org/ ; 200G 1.0 spec (ratified 2025-04-08) — https://ualinkconsortium.org/specification/
- InfiniBand Trade Association — https://www.infinibandta.org/
- PCIe SIG (PCIe 6/7) — https://pcisig.com/
- MoE all-to-all / NVLink-domain quantified table (canonical home): [disruptive topic 10](../disruptive/index.html#deepdive-10-workload-hardware-co-evolution) — incl. one-sided NVLink collectives [arXiv:2611.13188](https://arxiv.org/abs/2611.13188) and consumer-PCIe MoE bandwidth [arXiv:2610.09424](https://arxiv.org/abs/2610.09424)
- Collective-communication primer: the [aihw interconnect chapter](../aihw/index.html#interconnect) (networking/collectives moved out of the slimmed academy)
