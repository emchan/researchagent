# Cost per solved task: the unit economics that actually get compared

Benchmark leaders are quoted as accuracy; buyers are quoted as **cost per solved task**. This
chapter states the unit-economics formula, the multipliers that move it, and where published
numbers exist versus where they are `[not-checked]`.

## 3.1 The formula

cost_per_solved_task = (tokens_in × price_in + tokens_out × price_out + cache_read × price_cache
+ verification_cost + escalation_cost) × attempts_per_solution / solve_rate

Every term is a lever; the multipliers are what vendors under-advertise:

| Lever | What moves it | Direction | Evidence |
|---|---|---|---|
| tokens per attempt | Context discipline, KV reuse, retrieval vs stuffing | ↓ with caching + summarization | Price source cache-read tiers |
| attempts per solution | Retry policy, crash-dump replay, partial-credit grading | ↓ with replay/recovery (agentic ch. 40) | `[not-checked]` per task class |
| solve_rate | Model capability at the task's difficulty tier | ↑ with frontier models; ↓ with prompt drift | Benchmark tables (SEC-bench, CVE-Bench, CyberGym) |
| verification cost | Sanitizer/test harness per solved artifact | Bounded; paid once per attempt, not per solve | Benchmark harnesses |
| escalation cost | Human review share of tasks | The term that sets the floor for regulated workloads | `[not-checked]` |

## 3.2 Why accuracy tables mislead on cost

- A benchmark score is a **solve_rate at one price point in one substrate**; change model tier,
  retry policy, or isolation substrate and the cost per solved task moves independently of the score
  (agentic ch. 42 substrate-pinning argument).
- Output price weights differ 8× across tiers (GPT-6 Luna $0.50/M output vs Astra $40/M): a model
  that solves 90% of easy tasks at Luna prices beats a 95% solver at Astra prices on cost per solved
  task until escalation terms dominate.
- Cache-read pricing (5-25× below input) makes **agentic loops with stable prefixes** (same system
  prompt + repo context) dramatically cheaper per solved task than stateless chat at equal scores.

## 3.3 Reading order for a buyer

1. Fix the substrate (isolation) and the grading criteria (version-pinned benchmark).
2. Measure attempts_per_solution and tokens_per_attempt on *your* task mix, not the vendor's demo.
3. Compare cost per solved task including escalation for the workload class you actually run.
4. Treat vendor accuracy tables as capability telemetry; treat cost per solved task as the buying
   criterion.

## 3.4 The benchmark cost matrix (published figures)

Published per-task costs exist for only part of the benchmark field. The table
collects what is on record as of 2027-01-01; denominators differ (per attempt, per
task, per *resolved* issue) and must be read per row — that heterogeneity is the
point of §3.2.

<div class="tablewrap scrollmax freeze-first">
| Benchmark | Published cost figure | Source (dated) | Note |
|---|---|---|---|
| SWE-bench Verified (same agent, model varies) | US$0.059 – US$7.08 per resolved issue | public cost audit, 2026 [5] | model tier dominates the spread |
| SWE-bench, 147k coding-agent runs | US$1.94 – US$12.57 per issue; unresolved runs absorb 58% (OpenHands) / 92% (SWE-agent) of spend | SSRN study, 2026 [6] | the failure tax: most spend buys failures |
| Terminal-Bench 2.1 | US$0.044 – US$0.046 per task (one harness, one attempt) | harness leaderboard cost ledger, 2026-10-25 [7] | cheapest published row; excludes retries |
| Terminal-Bench 2.0 | US$1 – US$100 per full run, model-dependent | Terminal-Bench paper, 2026 [8] | run-level, not per-solved |
| τ-bench (airline) | mean US$0.44 per task (range US$0.01 – 3.61) | efficient-benchmarking paper, 2026 [9] | long-tail tasks dominate cost |
| GAIA, SWE-bench Verified, Terminal-Bench 4.0 | completed-task US$ and joules across 18 model tiers | control-plane study, 2026 [10] | per-tier figures published; not transcribed here `[not-checked]` |
| OSWorld, WebArena, AgentKernelArena | `[not-checked]` | no published per-task cost located (checked 2027-01-01) | gap — the matrix's empty column is the research agenda |

</div>

Reading rule: a benchmark row is only comparable to another row when the
denominator matches (attempt vs task vs resolved issue) and the retry policy is
stated. Rows that mix denominators — as vendor marketing often does — are exactly
the rows §3.2 warns about.

## References

- agentic-ecosystem ch. 42 (substrate pinning), ch. 40 (replay/recovery economics).
- agentomics price source (per-token tiers), benchmark harnesses cited in ch. 42.
- `[not-checked]` where no published attempts-per-solution data exists.
- [5] Public cost-per-resolved-issue audit (SWE-bench Verified, same agent across
  model tiers), 2026. bardak.ai/posts/ai-agent-cost-per-task.md
- [6] *The Price of Persistence: Cost per Resolved Issue, the Failure Tax, and
  Value-Optimal Step Caps in 147,000 Coding-Agent Runs* (OpenHands/SWE-agent on
  SWE-bench), SSRN, 2026. papers.ssrn.com abstract 7827838
- [7] Harness-leaderboard benchmark cost ledger, 2026-10-25 (Terminal-Bench 2.1,
  one harness, one attempt). huggingface.co/spaces/joelniklaus/harness-leaderboard
- [8] *Terminal-Bench: Benchmarking Agents on Hard, Realistic Command-Line Tasks*,
  arXiv:2601.11868, 2026.
- [9] *Efficient Benchmarking of AI Agents*, arXiv:2603.23749, 2026 (τ-bench
  airline, SciCode, USACO per-task cost table).
- [10] *The Intelligence Control Plane: Optimizing Intelligence per Joule and per
  Dollar for Agentic Tasks*, arXiv:2612.42955, 2026.
