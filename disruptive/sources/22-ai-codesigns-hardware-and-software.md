# AI co-designs hardware and software: the closed loop, from kernel to chip

**Problem statement.** Co-design is the discipline of jointly optimizing *algorithm ↔ kernel ↔
compiler ↔ hardware* under one objective, because the binding constraint keeps moving across layers and
no single layer owns the whole cost (ch 10 quantifies the move: FLOPS scaled 3.0×/2yr vs DRAM 1.6× and
interconnect 1.4×). The 2024-2026 shift is that **AI has become the agent that closes this loop**: it
measures real silicon, diagnoses the bottleneck, edits RTL / kernels / schedules / memory configs, and
re-verifies — a measured-feedback control loop that used to require teams of humans spanning architecture,
compiler, and kernel groups. This chapter is the synthesis tying together kernel generation (ch 03),
workload–hardware co-evolution (ch 10), and AI-designed hardware (ch 21): *how the co-design loop works,
who/what closes it, and what "full-stack codesign as architecture" means for the vendors.* The honest
framing: the loop is now genuinely closed by AI in research and in vendor marketing, but the **objective
function, the verification gate, and the human-set intent remain the load-bearing parts** — AI closed the
*execution* loop, not the *judgment* loop.

## How it works (mechanism, quantified)

**The co-design loop is a control system, and AI is the new controller.** Every serious co-design effort
is the same loop: *propose a design point → measure it on real/simulated hardware → diagnose the
bottleneck → edit the artifact (RTL, kernel, schedule, memory config, mapping) → re-verify → accept or
reject.* What changed in 2025-2026 is that the propose/measure/diagnose/edit steps are executed by LLM
agents instead of humans. **SparseCraft** puts a language model inside a closed CHIA loop: over 15
iterations it co-edits the Chisel RTL, the memory configuration, *and* the sparse-kernel schedule of a
Gemmini accelerator through MCP tool servers, and no candidate counts until it is legality-checked,
elaborated, cycle-accurately simulated, bit-for-bit compared against a golden reference, and synthesised —
reaching 2.1× fewer cycles, 9.8× less off-chip traffic, 22.8% less area, 5.61× modelled perf/W, 11.8×
lower EDP on a 512×512 sparse-DNN layer `[1]`. **Agentrys' "loop engineering"** applies the same pattern
to XiangShan (a Linux-class RISC-V core): in **eight hours**, zero humans in the tuning loop, it found a
configuration delivering **+40% throughput (IPC×GHz), −28% power, −10% area** vs the expert-tuned
reference (1.53 GHz vs 1.22 GHz), with the gain coming from *interacting* parameter changes that
one-parameter sweeps cannot find `[2]`. **TraceDSE** runs a proposer–critic LLM loop for joint workload
mapping + PU configuration on heterogeneous edge SoCs, improving Pareto hypervolume by up to 35% over
NSGA-II and 68% over Bayesian optimization while using ~6-9× fewer hardware evaluations `[3]`.

**Software-guided hardware design — the loop runs in reverse.** The co-design loop is bidirectional: not
just "hardware shapes software," but "the software workload *is* the specification for the hardware."
**LLMSGHD** (Large Language Model Software-Guided Hardware Design) is an explicit hardware-evaluation
platform that integrates operator-level software optimizations (fusion, quantization) into the hardware
design search, so hardware is evaluated against *fused, software-optimized* workloads rather than raw
operators — "shifting the focus from evaluating individual operators to thoroughly testing fused operators"
`[4]`. **LLMCompass**-style roofline/analytic models are the cheap front end; the measured loop is the
truth. **Redwood** collapses the whole stack into one optimization loop "where hardware and software are
co-designed and verified under one objective": from a high-level spec by two human architects, an AI
system autonomously generated the performance model, RTL, UVM environments, formal proofs, firmware, and
kernels in **under two weeks**, every block reaching 95% coverage, with spec changes re-verified and
redeployed to hardware in **under 48 hours** `[5]`. This is ch 21's autonomous-design claim taken to its
logical end — the *software-to-silicon stack as a single differentiable-ish objective*.

**Cross-layer artifacts that only make sense as co-design.** The clearest production example is
**FlashAttention-4**, explicitly titled "Algorithm and Kernel Pipelining **Co-Design** for Asymmetric
Hardware Scaling": the algorithm (software-emulated exponential via polynomial approximation on FMA units,
conditional online-softmax rescaling), the kernel pipeline (exploiting Blackwell's fully asynchronous MMA,
larger tiles, tensor memory, 2-CTA MMA mode), and the hardware (B200) are designed together, reaching up
to **1613 TFLOPs/s (71% utilization)** on B200 BF16 — 1.3× cuDNN 9.13, 2.7× Triton — implemented entirely
in CuTe-DSL embedded in Python for 20-30× faster compile times `[6][7]`. The attention *algorithm* was
shaped by the *hardware's* asymmetry (exponential unit bottleneck, shared-memory traffic), and the kernel
pipeline by the *algorithm's* rescaling structure. Same pattern at the numerics layer: quantization
formats (ch 01; MX/NVFP4) are hardware features that only pay off when the software stack (quantization,
KV-cache compression) is co-designed for them — the full-stack taxonomy quantifies 4-bit weights cutting
storage 75%, GPTQ/AWQ giving 3×+ inference, FlashAttention-2 dropping memory O(N²)→O(N) at 50-73% HW
utilization, 3D hybrid parallelism hitting 54-56% MFU, PagedAttention 2-4× and continuous batching 36.9×
throughput, and H100 Transformer Engine giving 9× training / 30× inference peaks `[8]`.

**Compiler/ISA co-design closes the bottom of the loop.** **ACT** automatically generates ML *compiler
backends* from tensor-accelerator ISA descriptions (equality-saturation instruction selection +
constraint-programming memory allocation), producing backends for 6 industrial/academic accelerators
(AWS Trainium, Intel AMX, Gemmini) that match or beat commercial backends — the ACT-generated AWS NKI
backend improved Trainium codegen coverage **2.3×** over AWS's production neuronx-cc `[9]`. When the
compiler backend is *generated from the ISA*, the ISA and the compiler co-evolve by construction.
**BACO** proposes a unified compilation interface for end-to-end one-loop co-exploration of hardware
acceleration and tensor programs `[10]`; **HASTILY** co-designs transformer attention for compute-in-memory
(unified compute-and-lookup modules doing exp + matvec in one SRAM array), giving 4.4-9.8× TOPS over A40
`[11]`; **SNAX** is an open-source HW-SW co-development framework (hybrid-coupling control/data, MLIR
compiler) for multi-accelerator clusters `[12]`.

## Current state of the art (2024-2026)

- **The co-design loop is now AI-closed in research.** SparseCraft (CHIA, measured feedback), Agentrys
  (8-hour XiangShan PPA), TraceDSE (proposer-critic DSE), Auto-KForge (agentic kernel generation with a
  verification worker compiling/timing every candidate on real hardware), and a Fluidstack multi-agent
  kernel loop that learned the FuriosaAI RNGD NPU from scratch (9.293× geomean over baseline in 12 days)
  all close the measure→diagnose→edit→verify loop with LLM agents `[1][2][3][13][14]`.
- **Full-stack codesign is now vendor *architecture*, not just technique.** Google markets "co-design is
  the architecture of intelligence" — owning the end-to-end stack (chip→serving) so models and hardware are
  designed in tandem; TPU 8t delivers up to **2.7× training price-performance** over Ironwood, and Google
  cut Gemini serving cost **78%** in 2025; it uses AlphaChip *and* Gemini to produce chip layouts "in hours
  rather than weeks" `[15][16][17]`. NVIDIA's "full-stack codesign" designs GPU+CPU+networking+storage+
  software together: Blackwell Ultra→Vera Rubin raised HBM capacity ~3% while agentic throughput-per-dollar
  rose **up to 30×** (SemiAnalysis AgentX); a Sarvam AI collaboration got 4× inference (2× from H100 kernel/
  scheduling, 2× from Blackwell+NVFP4) `[18][19]`.
- **The loop's weak point is the objective and the gate, not the editing.** Every serious system keeps a
  *human-set objective* (spec, SLO, PPA target) and a *deterministic verification gate* (golden reference,
  formal proof, cycle-accurate sim, bit-for-bit diff). GENIE explicitly sandboxes the design agent in an
  unprivileged namespace with a rate-limited command broker to *prevent reward hacking against the hidden
  golden model*; ARCADE enforces separation between Design and Verifier agents for approximate arithmetic
  `[20][21]`. AI closed execution; humans still own judgment.
- **Co-design is why vertical integration wins — and why it's contested.** Google's decade of TPU+XLA+JAX+
  Gemini tandem design, NVIDIA's CUDA-cuDNN-GPU-full-stack, and the Google×NVIDIA "superstack" partnership
  all bet that a single org (or tight coalition) co-optimizing every layer beats stitching silos; the
  counter-pressure is portability (TorchTPU bringing native PyTorch to TPU via XLA/StableHLO/Mosaic +
  Tokamax kernels `[22]`, and open MLIR-based stacks trying to make the loop tool-agnostic).

## Key players / vendors

- **Full-stack co-design architects:** Google (TPU+XLA+JAX+Gemini tandem; AlphaChip+Gemini layouts;
  "chip to serving" engine) `[15][16][17]`; NVIDIA (full-stack codesign: GPU/CPU/network/storage/software;
  CUDA/cuDNN/Dynamo/NeMo) `[18][19]`; AMD (OpenAI 14% PPA RTL collaboration, ch 21) ; Tesla (Dojo,
  historical) ; Apple (unified-memory Silicon, historical).
- **AI-closed co-design loops (research/industry):** SparseCraft (CHIA loop, Gemmini) `[1]`; Agentrys
  (loop engineering, XiangShan) `[2]`; TraceDSE (proposer-critic DSE) `[3]`; Redwood / Architect Labs
  (spec→silicon in 2 weeks) `[5]`; Auto-KForge (agentic kernel generation) `[13]`; Fluidstack multi-agent
  kernel loop (FuriosaAI RNGD) `[14]`; GENIE (Coyote v2, sandboxed design agent) `[20]`; ARCADE
  (separation-enforced approximate-arithmetic agents) `[21]`; ContractHIL-HLS (hardware-in-the-loop HLS)
  `[23]`.
- **Software-guided / workload-guided hardware design:** LLMSGHD (software-guided hardware design,
  extends LLMCompass) `[4]`; BACO (unified compilation interface co-exploration) `[10]`; HASTILY
  (CIM co-design) `[11]`; SNAX (MLIR HW-SW co-development) `[12]`.
- **Compiler/ISA co-generation:** ACT (ISA→compiler backend, 6 accelerators) `[9]`; TorchTPU (PyTorch on
  TPU via XLA/StableHLO/Mosaic + Tokamax) `[22]`.
- **Cross-layer algorithm-kernel-HW artifacts:** FlashAttention-3/4 (Dao et al.; algorithm+kernel+HW
  co-design) `[6][7]`.

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| SparseCraft co-design loop (cycles / off-chip traffic / area / perf/W / EDP) | 2.1× / 9.8× / −22.8% / 5.61× / 11.8× | [1] arXiv 2610.05037 |
| Agentrys XiangShan loop (throughput / power / area / freq) | +40% / −28% / −10% / 1.53 vs 1.22 GHz, 8 h, 0 humans | [2] agentrys.ai |
| TraceDSE vs BBO (Pareto hypervolume / HW evaluations) | +35% NSGA-II, +68% BO / ~6-9× fewer | [3] arXiv 2610.07191 |
| FlashAttention-4 (B200 BF16) | up to 1613 TFLOPs/s (71% util); 1.3× cuDNN, 2.7× Triton; CuTe-DSL 20-30× compile | [6][7] MLSys'26 |
| Redwood AI-designed accelerator | spec→RTL+UVM+formal+firmware+kernels < 2 weeks; 95% coverage; spec change reverified < 48 h | [5] architectlabs |
| Fluidstack multi-agent kernel loop (FuriosaAI RNGD) | 9.293× geomean over baseline, 12 days, within 1.25× of weight-move cycles | [14] arXiv 2610.38329 |
| ACT ISA→compiler backend (Trainium coverage) | 2.3× over production neuronx-cc; 6 accelerators | [9] PACMLPL |
| HASTILY CIM co-design (TOPS over A40 / energy) | 4.4-9.8× / 16-36× TOPS/W | [11] arXiv 2502.12344 |
| Full-stack taxonomy (4-bit storage / GPTQ-AWQ / FA-2 util / 3D-parallel MFU / PagedAttention / cont-batching / TE) | −75% / 3×+ / 50-73% / 54-56% / 2-4× / 36.9× / 9×-30× | [8] iaeej |
| Google TPU 8t vs Ironwood (training price-perf) / Gemini serving cost | up to 2.7× / −78% (2025) | [16][17] |
| NVIDIA full-stack codesign (HBM capacity / agentic throughput-$) | ~+3% / up to 30× (SemiAnalysis AgentX) | [18] NVIDIA blog |
| Sarvam AI co-design inference boost | 4× (2× H100 kernel/sched + 2× Blackwell+NVFP4) | [19] NVIDIA blog |

## Cross-links to sibling subprojects

- [03 kernel-generation](#deepdive-03-kernel-generation) — the *software* side of the loop: Triton/Mojo
  auto-generation, autotuners, LLM-written kernels; this chapter is the *joint* loop that includes the
  hardware the kernels target.
- [10 workload-hardware-co-evolution](#deepdive-10-workload-hardware-co-evolution) — the *bottleneck*
  view (memory wall, interconnect, shape mismatch) that motivates co-design; this chapter is the *method*
  (the closed loop) that responds to it.
- [21 ai-designs-hardware](#deepdive-21-ai-designs-hardware-autonomous-assisted-bug-finding) — AI as
  hardware *designer* (autonomous/assisted/bug-finding); this chapter is the *co-design loop* that
  designer participates in, and the vendor "full-stack codesign as architecture" framing.
- [01 quantization](#deepdive-01-quantization) — the numerics layer of co-design: MX/NVFP4 formats are
  hardware features that only pay off when quantization/KV-cache software is co-designed for them.
- [academy ch11 GEMM dispatch-to-doorbell](../academy/index.html) — the foundational flow (dispatcher →
  math library/Triton → IR → doorbell) that every co-design loop above is optimizing end to end.
- hwaccel [training-collapse](../hwaccel/index.html#training-collapse) — hardware causes of run
  collapse; AI-co-designed hardware adds a new failure class (co-designed numerics drifting across stacks).
- [llm numerics note](../llm/index.html#numerics-rounding-divergence) — rounding/reduction order is a
  co-design variable: accumulation width and FMA contraction are hardware decisions the software stack
  must be co-designed around.
- [tensorverify](../tensorverify/index.html) — cross-ISA kernel semantics + formal verification is the
  *gate* that keeps the co-design loop honest (golden reference, bit-for-bit diff).

## Guardrail lens (topics 12/10)

- **The objective and the gate are the guardrails.** AI closed the *execution* loop (propose→measure→
  edit→verify) but not the *judgment* loop: the spec/SLO/PPA target and the deterministic verification
  gate (golden reference, formal proof, cycle-accurate sim, bit-for-bit diff) remain human-set. GENIE's
  namespace sandbox + rate-limited command broker exists specifically to stop the design agent *reward
  hacking the hidden golden model*; ARCADE separates Design from Verifier agents.
- **Co-design concentrates power — and risk.** Full-stack codesign (Google, NVIDIA) is a competitive
  moat *and* a single-point-of-failure: a co-designed numerics/hardware stack can drift together (see the
  llm numerics note and the hwaccel training-collapse chapter), and portability (TorchTPU, open MLIR) is
  the counterweight.
- **Measured feedback beats analytical models, but only if the measurement is real.** SparseCraft/
  Agentrys/TraceDSE all win by closing the loop on *measured* hardware rather than analytical prediction;
  the guardrail is that the measurement must be on the target (or a validated simulator), not a proxy.

## Honest gap list

- **Vendor co-design claims are marketing-rated.** Google's "2.7× price-performance," NVIDIA's "30×
  throughput/$," and Redwood's "spec→silicon in 2 weeks" are not independently reproduced here; treat as
  `reported` until a public benchmark reproduces them (the AlphaChip CACM meta-analysis, ch 21, is the
  cautionary tale).
- **The research loops are small-scale.** SparseCraft (Gemmini, 512×512), Agentrys (XiangShan), TraceDSE
  (Meteor Lake edge) are proof-of-concept design points, not frontier tapeouts; scaling the closed loop to
  reticle-sized chips with production verification is unproven.
- **The objective function is still human.** No public system *learns the SLO*; the loop optimizes against
  a human-set objective, and "what should the objective be" remains the unsolved part.
- **Co-design across *vendor* boundaries is nascent.** The strongest loops are intra-vendor (Google,
  NVIDIA) or single-org research; cross-vendor co-design (e.g., model lab + accelerator vendor + compiler
  vendor sharing a measured loop) is early and governance-heavy (see ch 19 trusted foundry).

## Takeaways

- **Co-design is a control loop, and AI is the new controller.** propose→measure→diagnose→edit→verify,
  now closed by LLM agents (SparseCraft, Agentrys, TraceDSE, Auto-KForge); the loop wins when feedback is
  *measured on real hardware*, not analytically predicted.
- **The loop is bidirectional.** Software-guided hardware design (LLMSGHD) and hardware-in-the-loop kernel
  autotuning mean the workload *is* the hardware spec; FlashAttention-4 is the cleanest production example
  (algorithm+kernel+HW designed together for Blackwell's asymmetry).
- **Full-stack codesign is now vendor architecture.** Google ("co-design is the architecture of
  intelligence," TPU+XLA+JAX+Gemini tandem, −78% Gemini serving cost) and NVIDIA (full-stack codesign,
  30× agentic throughput/$) bet that one org co-optimizing every layer beats stitching silos.
- **AI closed execution, not judgment.** The human-set objective (spec/SLO/PPA) and the deterministic
  verification gate (golden reference, formal proof, bit-for-bit diff) are the load-bearing guardrails;
  GENIE/ARCADE exist to stop the loop reward-hacking its own oracle.
- **This is the capstone of the AI↔hardware theme:** ch 03 (AI writes the kernels), ch 10 (the bottlenecks
  that force co-design), ch 21 (AI designs the hardware) all feed the closed loop this chapter describes.

## References

| # | Source | URL | Type |
|---|---|---|---|
| 1 | SparseCraft: Agentic Hardware-Software Co-Optimization for Sparse Computing | https://arxiv.org/abs/2610.05037 | preprint |
| 2 | Agentrys: Loop Engineering for Chip Design (XiangShan case study) | https://agentrys.ai/case-studies/loop-engineering-for-chip-design | vendor research |
| 3 | TraceDSE: Agentic Design Space Exploration for Heterogeneous Edge SoCs | https://arxiv.org/abs/2610.07191 | preprint |
| 5 | Redwood: A Frontier AI Accelerator Designed, Verified, and Deployed from Scratch in 2 Weeks by AI | https://architectlabs.com/architect-labs-redwood.pdf | industry paper |
| 6 | FlashAttention-4: Algorithm and Kernel Pipelining Co-Design for Asymmetric Hardware Scaling (MLSys 2026) | https://proceedings.mlsys.org/paper_files/paper/2026/file/ae8b0b5838ba510daff1198474e7b984-Paper-Conference.pdf | conference |
| 7 | FlashAttention-4 (Together AI blog) | https://www.together.ai/blog/flashattention-4 | vendor blog |
| 8 | 面向大模型的智能计算系统及其全栈技术：软硬件协同设计 (full-stack co-design taxonomy) | http://www.iaeej.com/xxydzgc/article/abstract/202607011 | journal |
| 11 | HASTILY: Hardware-Software Co-Design for Accelerating Transformer Inference Leveraging Compute-in-Memory | https://arxiv.org/abs/2502.12344 | preprint |
| 12 | SNAX: An Open-Source HW-SW Co-Development Framework Enabling Efficient Multi-Accelerator Systems | https://arxiv.org/abs/2508.14582 | preprint |
| 13 | Auto-KForge: Agentic Kernel Generation for Heterogeneous AI Accelerators | https://arxiv.org/abs/2612.25255 | preprint |
| 14 | A Case Study of a Multi-Agent Kernel-Optimization Loop That Learns a New AI Accelerator (FuriosaAI RNGD) | https://arxiv.org/abs/2610.38329 | preprint |
| 15 | Unified Co-Design (Google AI and Infrastructure) | https://aiinfra.google/co-design | vendor page |
| 16 | TPU 8t and TPU 8i technical deep dive (Google Cloud) | https://cloud.google.com/blog/products/compute/tpu-8t-and-tpu-8i-technical-deep-dive | vendor blog |
| 17 | Inside the Ironwood TPU codesigned AI stack (Google Cloud) | https://cloud.google.com/blog/products/compute/inside-the-ironwood-tpu-codesigned-ai-stack | vendor blog |
| 18 | More Performance From Every Byte: How Full-Stack Codesign Solves AI's Memory Challenge (NVIDIA) | https://blogs.nvidia.com/blog/memory-full-stack-codesign | vendor blog |
| 19 | How NVIDIA Extreme Hardware-Software Co-Design Delivered a Large Inference Boost for Sarvam AI | https://developer.nvidia.com/blog/how-nvidia-extreme-hardware-software-co-design-delivered-a-large-inference-boost-for-sarvam-ais-sovereign-models | vendor blog |
| 20 | GENIE: Letting Coding Agents Out of the Bottle for Hardware Design | https://arxiv.org/abs/2612.15051 | preprint |
| 22 | TorchTPU: A Hybrid Eager/Compiled Architecture for Native PyTorch Execution on TPU | https://arxiv.org/abs/2610.24161 | preprint |
| 23 | ContractHIL-HLS: Contract-Aligned Multi-Agent Workflow with Hardware-in-the-Loop Feedback for HLS Design | https://arxiv.org/abs/2607.25283 | preprint |

### Paywalled

*Full text requires a subscription or payment; kept here for provenance (moved 2027-01-01).*

| # | Source | URL | Type |
|---|---|---|---|
| 4 | LLMSGHD: Co-Designing LLM Software and Hardware for Efficient Inference (TACO) | https://dl.acm.org/doi/10.1145/3820045 | journal |
| 9 | Automatically Generating ML Compiler Backends from Tensor Accelerator ISA Descriptions (ACT, PACMLPL) | https://dl.acm.org/doi/10.1145/3839457 | journal |
| 10 | BACO: Co-exploration of Hardware Acceleration and Tensor Programs via Unified Compilation Interface (TODAES) | https://dl.acm.org/doi/10.1145/3799987 | journal |
| 21 | ARCADE: Closing the Loop in LLM-Based Hardware Generation (approximate arithmetic units, IEEE VTS) | https://www.computer.org/csdl/proceedings-article/vts/2026/11563407/2hpZIO121nG | conference |

