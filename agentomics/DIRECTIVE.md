# Directive 2026-12-19: Agentomics — The Economics of the Agentic Economy

User request (verbatim, across renames tokenomics → Intellinomics → intellinomics →
ainomics → Agentomics): "Add a task called tokenomics that looks at token cost across
providers for various use cases such as rag, coding, long/short input and output. Also the
cost of spot instances for agentics and the cost of recompute. Some of this may overlap with
agentic ecosystem, move content where appropriate. Also consider what would have to change to
affect the tokenomics, e.g. larger accelerator memory to use fewer accelerator units, higher
cpu density to run more sandboxes. Update the readme to reflect this task and start the
research job." Final name and tagline: **Agentomics: The Economics of the Agentic Economy**;
scope is the amalgamation of "the economics of intelligence": tokenomics + Agentomics +
the cost of solving problems.

## Research scope

1. **Tokenomics:** cross-provider token cost by use case — RAG (long context in, short
   out), coding agents (long context in/out, tool-loop retries), chat (short/short), batch
   vs interactive, cache-hit vs cache-miss, committed-use/batch discounts. Providers:
   hosted APIs (OpenAI, Anthropic, Google, open-weight hosts) + self-hosted on rental
   silicon (baseline: `../token_ledger.json`).
2. **Agentomics:** per-agent and per-sandbox cost (CPU density → sandboxes per dollar),
   agent-loop retry overhead, spot/preemptible fleets for snapshot-resumable agents
   (interruption risk as cost, checkpoint/resume cost), per-agent-task cost across
   providers and deployment modes.
3. **Cost of solving problems:** cost per solved problem / benchmark task — matrix of
   agentics/frameworks (SWE-agent, OpenHands, Claude-Code-class agents, AutoGPT-class
   loops, custom stacks) × LLM models on SWE-bench, τ-bench, Terminal-Bench and others
   (OSWorld, GAIA, WebArena, AgentKernelArena), incl. retries/failures/escalation;
   recompute vs cache vs store (KV cache, activations, checkpoints, RL rollouts, agent
   retries) with break-even points.
4. **Levers / TCO:** what would have to change to move the price and affect TCO — larger
   accelerator memory (fewer accelerator units per workload), higher CPU density (more
   sandboxes per dollar), batch utilization, quantization, speculative decoding, interconnect,
   spot/preemptible, cache/recompute policy, model routing, context management, KV tiering,
   idle/utilization, power/PUE. Each as: what changes, by how much, what breaks; TCO impact.
5. **Move overlapping content:** token-price/spot-price/recompute economics currently in
   `agentic-ecosystem` (Ch 16/17 spot-capacity tables, Appendix E TCO calculator) get a
   single canonical home here; agentic-ecosystem keeps fleet/rack TCO and links out. No
   duplicated price tables — cross-link instead.
6. **Deliverable:** `agentomics/index.html`, self-contained interactive (provider ×
   use-case cost matrix, Agentomics sandbox/spot cost curves, cost-per-solved-task model,
   recompute-vs-cache model, lever-sensitivity controls), root-consistent theme + reader
   controls, back-link to root index at correct depth. Register in root `README.md`
   projects table + backlog table and `build_index.py` (host-side setup done; verify).
7. Follow `../REPORTING.md`: `researchagent-check-html` gate 0 FAIL, adversarial
   doubleagent pass, table cells not wrapping >2 lines, theme/layout switchers present and
   persisted, back-links at correct depth, no push to any remote.

## Acceptance

- Price cells dated + labeled claimed/measured/inferred; as-of date in report header.
- Canonical-home boundary with agentic-ecosystem stated in both READMEs; no duplicated
  price tables.
- Gate 0 FAIL; doubleagent pass recorded in `agentomics/PROGRESS.md`; root `PROGRESS.md`
  ends with `- Status: COMPLETE` or `- Status: BLOCKED`.- 2026-12-19 (acceptance addendum): generated `agentomics/index.html` must link to
  `agentomics/infographics.html` (accelerator speed-vs-capacity, CPU density-vs-speed) from
  its header/backlink area and cross-reference it from the lever/TCO sections.
