## Agentic ecosystem deep dive

> **Stack level — agent:** researchagent uses agents to research how agents work, from agent to LLM to SW to HW to silicon, making cross-layer insights along the way. This subproject studies the **agent** layer: agent loops, racks, and ecosystems — the layer where agents orchestrate other agents Level map: [Academy Ch. 0 — Anatomy of an agent viewed from each level](../academy/README.md).

> **Academy foundation:** New to the basics? Start with the [`academy`](../academy/README.md) subproject — Ch. 5 (LLMs) and Ch. 6 (kernels/systems) provide the vocabulary for agents and serving.

**Purpose**: Generate a single, self-contained, interactive HTML research article that faithfully reproduces the themes, evidence posture, and artifact coverage of the agentic-rack research article, while preserving its **Part I–VI organization**.

## Global requirements
- **Shared scaffolding**: Follow [REPORTING.md](../REPORTING.md). Its output/document, figure, source/accuracy, review, and workflow requirements apply; this project adds the requirements below. Preserve project-specific requirements and stricter local checks.
- **Output**: One self-contained interactive HTML file named `agentic-rack-{HOSTNAME}-{MODELNAME}-{YYYY-MM-DD}.html`. Replace spaces/special chars outside letters, digits, dot, underscore, hyphen with hyphens. 
- **Audience/tone**: Buyers, builders, and financiers of agentic-AI capacity. Treat every vendor claim neutrally as a claim to be tested, not a conclusion. No supplier is the default answer.
- **Evidence labels**: Preserve and use `reported`, `estimate`, `unverified` tags everywhere claims are made. Use the current date as the snapshot/generation date where date-sensitive.
- **Artifact naming**: Label every table, chart, figure, code block, mermaid diagram, and infographic by the **section it is in** (e.g., `Ch 4 / Segment mix chart`, `Ch 15 / Design E comparison table`), not by global sequential IDs. Captions/labels must be visible.
- **Charts/diagrams**: Charts use Chart.js or equivalent inline; mermaid/flow diagrams are readable and labeled. Include bottleneck/payload/latency annotations where the source theme requires them, tagged as estimate when not measured.
- **TTS mode**: The whole document must be readable as TTS. Add a TTS control bar (play/pause/stop, rate, voice if available, previous/next block). Save last-read position in `localStorage` and restore on load. Highlight the current line/block being read; auto-scroll it into view; provide a “Resume reading” control.
- **Accessibility/style**: Responsive, keyboard accessible, clear captions, no hidden essential content. Keep dark/light readable styling simple.
- **Goal**: Complete the book according to the directions in this document. Do not ask for user input and assume the most reasonable defaults.
- **Research subagents**: Perform all research (web searches, fact verification, source gathering, cross-checking claims) in dedicated research subagents so the orchestrator/main context stays unpolluted and only receives distilled findings. Scope each research subagent to one Part or a small set of chapters, and **run at most 3 subagents at a time** to manage heavy load; queue the rest and start the next as soon as a slot frees up. Every research subagent writes its partial results to `analysis-{MODELNAME}.html` (replace `{MODELNAME}` with the sanitized model identifier used for that subagent), appending per-chapter sections incrementally as it works. Each partial-results file must contain, per chapter/part: findings with `reported`/`estimate`/`unverified` evidence tags, source URLs with access dates, open questions, and a short summary block the writer subagent can consume without reading the raw research transcript. Writer subagents read from these `analysis-*.html` files instead of the main context, keeping all heavy research content out of the orchestrator.
- **Writer subagent**: Use multiple subagents to write one chapter each in parallel, **at most 3 at a time**, with no more than 64k tokens per agent to avoid context overruns. Write out a minimal skeleton with structure first and have subagents fill in the details iteratively. Make sure each chapter has at least 3 paragraphs, each table has at least 2 columns and 3 rows, each chart or infographic covers all details mentioned. Write the file out periodically as a checkpoint after each chapter is complete. If the LLM API times out, increase the timeout up to 10 minutes, after that, reduce the context size to avoid timeouts.
- **Reviewer subagent**: Create a reviewer subagent that quality checks the document and flags issues such as too few paragraphs per section, empty charts, tables figures that do not render properly (use playwright to verify), incorrect citations, misnumbered figures/charts/infographics, overlapping visual elements in charts/figures, missing elements mentioned in the directions. Keep required information embedded; self-contained output does not prohibit sibling-project or source cross-references. Do not use other documents as substitutes for required evidence. Make sure all pie charts have captions, describing text, visible labels in the slices and percentages in the chart (check using playwright, use a font size that's readable to the user but does not overflow the area) and that mouseover provides additional detail. Make sure the document has a clean professional look and html styling. All charts should have proper aspect ratio and not appear stretched or squashed. Ensure the outline appears as a side bar. Ensure TTS bar is visible and that a floating "AI generated, may have mistakes" box is visible. Double check to make sure all facts and assertions are up to date. Ensure that infographics contain meaningful visual representations, not just lists, cards or grids of text. Ensure that all flow diagrams have estimates of size of transfer and latency.

## Cross-project references

Use the researchagent [project map](../README.md#cross-project-map); link sibling projects instead
of repeating their full scope. Keep generated reports self-contained while permitting source and
sibling-project hyperlinks. Shared report scaffolding is in [REPORTING.md](../REPORTING.md).

- **[applications](../applications/README.md)** — concrete application domains + benchmarks,
  including financial risk, customer support, medical, deep research, hardware design, coding
  agents, security-bug finding, Terminal-Bench, τ-bench, AgentKernelArena; `agentic-ecosystem`
  adds infrastructure, economics, policy, vendor, deployment, scenario, and strategic analysis.
- **[disruptive](../disruptive/README.md)** — horizon scan + verified / speculative findings;
  timeframe + likely impact + industry disruption + confidence + evidence + what would change
  assessment; `agentic-ecosystem` adds rack, cluster, cloud, economic, policy, vendor, scenario,
  red-team, deployment, and strategic implications.
- **[llm](../llm/README.md)** — model architecture, evolution, attention, quantization, KV/cache,
  MoE, model-side inference, and LLM trends; `agentic-ecosystem` adds agentic workloads and
  deployment.
- **[aihw](../aihw/README.md)** — canonical hardware mechanisms, memory, NICs/interconnects,
  chiplets, packaging, power/thermal, reliability, hardware manuals, rack read-across; `aihw`
  details hardware; `agentic-ecosystem` adds fleet, facility, cost, policy, vendor, and strategy.
- **[hwaccel](../hwaccel/README.md)** — real kernel/backend coverage, dispatch, drivers,
  runtime, repository findings, collectives, dependencies, call graphs, backend gaps; `hwaccel`
  supplies implementation evidence, `agentic-ecosystem` supplies procurement/deployment choices.
- **[tensorverify](../tensorverify/README.md)** — formal tensor-kernel correctness, instruction
  semantics, GEMM, data movement, fusion, coherence, data exclusivity, verification limits;
  verified kernels remain only one input to agentic deployment.
- **[agentomics](../agentomics/README.md)** — Agentomics: The Economics of the Agentic
  Economy; canonical home for per-token prices, spot/preemptible economics, recompute-vs-cache
  cost, cost-per-solved-task, and cost-lever sensitivity. agentic-ecosystem keeps fleet/rack
  TCO and links to agentomics for unit prices (no duplicated price tables).

Cross references should identify what the sibling project owns; source citations and evidence
required for this report's claims cannot be replaced by a sibling link.

**Agent-pipeline pattern, concrete instance (topic watch, added 2026-12-12):** AMD's MOAT
(Migration Orchestration via Automated Translation; [blog 2026-12-11](https://rocm.blogs.amd.com/software-tools-optimization/moat-agent-ports/README.html))
runs CUDA→HIP porting through five agent roles (intake, planner, porter, reviewer, validator) with
a human-approval fence: a person decides adoption, license clearance, gate waivers, and approves
every upstream pull request; at most one PR per project and no scheduled bot follow-ups. As of
2026-11-30: 127 completed ports, 119 upstream PRs opened / 38 merged (`reported` — vendor blog,
verified against the post itself). Relevant to this report's orchestration/human-governance
chapters as a working example of role-divided agents + human-owned upstream authority; the kernel/
backend evidence stays canonical in [hwaccel](../hwaccel/README.md) (`docs/drivers.md`, "AI-agent
CUDA→HIP portability at scale: MOAT"). Logged in agentic-ecosystem/PROGRESS.md.

## Preserve Part organization

### Part I: Executive summary
- **Executive thesis / concept map**
  - Themes: Agentic AI is a systems problem; control plane, sandbox, memory/KV, network, power, and compliance co-determine cost and latency.
  - Artifacts:
    - `Part I / Concept map figure`: Interactive radial/graphical table of contents with clickable topic nodes, short descriptions, jump links to real anchors, and history restore on Back.
    - `Part I / Control points table`: Control point, what it gates, who is exposed, test.
- **Forces and market (executive)**
  - Themes: Demand/capital/supply/geopolitics/custom silicon/efficiency/benchmark scepticism; concentration risk.
  - Artifacts:
    - `Part I / Forces infographic`: Interactive summary of major market forces with confidence chips.
    - `Part I / Concentration-risk figure`: Visual of cloud/customer concentration risk with source/confidence notes.
- **Physics and rack design (executive)**
  - Themes: Power, heat, memory bandwidth/capacity, interconnect, facility limits.
  - Artifacts:
    - `Part I / Physical limits infographic`: Interactive cards mapping physical limit to workload effect.
    - `Part I / Rack power/radar/chart summary`: Compact chart or graphic summarizing rack-generation power and constraint pressure.
- **Agentic workloads and software (executive)**
  - Themes: Workload families, orchestration, sandboxing, KV path, portability, stack choices.
  - Artifacts:
    - `Part I / Workload families infographic`: Interactive cards linking workload family to dominant bottleneck and rack read-across.
    - `Part I / Agentic stacks infographic copy`: Interactive 5-card stack comparison copy pointing to Ch 20.
- **Design next steps and cost (executive)**
  - Themes: Qualification tests, benchmarks, TCO/utilization, vendor-next-steps.
  - Artifacts:
    - `Part I / Vendor next steps figure`: Visual summary of next steps by player.
    - `Part I / TCO/chart teaser`: Small chart or linked summary pointing to Appendix E calculator.
- **Strategic insights (executive)**
  - Themes: Scenarios, vendor SWOT, red-team risks, no-regret moves.
  - Artifacts:
    - `Part I / SWOT summary infographic copy`: Interactive SWOT summary copy pointing to Ch 23.
    - `Part I / Scenario infographic copy`: Interactive scenario matrix copy pointing to Ch 27/29.

### Part II: Forces and market
#### Ch 2. Forces shaping the agentic market
- **Subheadings**: Demand signals; capital and capex; supply chain and memory/HBM; geopolitics/export controls; custom silicon; efficiency/model changes; benchmark scepticism; net effect.
  - Artifacts:
    - `Ch 2 / Forces table`: Force, evidence, 24-month direction, implication, confidence.
    - `Ch 2 / Vendor strategic moves infographic`: Interactive cards by vendor/cross-cutting hyperscaler showing strategic move, evidence, risk, and test.

#### Ch 3. Customer agentic deployments
- **Subheadings**: Named deployments; cloud homes; workload families; evidence limits (announced vs shipped vs measured); 2026–2030 trajectory with forecast vintages.
  - Artifacts:
    - `Ch 3 / Named deployments table`: Customer, cloud/provider, public deployment, workload, infrastructure signal, confidence.
    - `Ch 3 / Provider footprints table`: Provider, named customer/partner, deployment, implied agent workload.
    - `Ch 3 / Workload families table`: Family, named examples, workload shape, what matters, rack implication.
    - `Ch 3 / Trajectory table`: Period, workloads, racks/memory, facilities/power, economics.
    - `Ch 3 / Evidence discipline table`: Deployment, announced / shipped / measured status, what the evidence does not show.
    - `Ch 3 / Deployments at a glance infographic`: Interactive cards with confidence tags and links to detailed tables.

#### Ch 4. Detailed customer needs by segment
- **Subheadings**: Frontier labs; big cloud providers; neoclouds; BYO operators; self-hosted enterprises; CPU/GPU picks; sockets/PCIe; memory; accelerators/I/O; NICs; ranked picks; planning mix.
  - Artifacts:
    - `Ch 4 / Customers at a glance table`: Segment, use cases, infrastructure need, buying behavior.
    - `Ch 4 / Segment requirement tables`: Per-segment agentic/inference/training requirements.
    - `Ch 4 / CPU picks table`: Segment, sandbox host, inference head/KV host, training host, why.
    - `Ch 4 / GPU picks table`: Segment, inference/serving, training/fine-tuning, why.
    - `Ch 4 / Sockets/PCIe table`: Sockets, host PCIe lanes, recommended config, rationale.
    - `Ch 4 / Memory by CPU/case table`: CPU, memory type, channels, max capacity, bandwidth/core, relevance.
    - `Ch 4 / Best memory by segment table`: Segment memory choices by agentic/inference/training/CXL.
    - `Ch 4 / Intel accelerators table`: Accelerator, offload, agent-rack use, availability.
    - `Ch 4 / NIC recommendations table`: Training/KV NICs, front-end/sandbox NICs, DPU/offload.
    - `Ch 4 / Ranked product picks tables`: Per segment, ranked agentic/inference/training picks.
    - `Ch 4 / Planning-mix pie charts`: One interactive pie per segment; estimate-tagged, not measured market share.
    - `Ch 4 / Ranked preferences infographic`: Interactive cards showing rank 1 and full ranking on hover/click.
    - `Ch 4 / Segment needs radar chart`: Qualitative radar of infrastructure needs by segment (estimate-tagged, not measured).

#### Ch 5. Market sizing
- **Subheadings**: Forecast vintages and scope; hyperscaler capex; serviceable market; segment spend.
  - Artifacts:
    - `Ch 5 / Market/capex estimates chart`: AI infra/capex estimates with source scope caveats.
    - `Ch 5 / Capex guidance chart`: 2026 operator capex guidance.
    - `Ch 5 / Serviceable market table`: Segment, 2026 estimate, 2028 estimate, basis.
    - `Ch 5 / Segment spend table`: Segment, estimate USD $B, range, assumption.
    - `Ch 5 / Segment spend pie chart`: Interactive estimate pie with assumptions in tooltip/detail.

#### Ch 6. China: the two-stack market and regulation
- **Subheadings**: Domestic/export-controlled stacks; regulation; procurement implications.
  - Artifacts:
    - `Ch 6 / Regulation table`: Instrument, status, relevance to racks/chips.
    - `Ch 6 / Two-stack infographic`: Interactive comparison of domestic vs foreign-accessible stack constraints.

#### Ch 7. Compliance and legal constraints by region
- **Subheadings**: Regional AI/data/sector rules; residency/transfer; government use.
  - Artifacts:
    - `Ch 7 / Regional compliance table`: Region, AI law/timing, residency/transfer, chip/export/supply, agent-rack implication.
    - `Ch 7 / Government use table`: Requirement, rack meaning, status/source.
    - `Ch 7 / Residency/compliance flow infographic`: Interactive boundary map linking rules to gateway/inference/audit/store.

#### Ch 8. Who deploys what
- **Subheadings**: Operator patterns; frontier lab footprints; hyperscaler platforms; managed pricing; named enterprise customers.
  - Artifacts:
    - `Ch 8 / Deployments table`: Operator, agent pattern, hardware posture, confidence.
    - `Ch 8 / Frontier lab footprint table`: Lab, revenue/compute signal, commitments, notes.
    - `Ch 8 / Hyperscaler platform comparison table`: AWS/Azure/Google platform dimensions.
    - `research/google-agent-substrate.md`: Google Agent Substrate (GKE/OSS) note — actor/worker suspend-resume runtime, security model, limits (2026-12-15, secondary).
    - `Ch 8 / Managed pricing table`: Indicative pricing snapshot with date caveat.
    - `Ch 8 / Named enterprise customers table`: Cloud, customer, reported outcome.

#### Ch 9. Buyer and vendor priorities in order
- **Subheadings**: Buyer priorities; vendor-specific priorities; dependency chain; optimization targets.
- **Required analysis — what each solution optimizes for.** Identify which points / objectives every
  relevant hardware, rack, infrastructure, cloud, software, runtime, kernel, memory + networking,
  sandboxing, orchestration, serving, training, inference, agentic-workflow, managed-service, and
  repo-mentioned solution optimizes for; include source-present + vendor-claimed + inferred +
  measured + unchecked variants, competing solutions + versions + baselines + target customers +
  conditions. Cover at least **density** (compute + accelerator + memory + sandbox + session +
  agent + token + KV + rack density; FLOPS/rack + tokens/s/rack; tokens/s/W + tokens/s/$;
  FLOPS/W + FLOPS/$; GB/rack; rack footprint + concurrent work + kW/rack); **performance**
  (latency + TTFT + TPOT + inter-token + p50 + p95 + p99 + throughput + requests/s + tokens/s +
  scaling + goodput + utilization + kernel speed + model accuracy + quality + reliability + context
  + responsiveness); **cost** (CAPEX + OPEX + TCO + acquisition + power + cooling + idle +
  utilization + licensing + staff + lock-in + total deployment; cost/token + request + agent +
  session + hour + rack + GPU + watt + GB + model + inference + training); **scale**
  (accelerators + racks + cluster + memory +
  network + storage + power + cooling + facilities + concurrent users + agents + sessions + tenants
  + model + context + batch + fan-out + requests + checkpointing + multi-region + multi-cloud +
  elasticity + reliability + availability + operations); **energy efficiency + power + thermal +
  memory capacity + memory bandwidth + interconnect + network + latency + real-time + reliability
  + availability + resilience + security + sandbox isolation + safety + privacy + compliance +
  data residency + auditability + observability + reproducibility + portability + interoperability
  + flexibility + scheduling + utilization + customization + programmability + developer velocity +
  time-to-market + operational simplicity + ease of use + ecosystem + openness + vendor lock-in +
  control + autonomy + quality + correctness + determinism**. Match solution + claim + what it
  trades off + what it does **not** optimize + non-goals + constraints + sacrifices + second-order
  effects; distinguish explicitly stated + implicit + inferred + unverified + `reported`, `estimate`,
  `unverified`, checked + not checked + source + revision + date + accuracy + confidence + workload
  + hardware + software + version + precision + batch + concurrency + context + model + token shape
  + latency + throughput + utilization + power + cost basis + deployment + metric + target +
  baseline + verification + limitations; treat vendor claims as claims to test, not conclusions;
  don't invent numbers + sources + benchmarks + results + objectives + priorities + supplier
  preferences. Cross-reference canonical `aihw`, `hwaccel`, `tensorverify`, `applications`, `llm`,
  `agentic-ecosystem`, `disruptive` + other repo findings rather than duplicating.
  - Artifacts:
    - `Ch 9 / Buyer priority table`: Priority, why now, when, test of success.
    - `Ch 9 / Vendor priority tables`: Intel/AMD/Nvidia/Arm/AWS/Google/Microsoft/Oracle/CoreWeave/Lambda or equivalent major-player priority tables.
    - `Ch 9 / Vendor strategies infographic`: Interactive chip/cloud/neocloud cards with sequenced priorities, measured tests, dated actions.
    - `Ch 9 / Optimization-targets table`: Solution + type + source + version + optimization targets + density + performance + cost + scale + other objectives + trade-offs + non-goals + sacrifices + conditions + target workload + metrics + baseline + evidence + `reported` / `estimate` / `unverified` + source-derived + inferred + verified + checked + not checked + limitations; sortable + filterable + hover / click + source details + compare across backends + racks + clouds + vendors + software + solution classes; don't conflate claimed + measured + inferred + unchecked + scenario + estimate + shipping + planned + unverified.

### Part III: Physics and rack design
#### Ch 10. First principles: what limits an agentic datacenter
- **Subheadings**: Power delivery; heat rejection; grid interconnection; memory supply; interconnect/capital limits.
  - Artifacts:
    - `Ch 10 / Power delivery table`: Rack generation, approx power, cooling, status.
    - `Ch 10 / Rack power chart`: Rack power by generation, approximate ranges.

#### Ch 11. Rack architecture design
- **Subheadings**: Compute; memory/storage; networking; cooling/power; control plane; optical interconnects; CPU vs GPU fabric.
  - Artifacts:
    - `Ch 11 / Compute table`: Component, current options, design guidance for agents.
    - `Ch 11 / Network requirements table`: GPU rack vs CPU sandbox rack requirements.
    - `Ch 11 / Control plane mermaid`: Software/control plane per rack.
    - `Ch 11 / Rack topology infographic`: Interactive topology with scale-up/scale-out/sandbox/CXL/storage/KV.
    - `Ch 11 / Optical interconnects infographic`: Interactive vendor/technology implications; conditional maturity tags.

#### Ch 12. Memory
- **Subheadings**: Memory tiers; HBM/host/CXL/NVMe/KV; pooled memory status; coherence; unified memory.
  QEMU CXL emulation (<https://www.qemu.org/docs/master/system/devices/cxl.html>) is the
  functional testbed reference for CXL-attached memory tiers (single-host emulation only —
  no coherency/fabric emulation; hardware facts remain in `aihw/`).
  - Artifacts:
    - `Ch 12 / Memory tier table`: Tier, capacity, bandwidth, latency, relative to DDR5, holds for agents, cost pressure.
    - `Ch 12 / Pooled memory table`: Product/demo, what it does, status, relevance.
    - `Ch 12 / Bandwidth-capacity chart`: Log-scale scatter with Pareto frontier and representative points.
    - `Ch 12 / Coherence scope table`: Level, mechanism, domain, caveat.
    - `Ch 12 / Federated coherence table`: Mechanism, how it works, why it fits.
    - `Ch 12 / Coherence & unified memory infographic`: Interactive cards linking to scope/federated/unified-memory prose.

#### Ch 13. Network flow diagrams
- **Subheadings**: Intra-rack/pod; one agent step; multi-region/residency flow; KV-transfer strategy.
  - Artifacts:
    - `Ch 13 / Intra-rack mermaid`: Scale-up, scale-out, front-end, sandbox networks.
    - `Ch 13 / Agent-step sequence mermaid`: Annotate rough payload sizes and hop/service latencies (estimate), bold arrows >10 MB, legend/caveat.
    - `Ch 13 / Residency flow mermaid`: Region subgraphs and rule callouts (GDPR/AI Act, HIPAA/GLBA/state privacy/FedRAMP, PIPL/APPI/PDPA/localization), global control plane metrics-only.

#### Ch 14. Cooling, power, and facility checklist
- **Subheadings**: Facility checklist; liquid cooling; power/feed/redundancy; deployment readiness.
  - Artifacts:
    - `Ch 14 / Facility checklist table`: Item, why it matters, target/evidence, pass/fail test.

#### Ch 15. Reference rack designs
- **Subheadings**: Design A reasoning/inference; Design B Vera Rubin planning; Design C CPU sandbox; Design D enterprise on-prem; Design E hybrid perf/density CPU; Design F AMD Helios; CPU comparison; custom accelerators; Intel engines; XPUs; unified-memory workstations.
  - Artifacts:
    - `Ch 15 / Design A table`: Specs, power/cooling, memory, network, confidence.
    - `Ch 15 / Design B figure/card`: 2027 planning, unverified draw/ramp caveats.
    - `Ch 15 / Design C figure/card`: Warm microVM pool, Arm/Graviton5 or dense x86.
    - `Ch 15 / Design D figure/card`: Regulated air-cooled enterprise rack.
    - `Ch 15 / Design E hybrid perf/density figure/card`: Air-cooled 16x1U/42U, 2-socket layout generalized to **Intel Xeon 6+ Clearwater Forest** and **AMD EPYC 9965 Turin Dense**. Include per-option specs, shared memory layout, ~sandboxes @4GB, power estimates, and upgrade paths. Clearly mark planning arithmetic/estimates.
    - `Ch 15 / Design E Intel vs AMD pros/cons table`: Core model, rack compute, socket/rack power, memory/bandwidth, platform/features, pros, cons/risks, planning read-across.
    - `Ch 15 / Design F table/card`: AMD Helios MI455X, reported/unverified fields separated.
    - `Ch 15 / CPU comparison table`: Agentic rack CPU dimensions and caveats.
    - `Ch 15 / Custom accelerator table`: TPU/Trainium/Maia/MTIA etc., reported status.
    - `Ch 15 / Intel accelerator engines table`: QAT/IAA/DSA/AMX and where they help.
    - `Ch 15 / XPU/unified-memory workstation tables`: Relevant options and status.
    - `Ch 15 / Host-platform implications infographic`: Interactive vendor cards with full reasoning and confidence chips.
    - `Ch 15 / Four optimization points table`: Ranked optimization points for rack/host design, gain, cost, test of success.

### Part IV: Agentic workloads and software
#### Ch 16. Anatomy of agentic workloads
- **Subheadings**: Workload families; session shape; session-memory budget; token pattern; dominant resource; latency sensitivity and cascading latency; SMT and determinism; training vs inference.
  - Artifacts:
    - `Ch 16 / Workload anatomy table`: Workload, typical session, token pattern, dominant resource, latency sensitivity.
    - `Ch 16 / Training vs inference table`: Frontier lab training vs inference/serving obstacles.
    - `Ch 16 / Segment footprint tables`: Frontier labs/clouds/neoclouds/enterprises CPU/GPU/network/storage/software stack.
    - `Ch 16 / Session-memory budget table`: Component (weights, KV, sandbox/tool state, snapshot), per-session share, host headroom implication; illustrative stacked companion chart, estimate-tagged.
    - `Ch 16 / SMT and determinism table`: Workload, SMT on/off and determinism need, latency/throughput/reproducibility trade-off.
    - `Ch 16 / Cascading latency table`: Slow stage, retry/queue amplification, end-to-end effect across steps and fan-out.

#### Ch 17. Orchestration, snapshots, and scheduling
- **Subheadings**: Durable orchestration; session scheduling; sandbox isolation tiers; snapshot/restore; spot capacity and failover; KV-aware routing.
  - Artifacts:
    - `Ch 17 / Isolation tiers table`: Isolation, used by, start/resume, trade-off.
    - `Ch 17 / Orchestration flow mermaid`: Request -> orchestrator -> scheduler -> sandbox -> model -> tools -> audit.
    - `Ch 17 / Spot capacity table`: Capacity type, interruption risk, checkpoint/resume cost, when snapshot-resumable agents can use each tier (pricing-page sourced, dated).

#### Ch 18. Multi-agent swarms
- **Subheadings**: Swarm patterns; failure modes; scaling rules; snapshot/fork; concurrency vs total agents.
  - Artifacts:
    - `Ch 18 / Swarm patterns table`: Pattern, shape, compute footprint, good for, failure mode.
    - `Ch 18 / Swarm snapshot/fork sequence mermaid`: Payload/latency estimates, >10MB arrows bold red, caveat.

#### Ch 19. Workflow diagrams: how agents solve common problems
- **Subheadings**: Coding agent; deep research swarm; customer service; financial compliance; computer-use; data analyst. For each: pattern comparison + stage-time pie + flowchart.
  - Artifacts:
    - `Ch 19 / Coding harness comparison infographic`: Codex, Claude Code, OpenCode, VS Code/Copilot; reported vs unverified fields.
    - `Ch 19 / Coding stage-time chart`: Interactive pie with bottleneck labels; exclude human approval wait from active slices.
    - `Ch 19 / Coding flow mermaid`: Bug -> PR with per-box time/bottleneck estimates.
    - `Ch 19 / Research swarm comparison infographic`: Anthropic/Dust/Nash.ai/Cognition or equivalent; evidence-tagged.
    - `Ch 19 / Research swarm stage-time chart`: Interactive pie; fan-out represented as parallel stage.
    - `Ch 19 / Research swarm flow mermaid`: Subagent fan-out, merge, missing-source loop.
    - `Ch 19 / Customer service comparison infographic`: Named deployment patterns and unverified internals separated.
    - `Ch 19 / Customer service stage-time chart`: Interactive pie.
    - `Ch 19 / Customer service flow mermaid`: Residency/policy checks, escalation path.
    - `Ch 19 / Compliance review comparison infographic`: Stripe/JPMorgan analogues as reported/analogue-labeled.
    - `Ch 19 / Compliance stage-time chart`: Interactive pie.
    - `Ch 19 / Compliance flow mermaid`: Alert triage, evidence, adversarial review, human gate.
    - `Ch 19 / Computer-use comparison infographic`: Browserbase/Asana or equivalent, evidence-tagged.
    - `Ch 19 / Computer-use stage-time chart`: Interactive pie.
    - `Ch 19 / Computer-use flow mermaid`: Capture, model, execute, continue loop.
    - `Ch 19 / Data analyst comparison infographic`: Reported/estimated case separation.
    - `Ch 19 / Data analyst stage-time chart`: Interactive pie.
    - `Ch 19 / Data analyst flow mermaid`: Query, code/sandbox, validate, report.

#### Ch 20. Agentic stacks
- **Subheadings**: Managed cloud; rented GPU substrate; self-hosted; hybrid split; training/RL; Ray substrate; DPU/IPU offload; KV transfer connectors.
  - Artifacts:
    - `Ch 20 / Software stacks by deployment mode infographic`: Interactive 5-card grid. Rows: control plane, sandbox, software, KV path, portability. Software row names vLLM/SGLang/TensorRT-LLM/Dynamo/OpenVINO where buyer-selectable. Footer tags engine-vs-connector boundary reported; Ray/DPU-IPU offload estimate; managed-endpoint internals unverified.

### Part V: Design next steps and cost
#### Ch 21. Next steps by player
- **Subheadings**: Prioritized next step per major player; dependency and test.
  - Artifacts:
    - `Ch 21 / Next steps by player table`: Player, next step, why, where argued/test.

#### Ch 22. Next steps for performance and throughput workloads
- **Subheadings**: Workload fit; co-design; solution engineering; benchmarks; gaps; fan-out read-across.
  - Artifacts:
    - `Ch 22 / Performance/throughput next steps table`: Workload, bottleneck, memory/interconnect/host/storage/cooling.
    - `Ch 22 / Benchmarks for purchase table`: Benchmark, what it measures, scoring, caveats, use.
    - `Ch 22 / Purchase use table`: Workload, benchmarks to run, rack metrics to report.
    - `Ch 22 / Vendor next steps infographic`: Interactive cards with co-design, solution-engineering, portability chips.

### Part VI: Strategic insights
#### Ch 23. Vendor SWOT analysis
- **Subheadings**: Nvidia; AMD; Intel; Arm; AWS/other CSPs; Meta cross-cutting; fleet mix; bust exposure; 2027 tests.
  - Artifacts:
    - `Ch 23 / SWOT summary infographic`: Interactive 6-card SWOT with confidence chips and full reasoning on reveal.
    - `Ch 23 / 2027 tests infographic`: Interactive cards per company with key test and trigger.
    - `Ch 23 / Bust exposure table`: Debt, commitments, debt/revenue, exposure rating; highlight High/Medium-high rows.
    - `Ch 23 / Fleet mix tables`: CPU and accelerator vendor mix estimates with confidence/basis.
    - `Ch 23 / Fleet mix chart/infographic`: Interactive visual of estimated CPU/accelerator mix.
    - `Ch 23 / Vendor watch-list infographic`: Interactive per-player cards — what to watch, trigger, what would change the assessment.

#### Ch 24. Strategic priorities: AMD, Nvidia and Arm (current snapshot)
- **Subheadings**: Top priority; evidence so far; main risk; what to watch.
  - Artifacts:
    - `Ch 24 / Strategic priorities table`: Company, top priority, evidence, main risk, what to test.

#### Ch 25. Vendor claims: a critical audit
- **Subheadings**: Headline vs conservative reading; claim patterns; claim audit; bake-off protocol; what to use.
  - Artifacts:
    - `Ch 25 / Claim multiplier chart`: Log-scale headline multiplier vs most conservative defensible reading.
    - `Ch 25 / Claim-by-claim audit table`: Claim, headline, why bigger, matched/independent reading, verdict.
    - `Ch 25 / Claim patterns table`: Pattern (best-figure selection, substituted bandwidth, unloaded-system numbers, etc.), how to detect it, matched reading; plus where vendors are understated.
    - `Ch 25 / What to use table`: Quantity, working value, basis.

#### Ch 26. Job-posting intelligence: what the major players may be thinking
- **Subheadings**: Company signals; strategy hypotheses; layoffs/disinvestment.
  - Artifacts:
    - `Ch 26 / Company signals table`: Company, postings say, hypothesis, confidence.
    - `Ch 26 / Layoffs/disinvestment table`: Company, cuts, reduced areas, still hiring/growing.
    - `Ch 26 / Strategic moves infographic`: Interactive cards with reported-cuts, roadmap-test, host-pressure chips.

#### Ch 27. Scenarios
- **Subheadings**: AI boom; AI bust; custom silicon; efficiency; supply; financing shocks; build/avoid; buyer/vendor moves.
  - Artifacts:
    - `Ch 27 / Scenario strategic moves table`: Scenario, what it looks like, buyers should, vendors should.
    - `Ch 27 / Scenario matrix infographic`: Interactive 6-card matrix for scenario table; full row on hover/click/focus.
    - `Ch 27 / Scenario detail tables`: Build/avoid, fund/stop, advantages/disadvantages as needed.
    - `Ch 27 / Vendor scenarios infographic`: Interactive 10-card chip/cloud/neocloud grid with most-positive/most-negative/no-regret/coverage-gap.

#### Ch 28. What breaks: devil's advocate across the analysis
- **Subheadings**: Strongest counter-arguments; what breaks the analysis; monitoring signals.
  - Artifacts:
    - `Ch 28 / Devil's advocate table`: Position, strongest counter-argument, what breaks the analysis.

#### Ch 29. Red team: strategic options under catastrophic scenarios
- **Subheadings**: Bubble burst; credit crunch; local-AI demand destruction; efficiency shock; export/supply shock; power/grid failure; regulatory shock.
  - Artifacts:
    - `Ch 29 / Red-team scenario table`: Scenario, likelihood estimate, trigger signals, rack impact, companies that benefit, companies that lose, options/red-team verdict.
    - `Ch 29 / Risk bubble chart`: Judgmental likelihood vs impact, bubble size severity; estimate-tagged.
    - `Ch 29 / Red-team scenarios infographic`: Interactive 7-card grid with visible winner/loser lines and full row reveal.

## Appendixes
- **Appendix A: Method and confidence**
  - Artifacts: `Appendix A / Confidence model table` (reported/estimate/unverified definitions and usage).
- **Appendix B: Sources and confidence notes**
  - Artifacts: `Appendix B / Source notes list/table` (key sources, what they support, caveats).
- **Appendix C: Generation record / reproduction notes**
  - Artifacts: `Appendix C / Artifact ledger table` (optional compact ledger by section; no changelog narrative required).
- **Appendix D: Recent developments (to current date)**
  - Artifacts: `Appendix D / Dated developments table` (date, development, implication, confidence).
- **Appendix E: TCO calculator (interactive)**
  - Artifacts: `Appendix E / TCO calculator UI`: Interactive inputs (capex, power, utilization, $/kWh, PUE, rental rate, tokens/s, years). Outputs: annual cost breakdown chart, break-even utilization, cost/token. Save/reset inputs locally.
- **Appendix F: Stakeholder user stories**
  - Artifacts: `Appendix F / User stories table`: Stakeholder, goal, decision, artifact/section used.

## Final generation instruction
Produce the complete HTML in multiple passes using one subagent per chapter, running **at most 3 subagents at a time**. Follow the shared scaffolding in [REPORTING.md](../REPORTING.md); retain all project-specific requirements above.

Research is performed by research subagents that write partial results to `analysis-{MODELNAME}.html`, keeping the main/orchestrator context free of raw research pollution. Ensure all anchors resolve, all interactive components work without external build steps (inline CSS/JS; CDN allowed only for Chart.js/Mermaid if needed), all artifacts have section-based labels, TTS resumes from last-read position and highlights the current line/block, and every major claim is tagged `reported`, `estimate`, or `unverified`.

## Steering — user directives (append-only)

- 2026-12-19 (user): **Agentomics subproject created** — token-level pricing, spot-instance
  economics, and recompute cost get a single canonical home in `agentomics/` (see
  `agentomics/DIRECTIVE.md`); overlapping content moves there, fleet/rack TCO (Ch 16/17,
  Appendix E calculator) stays here and links out for unit prices.
