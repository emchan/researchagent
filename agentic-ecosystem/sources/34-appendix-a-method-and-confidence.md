[← Back to main report](#main)

This appendix documents how every factual claim in this book was classified and what each classification does and does not guarantee. The three-level evidence vocabulary (<span class="tag tag-reported">reported</span>, <span class="tag tag-estimate">estimate</span>, <span class="tag tag-unverified">unverified</span>) is applied inline at the claim level, not at the chapter level: a single paragraph can legitimately mix all three. The confidence model below is the contract between the research process and the reader.

## Confidence model

Appendix A / Confidence model table

| Tag | Definition | How it is earned | What it does not guarantee | Usage rules in this book |
|---|---|---|---|---|
| reported | A vendor, company filing, or press source explicitly stated the claim; the tag records that the claim exists and who said it, not that it is true. | Named source with URL and access date (see Appendix B); for financial figures, company results via trackers where the filing itself was not read. | Accuracy, completeness, or independence. Vendor "reported" specs are marketing until independently reproduced; press "reported" figures may derive from a single anonymous source. | Used for vendor specs, announced deals, guidance, launch dates, and company-stated reasons. Never used for the book's own arithmetic or judgments. |
| estimate | A figure or reading computed or judged by the research/writer process from tagged inputs: planning arithmetic, ratios, ordinals, scenario likelihoods, fleet-mix guesses. | The inputs are themselves tagged; the derivation is stated in-section or in Appendix B source notes. | Precision. An estimate is an ordinal or range instrument, not a measurement; two estimates by different authors may legitimately disagree. | Used for all planning arithmetic (break-even utilization, debt/revenue ratios, multiplier charts, bubble ordinals, scenario likelihoods). Estimates are always traceable to tagged inputs. |
| unverified | A claim that could not be confirmed from accessible sources in this research pass, or that is contested between sources without resolution. | Recorded as an open question in the research partials (e.g., MI455X bandwidth 23.3 vs 19.6 TB/s; Crescent Island 160 vs 480 GB; Lambda $50B backlog; Rubin Aug 2026 production start). | Falsity. "Unverified" means "not checked or contested," not "false" — several unverified items may well be true. | Used where sources conflict or were inaccessible (e.g., HiringTempo rate-limited fetch read via search snippet). Unverified items are listed as open questions, never silently dropped. |

## Method: research to chapter

The pipeline followed the shared scaffolding (REPORTING.md) and the project README: dedicated research subagents wrote partial-results files (`research/analysis-*.html`) containing per-chapter findings with evidence tags, source URLs with access dates, and open-question lists; writer subagents consumed those partials plus targeted supplementary searches, keeping raw research out of the orchestrator context. Where a chapter's required artifact had no research backing (Chapters 22–29 and the appendices were "pending" in the research partial at handoff), the writer performed targeted searches — the Ch 26 job-posting data, for example, was gathered live on 2026-12-08 and is sourced in Appendix B with access dates.

Three honest limitations of this method. First, snapshot decay: everything is true as of the stated access dates (2026-12-06 for the research partials, 2026-12-08 for this chapter set); the ecosystem moves faster than the book. Second, secondary sourcing: most financial figures reach this book via trackers (Challenger, TrueUp, layoffs.fyi, TrendForce-derived coverage) rather than primary filings; Appendix B marks which is which. Third, selection: the claims audited in Ch 25 are the ones that reached the research pass, not a systematic sample of all vendor claims. The evidence tags are a prompt for the reader's own verification, not a substitute for it.

<div style="border:2px solid var(--line, #2a3550);border-radius:10px;padding:12px 16px;margin:1em 0;">
<strong>Takeaways — Appendix A</strong>

- <span class="tag tag-reported">reported</span> tags record who said something, not that it is true; vendor-reported specs require independent reproduction before purchase decisions.
- <span class="tag tag-estimate">estimate</span> figures are ordinal/range instruments traceable to tagged inputs; never treat them as measurements.
- <span class="tag tag-unverified">unverified</span> items are preserved as open questions (Appendix B), not dropped — several may be true and are flagged for the reader's verification.

</div>;</section>
<section class="chapter" id="appB">
