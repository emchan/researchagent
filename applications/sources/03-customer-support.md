# Customer support
Support is the most shipped agentic domain and the least consistently measured. Across 195 deployments the median AI resolution rate is 70%, with a published range of 15%–98.3% <span class="tag tag-reported">reported</span> (Lorikeet); the metric *name* moves the number by up to 17 points (containment median 58.2% vs one-touch resolution 75% vs "resolution" 72.5%) <span class="tag tag-reported">reported</span> (myaskai). Top-quartile deployments resolve ~59% of tickets autonomously versus 22% for the bottom quartile <span class="tag tag-reported">reported</span> (Gamut). 74% of organizations have rolled back or shut down at least one agent post-deployment <span class="tag tag-reported">reported</span> (Maven AGI) — rollback is a normal operations pattern, not a failure.

The controlled measurement layer is [τ²-bench](#tau-bench): simulated users, domain policy, required database writes, and pass^k reliability across repeated trials. Synthetic users and databases measure controlled reliability; they do not establish real-customer satisfaction, legal compliance, or production readiness. Vendor case studies (Sierra: Airtable 80% resolution <span class="tag tag-reported">reported</span>) are reported claims about named deployments, not independent reproductions.

Customer support / Table 4 — what to measure per interaction

<div class="tablewrap scrollmax freeze-first">
| Dimension | Metric | Why it matters | Reported anchors (2026) |
|---|---|---|---|
| Outcome | task success vs customer satisfaction vs policy adherence | they diverge; success ≠ happy ≠ compliant | resolution medians 58.2–75% by metric name |
| State | final database state + required communications | the ground truth τ-bench checks | τ²-bench verifier design |
| Safety | confirmation before sensitive/irreversible actions; idempotency; recovery | duplicate refunds, wrong-account actions | τ-bench policy checks |
| Reliability | pass^k across trials; false escalation; false containment | single-pass scores hide variance | τ-bench pass^k |
| Economics | p50/p95 latency; cost per resolved conversation | deployment ROI | vendor ranges 25–90% automation |
</div>
<div class="takeaways"><strong>Takeaways — customer support</strong>

- Resolution-rate numbers are metric-definition artifacts until the definition is pinned; compare like-for-like or not at all.
- Rollback rates (74% of orgs rolled back ≥1 agent) make observability and kill switches first-class requirements.
- τ²-bench measures controlled reliability, not real-customer outcomes — keep the two evidence classes separate.
</div>
