# References + evidence appendix
References / Table 16 — numbered sources (all accessed 2026-12-08 unless noted)

<div class="tablewrap scrollmax freeze-first">
| # | Source | Supports | Access status |
|---|---|---|---|
| 1 | AgentKernelArena — arXiv 2605.16819 (AMD; submitted 2026-05-16) | 196 tasks; 6.89×/6.69×/2.13× speedups; unseen-shape correctness drops; agent workflow design | abstract + PDF link checked 2026-12-08 (full text via /pdf/2605.16819) |
| 2 | τ-bench — arXiv 2406.12045 (Yao, Shinn, Razavi, Narasimhan) | τ-bench design; pass^k | arXiv abstract |
| 3 | sierra-research/tau2-bench | τ² domains (retail/airline/telecom/banking/KR); voice full-duplex | GitHub repo + releases |
| 4 | sierra-research/tau-bench | original τ-bench; telecom addition; "use τ²" pointer | GitHub repo |
| 5 | tbench.ai · laude-institute/terminal-bench · harbor-framework | Terminal-Bench primary sources; 4.1 = 66 tasks, hardened verifiers | secondary boards corroborate count |
| 6 | snorkel.ai TB leaderboard · llmbenchmark.ai · benchleader.com | board-dependent TB scores (75.7–84.7%) | aggregator boards |
| 7 | <a href="https://cekura.ai">cekura.ai</a> τ-bench explainer | tau2 text pass^1 board (87.9/85.3/84.8) | aggregator — verify vs repo leaderboard |
| 8 | When Evaluators of AI Agents Disagree — arXiv 2611.14581 | evaluator disagreement on tau2-bench (commit 363133a) | arXiv HTML |
| 9 | BrowseComp — OpenAI | DR ~51.5% vs o1 9.9%; human 70.8% gave up | vendor page |
| 10 | DeepResearch Bench · ICLR 2026 proceedings | 100 tasks/22 fields; RACE facets; cited 295 | project page + proceedings PDF |
| 11 | QUEST — arXiv 2605.24218 | synthetic-task training; Quest-35B 64.6% BrowseComp | arXiv PDF |
| 12 | PhysicianBench — arXiv 2605.02240 · TeleMedBench 2611.38796 · MedScribe (Vals) · MedConv 2610.08161 | medical benchmark landscape | arXiv/vendor pages |
| 13 | Omission blindness — arXiv 2608.31016 | judges verify presence, not absence | arXiv HTML |
| 14 | Ambient scribe scaling — npj Digital Medicine 2026 · PMC13052704 | scribe barriers; documentation review | journal/PMC |
| 15 | SEC-bench — arXiv 2605.26548 · CVE-Bench (Zhu et al. 2025, cited 157) · CyberExplorer 2602.08023 · SecTest-Eval (OpenReview) | security benchmark families | arXiv/OpenReview/experts.illinois.edu |
| 16 | ICLR 2026 proceedings (34 zero-days paper) | agent-found zero-days, responsibly disclosed | proceedings PDF |
| 17 | defending-code-reference-harness · oss-scanner · codex-security | security reference tooling + maturity caveats | GitHub repos |
| 18 | RTL cluster: VerilogEval v2, RTLLM 2.0, CVDP, ChipBench via LeanHardware 2612.05355; RTL-BenchLS 2606.08976; synthesis-in-the-loop 2603.11287; 2607.22759 | hardware-design benchmarks | arXiv |
| 19 | Financial: councils.forbes.com (JPMorgan ~$18B, 400+); neuralfactory.ai (450+, ~$1.5B); cnbc.com 2026-10-13 (blocked agents); jpmorgan.com/payments newsroom (controls; Hyundai Card/Kinexys mandate); SSRN 5161209 (AML review) | financial-risk domain facts | press/vendor/academic |
| 20 | Support: supportrequest.ai/benchmarks; gamut.so; lorikeetcx.ai (195 deployments); myaskai.com (metric naming ±17pts); mavenagi.com (74% rollback); sierra.ai/customers/airtable (80%) | support metrics | vendor/aggregator |
| 21 | Coding: llmstiger.com; theaggregate.ai (Vals); kaggle.com board (mini-swe-agent 2.4.6, $1.79/task); benchleader.com; tokenando.ai | SWE-bench board spread | aggregator boards |
| 22 | Regulatory: digital-strategy.ec.europa.eu (GPAI enforcement 2026-08-02); ec presscorner IP_26_1714; congress.gov CRS R48642 | EU AI Act dates; export-control guidance | official/government |
| 23 | HeroDevs "2026 State of the Open Source CVE Remediation Gap" (vendor annual report; DRIFT Index™ 2026 reading 165; critical CVEs 9,736 vs 3,428 Jan–Oct (+184%); reservation→publication median 11 d; 3-in-4 framework CVEs hit already-unsupported lines; 287 packages unfixed-CVE + no release >1 yr; ~9-in-10 Spring releases on no-upstream-fix versions) | CVE remediation-gap magnitudes; EOL tail as attack surface; corroborates the discovery-vs-assurance asymmetry (08-security-bugs, 25-security-backporting-matrix) | vendor page checked 2026-12-30; full 47-pp PDF form-gated on page; vendor-reported, not independently re-derived |
| 24 | Codebase-Memory: Tree-Sitter-Based Knowledge Graphs for LLM Code Exploration via MCP — arXiv 2603.27277 (2026-03-28) | graph-agent vs file-explorer:83%/92% quality at10× fewer tokens,2.1× fewer tool calls;14 MCP tools | arXiv HTML |
| 25 | sdsrss/code-graph-mcp (GitHub) | tiered tree-sitter extraction, BM25+vector RRF, route tracing, impact/dead-code, L0–L3 context compression, Claude Code plugin | GitHub repo |
| 26 | CodeGraphContext/CodeGraphContext (GitHub) | property graph (files/symbols/calls/imports); CLI/MCP/HTTP + mermaid export | GitHub repo |
| 27 | intuit/infigraph (GitHub) | Neo4j Cypher + BM25/Model2Vec hybrid search; cross-file resolution | GitHub repo |
| 28 | ram-tewari/PHAROS (GitHub) | git-indexed retrieval: nDCG@100.394→0.697; repo Q&A5→14/30; call resolution35–56% (self-reported limits) | GitHub repo + evals |
| 29 | ajankurjain/central-code-knowledge-graph (GitHub) | multi-repo Neo4j; REST/GraphQL/MCP; architecture-map coupling warnings | GitHub repo |
| 30 | Best self-hosted code graph for AI coding agents (ClickHouse Loom,2026-12-30) | buyer's-guide framing: defined/called/changes-with vs text search | docs guide |
</div>
## Open questions / unchecked

- AgentKernelArena current repo task counts per category (24/148/24 is the README's paper-version record) — recheck <a href="https://github.com/AMD-AGI/AgentKernelArena">github.com/AMD-AGI/AgentKernelArena</a> revision.
- τ²-bench official leaderboard numbers vs aggregator summaries (cekura/longtermwiki differ: 69.8% best vs 87.9% top).
- Terminal-Bench 4.1 task count (66) confirmed on secondary boards; confirm on tbench.ai directly.
- JPMorgan use-case count conflict (400+ vs 450+) — both preserved, never averaged.
- CVDP/ChipBench scale — not captured this pass.
- Which support resolution figures are independently reproduced vs vendor-reported — not separable from public sources.

## Evidence vocabulary
<span class="tag tag-reported">reported</span> = explicitly stated in a named source (vendor, press, leaderboard, paper); records that the claim exists, not that it is true. <span class="tag tag-estimate">estimate</span> = computed or judgment figure traceable to tagged inputs. <span class="tag tag-unverified">unverified</span> = could not confirm from accessible sources in this pass, or contested between sources. Access dates: 2026-12-08 unless noted. No benchmark result in this report was independently reproduced; every score carries its board/harness attribution.

<div class="takeaways"><strong>Takeaways — References + evidence appendix</strong>- Every score carries its board, harness, and date; reported vendor claims are not independently reproduced here.- Unresolved conflicts (counts, leaderboard snapshots) are preserved side by side, never averaged.- Open questions list what was not checkable in this pass and what would resolve each.</div>
