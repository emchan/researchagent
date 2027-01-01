# Financial risk analysis
Agents in finance support — not replace — accountable risk professionals. The documented 2026 posture is aggressive internal deployment with restrictive external gatekeeping: JPMorgan reports an ~$18B annual technology budget and 400+ production AI use cases <span class="tag tag-reported">reported</span> (Forbes/Councils), while a second source counts 450+ use cases and ~$1.5B in attributed annual value <span class="tag tag-reported">reported</span> (Neural Factory) — the conflicting counts are presented side by side, never averaged. The same bank *blocks* outside AI agents (Meta's Muse, Instinct) from directly accessing accounts <span class="tag tag-reported">reported</span> (CNBC, 2026-10-13), and its payments team argues agentic payments need "enforceable controls, not prompts" <span class="tag tag-reported">reported</span> (jpmorgan.com/payments).

The strongest documented control pattern is the **digitally signed agent mandate**: in the Hyundai Card + Kinexys agentic-payments proof of concept, an AI agent managed Euro liquidity inside a blockchain-deposit account under a signed mandate defining its authority <span class="tag tag-reported">reported</span> (JPMorgan newsroom). That pattern generalizes: credit, market, operational, and model risk work all reduce to the same control questions — what may the agent do, with which data, under which jurisdiction, and who approves the irreversible step.

Financial risk / Table 3 — correctness checks (beyond plausible prose)

<div class="tablewrap scrollmax freeze-first">
| Check class | What can go wrong | Documented control | Evidence |
|---|---|---|---|
| Numerical accuracy | wrong formula, wrong period, unit errors | recompute from source lineage; reconciliation against ledger | reported SSRN AML/risk review |
| Data lineage & temporal validity | stale market data; point-in-time violations | as-of joins; provenance columns | estimate (standard practice, not vendor-confirmed) |
| Model risk / drift | silent model degradation; backtest overfit | champion/challenger; walk-forward backtests | reported SSRN review |
| Hallucinated sources | cited regulation that does not exist | citation verification against primary texts | unverified (no public audit found) |
| Authority / mandates | agent exceeds mandate; prompt-injected instructions | signed mandates; enforceable policy layer; audit logs | reported JPMorgan Kinexys PoC |
| Regulatory obligations | jurisdiction-specific rules (EU AI Act GPAI from 2026-08-02) | compliance mapping per region | reported EC enforcement page |
</div>
Correctness here is not prose quality: it is numerical accuracy, formula/model selection, data lineage, temporal validity, reconciliation, scenario coverage, false-positive/false-negative tradeoffs in fraud and AML, explainability, reproducibility, and auditability. The failure ledger (below) records what is documented versus inferred.

<div class="takeaways"><strong>Takeaways — financial risk</strong>

- Banks deploy internally at scale (400+/450+ use cases, conflicting counts both reported) while blocking third-party agents at the account boundary — authority enforcement is the control plane.
- The signed agent mandate (Hyundai Card/Kinexys) is the documented pattern for giving agents payment authority without giving them open-ended access.
- Never invent financial results, regulatory approval, or customer outcomes; vendor value claims (~$1.5B) are reported, not audited.
</div>
