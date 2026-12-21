# NPUs in heterogeneous SoCs: Apple, Qualcomm, AMD, Intel compared

**Problem statement.** Every 2024-2026 flagship SoC ships an NPU, and the TOPS numbers are marketed as comparable — but they are not: different vendors count different precisions, different sparsity assumptions, and different memory-coupling stories. This chapter compares the four consumer/client NPU families (Apple Neural Engine, Qualcomm Hexagon, AMD XDNA, Intel AI Boost) on TOPS, precision support, memory bandwidth sharing, software maturity, and how each fits the topic-13 heterogeneous-SoC picture, citing vendor architecture docs and independent analysis.

## How it works (mechanism, quantified)

**Apple Neural Engine (ANE).** M4 generation: 16-core ANE, 38 TOPS (INT8/FP16), under ~3W peak, inside a unified memory architecture where CPU/GPU/ANE share one address space (up to 192GB on M4 Max-class; 546 GB/s bandwidth on M4 Max). The ANE is *not* generally programmable — it is reachable only through Core ML's compiled graph lowering (PyTorch/ONNX/TF → MIL, operator fusion, buffer tiling). Independent reverse-engineering (early 2026, four public repos) mapped a systolic MAC array with 127-deep request queue, independent DVFS, hard power gating — but Apple publishes no ISA. Generational stride: A11 (2 cores, 2017) → M1 (16 cores, ~11 TOPS) → M3 (~18 TOPS) → M4 (38 TOPS).

**Qualcomm Hexagon.** Snapdragon X Elite: 45 TOPS NPU (TSMC N4, integrated LPDDR5X controller); Snapdragon 8 Gen 3: 73 TOPS INT8 / ~36 TFLOPS FP16 (per HeteroLLM's measurement platform, arXiv:2501.14794). The Hexagon carries dedicated quantization engines and is the backbone of the Copilot+ PC line (Surface Pro 11, ThinkPad T14s, OmniBook X). Software: Qualcomm AI Engine Direct / QNN; the NPU+GPU+NPU heterogeneous execution pattern is what HeteroLLM studies — unified physical memory obviates explicit copies between Adreno GPU and Hexagon NPU.

**AMD XDNA.** XDNA 2 (Ryzen AI 300 / Strix Point): 50 TOPS INT8, with novel Block FP16 compute; Ryzen AI PRO 400: 60 TOPS — the highest consumer NPU TOPS in 2026. Lineage: Xilinx AI Engine (acquired 2022) — a *dataflow* architecture passing data directly between matrix arrays, reducing memory-bandwidth dependence and sustaining peak better than bandwidth-bound designs. XDNA 1 (Ryzen 7040/8040): 10/16 TOPS. Software: Vitis AI / ROCm-on-NPU (RYZEN AI stack); Ryzen AI Max (Strix Halo) extends the same XDNA 2 block into workstation-class APUs.

**Intel AI Boost (NPU tile).** Meteor Lake NPU 3: 11 TOPS; Lunar Lake NPU 4: 48 TOPS with on-package LPDDR5X (the memory-coupling story Intel tells); Arrow Lake-S: only 13 TOPS (segmentation — the desktop part reuses the older NPU generation); Panther Lake NPU 5: ~50 TOPS (2026); Nova Lake NPU 6: next. Software: OpenVINO (the most mature edge runtime of the four — NPU supported since Meteor Lake; GenAI runs LLMs on it; NF4 format requires Lunar Lake-class). Intel's NPU is Movidius-lineage (acquired 2016), six neural compute engines with dedicated DMA and scratchpad SRAM.

**The TOPS comparison problem.** Microsoft's Copilot+ program sets the 40-NPU-TOPS floor, which is why all four vendors now market 38-60 TOPS — but the numbers count different precisions (INT8 vs FP16 vs Block FP16) and assume different sparsity. Independent analysis (Edge Silicon Lab, giznova) shows peak-TOPS rankings invert under sustained/real-workload measurement; the honest comparison is per-watt sustained throughput on a fixed model, which no vendor publishes uniformly.

## Current state of the art (2024-2026)

- **All four families cleared the Copilot+ 40-TOPS bar** (Apple 38 is the exception — Apple doesn't participate in Copilot+; its bar is Apple Intelligence).
- **Memory coupling diverged**: Apple (unified UMA, no copies) and Intel Lunar Lake (on-package LPDDR5X) vs Qualcomm/AMD (integrated LPDDR5X controllers, coherent but not unified in the Apple sense). HeteroLLM's mobile measurements show the unified case removes copy overhead entirely.
- **Precision support**: INT8 universal; FP16 (Apple, AMD Block FP16); INT4/NF4 emerging (Intel NF4 needs Lunar Lake+; Qualcomm quantization engines). FP8 is a datacenter-NPU topic, not yet client.
- **Software maturity ordering** (independent view): OpenVINO (Intel) > QNN/AI Engine Direct (Qualcomm) > ROCm-on-NPU (AMD) > Core ML (Apple — most automated, least transparent).

## Key players / vendors

| Vendor | NPU | TOPS (2026 client) | Precision | Memory coupling | Stack |
|---|---|---|---|---|---|
| Apple | ANE (16-core, M4) | 38 | INT8/FP16 | unified UMA, no copies | Core ML (opaque) |
| Qualcomm | Hexagon (X Elite / 8 Gen3) | 45 / 73 | INT8 (+quant engines) | integrated LPDDR5X | QNN / AI Engine Direct |
| AMD | XDNA 2 (Strix Point) | 50 (PRO 400: 60) | INT8 + Block FP16 | integrated LPDDR5X | Vitis AI / ROCm |
| Intel | NPU 4 (Lunar Lake) | 48 (Panther Lake ~50) | INT8 (+NF4) | on-package LPDDR5X | OpenVINO |

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| Apple M4 ANE | 16 cores, 38 TOPS, <3W peak | aifetchly/edgesiliconlab/cawbot analyses |
| ANE stride A11→M4 | 2 cores → 16 cores; 11 → 38 TOPS | clawbot wiki / notify.show |
| Snapdragon 8 Gen 3 NPU | 73 TOPS INT8 / 36 TFLOPS FP16 | arXiv:2501.14794 |
| Snapdragon X Elite NPU | 45 TOPS | giznova / minipcblogs |
| AMD XDNA 2 | 50 TOPS (AI PRO 400: 60) | mypcriig / quelleia |
| Intel NPU generations | 11 (MTL) → 48 (LNL) → 13 (ALS) → ~50 (PNL) | videocardz / tomshardware / kad8 |
| Copilot+ floor | 40 NPU TOPS | Microsoft program (via coverage) |
| M4 Max memory bandwidth | 546 GB/s | 21medien library |
| Lunar Lake on-package LPDDR5X | 48 TOPS NPU + ~50 GPU + ~5 CPU | videocardz |

## Implications (security / performance / design)

- **Security**: the ANE's opacity (no public ISA, Core ML-only access) is the strongest vendor lock-in of the four and the weakest audit surface — guardrails lens (topic 12): you cannot formally verify what you cannot inspect; OpenVINO/QNN expose more of the graph. NPU-side-channel isolation between tenants is unspecified by all four vendors.
- **Performance**: the winning pattern is topic-13's unified-memory coupling (Apple) or on-package memory (Intel LNL) — copies, not FLOPs, are the mobile bottleneck (HeteroLLM). TOPS marketing inverts under sustained load; procurement should demand sustained per-watt curves, not peaks.
- **Design**: 2026-2030 the NPU becomes the *default* inference engine for client AI (Copilot+ features, Apple Intelligence), pushing GPU/CPU to training/fine-tune and control roles — the CPU-design-space direction (b)/(d) of topic 15 at client scale.

## Workload–hardware co-evolution lens (topic 10)

The NPU race is the client-side expression of the memory wall: when unified memory removed the copy tax (Apple), TOPS jumped 2-3x per generation without clock increases; when Block FP16 (AMD) appeared, sustained throughput decoupled from bandwidth. Each vendor's NPU is a bet on which bottleneck (capacity, bandwidth, or programming model) binds next.

## Guardrails lens (topic 12)

Client NPUs are the enforcement point for on-device guardrails (Copilot+ Recall controls, Apple Intelligence privacy compute) — and simultaneously the least-auditable execution domain (ANE). The guardrail recommendation: route security-critical classification through inspectable NPUs (OpenVINO/QNN) until ANE-class opaque domains ship attestation.

## Cross-links

- topic 13: how these NPUs compose into heterogeneous SoCs/racks
- topic 15: NPU as the reason CPU design space splits (control plane vs math)
- topic 18 ↔ topic 13: unified memory coupling is the shared mechanism
- aihw: HBM/wafer-area tax is the datacenter mirror of client NPU density
- llm: on-device SLM inference (decode GEMV) is the workload these NPUs target

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | HeteroLLM: Accelerating LLM Inference on Mobile SoCs with Heterogeneous AI Accelerators — https://arxiv.org/abs/2501.14794 | arXiv | chapter-sourced |
| 2 | Apple M4 Neural Engine architecture analysis (16-core, 38 TOPS) — https://blog.aifetchly.com/apple-m4-neural-engine-ane-silicon-ai-guide | web | chapter-sourced |
| 3 | Apple M4 ANE benchmark math (systolic array, UMA coupling) — https://edgesiliconlab.com/apple-m4-neural-engine-38-tops-coreml-benchmark-math-2026 | web | chapter-sourced |
| 4 | Apple M4 ANE reverse engineering (four public repos, early 2026) — https://jakeinsight.com/ai/2026-03-03-apple-m4-neural-engine-reverse-engineering-secrets | web | chapter-sourced |
| 5 | NPU TOPS comparison: Apple/Qualcomm/Intel/AMD (2026) — https://mypcrig.com/blog/npu-explained-2026 | web | chapter-sourced |
| 6 | Snapdragon X Elite vs Intel AI Boost vs AMD XDNA architectural differences — https://giznova.in/snapdragon-x-vs-intel-vs-amd | web | chapter-sourced |
| 7 | Intel Lunar Lake 100+ platform TOPS (NPU 4, on-package LPDDR5X) — https://videocardz.com/newz/intel-core-ultra-200v-lunar-lake-soc-to-offer-100-platform-tops-for-ai | web | chapter-sourced |
| 8 | Intel Arrow Lake-S 13-TOPS NPU (segmentation evidence) — https://www.tomshardware.com/pc-components/cpus/intels-arrow-lake-s-wont-be-an-ai-powerhouse-13-tops-npu-is-only-slightly-better-than-meteor-lake-much-less-than-lunar-lake | web | chapter-sourced |
| 9 | Intel NPU roadmap (NPU3→NPU6, Panther Lake/Nova Lake) — https://www.kad8.com/ai/intel-nova-lake-to-feature-sixth-gen-npu-for-advanced-ai-pcs | web | chapter-sourced |
| 10 | AMD XDNA 2 vs Intel Lunar Lake NPU (Block FP16, OpenVINO maturity) — https://edgesiliconlab.com/amd-xdna-2-vs-intel-lunar-lake-npu-edge-ai-2026 | web | chapter-sourced |
| 11 | NPU families and Copilot+ eligibility table — https://quelleia.com/guides/npu-ia-locale | web | chapter-sourced |
| 12 | NPU vs iGPU vs CPU for local LLMs (TOPS marketing layer) — https://minipcblogs.com/en/a/npu-vs-igpu-vs-cpu-mini-pc-llms | web | chapter-sourced |
| 13 | Apple Silicon overview (M4 family specs, unified memory) — https://www.21medien.de/en/library/apple-silicon | web | chapter-sourced |
| 14 | EdgeFlow: edge AI accelerator with heterogeneous RISC-V control + NPU — https://arxiv.org/abs/2604.09083 | arXiv | chapter-sourced |
