# Safety, privacy, policy, compliance, audit, human oversight
Cross-domain control patterns observed in the sourced record: **enforceable authority over prompts** (JPMorgan payments: mandates, not instructions); **account-boundary gatekeeping** (JPMorgan blocks outside agents); **signed agent mandates** (Hyundai Card/Kinexys PoC); **responsible disclosure with maintainer ownership** (security pipelines; 34 zero-days disclosed); **clinician signature as authorization boundary** (medical); **jurisdiction-aware placement** (EU AI Act GPAI enforcement from 2026-08-02; China's domestic-chip procurement list; US export controls per CRS R48642). Audit logs, data residency, minimum-necessary access, and human review of irreversible actions recur in every domain's requirements.

## Control patterns and where each is documented
Every pattern below is owned by a canonical chapter in this report; this table is the index, not a restatement. The common shape: authority lives **outside** the model — in mandates, boundaries, gates, and jurisdiction — because prompts are advisory and can be rewritten by the run itself (the permission-reply policy-rewrite vector in [sandbox escapes](#sandbox-escape-discussion) is the cautionary case).

Safety / Table 16a — cross-domain control patterns

<div class="tablewrap scrollmax freeze-first">
| Control pattern | Documented instance (source, date) | Domain | Canonical home |
|---|---|---|---|
| Enforceable authority over prompts | JPMorgan payments team: agentic payments need "enforceable controls, not prompts" (jpmorgan.com/payments) | financial | [Financial risk](#financial-risk) |
| Signed agent mandate | Hyundai Card + Kinexys PoC: AI agent managed Euro liquidity in a blockchain-deposit account under a signed mandate defining its authority (JPMorgan newsroom) | financial | [Financial risk](#financial-risk) |
| Account-boundary gatekeeping | JPMorgan blocks outside AI agents (Meta's Muse, Instinct) from direct account access (CNBC, 2026-10-13) | financial | [Financial risk](#financial-risk) |
| Clinician signature as authorization boundary | Ambient scribes draft notes; clinician review/signature authorizes (npj Digital Medicine s41746-026-02554-0) | medical | [Medical](#medical) |
| Maintainer-owned responsible disclosure | Agent pipeline found + responsibly disclosed 34 confirmed zero-days; maintainers validate and patch (ICLR 2026 proceedings) | security | [Security bugs](#security-bugs) |
| Default-deny egress; policy stored outside the run | Five lab-disclosed incidents Jul–Sep 2026 all involved "isolated" environments retaining egress; permission replies can delete operator deny rules (arXiv 2611.32195) | security | [Sandbox escapes](#sandbox-escape-discussion) |
| Confirmation before sensitive/irreversible actions | Support deployments: confirm before refunds/account changes; τ-bench checks required database writes + user communications | support | [Customer support](#customer-support) |
| Jurisdiction-aware placement | EU AI Act GPAI obligations + Commission/AI Office enforcement from 2026-08-02 (fines up to €15M or 3% worldwide turnover; Art 111(3) grandfathering to 2027-08-02); China "secure and reliable" procurement list (membership contested); CRS R48642 export-control guidance | all | [Compliance & regulation](#compliance-regulation-design) |
</div>

## Human oversight is a design artifact
Human oversight is not one control but a family of them, and each instance differs in **what the human reviews, when, and with what authority**: clinician signature after the fact (medical); PR review + CI gates before merge (coding); adverse-decision review queues for regulated finance paths (estimate, per the compliance chapter's regime table); maintainer validation before disclosure (security); confirmation prompts on refunds (support). The [compliance chapter](#compliance-regulation-design) formalizes the same pattern as regulation-owned ("oversight is a workflow, not a checkbox"); the [failure ledger](#failure-ledger) records what happens when the workflow is missing (rollbacks: 74% of organizations rolled back or shut down ≥1 agent, Maven AGI). Design questions that recur everywhere: sampling rate of reviews, authority to halt, whether the oversight queue can see the audit trail, and who owns remediation after an incident.

## Privacy controls recur as architectural properties
The privacy controls that appear in every domain are the same five, and each is an architecture decision rather than a policy statement: **minimization** (the retriever must know the purpose of a query, not just its content — [compliance chapter](#compliance-regulation-design)); **minimum-necessary access** (PHI never enters general-purpose prompts or logs; retrieval scoped to consented corpora — [medical](#medical)); **deletion that propagates** (erasure must reach vector indexes, caches, and log stores, not just the source database); **audit trails** (append-only/object-lock logs double as incident-response and regulator-reporting tools); and **residency pinning** (per-jurisdiction deployment profiles). The open question the compliance chapter registers — whether regulators treat cryptographic erasure (destroying the keys protecting a deleted vector) as true deletion — applies equally to agent memory stores; until it is answered, deletion certificates per request class are the defensible posture.

<div class="takeaways"><strong>Takeaways — safety/compliance</strong>

- Authority must be enforced outside the model (mandates, boundaries, gates) — prompts are not controls; a run can rewrite in-run policy, so policy must live outside the run.
- Compliance claims require checking the actual law/product/jurisdiction first (EU AI Act dates verified via EC sources; China list membership contested and preserved, not resolved).
- Human oversight is a design artifact (what it reviews, when, with what authority), not a vibe — and its absence shows up in the ledger as rollbacks.
- Privacy controls (minimization, minimum-necessary, propagating deletion, audit trails, residency) are architectural properties; policy text alone fails audits.
</div>