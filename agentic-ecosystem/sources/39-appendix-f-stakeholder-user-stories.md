# Appendix F — Stakeholder user stories

[← Back to main report](#main)

## Who this book is for, and what each reader should do with it

The README defines the audience as buyers, builders, and financiers of agentic-AI capacity, and
treats every vendor claim as a claim to be tested rather than a conclusion. The user stories below map
each stakeholder to the decision they face, the artifact in this book that informs it, and the honest
limit of that artifact. They are written as reading orders, not as testimonials: no stakeholder's
outcome is claimed here, and the evidence tags on every underlying figure (<span class="tag tag-reported">reported</span>,
<span class="tag tag-estimate">estimate</span>, <span class="tag tag-unverified">unverified</span>) travel with each
artifact into the reader's own decision process.

Appendix F / User stories table

| Stakeholder | Goal | Decision this book informs | Primary artifacts used | Limit of the evidence |
|---|---|---|---|---|
| Hyperscaler / neocloud infrastructure buyer | Size a 2026–2028 agentic capacity build without over-committing to one vendor or one power envelope. | Which rack generation and cooling class to buy; how much utilization to commit before capital release. | Ch 10 / Rack power chart; Ch 15 / Design A–F tables; Appendix E / TCO calculator; Ch 12 / Memory tier table. | Power and bandwidth figures are vendor-reported or secondary-press; break-even utilization is a linear-model estimate, not a quote. |
| Enterprise CTO / platform owner | Decide between managed endpoints, rented GPU substrate, and self-hosted for agentic workloads. | Stack shape (control plane, sandbox, KV path) and where portability requirements bind. | Ch 20 / Software stacks by deployment mode; Ch 17 / Isolation tiers table; Ch 16 / Workload anatomy table; Ch 4 / Ranked picks. | Managed-endpoint internals are unverified by definition; picks are planning baselines, not procurement advice. |
| Financier / investor | Assess concentration, bust exposure, and whether 2026 capex guidance is sustainable. | Position sizing across chips, cloud, neoclouds; which scenario hedges to hold. | Ch 5 / Capex guidance charts; Ch 23 / Bust exposure table + fleet-mix charts; Ch 27 / Scenario matrix; Ch 29 / Red-team scenarios. | Guidance figures are company-stated or tracker-derived; scenario likelihoods are judgment ordinals, not probabilities. |
| Chip / system vendor product manager | Find where the market is under-served and which claims survive audit. | Roadmap priorities, claim framing, and the 2027 tests buyers will actually run. | Ch 25 / Claim-by-claim audit; Ch 23 / SWOT + 2027 tests; Ch 9 / Vendor priority tables; Ch 26 / Company signals. | Audit covers claims that reached the research pass, not a systematic sample; job-posting signals are inference. |
| Compliance / policy lead | Map regional obligations (EU AI Act GPAI, China procurement, US export controls) onto rack and inference placement. | Where inference and storage may live; what must be auditable per jurisdiction. | Ch 7 / Regional compliance table; Ch 6 / Two-stack comparison; Ch 13 / Residency flow mermaid. | Regulatory status is as of the 2026-12-08 snapshot; legal advice requires counsel, not a report. |
| Researcher (this repository's audience) | See how one deep-research pipeline handles evidence tags, subagent checkpoints, and artifact numbering at book scale. | Which scaffolding conventions to reuse or reject in sibling projects. | Appendix A / Confidence model; Appendix C / Artifact ledger; Appendix B / Source notes; research/analysis-*.html partials. | AI-generated throughout; every claim remains the reader's to verify against the cited sources. |

## How to use the reading orders

Each row above is a path through the book, not a substitute for the underlying evidence: the
artifacts listed are the ones whose captions carry the section-based labels defined in the README
(e.g., `Ch 15 / Design E comparison table`), so a reader can jump from a decision to the
exact table, chart, or calculator that supports it and onward to Appendix B's source notes and access
dates. Where two artifacts disagree — for example conflicting JPMorgan use-case counts or HBM4
bandwidth figures — the disagreement is preserved in the chapters and listed in Appendix B rather than
silently resolved.

<div style="border:2px solid var(--line,#2a3550);border-radius:10px;padding:12px 16px;margin:1em 0;">
<strong>Takeaways — Appendix F</strong>

- Six stakeholders, six reading orders: each maps a decision to specific labeled artifacts and states the evidence limit a buyer should carry into the decision.
- No user story claims an outcome; the book informs decisions, and every figure keeps its reported/estimate/unverified tag when it leaves this appendix.
- Disagreements between sources are preserved (Ch 25, Appendix B), not averaged away — a reader can see exactly where the evidence is contested.

</div>
</main>

<footer>Snapshot date 2026-12-08 (research partials dated 2026-12-06). Evidence tags: <span class="tag tag-reported">reported</span> = vendor/press claim; <span class="tag tag-estimate">estimate</span> = computed or judgment figure; <span class="tag tag-unverified">unverified</span> = could not confirm. AI generated — may contain mistakes.</footer>
