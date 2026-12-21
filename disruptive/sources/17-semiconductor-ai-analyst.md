# Semiconductor AI industry analyst writings: SemiAnalysis and peers, cross-checked

**Problem statement.** A small number of independent analyst shops now shape capital allocation in the AI-semiconductor industry more than vendor marketing does. This chapter summarizes their *quantitative claims* with citations, distinguishes analyst opinion from vendor primary sources, and cross-checks against primary data where possible. The center of gravity is Dylan Patel / SemiAnalysis (capacity, HBM/CoWoS supply, TCO and rack economics, custom ASIC vs GPU); peers noted: InferenceX (SemiAnalysis's own benchmarking arm), Genαi/siliconreport secondary synthesis, and the vendor filings the analysts score against.

## How it works (mechanism, quantified)

**The SemiAnalysis method (as documented).** Per Substrate Magazine's profile of Patel: the firm tracks TSMC and equipment suppliers' orders, cost-per-tool and throughput from earnings calls, to forecast CoWoS (chip-on-wafer-on-substrate) output and therefore Nvidia's shipment and revenue ahead of the quarter. "Allocation is a bloodbath" — GPUs are bottlenecked at CoWoS, the final packaged stage before TSMC ships to designers. This supply-chain-first method is why SemiAnalysis claims predictive credit (early CoWoS/HBM calls; early Abilene datacenter delay flagging) and also draws criticism (paid long/short tiers; the Oracle stock-drop claim contested on Threads).

**The TCO-per-token model.** SemiAnalysis's AI Cloud TCO Model prices chip-hour ownership (e.g., GB200 NVL72 $1.86-2.21/chip/hr, B200 $1.95/GPU/hr, H200 $1.22/chip/hr per July 2026 pricing surveys) and normalizes by tokens served. Its InferenceX platform publishes measured cost-per-million-token curves at matched interactivity: GB200 NVL72 $0.073/M tokens vs MI300X $0.50 on DeepSeek R1 at 37 tok/s/user (GB200 cheaper by 85%, 8.4-10x tokens per dollar); GB300 NVL72 $0.12/M vs GB200 $0.28/M on DeepSeek-V4-Pro at 27 tok/s/user (57% drop per generation). NVIDIA's own April 2026 enterprise TCO analysis then cites these InferenceX numbers (B200 $0.02/M on GPT-OSS-120B; GB300 $0.04/M on DeepSeek-R1) — a rare case of vendor marketing adopting an independent analyst's model.

**Supply-side claims.** CoWoS-L overtaking wafer fabs as the true chokepoint (TSMC's own 2025 disclosure, per SpecForge's SemiAnalysis-sourced mapping); HBM3E→HBM4 stack-count arms race (GB200 NVL72's 72 GPUs/rack; Rubin lifting HBM4 capacities; MI350X/MI450X same direction); Huawei Ascend ramp constrained by HBM, not wafers (SemiAnalysis 2025 title); custom ASIC TCO advantage 40-65% at scale vs merchant GPUs, with Broadcom+Marvell controlling ~95% of custom-ASIC co-design and Google spending ~$8B/yr with Broadcom.

## Current state of the art (2024-2026)

- **2025 SemiAnalysis output** (public index): Rubin CPX prefill-specialized accelerator & rack (disaggregated prefill/decode, GDDR7+HBM trends); Huawei Ascend production ramp; Anthropic multi-gigawatt Trainium clusters ("best TCO per memory bandwidth"); H100 vs GB200 NVL72 training benchmarks (joules per token, TCO per million tokens, MFU, GB200 unreliability, backplane downtime); "Compute Resources That Make Everyone Look GPU-Poor"; Nvidia optical ascent (>$1B revenue).
- **Cross-check against primary data**: hyperscaler capex ~$700B in 2026 (AMZN ~$200B, GOOG ~$190B, MSFT ~$190B, META $125-145B; ~75% AI) is consistent with public filings; TSMC capex $52-56B; Micron HBM TAM $35B (2025) → ~$100B (2028) per vendor guidance. Analyst claims in this space track primary data within the usual vendor-optimism band.
- **Dissent noted**: the Threads community critique (accuracy两极, paid report tiers, the "GPU overcapacity now / 2028 DC overcapacity" call being model inference, not official data) is itself part of the record and should be carried forward.

## Key players / vendors

| Analyst/voice | Domain | Primary evidence style |
|---|---|---|
| Dylan Patel / SemiAnalysis | supply chain, TCO, capacity | earnings-call + equipment tracking; InferenceX benchmarks |
| SemiAnalysis InferenceX | inference $/M-token curves | measured runs (run IDs published) |
| Vendor filings (TSMC, Nvidia, Micron, hyperscalers) | ground truth analysts score | 10-Q/earnings calls |
| SpecForge/Genαi/siliconreport | secondary synthesis of SemiAnalysis | cite-and-cross-check |

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| GB200 NVL72 vs MI300X, DeepSeek R1 @37 tok/s/user | $0.073 vs $0.50 /M tok (85% cheaper) | InferenceX (SemiAnalysis) |
| GB200 vs MI300X tokens per dollar | 8.4-10x | InferenceX |
| GB300 vs GB200, DeepSeek-V4-Pro @27 tok/s/user | $0.12 vs $0.28 /M tok (-57%) | siliconreport citing InferenceX |
| GB200 NVL72 vs B200 @125 tok/s/user | up to 4.4x throughput/GPU | InferenceX |
| Chip-hour pricing (Jul 2026) | GB200 $1.86-2.21, B200 $1.95, H200 $1.22 | SemiAnalysis TCO model |
| NVL72-class rack power | ~120 kW estimate | Genαi citing SemiAnalysis |
| Custom ASIC TCO advantage | 40-65% vs merchant GPU | SpecForge citing SemiAnalysis |
| Broadcom+Marvell custom-ASIC share | ~95%; Google ~$8B/yr w/ Broadcom | SpecForge citing SemiAnalysis |
| H100 HBM cost | ~$1,150/chip (80GB, SK Hynix) | SemiAnalysis Groq tokenomics |
| Hyperscaler 2026 capex | ~$700B (~75% AI) | ai-capex.com (filings-derived) |
| Micron HBM TAM | $35B (2025) → ~$100B (2028) | vendor guidance via coverage |
| SemiAnalysis revenue | >$100M/yr | Threads community post (unverified) |

## Implications (security / performance / design)

- **Performance**: the analyst layer has industrialized the roofline — $/M-token at matched interactivity is now the procurement metric, which forces hardware to be evaluated on the *whole system* (rack power, networking, reliability), not the chip. GB200 unreliability/backplane-downtime analyses are the first public reliability TCO line items.
- **Security**: analyst supply-chain models are themselves attack surface (allocation rumors move markets; the Patel/Oracle controversy shows the reputational risk of public calls). Guardrails lens (topic 12): treat analyst claims as *inputs to verify*, not ground truth; the cross-check column above is the guardrail.
- **Design**: if the 40-65% custom-ASIC TCO advantage holds, the 2026-2030 design center shifts from "buy merchant GPUs" to "co-design ASICs" (Broadcom/Marvell/MediaTek-class), which changes what OEMs (topic 14) ship and what rack designs (topic 13) look like.

## Workload–hardware co-evolution lens (topic 10)

The analyst numbers *are* the co-evolution feedback signal: TCO-per-token models convert workload shapes (DeepSeek MoE, agentic long-context) into silicon demand (Rubin CPX prefill specialization, HBM4 stack counts). The bottleneck chain (FLOPs → HBM → CoWoS → power) is visible quarter-by-quarter in SemiAnalysis's publication cadence.

## Guardrails lens (topic 12)

Analyst claims need the same interception discipline as agent tool-calls: cite-and-cross-check (done above), distinguish opinion from measurement (InferenceX run IDs are checkable; Threads-tier commentary is not), and watch for vendor capture (Nvidia citing SemiAnalysis is healthy cross-validation, but also a feedback loop).

## Cross-links

- topic 13/14: rack economics and OEM shipping of these designs
- topic 15/18: what the TCO pressure does to CPU/NPU design choices
- aihw: HBM/wafer-area tax chapter is the silicon-side mirror of this chapter's economics
- llm: the workload shapes (MoE, long context) driving Rubin CPX-class specialization

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | SemiAnalysis 2025 article index (Rubin CPX, Huawei Ascend, Anthropic Trainium, H100 vs GB200 training benchmarks) — https://semianalysis.com/2025 | analyst | chapter-sourced |
| 2 | InferenceX: DeepSeek R1 GB200 NVL72 vs MI300X cost per million tokens — https://inferencex.semianalysis.com/compare-per-dollar/deepseek-r1-gb200-vs-mi300x/8k-1k | analyst | chapter-sourced |
| 3 | InferenceX: GB200 NVL72 vs B200 disaggregated DeepSeek R1 FP4 — https://inferencex.semianalysis.com/blog/gb200-nvl72-vs-b200-disagg-deepseek-r1-fp4-dynamo-trt | analyst | chapter-sourced |
| 4 | InferenceX: GB300 vs GB200 NVL72 DeepSeek-V4-Pro — https://inferencex.semianalysis.com/zh/blog/gb300-nvl72-vs-gb200-nvl72-dsv4-pro-vllm-fp4 | analyst | chapter-sourced |
| 5 | Groq Inference Tokenomics: Speed, But At What Cost? (SemiAnalysis) — https://semianalysis.com/2024/02/21/groq-inference-tokenomics-speed-but | analyst | chapter-sourced |
| 6 | Dylan Patel's Information Machine (Substrate Magazine profile) — https://substratemagazine.substack.com/p/dylan-patels-information-machine | web | chapter-sourced |
| 7 | AI accelerator supply chain map: wafer to rack (SpecForge, SemiAnalysis-sourced) — https://www.sourcebyspec.com/news/ai-accelerator-supply-chain-map-wafer-to-rack-2026-layers-and-chokepoints.html | web | chapter-sourced |
| 8 | AI Inference TCO 2026 (Genαi; NVIDIA citing SemiAnalysis) — https://genalphai.com/inference-tco-2026-blackwell-vs-mi400-vs-trainium2 | web | chapter-sourced |
| 9 | Inference cost per token 2026 (siliconreport, InferenceX data) — https://siliconreport.com/inference-cost-per-token-economics-2026-22d409d7 | web | chapter-sourced |
| 10 | Hyperscaler AI capex tracker — https://ai-capex.com/ | web | chapter-sourced |
| 11 | SemiAnalysis community-critique thread (accuracy两极, paid tiers) — https://www.threads.com/@meta.ai/post/DeyMYKik0OV/ | web | chapter-sourced |
| 12 | SemiAnalysis LLM tag index (joules per token, MFU, GB200 unreliability) — https://semianalysis.com/tag/llms | analyst | chapter-sourced |
