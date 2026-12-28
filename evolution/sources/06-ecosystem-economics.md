# Chapter 6 — Ecosystem & economics: capital, energy, standards

## What today's constraints look like

Every technical path above has an economic precondition set. The ecosystem layer is where
preconditions become *supply*: capital, energy, land, memory/accelerator supply chain, and the
standards bodies that freeze interfaces.

Observable today (`verified`):

- **Energy is the new siting constraint.** Datacenter power availability (grid interconnect
  queues, co-location with generation) gates scale-out and multi-DC paths; IEA electricity
  reporting tracks the demand curve.
- **Standards bodies set the pace.** JEDEC (memory), PCIe SIG, CXL, UEC, UALink, OCP (open
  hardware/rack), SNIA SFF-TA (MCIO/MXIO cabled server I/O — Ch. 9) — their revision cadence is a
  leading indicator for the preconditions in Ch. 3–4.
- **Open vs closed ecosystems trade off.** Closed vertical stacks (one vendor end-to-end) move
  faster but concentrate risk; open consortia move slower but broaden supply.

## Preconditions that must be true

| Path | Preconditions | Status |
|---|---|---|
| Sustained accelerator scaling | Capital + energy supply grow with demand; memory/accelerator supply chain doesn't bottleneck | announced |
| Multi-DC cooperation | Power/land scarcity in single sites; cross-border/siting regulation permits; fabric economics (Ch. 4) | speculative |
| Open scale-up wins share | Consortium specs reach silicon; ≥2 vendors ship; software portability (Ch. 2 kernel generation) | announced |

## Co-optimization opportunities

- **Economics ↔ interconnect (Ch. 4):** multi-DC cooperation is an *economic* precondition first
  (power/land), a technical one second (fabric).
- **Standards ↔ ISA convergence (Ch. 2):** consortium specs lower the switching cost that kernel
  generators (Ch. 2) exploit.

## References

- IEA electricity data & reporting — https://www.iea.org/
- Open Compute Project — https://www.opencompute.org/
- JEDEC — https://www.jedec.org/
- UEC — https://ultraethernet.org/ ; UALink — https://www.ualink.org/
- Horizon findings being grounded: [disruptive](../../disruptive/README.md)