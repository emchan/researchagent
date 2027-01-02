# Latent Steering: Activation Engineering, Representation Engineering, and Latent Space Programming

Survey chapter, compiled 2026-12-30. "Latent steering" covers three adjacent literatures that share one mechanism — intervening on a model's internal representations at inference time instead of updating weights: **activation steering / representation engineering** for LLMs, **latent space programming (LSP)** for generative models broadly, and **representation steering for diffusion models**. Every claim below carries its source and date; items seen only via secondary lists are tagged [not-checked].

## The control-surface taxonomy

The AI Steerability 360 toolkit (ACL 2026 demo, [2026.acl-demo.43](https://aclanthology.org/2026.acl-demo.43.pdf)) organizes model control into four surfaces: **input** (prompt modification), **structural** (weights/architecture), **state** (activations and attention during the forward pass), and **output** (decoding). Latent steering is *state* control. The canonical operation (CMU CSD PhD blog, 2025-10-20; formalized in the RepE survey [arXiv:2502.19649](https://arxiv.org/abs/2502.19649)) is a shift along a concept direction:

`h'(x) = h(x) + α·v` — where `v` encodes a concept (honesty, refusal, sentiment, a behavior) in the residual stream and `α` sets strength. "From Weights to Activations: Is Steering the Next Frontier of Adaptation?" (ACL 2026, [2026.acl-long.1377](https://aclanthology.org/2026.acl-long.1377.pdf)) argues steering should be classified *as an adaptation paradigm* alongside fine-tuning and prompting: local, reversible, no parameter updates.

## Method families

| Family | Method | Source (date) | Mechanism |
|---|---|---|---|
| Difference-based | Activation Addition (ActAdd) | Turner et al. 2023, [arXiv:2308.10248](https://arxiv.org/abs/2308.10248) | Single direction: mean activation difference between contrasting prompt pairs ("love" vs "hate") |
| Difference-based | Contrastive Activation Addition (CAA) | Rimsky et al. 2024 | Mean-diff averaged over many positive/negative pairs per behavior; the standard baseline |
| Conditional | Conditional activation steering ("Programming Refusal") | [arXiv:2409.05907](https://arxiv.org/abs/2409.05907), ICLR 2025 | Input-dependent gating: the vector's effect is conditioned on the prompt, not added uniformly |
| Learned (fixed direction) | RePS / BiPO | [arXiv:2505.20809](https://arxiv.org/abs/2505.20809), NeurIPS 2025 [not-checked] | Bidirectional preference objective (steer + suppress) trains a low-rank, reference-free steering map |
| Learned (generated) | HyperSteer | [arXiv:2506.03292](https://arxiv.org/abs/2506.03292), 2025 (Stanford NLP) | Hypernetwork generates a steering vector conditioned on the natural-language steering prompt; scales log-linearly with #training prompts; matches steering-via-prompting on AxBench |
| Learned (gain field) | PSR "Steer Like the LLM" | [arXiv:2605.03907](https://arxiv.org/abs/2605.03907), ICML 2026 [not-checked] | Distills the token-specific gain that real prompting induces — a learned per-token coefficient field on a fixed direction |
| Learned (contextual) | Contextual Linear Activation Steering | [arXiv:2604.24693](https://arxiv.org/abs/2604.24693), 2026 [not-checked] | Projection conditioned on prompt embedding; stable multi-turn coherence with >98% MMLU preserved [not-checked] |
| Reading / monitoring | Representation Engineering (RepE) | Zou et al., [arXiv:2310.01405](https://arxiv.org/abs/2310.01405), 2023-10 | Population-level representations: probe directions to *read* concepts; LoRRA adapters to make control permanent via weights |
| Reading / monitoring | Function vectors; task vectors; circuit breakers | Todd et al. 2024; Hendel et al. 2023; NeurIPS 2024 [not-checked — arXiv IDs not verified here] | Direction-from-prompt-differences; task arithmetic; representation-space alignment for safety |
| Weight-side | LoRRA / fine-tuning | RepE paper (2023-10) | Trains adapters so activations move along the target direction by themselves (permanent, not reversible) |

Combining vectors for different concepts produces unpredictable interactions — effects interfere (noted in the RepE survey [arXiv:2502.17601](https://arxiv.org/abs/2502.17601), citing Xiao et al. 2024a; Wolf et al. 2024). Surveys and unifications: [arXiv:2502.17601](https://arxiv.org/abs/2502.17601) (survey + research challenges), [arXiv:2502.02716](https://arxiv.org/abs/2502.02716) (unified framework + evaluation), [arXiv:2502.19649](https://arxiv.org/abs/2502.19649) (taxonomy; concept operator → steering function formalism).

## Reliability evidence — what actually holds up

| Finding | Source (date) | Implication |
|---|---|---|
| 36 models / 14 families tested: substantial variability; many families show no improvement or degradation even after tuning; "fundamental flaws" in generalization assumptions | *Steering off Course*, ACL 2025 ([2025.acl-long.974](https://aclanthology.org/2025.acl-long.974.pdf)) | Steering is not a reliable scalable solution as-is; per-model validation required |
| Steerability is highly variable in-distribution; largely a property of the *dataset*, not the model; brittle OOD for several concepts | *Analysing the Generalisation and Reliability of Steering Vectors*, NeurIPS 2024 | Construct-set choice dominates reported success |
| Simple separation metrics strongly correlate with downstream steerability (synthetic superposition evidence) | *Signatures of Steerability in Activation Space*, AACL 2026 ([2026.aacl-short.18](https://aclanthology.org/2026.aacl-short.18.pdf)) | Practical pre-diagnostic: measure separability before trusting a vector |
| Steering framed as an adaptation paradigm with functional criteria vs fine-tuning/prompting | ACL 2026 ([2026.acl-long.1377](https://aclanthology.org/2026.acl-long.1377.pdf)) | Positions reversible activation control between prompting and weight updates |

## Beyond LLMs: latent space programming and diffusion steering

**Latent Space Programming (LSP)** — Carnegie Mellon (Jaiswal, Bagchi, Hebert, Pathak), project page published 2026-12-29, full paper "to be released soon" (latent-space-programming.github.io, accessed 2026-12-30). The LLM writes a *latent program* that inspects and modifies a **frozen** generative model's internal states mid-generation: re-noising selected spatiotemporal patches, steering attention with time-specific prompts, gradient-nudging latents toward measured objectives; the LLM reviews each render and revises. Skills: feature transport, local denoising, attention steering, latent refinement, scene memory, sample reuse, motion planning. Modalities/models: video (MiniMax-H3), audio (AudioX-MAF), protein folding (ESMFold2 — steering open vs closed FlgA conformations), 3D virtual staining (CELL-Diff3D), robot policies (GR00T N1.6, π0.5), image editing (Qwen-Image-2.1, training-free T2I pathway). Author-reported: Physics-IQ Verified image-to-video 39.8% → 61.1% (Sol 6.2) / 64.9% (Astra); IVEBench Short 0.698→0.733, Long 0.713→0.756 (both above the leaderboard best); Physics-IQ Verified video-to-video 47.9→68.4 (Sol) / 72.2 (Astra, prev best 66.1); World Models' Last Exam in Physics 54.9→70.2/70.5 (prev best 62.17) — previous best beaten on 3/3 physics tests; AudioTime count error −38%, duration error −34%; DynaCell mask mAP 0.611→0.707 [not-checked — author claims, no independent replication; comparison caveat (independent coverage 2026-12-31): baselines used best-of-8 prompt-selected samples while LSP used up to five LLM revision rounds, compute is unreported, and the scores were absent from the public leaderboard at check time; paper/code still pending]. Lineage: Weight-Space Programming (rikiyat.github.io blog), Latent Programmer (Hong et al., ICML 2021), Searching Latent Program Spaces (NeurIPS 2025), *Latent Programming Horizons in Coding Agents* ([arXiv:2607.05188](https://arxiv.org/abs/2607.05188) — residual-stream probes decode program correctness with AUC up to 0.83).

**Diffusion representation steering:** *Generalization of Diffusion Models Arises with a Balanced Representation Space* (ICLR 2026) uses representation structure to detect memorization and enables training-free editing via representation steering (repo [la0ka1/diffusion-gen-from-rep](https://github.com/la0ka1/diffusion-gen-from-rep)). Representation-conditioned diffusion control explored in [arXiv:2605.27343](https://arxiv.org/abs/2605.27343) [not-checked].

## Tooling & repos (accessed 2026-12-30)

| Repo | Focus | Notes |
|---|---|---|
| [andyzoujm/representation-engineering](https://github.com/andyzoujm/representation-engineering) | Official RepE (MIT) | `repe` / `repe_eval` packages, LoRRA fine-tuning, RepReading/RepControl pipelines |
| [IBM-Labs/activation-steering](https://github.com/IBM-Labs/activation-steering) | ICLR 2025 companion library | `pca_pairwise` extraction; Colab demos; pairs with arXiv:2409.05907 |
| [steering-vectors/steering-vectors](https://github.com/steering-vectors/steering-vectors) | PyPI + HF | CAA sycophancy example notebook; GPT/LLaMA/Gemma/Mistral/Pythia |
| [rotalabs/rotalabs-steer](https://github.com/rotalabs/rotalabs-steer) | Agent behavior control | refusal, uncertainty, tool restraint, instruction hierarchy; HF vector hub |
| [vgel/repeng](https://github.com/vgel/repeng) | PyPI control vectors | "train a vector in under sixty seconds" |
| [UKGovernmentBEIS/vllm-lens](https://github.com/UKGovernmentBEIS/vllm-lens) | Serving-scale steering in vLLM | TP/PP, continuous batches; activation oracles, causal tracing, Garçon-inspired hooks |
| [ZJU-REAL/EasySteer](https://github.com/ZJU-REAL/EasySteer) | EMNLP 2026 unified framework | vLLM v0.29 V2 runner; prefix-cache-compatible; declarative `SteeringSpec`/`ApplySpec` |
| [DLR-SC/style-vectors-for-steering-llms](https://github.com/DLR-SC/style-vectors-for-steering-llms) | EACL 2024 Findings style vectors | GoEmotions / Yelp / Shakespeare scripts |
| [andrwlinx/steerlab](https://github.com/andrwlinx/steerlab) | mean-diff & PCA injection | MPS-friendly; Llama/Qwen/Gemma/GPT decoder registry |
| [Mihaiii/llm_steer](https://github.com/Mihaiii/llm_steer) | Minimal PyPI API | `Steer.add(layer_idx, coeff, text)` |
| [EigenformAI/modulo](https://github.com/EigenformAI/modulo) | **Self-steering agents** | local models steer their *own* activations via `steer(concept, strength)`; changes decay and are reversible — see [agentomics](../agentomics/index.html) |
| [stanfordnlp/axbench](https://github.com/stanfordnlp/axbench) | Steering evaluation suite | AxBench; HyperSteer training/eval data |
| [la0ka1/diffusion-gen-from-rep](https://github.com/la0ka1/diffusion-gen-from-rep) | ICLR 2026 diffusion representation steering | memorization detection + training-free editing |
| [dlmastery.github.io/steeringresearch](https://dlmastery.github.io/steeringresearch/awesome-steering.html) | Curated survey list | entries self-tagged NEEDS VERIFICATION |

## Training-free adaptation and the training-rack question

Steering and LoRA adapters are not only control mechanisms — they are the serving-side
economics of adaptation: multi-LoRA systems serve thousands of adapters from one base
model (S-LoRA, dLoRA, LoRAServe — production traces show >1,000 adapters with the top 5
carrying >70% of traffic), and training-free alignment (PaLRS, constitutional adapters)
replaces preference-optimization runs with inference-time objects whose strength is a
dial, not a retrain. The disruption assessment of how these methods — together with
weak-fabric MoE variants, CXL/NVMe pooled memory for specialization, backprop-free
optimization (ES/zeroth-order), LPDDR capacity-over-FLOPS machines, numeric-format
innovation (NVFP4/MXFP4), and the rollout equation showing RL training is
majority-inference — erode NVIDIA's training-rack moat lives in
[disruptive ch. 32](../disruptive/index.html#deepdive-32-nvidia-training-moat).

## Open problems

1. **Generalization** — steering vectors are dataset-bound and brittle OOD (NeurIPS 2024; ACL 2025); no agreed construct-validation protocol yet.
2. **Interference** — combining concept vectors produces unpredictable interactions; superposition geometry not well understood (RepE survey).
3. **Evaluation standardization** — AxBench is the emerging common ground; most claims remain per-paper benchmarks [not-checked where tagged].
4. **Safety double-edge** — the same reversible control that aligns can strip safeguards; conditional steering (ICLR 2025) targets refusal, but direction-finding is symmetric.
5. **Self-steering agents** — modulo-style activation self-control raises governance questions for agent fleets (see [agentomics](../agentomics/index.html)); LSP extends control to whole generative pipelines with weights frozen.

<div class="takeaways"><strong>Takeaways — latent steering</strong>- One mechanism, three literatures: state-space intervention (activations/latents) as inference-time control.- Method axis: fixed direction (ActAdd/CAA) → conditional → learned (RePS/HyperSteer/PSR) → reading probes (RepE) → weight-side permanence (LoRRA).- Reliability is the weak point: 36-model audit (ACL 2025) shows large variance; separation metrics (AACL 2026) are the practical pre-diagnostic.- LSP (CMU, 2026-12-29) generalizes the idea to any frozen generative model — author-reported benchmark gains pending paper + replication [not-checked].</div>
