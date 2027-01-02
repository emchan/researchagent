# Coding agents
Coding agents are the most deployed agentic workload and the most board-sensitive benchmark. SWE-bench Verified top scores in late 2026 range from 76.8% to 98.2% **depending on the board and harness**: Claude Opus 4.7 (max) 83.5% (llmstiger, median 56.4% across 73 models); 97.0–98.2% on Vals AI/Kaggle boards with the mini-swe-agent 2.4.6 harness at ~$1.79/task; Claude Opus 4.5 76.8% on the bash-only board; Claude Opus 4.8 88.6% (tokenando) <span class="tag tag-reported">reported</span>. The spread is a harness/board/attribution story, not a model-quality story.

Coding agents / Figure 4 — SWE-bench Verified top score by board (reported, Nov 2026)

<div class="chart-wrap">
<svg viewBox="0 0 860 250" class="svg-chart" role="img" aria-label="Bar chart of SWE-bench Verified top scores: benchleader bash-only 76.8, llmstiger 83.5, tokenando 88.6, Vals AI 97.0, Kaggle mini-swe-agent 98.2">
<g font-size="11" fill="currentColor">
<line x1="240" y1="16" x2="240" y2="212" stroke="var(--line)"/>
<rect x="240" y="26" width="306" height="24" fill="var(--muted)"/><text x="235" y="43" text-anchor="end">benchleader (bash only)</text><text x="552" y="43">76.8%</text>
<rect x="240" y="66" width="334" height="24" fill="var(--accent)"/><text x="235" y="83" text-anchor="end">llmstiger (Opus 4.7 max)</text><text x="580" y="83">83.5%</text>
<rect x="240" y="106" width="354" height="24" fill="var(--accent)"/><text x="235" y="123" text-anchor="end">tokenando (Opus 4.8)</text><text x="600" y="123">88.6%</text>
<rect x="240" y="146" width="388" height="24" fill="var(--accent2)"/><text x="235" y="163" text-anchor="end">Vals AI (Opus 5)</text><text x="634" y="163">97.0%</text>
<rect x="240" y="186" width="393" height="24" fill="var(--accent2)"/><text x="235" y="203" text-anchor="end">Kaggle (mini-swe-agent 2.4.6)</text><text x="639" y="203">98.2%</text>
<text x="240" y="236" font-size="9" fill="var(--muted)">Each bar is a different board's #1 with its own harness and attempt budget — the spread measures the boards, not one model. Cost column exists only on the Kaggle board ($1.79/task).</text>
</g></svg>
</div>
Coding agents / Table 8 — reference implementations & sources (from the project README)

<div class="tablewrap scrollmax freeze-first">
| Implementation | What it is | Check before relying on it |
|---|---|---|
| Claude Code Action | general-purpose coding agent for GitHub PRs/issues; runs on your infrastructure | permissions, sandboxing, tool access, version, current docs |
| mcpfs | MCP servers exposed as a read-only filesystem (FUSE/virtio-fs) | developer demo, not production; trusted servers only; bearer-token HTTPS |
| Terraform Provider for OpenAI | official IaC provider for OpenAI Administration API resources | beta status, credential scopes, state protection, webhook secrets creation-only |
</div>
Evaluation discipline for coding agents: hidden + visible tests, regression checks, test gaming detection, patch size/correctness, unseen repositories, commit/environment reproducibility, flaky tests, hallucinated APIs, dependency safety, and model+harness+tool+benchmark version attribution. Test passage on one suite does not equate to correctness, security, maintainability, or transfer.

## Code graphs for context: the structural alternative to grep

**The problem.** File-reading-and-grep agents burn thousands of tokens per query without structural understanding — every question re-discovers the same definition/caller/import facts. The emerging answer is to parse the repository once (tree-sitter ASTs, plus LSP-style type resolution for Go/C/C++ where receivers and pointer indirection break naive matching), build a persistent **property graph** (nodes: files, functions, classes, routes; edges: CALLS, IMPORTS, CONTAINS, INHERITS, HTTP_CALLS, TESTS…), and expose it to the agent as typed MCP tools — `search_graph`, `trace_call_path`, Cypher-like `query_graph`, git-diff impact analysis — so structure becomes a lookup instead of a search.

**Measured tradeoff** (Codebase-Memory, arXiv:2603.27277 —31 repos ×31 languages, Claude Opus 4.6 for both arms): the graph agent reaches **83% answer quality vs 92% for a file-explorer** (90% of explorer) at **~10× fewer tokens and 2.1× fewer tool calls**, with structural queries answered in <1 ms versus 10–30 s of grep-read-parse looping; the index cost is paid once (6 s for 49K nodes) and amortized. Graph-native queries (hub detection, caller ranking) win or tie in 19 of 31 languages — closest in functional languages — while the explorer keeps the edge wherever line-level truth matters: full source context (16/31), exhaustive call-site grep (10/31), and macro-heavy C, where macros never enter the AST (0.58 vs 1.00).

**The tool spectrum (dated 2026-12/2027-01):** Codebase-Memory (single static binary, 66 tree-sitter grammars, SQLite, 14 MCP tools, file-watcher incremental re-index); code-graph-mcp (tiered full/smoke/limited extraction per language, BM25 + vector RRF, HTTP-route tracing, dead-code and impact analysis, L0→L3 context compression, Claude Code plugin); CodeGraphContext (CLI/MCP/HTTP gateway + mermaid architecture export); intuit/infigraph (Neo4j Cypher + BM25/Model2Vec hybrid); PHAROS (git-indexed PostgreSQL, keyword/dense/hybrid/call-graph modes, `path:line`-cited context); central-code-knowledge-graph (multi-repo Neo4j with architecture-map coupling warnings). The buyer's-guide framing (ClickHouse Loom, 2026-12-30): a code graph answers the three questions text search leaves open — where a symbol is defined, who calls it, and what changes with it.

**Where it sits against the alternatives:** grep-first agents (zero setup, but re-discover structure every query); LSP/symbol servers (precise lookup, no edges or blast-radius); chunk-embedding RAG (semantic recall, no structure); and the graph (index once, traverse fast — but only over what was statically extracted).

**Honest gaps:** static structure only — dynamic dispatch, reflection and macros are invisible (macro-heavy C was the worst measured case); call-site resolution is conservative in practice (PHAROS resolves 35–56% of call sites; the rest routes to stdlib/dependencies); freshness needs watchers (Merkle/incremental indexing in the better tools); quality still trails file exploration for source-context questions; evals are small and often author-graded (Codebase-Memory's answers were graded by the first author); and several tools are single-maintainer betas — PHAROS reports that its repository-memory evaluation *failed its own primary measure*, which is exactly the disclosure discipline to demand of this class.

**In-repo precedent:** this report's own hwaccel work is a worked example at small scale — a Python AST index of key functions and their callers plus a Mermaid call graph of capability entry points — and the knowledge base's `kb/graph.json` applies the same property-graph idea at page rather than code scale.

<div class="takeaways"><strong>Takeaways — coding agents</strong>

- Board + harness explain the 76.8–98.2% SWE-bench spread; always record harness, board, attempt budget, and date with any score.
- Reference implementations (Claude Code Action, mcpfs, Terraform provider) carry explicit maturity caveats — mcpfs is a developer demo, not production.
- Code graphs trade ~10% of answer quality for ~10× fewer tokens on structural queries — but never replace line-level reading for macros or dynamic dispatch; record the tool, index date, and call-resolution coverage behind any graph-sourced claim.
</div>
