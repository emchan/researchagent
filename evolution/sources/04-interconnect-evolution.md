# Chapter 4 — Interconnect evolution: scale-up, scale-out, optical

## What today's architectures constrain

Interconnect sets the *shape* of compute: scale-up domains (NVLink-class, UALink-class,
Infinity-Fabric-class) define the largest coherent/fast domain; scale-out fabrics (InfiniBand,
Ethernet/RoCE, Ultra Ethernet) define multi-rack and multi-site reach. The canonical mechanism
inventory is in [`aihw`](../../aihw/README.md) (interconnect bandwidth & bottlenecks) and
[`hwaccel`](../../hwaccel/README.md) (collectives: all-reduce/all-gather/reduce-scatter/all-to-all;
see [academy Ch. 8](../../academy/sources/08-networking-and-collectives.md)).

Observable today (`verified`):

- **Scale-up domains keep widening.** NVLink-class domains grew from 8 to dozens of accelerators;
  open scale-up efforts (UALink-class) target the same topology across vendors.
- **Scale-out is converging on Ethernet.** Ultra Ethernet Consortium (UEC) work targets AI
  fabrics; RoCE/InfiniBand remain deployed bases.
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
  [academy Ch. 8](../../academy/sources/08-networking-and-collectives.md) is the primer.

## References

- Ultra Ethernet Consortium — https://ultraethernet.org/
- UALink Consortium — https://www.ualink.org/
- InfiniBand Trade Association — https://www.infinibandta.org/
- PCIe SIG (PCIe 6/7) — https://pcisig.com/
- Collective-communication primer: [academy Ch. 8](../../academy/sources/08-networking-and-collectives.md)