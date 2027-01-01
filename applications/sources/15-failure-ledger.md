# Failure modes + bug / issue ledger
Failure ledger / Table 15 — documented failure modes

<div class="tablewrap scrollmax freeze-first">
| # | Failure mode | Domain | Where documented | Severity | Status |
|---|---|---|---|---|---|
| 1 | Shape hardcoding → unseen-configuration correctness drops | kernel agents | AgentKernelArena abstract (arXiv 2605.16819) | high | reported |
| 2 | Metric-definition instability (±17 points by name) | customer support | myaskai benchmark report | high | reported |
| 3 | Judge omission-blindness in clinical notes | medical | arXiv 2608.31016 | critical | reported |
| 4 | Reward hacking against verifiers | terminal tasks | TB 4.1 hardening rationale | high | reported |
| 5 | Board/harness spread misattributed to models | coding | SWE-bench boards 76.8–98.2% | medium | reported |
| 6 | Rollback/shutdown of deployed agents | support/enterprise | 74% of orgs (Maven AGI) | high | reported |
| 7 | Pilot→production stall (~5% production rate) | enterprise | prefactor.tech summary | high | unverified (secondary) |
| 8 | Outside agents blocked at bank account boundary | financial | CNBC 2026-10-13 | medium | reported |
| 9 | Evaluator disagreement (native vs LLM judge vs commit-boundary) | τ-bench domains | arXiv 2611.14581 | medium | reported |
| 10 | Hallucinated APIs / false claims in agent output | all | README scope warnings; coding-agent eval literature | high | estimate (class-level) |
</div>
<div class="takeaways"><strong>Takeaways — failure ledger</strong>

- The ledger records what is documented vs inferred; severity is judgment (<span class="tag tag-estimate">estimate</span>).
- Failure modes cluster around verification gaps, not model capability.
- Rollback and kill switches are normal operations, not embarrassment.
</div>
