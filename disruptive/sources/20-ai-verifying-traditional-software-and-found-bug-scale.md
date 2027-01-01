# AI verifying traditional software, and AI-found security bugs in deployed systems: handling the asymmetry

**Problem statement.** Two extensions of the verification discussion (source 09 covers verifying
AI-*generated* code; aihw topic 27 covers the AI-assisted-design trust stack). First: flip the
verifier role — use AI to *formally verify traditional, human-written software*, where the spec is
implicit and the codebase predates any formal intent. Second: AI has industrialized the *discovery*
of security bugs in deployed systems, but discovery is not remediation — what does "handling" that
problem look like when findings arrive faster than any maintainer can fix them?

## How it works (mechanism, quantified)

**AI as verifier of traditional software works where the spec can be recovered.** The LLM's job
changes from "write code + proof" (vericoding) to "extract the invariant the code already assumes
and prove it." DafnyPro (inference-time annotation synthesis: diff-checker + invariant pruner +
hint augmentation) reaches **86% correct proofs on DafnyBench** (+16 pp over base), and fine-tuned
7B/14B models reach **68–70%** — small models hold up on narrow verification tasks. TESTDAFNY110:
multimodel repair prompting with **test assertions as specification oracles hits 98.2% correct
annotations within 8 repair iterations** — the *test suite becomes the spec*, which is exactly how
traditional software carries intent. The 18k-pair instruction corpus (Coq, Lean 4, Dafny, ACSL,
TLA+) shows LLMs are good at proof *segments* when given code or proof-step descriptions.

**But composition is where traditional software breaks AI verification.** DafnyCOMP (400
multi-function programs): frontier models get >99% syntactic well-formedness and >58% end-to-end on
*single-function* benchmarks, then **near-zero end-to-end on compositional Dafny** (strongest model
2% at Pass@8, most <1%). Three failure modes: specification fragility, implementation–proof
misalignment, reasoning instability. AlgoVeri (77 algorithms across Dafny/Verus/Lean) shows the
verification-language gradient: **Dafny 40–56%, Verus 24.7%, Lean 7.8%** — SMT-automated languages
carry the model; explicit proof construction does not. VERINA: best model 72.6% code correctness,
52.3% spec soundness, **4.9% proof success**. VeriBench (ICML 2026): agentic verifier-feedback
loops reach SCSC 0.42/0.36/0.23, and judge-estimated theorem-to-reference coverage **stalls at
≤0.11 across all agents** — agents verify what they can prove, not what was intended.

**The asymmetry that governs handling: effective verification ≠ effective improvement guidance.**
SMT solvers can exhaustively validate LLM outputs, but their counterexample feedback *fails to
improve* LLM performance (Artificial Incorrectness, NFM 2026). The verifier and the generator fail
differently; agreement between them is not evidence, and a verified artifact does not teach the
generator. So AI-verifier output on traditional software is a *filter*, not a *teacher*: it raises
confidence in what passes and localizes what fails, but the fix loop still needs human gating or
tool mediation (mutation-based assertion adequacy: kill rate 66.7%→88.9% only after two harness
revisions, arXiv 2612.18509).

**AI-found security bugs in deployed systems: discovery is industrial, remediation is not.**
Anthropic's coordinated disclosure dashboard (Dec 5, 2026): **5,279 findings reported across 718
open-source projects, 1,424 patched, 910 advisories** (311 CVE + 599 GHSA). Big Sleep: 87 reported
/ 82 fixed (**94%**); Project Zero 2019–21: 93%; but syzbot 2019–23: **26%**, Patch the Planet:
**24%**, XBOW on HackerOne: **12%** — fix rates collapse when findings go to bulk maintainers
(SoK, arXiv 2611.26601). CSA's Fix-Supply Shortfall analysis (2026-12-22): one ledger went
**+11,813 findings vs +15 fixes in two months**; the gap is "a structural limit on fix supply, not
a short-term backlog: discovery costs have fallen sharply while the maintainer effort needed per
fix has not." BigSleep vs Fuzzilli on JavaScript engines: 45 vs 37 vulns in six months with only
~60% theoretical overlap — AI and traditional fuzzing are *complementary* detectors, not
substitutes.

## Current state of the art (2024-2026)

- **AI verification of traditional software is annotation-scale, not design-scale.** 86–98% on
  single-function annotation tasks with repair loops; near-zero on compositional multi-function
  specs. The bottleneck moved from proof search to *specification recovery* — the human job of
  translating design intent into properties remains (LLM-Integrated Verification survey).
- **Deployed-system bug finding is productionized with precision-first triage.** Google PageBreak
  (internal agent, Jan 2026): **500+ XSS across first-party apps with near-zero false positives**,
  because every finding is validated against the *runtime environment* before filing. Project
  Fortify: find → validate (triaging agent vs actual runtime) → patch (CodeMender) → human/SRE
  canary-gated deploy. ENISA/CERT-EU joint assessment: code owners confirmed **95% of 88 assessed
  AI findings as true positives**; the 5% false positives were mostly *missing runtime context* —
  deployed-system triage needs runtime knowledge static scanners lack.
- **Automated patching closes the loop partially.** OSS-Fuzz + CodeMender now finds root cause,
  develops a fix, and delivers patches to maintainers; MDASH pilot: **9,791 raw findings → 99
  human-verified reports (each with proposed fix) → 55 fixed upstream, 14 in a release**. BigSleep +
  CodeMender run in Chrome CI every 24h across all CLs; 20+ vulns blocked from production in one
  month (one a sandbox escape surviving 13 years).
- **Discovery asymmetry is now the security-economics fact.** Attackers get AI discovery too; the
  defender's durable advantage is *throughput of trusted fixes*, not secrecy of bugs. Disclosure
  norms (90-day windows, public ledgers, advisory assignment) are becoming throughput controls.

## Key players / vendors

- **Verification-language line:** Dafny (easiest target), Verus/Rust, Lean 4/Rocq (hardest), ACSL/Frama-C,
  TLA+ — each with LLM annotation/proof synthesis (DafnyPro, AlphaVerus, AutoVerus, TESTDAFNY).
- **Benchmarks:** VeriBench (ICML 2026), VERINA (ICLR 2026), DafnyCOMP, DafnyBench, AlgoVeri,
  RoMA-V (repository-level Rocq), FIXME (FV end-to-end).
- **Bug-discovery line:** Google Big Sleep / Naptime / PageBreak / Mantis / Project Fortify /
  CodeMender; Anthropic CVD (Glasswing); DARPA AIxCC; XBOW (HackerOne); syzbot; Patch the Planet.
- **Assessment bodies:** ENISA/CERT-EU joint advisory on frontier-AI code review (2026-11); CSA
  fix-supply analysis; SoK on LLM vulnerability-research capability (arXiv 2611.26601).

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| DafnyBench correct proofs (Claude 3.5 + DafnyPro) | 86% (+16 pp) | arXiv:2601.05385 |
| Fine-tuned 7B/14B on DafnyBench | 68% / 70% | arXiv:2601.05385 |
| TESTDAFNY110 annotations correct (multimodel, ≤8 repairs) | 98.2% | arXiv:2601.12845 |
| DafnyCOMP end-to-end verification (compositional, strongest model) | ~2% at Pass@8 | ICLR 2026 |
| AlgoVeri: Dafny / Verus / Lean success | 40–56% / 24.7% / 7.8% | arXiv:2602.09464 |
| VERINA: code / spec / proof success (best model) | 72.6% / 52.3% / 4.9% | ICLR 2026 |
| VeriBench SCSC (Codex / Claude Code / Leanstral) | 0.42 / 0.36 / 0.23 | ICML 2026 |
| Anthropic CVD: reported / patched / advisories (Dec 2026) | 5,279 / 1,424 / 910 | red.anthropic.com/2026/cvd |
| Big Sleep fix rate vs syzbot vs XBOW | 94% / 26% / 12% | arXiv:2611.26601 |
| CSA ledger delta Sept→Nov 2026 | +11,813 findings / +15 fixes | CSA fix-supply note |
| PageBreak XSS found, false-positive rate | 500+ / near-zero | blog.google (2026-09) |
| ENISA code-owner assessment of AI findings | 95% TP of 88 | ENISA joint advisory |
| MDASH pilot: raw → verified → fixed upstream | 9,791 → 99 → 55 | Microsoft/GitHub pilot |
| BigSleep vs Fuzzilli (6 months, JS engines) | 45 vs 37, ~60% overlap | Project Zero |

## Cross-links to sibling subprojects

- [07 ai-finding-bugs-security](#deepdive-07-ai-finding-bugs-security) — LLM fuzzing, APR,
  datasets (Fuzz4All, DiverseVul); this chapter adds the *deployed-system* handling layer.
- [09 formal-verification-of-ai-code](#deepdive-09-formal-verification-of-ai-code) — vericoding
  (code+proof generated together); this chapter is the *reverse direction*: AI verifying
  human-written traditional software, where the spec is implicit.
- [11 security-ai-bug-discovery-era](#deepdive-11-security-ai-bug-discovery-era) — discovery
  asymmetry, disclosure & patch cadence; this chapter adds the 2026 scale data and the
  fix-supply-shortfall framing.
- aihw topic 27 (README) — the trust stack for AI-assisted design; same "value shifts to evidence"
  economics: certification/triage/fix throughput become the product.
- [19 trusted foundry / secure packaging](#deepdive-19-trusted-foundry-secure-packaging) —
  supply-chain trust for silicon; the software analogue is supply-chain trust for *patches*
  (who verifies the AI-generated fix?).

## Guardrail lens (topics 12/10)

- **Handling AI-found bugs = precision-first triage + runtime validation + human-gated deploy.**
  The 2026 pattern (PageBreak, Fortify, OSS-Fuzz+CodeMender, MDASH) converges: agents *discover*
  at scale, agents *validate* against runtime/negative controls, humans *gate* deployment. Pure
  agentic scanners without runtime validation overload maintainers with false positives; pure
  manual triage cannot absorb 5k–38k findings.
- **The spec bottleneck is human and stays human.** AI verification of traditional software scales
  annotation, not intent: someone must decide what the property *is*. Compositional failure
  (DafnyCOMP near-zero) is precisely the multi-function design-intent problem AI does not own yet.
- **Disclosure policy is now throughput policy.** 90-day windows, public ledgers, and advisory
  assignment determine whether discovery converts to patched software (94% vs 12–26% fix rates by
  channel). Treat disclosure infrastructure as security capacity, not PR.
- **Co-evolution:** every AI detector (BigSleep, Fuzzilli, syzbot, AIxCC CRS) finds a different
  slice (~60% overlap at best); deployed-system security is a *portfolio* problem, and the
  attacker side industrializes at the same rate — defense wins on fix throughput, not discovery.

## Honest gap list

- Compositional AI verification of traditional software is unsolved (near-zero end-to-end); no
  public result verifies a large human codebase end-to-end with AI proofs alone.
- Fix-rate numbers mix channels and vintages (Anthropic ledger vs syzbot 2019–23 vs XBOW); the
  CSA note itself flags ledger lag — treat cross-source rates as order-of-magnitude.
- VeriBench's coverage factor is an LLM-judge estimate, not kernel-checked entailment; benchmark
  scores overstate semantic adequacy.
- No public data on *attacker-side* adoption rates of the same discovery tooling; the asymmetry
  argument assumes parity is coming, not that it arrived.

## Takeaways

- **AI can verify traditional software at annotation scale (86–98% single-function) but not at
  compositional scale (~0–2% multi-function)** — the spec-recovery job stays human.
- **Verification does not teach the generator** (SMT counterexamples don't improve LLMs): AI
  verifiers are filters, not teachers; loops need human or tool mediation.
- **Discovery is industrial; remediation is structural-short:** +11,813 findings vs +15 fixes in
  two months on one ledger; fix rate is the binding security metric now (94% curated vs 12–26% bulk).
- **The handling pattern has converged:** precision-first triage, runtime-validated findings,
  automated patches with human-gated deploy, disclosure policy as throughput control.
- **Value shifts to evidence and fix throughput** — the same economics as the AI-assisted-design
  trust stack (aihw topic 27): whoever verifies and ships fixes fastest wins the era.

## References

| # | Source | URL | Type |
|---|---|---|---|
| 1 | VeriBench: End-to-End Formal Verification Benchmark (Lean 4) | https://icml.cc/virtual/2026/82455 | ICML 2026 |
| 2 | VERINA: Benchmarking Verifiable Code Generation | https://proceedings.iclr.cc/paper_files/paper/2026/file/41b8c80f9113b9f8e2e129447221682a-Paper-Conference.pdf | ICLR 2026 |
| 3 | DafnyPro: LLM-Assisted Automated Verification for Dafny | https://arxiv.org/abs/2601.05385 | arXiv |
| 4 | DafnyCOMP: Local Success Does Not Compose | https://proceedings.iclr.cc/paper_files/paper/2026/hash/c04d37be05ba74419d2d5705972a9d64-Abstract-Conference.html | ICLR 2026 |
| 5 | AlgoVeri: Aligned Benchmark for Verified Code Generation | https://arxiv.org/abs/2602.09464 | arXiv |
| 6 | Automatic Generation of Formal Specification Using LLMs and Test Oracles | https://arxiv.org/abs/2601.12845 | arXiv |
| 7 | From Informal to Formal: NL Requirements to Verifiable Proofs | https://aclanthology.org/2025.acl-long.1310.pdf | ACL 2025 |
| 9 | Anthropic coordinated vulnerability disclosure dashboard | https://red.anthropic.com/2026/cvd | Vendor ledger |
| 10 | CSA: The Fix-Supply Shortfall (AI discovery outruns remediation) | https://labs.cloudsecurityalliance.org/research/csa-research-note-fix-supply-shortfall-ai-vulnerability-volu | Analyst note |
| 11 | SoK: Assessing the Evolution of LLM Capability in Vulnerability Research | https://arxiv.org/abs/2611.26601 | arXiv |
| 12 | Google PageBreak: agentic XSS discovery with near-zero FPs | https://blog.google/security/agentic-hacks-real-proofs-inside-googles-pagebreak-project | Vendor blog |
| 13 | Google Project Fortify: find-fix-deploy pipeline | https://cloud.google.com/transform/how-google-does-it-using-agents-help-find-track-and-fix-vulnerabilities | Vendor blog |
| 14 | Project Zero: Fuzzers vs AI (BigSleep vs Fuzzilli) | https://projectzero.google/2026/10/fuzzing-v-AI.html | Vendor blog |
| 15 | ENISA/CERT-EU Joint Advisory: Frontier AI Models for Code Review | https://www.enisa.europa.eu/sites/default/files/2026-11/ENISA_CERTEU_JOINTREPORT_Final.pdf | Gov report |
| 16 | Google: From Finding to Fixing (OSS-Fuzz + CodeMender) | https://blog.google/security/from-finding-to-fixing-reducing-maintainer-burden-with-automated-patches | Vendor blog |
| 17 | Quality-Aware Formal Verification of LLM-Generated RTL Assertions | https://arxiv.org/abs/2612.18509 | arXiv |

### Paywalled

*Full text requires a subscription or payment; kept here for provenance (moved 2027-01-01).*

| # | Source | URL | Type |
|---|---|---|---|
| 8 | Artificial Incorrectness: SMT and LLMs in Hardware Synthesis | https://link.springer.com/chapter/10.1007/978-3-032-28079-4_12 | NFM 2026 |

