# Hygon XPU: CPUs, DCU accelerators, and the HSL ecosystem

Research note, 2026-12-22. "Hygon XPU" in practice means two coupled things: Hygon's
x86 CPU line (Dhyana / C86 platforms, built on the AMD joint-venture license) and its
accelerator line — the **DCU** (Deep Computing Unit, marketed as 深算 / "DeepCalc" per
generation). "xPU" is Hygon's own generic term for third-party and in-house accelerators
that couple to Hygon CPUs over **HSL (Hygon System Link)**; the DCU is Hygon's xPU.

## 1. Company and CPU line

- Hygon Information Technology (688041.SH); CPUs iterate Hygon-1 → present, 7000/5000/3000
  series (high-end / mid / workstation-edge). 4th-gen C86 platform: up to 64 cores/socket,
  DDR5, PCIe 5.0 (2nd-gen 7200: 32 cores, DDR4, PCIe 3.0).
- Largest shareholder: Sugon (also ships Hygon-based servers, incl. 192-chip systems).

## 2. DCU hardware generations

- Commercialization timeline: 深算一号 2021, 深算二号 2023, 深算三号 2025,
  **深算四号 (DCU-4G) announced 2026-12-14/15 at HAIC 2026** (engineering samples to
  key customers; no scaled revenue yet).
- DCU-4G flagship S4000: ~290B transistors (vs ~75B on DCU-3G), multi-chiplet
  (chiplet) architecture, 288 GB memory at 7.2 TB/s bandwidth, TDP up to 3000 W (was
  800 W per Caixin), native FP16/FP8 plus new **MXFP4/NVFP4**, **double-precision units
  dropped** vs 深算三号 (low-precision focus), HBM and LPDDR memory variants planned
  (domestic LPDDR version slated 2027).
- Superpod (192 cards, DCU-4G): one-level full interconnect, 1.2 EFLOPS FP4, 55.3 TB
  unified-addressed memory, 1.38 PB/s aggregate bandwidth; P/D (prefill/decode)
  disaggregated deployment over HSL coherent CPU interconnect.
- Performance positioning: Caixin reports 42–64% of Nvidia B300 performance; Tom's
  Hardware reports Hygon claiming up to 70% of GB300 "at the cost of efficiency"
  (Nvidia ~6.49x perf/W lead in FP4). Hygon's stated strategy: single-die parity is
  process-limited, so close the gap with multi-die interconnect and system-level
  co-design (chiplet + superpod + cluster).
- Board/marketing identifiers that do not map 1:1 to chip generations in public docs
  (keep both naming sets): Z100 / Z100L / 8100, K100 / K100-AI, BW1000 / BW series
  (BW accelerator observed as gfx936, 80 CUs, 64 GB in field reports).

## 3. Interconnect: HSL, HySwitch, xGMI, PCIe

- **HSL (Hygon System Link)**: system-bus interconnect protocol for CPU↔xPU coherent
  coupling; HSL 1.0 spec opened 2025-12 (HAIC) with protocol stack, IP reference design
  and ISA materials published; 3-year open roadmap; targets tight coupling of third-party
  xPU, IO, OS, OEM vendors to Hygon CPUs. Opening the spec is an ecosystem/licensing move,
  not automatically UALink/UEC/CXL conformance — coherence/DMA semantics per implementation
  still need case-by-case verification.
- **HySwitch**: scale-up switch family; 1.5 supported in DTK 26.10 drivers; HySwitch 2.0
  claimed ~1.8x NVSwitch bandwidth (Caixin); 2nd-gen scale-up interconnect chip in DCU-4G
  superpods. 100k+ accelerator domestic clusters targeted for 2027.
- **xGMI**: earlier-generation DCU peer interconnect description (first prospectus);
  PCIe attaches DCUs to the host root complex — three distinct link layers, do not conflate.

## 4. Software stack: DTK / DAS / DAP

- **DTK (DCU Toolkit)**: HIP + hipcc, MIOpen, rocBLAS/hipBLASLt, RCCL, rocFFT, rocPRIM,
  hipCUB, rocthrust; OpenMP 4.5 full (5.0–5.2 partial), partial OpenACC, OpenCL; DTK
  runtime compatible with **ROCm 7.2 and CUDA 12.9** (DTK 26.10). DTK installs at
  `/opt/dtk` vs ROCm's `/opt/rocm` — mixing community ROCm images onto Hygon servers is
  the most common failure mode.
- **DAS**: AI software stack (adapted PyTorch/vLLM/Triton wheels tagged `+dtk…`/`+das…`,
  2000+ operators, 100+ AI tools); DAS 2.0 (2026-12-15) tuned full inference chain for
  DeepSeek/GLM-class models; **OpenDAS** open extension suite (Ollama, LLaMA-Factory,
  vLLM DCU branches); **DAP**: AI platform / token-operations layer.
- Framework reality: `torch.cuda.*` maps to DCU transparently, but wheels must match
  DTK/Python/OS triples exactly; `pip install torch` from PyPI silently breaks device
  detection/ABI. BF16 support was incomplete in early DTK (FP16 recommended for
  inference); MIOpen cache clears fix anomalous operator results; `LD_LIBRARY_PATH`
  misconfig causes most runtime errors.
- Migration cost framing (CSDN field report): CUDA→hipify→DTK ≈ 15 person-days vs
  Ascend ≈ 60, Cambricon ≈ 30 for a mid-size project — Hygon is the lowest-friction
  domestic path for existing CUDA code.

## 5. Ecosystem and market position

- 光合组织 (Optics/Photosynthesis org): 6000+ partners; 365 mainstream models adapted
  with joint fine-tuning (DeepSeek, Qwen3, Hunyuan, Zhipu; claim: 99% of global
  non-closed-source models); 34 physical adaptation centers, OEM/ISV labs; 15k+
  software-hardware adaptations, 22k+ mutual certifications.
- DCU covers training + inference + scientific computing + financial risk; partnerships
  with ByteDance/Tencent/Alibaba/Baidu claimed.
- Strategic framing (Hygon chairman, HAIC 2026): next 3–5 years Chinese usable compute
  extremely tight; 2027 is the "golden period"; compensate single-die gaps with
  chiplet + interconnect + superpod + cluster + software co-design; token-economics
  closure (compute → tokens → industry applications) is the commercial target.

## 6. Assessment

- Strengths: lowest CUDA migration friction of the domestic accelerators (HIP/DTK);
  coherent CPU+DCU pairing over HSL; opened HSL spec lowers third-party xPU coupling
  cost; full-precision + low-precision coverage; chiplet scaling path around process limits.
- Weaknesses/risks: single-die perf gap (42–70% of B300/GB300 claims) closed only by
  scaling out (3000 W TDP, 6.49x perf/W deficit in FP4); public docs do not consistently
  map board names to silicon generations; HSL openness ≠ standards conformance; export/
  process constraints shape the roadmap.
- Repo relevance: contrasts with the NVIDIA CPU+DPU isolation path
  ([network-isolation.md](network-isolation.md), [container-agent-path.md](container-agent-path.md)):
  Hygon couples xPU to CPU coherently for compute scaling, whereas NVIDIA's DPU path
  *decouples* trust (host restricted). Both are "CPU + accelerator interconnect" stories
  with opposite trust directions.

## Sources

- Hygon announcement 2026-051 (cninfo, 2026-12-14): DCU-4G 深算四号 product notice.
- Caixin Global (2026-12-15): DCU-4G / S4000 specs, Sugon 192-chip systems, HySwitch 2.0.
- Tom's Hardware (2026-12-16): perf/W vs GB300, 6.49x FP4 lead.
- The Paper / 澎湃 (2026-12-15): DCU-4G three server classes, double-precision removal,
  chiplet + water/diamond cooling, chairman quotes.
- 巨潮资讯 2026 action plan (2026-04): HSL 1.0 opening, 365-model adaptation, 深算三号 commercial.
- DTK release notes / manuals (sourcefind.cn): DTK 26.10 (ROCm 7.2 + CUDA 12.9), DTK history.
- 光合开发者社区 field guides (2026-08/11/12): DTK stack layers, BW1000 primer, five-layer
  environment acceptance, DAS 2.0 / OpenDAS.
- GitHub HYGON-AI/pytorch-das: DTK↔PyTorch version mapping (K100_AI, bw1000).
- ACE-Music docs/HYGON_DCU.md: gfx936 BW card field config (DTK 26.10/26.04 matrices).
- wilwan01.ai Hygon platform report (2026-09): CPU generations, DCU timeline, HSL vs xGMI
  vs PCIe distinction, naming caveats.
