# Quantum computing vs cryptography, and quantum's pull on traditional logic fabs

**Problem statement.** Two clocks run at different speeds: the cryptanalytic clock (when a fault-tolerant machine breaks RSA/ECC, and whether AI-assisted cryptanalysis arrives first) and the industrial clock (what quantum computing actually does to traditional logic fabs). 2026 moved the cryptanalytic clock repeatedly — resource estimates for RSA-2048 fell from 1,432 logical qubits (Gidney 2025) to 1,200 (Alice & Bob "Shor Cuts", Dec 19 2026) — while migration clocks (NIST IR 8547, final Oct 27 2026) set the defensive deadlines. The industrial clock is quieter: quantum adds demand to classical fabs (cryo-CMOS control, SFQ control) rather than replacing them. This chapter records both clocks with sources and states what would move each.

## How it works (mechanism, quantified)

**The cryptanalytic clock.** Shor's algorithm breaks RSA and elliptic curves given a fault-tolerant machine; the open question is the resource point, and 2026 kept lowering it. Elliptic curves are cheaper than RSA: Google Quantum AI (Mar 2026) estimated <500k physical qubits for a 256-bit EC key; a Dec 16 2026 pair of preprints (Tsinghua; Ruhr-Bochum) published *classical* attacks that shrink P-256/Curve25519 margins (not yet practical, per Fraunhofer AISEC's Dec 17 2026 read). On Dec 2 2026 the NSA told national-security-system operators to accelerate PQC immediately after AI companies disclosed discoveries affecting cryptography in use today; NIST's Dec 3 2026 statement urged re-evaluating how long vulnerable schemes stay adequate. Harvest-now-decrypt-later is treated as real by Europol (Oct 2026 report): encrypted data collected today is decryptable later; hybrid classical+PQC key exchange is the interim posture.

**Resource trajectory (RSA-2048, logical resources):**

| Estimate | Logical qubits | Toffoli/shot | Shots | Source |
|---|---|---|---|---|
| Gidney 2025 baseline | 1,432 | 713M | 9.2 | Gidney (2025) |
| Shor Cuts time-efficient | 1,388 | 690M | 8.03 | Alice & Bob, Dec 19 2026 |
| Shor Cuts space-efficient | 1,200 | 540M | 44.4 | Alice & Bob, Dec 19 2026 |
| Nov 2026 preprints | ~2,400–3,000 | <1B total | — | via PQCSmith scorecard |
| Heterogeneous accounting | 381k physical, 9.2 d | — | — | IOPscience, Nov 2 2026 |
| qLDPC memory variant | 190k physical, <10 d | — | — | IOPscience, Nov 2 2026 |

**The hardware clock (2026 milestones).** Quantinuum Helios: 99.9995% logical fidelity (5 errors per million operations, Oct 19 2026) and the first universal fault-tolerant logical computation guided by real-time GPU decoding (Dec 2 2026; per-layer logical error 10.79% → 0.719%, ~15×). IBM+UChicago: 70 logical qubits, 2,415 logical two-qubit ops, quantum-advantage-class sampling in ~15 minutes (Jul 30 2026); IBM Nighthawk r2: 120 qubits, 7,500+ step runs, two-chip linkage at 99% (Nov 2026). Google Willow magic-state cultivation: 99.99% fidelity at ~40× fewer errors (Science, Oct 15 2026); USTC superconducting 107-qubit logical CNOT arrays (Science, Dec 3 2026). Infleqtion: 30 logical qubits from 80 atoms (Sep 2026). No machine is near any RSA-breaking point above; the trajectory is the signal.

**Migration clocks (defensive side).** NIST IR 8547 (final, Oct 27 2026): quantum-vulnerable schemes at ≥112-bit security deprecated after 2030, disallowed after 2035; federal high-impact systems migrate key establishment by Dec 31 2030 and signatures by Dec 31 2031 (EO 14412, Jun 2026, accelerated NSM-10's 2035). UK NCSC: discovery 2028, priority migration 2031, complete 2035. EU: high-risk use cases by 2030. Singapore CSA: CII by end-2031, others 2035. Germany BSI: RSA ≥3000-bit key exchange hybrid-only after 2031, signatures after 2035. Hadamard's Dec 2026 tracker of 252 projects: 57 PQC on by default, 32 opt-in, 75 in progress, 60 planned, 28 nothing announced.

## Quantum's pull on traditional logic fabs

**Cryo-CMOS control rides CMOS foundries.** Spin-qubit control is explicitly CMOS-compatible (Nature Reviews Electrical Engineering, Apr 2026): Intel's Horse Ridge II runs at 4 K on a 22 nm FinFET process, with the mK-stage Pando Tree companion fanning out to 64 qubit terminals; a Nature benchmark (Jun 2025) showed mK cryo-CMOS controlling MOS spin qubits with ~100k transistors in a chiplet-style integration; imec demonstrated a 28 nm bulk cryo-CMOS multiplexer at 10 mK (0.6 µW static) driving superconducting qubits at >99.9% single-qubit fidelity. The wiring bottleneck is the driver: one room-temperature cable per qubit cannot reach thousands of qubits, so control moves into the cryostat — and those control chips are fabbed on *traditional* logic processes (GlobalFoundries 22 nm platforms; 300 mm lines used by Quantum Motion and Diraq; SemiQon's SOI flow at VTT). UKRI's cryo-PDK project exists precisely to let quantum companies use foundries via the fabless model.

**Superconducting control adds process modules, not new fabs.** SkyWater + QuamCore (Nov 6 2025) co-develop Single Flux Quantum digital control on SkyWater's superconducting process modules (multi-million-dollar contract, 1M-qubit target) — foundry capacity extended with cryogenic process modules rather than replaced.

**Classical demand grows alongside.** Real-time error-correction decoding is GPU work (Quantinuum's Dec 2 2026 result used GPU decoding); PQC migration is a classical compute program (key exchange with larger keys, TLS handshake overhead, crypto-agility inventory); national computing centres (e.g. Fujitsu/RIKEN's 256-qubit machine, 1,000-qubit target FY2026) widen cryogenic-control procurement as qubit counts cross the thousand mark.

**Net effect on logic fabs:** quantum computing is a *demand addition* (cryo-CMOS control dies, SFQ process modules, test/metrology for cryogenic operation), not a substitution: the qubits themselves live in specialized processes (superconducting, trapped-ion, spin), while their control and readout ride CMOS foundry capacity and advanced packaging.

## Gaps and open questions

- Resource-estimate provenance: vendor circuit simulations (Iceberg Pinnacle 1.2, Oct 22 2026) are not independent reproductions; treat as reported until third-party re-run.
- The classical-attack result on ECC (Dec 16 2026) is unreviewed; its practical reach is unknown.
- Cryo-CMOS volumes are pre-production; foundry bookings are not public at scale.

## Takeaways

- The crypto deadline is set by migration clocks and HNDL, not by qubit counts: NIST/NCSC/EU deadlines (2030–2035) are the actionable dates; the resource trajectory tells you the risk window is open now for long-lived secrets.
- Elliptic curves are the cheap break for a fault-tolerant machine *and* the first to feel classical cryptanalysis pressure — hybrid migration is the interim answer.
- Quantum's fabs impact is additive demand (control electronics), concentrated in mature CMOS nodes (22–28 nm class) and specialty process modules, not in leading-edge logic.

## Cross-links

- `appendix/16-quantum-computing.md`: qubit intuition, error-correction milestones, problem shapes (moved out of the academy overview track).
- `academy/sources/16-quantum-computing.md`: the brief overview stub pointing here.
- `isagent` ch17: ISA feature gaps (isolation/TEE classes) — the classical containment side of the same trust question.
- `disruptive` ch26: isolation substrate vs agent-security benchmarks (gVisor/UML), the containment-depth analogue of migration depth.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | NIST IR 8547, Transition to Post-Quantum Cryptography Standards (final, Oct 27 2026) — https://nvlpubs.nist.gov/nistpubs/ir/2026/NIST.IR.8547.pdf | standards | deprecation/disallow dates; federal 2030/2031 |
| 2 | NIST: Report provides guidelines for transition to PQC (Oct 27 2026) — https://www.nist.gov/news-events/news/2026/10/nist-report-provides-guidelines-transition-post-quantum-cryptography | standards | EO 14412 acceleration; NSM-10 2035 |
| 3 | NIST statement on implications of recent cryptographic research (Dec 3 2026) — https://www.nist.gov/pqc/nist-statement-implications-recent-research-cryptographic-security | standards | accelerate PQC; re-evaluate adequacy projections |
| 4 | Fraunhofer AISEC: Developments in PQC (Dec 17 2026) — https://www.aisec.fraunhofer.de/en/spotlights/Competence-Center-PQC/developments-in-pqc.html | analyst | Dec 16 2026 classical ECC attacks; migration advice |
| 5 | Hadamard post-quantum migration tracker (Dec 2026) — https://hadamard.com/post-quantum-tracker | aggregator | 252-project migration status; RSA/ECC rows |
| 6 | Europol: Harvest now, decrypt later (Oct 2026) — https://www.europol.europa.eu/cms/sites/default/files/documents/Harvest-now-decrypt-later.pdf | law-enforcement | HNDL threat real; hybrid key exchange interim |
| 7 | UK NCSC: Timelines for migration to PQC — https://ncsc.gov.uk/guidance/pqc-migration-timelines | standards | 2028/2031/2035 milestones |
| 8 | CSA Singapore advisory AD-2026-020 (Dec 4 2026) — https://www.csa.gov.sg/alerts-and-advisories/advisories/ad-2026-020 | gov | CII 2031 / others 2035 |
| 9 | Quantinuum: error-correction world record (Oct 19 2026) + real-time GPU decoding FT computation (Dec 2 2026) — https://www.quantinuum.com/press-releases/quantinuum-demonstrates-first-fault-tolerant-quantum-computation-enabled-by-real-time-gpu-decoding | vendor | 99.9995% logical fidelity; 10.79%→0.719% per layer |
| 10 | IBM+UChicago: quantum advantage on logical circuits (Jul 30 2026) — https://newsroom.ibm.com/2026-07-30-ibm-and-the-university-of-chicago-demonstrate-quantum-advantage,-establishing-trusted-quantum-computation-on-logical-circuits | vendor | 70 logical qubits; 2,415 logical 2q ops |
| 11 | Science: superconducting qubits reach milestone (Dec 3 2026) — https://www.science.org/content/article/quantum-computers-made-superconducting-qubits-reach-milestone | press | USTC 107-qubit logical CNOT arrays |
| 13 | Alice & Bob "Shor Cuts" (Dec 19 2026) via Quantum Computing Report — https://quantumcomputingreport.com/alice-bobs-shor-cuts-paper-trims-logical-qubits-toffoli-gates-and-shots-for-factoring-rsa-2048 | press | 1,200/1,388 logical qubit variants |
| 14 | Iceberg Quantum Pinnacle 1.2 (Oct 22 2026) — https://www.iceberg-quantum.com/blog/releases/pinnacle-1-2 | vendor | circuit-level RSA-2048 feasibility claim |
| 18 | imec: upscaling Si spin and superconducting quantum technologies — https://www.imec-int.com/en/articles/progress-upscaling-si-spin-and-superconducting-based-quantum-technologies | vendor | 28 nm cryo-CMOS multiplexer at 10 mK |
| 20 | UKRI GTR: cryo-CMOS PDK project — https://gtr.ukri.org/find-research-and-innovation/project/837d78e4-df2b-4648-8469-2904153bdbbf | funding | cryo-PDKs; fabless quantum model |
| 21 | Emergen Research: cryo-CMOS market (Dec 3 2026) — https://www.emergenresearch.com/industry-report/cryo-cmos-market | market | wiring bottleneck; Horse Ridge II 22 nm FinFET; Fujitsu/RIKEN 256→1,000 qubits |

### Paywalled

*Full text requires a subscription or payment; kept here for provenance (moved 2027-01-01).*

| # | Reference | Type | What it supports |
|---|---|---|---|
| 12 | IOPscience: heterogeneous architectures reduce physical qubit requirements (Nov 2 2026) — https://iopscience.iop.org/article/10.1088/1367-2630/aeb71b | paper | RSA-2048 = 381k physical qubits / 9.2 d; qLDPC 190k |
| 15 | Nature Reviews Electrical Engineering: CMOS compatibility of semiconductor spin qubits (Apr 2026) — https://www.nature.com/articles/s44287-026-00283-w | paper | spin-qubit/CMOS foundry compatibility |
| 16 | Nature: spin-qubit control with mK CMOS chip (Jun 2025) — https://www.nature.com/articles/s41586-025-09157-x | paper | ~100k-transistor cryo-CMOS control |
| 17 | Nature: CMOS-based cryogenic control of silicon quantum circuits (2021) — https://www.nature.com/articles/s41586-021-03469-4 | paper | 3 K control chip, 99.99% fidelity |

### Archive

*Dated material (2025 and earlier), superseded but still online (moved 2027-01-01).*

| # | Reference | Type | What it supports |
|---|---|---|---|
| 19 | SkyWater + QuamCore SFQ controller collaboration (Nov 6 2025) — https://www.skywatertechnology.com/skywater-technology-and-quamcore-announce-collaboration-to-fabricate-digital-superconducting-controller-for-scalable-quantum-computing | vendor | SFQ process modules on foundry capacity |

