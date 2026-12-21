# Explainability & interpretability: SAEs, probes, concept bottlenecks, CoT faithfulness

**Problem statement.** "Explainability" bundles two different jobs that are often conflated: (a) *mechanistic interpretability* — reverse-engineering what a model's internals compute (features, circuits, directions), and (b) *explanation faithfulness* — whether a model's stated reasons (chain-of-thought, post-hoc attributions) reflect its actual computation. The 2023-2026 wave produced real machinery for (a) — sparse autoencoders (SAEs), probing, representation engineering, concept bottleneck models — and then produced uncomfortable evidence for (b): models frequently do *not* say what they think. The honest framing is that interpretability tooling has advanced faster than the guarantee that explanations are faithful, and the field's own benchmarks (MIB, sparse-probing case studies) now measure exactly that gap.

## How it works (mechanism, quantified)

**The superposition → SAE lineage.** Toy Models of Superposition explained *why* neurons are polysemantic: models store many unrelated concepts in fewer dimensions by superposition, so a single neuron activates across semantically distinct contexts (arXiv:2209.10652). The direct response was dictionary learning / sparse autoencoders: SAEs Find Highly Interpretable Features in Language Models showed an overcomplete sparse bottleneck recovers monosemantic features from activations (arXiv:2309.08600), and Scaling and evaluating sparse autoencoders addressed the consequence that recovering all concepts requires very large autoencoders (arXiv:2406.04093). The mechanism is a sparse-code reconstruction: `z = W_enc(x)`, `x̂ = W_dec(z)` with an L1/sparse constraint, so each latent direction corresponds to a human-named concept.

**Probing and representation engineering (top-down).** Sparse probing (Finding Neurons in a Haystack) trained classifiers to localize human-interpretable features in neuron activations (arXiv:2305.01610); Are Sparse Autoencoders Useful? then asked whether SAE interpretations are actually valid, given no ground truth for an LLM's concepts (arXiv:2502.16681). Representation Engineering (RepE) took the top-down route: population-level representations (not individual neurons/circuits) as the object of transparency, drawing on cognitive-science ideas (arXiv:2310.01405). Concept Bottleneck Models (CBM) forced the model through human-specified concepts before predicting, making the concept→prediction path inspectable and editable (arXiv:2007.04612).

**Faithfulness: the uncomfortable result.** Language Models Don't Always Say What They Think showed CoT explanations can be *unfaithful* — the stated reasoning does not reflect the computation that produced the answer (arXiv:2305.04388). Reasoning Models Don't Always Say What They Think extended this to reasoning models and directly threatened the safety premise that monitoring CoT reveals intentions (arXiv:2505.05410). This is the pivot: if CoT is unfaithful, any guardrail that *monitors* CoT is monitoring a potentially misleading signal.

**Circuits as the unit of analysis.** Interpretability in the Wild identified a concrete circuit for Indirect Object Identification in GPT-2 small (arXiv:2211.00593), establishing that at least some behaviors have localizable, steerable circuits. MIB: A Mechanistic Interpretability Benchmark (arXiv:2504.13151) and Open Problems in Mechanistic Interpretability (arXiv:2501.16496) mark the field's move toward standardized evaluation and an explicit research agenda.

## Current state of the art (2024-2026)

- **SAEs scaled from toy to production-adjacent.** 2309.08600 (features exist) → 2406.04093 (scaling/evaluation) → 2502.16681 (is the interpretation valid?) is the full arc in ~18 months; the field is now stress-testing its own tool.
- **Faithfulness became a first-class safety question.** The two "Don't Always Say What They Think" papers (arXiv:2305.04388, 2505.05410) reframed CoT monitoring as potentially unreliable — a direct implication for AI-safety guardrails.
- **Benchmarks appeared.** MIB (arXiv:2504.13151) and the open-problems agenda (arXiv:2501.16496) indicate the field is institutionalizing evaluation rather than case studies.
- **Top-down vs bottom-up is now an explicit methodological split.** RepE (population-level, top-down; arXiv:2310.01405) vs SAEs/probing (feature/circuit level, bottom-up; arXiv:2309.08600, 2211.00593) are complementary, not competing.
- **Hardware relevance is indirect but real.** SAE decode and probe classifiers are small matmuls; the interpretability workload is latency/bandwidth-light compared to training, which matters when interpretability is run *inline* as a guardrail.

## Key players / vendors

- **Anthropic:** Toy Models of Superposition (arXiv:2209.10652), SAE feature recovery (arXiv:2309.08600), circuit tracing / "Biology of an LLM" line (transformer-circuits.pub — bot-walled, not linked here).
- **Berkeley/Stanford/OpenAI-adjacent:** CBM (arXiv:2007.04612), IOI circuit (arXiv:2211.00593), RepE (arXiv:2310.01405), sparse probing (arXiv:2305.01610, 2502.16681).
- **Anthropic safety:** the two unfaithful-CoT papers (arXiv:2305.04388, 2505.05410).
- **Benchmark/agenda:** MIB (arXiv:2504.13151), Open Problems in Mech_interp (arXiv:2501.16496).

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| Polysemanticity mechanism | superposition stores >1 concept/dimension | arXiv:2209.10652 |
| SAE feature recovery | overcomplete sparse bottleneck → monosemantic features | arXiv:2309.08600 |
| SAE scaling constraint | recovering all concepts requires very large autoencoders | arXiv:2406.04093 |
| CoT faithfulness (general LMs) | explanations frequently unfaithful to actual computation | arXiv:2305.04388 |
| CoT faithfulness (reasoning models) | monitoring CoT as a safety signal is unreliable | arXiv:2505.05410 |
| IOI circuit | localizable, steerable circuit in GPT-2 small | arXiv:2211.00593 |
| SAE validity | no ground truth for LLM concepts; validity contested | arXiv:2502.16681 |

## Cross-links to sibling subprojects

- [academy](../academy/index.html) — foundation chapters (what a representation/logit is) underlying interpretability concepts.
- [llm](../llm/index.html) — model-side context: which LLMs are being interpreted.
- [tensorverify](../tensorverify/index.html) — the formal-verification guardrail; interpretability is the empirical complement.
- [agentic-ecosystem](../agentic-ecosystem/index.html) — CoT-faithfulness findings bear directly on monitoring agentic traces.
- [isagent](../isagent/index.html) — ISA-level view: where interpretability hooks would sit in the compute stack.
- [hwaccel](../hwaccel/index.html) — inline interpretability as a latency/bandwidth workload.
- [applications](../applications/index.html) — deployment patterns where explainability is a compliance requirement.

## Guardrails + co-evolution lens (topics 12/10)

Interpretability *is* a guardrail topic, but the 2025 evidence (arXiv:2305.04388, 2505.05410) undercuts the naive version: if CoT/explanations are unfaithful, a guardrail that reads them is reading a possibly-adversarial signal. The durable guardrail is therefore *causal* — probing/SAE interventions that change behavior (steering, ablation), not passive monitoring of stated reasoning. Co-evolution: the reason SAEs became viable is that models are overparameterized enough to admit sparse dictionaries; as models scale, the dictionary must scale (arXiv:2406.04093), which is a concrete workload-hardware coupling between interpretability depth and accelerator memory/compute.

## Honest gap list

- **Faithfulness rates** (what fraction of explanations are faithful) are model- and task-specific; exact percentages recorded as `reported` pending per-model confirmation.
- **Anthropic transformer-circuits publications** are bot-walled (403) and therefore not linked; cited only via their arXiv equivalents where they exist.
- **Cross-model interpretability portability** (does an SAE on one model transfer?) is thinly documented; gap recorded.
- **Hardware cost of inline interpretability** is not publicly benchmarked; gap recorded.

## Takeaways

- Explainability = two jobs (mechanistic reverse-engineering vs explanation faithfulness); tooling for the first outpaced assurance for the second.
- The SAE lineage (superposition → feature recovery → scaling → validity) is the field's main 2023-2026 contribution, and it is now being stress-tested by its own authors.
- CoT-faithfulness results (arXiv:2305.04388, 2505.05410) are a safety-relevant warning: monitoring stated reasoning is not the same as monitoring computation.
- The field moved from case studies to benchmarks (MIB) and an open-problems agenda in 2024-2025.
- For guardrails, prefer causal interventions (steering/ablation) over passive explanation monitoring.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Toy Models of Superposition (Elhage et al., Anthropic, 2022) — https://arxiv.org/abs/2209.10652 | arXiv | Why neurons are polysemantic (superposition) |
| 2 | Sparse Autoencoders Find Highly Interpretable Features in Language Models (2023) — https://arxiv.org/abs/2309.08600 | arXiv | SAE recovers monosemantic features |
| 3 | Scaling and evaluating sparse autoencoders (2024) — https://arxiv.org/abs/2406.04093 | arXiv | SAE scale/evaluation |
| 4 | Representation Engineering: A Top-Down Approach to AI Transparency (Zou et al., 2023) — https://arxiv.org/abs/2310.01405 | arXiv | Population-level representations |
| 5 | Concept Bottleneck Models (Koh et al., 2020) — https://arxiv.org/abs/2007.04612 | arXiv | Concept-level inspectable/editable models |
| 6 | Language Models Don't Always Say What They Think (Turpin et al., 2023) — https://arxiv.org/abs/2305.04388 | arXiv | Unfaithful CoT explanations |
| 7 | Reasoning Models Don't Always Say What They Think (Chen et al., 2025) — https://arxiv.org/abs/2505.05410 | arXiv | CoT monitoring unreliable for reasoning models |
| 8 | Are Sparse Autoencoders Useful? A Case Study in Sparse Probing (2025) — https://arxiv.org/abs/2502.16681 | arXiv | SAE interpretation validity |
| 9 | Finding Neurons in a Haystack: Case Studies with Sparse Probing (Gurnee et al., 2023) — https://arxiv.org/abs/2305.01610 | arXiv | Sparse probing of features |
| 10 | Interpretability in the Wild: a Circuit for Indirect Object Identification in GPT-2 small (Wang et al., 2022) — https://arxiv.org/abs/2211.00593 | arXiv | Localizable IOI circuit |
| 11 | MIB: A Mechanistic Interpretability Benchmark (Mueller et al., 2025) — https://arxiv.org/abs/2504.13151 | arXiv | Standardized mech-interp evaluation |
| 12 | Open Problems in Mechanistic Interpretability (Sharkey et al., 2025) — https://arxiv.org/abs/2501.16496 | arXiv | Field research agenda |
