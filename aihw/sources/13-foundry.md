# Logic-Cell/Foundry/Physical-Design/Reliability Matrix

Foundry matrix / Table FD.1 — foundry process nodes and logic-cell types

<div class="tablewrap scrollmax freeze-first">
| Foundry | Process Node | Logic Cells | Design Rules | Reliability | AI Hardware Use |
|---|---|---|---|---|---|
| TSMC | N3, N3E, N3X, N2, N2X check | HD, HC, HPC, high-density, low-power | DRC, LVS, ERC, antenna, DFM | NBTI, PBTI, HCI, TDDB, EM, stress migration | NVIDIA, AMD, Google, AWS, Apple |
| Intel Foundry | Intel 4, Intel 3, 18A, 18A-P check | 180 HP, 160 HD, Power Boost W3P check | DRC, LVS, ERC | NBTI, PBTI, HCI, TDDB, EM | Intel Xeon (AMX), future AI accelerators |
| Samsung Foundry | 4LPP, 3GAP, 2GAP check | High-density, low-power | DRC, LVS, ERC | NBTI, PBTI, HCI, TDDB | Exynos, future AI accelerators |
| GlobalFoundries | 12LP, 12LP+, 14LPP check | Low-power, RF, analog | DRC, LVS | NBTI, HCI | Edge AI, IoT, embedded |
| UMC | 14nm, 22nm, 28nm check | Low-power, high-density | DRC, LVS | NBTI, HCI | Edge AI, microcontrollers |
| SMIC | 14nm, 28nm, N+1, N+2 check | Low-power, high-density | DRC, LVS | NBTI, HCI | China AI accelerators (export-controlled) |
</div>
Table FD.1: Foundry process nodes and logic-cell types. Process node names and availability vary by vendor; check current PDK documentation.

## What ships on what node (2026 snapshot)

Node names in Table FD.1 become real silicon only when a product ships on them; the rows below are the 2026 products recorded in this repository's sourced record (all cross-referenced to the canonical home rather than re-derived here):

Foundry / Table FD.2 — node-to-product evidence (2026)

<div class="tablewrap scrollmax freeze-first">
| Node | Product evidence (2026) | Status | Canonical home |
|---|---|---|---|
| Intel 18A | Xeon 6+ "Clearwater Forest" — up to 288 Darkmont E-cores/socket, launched 2026-06-01 (LGA 7529, 12-channel DDR5, 96 PCIe 5.0 lanes + CXL, 330–450 W, 576 MB L3) | shipped | [agentic-ecosystem Ch 11](../agentic-ecosystem/index.html) (rack architecture); 18A yield logged as a watch item in its Ch 23 vendor SWOT |
| TSMC N3 (3 nm) | AWS Graviton5 — 192 Neoverse V3 cores, 4 chiplets, PCIe Gen6, DDR5-8800; GA 2026-06-10 | shipped | [agentic-ecosystem Ch 21](../agentic-ecosystem/index.html) |
| TSMC N2 (2 nm) | AMD EPYC "Venice" (Zen 6) host CPUs for the Helios racks | roadmap / forward-looking | [agentic-ecosystem Ch 23](../agentic-ecosystem/index.html) |
| SMIC N+1 / N+2 | China AI accelerators; procurement constrained by export controls (CRS R48642) and the contested "secure and reliable" list | export-controlled; list membership contested | [gaps register](#gaps) |
</div>
Table FD.2: Node-to-product evidence as of the 2026-12 snapshot. Roadmap rows are forward-looking vendor claims; shipped rows carry launch dates from the cited canonical homes.

## Physical Design and Reliability

- **Logic cells:** NAND, NOR, inverter, buffer, MUX, XOR, XNOR, AOI, OAI, complex gates, latch, flip-flop, scan, multi-bit, retention, always-on, clock, isolation, level shifter, power switch, filler, tap, IO, analog, macro, custom.
- **Process corners:** PVT (Process, Voltage, Temperature); FF, TT, SS, FS, SF, FFG, SSG corners; margin and variation analysis.
- **Design for manufacturing (DFM):** DRC (Design Rule Check), LVS (Layout vs. Schematic), ERC (Electrical Rule Check), antenna, hold, setup, slew, fanout, timing, IR drop, EM (electromigration) signoff.
- **Yield learning:** D0 (defect density), killer defects, random vs. systematic defects, clustered vs. spatial patterns, particle contamination, lithography, etch, CMP, metal, via, contact, implant, alignment, overlay, CD (critical dimension), yield ramp, scrap, rework, KGD (known good die), FT (final test), WS (wafer sort), burn-in, screens, DFT (design for test), ATPG (automatic test pattern generation), scan, BIST (built-in self-test), test coverage, test escape, DPPM (defects per million parts), PPM, FIT (failures in time), MTBF, MTTF, MTTR, RMA, FRU (field replaceable unit), replacement, field return, errata, stepping, incident.
- **Aging and reliability:** NBTI (Negative Bias Temperature Instability), PBTI (Positive Bias Temperature Instability), HCI (Hot Carrier Injection), TDDB (Time-Dependent Dielectric Breakdown), stress migration, thermal cycling, SRAM soft errors, hard errors, SEU (Single-Event Upset), SET (Single-Event Transient), SER (Soft Error Rate), SDC (Silent Data Corruption), poison, Xid, MCE (Machine Check Exception), CPER (Common Platform Error Record), RAS (Reliability, Availability, Serviceability), ECC, scrub, checkpoint, restore, accuracy, replay, reset, recovery.

## Yield, aging, and the cost of a node

Foundry choices bound what architectures are buildable at volume, and the yield arithmetic is where that becomes cost. The [thermal chapter](#thermal) carries the yield infographic (Poisson approximation Y ≈ exp(−D0·A); reticle field ≈858 mm²; chiplets trade yield risk for interposer/package cost and cross-die latency), and the [HBM wafer-tax chapter](#hbm-wafer-tax) records the measured yield side: TrendForce estimates HBM core dies 35–45% larger than same-capacity DDR5 with 20–30% lower yield including TSV packaging, and stacked-die yield multiplies as Y<sub>base</sub> × (Y<sub>KGD</sub> × Y<sub>bond</sub>)<sup>n</sup>. Aging mechanisms in the bullet list above (NBTI/PBTI/HCI/TDDB/EM) are what process-corner margins (FF/TT/SS) exist to cover over years of field life; SDC and RAS rows connect them to the reliability tooling in the [performance-counters chapter](#perf-counters) (MCE/CPER, ECC, scrub).

<div class="takeaways"><strong>Takeaways — Logic-Cell/Foundry/Physical-Design</strong>

- Foundry and physical-design limits (reticle, yield, density) bound what architectures are buildable at volume.
- Reliability rows connect logic choices to field behavior and qualification cost.
- Separate demonstrated silicon facts from roadmap claims — Table FD.2 keeps shipped and roadmap rows distinct, with canonical-home citations.
</div>