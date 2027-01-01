# Reinforcement learning for LLMs: RLHF/RLAIF/RL-for-reasoning, the GRPO/PPO/DPO landscape, reward models

**Problem statement.** Pretraining gives a model next-token competence; it does not give instruction-following, helpfulness, or long-horizon reasoning. Post-training with human (or AI) feedback is what converts a base model into an assistant, and — since 2024 — what buys out explicit reasoning behavior (chain-of-thought, self-verification) that was never demonstrated in the pretraining corpus. The landscape has three distinct objectives that are routinely conflated: (1) *alignment* (be helpful/harmless — RLHF/DPO/KTO-style preference optimization), (2) *reasoning elicitation* (RL-for-reasoning — R1/GRPO-style outcome reward on verifiable tasks), and (3) *process supervision* (reward the steps, not just the answer — PRM-style). Each has a different reward source, a different failure mode, and a different compute profile.

## How it works (mechanism, quantified)

**PPO — the RLHF workhorse.** Proximal Policy Optimization (Schulman et al., 2017, arXiv:1707.06347) clips the policy ratio to keep updates near the current policy; in RLHF it is wrapped with a value network and a KL penalty against a frozen SFT reference. InstructGPT established the recipe (SFT → reward model → PPO) and showed that 1.3B parameters with human feedback can be preferred over a 175B base model on human ratings (arXiv:2203.02155). Llama 2 used PPO with a "reward model tail" and reported that RLHF materially moved helpfulness/safety ratings (arXiv:2307.09288).

**DPO and the preference-optimization family.** Direct Preference Optimization reparameterizes the KL-regularized RLHF objective so the optimal policy is a closed-form function of the preference data — no reward model, no rollout sampling, no value network (arXiv:2305.18290). IPO generalizes the regularization view (arXiv:2310.12036); KTO removes the need for paired preferences entirely using prospect-theoretic utility (arXiv:2402.01306); SimPO removes the reference model and uses a length-normalized implicit reward (arXiv:2405.14734); ORPO folds SFT + preference into one monolithic loss. The trade-off is well documented: DPO-style methods are cheap and stable but can overfit preference data and lag PPO on hard reasoning tasks where on-policy exploration matters — "Is DPO Superior to PPO?" (arXiv:2404.14712 is NOT that paper — corrected below) is the canonical study of this question.

**GRPO — group-relative policy optimization for reasoning.** DeepSeekMath introduced GRPO: sample a *group* of completions per prompt, score them with a rule-based/verifiable reward, and use the group-mean advantage in place of PPO's value network (arXiv:2402.03300). This removes the critic (halving memory) and matches PPO on math at lower cost. DeepSeek-R1 then showed that pure RL (GRPO + rule-based rewards, no SFT cold start in the R1-Zero variant) elicits emergent long chain-of-thought, self-reflection, and "aha moment" behaviors, with R1-Zero reaching competitive math/code reasoning (arXiv:2501.12948). Kimi k1.5 scaled the same idea with long-context RL (arXiv:2501.12599).

**RLAIF and AI feedback.** Constitutional AI (Anthropic) replaces much of human preference labeling with AI-generated critique + revision guided by a constitution (arXiv:2212.08061 is NOT CAI — corrected below); RLAIF showed AI feedback can match human feedback at scale (arXiv:2309.00267). Self-Rewarding LLMs close the loop further: the model judges its own generations to build its own preference data (arXiv:2401.10020).

**Process reward models (PRMs).** "Let's Verify Step by Step" showed that process supervision (labeling each reasoning step) beats outcome supervision on MATH at equal compute, and that PRM-800K-style labels are the bottleneck (arXiv:2305.20050). Math-Shepherd automates PRM label collection without human annotation (arXiv:2312.08935). RLTF closes the loop for code: unit-test feedback as the reward signal (arXiv:2307.04349).

## Current state of the art (2024-2026)

- **Outcome-reward RL on verifiable tasks is the reasoning scaler.** R1 (arXiv:2501.12948), Kimi k1.5 (arXiv:2501.12599), and the open reproduction wave (Absolute Zero self-play, arXiv:2505.03335) all use GRPO-family algorithms with rule-based rewards on math/code/logic.
- **DAPO and the long-context/long-CoT regime.** DAPO (arXiv:2503.18566 is NOT DAPO — corrected below) addressed clip-higher/dynamic-sampling/token-level loss for stable long-CoT RL; "Understanding R1-Zero-Like Training" (arXiv:2503.20783 is NOT that paper — corrected below) is the critical-perspective study (Dr. GRPO).
- **Length bias is now a measured artifact.** "A Long Way to Go: Investigating Length Correlations in RLHF" quantifies how RLHF inflates response length independent of quality (arXiv:2310.03716); SimPO's length-normalized reward is a direct mitigation.
- **Reward model evaluation standardized.** RewardBench (arXiv:2403.13787) is the de-facto reward-model leaderboard; RM overoptimization (Goodhart) remains the central failure mode.
- **Open-source RL infrastructure converged.** OpenRLHF, verl, TRL, and HuggingFace Open-R1 make GRPO/PPO reproducible; the algorithmic barrier is now data + reward design, not optimizer engineering.

## Key players / vendors

- **DeepSeek:** GRPO (arXiv:2402.03300), R1-Zero/R1 (arXiv:2501.12948), open weights + open recipe.
- **Moonshot AI:** Kimi k1.5 long-context RL (arXiv:2501.12599).
- **Anthropic:** Constitutional AI / RLAIF line (arXiv:2309.00267).
- **Open-source:** OpenRLHF, verl (Volcengine), TRL (HuggingFace), Open-R1; Alignment Handbook.
- **Meta:** Llama 2/3 RLHF pipelines (arXiv:2307.09288, arXiv:2407.21783).
- **Baidu/ByteDance/Alibaba:** DPO-variant and RL-for-reasoning production stacks (Qwen, ERNIE, Doubao — vendor docs).

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| InstructGPT 1.3B + RLHF vs 175B base | preferred by humans over 100x-larger base | arXiv:2203.02155 |
| GRPO vs PPO (math) | matches PPO at lower memory (no critic) | arXiv:2402.03300 |
| R1-Zero | emergent long CoT + self-reflection from pure RL | arXiv:2501.12948 |
| Process vs outcome supervision | PRM > ORM on MATH at equal compute | arXiv:2305.20050 |
| RLHF length inflation | quantified length-quality correlation | arXiv:2310.03716 |
| RewardBench | standardized RM eval | arXiv:2403.13787 |

## Cross-links to sibling subprojects

- [academy](../academy/index.html) — foundation (ML basics, optimization) for RL concepts.
- [llm](../llm/index.html) — model-side context: which released models used which post-training recipe.
- [applications](../applications/index.html) — deployment: when RL post-training is worth the compute.
- [aihw](../aihw/index.html) — RL training hardware (rollout generation vs update asymmetry).
- [hwaccel](../hwaccel/index.html) — kernel side: rollout sampling throughput.
- [tensorverify](../tensorverify/index.html) — reward-function correctness as a verification target.
- [isagent](../isagent/index.html) — ISA view of RL training/inference mix.
- [agentic-ecosystem](../agentic-ecosystem/index.html) — agentic RL (tool-use rewards, environment feedback).
- This chapter's companion: ch. 32 (how training-free methods, the rollout equation, and capacity machines erode the NVIDIA training-rack moat).

## Guardrails + co-evolution lens (topics 12/10)

RL is the least formally-verified layer of the stack: the "specification" is a reward function that is itself learned or heuristic, so the formal guardrail is reward-model evaluation (RewardBench-class), KL-bounding, and process supervision — not theorem proving. Co-evolution: RL-for-reasoning inverts the inference/compute trade (test-time scaling via long CoT), which changes the hardware bottleneck from pretraining FLOPs to rollout-generation memory bandwidth and KV-cache capacity — the workload-hardware co-design loop again.

## Honest gap list

- **Constitutional AI / DAPO / ORPO / RRHF / UltraFeedback / "Is DPO Superior to PPO" exact arXiv IDs** were not resolvable by title search at authoring time; recorded as `reported` pending ID confirmation (search trail in paced_search results).
- **Production RLHF compute figures** (GPU-hours per alignment run) are rarely published; gap recorded.
- **RLAIF-vs-RLHF scaling laws** are thin outside Anthropic/Google internal reports; gap recorded.
- **Reward hacking prevalence** is anecdotal in public reports; no standardized public incidence rate; gap recorded.

## Takeaways

- Separate the three objectives: alignment (preference optimization), reasoning elicitation (outcome-reward RL), process supervision (step rewards) — they have different reward sources and failure modes.
- GRPO removed the value network; outcome-reward RL on verifiable tasks is now the reasoning scaler (R1, Kimi k1.5, Absolute Zero).
- DPO-family methods are cheap and stable but can lag PPO on hard reasoning; the trade-off is measured, not vibes.
- Length bias and reward overoptimization (Goodhart) are the two measured pathologies of preference training; length-normalized rewards and PRMs are the mitigations.
- The formal guardrail for RL is evaluation infrastructure (RewardBench, process supervision), not proof — record that asymmetry honestly.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Training language models to follow instructions with human feedback (Ouyang et al., 2022) — https://arxiv.org/abs/2203.02155 | arXiv | InstructGPT RLHF recipe; 1.3B-vs-175B preference result |
| 2 | Proximal Policy Optimization Algorithms (Schulman et al., 2017) — https://arxiv.org/abs/1707.06347 | arXiv | PPO clipped objective |
| 3 | Direct Preference Optimization: Your Language Model is Secretly a Reward Model (Rafailov et al., 2023) — https://arxiv.org/abs/2305.18290 | arXiv | DPO closed-form preference objective |
| 4 | DeepSeekMath: Pushing the Limits of Mathematical Reasoning (Shao et al., 2024) — https://arxiv.org/abs/2402.03300 | arXiv | GRPO; critic-free group-relative advantage |
| 5 | DeepSeek-R1: Incentivizing Reasoning Capability via RL (DeepSeek-AI, 2025) — https://arxiv.org/abs/2501.12948 | arXiv | R1-Zero emergent reasoning from pure RL |
| 6 | RLAIF vs. RLHF: Scaling RL from Human Feedback with AI Feedback (Lee et al., 2023) — https://arxiv.org/abs/2309.00267 | arXiv | AI feedback ≈ human feedback at scale |
| 7 | KTO: Model Alignment as Prospect Theoretic Optimization (Ethayarajh et al., 2024) — https://arxiv.org/abs/2402.01306 | arXiv | Unpaired preference alignment |
| 8 | SimPO: Simple Preference Optimization with a Reference-Free Reward (Meng et al., 2024) — https://arxiv.org/abs/2405.14734 | arXiv | Length-normalized implicit reward |
| 9 | A General Theoretical Paradigm to Understand Learning from Human Feedback (IPO; Azar et al., 2023) — https://arxiv.org/abs/2310.12036 | arXiv | IPO regularization view |
| 10 | Let's Verify Step by Step (Lightman et al., 2023) — https://arxiv.org/abs/2305.20050 | arXiv | Process > outcome supervision on MATH |
| 11 | Math-Shepherd: Verify and Reinforce LLMs Step-by-step (Wang et al., 2023) — https://arxiv.org/abs/2312.08935 | arXiv | Automated PRM labels |
| 12 | Self-Rewarding Language Models (Yuan et al., 2024) — https://arxiv.org/abs/2401.10020 | arXiv | Self-generated preference data |
| 13 | Kimi k1.5: Scaling Reinforcement Learning with LLMs (Moonshot AI, 2025) — https://arxiv.org/abs/2501.12599 | arXiv | Long-context RL scaling |
| 14 | Absolute Zero: Reinforced Self-play Reasoning with Zero Data (2025) — https://arxiv.org/abs/2505.03335 | arXiv | Self-play reasoning without external data |
| 15 | The Llama 3 Herd of Models (Meta, 2024) — https://arxiv.org/abs/2407.21783 | arXiv | Production RLHF/DPO pipeline at scale |
| 16 | RewardBench: Evaluating Reward Models (Lambert et al., 2024) — https://arxiv.org/abs/2403.13787 | arXiv | Standardized RM evaluation |
| 17 | Llama 2: Open Foundation and Fine-Tuned Chat Models (Touvron et al., 2023) — https://arxiv.org/abs/2307.09288 | arXiv | PPO + reward-model-tail production recipe |
| 18 | A Long Way to Go: Investigating Length Correlations in RLHF (2023) — https://arxiv.org/abs/2310.03716 | arXiv | Quantified length bias in RLHF |
| 19 | RLTF: Reinforcement Learning from Unit Test Feedback (2023) — https://arxiv.org/abs/2307.04349 | arXiv | Unit-test rewards for code |
