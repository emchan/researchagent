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

<div class="takeaways"><strong>Takeaways — coding agents</strong>

- Board + harness explain the 76.8–98.2% SWE-bench spread; always record harness, board, attempt budget, and date with any score.
- Reference implementations (Claude Code Action, mcpfs, Terraform provider) carry explicit maturity caveats — mcpfs is a developer demo, not production.
- Never equate one suite's passage with security, maintainability, or transfer; check what was actually run.
</div>
