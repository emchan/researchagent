# aihw — progress log

Running checkpoint of research facts for `findings-qwen4-35b-a3b.html` (README: "Write a descriptive,
source-grounded research article in findings-MODELNAME.html"). Snapshot date: 2026-12-08. All web
sources accessed 2026-12-08 unless noted. Tags: `reported` / `estimate` / `unverified`.

## Deliverable status

| Deliverable | Status | Evidence |
|---|---|---|
| `findings-qwen4-35b-a3b.html` | **complete** | 130 KB (writer subagent, 2026-12-09); Playwright render check: 0 console/page errors, 0 missing anchors; 18 sections; 19 tables; interactive 9-node archetype SVG concept map; evidence chips; live search; attribution + AI disclaimer; ISA-reference links verified live (CDNA5 PDF, AMX 319433-061, Arm 109246, Trainium2 doc) with failures marked unverified |

## Fact base

### NVIDIA
- **Vera Rubin NVL144**: volume production 2026 per supply-chain reports (techpowerup.com/342049:
  144 Rubin GPUs w/ HBM4, 88-core Vera CPUs, ConnectX-9, NVLink6). datacenterdynamics: 3.6 EF FP4
  inference, 1.2 EF FP8 training, ~3.3x GB300 NVL72; rack figures 13 TB/s HBM4 bandwidth aggregate,
  75 TB "fast memory", 260 TB/s NVLink6, 28.8 TB/s CX9 — `reported`.
- Rubin GPU die annotation (techpowerup.com/350947): 288 GB HBM4 via 12-high stacks; HBM4 up to
  22 TB/s peak per GPU, 2.8x HBM3E generation.
- **Spec revision reports**: HBM4 pin speed drop 11.7→9.6 Gbps and NVLink changes claimed on
  Instagram (spheron.network blog + instagram De_xJoUHCFX) — `unverified`, single-source social.
- **Rubin CPX**: pulled from public roadmap March 2026; unconfirmed Sept 2026 report of 168 GB HBM4
  redesign targeting Q1 2027 (spheron.network) — `unverified`.
- HBM4 suppliers: Micron 36GB 12-high HVM >11 Gb/s/pin, >2.8 TB/s per stack, 20% better power
  efficiency vs HBM3E (electronicsweekly 2026-03; globenewswire); Samsung commercial HBM4 shipments
  Feb 2026 at 11.7 Gbps scalable to 13, 3.3 TB/s per stack = 2.7x HBM3E (news.samsung.com);
  SK Hynix claims 40% power-efficiency improvement at 10 Gbps (siliconanalysts).
- HBM4 interface doubles to 2,048 bits/stack (semiconductorx.com); JEDEC headline up to 8 Gb/s/pin,
  2 TB/s per stack; vendors exceed (mlq.ai glossary). Market share Q2 2026 by revenue: SK Hynix 50%,
  Samsung 33%, Micron 18% (Counterpoint via siliconanalysts); earlier Q2 2025: SK 62%, Samsung 17%,
  Micron 21% (patsnap) — note the two different vintages.
- Samsung 2027 HBM sold out; HBM4 sales up 3x (shattered.io) — `reported`.

### AMD
- **MI400 series + Helios rack launched July 23, 2026** (Advancing AI): Helios = 72x MI455X + 18
  Venice EPYC CPUs per rack, 31 TB HBM4, up to ~2.9–3 EF FP4 (nowosci.ai says 3 EF; amd.com says
  memory up to 31TB @ 23.3 TB/s), Pensando front-end + scale-up + scale-out networking (nand-research,
  fierce-network, blofin). Shipments began end of Q3 2026, ramping Q4 (fierce-network; AMD newsroom:
  Helios online through deployment partners starting H2 2026).
- OpenAI 6 GW AMD GPU deal announced Oct 6, 2025 (newsroom.amd.com AAI update); Meta 6 GW custom
  MI450; Anthropic up to 2 GW — `reported`. ainvest.com (2612): "Helios ramp is real, order book
  thinner than it looks" — skepticism source.
- Hot Chips 2026: AMD showed MI400 Helios rack architecture in detail (reddit r/NewMaxx thread —
  secondary; find official HC agenda if possible).
- MI455X = CDNA "gfx950"-class; AgentKernelArena repo references gfx942/gfx1201 defaults +
  mi355x-runtime docs (github.com/AMD-AGI/AgentKernelArena docs/reference/mi355x-runtime.md).

### Google TPU
- **Ironwood (7th gen)**: 192 GiB HBM ~7.37 TB/s per chip (vlsi.kr: 6x the 32 GB predecessor);
  2 TensorCores (four 256x256 MXU arrays for BF16, scaled from two 128x128 in TPU v2 — Ironwood IEEE
  Micro paper arXiv 2606.15870), 4 SparseCores, 6 ICI links @ 200 GB/s, pods up to 9,216 chips
  (~1,769 TB HBM per pod), 2,307 TFLOPS BF16 / 4,614 TFLOPS FP8 per chip (mlq.ai); dual-chiplet
  design (labo-llm.fr); two liquid-cooled sizes: 256-chip and 9,216-chip configs
  (datacenterdynamics). Pricing: $12/chip-hr on-demand us-central1, $8.40 1-yr, $5.40 3-yr
  (aibusinessweekly) — `reported`.
- TPU model design guide: developers.googleblog.com/tpu-model-design-considerations-and-optimization-guide.

### AWS
- **Trainium3**: 144 GB HBM3e, 4.9 TB/s bandwidth, 2.52 PFLOPS MXFP8/MXFP4 per chip
  (builder.aws.com top-tier chip comparison; acecloud.ai) — `reported`.

### Alternative / dataflow / in-memory
- **Groq acquired for ~$20B** (newsletter.chipstrat.com "The Next Trillion-Dollar Chip Company";
  tensorverify PROGRESS + agentic-ecosystem research partial say announced ~Dec 2025/Jan 2026 with
  reported DOJ antitrust probe Sept 2026 — mark `reported`/`unverified` until primary confirm).
  Groq LPU: SRAM-only, deterministic scheduling, functional slicing (mlq.ai, juansync7).
- **Cerebras IPO'd to $40B+ market cap** (chipstrat); 2026 registration statement discloses a
  **750 MW inference agreement** (arXiv 2610.07094 intro); wafer-scale: tens of GB SRAM per wafer,
  "350x SRAM capacity, 5,400x memory bandwidth" claims (news.sulat.com — vendor-flavored).
- **SambaNova** SN40L RDU three-tier memory: 520 MiB on-chip PMU SRAM + 64 GiB co-packaged HBM +
  up to 1.5 TiB DDR DRAM (mlq.ai) — `reported`.
- **d-Matrix Corsair**: digital in-memory compute (DIMC), SRAM + LPDDR5X; $275M raised at $2B
  valuation; Corsair in full production since June 2026; bought GigaIO (tensorcore.si) — `reported`.
- Tenstorrent (Grayskull/Wormhole/Blackhole, Tensix, TT-Metalium), Etched, Positron, Rebellions,
  FuriosaAI sell on-prem systems (katonic.ai, tensorcore.si) — catalog-level, tag per claim.

### China
- China's first "secure and reliable" procurement list inclusion of AI chips: nine domestic options
  added; Tom's Hardware names Hygon, Iluvatar CoreX, MetaX, Moore Threads; Cambricon and Baidu
  Kunlunxin NOT on the list (tomshardware.com; scmp.com) — `reported`. presenc.ai claims list
  includes Huawei + Cambricon and excludes NVIDIA — conflicts with Tom's; note discrepancy.
- Huawei ~75% of China AI chip production; Ascend 910C ~60% of H100 inference performance
  (facebook.com/asiaonecom post — `unverified`, secondary).
- CRS R48642 (congress.gov): US guidance that any use of Huawei Ascend chips violates export
  controls — `reported` (government source).
- siliconanalysts.com: "Export controls restructured China's chip ambitions rather than slowing
  them" — analysis, tag `estimate`/opinion.

### EU AI Act (deployment/compliance context)
- GPAI obligations + Commission/AI Office enforcement powers apply from **2026-08-02**
  (digital-strategy.ec.europa.eu; taylorwessing.com; ec presscorner IP_26_1714 of 2026-07-31).
- Fines: GPAI breaches up to €15M or 3% worldwide turnover; prohibited-practice tier higher
  (digital-strategy enforcement page). Transitional: models on market before 2026-08-02 comply by
  2027-08-02 (Art 111(3)). Member-state regulatory sandboxes required by 2026-08-02 (Art 57).
  Article 50 transparency (synthetic content) from 2026-08-02.

### Hyperscaler capex 2026 (deployment context)
- Combined 2026 guidance ~$700–828B: Fortune (2026-10-31): Amazon ~$220B, Alphabet up to $205B,
  Microsoft ~$170B (cut on third-party DC delays), Meta up to $145B, SpaceX up to $88B; ~$1T market
  value erased on fears (fortune.com). GPU Smith PDF: $700–750B; datacentres.com: $720–745B;
  walnutinvest: ~$730B, Q2 leaders Amazon $77.3B, Alphabet $51.4B, Microsoft $39.4B, Meta $33.9B;
  io-fund: H1 2026 actual $301B across the four. — all `reported`, ranges differ by scope.

## Fact base (additions 2026-12-08, batch 2)

### Z-Angle Memory (ZAM) — Intel + SAIMEMORY (SoftBank subsidiary)
- Collaboration agreement signed **2026-02-02/03** to commercialize Z-Angle Memory: vertically
  stacked DRAM modules (orthogonal to substrate, "Z-direction"), positioned to compete with HBM
  (saimemory.co.jp press release 20260203_01; hpcwire 2026-02-05; tomshardware; trendforce
  2026-02-11; pcmag) — `reported`.
- Prototype demoed at Intel Japan event: 9-layer stacked design (eight DRAM stacks per unit per
  wccftech); claims 2–3x capacity, greater bandwidth, ~half power vs HBM (tomshardware/wccftech —
  vendor-flavored, tag `reported`, not independently verified).
- Status per VLSI Korea museum: **prototype targeted FY2027, commercialization FY2029**; NOT in
  mass production (museum.vlsi.kr) — consistent with aihw README's "not shipping" posture.
- TechInsights: announcements provide no technical details; likely both horizontal and vertical
  stacking initially — tag the cell/protocol details `unverified` until silicon specs exist.
- ZAM ≠ Linux zram/Z-RAM (README master table distinction holds).

### CXL — 2026 deployment status
- **Meta Vistara**: production CXL memory tier reusing retired DDR4; Type-3 expander, CXL 2.0/1.1
  behind PCIe Gen5 x16 (wired x8), two independent 72-bit DDR4 channels up to 3200 MT/s
  (siliconandsystems.com) — `reported`; the documented production case per deployment ledger
  (blog.digitalelectronics.co.in 2026-11).
- Alibaba PolarDB on CXL 2.0 switch = nearest commercial pooling deployment (same ledger) — `reported`.
- **Marvell Structera S 20256** CXL 2.0 switch in production; **S 30260** announced OFC 2026,
  sampling from calendar Q3 2026 (marvell.com newsroom; cloudrps.com) — `reported`.
- **Montage Technology** CXL 3.2 MXC chip "industry-first trial production" press release
  2026-07-31 (montage-tech.com) — `reported`.
- CXL 3.1 silicon sampling from Samsung/Micron/SK hynix in 2026; volume pooled-memory sleds 2027
  (zhongxindata.hk) — `reported` secondary.
- Equilibria (arXiv 2602.08800): fair multi-tenant CXL memory tiering evaluation on CXL 2.0 Type 3
  devices with recycled DDR4 — research.
- Sourcing note: Type 3 modules remain hyperscaler-allocated through 2026; open-market limited to
  evaluation (cosolvic.com) — `reported` secondary.

### 1-bit / ternary compute (BitNet and successors)
- microsoft/BitNet official inference framework: optimized kernels for **fast, lossless 1.58-bit
  (ternary {-1,0,+1} weights) inference on CPU**; NPU/GPU support described as "coming" in README
  history (github.com/microsoft/BitNet) — `reported`; the aihw README's weight-only-vs-full-binary
  distinction matters here: BitNet b1.58 = ternary **weights**, 8-bit activations in the original setup.
- Research accelerators: lookup-table-based 1.58-bit accelerator hardware exploration
  (arXiv 2604.25183); **BitAcc** end-to-end processing-near-memory BitNet decoding accelerator
  (arXiv 2612.09494) — PIM for ternary decode at batch size 1 on user machines — `research`.
- HiNa-MoE (arXiv 2610.05123): non-intrusive MoE inference on CPUs with matrix engines (AMX/SME) —
  evidence CPU matrix engines are being used for MoE, not just dense GEMM.

### CPU matrix engines 2026
- **Intel Diamond Rapids** (2027 Xeon, shown at Hot Chips 2026): up to 256 P-cores/socket, 1.6 TB/s
  memory bandwidth target, 1.28 GB cache; 16-channel DDR5 transition (servethehome; storagereview;
  axautikgroupllc) — `reported`.
- **Xeon 6+ (Clearwater Forest / Granite Rapids class)**: AMX + QAT + vRAN Boost for telecom/cloud/edge
  AI (datacenterdynamics); Microsoft–Intel Azure collaboration on advanced packaging + Xeon + memory
  efficiency (intel.com newsroom).
- **CUTEv2** (arXiv 2604.11615): unified configurable matrix extension across CPU architectures —
  names Intel AMX, Arm SME, IBM MMA, RISC-V proposals — evidence of a cross-vendor matrix-extension
  convergence trend (relevant to tensorverify cross-hardware applicability).
- Arm SME/SME2: support.arm.com documentation 109246 (per tensorverify README ISA references);
  HiNa-MoE confirms SME shipping in production silicon classes.

## Open questions / to verify


- [ ] Groq acquisition primary confirmation (NVIDIA newsroom?) + DOJ probe status.
- [ ] Rubin spec-cut claims (social single-source) — find primary or leave `unverified`.
- [ ] China procurement list membership discrepancy (Cambricon in/out).
- [ ] MI455X CDNA generation label + official ISA doc revision (tensorverify has CDNA5 ISA PDF link).
- [ ] Z-Angle Memory (Intel + SAIMEMORY) status per aihw README master table — needs its own check.

## Corrections 2026-12-09/10 — CDNA5 WMMA/MFMA + wave32

User flagged CDNA5 matrix-instruction naming. Verified against the official "CDNA5" ISA PDF
(832 pp): the doc defines the **WMMA** family (`V_WMMA_*`, 16x16x{4,32,64,128}; sparse
`V_SWMMAC_*`) and contains **zero** MFMA instructions; it states the device supports **only
wave32**. Fixed matrix-engine table: "AMD MI300X (CDNA3) Matrix cores (WMMA)" → **MFMA**
(CDNA3 = V_MFMA_*, wave64 — consistent with vLLM source mfma_f32_16x16x16f16), and added the
missing **AMD CDNA5 (MI455X / gfx1250)** row (WMMA, block-scaled FP8/BF8/FP6/BF6/FP4, wave32).
gfx1250=CDNA5=MI455X confirmed externally (Phoronix/SemiAnalysis/pantheonsim); the ISA doc itself
uses "CDNA5" (866x) and never "gfx1250" (0x).

## 2026-12-11 — reference added: AMD ROCm Programming Guide (handbook v10.2.0)

Added to README ROCm + optimization references: AMD ROCm Programming Guide
(https://rocm-handbook.amd.com/projects/amd-rocm-programming-guide/en/latest, v10.2.0;
source ROCm/amd-rocm-programming-guide) — HIP programming model, kernel programming,
runtime API memory management/async/graphs/cooperative groups/multi-device, tutorials.
Note filed: older HIP docs-6.3.0 unified-memory citation in this README should be
rechecked against the current handbook version before version-specific claims.
Cross-noted in hwaccel drivers.md (AMD ROCm/HIP) and tensorverify ISA References.

## 2026-12-11 — reference added: QEMU CXL device emulation docs

Added to README CXL references: QEMU CXL emulation
(https://www.qemu.org/docs/master/system/devices/cxl.html; master docs, accessed
2026-12-11) — CXL 2.0+ host bridges/root ports/switches/Type 1-3 devices, CFMW/HDM
interleaving, example topologies; scope single-host functional emulation (no coherency
protocol/fabric management), so testbed reference only. Cross-noted in hwaccel
drivers.md (UVM/HMM section) and agentic-ecosystem Ch 12 memory tiers.

## 2026-12-11 — coverage added: AMD gfx1103 + NVIDIA RTX 3060

Per user request, verified both were absent from this README (gfx1103: 0 hits; RTX 3060/
GA106/sm_86: generic Ampere mentions only, no SKU) and added:
- `gfx1103` in the AMD target-name enumeration: RDNA 3 Phoenix/Hawk Point iGPU
  (Radeon 780M/760M/740M, 12/8/4 CU — per AMD ROCm GPU specifications table, which lists
  gfx1103 under RDNA3); historically HSA_OVERRIDE_GFX_VERSION -> gfx1102 mapping,
  official ROCm support reported from ROCm 7.13 TP (`check` current support matrix).
- RTX 3060 in the step-3 NVIDIA inventory: Ampere GA106, CC 8.6/sm_86, 28 SM /
  3,584 CUDA cores, 112 3rd-gen tensor cores, 12 GB GDDR6 192-bit/360 GB/s launch SKU
  (`check`), later 8 GB 128-bit variant (`check`).
No other files changed (isagent/tensorverify inherit via family-level coverage).

## 2026-12-12T00:00:00Z — isagent back-link (additive)
- Added an isagent entry to README.md "Related repositories" (additive; no existing content
  changed): aihw remains canonical for the hardware mechanisms behind the ISAs isagent describes
  (memory ordering, coherence, cache/LDS/HBM hierarchies, packaging); isagent cheat sheets link
  here for the silicon-level treatment instead of restating it.
- Back-link: isagent report published at ../isagent/index.html (isagent-qwen4-35B-A3B-2026-12-12.html).
- 2026-12-22 (host): added neural-branch-prediction section (NVIDIA Vera/Olympus claims +
  workload-fit table + hybrid TAGE+neural pattern + sources) to index.html and
  findings mirror; agentic-ecosystem Ch 20 gains harness-containerization census table.

## 2026-12-23 (host): interconnect signalling topic added
- aihw/README.md topic 26: signalling ladder (NRZ/PAM4/PAM6/coherent/forwarded-clock),
  baud↔bit-rate↔Nyquist math (25G NRZ ≈25.8 GBd → 50G PAM4 ≈26.6 → 100G PAM4 ≈53.1 →
  224G-class 106.25 GBd = 200 Gb/s payload/lane), per-interconnect table (NVLink 1–6 incl.
  C2C single-ended 9-wire 40 Gb/s forwarded clock 1.3 pJ/bit; PCIe 5 NRZ/6 PAM4 same 16 GHz
  Nyquist; UCIe NRZ even at 64 GT/s; HBM 1024→2048-bit width growth; 802.3df/dj 8×100G→8×200G;
  IB HDR/NDR/XDR 4×50/100/200G; CXL inherits PCIe PHY), parallel-bit shrinkage 8→4→2 pairs/link,
  energy (4 vs 1.3 pJ/bit, ~58 W/GPU at 1.8 TB/s), FEC latency ~10–15 ns, naming hygiene
  (GT/s vs GBd vs Gb/s payload). Sources: factryze, doubleword/fercusfinn, Wikipedia, Hot Chips
  2022 NVSwitch slides, NVIDIA docs, fs.com, Nokia P802.3dj, photonstek/aicassindra, PCI-SIG,
  Synopsys/Teledyne, sipi.work, JEDEC JESD270-4, vendor HBM pages. findings-qwen4-35b-a3b.html
  predates this addition (static 2026-12-09 writer artifact); README is the source of truth.

## 2026-12-23 (host): AI-assisted design economics topic added
- aihw/README.md topic 27: verification paradox (60–70% of effort is verification; agent
  variant explosion grows it — Jevons shape); why AI-generated design is hard to trust
  (hallucination last-mile, self-generated evidence weak: FIXME testbenches <50% coverage,
  ~30% errors undetected; SMT counterexamples don't improve LLMs — verifier/generator fail
  differently); the trust stack (independent evidence: author-independent mutants, mutation
  kill-rate metrics, exhaustive ground truth; formal backstop: TheoremV Lean equivalence, SMT
  direct synthesis, custody-invariant proofs; coverage-as-gate: UVMarvel 95.65%, FIXME
  benchmarks; workflow/provenance verification: typed evidence certificates, hash-chained
  verdicts, reproducibility; scoping/human gates: module-scoped review 54/54 vs whole-design
  3/6; security verification: CWE→SVA, Trojan insertion as design-time supply chain; honest
  evaluation with ablations); economic reading (value shifts to evidence/certification;
  verification expertise is the bottleneck skill). Sources: UCSD Cognitive Silicon workshop,
  DAC'26 (PRO-V-R1, UVMarvel), IEEE surveys, arXiv 2612.18509/2611.36857/2611.25339/
  2610.10580/2405.07061, AAAI'26 FIXME, Research Square trust layer, Semiengineering
  2026-12, Chip Dispatch 2026-12-21. Cross-links: aihw topic 26, disruptive 19, hwaccel
  containerization-open-problems, llm numerics note.
