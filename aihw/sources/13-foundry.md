# Logic-Cell/Foundry/Physical-Design/Reliability Matrix
      
      <div class="tablewrap scrollmax freeze-first">| Foundry | Process Node | Logic Cells | Design Rules | Reliability | AI Hardware Use |
|---|---|---|---|---|---|
| TSMC | N3, N3E, N3X, N2, N2X check | HD, HC, HPC, high-density, low-power | DRC, LVS, ERC, antenna, DFM | NBTI, PBTI, HCI, TDDB, EM, stress migration | NVIDIA, AMD, Google, AWS, Apple |
| Intel Foundry | Intel 4, Intel 3, 18A, 18A-P check | 180 HP, 160 HD, Power Boost W3P check | DRC, LVS, ERC | NBTI, PBTI, HCI, TDDB, EM | Intel Xeon (AMX), future AI accelerators |
| Samsung Foundry | 4LPP, 3GAP, 2GAP check | High-density, low-power | DRC, LVS, ERC | NBTI, PBTI, HCI, TDDB | Exynos, future AI accelerators |
| GlobalFoundries | 12LP, 12LP+, 14LPP check | Low-power, RF, analog | DRC, LVS | NBTI, HCI | Edge AI, IoT, embedded |
| UMC | 14nm, 22nm, 28nm check | Low-power, high-density | DRC, LVS | NBTI, HCI | Edge AI, microcontrollers |
| SMIC | 14nm, 28nm, N+1, N+2 check | Low-power, high-density | DRC, LVS | NBTI, HCI | China AI accelerators (export-controlled) |</div>
      Table FD.1: Foundry process nodes and logic-cell types. Process node names and availability vary by vendor; check current PDK documentation.

      ## Physical Design and Reliability
      
        - **Logic cells:** NAND, NOR, inverter, buffer, MUX, XOR, XNOR, AOI, OAI, complex gates, latch, flip-flop, scan, multi-bit, retention, always-on, clock, isolation, level shifter, power switch, filler, tap, IO, analog, macro, custom.
        - **Process corners:** PVT (Process, Voltage, Temperature); FF, TT, SS, FS, SF, FFG, SSG corners; margin and variation analysis.
        - **Design for manufacturing (DFM):** DRC (Design Rule Check), LVS (Layout vs. Schematic), ERC (Electrical Rule Check), antenna, hold, setup, slew, fanout, timing, IR drop, EM (electromigration) signoff.
        - **Yield learning:** D0 (defect density), killer defects, random vs. systematic defects, clustered vs. spatial patterns, particle contamination, lithography, etch, CMP, metal, via, contact, implant, alignment, overlay, CD (critical dimension), yield ramp, scrap, rework, KGD (known good die), FT (final test), WS (wafer sort), burn-in, screens, DFT (design for test), ATPG (automatic test pattern generation), scan, BIST (built-in self-test), test coverage, test escape, DPPM (defects per million parts), PPM, FIT (failures in time), MTBF, MTTF, MTTR, RMA, FRU (field replaceable unit), replacement, field return, errata, stepping, incident.
        - **Aging and reliability:** NBTI (Negative Bias Temperature Instability), PBTI (Positive Bias Temperature Instability), HCI (Hot Carrier Injection), TDDB (Time-Dependent Dielectric Breakdown), stress migration, thermal cycling, SRAM soft errors, hard errors, SEU (Single-Event Upset), SET (Single-Event Transient), SER (Soft Error Rate), SDC (Silent Data Corruption), poison, Xid, MCE (Machine Check Exception), CPER (Common Platform Error Record), RAS (Reliability, Availability, Serviceability), ECC, scrub, checkpoint, restore, accuracy, replay, reset, recovery.
