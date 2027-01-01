# Deep research
Deep research agents gather sources, check claims, synthesize, and produce cited reports — this repository is itself an instance of that workflow. The measurable frontier in 2026: OpenAI's BrowseComp shows Deep Research solving ~51.5% of hard browsing questions versus 9.9% for o1 without browsing, while human trainers gave up on 70.8% of the 1,255 questions they attempted <span class="tag tag-reported">reported</span> (openai.com/index/browsecomp). Trained-on-synthetic-tasks models now compete: Quest-35B reaches 64.6% on BrowseComp and 48.2% on DeepResearch Bench <span class="tag tag-reported">reported</span> (arXiv 2605.24218).

Deep research / Figure 3 — BrowseComp-style solve rates (reported, different boards)

<div class="chart-wrap">
<svg viewBox="0 0 860 240" class="svg-chart" role="img" aria-label="Bar chart: o1 no browsing 9.9 percent, OpenAI Deep Research 51.5 percent, Quest-35B 64.6 percent BrowseComp, humans solved 29.2 percent of attempted">
<g font-size="11" fill="currentColor">
<line x1="150" y1="20" x2="150" y2="190" stroke="var(--line)"/>
<rect x="150" y="34" width="49" height="26" fill="var(--muted)"/><text x="145" y="52" text-anchor="end">o1 (no browsing)</text><text x="205" y="52">9.9%</text>
<rect x="150" y="76" width="257" height="26" fill="var(--accent)"/><text x="145" y="94" text-anchor="end">OpenAI Deep Research</text><text x="413" y="94">~51.5%</text>
<rect x="150" y="118" width="323" height="26" fill="var(--accent2)"/><text x="145" y="136" text-anchor="end">Quest-35B (synthetic tasks)</text><text x="479" y="136">64.6%</text>
<rect x="150" y="160" width="146" height="26" fill="var(--warn)"/><text x="145" y="178" text-anchor="end">human trainers (of attempted)</text><text x="302" y="178">29.2% solved · 70.8% gave up</text>
<text x="150" y="212" font-size="9" fill="var(--muted)">Bars are reported percentages from each source's own board/definition — not a single controlled comparison. BrowseComp: 1,255 questions; humans given up to 2h/question, no AI assistants.</text>
</g></svg>
</div>
Deep research / Table 6 — benchmark families

<div class="tablewrap scrollmax freeze-first">
| Benchmark | What it measures | Known results (reported) | Caveats |
|---|---|---|---|
| BrowseComp (OpenAI) | hard browsing/research questions | DR ~51.5%; o1-no-browse 9.9% | vendor board; question set public |
| DeepResearch Bench | report generation + web retrieval, RACE 5-facet | ICLR 2026, cited 295; 100 tasks, 22 fields | judge-based scoring; contamination surface |
| GAIA | assistant tool-use tasks | used across 2026 agent papers | saturation concerns at frontier |
| WideSearch / DeepSearchQA | wide/deep search variants | cited in arXiv 2602.22675 | definitions differ per paper |
</div>
Source-quality discipline separates deep research from citation-shaped output: primary vs secondary, peer-reviewed vs preprint vs vendor claim, paywall status recorded, prompt injection in web pages treated as a threat, and citation-chain checks. The applications README's deep-research workflow (scope → decomposition → query formulation → source discovery → reading → extraction → claim extraction → cross-checking → contradiction detection → synthesis → citation → self-review) is the reference process; this report follows it.

<div class="takeaways"><strong>Takeaways — deep research</strong>

- Deep research agents now beat human attempt-rates on hard browsing benchmarks; the open question is faithfulness (claim support, citation accuracy), not solve rate.
- Synthetic-task training (QUEST) closes much of the proprietary gap — benchmark contamination and board definitions decide comparisons.
- Keep source-discovery, reading, verification, and writing as separate evaluated stages; a citation-shaped output is not evidence of research.
</div>
