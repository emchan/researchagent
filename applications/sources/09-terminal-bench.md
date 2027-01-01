# Terminal-Bench
Terminal-Bench evaluates agents in real terminal environments: English task instructions, sandboxed execution, required artifacts, reference/oracle solutions, test-script verifiers, timeouts, and cleanup rules. The current official board is **Terminal-Bench 4.1 = 66 tasks** — the same task set as 4.0 with **hardened verifiers** for correctness and reward-hacking resistance <span class="tag tag-reported">reported</span> (snorkel.ai leaderboard; hub.harborframework.com org board). Primary sources: [tbench.ai](https://www.tbench.ai/), [laude-institute/terminal-bench](https://github.com/laude-institute/terminal-bench), [harbor-framework/terminal-bench](https://github.com/harbor-framework/terminal-bench). Trajectory: the TB 2.0 top score rose from ~20% (Feb 2025) to 77.3% (early 2026) <span class="tag tag-reported">reported</span> (sdclabs); published November 2026 boards show GPT-5.5 at 84.7% (llmbenchmark.ai) and Meta 76.2%±2.4 / GPT-5.6 Luna (Codex CLI) 75.7%±2.6 (snorkel.ai TB 2.1 board) — board-dependent, as with SWE-bench.

**Terminal-Bench-Science** was announced August 2026 (Artificial Analysis; GPT-6 Astra max 63%, Claude Opus 5.5 xhigh 62%) <span class="tag tag-reported">reported</span> via aggregator — secondary sourcing, marked unverified until the primary board is checked. Domains span software, ML, science, operations, security, hardware, media, and sysadmin. What a score proves: task completion under the released task set, harness, and verifier revision — not formal correctness, production safety, or transfer.

Terminal-Bench / Table 10 — evaluation record fields

<div class="tablewrap scrollmax freeze-first">
| Field | Why it is required | 2026 example |
|---|---|---|
| Task version + count | boards revise/rotate tasks; counts change | 4.1 = 66 tasks (same as 4.0, hardened verifiers) |
| Harness + agent + model version | harness moves scores more than models sometimes | Codex CLI vs Claude Code vs mini-swe-agent |
| Trials + confidence intervals | single trials hide variance (±2.4 reported) | snorkel board reports ±CI |
| Reward-hacking resistance | verifiers are attacked by agents | 4.1 hardening pass |
| Verifier revision | false positives/negatives change scores | — |
</div>
<div class="takeaways"><strong>Takeaways — Terminal-Bench</strong>

- Report results only for a precise benchmark release + harness + model version; board scores are not comparable across sites.
- Verifier hardening is an arms race with reward hacking — the benchmark version matters as much as the model.
- Terminal task completion ≠ formal correctness, production safety, or transfer to other tasks.
</div>
