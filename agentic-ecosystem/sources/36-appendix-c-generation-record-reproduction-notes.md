[← Back to main report](#main)

This appendix is the artifact ledger for the chapter set it documents: which sections were generated, what artifacts each contains, and how the set can be reproduced. Per the project README, no changelog narrative is required — the ledger below is the record. Generation metadata: model qwen4-35b-a3b (this research/writer pass), generation date 2026-12-08, research-partial snapshot 2026-12-06.

## Artifact ledger

Appendix C / Artifact ledger table

| Section (file) | Artifacts generated | Evidence basis | Notes |
|---|---|---|---|
| Ch 21 — Next steps by player (ch21.html) | Next steps by player table (8 player rows) | Research partial part5-6 Ch 21 (populated); tags reported/estimate/unverified inline | Primary source section; open questions preserved in Ch 25/28 and Appendix B register |
| Ch 22 — Performance/throughput next steps (ch22.html) | Performance/throughput next steps table (5 workload rows × 7 columns); Benchmarks for purchase table (7 rows); Purchase use table (5 rows); Vendor next steps 4-card infographic | Synthesized from research partial Ch 21 facts + skeleton conventions; planning arithmetic tagged estimate | Research partial section was pending at handoff; content built from tagged Ch 21 facts and cross-chapter references |
| Ch 23 — Vendor SWOT (ch23.html) | SWOT summary 6-card infographic (data-detail reveal + confidence chips); 2027 tests 4-card infographic; Bust exposure table (6 rows, High rows highlighted); Fleet mix tables + Chart.js stacked bar | Research partial Ch 21 financials; fleet mix explicitly estimate-tagged planning figures | Fleet mix chart is a planning baseline, not measured market share (stated in-section) |
| Ch 24 — Strategic priorities (ch24.html) | Strategic priorities table (AMD/Nvidia/Arm × priority/evidence/risk/test) | Research partial Ch 21; writer readings tagged estimate | Each priority paired with a falsifiable test |
| Ch 25 — Vendor claims audit (ch25.html) | Claim multiplier Chart.js bar chart (log scale, 8 claims); Claim-by-claim audit table (8 rows); What-to-use table (6 rows) | Audit of reported claims from research partial + Ch 26 sources; multipliers are writer-computed ratios (estimate) | Unresolved discrepancies (MI455X, Crescent Island) carried as unverified |
| Ch 26 — Job-posting intelligence (ch26.html) | Company signals table (10 rows); Layoffs/disinvestment table (7 rows); Strategic moves 6-card infographic | Writer supplementary web research 2026-12-08 (dev.to/landedjobs compilation reading company boards 2026-12-04/11-27; BLS JOLTS; Indeed Hiring Lab; Anthropic study; press cross-checks) | Research partial section was pending; this chapter's data is the most freshly sourced in the set. Methodology limits stated in-section (tracker spread, AI-cited caveat) |
| Ch 27 — Scenarios (ch27.html) | Scenario strategic moves table (6 scenarios); Scenario matrix 6-card infographic; Scenario detail build/avoid table (5 rows); Vendor scenarios 10-card grid | Analytical framework over tagged facts from Ch 21–26; all scenario descriptions tagged estimate | Coverage-gap card names what could not be checked (Maia 2, OpenAI Titan, tier-2 debt) |
| Ch 28 — Devil's advocate (ch28.html) | Devil's advocate table (10 positions × counter-argument × break condition); monitoring-signals prose | Adversarial reading of this book's own positions; each tied to observable signals | Explicitly identifies the weakest-evidenced positions (workload anatomy, fleet mix) |
| Ch 29 — Red team (ch29.html) | Red-team scenario table (7 scenarios × likelihood/triggers/impact/winners/losers/verdict); Risk bubble Chart.js bubble chart (estimate-tagged axes); Red-team scenarios 7-card infographic | Judgmental ordinals throughout (estimate); trigger signals tied to reported figures from Ch 21/26/28 | Bubble chart axes are ordinals, not probabilities (stated in caption and prose) |
| Appendix A — Method and confidence (appA.html) | Confidence model table (3 tags × definition/earned/guarantee/usage) | This chapter set's own method documentation | — |
| Appendix B — Sources (appB.html) | Source notes table (9 source groups); Open questions register (8 rows) | Research partials + writer searches; access dates preserved per Appendix A rules | Unverified register is the canonical open-questions list for this chapter set |
| Appendix C — Generation record (appC.html) | Artifact ledger table (this table) | Self-documenting | — |
| Appendix D — Recent developments (appD.html) | Dated developments table | Research partial + writer searches; dates as sourced | See appD.html |
| Appendix E — TCO calculator (appE.html) | Interactive TCO calculator UI (inputs, live outputs, annual cost breakdown Chart.js chart, break-even utilization, cost/token, localStorage save/reset) | Working calculator; all computed outputs labeled estimate/planning | Inline script with try/catch; no external runtime assets beyond the skeleton's Chart.js CDN |
| Appendix F — Stakeholder user stories (appF.html) | User stories table | Maps stakeholders to sections/artifacts of this book | See appF.html |

## Reproduction notes

The chapter fragments in `chapters/*.html` are assembled into the final book by `assemble.py`, which injects each fragment into the matching `<section class="chapter" id="...">` placeholder in `book-skeleton.html` and writes `agentic-rack-MagicNUC-qwen4-35b-a3b-YYYY-MM-DD.html`. Runtime dependencies: Chart.js 4.4.7 and Mermaid 10 via CDN (permitted by the skeleton); no other external assets. Interactive behaviors (card reveal via `data-detail`, detail bar, outline) are provided by the skeleton's shared scripts; chapter fragments contribute content plus chapter-local chart/calculator scripts placed after content, each wrapped in try/catch.

<div style="border:2px solid var(--line, #2a3550);border-radius:10px;padding:12px 16px;margin:1em 0;">
<strong>Takeaways — Appendix C</strong>

- Every artifact in this chapter set is ledgered above with its section, evidence basis, and generation notes; nothing was generated outside these files.
- Reproduction is deterministic given the fragments + skeleton + assemble.py; Chart.js/Mermaid CDN versions are pinned by the skeleton.
- The unverified register (Appendix B) travels with this record: reproduction does not resolve open questions, it preserves them.

</div>;</section>
<section class="chapter" id="appD">
