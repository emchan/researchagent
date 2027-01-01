# Ch 21 — Workflow diagrams: how agents solve common problems


Most "agents" in production are not novel architectures — they are a handful of recurring workflow shapes with different plumbing. This chapter decomposes six of those shapes: the coding agent, the deep-research swarm, customer service, financial compliance, computer-use, and the data analyst. For each we show the same three artifacts: a comparison card grid (reported fields separated from unverified ones), a stage-time pie chart of *active agent time*, and a flow diagram with per-stage time/bottleneck estimates. Every time figure without a source is an <span class="tag tag-estimate">estimate</span>; human-approval wait time is excluded from the active-time pies and called out in each caption.

The honest meta-finding across all six workflows is that **the harness, the benchmark board, and the metric definition move published numbers more than the model does**. The coding-agent section shows SWE-bench Verified scores for one model ranging from 83.5% to 98.2% depending on board and harness; the customer-service section shows the same deployments reported as 15% to 98.3% "resolution" depending on who measured. When you compare vendors, compare the whole stack — model, harness, board, metric — or don't compare at all.

Read the flow diagrams as templates: if a vendor's diagram does not match one of these shapes, either they have a genuinely new topology (rare) or they have not documented their topology (common). Access date for all sources below: **2026-12-08**.

<a id="ch19-coding"></a>
## Coding agent: bug → patch → test → PR
The coding workflow is the most benchmarked agent workflow in existence, which is exactly why its numbers are the most misleading. SWE-bench Verified results for the same underlying model family span 83.5% to 98.2% across leaderboards. The spread is explained by harness, board, and attempt budget — not by the model alone. The canonical flow is five stages: reproduce the failing state, generate a patch, run the test suite, prepare the PR, and wait on a human reviewer. Test execution is usually the dominant *active* bottleneck; human review wait is usually the dominant *wall-clock* bottleneck but is excluded from the pie below.

<span class="figure-label">Ch 21 / Coding harness comparison infographic</span>
<div class="cards">
  <div class="card" tabindex="0" data-detail="OpenAI Codex / Codex CLI — harness for OpenAI coding models. Reported: SWE-bench Verified board placement varies by harness and attempt budget; treat single-board scores as non-comparable across vendors. Internal context-management and retry budgets: unverified.">
    ### OpenAI Codex / Codex CLI
    <span class="tag tag-reported">reported</span> Harness runs reproduce→patch→test loop against a repo; SWE-bench Verified scores are board-dependent (83.5%–98.2% range across boards for frontier models).

    <span class="tag tag-unverified">unverified</span> Retry/attempt budgets, context-window packing strategy, sandbox isolation tier.

  </div>
  <div class="card" tabindex="0" data-detail="Anthropic Claude Code — Claude Opus 4.7 (max) scores 83.5% on SWE-bench Verified per llmstiger.com leaderboard (accessed 2026-12-08). Other boards report higher; do not mix boards.">
    ### Anthropic Claude Code
    <span class="tag tag-reported">reported</span> Claude Opus 4.7 (max): 83.5% SWE-bench Verified on the llmstiger.com board (accessed 2026-12-08). Board choice explains most of the spread vs other leaderboards.

    <span class="tag tag-unverified">unverified</span> Internal subagent fan-out policy, per-task cost ceilings.

  </div>
  <div class="card" tabindex="0" data-detail="OpenCode — open-source harness. On the Vals AI / Kaggle boards, a mini-swe-agent 2.4.6 harness scores 97.0–98.2% at ~$1.79/task (theaggregate.ai, kaggle.com; accessed 2026-12-08). Open harness = auditable budgets, which is why its board scores are reproducible.">
    ### OpenCode (open harness)
    <span class="tag tag-reported">reported</span> mini-swe-agent 2.4.6 harness: 97.0–98.2% SWE-bench Verified on Vals AI / Kaggle boards at ~$1.79/task (theaggregate.ai, kaggle.com).

    <span class="tag tag-estimate">estimate</span> ~$1.79/task assumes the published board conditions; real-world task mix costs more.

  </div>
  <div class="card" tabindex="0" data-detail="VS Code / Copilot — IDE-integrated pattern. Dominant advantage is human-in-the-loop placement: developer reviews diffs inline, so the human gate is cheap. Standalone SWE-bench scores for the IDE form factor are not directly comparable to CLI harnesses.">
    ### VS Code / Copilot
    <span class="tag tag-reported">reported</span> IDE-integrated delivery; human review happens inline in the editor rather than as a separate PR gate.

    <span class="tag tag-unverified">unverified</span> Equivalent-board SWE-bench scores for the IDE form factor; internals of context selection.

  </div>
</div>
<span class="figure-label">Ch 21 / Coding stage-time chart</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch19-coding-pie"></canvas></div>
All slices are <span class="tag tag-estimate">estimate</span> stage-time shares of *active agent time* per bug-fix task; human PR-review wait is excluded (it is typically the largest wall-clock component but not agent compute). Bottleneck: test execution — parallelize it and the loop tightens.

<span class="figure-label">Ch 21 / Coding flow mermaid</span>
<pre class="mermaid">
flowchart TD
  A["Bug report / issue intake"] --> B["Reproduce failing state est. 5–30 min · bottleneck: env setup"]
  B --> wC["Patch generation est. 1–10 min · bottleneck: context window"]
  wC --> D["Run test suite est. 5–60 min · BOTTLENECK: serial tests"]
  D -->|fail| wC
  D -->|pass| E["Open PR + summary est. 1–5 min"]
{% raw %}  E --> F{{"Human review gate wall-clock: hours–days (excluded from pie)"}}{% endraw %}
  wC -. "repo diff over 10MB on monorepos: bold path" .-> D
  style D fill:#7a3b3b,stroke:#ff7d7d
  style F fill:#3b4a7a,stroke:#5aa9ff
</pre>
<p class="small" style="color:var(--muted)">Per-box times are <span class="tag tag-estimate">estimate</span> (order-of-magnitude, typical CLI harness). Bold/dashed edges mark transfers that can exceed 10 MB (monorepo context, build artifacts) — that transfer, not model latency, often dominates wall-clock on large repos.

<a id="ch19-research"></a>
## Deep research swarm: fan-out, merge, missing-source loop
Deep-research products (Anthropic's deep research, Dust, Nash.ai, and Cognition-style equivalents — named-vs-analogue distinction matters because vendor internals are rarely published) all share one topology: decompose a question, fan out parallel browse/search subagents, merge findings, and loop when sources are missing. The benchmark evidence is unusually clean here: on BrowseComp, OpenAI Deep Research scores ~51.5% vs 9.9% for o1 without browsing, and human trainers gave up on 70.8% of 1,255 attempted questions (openai.com/index/browsecomp, accessed 2026-12-08). DeepResearch Bench (ICLR 2026) evaluates 100 tasks across 22 fields with 5-facet RACE scoring (deepresearch-bench.github.io). QUEST-style synthetic-task training pushes a 35B model to 64.6% BrowseComp / 48.2% DeepResearch Bench (arXiv:2605.24218) — evidence that the workflow shape, not just model scale, is trainable.

<span class="figure-label">Ch 21 / Research swarm comparison infographic</span>
<div class="cards">
  <div class="card" tabindex="0" data-detail="Anthropic deep research — named product. Fan-out/fan-in topology; per-task source counts not published in detail. Internals unverified.">
    ### Anthropic deep research
    <span class="tag tag-reported">reported</span> Named managed research product; parallel subagent search then synthesis.

    <span class="tag tag-unverified">unverified</span> Subagent count, source-citation verification depth, retry policy.

  </div>
  <div class="card" tabindex="0" data-detail="Dust — named workspace/agent platform with research flows. Deployment-specific; internals vary per customer.">
    ### Dust
    <span class="tag tag-reported">reported</span> Named platform exposing research-style agent workflows over company data.

    <span class="tag tag-unverified">unverified</span> Fan-out width, benchmark scores.

  </div>
  <div class="card" tabindex="0" data-detail="Nash.ai — named research-agent vendor; treat capability claims as vendor-reported until independently benchmarked.">
    ### Nash.ai
    <span class="tag tag-reported">reported</span> Named vendor in the research-agent category.

    <span class="tag tag-unverified">unverified</span> Independent benchmark results; internal topology.

  </div>
  <div class="card" tabindex="0" data-detail="Cognition-style equivalents (analogue pattern) — agentic IDE/workspace vendors shipping deep-research features. Pattern analogue, not a benchmarked equivalence claim.">
    ### Cognition (analogue pattern)
    <span class="tag tag-reported">reported</span> Pattern analogue: agentic workspace vendor extending into research workflows.

    <span class="tag tag-unverified">unverified</span> Any equivalence to the BrowseComp-scored systems above.

  </div>
</div>
<span class="figure-label">Ch 21 / Research swarm stage-time chart</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch19-research-pie"></canvas></div>
<span class="tag tag-estimate">estimate</span> shares of active agent time. The fan-out slice (search+read) runs as a *parallel stage* across subagents: it dominates aggregate compute but compresses in wall-clock time. The missing-source retry loop is the tail-latency driver — one stubborn sub-question can multiply total time. Human review of the final report is excluded.

<span class="figure-label">Ch 21 / Research swarm flow mermaid</span>
<pre class="mermaid">
flowchart TD
  Q["Research question"] --> S["Subquery decomposition est. 1–5% of time"]
  S --> P1["Subagent 1: search+read"]
  S --> P2["Subagent 2: search+read"]
  S --> P3["Subagent N: search+read est. 50–60% of aggregate time (parallel)"]
  P1 --> M["Merge / dedupe findings"]
  P2 --> M
  P3 --> M
  M --> G{"Sources sufficient?"}
  G -->|no: missing-source loop| S
  G -->|yes| wR["Citation check + report synthesis est. 15–25% of time"]
{% raw %}  wR --> wH{{"Human review gate (excluded from pie)"}}{% endraw %}
  P1 -. "source payloads over 10MB (PDFs, archives): bold path" .-> M
  style M fill:#3b4a7a,stroke:#5aa9ff
</pre>
<p class="small" style="color:var(--muted)">Bottleneck: the missing-source loop — it re-enters fan-out and is the main source of tail latency. Bold/dashed edges mark payload transfers that can exceed 10 MB.

<a id="ch19-service"></a>
## Customer service: metric instability is the story
Customer-service AI is where published numbers diverge most, because "resolution" is not a standardized metric. Across 195 deployments the median AI resolution rate is 70%, with a published range of 15–98.3% (lorikeetcx.ai, accessed 2026-12-08). Metric naming alone moves the rate up to 17 points: containment median 58.2% vs one-touch resolution 75% vs "resolution" 72.5% (myaskai.com). And 74% of organizations have rolled back or shut down at least one agent (mavenagi.com). The one named, vendor-reported case worth citing: Sierra's Airtable deployment at 80% resolution (sierra.ai/customers/airtable — <span class="tag tag-reported">reported</span>, vendor case study). For controlled reliability measurement, τ²-bench-style domains (retail, airline, telecom, banking, knowledge retrieval) are useful — but synthetic users are not real customers, so treat absolute rates as directional.

<span class="figure-label">Ch 21 / Customer service comparison infographic</span>
<div class="cards">
  <div class="card" tabindex="0" data-detail="Sierra / Airtable — vendor case study: 80% resolution (sierra.ai/customers/airtable, accessed 2026-12-08). Vendor-reported; metric definition (what counts as resolved) not independently audited.">
    ### Sierra → Airtable
    <span class="tag tag-reported">reported</span> 80% resolution rate, vendor case study.

    <span class="tag tag-unverified">unverified</span> Resolution metric definition, escalation cost, rollback history.

  </div>
  <div class="card" tabindex="0" data-detail="Cross-deployment median: 70% AI resolution across 195 deployments; published range 15–98.3% (lorikeetcx.ai, accessed 2026-12-08). The range, not the median, is the actionable finding.">
    ### Aggregate deployments (n=195)
    <span class="tag tag-reported">reported</span> Median 70% resolution; range 15–98.3%.

    <span class="tag tag-estimate">estimate</span> Aggregator methodology (how "resolution" was normalized) is not auditable from outside.

  </div>
  <div class="card" tabindex="0" data-detail="Metric naming effect: containment median 58.2% vs one-touch 75% vs resolution 72.5% (myaskai.com, accessed 2026-12-08). Up to 17 points of spread purely from labeling.">
    ### Metric-naming effect
    <span class="tag tag-reported">reported</span> containment 58.2% · one-touch 75% · "resolution" 72.5% — same deployments, different labels.

    <span class="tag tag-unverified">unverified</span> Whether vendors publish all three metrics or only the flattering one.

  </div>
  <div class="card" tabindex="0" data-detail="Rollback reality: 74% of orgs rolled back or shut down ≥1 agent (mavenagi.com, accessed 2026-12-08). τ²-bench domains give controlled reliability measures but use synthetic users.">
    ### Rollback & reliability benchmarking
    <span class="tag tag-reported">reported</span> 74% of orgs rolled back or shut down ≥1 agent.

    <span class="tag tag-unverified">unverified</span> Synthetic-user benchmarks (τ²-bench domains) as proxies for real customer behavior.

  </div>
</div>
<span class="figure-label">Ch 21 / Customer service stage-time chart</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch19-service-pie"></canvas></div>
<span class="tag tag-estimate">estimate</span> shares of active agent time per resolved conversation. Human escalation wait (queue time before a human takes over) is excluded; for escalated tickets it typically dominates wall-clock. Bottleneck: verification/confirmation steps — skipping them is how 15%-resolution deployments happen.

<span class="figure-label">Ch 21 / Customer service flow mermaid</span>
<pre class="mermaid">
flowchart TD
  I["Customer message"] --> wR["Residency / policy check est. <1–5% of time · bottleneck: policy latency"]
  wR --> N["Intent + entity understanding est. 10%"]
  N --> K["Knowledge / account retrieval est. 15–20%"]
  K --> A["Answer / action generation est. 25–30% · bottleneck: tool latency"]
  A --> wV{"Confidence + policy gate"}
  wV -->|pass| wC["Resolve + confirmation est. 15%"]
  wV -->|fail / low confidence| E["Escalation path to human wall-clock queue: minutes–hours (excluded)"]
  wC --> Q["Post-resolution QA sampling est. 10–15%"]
  style wR fill:#3b4a7a,stroke:#5aa9ff
  style E fill:#3b4a7a,stroke:#5aa9ff
</pre>
<p class="small" style="color:var(--muted)">Residency/policy checks run *before* understanding in compliant deployments (data may not leave a region before classification). All box times <span class="tag tag-estimate">estimate</span>.

<a id="ch19-compliance"></a>
## Financial compliance: enforceable controls, not prompts
JPMorgan is the reference analogue for governed agentic compliance, and even here the public numbers conflict: ~$18B annual tech budget with 400+ production AI use cases (councils.forbes.com) vs 450+ use cases and ~$1.5B annual value (neuralfactory.ai). Both are presented below; neither is averaged with the other. Two structural facts matter more than the counts: JPMorgan blocks outside agents (e.g., Meta Muse, Instinct) from direct account access (cnbc.com, 2026-10-13), and its stated posture is "enforceable controls, not prompts" (jpmorgan.com/payments/newsroom/ai-agent-controls-payments). The Hyundai Card + Kinexys agentic-payments PoC uses a digitally signed AI-agent mandate as the authorization artifact (jpmorgan.com/payments/newsroom/hyundai-card-kinexys-agentic-payments) — the closest thing to a production pattern for machine-readable delegation. Stripe-side flows are labeled reported/analogue throughout; no Stripe-internal agent architecture is claimed.

<span class="figure-label">Ch 21 / Compliance review comparison infographic</span>
<div class="cards">
  <div class="card" tabindex="0" data-detail="JPMorgan scale, source A: ~$18B annual tech budget, 400+ production AI use cases (councils.forbes.com, accessed 2026-12-08). Conflicting with source B — both retained, never averaged.">
    ### JPMorgan (source A)
    <span class="tag tag-reported">reported</span> ~$18B annual tech budget; 400+ production AI use cases (councils.forbes.com).

    <span class="tag tag-unverified">unverified</span> Per-use-case economics; agent-specific share of the 400+.

  </div>
  <div class="card" tabindex="0" data-detail="JPMorgan scale, source B: 450+ use cases and ~$1.5B annual value (neuralfactory.ai, accessed 2026-12-08). Conflicting counts vs source A; presented side-by-side per method.">
    ### JPMorgan (source B)
    <span class="tag tag-reported">reported</span> 450+ use cases; ~$1.5B annual value (neuralfactory.ai).

    <span class="tag tag-unverified">unverified</span> Value-attribution methodology.

  </div>
  <div class="card" tabindex="0" data-detail="Access control fact: JPMorgan blocks outside agents (Meta Muse, Instinct) from direct account access (cnbc.com, 2026-10-13). Stated posture: 'enforceable controls, not prompts' (jpmorgan.com/payments/newsroom/ai-agent-controls-payments).">
    ### Control model
    <span class="tag tag-reported">reported</span> Outside agents blocked from direct account access; controls enforced outside the model.

    <span class="tag tag-estimate">estimate</span> Latency overhead of external control enforcement (not published).

  </div>
  <div class="card" tabindex="0" data-detail="Hyundai Card + Kinexys agentic-payments PoC: digitally signed AI-agent mandate as delegation artifact (jpmorgan.com/payments/newsroom/hyundai-card-kinexys-agentic-payments). Stripe flows: analogue/report only — no internal architecture claimed.">
    ### Agentic payments (Hyundai Card + Kinexys)
    <span class="tag tag-reported">reported</span> Digitally signed agent mandate PoC; machine-readable delegation.

    <span class="tag tag-unverified">unverified</span> Stripe internal agent architecture (labelled analogue only).

  </div>
</div>
<span class="figure-label">Ch 21 / Compliance stage-time chart</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch19-compliance-pie"></canvas></div>
<span class="tag tag-estimate">estimate</span> shares of active agent time per alert case. The human gate (approval/attestation) is excluded from active slices and is usually the wall-clock dominator in regulated flows. Bottleneck: evidence gathering — it is where agentic speed actually helps, and where adversarial review catches hallucinated justification.

<span class="figure-label">Ch 21 / Compliance flow mermaid</span>
<pre class="mermaid">
flowchart TD
  AL["Alert / transaction anomaly"] --> T["Alert triage est. 15–20% of time · bottleneck: queueing"]
  T --> EV["Evidence gathering est. 25–30% · BOTTLENECK: source-system latency"]
  EV --> AR["Adversarial review (second model / red-team pass) est. 20–25%"]
  AR --> DOC["Case report + control mapping est. 10–15%"]
{% raw %}  DOC --> HG{{"HUMAN GATE: approval / attestation wall-clock: hours–days (excluded from pie)"}}{% endraw %}
  HG -->|approve| LOG["Audit log + mandate update"]
  HG -->|reject| EV
  style EV fill:#7a3b3b,stroke:#ff7d7d
  style HG fill:#3b4a7a,stroke:#5aa9ff
</pre>
<p class="small" style="color:var(--muted)">Pattern matches JPMorgan's stated "enforceable controls, not prompts" posture: the human gate and the control plane sit outside the model. All times <span class="tag tag-estimate">estimate</span>.

<a id="ch19-computeruse"></a>
## Computer-use: capture → model → execute → continue
Computer-use agents drive real UIs (browsers, desktops) through a capture-model-execute loop. The most documented vendor pattern here is Browserbase: its Stagehand SDK exposes AI primitives (`act`, `extract`, `observe`) that self-heal when pages change, and Stagehand v4 moved target management/state/CDP dispatch into a browser extension running next to the page; LangChain's Deep Agents now ships a browser built on Stagehand tools (docs.browserbase.com, browserbase.com/blog — all accessed 2026-12-08). Asana-style workflow integrations exist as a pattern analogue, but their agent internals are not published, so every internal below is tagged unverified unless a vendor documents it. Because the loop is per-step, stage-time shares here are <span class="tag tag-estimate">estimate</span> with no sourced absolutes — treat the pie as a shape, not a measurement.

<span class="figure-label">Ch 21 / Computer-use comparison infographic</span>
<div class="cards">
  <div class="card" tabindex="0" data-detail="Browserbase / Stagehand — documented pattern: act/extract/observe primitives, self-healing on page change; v4 runs CDP dispatch in a browser extension; LangChain Deep Agents uses Stagehand browser tools. (docs.browserbase.com; accessed 2026-12-08)">
    ### Browserbase / Stagehand
    <span class="tag tag-reported">reported</span> Documented SDK primitives and self-healing design; cloud browser sessions.

    <span class="tag tag-unverified">unverified</span> Per-step latency shares, failure/retry rates in production.

  </div>
  <div class="card" tabindex="0" data-detail="Asana-style workflow integration — pattern analogue: task-management vendors embedding agent actions. No public internals; treat any stage-time claim as unverified.">
    ### Asana-style integration (analogue)
    <span class="tag tag-reported">reported</span> Pattern exists: workflow vendors embedding agent steps.

    <span class="tag tag-unverified">unverified</span> All internals; loop timing; error recovery.

  </div>
  <div class="card" tabindex="0" data-detail="Managed deep-agent browsers (e.g., LangChain Deep Agents browser_snapshot / browser_run tools built on Stagehand) — named pattern, accessed 2026-12-08.">
    ### Managed agent browsers
    <span class="tag tag-reported">reported</span> Named tools exist (browser_snapshot, browser_run) on the Stagehand substrate.

    <span class="tag tag-estimate">estimate</span> Cost/latency per session is workload-dependent; no public unit economics.

  </div>
  <div class="card" tabindex="0" data-detail="Generic computer-use loop — capture (screenshot/DOM) → model (decide next action) → execute (click/type) → continue. Every stage-time figure in this block is estimate; most vendor internals are unverified by design.">
    ### Generic loop (all six workflows' common shape)
    <span class="tag tag-estimate">estimate</span> Model-decision step dominates active time in most documented loops.

    <span class="tag tag-unverified">unverified</span> Vendor-specific optimizations (caching, DOM diffing).

  </div>
</div>
<span class="figure-label">Ch 21 / Computer-use stage-time chart</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch19-computeruse-pie"></canvas></div>
<span class="tag tag-estimate">estimate</span> shape only — no sourced absolutes exist for this workflow. Human oversight/approval pauses excluded. Bottleneck: model decision latency per step; page-load waits are environmental, not agent time.

<span class="figure-label">Ch 21 / Computer-use flow mermaid</span>
<pre class="mermaid">
flowchart TD
  CAP["Capture: screenshot / DOM / a11y tree est. 15–20% of active time"] --> MOD["Model: decide next action est. 40–50% · BOTTLENECK: inference latency"]
  MOD --> EXE["Execute: click / type / navigate est. 10–15% · bottleneck: page load (environmental)"]
  EXE --> CHK{"State changed as expected?"}
  CHK -->|yes| CAP
  CHK -->|no: retry / self-heal| MOD
  MOD -. "screenshots over 10MB on dense pages: bold path" .-> CAP
  style MOD fill:#7a3b3b,stroke:#ff7d7d
</pre>
<p class="small" style="color:var(--muted)">The loop is per-step, so "stage time" means share of aggregate active time across many steps. Bold/dashed edge marks screenshot/DOM payload transfers that can exceed 10 MB.

<a id="ch19-analyst"></a>
## Data analyst: query → code/sandbox → validate → report
The data-analyst workflow is the least benchmarked and most vendor-case-study-driven of the six, so this block separates the two hard categories. Reported vendor cases: Novo Nordisk (Dataiku) reports ~50% overall analytical-efficiency gain, with 50–70% reductions for exploratory analysis and routine reviews (dataiku.com/blog/novo-nordisk — vendor case study, accessed 2026-12-08); PwC's Bedrock AgentCore deployment claims 8+ hour engineering-queue requests now complete in minutes (pwc.com — vendor case study); a conversational-analytics case reports SQL queries dropping 763→270 for the same question set, a 65% token reduction (quantumspring.ai case study — vendor). Everything else — stage-time shares, typical validation pass rates — is <span class="tag tag-estimate">estimate</span>.

<span class="figure-label">Ch 21 / Data analyst comparison infographic</span>
<div class="cards">
  <div class="card" tabindex="0" data-detail="Novo Nordisk / Dataiku — vendor case study: ~50% overall analytical efficiency gain; 50–70% reduction for exploratory analysis and routine reviews (dataiku.com/blog/novo-nordisk, accessed 2026-12-08).">
    ### Novo Nordisk (Dataiku)
    <span class="tag tag-reported">reported</span> ~50% efficiency gain; up to 50–70% on exploratory/routine work (vendor case).

    <span class="tag tag-unverified">unverified</span> Baseline definition; whether gains persist after novelty.

  </div>
  <div class="card" tabindex="0" data-detail="PwC / Amazon Bedrock AgentCore — vendor case study: 8+ hour engineering-queue data requests now in minutes; &gt;99% time-to-insight reduction claimed (pwc.com, accessed 2026-12-08).">
    ### PwC (Bedrock AgentCore)
    <span class="tag tag-reported">reported</span> 8+ hours → minutes for routine data access (vendor case).

    <span class="tag tag-unverified">unverified</span> Queue-time attribution; error rates on complex queries.

  </div>
  <div class="card" tabindex="0" data-detail="Conversational analytics case: 763 → 270 generated SQL queries for the same question set; 65% token reduction (quantumspring.ai case study, accessed 2026-12-08). Vendor-published.">
    ### Query-efficiency case
    <span class="tag tag-reported">reported</span> 65% token reduction via query consolidation (vendor case).

    <span class="tag tag-unverified">unverified</span> Generalizability across schemas.

  </div>
  <div class="card" tabindex="0" data-detail="Typical loop (estimated): query interpretation → code generation in sandbox → validation (row counts, null checks, reconciliation) → chart/report. Validation is the stage most often skipped in demos and most load-bearing in production.">
    ### Canonical loop
    <span class="tag tag-estimate">estimate</span> Code-generation + sandbox execution dominates active time; validation is the quality gate.

    <span class="tag tag-unverified">unverified</span> Vendor-specific validation depth.

  </div>
</div>
<span class="figure-label">Ch 21 / Data analyst stage-time chart</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch19-analyst-pie"></canvas></div>
<span class="tag tag-estimate">estimate</span> shares of active agent time per analysis request. Human sign-off on the final report is excluded. Bottleneck: sandbox code execution — it is the only stage that scales with data volume rather than with tokens.

<span class="figure-label">Ch 21 / Data analyst flow mermaid</span>
<pre class="mermaid">
flowchart TD
  Q["Natural-language question"] --> I["Query / intent interpretation est. 10–15%"]
  I --> aC["Code generation + sandbox execution est. 35–45% · BOTTLENECK: data volume"]
  aC --> aV["Validate: row counts, nulls, reconciliation est. 15–20%"]
  aV -->|fail| aC
  aV -->|pass| aR["Chart + narrative report est. 20–25%"]
{% raw %}  aR --> aH{{"Human sign-off (excluded from pie)"}}{% endraw %}
  aC -. "result sets over 10MB: bold path — push down, don't transfer" .-> aV
  style aC fill:#7a3b3b,stroke:#ff7d7d
</pre>
<p class="small" style="color:var(--muted)">Bold/dashed edge marks result-set transfers that can exceed 10 MB; the standard mitigation is pushdown computation (filter/aggregate in-warehouse) rather than shipping rows to the agent.

<a id="ch19-cross"></a>
## Cross-workflow comparison
<span class="figure-label">Ch 21 / Cross-workflow comparison table</span>
| Workflow | Pattern | Dominant bottleneck (active time) | Human gate | Evidence grade |
|---|---|---|---|---|
| Coding agent | reproduce → patch → test → PR loop | Test execution (parallelizable) | PR review (excluded from pies) | reported scores exist but are board-dependent (83.5–98.2% spread) |
| Deep research swarm | fan-out → merge → missing-source loop | Parallel search/read stage; tail latency from retry loop | Final report review | reported benchmarks (BrowseComp, DeepResearch Bench); vendor internals unverified |
| Customer service | policy check → resolve → escalate path | Verification/confirmation; escalation queues (wall-clock) | Escalation + rollback decisions | reported aggregates unstable: 15–98.3% range; metric naming ±17 pts |
| Financial compliance | alert triage → evidence → adversarial review → human gate | Evidence gathering (source-system latency) | Approval/attestation (mandatory) | Mixed: reported JPMorgan posture; use-case counts conflict (400+ vs 450+) |
| Computer-use | capture → model → execute → continue loop | Model decision per step | Oversight pauses (variable) | Mostly unverified; Browserbase/Stagehand documented at SDK level |
| Data analyst | query → code/sandbox → validate → report | Sandbox execution (scales with data volume) | Report sign-off | reported vendor cases only; no independent benchmark |

<div style="border:2px solid var(--accent);border-radius:10px;padding:10px 14px;margin:1.2em 0" data-detail="Three takeaways from Ch 21">
<span class="figure-label">Ch 21 / Key takeaways</span>

  - **The harness and the metric are part of the product.** Same model, different board: 83.5% vs 98.2% (coding). Same deployments, different metric name: ±17 points (service). Any comparison that fixes only the model name is not a comparison.
  - **All six workflows are variations of fan-out → merge → verify → human gate.** When a vendor claims a novel topology, ask which of the four stages it changes — the answer is usually "none; we just run it." The missing-source loop and the validation stage are where quality is actually won or lost.
  - **Active time and wall-clock time are different budgets.** Every pie above excludes human-approval waits, which are frequently the largest component in compliance and customer-service flows. Buyers should negotiate on both; vendors quote whichever is smaller.

</div>

Sources for this chapter (all accessed 2026-12-08): llmstiger.com (SWE-bench board, Claude Opus 4.7 83.5%); theaggregate.ai & kaggle.com (Vals/Kaggle boards, mini-swe-agent 2.4.6, ~$1.79/task); openai.com/index/browsecomp (BrowseComp: ~51.5% vs 9.9%, human trainers gave up on 70.8% of 1,255 questions); deepresearch-bench.github.io (ICLR 2026, 100 tasks, 22 fields, RACE); arXiv:2605.24218 (QUEST-35B: 64.6% BrowseComp, 48.2% DRBench); lorikeetcx.ai (median 70%, range 15–98.3%, n=195); myaskai.com (metric naming: 58.2/75/72.5%); mavenagi.com (74% rollback); sierra.ai/customers/airtable (80%, vendor case); councils.forbes.com (~$18B, 400+ use cases); neuralfactory.ai (450+, ~$1.5B value); cnbc.com 2026-10-13 (outside agents blocked); jpmorgan.com/payments/newsroom (agent controls; Hyundai Card + Kinexys mandate PoC); docs.browserbase.com & browserbase.com/blog (Stagehand); dataiku.com/blog/novo-nordisk (vendor case); pwc.com (Bedrock AgentCore case); quantumspring.ai (query-count case). AI generated — may contain mistakes.

<div class="takeaways"><strong>Takeaways — Ch 21</strong>

- Production agents recur as a small set of workflow shapes covering coding, deep research, customer service, financial compliance, computer use, and data analysis.
- Across those shapes the common pattern is fan-out, merge, verification, and a human gate, with validation and missing-source loops doing much of the real work.
- The harness, benchmark board, and metric definition can move published results more than the model does, so comparisons must fix all of them.
- Financial compliance shows the general lesson in its sharpest form: enforceable controls, not prompts, are what regulated workflows depend on.
</div>
