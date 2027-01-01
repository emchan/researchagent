# τ-bench / Tau Bench
τ-bench (τ²-bench is the current successor) benchmarks **tool–agent–user interaction**: simulated users, domain policy documents, realistic databases/APIs, agent tool calls, multi-turn conversation, required database writes, and required user communications. Original paper: arXiv 2406.12045 (Yao, Shinn, Razavi, Narasimhan — Sierra) <span class="tag tag-reported">reported</span>. The original repo ([sierra-research/tau-bench](https://github.com/sierra-research/tau-bench)) covers retail + airline and later added a telecom troubleshooting domain; the repo itself says "use τ²-bench as the latest version." τ²-bench ([sierra-research/tau2-bench](https://github.com/sierra-research/tau2-bench)) adds **text half-duplex and voice full-duplex** evaluation and has expanded domains: **banking** and **knowledge-retrieval** (agents must find information in large corpora before acting) per GitHub releases <span class="tag tag-reported">reported</span>.

The signature metric is **pass^k**: the fraction of tasks solved in *all k* consecutive trials — a reliability measure distinct from pass@k (solved in ≥1 of k). Board snapshots (cekura.ai summary, Nov 2026): tau2-bench text pass^1 top = Qwen3.5-397B-A17B 87.9%, Claude Opus 4.5 85.3%, GPT-5.2 84.8% <span class="tag tag-reported">reported</span> via aggregator — verify against the repo leaderboard before quoting; this report's own [references](#references) open-questions register records that aggregator summaries disagree (cekura top 87.9% vs longtermwiki best 69.8%), so any single aggregator number stays provisional until the repo leaderboard is checked. An evaluator-disagreement study (arXiv 2611.14581) compares native scoring, LLM judges, and commit-boundary checks on tau2-bench (commit 363133a, airline+retail) — evidence that verifier choice moves scores; it is row 9 of the [failure ledger](#failure-ledger) and the τ-bench instance of the [verification taxonomy](#verification-scoring) (test-suite pass → verifier-gated scoring: the verifier *is* part of the result).

τ-bench / Table 11 — what τ-bench does and does not establish

<div class="tablewrap scrollmax freeze-first">
| Establishes | Does NOT establish |
|---|---|
| controlled reliability (pass^k) under known policy + simulated users | real-customer satisfaction |
| policy adherence on modeled domains | legal compliance in unmodeled jurisdictions |
| tool-call + database-write correctness on released tasks | production readiness or unmodeled-domain correctness |
| run-to-run variation measurement (with enough trials) | that reward checks alone guarantee policy compliance (necessary, not sufficient) |
</div>
<div class="takeaways"><strong>Takeaways — τ-bench</strong>

- pass^k is the reliability metric that matters for support deployment; pass@k flatters agents.
- Domain coverage grew (retail/airline → +telecom → +banking/knowledge-retrieval); do not treat old task sets as current.
- Synthetic users measure controlled reliability, not real customers — keep the evidence classes separate.
</div>
