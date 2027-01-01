# Heterogeneous systems architecture: CPU+GPU+NPU+DPU at SoC and rack scale

**Problem statement.** Every serious AI system in 2026 is heterogeneous: compute is split across CPUs (control/orchestration), GPUs (dense training/inference), NPUs/XPUs (efficient matmul), DPUs/IPUs (data movement, storage, security offload), and an increasingly diverse memory hierarchy (HBM, LPDDR-on-package, CXL-attached, near-memory compute). The architectural question is no longer "which chip wins" but "how do we compose these into a coherent system" — at the SoC level (unified memory vs discrete accelerators, coherent vs non-coherent interconnect) and at the rack/fleet level (one heterogeneous rack vs fleets of homogeneous ones). This chapter maps both levels, quantifies the coupling options, and ties each to the guardrails lens (topic 12) and the workload–hardware co-evolution lens (topic 10).

## How it works (mechanism, quantified)

**SoC-level coupling axes.** Three independent axes decide an SoC's heterogeneous shape:

1. **Memory coupling.** Tightly-coupled unified memory (Apple Silicon-class: one physical address space shared by CPU/GPU/NPU, no explicit copies) vs discrete-attached memory (PCIe/CXL: explicit transfers, coherence via CXL.cache/CXL.mem). HeteroLLM (arXiv:2501.14794) measures the mobile-SoC case directly: Snapdragon 8 Gen 3 pairs an Adreno 750 GPU (2.8 TFLOPS FP16) with a Hexagon NPU (73 TOPS INT8 / ~36 TFLOPS FP16), and the unified physical memory "obviates explicit data copying" — the whole reason heterogeneous execution is worth the scheduling complexity.
2. **Coherence domain.** CXL defines three protocols — CXL.io (discovery/config/IO), CXL.cache (device coherent access to host memory), CXL.mem (host access to device memory) — enabling memory pooling, tiering, and disaggregation across a coherent fabric (computeexpresslink.org; arXiv:2412.20249). Cohet (arXiv:2511.23011) is the first open CXL-driven coherent heterogeneous framework: it decouples compute and memory into unbiased CPU/XPU pools sharing one coherent memory pool with a unified per-process page table.
3. **Die-to-die composition.** UCIe (UCIe spec 2.0, ucisig.org) defines a full die-to-die stack (PHY → adapter → protocol) that multiplexes PCIe/CXL-class traffic across chiplet boundaries; 2.5D/3D packages (TSMC CoWoS, Intel EMIB/Foveros) are the physical substrate. A UCIe-based chiplet design measured in the literature achieves ~30 GB/s per die-to-die link at <2 ns latency (arXiv:2509.18355), with adaptive cross-chiplet power management saving up to 12% energy on memory-intensive workloads.

**Rack-level coupling axes.** Single heterogeneous racks (NVIDIA GB200 NVL72-class: 72 GPUs + 36 Grace CPUs in one NVLink domain) vs fleets of homogeneous racks (HGX-class 8-GPU nodes stitched by InfiniBand/Ethernet). The trade space: interconnect domain size (NVLink domain = 72 GPUs vs scale-out Ethernet domain = thousands), power/cooling density (NVL72-class racks draw ~120-140 kW/rack vs ~10-20 kW for air-cooled HGX nodes), failure domains (one liquid-cooled rack = one blast radius), spares/binning logistics, and scheduling affinity (collectives want one domain; fault tolerance wants many). Vahdat's published scaling path (TPU pods: ~9,600-chip superpod → 100k → 1M via optical circuit switching) is the canonical counter-example to "bigger monolithic domain": Google chose reconfigurable optical topology over a single ever-larger electrical domain.

**Memory-wall economics at system level.** Disaggregated memory (DM) surveys (arXiv:2503.20275) show DM adds a hierarchy layer that fixes resource fragmentation (stranded CPU or memory capacity) but pays remote-access latency: GAPBS graph workloads in CXL-attached memory run 2.44x slower than local DRAM on a Granite Rapids platform, and even a state-of-the-art software prefetcher leaves 2.21x slowdown (CXL-NDP work, arXiv:2509.03377). The fix is co-design: near-memory processing (PNM) units built from RISC-V cores next to memory controllers recover the loss — CXL-NDP improves end-to-end serving throughput 43%, extends max context 87%, and cuts KV-cache footprint 46.9% without accuracy loss (arXiv:2509.03377).

## Current state of the art (2024-2026)

- **Unified-memory SoCs matured** (Apple M-series, Snapdragon X, Lunar Lake on-package LPDDR5X): NPU+GPU+CPU share one address space; NPU TOPS crossed the 40-50 mark across all three vendors (see topic 18).
- **CXL moved from vaporware to silicon**: Type-3 expoders commercially available; CXL-enabled accelerators still mostly FPGA/testbed (Cohet's stated motivation); OS kernel support for CXL accelerators immature (arXiv:2511.23011).
- **Chiplet composition became default for datacenter silicon**: TSMC disclosed CoWoS-L packaging overtook wafer fabs as the true chokepoint (SemiAnalysis/SpecForge supply-chain mapping); UCIe 2.0 standardizes die-to-die across vendors.
- **Memory-centric architectures proposed seriously**: AMMA (arXiv:2604.26103) places HBM+PNM at the center of a 16-cube chip for 1M-context attention, claiming 15.5x lower attention latency and 6.9x lower energy vs H100; NVIDIA's Rubin platform reportedly offloads FFN layers to dedicated LPUs while retaining GPUs for attention (as described in AMMA's related-work survey).
- **GPU-free LLM inference demonstrated**: "PIM Is All You Need" (arXiv:2502.07578) uses CXL memory expansion + PNM units (accelerators + RISC-V cores for softmax/sqrt/div) to serve LLMs without GPUs, trading memory density for area efficiency.

## Key players / vendors

| Tier | Players | Evidence |
|---|---|---|
| Unified-memory SoC | Apple (ANE+GPU+CPU, M4), Qualcomm (Hexagon+Adreno+Oryon), MediaTek (APU 790), Intel (Lunar Lake on-package LPDDR5X) | topic 18 |
| Datacenter superchip | NVIDIA (Grace-Hopper/GB200 NVL72, Vera Rubin + LPU FFN offload), AMD (Instinct MI300/MI350 platforms), Google (TPU pods + OCS) | vendor ref-arch docs |
| Die-to-die standard | UCIe Consortium (ucisig.org): Intel, AMD, ARM, TSMC, Samsung, ASE, Google, Meta, Microsoft | UCIe 2.0 spec |
| Coherent fabric | CXL Consortium (computeexpresslink.org): CXL.io/.cache/.mem; Type-1/2/3 devices | CXL spec 3.x |
| Near-memory compute | Xcena MX1 (1000+ RISC-V cores + 2TB CXL), Samsung-Xcena joint CXL work (FMS 2025 innovation award), Upmem/Sk Hynix AiM, Sinotype | vendor docs + FMS coverage |
| Research frameworks | Cohet (arXiv:2511.23011), AMMA (arXiv:2604.26103), CHIME (arXiv:2601.19908) | open-source |

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| Snapdragon 8 Gen 3 GPU vs NPU | 2.8 TFLOPS FP16 vs 73 TOPS INT8 | arXiv:2501.14794 |
| UCIe die-to-die link | ~30 GB/s @ <2 ns | arXiv:2509.18355 |
| Cross-chiplet power management saving | up to 12% (memory-intensive) | arXiv:2509.18355 |
| GAPBS on CXL memory vs local DRAM | 2.44x slowdown; 2.21x with SW prefetch | CXL-NDP (arXiv:2509.03377 context) |
| CXL-NDP serving gains | +43% throughput, +87% max context, -46.9% KV footprint | arXiv:2509.03377 |
| AMMA vs H100 (1M ctx attention) | 15.5x lower latency, 6.9x lower energy | arXiv:2604.26103 |
| Xcena MX1 | 1000+ RISC-V cores, 2TB CXL memory | kad8.com vendor coverage |
| GB200 NVL72 rack | 72 GPUs single NVLink domain | NVIDIA DGX/GB200 docs |
| TPU pod scaling path | ~9,600 → 100k → 1M chips (OCS-routed) | Vahdat public talks |
| 78% of enterprise DCs planning heterogeneous compute | industry survey cited in UCIe coverage | eureka.patsnap.com UCIe report |

## Implications (security / performance / design)

- **Performance**: the binding constraint migrates up the stack — from FLOPs (2020-2022) to memory bandwidth/capacity (2024-2026) to *inter-domain composition* (2026+): coherence domains, die-to-die latency, and CXL remote-access penalties become the new roofline knees. Roofline analysis must be run per-device AND per-boundary (topic 10).
- **Security**: every added boundary is an attack surface — CXL coherent fabrics widen the DMA/trust question (which device can snoop which memory?), chiplet D2D links become interpos侧 channels, and heterogeneous scheduling leaks timing side-channels across CPU/GPU/NPU tenants. Guardrails lens (topic 12): coherent-memory isolation needs hardware-enforced domains (CXL IDE link encryption, TDX/SEAM-SNP-class device attestation), not just OS page tables.
- **Design**: the winning 2026-2030 pattern is *compose at the package, disaggregate at the rack*: UCIe chiplets inside a coherent package; CXL/OCS-routed pools across racks; PNM/RISC-V cores in memory modules for latency-critical kernels (CHIME, arXiv:2601.19908).

## Workload–hardware co-evolution lens (topic 10)

Heterogeneity is the response to the memory wall: when one device shape stops paying off (Dennard ending, HBM supply-constrained), the industry splits work by shape — matmul to GPU/NPU, control flow to CPU, gather/scatter and KV movement to PNM/near-memory. The bottleneck chain moves accordingly: FLOPs → bandwidth → coherence/interconnect → scheduling. Each new bottleneck spawns a new specialized tier (DPUs 2021 → LPUs 2026 → PIM-in-DRAM-logic-die proposed), which is exactly the co-design loop topic 10 documents.

## Guardrails lens (topic 12)

Formal verification relevance: coherent heterogeneous systems have *no* machine-checked memory model spanning CPU/GPU/NPU today — CXL coherence semantics are prose in a spec. This is the largest unverified surface in 2026 systems (cross-ref topic 09: TLA+/Lean models of cache coherence exist for classic protocols; nobody has one for CXL+.cache across vendor devices). Runtime guardrails: IOMMU/SMMU per-device, CXL IDE encryption, attestation-gated pooling.

## Cross-links

- academy (foundation): memory hierarchy chapters, ISA basics (`academy/sources/`)
- hwaccel: non-CUDA optimization findings (this chapter's rack-level trade-offs are the datacenter mirror)
- isagent: ISA/IR cheat sheet (SPIR-V/PTX as portable kernel ISAs feeding heterogeneous devices)
- tensorverify: SPIR-V port as the portability layer across heterogeneous targets
- applications: on-device LLM inference (topic 18) and edge TCO (topic 14)
- llm: KV-cache/memory-bound decoding drives the PNM/CXL designs cited here

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Cohet: A CXL-Driven Coherent Heterogeneous Computing Framework — https://arxiv.org/abs/2511.23011 | arXiv | chapter-sourced |
| 2 | Next-Gen Computing Systems with Compute Express Link: a Comprehensive Survey — https://arxiv.org/abs/2412.20249 | arXiv | chapter-sourced |
| 3 | Survey of Disaggregated Memory: Cross-layer Technique Insights for Next-Generation Datacenters — https://arxiv.org/abs/2503.20275 | arXiv | chapter-sourced |
| 4 | CHIME: Chiplet-based Heterogeneous Near-Memory Acceleration for Edge Multimodal LLM Inference — https://arxiv.org/abs/2601.19908 | arXiv | chapter-sourced |
| 5 | AMMA: A Multi-Chiplet Memory-Centric Architecture for Low-Latency 1M Context Attention Serving — https://arxiv.org/abs/2604.26103 | arXiv | chapter-sourced |
| 6 | PIM Is All You Need: A CXL-Enabled GPU-Free System for LLM Inference — https://arxiv.org/abs/2502.07578 | arXiv | chapter-sourced |
| 7 | Amplifying Effective CXL Memory Bandwidth for LLM Inference via Transparent Near-Data Processing — https://arxiv.org/abs/2509.03377 | arXiv | chapter-sourced |
| 8 | The Future of Memory: Limits and Opportunities (physically composable disaggregation) — https://arxiv.org/abs/2508.20425 | arXiv | chapter-sourced |
| 9 | HeteroLLM: Accelerating LLM Inference on Mobile SoCs with Heterogeneous AI Accelerators — https://arxiv.org/abs/2501.14794 | arXiv | chapter-sourced |
| 11 | CXL specification (3.x) — https://www.computeexpresslink.org/ | spec | chapter-sourced |
| 12 | Xcena MX1 computational memory (1000+ RISC-V cores, 2TB CXL) — https://www.kad8.com/storage/xcena-mx1-2tb-cxl-memory-and-1000-plus-risc-v-cores | web | chapter-sourced |
| 13 | AI accelerator interconnects: PCIe, NVLink, CXL, UALink, UCIe — https://www.kad8.com/ai/ai-accelerator-interconnect-technology | web | chapter-sourced |
| 14 | Chronis: memory-centric database systems (CIDR 2025) — https://users.cs.duke.edu/~lkw34/papers/chronis-memcentric-cidr2025.pdf | web | chapter-sourced |
| 15 | NVIDIA DGX/GB200 NVL72 reference architecture — https://www.nvidia.com/en-us/data-center/dgx-gb200/ | web | chapter-sourced |

### Dead links

*Dead as of 2027-01-01 (DNS lookup failure on two public resolvers); kept for provenance.*

| # | Reference | Type | What it supports |
|---|---|---|---|
| 10 | UCIe Express Link 2.0 specification — https://www.ucisig.org/ | spec | chapter-sourced |

