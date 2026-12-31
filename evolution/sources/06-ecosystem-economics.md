# Chapter 6 — Ecosystem & economics: capital, energy, standards

## What today's constraints look like

Every technical path above has an economic precondition set. The ecosystem layer is where
preconditions become *supply*: capital, energy, land, memory/accelerator supply chain, and the
standards bodies that freeze interfaces.

Observable today (`verified`):

- **Energy is the new siting constraint.** Datacenter power availability (grid interconnect
  queues, co-location with generation) gates scale-out and multi-DC paths. The demand curve is now
  measured, not guessed: the IEA's *Energy and AI* special report (2025-04-10) estimates data
  centres consumed ~415 TWh in 2024 (~1.5% of global electricity; US 45%, China 25%, Europe 15%
  of that), projects ~945 TWh by 2030 in its Base Case (~1,200 TWh by 2035), with accelerated
  server consumption growing ~30%/yr and global datacentre investment at half a trillion dollars
  in 2024 (IEA, CC BY 4.0 — https://www.iea.org/reports/energy-and-ai, accessed 2026-12-29).
  IEA is explicit that historical figures are modelled estimates, not measurements — treat them
  as orders of magnitude.
- **Grid queues, not desire, set go-live dates.** ERCOT had ~420.5 GW requested vs ~8.9 GW
  energized (Jun 2026); time-to-power runs ~26 months (ERCOT) / ~32.5 months (PJM), and ~74% of
  queued AI load is modeled phantom; grid realization varies 5–10× by market (ERCOT ~7% vs PJM
  ~49%, per Modo) — all `reported`, canonical facility checklist:
  [agentic-ecosystem Ch. 14](../../agentic-ecosystem/index.html#ch14-checklist). The feed
  assumption, not the server assumption, is usually the binding constraint on time-to-service.
- **Scarcity prices kilowatts.** PJM capacity prices hit $325–333/MW-day caps in 2026
  (≈$118–121/kW-month; `reported` prices, conversion estimate —
  [agentic-ecosystem Ch. 14](../../agentic-ecosystem/index.html#ch14-checklist)). TCO models
  should carry capacity/marginal-kW cost at the cap, not at history.
- **Capital commitments are the currency of allocation.** When electricity and capacity are
  scarce, vendors allocate HBM and CoWoS to the largest commitments — which is why GW-scale
  prepayments (OpenAI–AMD 6 GW; Meta 6 GW custom MI450; `reported`, via
  [agentic-ecosystem Ch. 14](../../agentic-ecosystem/index.html#ch14-power)) have replaced
  purchase orders as the supply-chain instrument.
- **Rack power envelopes double per generation — the ecosystem constraint made concrete.**
  Hopper-era 8-GPU racks ~30–40 kW → GB200 NVL72 ~120–130 kW → GB300 132–140 kW nominal (EDP
  peaks 142–155 kW) → Vera Rubin NVL72 156/187/227 kW profiles → Rubin Ultra "Kyber" ~600 kW
  quoted (2025 figure; `unverified` — specs in flux) — all `reported` unless tagged; canonical
  table: [agentic-ecosystem Ch. 10](../../agentic-ecosystem/index.html#ch10-power).
- **Standards cadence is now a dated, observable series.** JEDEC (memory), PCIe SIG, CXL, UEC,
  UALink, OCP (open hardware/rack) and SNIA SFF-TA (MCIO/MXIO cabled server I/O — Ch. 9) set the
  pace; their revision cadence is the leading indicator for the preconditions in Ch. 3–4 — and it
  now has actual dates to plot: UEC Specification 1.0 released
  2025-06-11 (v1.0.2 2026-01-28; v1.1 2026-10-12 — consortium
  [specification history](https://ultraethernet.org/specification-history/), accessed
  2026-12-29); UALink 200G 1.0 ratified 2025-04-08 (200G/lane at 212.5 GT/s signaling, up to
  1,024 accelerators per pod, 800 Gbps per 4-lane station, <4 m copper reach, <1 µs RTT —
  consortium announcement, accessed 2026-12-29).
- **Open vs closed ecosystems trade off.** Closed vertical stacks (one vendor end-to-end) move
  faster but concentrate risk; open consortia move slower but broaden supply.

## Preconditions that must be true

| Path | Preconditions | Status |
|---|---|---|
| Sustained accelerator scaling | Capital + energy supply grow with demand; memory/accelerator supply chain doesn't bottleneck | announced |
| Multi-DC cooperation | Power/land scarcity in single sites; cross-border/siting regulation permits; fabric economics (Ch. 4) | speculative |
| Open scale-up wins share | Consortium specs reach silicon; ≥2 vendors ship; software portability (Ch. 2 kernel generation) | announced |

**2026 observables behind those rows** (each sourced above): capital is committed at GW scale
(OpenAI–AMD, Meta–MI450); energy demand is projected to more than double by 2030 (IEA Base Case)
while queue realization varies 5–10× by market (ERCOT ~7% vs PJM ~49%); open scale-up specs now
exist with dated 1.0 releases (UEC 2025-06-11; UALink 2025-04-08) and the consortium's own
market guidance is that products typically follow a spec by 1–2 years (UALink FAQ) — so the
"specs reach silicon" precondition has a testable clock.

## Co-optimization opportunities

- **Economics ↔ interconnect (Ch. 4):** multi-DC cooperation is an *economic* precondition first
  (power/land), a technical one second (fabric).
- **Standards ↔ ISA convergence (Ch. 2):** consortium specs lower the switching cost that kernel
  generators (Ch. 2) exploit.
- **Economics ↔ memory (Ch. 3):** memory price spikes (+451% DDR5, HBM ASP forecast +121–122%)
  are the supply-chain pressure that makes pooled memory and KV-offload tiers pay — the economic
  layer sets the falsifiable pair's first leg.
- **Economics ↔ applications (Ch. 5):** per-token price ladders and cache-read discounts decide
  which agent workload shapes are affordable to run at fleet scale; cost-per-solved-task is the
  buyer-side mirror of the capital-side allocation game.

## References

- IEA, *Energy and AI* special report (2025-04-10; 415 TWh 2024 → ~945 TWh 2030 Base Case) — https://www.iea.org/reports/energy-and-ai ; electricity data & reporting — https://www.iea.org/
- Open Compute Project — https://www.opencompute.org/
- JEDEC — https://www.jedec.org/
- UEC — https://ultraethernet.org/ (spec history: https://ultraethernet.org/specification-history/) ; UALink — https://www.ualink.org/ (spec: https://ualinkconsortium.org/specification/)
- Facility/grid/capacity-price checklist incl. ERCOT/PJM figures (canonical home): [agentic-ecosystem Ch. 14](../../agentic-ecosystem/index.html#ch14-checklist) ; rack power by generation: [Ch. 10](../../agentic-ecosystem/index.html#ch10-power)
- Token price matrix with fetch dates: [agentomics Ch. 4](../../agentomics/index.html)
- Horizon findings being grounded: [disruptive](../../disruptive/index.html)