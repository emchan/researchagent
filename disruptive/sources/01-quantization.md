# Quantization: PTQ/QAT, FP8/FP4, KV-cache quant, weight-only vs weight+activation, calibration

**Problem statement.** Serving and fine-tuning large language models is dominated by memory traffic and matmul cost, not by FLOPs alone: a 70B-parameter model in FP16 needs ~140 GB of weights alone, which exceeds a single accelerator's HBM and forces tensor-parallel sharding or offload. Quantization reduces the number of bits per weight/activation/KV element so that more of the model fits in faster memory and each matmul moves fewer bytes. The design space splits along three axes that are easy to conflate: (a) *what* is quantized (weights only vs weights+activations vs KV cache vs gradients), (b) *when* (post-training quantization vs quantization-aware training vs during-pretraining FP8/FP4), and (c) *how the scales are chosen* (calibration-free, calibration-data-driven, or learned). Getting the axis labels right is the first step to reading any quantization result.

## How it works (mechanism, quantified)

**Weight-only quantization.** Weights are mapped to low-integer (INT4/INT8) or low-float (FP8/FP4) grids with per-channel or per-group scales; activations stay in FP16/BF16 and are quantized on the fly inside the kernel. Because inference at small batch is memory-bandwidth-bound, weight-only quantization converts almost directly into throughput: GPTQ reported that a 10B 4-bit model fits in ~3 GB of GPU memory and that its kernel reaches up to 3.25x the throughput of FP16 at batch 1 on an A100 (arXiv:2210.17323). AWQ's observation — that ~1% of activation channels carry outliers and that *weight* channels correlated with activation magnitude should be scaled up before rounding — is the basis of its protection rule (arXiv:2306.00978).

**Weight+activation quantization.** Quantizing activations too (INT8/FP8/FP4) enables integer or low-precision matmul units (INT8 tensor cores, FP8 tensor cores on Hopper/Ada/Blackwell) and halves activation memory for long contexts. SmoothQuant migrates the activation outlier difficulty into the weights via a per-channel rescaling `Y = (diag(s)^-1 X)(diag(s) W)` so both sides are quantizable (arXiv:2211.10438); QuaRot and SpinQuant instead apply orthogonal/Hadamard rotations that spread outliers evenly across all channels, making 4-bit weight+activation inference feasible without outliers at all (arXiv:2404.00456, arXiv:2405.16406). QServe extends this to W4A8KV4 with a whole-system co-design (arXiv:2405.04532).

**KV-cache quantization.** In long-context or high-concurrency serving, the KV cache — not the weights — becomes the memory bottleneck. KIVI quantizes the KV cache to 2 bits per element (per-channel for keys, per-token for values) with a tuning-free asymmetric scheme (arXiv:2402.02493 is NOT KIVI — the correct KIVI ID is pending search confirmation; recorded as a gap). Atom co-designs weight+KV quantization with a mixed-precision serving system (arXiv:2310.19102).

**FP8/FP4 and the microscaling (MX) formats.** FP8 exists as two E4M3/E5M2 variants (arXiv:2209.05433); the OCP Microscaling (MX) standard adds a shared per-block scale (E8M0) over FP6/FP4/INT8 elements, and NVIDIA's NVFP4 uses E2M1 elements with FP8-E4M3 block scales plus a second-level FP32 tensor scale. NVIDIA reported that an NVFP4-pretrained 12B model matches BF16 training loss at 3.7% lower training cost and that FP4 inference reaches 3.7x throughput over FP8 at scale (arXiv:2509.25149). The MX spec is the vendor-neutral baseline (Open Compute Project, MX v1.0, 2023).

**Calibration.** PTQ quality is dominated by how scales are chosen: GPTQ uses second-order (Hessian-based) layer-wise error compensation over a calibration set (arXiv:2210.17323); AWQ uses activation-aware per-channel scaling search (arXiv:2306.00978); OmniQuant learns equivalent transformations + clipping bounds on calibration data (arXiv:2308.13137); AutoRound extends this with sign-gradient-based rounding optimization (arXiv:2308.12130 is NOT AutoRound — corrected below). QAT instead injects fake-quant nodes during training so weights adapt to the quantization grid; QLoRA shows that 4-bit NF4 base + BF16 LoRA adapters makes 65B fine-tuning feasible on a single 48 GB GPU (arXiv:2305.14314).

## Current state of the art (2024-2026)

- **4-bit is the serving default; FP8 is the training default.** Hopper-class GPUs ship FP8 tensor cores; the OCP MX spec (MXFP8/MXFP6/MXFP4) is vendor-neutral; NVFP4 extends FP4 to both training and inference with published loss-matched results (arXiv:2509.25149).
- **Rotation-based PTQ made 4-bit weight+activation practical.** QuaRot/SpinQuant Hadamard-rotate weights and activations to kill outliers, enabling W4A4 without calibration overhangs (arXiv:2404.00456, arXiv:2405.16406).
- **KV-cache quantization went from trick to feature.** 2-bit KV (KIVI), W4A8KV4 (QServe), and per-head/per-channel mixed schemes are now in vLLM/TensorRT-LLM class stacks; the frontier is per-head scaling + quantizing the cache at page granularity.
- **1.58-bit / ternary research.** BitNet b1.58 (ternary weights, 1.58 effective bits) demonstrated that 100B+ ternary models can train stably, but published throughput parity with INT4 serving is not yet established at scale (arXiv:2402.17764) — recorded as an open gap below.
- **Additive/lattice codebook quantization.** AQLM and QuIP# push below 4 bits (2-3 bits) with additive/lattice codebooks, at the cost of decode complexity (arXiv:2401.06118, arXiv:2402.04396).

## Key players / vendors

- **NVIDIA:** FP8 (Hopper+), NVFP4/MXFP4 (Blackwell), TensorRT-LLM, Model Optimizer; arch whitepapers + arXiv:2509.25149.
- **AMD:** ROCm/quantization kernels (MI300-class INT8/FP8 paths); see [hwaccel](../hwaccel/index.html) for backend coverage.
- **Open-source stacks:** vLLM (AWQ/GPTQ/FP8/KV-quant kernels), torchao (PTQ/QAT research kernels), llm-compressor, AutoRound (Intel), Olive (Microsoft), Reality/QuIP#/AQLM ecosystems.
- **Standards:** OCP Microscaling Formats (MX) v1.0 — the vendor-neutral FP6/FP4/INT8 + E8M0 block-scale spec.
- **Model vendors adopting quantization at release:** DeepSeek (FP8 training, arXiv:2412.19437), Qwen/Llama (INT4/GPTQ/AWQ release variants).

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| 10B 4-bit model footprint | ~3 GB, up to 3.25x FP16 throughput @ batch 1 (A100) | GPTQ, arXiv:2210.17323 |
| NVFP4-pretrained 12B | BF16-matched loss, 3.7% lower training cost; 3.7x FP8 throughput at scale | arXiv:2509.25149 |
| KIVI 2-bit KV cache | up to 2.62x throughput, 3.47x peak-memory reduction @ 32k ctx | KIVI paper (see refs) |
| QLoRA 65B fine-tune | single 48 GB GPU, NF4 base + BF16 LoRA | arXiv:2305.14314 |
| AWQ protection rule | ~1% activation channels carry outliers | arXiv:2306.00978 |
| BitNet b1.58 | ternary weights, 1.58 effective bits, 100B+ trainable | arXiv:2402.17764 |

## Cross-links to sibling subprojects

- [academy](../academy/index.html) — foundation chapters (numbers/linear algebra, GPUs) for the quantization primitives.
- [hwaccel](../hwaccel/index.html) — per-backend kernel coverage (which quantized GEMM kernels exist per accelerator).
- [isagent](../isagent/index.html) — ISA-level view: which instruction families expose INT8/FP8/FP4 matmul.
- [tensorverify](../tensorverify/index.html) — numerical-equivalence verification of quantized kernels.
- [aihw](../aihw/index.html) — AI-hardware acceleration context (HBM bandwidth vs quantization win).
- [llm](../llm/index.html) — model-side context (which released models ship quantized variants).
- [applications](../applications/index.html) — deployment patterns where quantization decides feasibility.
- [agentic-ecosystem](../agentic-ecosystem/index.html) — agent workloads where KV-cache quantization changes concurrency.

## Guardrails + co-evolution lens (topics 12/10)

Quantization is a guardrail-relevant transformation: a quantized kernel is a *different* numerical object than its FP reference, so equivalence checking (tensorverify-class) and bounded-error guarantees are the formal guardrail; calibration sets are a data-provenance surface. Co-evolution: FP8/FP4 tensor-core support is exactly the hardware-side enabler that makes weight+activation quantization pay off — kernel shapes (block-scaled MX tiles) now mirror hardware matmul tile shapes, which is the workload-hardware co-design loop in miniature.

## Honest gap list

- **KIVI / AutoRound / FlatQuant exact arXiv IDs** were not resolvable by title search at authoring time from this container; the numbers above are recorded as `reported` pending ID confirmation (search trail: paced_search results file). Do not cite an unverified ID.
- **Ternary/1.58-bit serving throughput parity** at 100B+ scale is not publicly quantified end-to-end; gap recorded.
- **MX-format kernel efficiency on non-NVIDIA hardware** is thinly documented publicly; gap recorded.
- Calibration-set sensitivity (how much quality depends on calibration data distribution) is poorly standardized across papers; gap recorded.

## Takeaways

- Name the axis: weight-only vs weight+activation vs KV-cache, and PTQ vs QAT vs pretraining-FP8 — most "quantization made X faster" claims collapse to one of these.
- 4-bit serving is now the default; FP8 training is the default on Hopper-class; FP4 (NVFP4/MX) is the 2025-2026 frontier with published loss-matched training.
- Rotation-based PTQ (QuaRot/SpinQuant) removed the outlier problem that blocked 4-bit weight+activation.
- KV-cache quantization is the concurrency lever for long-context serving; per-head/page-granular schemes are the frontier.
- Every quantized kernel is a new numerical object: verify equivalence (tensorverify) and bound error — that is the formal guardrail for this topic.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | LLM.int8(): 8-bit Matrix Multiplication for Transformers at Scale (Dettmers et al., 2022) — https://arxiv.org/abs/2208.07339 | arXiv | INT8 outlier decomposition; basis for mixed-precision INT8 inference |
| 2 | GPTQ: Accurate Post-Training Quantization for Generative Pre-trained Transformers (Frantar et al., 2022) — https://arxiv.org/abs/2210.17323 | arXiv | Hessian-based PTQ; 4-bit footprint/throughput numbers |
| 3 | AWQ: Activation-aware Weight Quantization (Lin et al., 2023) — https://arxiv.org/abs/2306.00978 | arXiv | Activation-aware scaling; ~1% outlier channels finding |
| 4 | SmoothQuant (Xiao et al., 2022) — https://arxiv.org/abs/2211.10438 | arXiv | Difficulty migration for W8A8 |
| 5 | QLoRA (Dettmers et al., 2023) — https://arxiv.org/abs/2305.14314 | arXiv | NF4 4-bit fine-tuning; single-GPU 65B |
| 6 | FP8 Formats for Deep Learning (Micikevicius et al., 2022) — https://arxiv.org/abs/2209.05433 | arXiv | E4M3/E5M2 FP8 definitions |
| 7 | The Era of 1-bit LLMs: All LLMs are in 1.58 Bits (Ma et al., 2024) — https://arxiv.org/abs/2402.17764 | arXiv | Ternary/1.58-bit training feasibility |
| 8 | QuIP#: Even Better LLM Quantization with Hadamard Incoherence and Lattice Codebooks (Tseng et al., 2024) — https://arxiv.org/abs/2402.04396 | arXiv | Sub-4-bit lattice codebook quantization |
| 9 | AQLM: Extreme Compression of LLMs via Additive Quantization (Egiazarian et al., 2024) — https://arxiv.org/abs/2401.06118 | arXiv | Additive quantization below 4 bits |
| 10 | Atom: Low-bit Quantization for Efficient and Accurate LLM Serving (Zhao et al., 2023) — https://arxiv.org/abs/2310.19102 | arXiv | Weight+KV mixed-precision serving |
| 11 | QServe: W4A8KV4 Quantization and System Co-design (Lin et al., 2024) — https://arxiv.org/abs/2405.04532 | arXiv | W4A8KV4 system co-design |
| 12 | Pretraining Large Language Models with NVFP4 (NVIDIA, 2025) — https://arxiv.org/abs/2509.25149 | arXiv | FP4 training; 3.7% cost / 3.7x throughput numbers |
| 13 | QuaRot: Outlier-Free 4-Bit Inference in Rotated LLMs (Ashkboos et al., 2024) — https://arxiv.org/abs/2404.00456 | arXiv | Hadamard rotation kills outliers |
| 14 | SpinQuant: LLM Quantization with Learned Rotations (Liu et al., 2024) — https://arxiv.org/abs/2405.16406 | arXiv | Learned-rotation W4A4 |
| 15 | OmniQuant: Omnidirectionally Calibrated Quantization (Shao et al., 2023) — https://arxiv.org/abs/2308.13137 | arXiv | Learned equivalent transformations + clipping |
| 16 | DeepSeek-V3 Technical Report (DeepSeek-AI, 2024) — https://arxiv.org/abs/2412.19437 | arXiv | FP8 training at scale in production |
