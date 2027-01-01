# Cross-project implications
Boundaries, per the root README: this project owns concrete application + benchmark detail. Sibling canonical homes: [disruptive](../disruptive/index.html) (horizon scanning; timeframe/impact/disruption/confidence for the trends named here), [llm](../llm/index.html) (model architectures behind the scores), [aihw](../aihw/index.html) (hardware mechanisms and targets — MI300X/CDNA, Rubin, Ironwood, Trainium), [hwaccel](../hwaccel/index.html) (kernel/backend repository findings; AgentKernelArena task evidence), [tensorverify](../tensorverify/index.html) (formal verification of tensor kernels; the proof layer this report's benchmark scores never substitute for), [agentic-ecosystem](../agentic-ecosystem/index.html) (infrastructure, economics, vendor strategy, deployment). What transfers between projects: verification-layer taxonomy (here ↔ tensorverify), board-variance discipline (here ↔ disruptive), and the human-gate pattern (here ↔ agentic-ecosystem Ch 17/19). What does not: formal proofs are not benchmark scores; benchmark scores are not production outcomes.

## Ownership map
The mirror of aihw's [cross-project table](../aihw/index.html#cross-project), written from this section's side of the boundary:

Cross-project / Table 19a — what each sibling owns, and the exchange

<div class="tablewrap scrollmax freeze-first">
| Sibling | What it owns | What applications supplies / consumes |
|---|---|---|
| [disruptive](../disruptive/index.html) | Horizon scanning: timeframe + likely impact + disruption + confidence for upcoming trends | supplies board-variance discipline and deployment facts (74% rollback; ~5% production rate) as evidence for trend confidence; consumes the horizon scan for adoption-trend claims |
| [llm](../llm/index.html) | Model architectures and trends behind the scores | supplies the attribution discipline (model+harness+board+date) that keeps board scores attributable; consumes architecture facts when explaining score movement |
| [aihw](../aihw/index.html) | Hardware mechanisms and targets (MI300X/CDNA, Rubin, Ironwood, Trainium) | supplies domain fit + benchmark hardware requirements (e.g., AgentKernelArena's MI300X/ROCm targets); consumes mechanism explanations for domain sections |
| [hwaccel](../hwaccel/index.html) | Kernel families per backend in real repositories; driver/device-node APIs | supplies AgentKernelArena task evidence and the hardware-design benchmark cluster (VerilogEval/RTLLM/CVDP/ChipBench); consumes kernel-shape knowledge for the hardware-design domain |
| [tensorverify](../tensorverify/index.html) | Formal verification of tensor kernels (ISA-level reasoning) | supplies the verification-layer taxonomy (test-suite pass ≠ differential testing ≠ verifier-gated ≠ formal proof ≠ human review); consumes this report's benchmark scores as the empirical complement proofs never replace |
| [agentic-ecosystem](../agentic-ecosystem/index.html) | Infrastructure, economics, vendor strategy, deployment (rack designs, TCO, vendor SWOT) | supplies the human-gate pattern (Ch 17/19) and support-metric aggregates; consumes deployment pain points (memory prices, grid queues) as domain context |
| [evolution](../evolution/index.html) | Cross-layer coevolution timeline (compute/memory/interconnect ↔ applications) | supplies the application-layer constraints (latency budgets, memory residency, batch shapes) that Ch 5 tracks as evolutionary pressure |
</div>

## Three evidence classes that never merge
The discipline this report applies everywhere: **benchmark passage**, **formal proof**, and **production outcome** are different evidence classes, and each is routinely misread as the others:

- AgentKernelArena's 6.89× mean speedup is MI300X/ROCm-specific and coexists with unseen-shape correctness drops — it is a benchmark passage on one hardware target, not a cross-vendor transfer claim and not proof for all inputs ([AgentKernelArena](#agentkernelarena), [verification](#verification-scoring)).
- The SWE-bench Verified spread (76.8%–98.2%) is a board/harness/attribution story; reading it as a model-quality ranking is the category error the [requirements chapter](#agent-harness-tool-requirements) exists to prevent.
- JPMorgan's 400+/450+ production-AI use-case counts are reported claims about named deployments, not audited production outcomes; both counts are preserved side by side, never averaged ([financial risk](#financial-risk)).
- Formal proofs (tensorverify's domain) establish theorem-level correctness under an assumed specification; a benchmark score never does, and a proof never establishes production behavior.

## Conflict preservation, not conflict resolution
Where sources disagree, this report preserves both readings and points at the canonical home that decides: JPMorgan use-case counts (400+ vs 450+) stay side by side in [financial risk](#financial-risk); τ²-bench aggregator leaderboard snapshots (87.9% top vs 69.8% best) stay open in [references](#references); HBM market-share vintages (Q2 2026 vs Q2 2025) stay flagged in [aihw's gaps register](../aihw/index.html#gaps). The policy is the site's: canonical homes decide conflicts; cross-references link instead of duplicating.

<div class="takeaways"><strong>Takeaways — cross-project</strong>

- Link to the canonical home instead of duplicating sibling scope.
- Benchmark passage, formal proof, and production outcome are three evidence classes that never merge.
- This report's open questions feed the disruptive horizon scan and the applications README's procedure.
- Conflicts between sources are preserved with both readings visible, then adjudicated by the canonical home — never averaged away.
</div>