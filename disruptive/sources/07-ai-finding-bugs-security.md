# AI finding bugs / security: LLM fuzzing, vulnerability discovery, patch generation

**Problem statement.** "AI finding bugs" is three distinct capabilities that are easy to conflate: (a) *LLM fuzzing* — using an LLM as an input-generation/mutation engine to find bugs in compilers, libraries, and solvers; (b) *vulnerability discovery* — classifying or localizing vulnerable functions (deep-learning-based vuln detection, vulnerable-code datasets); and (c) *patch generation / automated program repair (APR)* — producing or suggesting fixes. The 2023-2026 shift is that an LLM is now both the *attacker-simulator* (fuzzer/jailbreak finder) and the *defender* (vuln classifier/repairer), and the same model capability drives both sides. The honest framing: AI has made bug *discovery* cheaper and broader, but discovery is not the bottleneck — *confirmed, patched, and backported* fixes are.

## How it works (mechanism, quantified)

**LLM fuzzing.** Fuzz4All is the canonical universal fuzzer: it uses an LLM as an input-generation and mutation engine with an autoprompting technique and an LLM-powered fuzzing loop, targeting many input languages (C, C++, Go, SMT2, Java, Python) from one system. It found **98 bugs** in widely used systems (GCC, Clang, Z3, CVC5, OpenJDK, Qiskit), with **64 confirmed by developers as previously unknown** (arXiv:2308.04748, ICSE 2024). FuzzGPT applies LLM-driven edge-case fuzzing specifically to deep-learning libraries (arXiv:2304.02014). FuzzLLM turns the fuzzing lens on the model itself — proactively discovering *jailbreak* vulnerabilities in LLMs (arXiv:2309.05274).

**Vulnerability discovery / datasets.** Deep-learning vulnerability detection learns program semantics to flag vulnerable functions: Devign uses GNNs over comprehensive program semantics (arXiv:1909.03496); VulDeePecker is an early deep-learning vulnerability detector (arXiv:1801.01681) extended to multiclass by μVulDeePecker (arXiv:2001.02334). DiverseVul is the released vulnerable-source-code dataset behind much of this work: **18,945 vulnerable functions spanning 150 CWEs** and 330,492 non-vulnerable functions (arXiv:2304.00409). SBVUL pushes from function-level to *statement-level* localization, addressing the gap that LLM classifiers label a function vulnerable but leave developers to find the exploitable statement (arXiv:2611.06135).

**Patch generation / APR.** Conversational Automated Program Repair frames LLM-based repair as an interactive conversation rather than a single-shot generation (arXiv:2301.13246); High-Quality APR uses developer-written tests to both localize the defect and validate candidate patches (arXiv:2104.07851). Learning to Repair Software Vulnerabilities with GANs is an earlier adversarial approach (arXiv:1805.07475). The 2026 result Learning to Repair Lean Proofs from Compiler Feedback closes the loop into formal verification — repairing *proofs* from compiler feedback (arXiv:2602.02990).

## Current state of the art (2024-2026)

- **LLM fuzzing finds real, previously-unknown bugs.** Fuzz4All's 98 bugs / 64 developer-confirmed (arXiv:2308.04748) is the strongest public evidence that LLM fuzzing discovers genuine defects, not just coverage.
- **Vuln detection moved function → statement.** SBVUL (arXiv:2611.06135) reflects the 2026 push to localize the exploitable *statement*, not just the function.
- **Datasets matured.** DiverseVul (arXiv:2304.00409) is the shared benchmark; without it, vuln-detection numbers are not comparable.
- **APR became conversational/test-grounded.** ConvAPR (arXiv:2301.13246) and HQ-APR (arXiv:2104.07851) show repair quality depends on interaction and test validation, not raw generation.
- **AI-vs-AI security.** FuzzLLM (arXiv:2309.05274) — using fuzzing to find jailbreaks in LLMs — is the safety topic's fuzzing counterpart.

## Key players / vendors

- **Academia (fuzzing/APR):** Xia, Paltenghi, Pradel, Zhang et al. (Fuzz4All arXiv:2308.04748, ConvAPR arXiv:2301.13246); Motwani et al. (HQ-APR arXiv:2104.07851).
- **Vuln-detection line:** Devign (arXiv:1909.03496), VulDeePecker/μVul (arXiv:1801.01681, 2001.02334), DiverseVul (arXiv:2304.00409), SBVUL (arXiv:2611.06135).
- **Vendor AI bug-hunting:** Google's OSS-Fuzz + AI-assisted fuzzing and the "Big Sleep" vulnerability-discovery effort are the prominent vendor programs (primary vendor pages not link-verified this run — recorded as a gap).
- **Standards/benchmarks:** CWE (MITRE) is the taxonomy DiverseVul is organized around.

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| Fuzz4All bugs found | 98 across GCC/Clang/Z3/CVC5/OpenJDK/Qiskit | arXiv:2308.04748 |
| Fuzz4All developer-confirmed-unknown | 64 of 98 | arXiv:2308.04748 |
| Fuzz4All languages / SUTs | 6 languages, 9 systems under test | arXiv:2308.04748 |
| DiverseVul vulnerable functions | 18,945 across 150 CWEs | arXiv:2304.00409 |
| DiverseVul non-vulnerable functions | 330,492 | arXiv:2304.00409 |
| SBVUL localization granularity | statement-level (vs function-level) | arXiv:2611.06135 |

## Cross-links to sibling subprojects

- [academy](../academy/index.html) — foundation chapters (what a vulnerability/CWE is) underlying this topic.
- [applications](../applications/index.html) — Terminal-Bench / verification scoring context for AI-found bugs.
- [tensorverify](../tensorverify/index.html) — formal verification is the durable fix for AI-found bug classes.
- [ai-safety-sandbox-escape](#deepdive-06-ai-safety-sandbox-escape) — FuzzLLM jailbreak discovery is the safety-side fuzzing counterpart.
- [formal verification of AI code](#deepdive-09-formal-verification-of-ai-code) — Learning to Repair Lean Proofs (arXiv:2602.02990) ties bug repair to proof repair.
- [security of AI-generated code](#deepdive-08-security-of-ai-code) — the complement: AI-*written* code's vuln rates.
- [agentic-ecosystem](../agentic-ecosystem/index.html) — agentic bug-hunting changes disclosure/patch cadence.

## Guardrails + co-evolution lens (topics 12/10)

Guardrail lens: AI-found bugs shift the security bottleneck from *discovery* to *confirmation + patching + backporting*. The durable guardrail is not "find more bugs" but "close the loop" — test-grounded APR (arXiv:2104.07851), statement-level localization (arXiv:2611.06135), and formal verification for the bug classes AI reliably finds. Co-evolution lens (topic 10): LLM fuzzing is a compute workload (generation + mutation is inference-bound), so the cost of AI-found-bug discovery is a hardware cost; as fuzzing throughput scales, the bottleneck moves to the confirmation/repair side, which is where verification hardware (tensorverify-class) earns its place.

## Honest gap list

- **CTF results** for LLM agents are vendor/CTF-organizer reported and not standardized on arXiv; recorded as a gap (no fabricated citation).
- **Vendor AI bug-hunting programs** (Google Big Sleep / OSS-Fuzz AI, Microsoft AI fuzzing) are primary sources whose URLs were not link-verified this run; recorded as a gap.
- **Vuln-detection precision/recall** numbers vary by dataset split; exact per-model figures are dataset-dependent and not restated here to avoid uncited numbers.
- **Backport/patch-cadence impact** of AI-found bugs is not yet quantified in primary literature; recorded as a gap.

## Takeaways

- AI finding bugs is three capabilities: LLM fuzzing (Fuzz4All), vulnerability discovery (Devign/DiverseVul/SBVUL), and patch generation (ConvAPR/HQ-APR).
- LLM fuzzing finds real bugs: Fuzz4All's 98 bugs / 64 developer-confirmed-unknown is the strongest public evidence.
- The bottleneck is not discovery but confirmation + patching + backporting; test-grounded and statement-level work addresses it.
- DiverseVul (18,945 vulnerable functions / 150 CWEs) is the shared benchmark; without it, numbers are incomparable.
- The durable guardrail is closing the loop (verify/repair), not finding more bugs.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Fuzz4All: Universal Fuzzing with Large Language Models (Xia et al., ICSE 2024) — https://arxiv.org/abs/2308.04748 | arXiv | 98 bugs / 64 confirmed-unknown, 6 languages |
| 2 | Large Language Models are Edge-Case Fuzzers: Testing DL Libraries via FuzzGPT (Deng et al., 2023) — https://arxiv.org/abs/2304.02014 | arXiv | LLM fuzzing of DL libraries |
| 3 | FuzzLLM: Proactively Discovering Jailbreak Vulnerabilities in LLMs (Yao et al., 2023) — https://arxiv.org/abs/2309.05274 | arXiv | AI-vs-AI jailbreak discovery |
| 4 | DiverseVul: A New Vulnerable Source Code Dataset (Chen et al., 2023) — https://arxiv.org/abs/2304.00409 | arXiv | 18,945 vulnerable functions / 150 CWEs |
| 5 | Devign: Vulnerability Identification via GNN Program Semantics (Zhou et al., 2019) — https://arxiv.org/abs/1909.03496 | arXiv | GNN vulnerability detection |
| 6 | VulDeePecker: Deep-Learning-Based Vulnerability Detection (Li et al., 2018) — https://arxiv.org/abs/1801.01681 | arXiv | Early DL vuln detection |
| 7 | μVulDeePecker: Multiclass Vulnerability Detection (Zou et al., 2020) — https://arxiv.org/abs/2001.02334 | arXiv | Multiclass vuln detection |
| 8 | Conversational Automated Program Repair (Xia et al., 2023) — https://arxiv.org/abs/2301.13246 | arXiv | LLM APR as interaction |
| 9 | High-Quality Automated Program Repair (Motwani et al., 2021) — https://arxiv.org/abs/2104.07851 | arXiv | Test-grounded APR |
| 10 | SBVUL: Statement-Based Vulnerability Detection (Pinzger et al., 2026) — https://arxiv.org/abs/2611.06135 | arXiv | Statement-level localization |
| 11 | Vulnerability Detection with Fine-grained Interpretations (Li et al., 2021) — https://arxiv.org/abs/2106.10478 | arXiv | Interpretable vuln detection |
| 12 | Learning to Repair Software Vulnerabilities with GANs (Harer et al., 2018) — https://arxiv.org/abs/1805.07475 | arXiv | Adversarial vuln repair |
| 13 | Learning to Repair Lean Proofs from Compiler Feedback (Wang et al., 2026) — https://arxiv.org/abs/2602.02990 | arXiv | Proof repair ties to formal verification |
