# Guardrails: guard models, constitutional classifiers, tool-call interception, IPI defenses

**Problem statement.** "How do we constrain an LLM/agent to safe, on-policy behavior at inference time?" Guardrails are the external control layer: guard models that classify input/output, constitutional classifiers trained from natural-language rules, tool-call interception, and indirect-prompt-injection (IPI) defenses. The 2024-2026 arc: from single-turn moderation (Llama Guard) to *execution-time structural intervention* on agent tool calls — and the consistent finding is that **guardrails beat system-prompt defenses**, especially for the strongest models (which already internalize safety and gain ~nothing from added instructions).

## How it works (mechanism, quantified)

**Guard models & constitutional classifiers.** Constitutional Classifiers (Anthropic, arXiv:2501.18837) train safeguards on synthetic data generated from natural-language rules (a "constitution"); they cut jailbreak success rate from 86% to <5% for only a 0.38% absolute increase in production-traffic refusals and 23.7% inference overhead. Llama Guard (arXiv:2312.06674) is an instruction-tuned Llama2-7b input/output safeguard. NeMo Guardrails (NVIDIA, arXiv:2310.10501) provides programmable "rails" via Colang.

**Agent guardrails (LlamaFirewall).** Meta's LlamaFirewall (arXiv:2505.03574) layers PromptGuard 2 (86M DeBERTa jailbreak detector), Agent Alignment Checks (chain-of-thought auditor), and CodeShield (static analysis). On AgentDojo, combined guardrails cut attack success rate from 17.6% to 1.75% (>90% reduction) with utility dropping only 47.7% → 42.7%.

**Tool-call interception.** GuardianAgentBench (arXiv:2607.20982) shows guardrails around tool calls recover 19.9% of failures at 0.5% false-positive rate, and *outperform system-prompt defenses for every model* — the gap is widest for the strongest models (Claude Opus 4.5: +5.3 points). ToolSafe/TS-Guard (arXiv:2601.10156) reduces harmful tool invocations by 65% on average.

**IPI defenses.** AgentSentry (arXiv:2602.22724) uses temporal causal diagnostics to reach ASR 0% with 76.10% utility under attack. ICON (arXiv:2602.20708) reaches 0.4% ASR with >50% task-utility gain. NXDirection (arXiv:2612.11013) enforces an instruction/data boundary as a linear direction in the residual stream, cutting BIPIA ASR from 41.2% to 0.05% — training-free, open-weight only. ARGUS (arXiv:2605.03378) reduces ASR from 28.8% to 3.8% while preserving 87.5% clean utility.

## Current state of the art (2024-2026)

- **Guardrails > system prompts**, consistently, and the gap widens for stronger models.
- **IPI defense is now near-solved on benchmarks** (ASR 0-3.8%) but the utility/security trade-off remains.
- **The instruction/data boundary is learnable** — NXDirection shows it's a linear direction in the residual stream.
- **Guardrail feedback as a training signal** (TRIAD, SRGuard) closes the loop between guardrail and agent planning.

## Key players / vendors

- **Guard models:** Llama Guard (Meta), PromptGuard 2 (Meta), Constitutional Classifiers (Anthropic), NeMo Guardrails (NVIDIA), Guardrails AI, TruLens, Guidance.
- **Agent guardrails:** LlamaFirewall (Meta), AgentSentry, ICON, ToolSafe/TS-Guard, ARGUS, SRGuard, TRIAD.
- **Benchmarks:** AgentDojo, ASB, AgentHarm, TS-Bench, GuardianAgentBench (GABench), AgentLure.

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| Constitutional Classifiers jailbreak | 86% → <5% | arXiv:2501.18837 |
| Constitutional Classifiers overhead | 0.38% refusals, 23.7% inference | arXiv:2501.18837 |
| LlamaFirewall ASR (combined) | 17.6% → 1.75% (>90% drop) | arXiv:2505.03574 |
| LlamaFirewall utility cost | 47.7% → 42.7% | arXiv:2505.03574 |
| GuardianAgentBench guardrail recovery | 19.9% of failures | arXiv:2607.20982 |
| GuardianAgentBench false-positive rate | 0.5% | arXiv:2607.20982 |
| ToolSafe harmful-tool-call reduction | 65% | arXiv:2601.10156 |
| AgentSentry ASR / UA | 0% / 76.10% | arXiv:2602.22724 |
| ICON ASR / utility gain | 0.4% / >50% | arXiv:2602.20708 |
| NXDirection BIPIA ASR | 41.2% → 0.05% | arXiv:2612.11013 |
| ARGUS ASR / clean utility | 28.8% → 3.8% / 87.5% | arXiv:2605.03378 |
| TRIAD ASR | 10.42% | arXiv:2606.05805 |
| SRGuard ASR (AgentDojo) | 0.8% → 2.3% | arXiv:2612.12436 |

## Cross-links to sibling subprojects

- [ai-safety-sandbox-escape](#deepdive-11-security-ai-bug-discovery-era) — guardrails vs sandbox escape (the attack surface).
- [explainability-interpretability](#deepdive-10-workload-hardware-co-evolution) — internal steering as an alternative guardrail.
- [security-of-ai-code](#deepdive-08-security-of-ai-code) — CodeShield / insecure-code guardrails.
- [agentic-ecosystem](../agentic-ecosystem/index.html) — tool-call interception on coding agents.
- [academy](../academy/index.html) — foundation (what a guardrail / threat model is).

## Guardrail lens (topics 12/10)

Guardrail lens: the central empirical result is that **execution-time structural intervention (guardrails on tool calls) beats prompt-level defenses**, and the advantage grows with model strength — strong models already internalize safety, so added instructions add noise. The co-evolution lens (topic 10): guardrails are now an inference workload of their own (23.7% overhead for Constitutional Classifiers; PromptGuard 2 is a separate 86M model), so the safety stack itself consumes compute and must be cost-accounted.

## Honest gap list

- **The utility/security trade-off is real** — MELON reaches 1.6% ASR but only 10.9% attacked utility and 35% refusal.
- **Guardrail benchmarks may overstate defense** — AgentDojo focuses on a narrow attack class; OOD generalization is weak (arXiv:2502.15427).
- **Adaptive attackers can evade** — NXDirection/SRGuard assume fixed injection formats; adaptive attacks are future work.
- **Some references** (2501.18837, 2505.03574, 2310.10501, 2406.02622, 2502.15427, 2312.06674) located via arXiv search at access date 2026-12-19; the 2026 entries (2602.22724, 2602.20708, 2601.10156, 2605.03378, 2612.11013, 2607.20982, 2612.12436, 2606.05805) were located this run.

## Takeaways

- Guardrails are the external control layer; they beat system-prompt defenses, especially for strong models.
- Constitutional classifiers cut jailbreak ASR 86% → <5% for 0.38% refusal cost.
- Tool-call interception is the highest-leverage guardrail (19.9% failure recovery at 0.5% FPR).
- IPI defense is near-solved on benchmarks (ASR 0-3.8%) but the utility trade-off persists.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Constitutional Classifiers (Anthropic, 2025) — https://arxiv.org/abs/2501.18837 | arXiv | 86% → <5% jailbreak |
| 2 | LlamaFirewall (Meta, 2025) — https://arxiv.org/abs/2505.03574 | arXiv | ASR 17.6% → 1.75% |
| 3 | NeMo Guardrails (NVIDIA, 2023) — https://arxiv.org/abs/2310.10501 | arXiv | Programmable rails (Colang) |
| 4 | Llama Guard (Meta, 2023) — https://arxiv.org/abs/2312.06674 | arXiv | Input/output safeguard |
| 5 | Safeguarding LLMs: a survey (2024) — https://arxiv.org/abs/2406.02622 | arXiv | Systematic review |
| 6 | Adversarial Prompt Evaluation (IBM, 2025) — https://arxiv.org/abs/2502.15427 | arXiv | 15 defenses benchmarked |
| 7 | AgentSentry: Temporal Causal Diagnostics (2026) — https://arxiv.org/abs/2602.22724 | arXiv | ASR 0%, UA 76.10% |
| 8 | ICON: Inference-Time Correction (2026) — https://arxiv.org/abs/2602.20708 | arXiv | ASR 0.4%, +50% utility |
| 9 | ToolSafe / TS-Guard (2026) — https://arxiv.org/abs/2601.10156 | arXiv | 65% harmful-tool reduction |
| 10 | ARGUS: Context-Aware Injection Defense (2026) — https://arxiv.org/abs/2605.03378 | arXiv | ASR 28.8% → 3.8% |
| 11 | NXDirection: NX-bit in the residual stream (2026) — https://arxiv.org/abs/2612.11013 | arXiv | BIPIA 41.2% → 0.05% |
| 12 | GuardianAgentBench (2026) — https://arxiv.org/abs/2607.20982 | arXiv | 19.9% recovery, 0.5% FPR |
| 13 | SRGuard: Step-by-Step Reasoning Guard (2026) — https://arxiv.org/abs/2612.12436 | arXiv | ASR 0.8% → 2.3% |
| 14 | TRIAD: Guardrail Feedback Framework (2026) — https://arxiv.org/abs/2606.05805 | arXiv | ASR 10.42% |
