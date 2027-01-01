# Cost, latency, deployment + operations
Cost evidence in 2026: SWE-bench Kaggle board publishes per-task cost (~$1.79/task for the top harness); frontier inference list prices fell through 2026 (cross-reference [disruptive](../disruptive/index.html) for the price-collapse scan); support deployments report cost-per-resolved-conversation ranges (25–90% automation bands). Operations patterns: 74% of organizations rolled back ≥1 agent (observability + kill switches are mandatory); p50/p95 latency and TTFT belong in every support/coding evaluation record; deployment risk concentrates in irreversible actions, vendor lock-in, and metric instability rather than model failure.

## What the record actually prices
Every row below is a number that exists in this report's sourced record with an attribution; none is reproduced independently here. The point of the table is that cost is only comparable when the unit is pinned — a score without its cost unit (per task, per conversation, per token, per seat) cannot be compared to another board's.

Cost / Table 18a — cost & latency anchors in the sourced record

<div class="tablewrap scrollmax freeze-first">
| Anchor | Value (as recorded) | Source / date | Canonical home |
|---|---|---|---|
| SWE-bench per-task cost | ~$1.79/task, mini-swe-agent 2.4.6 harness | Kaggle board, Nov 2026 (aggregator) | [Coding agents](#coding-agents) |
| SWE-bench board spread | 76.8%–98.2% top score across boards — spread measures boards/harnesses, not one model | multiple boards, Nov 2026 | [Coding agents](#coding-agents) |
| Support automation band | 25–90% vendor-reported automation ranges | vendor/aggregator claims | [Customer support](#customer-support) |
| Support resolution median | 70% median across 195 deployments; published range 15%–98.3% | Lorikeet (accessed 2026-12-08) | [Customer support](#customer-support) |
| Metric-definition instability | up to ±17 points by metric name (containment 58.2% vs one-touch 75% vs resolution 72.5%) | myaskai | [Customer support](#customer-support) |
| Rollback rate | 74% of organizations rolled back or shut down ≥1 agent | Maven AGI | [Customer support](#customer-support) · [Failure ledger](#failure-ledger) |
| Pilot→production rate | ~5% of custom enterprise AI tools reach production | prefactor.tech summary — <span class="tag tag-unverified">unverified</span> (secondary) | [Executive summary](#executive-summary) |
| Governance maturity | 21% report mature governance | secondary aggregators | [Executive summary](#executive-summary) |
| Isolation overhead (deployment cost) | gVisor 5–12× on syscall-dense service paths (nginx p99 34 vs 2.7 ms); Firecracker boot &lt;125 ms, full-cycle p50 0.716 s vs host 0.041 s | public benchmarks, 2026-11/12 | [Isolation substrate](#isolation-substrate-choice) |
| Memory price inflation (infrastructure cost) | 16Gb DDR5 chip $8.70 (Oct 2025) → $48 (Sep 2026), +451%; blended HBM ASP forecast +121–122% YoY into 2027 | agentic-ecosystem Ch 23 vendor SWOT | [agentic-ecosystem](../agentic-ecosystem/index.html) (canonical) |
| Low-latency decode anchor | Trainium3SR: 2,200 tok/s/user on a 1.1T model (vendor preview claim) | AWS re:Invent 2026 (Dec 2) | [agentic-ecosystem](../agentic-ecosystem/index.html) · [aihw references](../aihw/index.html#references) |
</div>

## What every evaluation record should carry
The [attribution record](#agent-harness-tool-requirements) chapter defines the minimum attribution set; the cost/latency layer adds the operational fields that make deployment comparisons possible at all:

- **Cost unit, pinned:** per task, per resolved conversation, per 1K tokens, or per seat — stated next to the score, with the board and date. Boards that publish cost (Kaggle) enable real comparisons; boards that don't force estimates.
- **Latency percentiles:** p50/p95/p99 and TTFT for interactive paths; a mean is not an SLO. The isolation chapter shows how much substrate choice moves these (nginx p99 34 ms vs 2.7 ms between gVisor and runc).
- **Rollback capability:** whether the deployment can be rolled back or killed, how fast, and whether that has ever been exercised — 74% of organizations have rolled back ≥1 agent, so this is an operations requirement, not a failure admission.
- **Trial counts:** k trials + CI (+ pass^k where applicable) — single-trial variance masquerades as progress otherwise.
- **Metric definition:** the exact definition behind every rate (resolution vs containment vs one-touch moves numbers by up to 17 points).

Deployment risk concentrates in irreversible actions, vendor lock-in, and metric instability rather than model failure — which is why the operations fields above, not the model choice, are where post-deployment cost is actually controlled.

<div class="takeaways"><strong>Takeaways — cost/deployment</strong>

- Record cost per task/conversation/token alongside score; boards that publish cost (Kaggle) enable real comparisons.
- Rollback capability is a deployment requirement, not a failure admission.
- Latency percentiles (p50/p95/p99, TTFT) are part of the evaluation record, not ops afterthoughts.
- Cost numbers without a pinned unit are not comparable across boards; the table above is an index of units that exist in the record, not a price survey.
</div>