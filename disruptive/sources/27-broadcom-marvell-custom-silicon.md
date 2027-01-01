# Broadcom & Marvell custom-silicon portfolios: who actually builds TPU, MTIA, Maia, Trainium and the rest

**Problem statement.** The hyperscaler "custom AI chip" headlines (Google TPU, Meta MTIA, Microsoft Maia, Amazon Trainium) obscure a supply-chain fact: the owner architectures the workload, but two fabless vendors carry most of the silicon implementation — **Broadcom** (XPU custom accelerators + Ethernet/optical networking) and **Marvell** (connectivity-first custom: Maia, Trainium interface work, Google Axion/inference, plus the widest interconnect portfolio). This chapter maps each portfolio to each program, separates vendor-confirmed from reported roles, and records what each vendor's revenue mix says about where the money actually is.

## How it works (mechanism, quantified)

**The co-design pattern is uniform: owner architecture + vendor silicon implementation.** Google designs TPU workload/architecture; Broadcom has been the long-time physical-design partner "involved in the entire design, packaging, and testing process of TPU" (reported), formalized in an April 2026 Long Term Agreement to develop and supply future TPU generations plus a Supply Assurance Agreement for networking and other components in next-gen AI racks through 2031; Google dual-sourced the next-gen TPU's I/O module to MediaTek (cheaper quote) while keeping Broadcom core. Meta's MTIA is co-designed with Broadcom (systolic-array processor design per Tom's Hardware; MTIA v2 co-development reported) with Andes supplying RISC-V processing elements; an April 2026 Broadcom–Meta multi-year, multi-generation partnership commits >1 GW initially, extending through 2029. Microsoft's Maia is architecturally Microsoft's but Marvell is the assumed development partner (industry insiders per heise; Marvell guides a major FY2028 step-up tied to Maia 300 production in calendar 2026). Amazon designs Trainium in-house through Annapurna Labs; Marvell holds a five-year multi-generational agreement (Dec 2024) supplying custom AI products and ramped Trainium2 with Trainium3 purchase orders, while Alchip is reported to take some interface work on Trainium3/4 — Marvell's own share of the Trainium interface is described as "a small part of the chip's overall interface."

**Broadcom's numbers (fiscal Q4 2026, reported Dec 9 2026).** AI semiconductor revenue $22.3B (+245% YoY); XPU revenue ≈75% of AI revenue (+270% YoY); FY2027 AI revenue guidance raised $115B → $125B; Q1 FY2027 AI revenue $26.0B. Hock Tan's ramp ladder: 1 XPU at high-volume production for 1 customer in FY2024 → 2/2 in FY2025 → 3/3 in FY2026 → 4 different XPUs for 4 frontier-model customers in FY2027 → ≥5 next-gen XPUs for 4 customers in FY2028, with all five frontier-model developers engaged on 2029+ roadmaps. Named/associated programs: Google TPU (above), Meta MTIA (above), OpenAI (Jalapeño, unveiled June 2026 — OpenAI led the inference architecture, Broadcom contributed silicon implementation and networking; the $10B order disclosed Sept 2025 on TSMC 3nm, inference-only), ByteDance (reported XPU customer), Apple (reported prospect, not confirmed). Networking is the second engine: Ethernet standardized across scale-up/scale-out/scale-across ≈25% (~$5.6B) of Q4 AI revenue, with rack-level scale-up contributing meaningfully from 2H FY2027. Anthropic's $21B order for Google Ironwood racks ran through Broadcom (Dec 2025 disclosure).

**Marvell's numbers (FY2026, reported Mar 5 2026).** Total revenue $8.195B (+42%); data center 75% of revenue; custom business ≈$1.5B (~25% of data-center revenue), grown "essentially from scratch over the last five years"; Investor Day 2026: custom silicon shipping to all four U.S. hyperscalers; custom revenue guided to more than double YoY in FY2028 with further acceleration in FY2029. Program map: Microsoft Maia (100 → 200 → 300; Maia 200 claims 3× Trainium3/Ironwood FP4 on certain benchmarks, 216 GB HBM3E, 1.4 TB/s interconnect, TSMC N3P; Maia 300 = software-defined dataflow architecture, 18 TB/s peak memory bandwidth, multi-gigawatt deployments from 2027 per Nadella); Amazon Trainium (above); Google (Axion Arm server CPU ramping + an AI inference accelerator ramping in 2025 per The Signal; a reported 2026 deal to design and sell inference-optimized TPU-class parts with an Alphabet stake option — reported, not vendor-confirmed). **XPU attach** is Marvell's distinguishing layer: smart NICs, scale-up fabrics, CXL memory expanders / near-memory compute, security, storage controllers, management co-processors — 18 XPU/XPU-attach socket design wins disclosed at the June 2026 custom event, 15+ attach wins, 5 CXL sockets across 2 Tier-1 U.S. hyperscalers (+ a third engaged), and a new trend of electrical I/O chiplets inside customer XPUs (multi-die packages). The interconnect portfolio spans every distance (PAM4/coherent DSPs, AEC DSPs, retimers, silicon photonics, CPO/LPO, DCI; 1.6T platform Ara T/Ara X/Petra/Aquila M, Mar 2026), and the custom IP base is shared across all of it: SerDes, D2D, custom HBM/SRAM, advanced packaging. Marvell also pairs custom XPUs with NVIDIA NVLink Fusion (May 2025) for customers wanting NVLink-attached custom silicon.

## Current state of the art (2024-2026)

- 2024: Broadcom ships 1 XPU at volume (1 customer); Marvell signs the AWS five-year multi-generational agreement; Marvell custom ≈$0 effectively five years earlier.
- 2025: Broadcom 2 XPUs/2 customers (Google, Meta identified; OpenAI order Sept 2025); Marvell ramps Trainium2; Meta MTIA v2 co-development reported; Google adds MediaTek I/O dual-source.
- 2026: Broadcom 3 XPUs/3 customers (Q4 AI semi $22.3B; FY27 guide $125B); OpenAI Jalapeño unveiled June 2026; Anthropic $21B Ironwood order via Broadcom; Google–Broadcom long-term agreement through 2031 (April 2026); Meta–Broadcom >1 GW partnership (April 2026); Marvell Maia 200 ships (Jan 2026), Maia 300 announced Oct 2026 for calendar-2026 production; Marvell ships custom silicon to all four U.S. hyperscalers (Investor Day Oct 2026).
- Analyst frame: SemiAnalysis claims Broadcom+Marvell control ~95% of custom-ASIC co-design (chapter 17 census) — consistent with both vendors' ladders; treat as analyst estimate, not vendor disclosure.

## Key players / vendors

| Program | Owner / architect | Silicon-implementation vendor(s) | Fab | Role evidence |
|---|---|---|---|---|
| Google TPU (v7 Ironwood) | Google (architecture, workload) | Broadcom (full design/packaging/test per reports; LTA through 2031); MediaTek (I/O module, next-gen) | TSMC N3P | vendor 8-K (Apr 2026); reported design role |
| Meta MTIA (v2/v3) | Meta (workload, PE IP via Andes RISC-V) | Broadcom (systolic-array processor design) | TSMC | vendor partnership (Apr 2026); Tom's Hardware |
| Microsoft Maia (100/200/300) | Microsoft (architecture, software-defined dataflow) | Marvell (assumed development partner; FY28 ramp guidance) | TSMC N3P (Maia 200) | insiders (heise); vendor guidance |
| Amazon Trainium (3/4) | Amazon / Annapurna Labs | Marvell (interface/attach, 5-yr agreement); Alchip (some interface work, reported) | TSMC N3P (Trainium3) | vendor agreement (Dec 2024); reported Alchip share |
| OpenAI XPU (Jalapeño) | OpenAI (inference architecture, ex-TPU lead R. Ho) | Broadcom (silicon implementation + networking) | TSMC 3nm | vendor/OpenAI announcement (June 2026) |
| Google Axion + inference accelerator | Google | Marvell (Axion ramp; inference accelerator from 2025) | TSMC | The Signal; reported TPU-class deal |
| ByteDance / Apple XPU | ByteDance / Apple | Broadcom (reported prospects) | TSMC | reported only; not vendor-confirmed |

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| Broadcom Q4 FY26 AI semi revenue | $22.3B (+245% YoY) | Broadcom 8-K / earnings (Dec 9 2026) |
| Broadcom XPU share of AI revenue | ≈75% (+270% YoY) | Q4 FY26 call |
| Broadcom FY27 AI revenue guidance | $125B (from $115B) | Reuters / earnings (Dec 9 2026) |
| Broadcom XPU ladder | 1→2→3 XPUs (FY24-26), 4 (FY27), ≥5 (FY28) | Q4 FY26 call |
| Broadcom Ethernet share of Q4 AI revenue | ≈25% (~$5.6B) | Converge Digest (Dec 2026) |
| Anthropic order via Broadcom | $21B (Ironwood racks) | the-decoder / Business Insider (Dec 2025) |
| Meta–Broadcom initial commitment | >1 GW, through 2029 | Broadcom press (Apr 14 2026) |
| Marvell FY26 revenue / custom | $8.195B (+42%) / ≈$1.5B custom | Marvell FY26 results + Investor Day 2026 |
| Marvell custom share of DC revenue | ≈25% | DEF 14A (May 2026) |
| Marvell CXL sockets | 5 across 2 Tier-1 hyperscalers (+1 engaged) | Q3 FY26 call |
| Maia 200 / Maia 300 | 10 PFLOPS FP4, 216 GB HBM3E / 18 TB/s peak mem BW | heise (Jan 2026); fierce-network (Oct 2026) |
| Trainium3 | TSMC 3nm, first AWS 3nm AI chip | pacifictape explainers (Oct 2026) |

## Gaps and open questions

- Vendor non-disclosure: neither Broadcom nor Marvell names most customers; program attributions (ByteDance, Apple, the Marvell–Google inference deal) stay reported-only until a filing or call confirms them.
- Share drift is unquantified: Alchip's reported Trainium3/4 interface role and MediaTek's TPU I/O role show dual-sourcing eroding duopoly margins; no vendor discloses share.
- The attach layer (NICs, CXL, near-memory compute) has no equivalent public program map at Broadcom; expect convergence as both vendors expand attach.

## Takeaways

- Every "homegrown" hyperscaler accelerator is a three-layer stack: owner architecture, vendor silicon implementation (Broadcom or Marvell), TSMC fab — the vendor layer is where the custom-ASIC duopoly lives.
- Broadcom's mix is compute-led (XPUs ≈75% of AI revenue) with Ethernet as second engine; Marvell's is connectivity-led (≈70% connectivity) with custom compute as the fastest-growing wedge (Maia the largest of its three hyperscaler wins).
- Dual-sourcing (MediaTek I/O for TPU, Alchip interface for Trainium3/4) is the visible margin pressure on the duopoly; watch attach layers (CXL, NICs, I/O chiplets) as the next battleground.

## Cross-links

- Chapter 17 (semiconductor AI analyst): the SemiAnalysis ~95% custom-ASIC co-design claim and TCO-per-token model that prices these designs.
- Chapter 19 (trusted foundry & secure packaging): TSMC N3/N3P as the common fab layer for every program above.
- aihw: HBM/D2D/packaging mechanisms the custom IP base (SerDes, D2D, custom HBM/SRAM) implements.
- hwaccel: the software stacks (XLA, ROCm, oneCCL) that determine how fast each custom accelerator's share actually converts to served tokens.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Broadcom 8-K (Apr 6 2026): Google LTA for TPUs + supply assurance through 2031 — https://investors.broadcom.com/static-files/c906d370-921b-4bc2-bb7b-57877dfcf1ae | filing | Google TPU vendor role + horizon |
| 2 | Broadcom Q4 FY2026 earnings 8-K exhibit (Dec 9 2026) — https://www.sec.gov/Archives/edgar/data/1730168/000173016826000089/avgo-11012026x8kxex99.htm | filing | $22.3B AI semi revenue; $26.0B Q1 guide |
| 3 | Broadcom Q4 FY2026 call transcript — http://stockanalysis.com/stocks/avgo/transcripts/742996-q4-2026 | transcript | XPU ladder 1→2→3→4→5+; 75% share; Ethernet 25% |
| 4 | EE Times: Broadcom bets on a bigger market for custom AI chips (Dec 15 2026) — https://eetimes.com/broadcom-bets-on-a-bigger-market-for-custom-ai-chips | web | 4 XPUs/4 customers FY27; Jalapeño attribution |
| 5 | Broadcom press: Meta extended partnership (Apr 14 2026) — https://www.broadcom.com/company/news/product-releases/64236 | vendor | >1 GW MTIA commitment through 2029 |
| 9 | OpenAI × Broadcom Jalapeño announcement (June 2026) — https://openai.com/index/openai-broadcom-jalapeno-inference-chip/ | vendor | OpenAI-led inference architecture; Broadcom silicon+networking |
| 11 | Marvell FY2026 results (Mar 5 2026) — https://investor.marvell.com/news-events/press-releases/detail/1011/marvell-technology-inc-reports-fourth-quarter-and-fiscal-year-2026-financial-results | vendor | $8.195B FY26 revenue; custom growth |
| 12 | Marvell Investor Day 2026 transcript (Dec 2026) — https://stockanalysis.com/stocks/mrvl/transcripts/724088-investor-day-2026 | transcript | custom shipping to all four U.S. hyperscalers; ≈$1.5B custom |
| 13 | Marvell DEF 14A (May 13 2026) — https://www.sec.gov/Archives/edgar/data/1835632/000110465926060253/tm261486-1_def14a.htm | filing | custom ≈25% of DC revenue; optical CAGR |
| 14 | heise: Maia 200 aims to surpass TPU v7 (Jan 26 2026) — https://www.heise.de/en/news/Microsoft-Azure-AI-accelerator-Maia-200-aims-to-surpass-Google-TPU-v7-11152641.html | web | Maia specs; Marvell-as-partner insider assumption |
| 15 | fierce-network: Maia 300 is a power play (Oct 12 2026) — https://www.fierce-network.com/cloud/microsofts-maia-300-isnt-nvidia-killer-its-power-play | web | Maia 300 multi-gigawatt; Nadella primary-inference statement |
| 16 | The Signal: Marvell vs Broadcom custom AI silicon (Aug 8 2026) — https://readthesignal.net/article/mrvl-vs-avgo-custom-ai-silicon-2026 | web | Marvell program map (Maia biggest; Axion; Trainium2/3) |
| 17 | Marvell Q3 FY2026 call transcript — https://backpack.exchange/stocks/MRVL/earnings/transcripts/fy2026-q3 | transcript | 18 socket wins; CXL sockets; I/O chiplet trend |
| 18 | Marvell custom silicon portfolio — https://www.marvell.com/ai-data-center/custom-silicon.html | vendor | SerDes/D2D/custom HBM/SRAM/packaging IP base |
| 19 | Marvell × NVIDIA NVLink Fusion announcement (May 17 2025) — https://www.marvell.com/company/newsroom/marvell-nvidia-provide-to-custom-solutions-advanced-ai-infrastructure.html | vendor | NVLink-attached custom XPU option |
| 20 | Motley Fool: Amazon/Marvell Trainium partnership (Feb 19 2026) — https://www.fool.com/investing/2026-02-19/amazon-great-news-ai-chipmakeker-nvda-mrvl | web | Trainium agreement scope; Alchip interface reports |

### Archive

*Dated material (2025 and earlier), superseded but still online (moved 2027-01-01).*

| # | Reference | Type | What it supports |
|---|---|---|---|
| 6 | Tom's Hardware: inside the AI accelerator arms race (Oct 13 2025) — https://www.tomshardware.com/tech-industry/artificial-intelligence/inside-the-ai-accelerator-arms-race-amd-nvidia-and-hyperscalers-commit-to-annual-releases-through-the-decade | web | MTIA = Andes RISC-V PEs + Broadcom systolic-array design |
| 7 | TrendForce (May 15 2025): Meta co-develops MTIA v2 with Broadcom; Google dual-sources MediaTek — https://www.trendforce.com/presscenter/news/20250515-12580.html | web | MTIA v2 + MediaTek I/O dual-source |
| 8 | TrendForce (Sep 5 2025): Broadcom $10B custom AI order (OpenAI) — https://www.trendforce.com/news/2025-09-05/news-broadcom-reportedly-secures-10b-custom-ai-chip-order-from-new-client-lifts-2026-ai-sales-forecast | web | OpenAI XPU order; four engaged prospects |
| 10 | the-decoder: Anthropic $21B order for Google chips via Broadcom (Dec 12 2025) — https://the-decoder.com/anthropic-places-21-billion-order-for-google-chips-via-broadcom | web | Anthropic Ironwood racks via Broadcom |

