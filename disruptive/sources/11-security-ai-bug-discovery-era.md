# Security in the AI-bug-discovery era: discovery asymmetry, disclosure & patch cadence, hardware implications

**Problem statement.** AI has turned vulnerability discovery into an industrial process. LLM agents now fuzz, find, and patch real CVEs at scale (DARPA AIxCC: 28 vulns incl. 6 zero-days in one team's run; OSS-Fuzz: >10,000 historically found), while AI-generated code *adds* new vulnerable surface faster than maintainers can remediate. The result is a **discovery asymmetry**: offense (finding/patching) scales with GPU count, defense (review, backport, LTS) scales with human attention. The strategic question of this era is not "can AI find bugs" (it can, increasingly well) but "how do disclosure norms, patch/backport policy, LTS, testing regimes, and hardware design absorb an orders-of-magnitude rise in found-and-reported flaws."

## How it works (mechanism, quantified)

**AI finds and patches real vulns now.** CodeRover-S (AutoCodeRover adapted for security) repairs **52.4% of 588 real OSS-Fuzz C/C++ vulnerabilities** by resolving the exploit input, vs 30.9% for Agentless and ~2% plausible for VulMaster (arXiv:2411.03346). A follow-up agentic run produced plausible patches for 73.3% (33/45), 12 manually confirmed correct (ACM DL 3786880). DARPA AIxCC finalist "All You Need Is A Fuzzing Brain" autonomously found **28 vulnerabilities including 6 previously-unknown zero-days** in real C/Java projects and patched 14 (arXiv:2509.07225). Orion automates the fuzzing workflow, cutting human effort **46-204×** and finding 2 new clib vulns (arXiv:2509.15195).

**Benchmarks confirm real-world capability and headroom.** CyberGym (1,507 real vulns across 188 projects) shows even top model combos reach only **~20% success** at generating a working PoC — but the platform still surfaced **34 zero-days and 18 historically-incomplete patches** (arXiv:2506.02548). LLM fuzz-harness generation reaches **87% (C) / 81% (C++)** 3-shot success and found **15 new vulns across 11 projects** after pipeline hardening (arXiv:2512.03420). Appatch patches 97 zero-days, beating the best baseline by up to 28.33% F1 / 182.26% recall (arXiv:2408.13597).

**AI-generated code adds new vulnerable surface.** In 7,703 AI-attributed GitHub files, 12.1% contained ≥1 CWE-mapped vuln (4,241 CWE instances, 77 types); Python is worst (16.2-18.5% prevalence) vs TypeScript (2.5-7.1%) (arXiv:2510.26103). A 500k-sample study finds AI code has **more high-risk vulns than the human baseline** (~8% vulnerable samples for ChatGPT/DeepSeek-Coder vs 5.55% human) (arXiv:2508.21634). In-the-wild study: AI concentrates in glue/tests/docs while core logic stays human, but "AI-induced vulnerabilities" recur as near-identical insecure templates across unrelated projects (arXiv:2512.18567). Supply-chain angle: LLM package-hallucination rates run **33-52%** on package-name prompts (SSCGuard, arXiv:2509.20277).

## Current state of the art (2024-2026)

- **Agentic security patching is real but partial:** ~52-73% plausible patches on OSS-Fuzz-class bugs, with correctness requiring dynamic (exploit) validation, not code similarity (arXiv:2411.03346).
- **AIxCC formalized the offense:** autonomous CRS that finds + patches real OSS vulns; a public leaderboard now benchmarks LLMs on vuln detection/patching (arXiv:2509.07225).
- **Discovery outpaces remediation:** AI generates vulnerable code faster than humans review/backport it; shallow human review lets AI-introduced defects persist and spread (arXiv:2512.18567).
- **Supply-chain poisoning via hallucinated packages** is a live vector (33-52% package hallucination) (arXiv:2509.20277).
- **The defense gap is organizational, not just technical:** disclosure norms, backport policy, LTS, and testing regimes are not yet resized for AI-scale discovery.

## Key players / vendors

- **DARPA AIxCC:** the forcing function that productionized autonomous vuln discovery + patching; spawned public leaderboards.
- **Google OSS-Fuzz / OSS-Fuzz-Gen:** continuous validation infrastructure; the ARVO dataset (5,001 C/C++ vulns) is the de-facto benchmark.
- **Model vendors:** ChatGPT, Copilot, DeepSeek-Coder, Qwen-Coder — each with distinct vuln profiles by language.
- **Security tooling:** CodeQL, Snyk, CodeShield (Meta), SonarQube, SSCGuard — SAST/SCA for AI code.

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| CodeRover-S repair rate (OSS-Fuzz) | 52.4% of 588 vulns | arXiv:2411.03346 |
| CodeRover-S plausible-patch follow-up | 73.3% (33/45), 12 confirmed | ACM DL 3786880 |
| AIxCC finalist discovery | 28 vulns, 6 zero-days, 14 patched | arXiv:2509.07225 |
| CyberGym top-combo PoC success | ~20% (1,507 vulns, 188 projects) | arXiv:2506.02548 |
| CyberGym real-world impact | 34 zero-days, 18 incomplete patches | arXiv:2506.02548 |
| Orion human-effort reduction | 46-204× | arXiv:2509.15195 |
| LLM fuzz-harness 3-shot success | 87% C / 81% C++; 15 new vulns | arXiv:2512.03420 |
| AI-code vulnerable-sample rate | ~8% (ChatGPT/DeepSeek) vs 5.55% human | arXiv:2508.21634 |
| AI GitHub files with ≥1 CWE | 12.1% (4,241 CWEs, 77 types) | arXiv:2510.26103 |
| LLM package-hallucination rate | 33-52% (package-name prompts) | arXiv:2509.20277 |

## Cross-links to sibling subprojects

- **topic 07 (AI finding bugs):** the discovery engine itself (fuzzing, vuln discovery, patch generation).
- **topic 08 (security of AI code):** the vulnerable-surface side (AI-generated code vuln rates, SAST/SCA).
- **topic 09 / 12 (formal verification + guardrails):** the only structural defense against discovery asymmetry — prove correctness rather than patch faster.
- **topic 13 (heterogeneous systems) / hwaccel:** hardware design must absorb the era (see co-evolution lens).

## Co-evolution lens (how hardware & process must change)

- **Disclosure/patch cadence:** AI-scale discovery compresses the responsible-disclosure window; expect smaller CVE-to-patch latencies and machine-triaged backports.
- **Backport policy / LTS:** LTS branches need automated backport + regression harnesses (AI-generated patch validation via exploit input, not code similarity).
- **Testing regimes:** fuzzing + verifier gates become CI defaults; "patch correctness = dynamic exploit test" becomes the acceptance criterion.
- **Hardware design implications:** security review throughput becomes a compute problem → inference accelerators for triage; constant-time / side-channel-resilient accelerators matter more as AI finds timing leaks; formal-verification hardware (topic 09) reduces the trusted-compute-base that AI must attack.

## Honest gap list

- Most headline rates are on curated benchmarks (OSS-Fuzz/ARVO, CyberGym); production disclosure/patch-cadence deltas are not yet systematically measured.
- "AI-induced vulnerability templates" propagation (arXiv:2512.18567) is suggestive but the dataset is preliminary.
- Hardware-side implications (side-channel-resilient accelerators, verified compute bases) are directionally argued here, not quantified — see topics 09/13 for the verification and heterogeneous-systems numbers.
- Vendor CRS results (AIxCC) are self-reported competition outcomes; independent reproduction is limited.

## Takeaways

- **AI has industrialized vulnerability discovery and patching** (52-73% plausible patches; AIxCC 28 vulns/6 zero-days).
- **The binding constraint is defense-side:** disclosure, backport, LTS, and review do not scale with discovery.
- **AI-generated code adds surface faster than it is remediated** (~8% vulnerable samples; hallucinated-package supply-chain risk).
- **The durable response is structural:** formal verification + guardrails (topics 09/12) + AI-scale testing regimes, not faster manual patching.

## References

| # | Source | URL | Type |
|---|---|---|---|
| 1 | Fixing Security Vulnerabilities with AI in OSS-Fuzz (2024) | https://arxiv.org/abs/2411.03346 | arXiv |
| 2 | Fixing Security Vulnerabilities with Agentic AI in OSS-Fuzz (2026) | https://doi.org/10.1145/3786583.3786880 | ACM DL |
| 3 | All You Need Is A Fuzzing Brain (DARPA AIxCC, 2025) | https://arxiv.org/abs/2509.07225 | arXiv |
| 4 | CyberGym: Evaluating AI Agents' Real-World Cybersecurity (2025) | https://arxiv.org/abs/2506.02548 | arXiv |
| 5 | Orion: Fuzzing Workflow Automation (2025) | https://arxiv.org/abs/2509.15195 | arXiv |
| 6 | Understanding Gaps in LLM Pipelines Towards Scalable Fuzzing Harness Generation (2025) | https://arxiv.org/abs/2512.03420 | arXiv |
| 7 | Appatch: Automated Adaptive Prompting for Vulnerability Patching (2024) | https://arxiv.org/abs/2408.13597 | arXiv |
| 8 | Security Vulnerabilities in AI-Generated Code: Large-Scale GitHub Analysis (2025) | https://arxiv.org/abs/2510.26103 | arXiv |
| 9 | Human-Written vs. AI-Generated Code: Defects, Vulnerabilities, Complexity (2025) | https://arxiv.org/abs/2508.21634 | arXiv |
| 10 | AI Code in the Wild: Measuring Security Risks (2025) | https://arxiv.org/abs/2512.18567 | arXiv |
| 11 | Investigating Security Implications of Auto-Generated Code on the Software Supply Chain (2025) | https://arxiv.org/abs/2509.20277 | arXiv |