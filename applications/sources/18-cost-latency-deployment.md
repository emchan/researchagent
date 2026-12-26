# Cost, latency, deployment + operations
Cost evidence in 2026: SWE-bench Kaggle board publishes per-task cost (~$1.79/task for the top harness); frontier inference list prices fell through 2026 (cross-reference [disruptive](../disruptive/README.md) for the price-collapse scan); support deployments report cost-per-resolved-conversation ranges (25–90% automation bands). Operations patterns: 74% of organizations rolled back ≥1 agent (observability + kill switches are mandatory); p50/p95 latency and TTFT belong in every support/coding evaluation record; deployment risk concentrates in irreversible actions, vendor lock-in, and metric instability rather than model failure.

<div class="takeaways"><strong>Takeaways — cost/deployment</strong>

- Record cost per task/conversation/token alongside score; boards that publish cost (Kaggle) enable real comparisons.
- Rollback capability is a deployment requirement, not a failure admission.
- Latency percentiles (p50/p95/p99, TTFT) are part of the evaluation record, not ops afterthoughts.
</div>
