# Security of AI-generated code: vulnerability rates, package hallucination, secure alignment

**Problem statement.** "Is AI-written code secure?" has two distinct empirical answers that are often conflated: (a) *vulnerability rate* — how often LLM-generated code contains CWE-mapped weaknesses vs human code; and (b) *supply-chain risk* — LLMs hallucinate package names that attackers then register ("slopsquatting"). The 2024-2026 evidence is now large-scale and convergent: AI-generated code is **not uniformly more vulnerable than human code on a per-file basis, but it carries a distinct and sometimes higher-risk defect profile**, and the package-hallucination supply chain is a real, quantified attack surface. The honest framing: security of AI code is a *measurement + alignment* problem, and the durable fix is security-aware training + verification, not prompt luck.

## How it works (mechanism, quantified)

**Vulnerability-rate measurement.** Three complementary methods: (1) *static analysis* — CodeQL/SonarQube scans mapped to CWE (Schreiber & Tippe find 4,241 CWE instances across 77 types in 7,703 AI-attributed GitHub files; ~2% of issues are security vulnerabilities, arXiv:2510.26103, 2508.14727); (2) *formal verification* — ESBMC bounded model checking of LLM-generated C (FormAI-v2: 331,000 compilable C programs, **≥62-63% vulnerable**, arXiv:2404.18353); (3) *defect classification* — Orthogonal Defect Classification over 500k samples (arXiv:2508.21634). The headline numbers diverge by method and language: Python consistently shows the **highest** vulnerability rate (16-18%) vs JavaScript (8-9%) and TypeScript (2.5-7%).

**The human-vs-AI comparison.** The large-scale study (arXiv:2508.21634, 500k+ samples, Python+Java) finds AI-generated code is *simpler and more repetitive* but has **more high-risk security vulnerabilities** than human code: e.g., Python ChatGPT/DeepSeek ~8% vulnerable samples vs a 5.55% human baseline; Java DeepSeek-Coder 19.56% vulnerable vs 3% human. The number of *distinct* CWE types triggered is nearly identical (45 for humans/ChatGPT/Qwen), so AI code exhibits **more repeated instantiations of the same flaw classes**, not novel ones.

**Package hallucination / slopsquatting.** LLMs fabricate package names; attackers register them. Spracklen et al. (USENIX Security '25) measured **5.2% (commercial) to 21.7% (open-source)** hallucination rates and 205,474 unique hallucinated names (arXiv:2406.10279). The 2026 frontier-cohort replication (arXiv:2605.17062) finds rates compressed to **3.6-5.0%** (the open-weight gap has closed), with **127 package names hallucinated identically by all five frontier models** and **53 registrable** by an attacker — a model-agnostic attack surface. A 2026 empirical npm study (ACM TOSEM, DOI:10.1145/3830237) uploaded 107 hallucinated packages and found **35.2% were actually installed** by developers, at a total attack cost of ~$496.

**Secure alignment / mitigation.** Security-aware training reduces vulnerability: ProSec synthesizes CWE-driven vulnerable scenarios (**25x more vulnerable code**, 25.2-35.4% more secure, arXiv:2411.12882); SafeCoder instruction-tuning improves security ~30% (arXiv:2402.09497); Localized Preference Optimization (LPO) masks security tokens and cuts insecurity 31-64% (arXiv:2506.00419); constrained decoding blocks insecure APIs at generation time (arXiv:2405.00218). Detectors (Bayesian-calibrated slopsquat detection, arXiv:2606.13918; two-layer PyPI-existence + Random-Forest classifier, arXiv:2608.23897) reach 76% hallucination-free runs.

## Current state of the art (2024-2026)

- **Vulnerability rates are language-dependent, not model-dependent.** Python 16-18% > JavaScript 8-9% > TypeScript 2.5-7% across all tools (arXiv:2510.26103); the profile is driven by language, not the AI system.
- **AI code has more high-risk vulns than human code, of the same CWE types.** arXiv:2508.21634: more repeated instantiations, not novel flaws.
- **Slopsquatting is real and cheap.** 35.2% of hallucinated packages installed; ~$496 full attack campaign (DOI:10.1145/3830237); 53 registrable universal names (arXiv:2605.17062).
- **2026 frontier models compressed the hallucination spread** (21.7% → ~5%) but did not retire the threat (arXiv:2605.17062).
- **Security alignment works.** LPO/ProSec/SafeCoder/constrained decoding all reduce vulnerability without killing utility.

## Key players / vendors

- **Empirical security studies:** Schreiber & Tippe (arXiv:2510.26103); Tihanyi et al. FormAI/FormAI-v2 (arXiv:2404.18353); the 500k human-vs-AI study (arXiv:2508.21634).
- **Slopsquatting line:** Spracklen et al. (USENIX Security '25, arXiv:2406.10279); Churilov 2026 replication (arXiv:2605.17062); Raj & Sahu detector (arXiv:2608.23897).
- **Secure-training line:** ProSec (arXiv:2411.12882), SafeCoder (arXiv:2402.09497), LPO/DiSCo (arXiv:2506.00419), constrained decoding (arXiv:2405.00218), OrthCoder/HPO (ACM).
- **Standards:** MITRE CWE is the taxonomy every study maps to; PyPI/npm Security teams coordinate slopsquat disclosure.

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| AI-attributed GitHub files analyzed | 7,703 (ChatGPT 91.52%) | arXiv:2510.26103 |
| CWE instances / types found | 4,241 across 77 types | arXiv:2510.26103 |
| AI-generated files with ≥1 CWE | 861 (12.1%); 87.9% clean | arXiv:2510.26103 |
| Python vulnerability rate | 16.18-18.50% | arXiv:2510.26103 |
| FormAI-v2 C programs / vulnerable | 331,000 / ≥62-63% | arXiv:2404.18353 |
| Human vs AI vulnerable samples (Python) | 5.55% human vs ~8% ChatGPT/DeepSeek | arXiv:2508.21634 |
| Package hallucination rate (2024) | 5.2% commercial / 21.7% open-source | arXiv:2406.10279 |
| Unique hallucinated package names | 205,474 | arXiv:2406.10279 |
| 2026 frontier hallucination rate | 3.6-5.0% of mentions | arXiv:2605.17062 |
| Universal hallucinated names / registrable | 127 / 53 | arXiv:2605.17062 |
| Hallucinated packages actually installed | 35.2%; ~$496 attack cost | DOI:10.1145/3830237 |
| ProSec security improvement | 25.2-35.4% | arXiv:2411.12882 |
| LPO insecurity reduction | 31-64% | arXiv:2506.00419 |

## Cross-links to sibling subprojects

- [ai-finding-bugs-security](#deepdive-07-ai-finding-bugs-security) — the complement: AI-*finding* bugs (fuzzing/vuln detection) vs AI-*writing* insecure code.
- [formal-verification-of-ai-code](#deepdive-09-formal-verification-of-ai-code) — ESBMC/formal verification is the durable fix for AI-code vulnerability classes.
- [tensorverify](../tensorverify/index.html) — formal verification of the generated kernels/code.
- [agentic-ecosystem](../agentic-ecosystem/index.html) — agentic coding changes the supply-chain exposure surface.
- [applications](../applications/index.html) — where AI-generated code ships (financial risk, support).
- [academy](../academy/index.html) — foundation (what a CWE/vulnerability is).

## Guardrail lens (topics 12/10)

Guardrail lens: the security of AI-generated code is governed by *alignment* (security-aware training: LPO/ProSec/SafeCoder) and *generation-time constraints* (constrained decoding), not by post-hoc prompt filtering. The package-hallucination supply chain is the clearest case where a model behavior (hallucination) becomes a security incident (slopsquatting) — the guardrail is registry-side + detector-side (arXiv:2606.13918, 2608.23897), because you cannot fully prevent hallucination by prompting. Co-evolution lens (topic 10): secure-code generation is an inference workload; the cost of *secure* generation (alignment training + verification gates) is a hardware cost, and the vulnerability-rate differences across models are partly a function of training compute/data.

## Honest gap list

- **Per-vendor production vulnerability rates** are not published uniformly; most numbers are research-dataset derived (GitHub/SecCodePLT/SecurityEval), not fleet-wide.
- **Backport/patch cadence** for AI-introduced vulnerabilities is not quantified in primary literature; recorded as a gap.
- **Some 2024-2025 references** (2510.26103, 2404.18353, 2506.23034, 2508.14727, 2408.07106, 2508.21634, 2506.00419, 2411.12882, 2405.00218) were located via arXiv search at access date 2026-12-19; the two 2026 entries (2605.17062, 2608.23897) were directly link-verified this run.
- **CWE coverage bias:** detection depends on the scanner's rule set; "87.9% clean" is clean *w.r.t. CodeQL's CWE coverage*, not absolutely secure.

## Takeaways

- AI-generated code is not uniformly more vulnerable per-file, but carries a higher-risk, language-dependent defect profile (Python worst).
- The package-hallucination supply chain (slopsquatting) is real, cheap (~$496), and partly mitigated by 2026 frontier models but not retired.
- Security-aware alignment (LPO/ProSec/SafeCoder/constrained decoding) measurably reduces vulnerability without killing utility.
- The durable guardrail is alignment + verification + registry-side detection, not prompt luck.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Security Vulnerabilities in AI-Generated Code: Large-Scale GitHub Analysis (Schreiber & Tippe, 2025) — https://arxiv.org/abs/2510.26103 | arXiv | 7,703 files, 4,241 CWEs, Python 16-18% |
| 2 | How secure is AI-generated Code: Large-Scale Comparison of LLMs (2024) — https://arxiv.org/abs/2404.18353 | arXiv | FormAI-v2, 331k C programs, ≥62% vulnerable |
| 3 | Guiding AI to Fix Its Own Flaws: LLM-Driven Secure Code Generation (2025) — https://arxiv.org/abs/2506.23034 | arXiv | SecCodePLT/SecurityEval vuln rates |
| 4 | Assessing the Quality and Security of AI-Generated Code (2025) — https://arxiv.org/abs/2508.14727 | arXiv | 4,442 Java, SonarQube, ~2% vulns |
| 5 | "You still have to study" — Security of LLM generated code (2024) — https://arxiv.org/abs/2408.07106 | arXiv | 65% insecure → ~100% secure with guidance |
| 6 | Human-Written vs. AI-Generated Code: Defects, Vulnerabilities, Complexity (2025) — https://arxiv.org/abs/2508.21634 | arXiv | 500k samples, AI more high-risk vulns |
| 7 | We Have a Package for You! Package Hallucinations by Code LLMs (2024) — https://arxiv.org/abs/2406.10279 | arXiv | 5.2%/21.7%, 205,474 unique names |
| 8 | The Range Shrinks, the Threat Remains: 2026 Frontier Cohort (Churilov, 2026) — https://arxiv.org/abs/2605.17062 | arXiv | 3.6-5.0%, 127→53 registrable names |
| 9 | Names Can Hurt: Slopsquatting Risks in Local Coding LLMs (Raj & Sahu, 2026) — https://arxiv.org/abs/2608.23897 | arXiv | Two-layer detector, 76% clean |
| 10 | Importing Phantoms: Measuring LLM Package Hallucination (2025) — https://arxiv.org/abs/2501.19012 | arXiv | Hallucination vs HumanEval inverse |
| 11 | Teaching an Old LLM Secure Coding: LPO (2025) — https://arxiv.org/abs/2506.00419 | arXiv | LPO cuts insecurity 31-64% |
| 12 | ProSec: Proactive Security Alignment for Code LLMs (2024) — https://arxiv.org/abs/2411.12882 | arXiv | 25x vulnerable data, 25-35% more secure |
| 13 | Instruction Tuning for Secure Code Generation (SafeCoder, 2024) — https://arxiv.org/abs/2402.09497 | arXiv | ~30% security improvement |
| 14 | Constrained Decoding for Secure Code Generation (Fu et al., 2024) — https://arxiv.org/abs/2405.00218 | arXiv | Generation-time security constraint |
| 15 | Package Hallucinations as Phantoms in OSS Supply Chains (ACM TOSEM, 2026) — https://doi.org/10.1145/3830237 | ACM | 35.2% installed, ~$496 attack |
