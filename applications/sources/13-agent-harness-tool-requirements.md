# Agent + harness + tool requirements
Every result in this report is attributable to a *combination*: model + harness + tools + sandbox + retrieval + web snapshot + version + date. Attributing a score to "the model" alone is a category error the boards themselves demonstrate (SWE-bench spread). The minimum record for any agentic evaluation:

Requirements / Table 13 — attribution record

<div class="tablewrap scrollmax freeze-first">
| Layer | Record | Failure mode if omitted |
|---|---|---|
| Model | name + version + provider + date | board scores become unattributable |
| Harness | name + version (mini-swe-agent, Codex CLI, Claude Code…) | 76.8 vs 98.2 spreads misread as model quality |
| Tools/sandbox | permissions, network policy, isolation tier | security results non-reproducible; sandbox-escape risk unmeasured |
| Retrieval/web | snapshot date, search provider, index freshness | deep-research scores drift silently |
| Benchmark | task version + verifier revision + board | reward hacking and task rotation invalidate comparisons |
| Trials | k trials + CI + pass^k where applicable | single-trial variance masquerades as progress |
</div>

Two rows deserve a canonical pointer rather than a restatement. The **Tools/sandbox** row's quantified home is the [isolation-substrate chapter](#isolation-substrate-choice): it records, per application type, which substrate (runc/gVisor/Firecracker/Kata) was chosen and at what measured cost — the sandbox record is a security result because four of the six escape-vector classes in the [sandbox-escape chapter](#sandbox-escape-discussion) run through trust handoffs *outside* the box, so the record must say what was isolated, from what, and with which egress policy. The **Trials** row's worked examples are τ²-bench's pass^k ([τ-bench](#tau-bench)) and AgentKernelArena's unseen-configuration protocol ([AgentKernelArena](#agentkernelarena)): trial counts and held-out configurations are what convert a demo into a reliability claim.
<div class="takeaways"><strong>Takeaways — requirements</strong>

- Attribute to the combination, never the model alone.
- Sandbox/permission records are security results, not metadata.
- Trial counts and pass^k are the difference between a demo and a reliability claim.
</div>
