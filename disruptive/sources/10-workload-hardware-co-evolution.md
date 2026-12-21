# Workload–hardware co-evolution: memory walls, interconnect, kernel/HW-shape mismatch

**Problem statement.** As models and workloads grow, the binding constraint keeps moving — and it is almost never "raw FLOPS." The dominant 2024-2026 bottleneck is **memory bandwidth and interconnect**, not compute. Peak server FLOPS scaled ~3.0×/2yr while DRAM bandwidth scaled only ~1.6×/2yr and interconnect only ~1.4×/2yr (arXiv:2403.14123, "AI and Memory Wall"). The consequence: decode-phase inference, attention, and MoE expert dispatch are memory/communication-bound, and the workload shape (batch, sequence, expert count) increasingly mismatches the hardware shape (HBM capacity, NVLink domain, rack topology). Co-evolution — architecture–compiler co-tuning, collective-aware placement, MoE-friendly fabric, near-memory compute — is how the field closes the gap.

## How it works (mechanism, quantified)

**The memory wall, quantified.** Over 20 years, peak server FLOPS scaled 3.0×/2yr, DRAM bandwidth 1.6×/2yr, interconnect 1.4×/2yr (arXiv:2403.14123). Arithmetic intensity (FLOP per byte moved) is the lens: an operator is memory-bound when intensity < the machine's critical intensity = peak-FLOPS / peak-bandwidth. For an A100 (312 TFLOP bf16 / 2 TB/s HBM) the critical intensity is **156 FLOP/byte** (arXiv:2405.08944). Prefill (large effective batch) is compute-bound; decode (1 token/step) is memory-bound — which is why decoder latency is dominated by HBM reads, not arithmetic (arXiv:2403.14123, arXiv:2405.08944).

**Large-batch inference is still memory-bound.** Conventional wisdom says batching moves you to compute-bound; GPU-level profiling shows the opposite for attention. Attention is a batched matrix-*vector* op whose arithmetic intensity stays constant with batch size, so it saturates DRAM bandwidth regardless of batch (arXiv:2503.08311, "Mind the Memory Gap"). Measured on OPT-1.3B, attention compute-to-memory ratio stays 0.5-1.0 FLOP/byte across batch sizes, pinned to the DRAM-bandwidth roofline at max batch (arXiv:2503.08311). GQA raises attention intensity G× but it remains low vs matmul (arXiv:2405.01814). The adapted roofline (BestServe) makes this concrete: P = min{e_c·S_c, I·e_m·S_m} with MFU e_c and MBU e_m efficiency terms (arXiv:2506.05871).

**KV cache is the single source of long-context cost.** For a 34B model at 50K context on A100-NVLink, the large KV cache causes four coupled bottlenecks: slow prefill, restricted concurrency (HBM holds only ~30 requests at 8192 context), repeated HBM→SM reads during decode, and DDR-swap context-switch latency on overflow (arXiv:2405.08944, arXiv:2405.01814). Memory capacity, not compute, caps the served batch.

**Interconnect and MoE all-to-all.** MoE expert parallelism forces all-to-all collectives twice per layer (dispatch + combine) — among the hardest scale-out patterns (gmicloud.ai interconnect analysis; arXiv:2507.15465). NVIDIA traces a **31% training slowdown at 512 GPUs** to a single NCCL queue-pair setting on a 1.6 Tbps fabric, and in-network SHARP reduction has doubled all-reduce bandwidth in NVIDIA's published results. NVIDIA rates GB200 NVL72 at **10× Hopper performance for MoE** largely because expert traffic stays on NVLink across 72 GPUs. Consumer GPUs lack P2P; cross-GPU MoE traffic bounces through host DRAM at ~1/6 NVLink bandwidth (arXiv:2610.09424, CoMoE). One-sided NVLink collectives (NVLinkOneSided) complete MoE dispatch+combine **1.2-3.0× faster than DeepEP** on Blackwell, because at small token counts the cost is fixed sync overhead, not bytes (arXiv:2611.13188).

## Current state of the art (2024-2026)

- **Memory, not compute, is the serving bottleneck** (arXiv:2403.14123); decode and attention are DRAM-bandwidth-bound (arXiv:2503.08311, arXiv:2405.08944).
- **Roofline/MBU analysis is now standard** for operator-level and serving-strategy estimation (arXiv:2402.16363, arXiv:2506.05871, arXiv:2512.22066).
- **MoE pushes traffic onto the fastest fabric**; NVLink domain size is the deciding factor for MoE serving (arXiv:2507.15465, GB200 NVL72 10× claim).
- **Collective/interconnect tuning recovers large gaps** (NCCL queue-pair 31% at 512 GPUs; SHARP doubling all-reduce).
- **Hardware–software co-design is explicit**: latent attention + MoE co-designed for SLOs (arXiv:2507.15465); one-sided NVLink collectives (arXiv:2611.13188); MoE-friendly commodity-GPU systems (arXiv:2610.09424).

## Key players / vendors

- **NVIDIA:** HBM generation cadence, NVLink/NVSwitch domain size (GB200 NVL72 = 72-GPU NVLink domain), SHARP in-network reduction, NCCL tuning.
- **Model/architecture side:** GQA/MLA/latent attention (reduce KV and attention intensity), MoE fine-grained experts (shift cost to interconnect).
- **Systems research:** BestServe (adapted roofline goodput optimizer), CoMoE/NVLinkOneSided (commodity/Blackwell MoE), disaggregated prefill/decode.
- **Standards/consortium:** MLPerf/MLCommons inference benchmarks; OCP rack designs (see topic 13).

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| FLOPS vs DRAM vs interconnect scaling | 3.0× / 1.6× / 1.4× per 2 yr | arXiv:2403.14123 |
| A100 critical arithmetic intensity | 156 FLOP/byte (312 TFLOP / 2 TB/s) | arXiv:2405.08944 |
| Attention compute-to-memory ratio | 0.5-1.0 FLOP/byte, constant with batch | arXiv:2503.08311 |
| H100 KV-cache capacity @ 8192 ctx | ~30 concurrent requests | arXiv:2405.01814 |
| NCCL queue-pair misconfig slowdown | 31% at 512 GPUs (1.6 Tbps fabric) | gmicloud.ai interconnect analysis |
| GB200 NVL72 vs Hopper for MoE | 10× (NVIDIA rating) | gmicloud.ai / NVIDIA |
| Consumer PCIe vs NVLink MoE bandwidth | ~1/6 | arXiv:2610.09424 |
| NVLinkOneSided vs DeepEP dispatch+combine | 1.2-3.0× faster (Blackwell) | arXiv:2611.13188 |

## Cross-links to sibling subprojects

- **hwaccel / isa-sage:** the memory wall and interconnect bottleneck are the "why" behind HBM/NVLink-class fabric design and kernel-shape vs HW-shape mismatch.
- **tensorverify:** kernel/HW-shape mismatch is where formal kernel semantics + cross-ISA portability (PTX↔SPIR-V) pay off.
- **llm / applications:** KV-cache and batch/sequence scaling drive serving cost and goodput (BestServe).
- **evolution:** this topic is the grounding layer — what must be true at compute/memory/interconnect levels for each disruptive path.

## Co-evolution lens (workload ↔ hardware bottlenecks)

- **Memory wall →** MLA/latent attention, GQA, KV-cache quantization (topic 01), near-memory/PIM, CXL pooled memory.
- **Interconnect/all-to-all →** larger NVLink domains, one-sided collectives, expert-parallel placement, MoE-friendly fabric.
- **Kernel/HW-shape mismatch →** autotuned kernels (topic 03), shape-specialized compilation, collective-aware placement.
- **Batch/sequence scaling →** prefill/decode disaggregation, continuous batching, roofline-guided batch sizing.
- **Power/thermal →** rack density limits (topic 13), liquid cooling, TCO-driven homogeneous-vs-heterogeneous rack choice.

## Honest gap list

- MBU/MFU figures are workload- and kernel-specific; cross-vendor comparison requires care (different peak baselines).
- Vendor "10×" MoE claims (GB200 NVL72) are marketing-rated, not independently reproduced here — treat as `reported`.
- Near-memory-compute and CXL-pooled-memory for LLM serving are emerging; few production numbers yet.
- Datacenter power/thermal ceilings are regionally variable; cited numbers are illustrative, not a global census.

## Takeaways

- **The bottleneck is memory bandwidth and interconnect, not FLOPS** (3.0× vs 1.6×/1.4× scaling).
- **Attention and decode are DRAM-bound regardless of batch**; KV cache caps concurrency.
- **MoE moves cost onto the fabric**; NVLink domain size decides MoE serving economics.
- **Co-design is the response:** latent attention, one-sided collectives, roofline-guided serving, MoE-friendly hardware.

## References

| # | Source | URL | Type |
|---|---|---|---|
| 1 | AI and Memory Wall (2024) | https://arxiv.org/abs/2403.14123 | arXiv |
| 2 | Mind the Memory Gap: GPU bottlenecks in large-batch inference (2025) | https://arxiv.org/abs/2503.08311 | arXiv |
| 3 | LLM Inference Unveiled: Survey and Roofline Model Insights (2024) | https://arxiv.org/abs/2402.16363 | arXiv |
| 4 | BestServe: serving strategies with optimal goodput (2025) | https://arxiv.org/abs/2506.05871 | arXiv |
| 5 | Challenges in Deploying Long-Context Transformers (2024) | https://arxiv.org/abs/2405.08944 | arXiv |
| 6 | Prefill vs. Decode Bottlenecks: SRAM-frequency tradeoffs (2025) | https://arxiv.org/abs/2512.22066 | arXiv |
| 7 | The New LLM Bottleneck: latent attention & MoE systems view (2025) | https://arxiv.org/abs/2507.15465 | arXiv |
| 8 | CoMoE: democratizing MoE inference on commodity GPUs (2026) | https://arxiv.org/abs/2610.09424 | arXiv |
| 9 | One-Sided Expert-Parallel All-to-All over NVLink (2026) | https://arxiv.org/abs/2611.13188 | arXiv |
| 10 | Efficient Heterogeneous LLM Decoding with Model-Attention Disaggregation (2024) | https://arxiv.org/abs/2405.01814 | arXiv |
| 11 | InfiniBand vs NVLink: when interconnect is the bottleneck (GMIC Cloud) | https://www.gmicloud.ai/en/blog/infiniband-and-nvlink-when-interconnect-becomes-your-bottleneck | vendor blog |