# Verification, scoring, reliability, and generalization
The 2026 evaluation stack converges on layered verification: unit checks → differential testing → verifier-gated scoring → formal proof (rare, e.g., LeanHardware/RTL-BenchLS) → human review. Each layer establishes a different claim; none substitutes for the others. Reliability is measured with repeated trials (τ-bench pass^k, Terminal-Bench ±CI, synthesis-in-the-loop 5-attempt protocols), and generalization with unseen-configuration protocols (AgentKernelArena) and rolling task sets (Terminal-Bench 4.1).

Verification / Table 14 — method taxonomy

<div class="tablewrap scrollmax freeze-first">
| Method | Establishes | Used by | Limit |
|---|---|---|---|
| Test-suite pass | correctness on tested cases | SWE-bench, VerilogEval, TB verifiers | test gaming; unseen cases |
| Differential testing | agreement with reference impl. | AgentKernelArena correctness gates | reference may share the bug |
| Verifier-gated scoring | reward integrity vs hacking | TB 4.1 hardening; AKA gated checks | verifier false pos/neg remain |
| Formal proof (Lean) | theorem-level correctness | RTL-BenchLS, LeanHardware, tensorverify domain | specification correctness is assumed |
| Human review | judgment, safety, remediation ownership | medical signing; security disclosure; finance gates | cost; inter-rater variance |
| Production outcomes | real-world value | JPMorgan use-case counts; support resolutions | attribution; survivorship |
</div>
<div class="takeaways"><strong>Takeaways — verification</strong>

- Map every score to the verification layer that produced it; "verified" without a layer is meaningless.
- Reliability claims require trial counts; generalization claims require unseen-configuration protocols.
- Formal proof and benchmark passage are different evidence classes (see tensorverify for the formal side).
</div>
