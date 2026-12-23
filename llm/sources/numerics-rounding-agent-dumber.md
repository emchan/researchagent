# "The agent is dumber": numerics, rounding, and cross-backend divergence

Research note, 2026-12-22. Question: why do agents behave worse (dumber) when numerics and
rounding differ — across precisions, batch sizes, GPU counts/types, vendors, and TP sizes —
and what can be done? Chain of causation first, then quantified evidence, then the agent-
specific amplification, then mitigations.

## 1. Causation chain

1. **FP addition is non-associative.** `(a+b)+c ≠ a+(b+c)` under finite precision; GPUs split
   large sums across SMs and the kernel's tiling/split-K strategy decides the addition order.
2. **Order changes with configuration.** Batch size changes kernel tiling (more SMs busy →
   different strategy, no split-K); tensor-parallel size changes reduction trees; GPU count/type
   changes SM counts and kernel selection; vendor libraries (cuBLAS vs rocBLAS vs Hygon DTK BLAS
   vs CPU) use different kernels entirely. Same prompt → different logits.
3. **Logit perturbations flip ties.** Top-1/top-2 gaps below the perturbation magnitude flip;
   perturbation scales with mantissa bits (measured 8.00× for BF16-vs-FP16, 8192× for
   FP16-vs-FP32 — matching mantissa-bit predictions).
4. **Reasoning models cascade.** A flipped early token diverges the chain of thought; rounding
   differences compound over long generations (measured up to 9,000-token length differences).
5. **Agents amplify.** One flipped token changes a tool call → divergent trajectory → different
   task outcome; multi-step loops compound per-step flip rates; LLM-as-judge evals and RL rollouts
   inherit the noise (training FSDP TP=1 vs rollout multi-GPU TP creates a probability mismatch
   that can degrade or collapse training).

## 2. Quantified evidence

- **NeurIPS 2025 (arXiv 2506.09501):** BF16 + greedy decoding, DeepSeek-R1-Distill-Qwen-7B:
  up to **9% accuracy variation** and **9,000-token response-length differences** purely from GPU
  count/type/eval batch size; root cause traced to non-associativity. Reasoning models worst.
- **arXiv 2611.19135 (margin regularisation):** flip rate 0.19% (Qwen2.5-0.5B FP16, B=1 vs B=32
  over 32,640 decision steps) vs identity control 0; batch invariance **happens accidentally** at
  certain sequence lengths (0% perturbation at 512, restored at 384/320) — a practitioner measuring
  at 512 concludes determinism exists; hinge penalisation of the top-1/top-2 gap cuts token flips
  35% and divergence 53.8%→38.1% **at a cost of 1.3–2.9 accuracy points**.
- **arXiv 2609.25624:** fused-upcast GEMM kernels (16-bit weights loaded, upcast to FP32 in
  registers, IEEE-754 accumulation, reduction order a pure function of problem shape) give
  **bitwise-identical linear-layer outputs across Ampere/Ada/Hopper**, 1.17–3.1× faster than the
  state-of-the-art mitigation; vendor GEMMs are not batch-invariant.
- **TBIK (PMLR v306, zhang26ag):** tree-based invariant kernels guarantee bitwise-identical
  results **across TP sizes**; motivates RL training-inference mismatch (FSDP TP=1 training vs
  multi-GPU TP rollout) degrading/collapsing training.
- **Serving frameworks:** vLLM batch-invariance (beta, issue #27433), SGLang deterministic
  inference docs, LLM-42 (SOSP 2026, verified speculation for determinism): the naive fix
  (disable dynamic batching) severely degrades throughput — determinism is bought with perf.
- **Modular handbook:** temperature=0 does not guarantee repeatable outputs; batch size changes
  reduction order (split-K tiling strategies add the same numbers in different orders).

## 3. Where the dumber-agent risk concentrates

- **Precision migration:** BF16→FP16→FP32 changes mantissa bits (8×/8192× perturbation steps);
  FP8 (E4M3/E5M2), MXFP4/NVFP4, INT4 quantisation shrink the mantissa further — accuracy
  comparisons across precisions/backends are meaningless without a flip-rate baseline.
- **Vendor/backend migration:** CUDA→ROCm→Hygon DTK→CPU changes GEMM kernels and reduction
  orders; agents tuned on one backend can measurably degrade on another even at identical nominal
  precision (see hwaccel notes: hygon-xpu, dpu-ipu-nic-containers).
- **Parallelism migration:** TP size and GPU count change reduction trees; eval at TP=1 vs serving
  at TP=8 produces different behaviour (TBIK exists because of this).
- **RL and eval loops:** rollout/training probability mismatch (TBIK paper); judge-model noise
  from flip rates compounds over long horizons; agent trajectory divergence makes A/B tests of
  prompts/tools non-reproducible across configurations.
- **MoE routing and KV-cache quantisation** add further tie-flip surfaces (routing ties, cached
  K/V rounded differently per backend).

## 4. Mitigations and practice

1. **Batch-invariant kernels** (fixed reduction order per element regardless of batch): removes
   the batch-size axis; vLLM/SGLang expose it (beta); fused-upcast GEMM makes reduction order a
   function of problem shape only (bitwise cross-architecture).
2. **Shape-deterministic reduction (TBIK-class):** bitwise identical across TP sizes; closes the
   RL training-inference mismatch.
3. **Margin regularisation at fine-tune time:** hinge penalty on the top-1/top-2 logit gap scaled
   to the measured noise quantile — trades 1.3–2.9 accuracy points for 35% fewer flips.
4. **Pin the numerics in evals:** fixed batch/TP/GPU topology and sequence length when comparing
   backends; remember invariance at one shape does not imply invariance at another (accidental
   invariance warning).
5. **System-level tolerance where determinism is unaffordable:** majority vote / self-consistency,
   retry-with-backoff on tool-call failures, judge ensembles; accept nondeterminism but measure
   flip rates rather than assuming 0.
6. **Cross-backend parity suites:** bitwise GEMM/attention parity tests per backend migration
   (CUDA vs ROCm vs DTK vs CPU), flip-rate baselines per precision before capability claims.
7. **Speculative decoding with verified speculation** (LLM-42) preserves the target distribution
   without paying full determinism cost where verification is exact.

## 5. Verdict

Containers and DPUs isolate *space*; numerics decide *behaviour*. An agent's competence is a
function of the whole numerical pipeline (precision, reduction order, TP, vendor kernels,
quantisation), not of the model weights alone; "the agent is dumber on backend X" is usually a
rounding-order statement, not an architecture statement. Determinism is achievable (batch-invariant
and shape-deterministic kernels exist and are fast) but is bought with engineering and, for
margin-regularised models, with accuracy.

## Sources

- arXiv 2506.09501 / NeurIPS 2025: Understanding and Mitigating Numerical Sources of Nondeterminism
  in LLM Inference (9% accuracy / 9,000-token variation; non-associativity root cause).
- arXiv 2611.19135: margin regularisation vs batch-induced token flips (mantissa-bit scaling,
  accidental invariance, flip-rate tables).
- arXiv 2609.25624: fused-upcast GEMM, bitwise cross-architecture reproducibility, 1.17–3.1× speed.
- PMLR v306 (zhang26ag): TBIK tree-based invariant kernels across TP sizes; RL mismatch.
- vLLM batch-invariance docs (beta, issue #27433); SGLang deterministic-inference docs;
  Modular LLM Inference Handbook (deterministic inference); LLM-42 (SOSP 2026, verified speculation).
- Cross-links: hwaccel docs hygon-xpu (DTK GEMM divergence), dpu-ipu-nic-containers (offload
  timing), containerization-open-problems (evidence destruction).
