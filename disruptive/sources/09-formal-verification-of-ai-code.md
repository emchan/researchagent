# Formal verification of AI code: vericoding benchmarks, proof synthesis, verified generation

**Problem statement.** "Can we *prove* AI-generated code correct?" The answer is shifting from "no" to "increasingly yes for bounded tasks." The field ("vericoding") generates code **together with machine-checked proofs** of correctness, and 2025-2026 results show LLMs can now auto-prove the majority of small tasks in verification-friendly languages (Dafny ~82-96%), while proof generation in general-purpose settings remains the bottleneck (Lean proof success ~5%). The honest framing: formal verification of AI code is real but **language- and task-dependent** — Dafny/Verus/SPARK succeed, general Lean proof is hard, and project-scale verified generation is emerging (RISC-V interpreter case study).

## How it works (mechanism, quantified)

**The vericoding paradigm.** Instead of "vibe coding" (natural language → possibly-buggy code), vericoding generates code + formal specification + machine-checked proof together. The largest benchmark (arXiv:2509.22908, 12,504 formal specs: 3,029 Dafny, 2,334 Verus/Rust, 7,141 Lean) finds off-the-shelf LLM success rates of **82% Dafny, 44% Verus/Rust, 27% Lean**. Dafny pure-verification success rose from 68% (June 2024, Opus-3) to **96% (model union, 2026)** — rapid year-over-year progress.

**Proof synthesis for verified languages.** AutoVerus generates correctness proofs for Rust via Verus, achieving **137/150 (91.3%)** on Verus-Bench, averaging 8.8 LLM calls/task (3M input + 1.5M output tokens) (arXiv:2409.13082). AlphaVerus bootstraps verified code generation via self-improving translation + "Treefinement" tree search, enabling LLaMA-3.1-70B to generate verified HumanEval/MBPP solutions without fine-tuning (arXiv:2412.06176). SynVer synthesizes C with machine-checked proofs via the Verified Software Toolchain (Rocq), verifying 70% of its benchmark automatically (arXiv:2410.14835). VeCoGen generates verified C via Frama-C (13/15 Codeforces) (arXiv:2411.19275).

**Closed-loop / consistency checking.** Clover (Closed-Loop Verifiable Code Generation) achieves up to 87% acceptance on correct instances with zero false positives on CloverBench, and found 6 incorrect programs in human-written MBPP-DFY-50 (arXiv:2310.17807). Astrogator verifies LLM-generated Ansible: accepts 82.9% of correct programs, rejects 92.4% of incorrect (arXiv:2507.13290). Marmaragan generates SPARK/Ada annotations, solving 50.7% of its benchmark (arXiv:2502.07728).

**Project-scale verified generation.** The strongest 2026 result: an LLM agent fully-automatically develops a RISC-V RV32I interpreter (all 47 instructions) — 1,859 lines of verified Rocq extracted to 2,848 lines of C++, completed in 30 minutes, passing 265 tests, zero crashes/hangs in 12h AFL++ fuzzing (arXiv:2605.26017). A Dafny backend fails to complete under the same budget; Rocq's concrete proof-state feedback is what makes it tractable.

## Current state of the art (2024-2026)

- **Dafny is the easiest verification target** (82-96% success), Verus/Rust mid (44%), Lean hardest (27%) — driven by training-data density and language expressiveness (arXiv:2509.22908).
- **Proof generation is the bottleneck.** VERINA (189 Lean tasks): best model o3 achieves 72.6% code correctness, 52.3% spec soundness, but only **4.9% proof success** (pass@1); end-to-end 3.2% (arXiv:2505.23135).
- **AutoVerus proves 91.3% of small Rust tasks** given implementation + spec (arXiv:2409.13082).
- **Project-scale verified code is emerging** (RISC-V interpreter, arXiv:2605.26017); ITPs (Rocq) beat verification languages for agent-driven projects due to actionable proof-state feedback.
- **Closed-loop consistency checking works** (Clover 87% / zero false positives).

## Key players / vendors

- **Verification-language line:** Dafny, Verus (Rust), SPARK/Ada, ACSL/Frama-C (C), Nagini — each with LLM-driven proof generation.
- **Frameworks:** AlphaVerus, AutoVerus, SynVer, VeCoGen, Clover, Astrogator, Marmaragan, Forge (MDE).
- **Benchmarks:** vericoding-benchmark (12,504 specs), VERINA (189 Lean tasks), CloverBench, Verus-Bench.
- **ITP backends:** Rocq (Coq), Isabelle, Lean 4 — the tensorverify subproject builds on Lean 4.

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| Vericoding benchmark specs | 12,504 (3,029 Dafny / 2,334 Verus / 7,141 Lean) | arXiv:2509.22908 |
| Off-the-shelf LLM success | 82% Dafny / 44% Verus / 27% Lean | arXiv:2509.22908 |
| Dafny pure-verification progress | 68% (2024) → 96% (2026 model union) | arXiv:2509.22908 |
| AutoVerus Rust proofs | 137/150 (91.3%), avg 8.8 LLM calls/task | arXiv:2409.13082 |
| VERINA o3 code / spec / proof | 72.6% / 52.3% / 4.9% (pass@1) | arXiv:2505.23135 |
| VERINA end-to-end | 3.2% | arXiv:2505.23135 |
| Astrogator correct-accept / incorrect-reject | 82.9% / 92.4% | arXiv:2507.13290 |
| Marmaragan SPARK solved | 50.7% | arXiv:2502.07728 |
| Clover acceptance / false positives | 87% / zero | arXiv:2310.17807 |
| VeCoGen Codeforces solved | 13/15 | arXiv:2411.19275 |
| RISC-V RV32I verified interpreter | 1,859 Rocq lines → 2,848 C++, 30 min | arXiv:2605.26017 |
| RISC-V fuzzing | zero crashes/hangs in 12h AFL++ | arXiv:2605.26017 |

## Cross-links to sibling subprojects

- [security-of-ai-code](#deepdive-08-security-of-ai-code) — formal verification is the durable fix for AI-code vulnerability classes.
- [tensorverify](../tensorverify/index.html) — the Lean-4 formal verification of tensor kernels is the concrete instance of vericoding.
- [agentic-ecosystem](../agentic-ecosystem/index.html) — coding agents are the delivery vehicle for verified code generation.
- [applications](../applications/index.html) — safety-critical domains (DO-178C, ISO 26262) require the formal evidence this line produces.
- [academy](../academy/index.html) — foundation (what a proof / specification is).

## Guardrail lens (topics 12/10)

Guardrail lens: formal verification is the **strongest guardrail** for AI code — a machine-checked proof is a guarantee that prompt-injection / jailbreak cannot spoof (the proof is checked by a sound kernel, not the LLM). But it only covers what is *specified*: the specification itself can be wrong (the "spec soundness 52.3%" gap in VERINA), and verification-friendly languages are scarce in pretraining data. Co-evolution lens (topic 10): verified code generation is a training- and inference-cost problem — the proof-generation bottleneck (4.9% in Lean) is partly a data/compute problem, and as prover LLMs improve, verified generation scales.

## Honest gap list

- **General-purpose proof generation is unsolved.** Lean proof success is 4.9% (VERINA pass@1); only verification-friendly languages (Dafny) hit 80-96%.
- **Spec correctness is not guaranteed.** The spec can be wrong; VERINA spec soundness is 52.3%.
- **Project-scale verified generation is a single case study** (RISC-V interpreter); not yet a reproducible pattern across domains.
- **Language coverage bias:** Dafny/Verus success is partly training-data density, not intrinsic capability.
- **Some references** (2507.13290, 2412.06176, 2409.13082, 2509.22908, 2505.23135, 2410.14835, 2411.19275, 2503.14183, 2502.07728) located via arXiv search at access date 2026-12-19; the two 2026 entries (2606.22413, 2605.26017) were located this run.

## Takeaways

- Vericoding (code + spec + proof) is now viable for bounded tasks: Dafny 82-96%, Verus 44%, Lean 27%.
- Proof generation is the bottleneck (4.9% in Lean); verification-friendly languages succeed because of training-data density.
- Closed-loop consistency checking (Clover) gives strong filters with zero false positives.
- Project-scale verified generation is emerging (RISC-V interpreter, 30 min, fuzz-clean); ITP feedback beats verification languages for agents.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | A benchmark for vericoding: formally verified program synthesis (2025) — https://arxiv.org/abs/2509.22908 | arXiv | 12,504 specs; Dafny 82%/Verus 44%/Lean 27% |
| 2 | AutoVerus: Automated Proof Generation for Rust Code (2024) — https://arxiv.org/abs/2409.13082 | arXiv | 91.3% of 150 tasks proved |
| 3 | VERINA: Benchmarking Verifiable Code Generation (2025) — https://arxiv.org/abs/2505.23135 | arXiv | o3 72.6% code / 4.9% proof |
| 4 | AlphaVerus: Bootstrapping Formally Verified Code Generation (2024) — https://arxiv.org/abs/2412.06176 | arXiv | Self-improving verified generation |
| 5 | Towards Formal Verification of LLM-Generated Code (Astrogator, 2025) — https://arxiv.org/abs/2507.13290 | arXiv | 82.9% correct / 92.4% incorrect |
| 6 | Can LLMs Enable Verification in Mainstream Programming? (2025) — https://arxiv.org/abs/2503.14183 | arXiv | Dafny/Nagini/Verus success rates |
| 7 | Clover: Closed-Loop Verifiable Code Generation (2023) — https://arxiv.org/abs/2310.17807 | arXiv | 87% acceptance, zero false positives |
| 8 | VeCoGen: Formally Verified C Code with LLMs (2024) — https://arxiv.org/abs/2411.19275 | arXiv | 13/15 Codeforces via Frama-C |
| 9 | SynVer / LLM-Assisted Synthesis of High-Assurance C (2024) — https://arxiv.org/abs/2410.14835 | arXiv | VST/Rocq, 70% auto-verified |
| 10 | Verifying LLM-Generated Code with Ada/SPARK (Marmaragan, 2025) — https://arxiv.org/abs/2502.07728 | arXiv | 50.7% SPARK annotations |
| 11 | Assured Automatic Programming via LLMs (2024) — https://arxiv.org/abs/2410.18494 | arXiv | Program-proof co-evolution |
| 12 | Trustworthy Software Project Generation (RISC-V, 2026) — https://arxiv.org/abs/2605.26017 | arXiv | 1,859 Rocq lines, 30 min, fuzz-clean |
| 13 | Formal-Method-Guided Vibe Coding (Forge, 2026) — https://arxiv.org/abs/2606.22413 | arXiv | DO-178C/ISO 26262 MDE loop |
