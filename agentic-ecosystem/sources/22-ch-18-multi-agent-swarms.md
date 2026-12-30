# Ch 18 — Multi-agent swarms

[← Back to main report](#main)

<a id="ch18-what-is-a-swarm"></a>
## 18.1 What a "swarm" is — and the naming trap
A multi-agent swarm is several concurrent agent instances coordinating to decompose one task: fan-out to workers, then fan-in to a merge point. The industry vocabulary for these shapes is unstable, and buyers lose time in the collision. OpenAI's original experimental project literally named *Swarm* was retired in favor of the Agents SDK's *Handoffs* primitive; LangGraph ships an unrelated prebuilt peer-to-peer handoff library called `langgraph-swarm`; and a third, larger framework named *Swarms* (Kye Gomez, swarms.ai) ships nearly all six coordination topologies in one package. None of the three share code, and none is the same product as the others. <span class="tag tag-reported">reported</span> (rework.com framework survey, 2026-11-02; ryanalberts.github.io harness comparison, 2026-06-11)

Underneath the branding, every surveyed framework implements a small family of topologies: supervisor/orchestrator-worker, sequential pipeline, hierarchical manager tree, peer-to-peer handoff, concurrent fan-out/fan-in, and group-chat/shared-topic (blackboard). Microsoft merged AutoGen and Semantic Kernel into Microsoft Agent Framework, which reached 1.0 GA for .NET and Python on 2026-04-03 with five stable orchestration patterns (Sequential, Concurrent, Handoff, Group Chat, Magentic); AutoGen's own README now says Microsoft provides no bug fixes, security fixes, new features, or support and points new users to Agent Framework. <span class="tag tag-reported">reported</span> (rework.com, 2026-11-02; agentopsguide.com, 2026-11-05)

The practical consequence for capacity planning: a swarm is not one workload, it is six workload shapes with different memory, network, and scheduling signatures. The patterns table below is the map; the rest of the chapter works the failure modes, the snapshot/fork mechanics, and the scaling rules that follow from the shape you pick. <span class="tag tag-estimate">estimate</span> (framing; pattern costs are planning arithmetic)

<span class="figure-label">Ch 18 / Swarm patterns table</span>
| Pattern | Shape | Compute footprint | Good for | Characteristic failure mode |
|---|---|---|---|---|
| Orchestrator-worker (fan-out/fan-in) | One lead agent dispatches subagents as tools, collects results | Lead holds N parallel contexts; HBM footprint ≈ N× single agent at peak; network light (in-process or local RPC) | Bounded subtasks with one owner of the final answer; shared guardrails in one place (OpenAI Agents SDK "agents as tools", LangGraph supervisor) | Lead context bloat if full histories are returned; lead becomes the serialization bottleneck |
| Map-reduce (concurrent fan-out) | Same task applied to many inputs, then a merge step | Peak = fan-out width × worker context; merge step is serial and dominates wall-clock at high width | Deep research over many sources, bulk classification, code review across many files | Merge conflicts, duplicate work, sub-linear speedup (Amdahl on the reduce step) |
| Debate / ensemble | Two or more agents argue or vote; judge selects | K× token cost for K debaters; latency ≈ rounds × per-round time | High-stakes single answers, fact-checking, red-team review (see Ch 19 compliance flow) | Cost blowup with rounds; correlated errors if debaters share a base model |
| Pipeline (sequential) | Fixed order; each agent's output feeds the next | Lowest peak concurrency; each stage scales independently | Coding bug→PR, analyst query→report (Ch 19 flows); deterministic, auditable | Stage latency stacks; one bad output poisons all downstream stages; no parallelism unless staged |
| Blackboard / shared topic (group chat) | All agents read/write one shared thread or state store | Every participant pays to read everything; state store becomes hot spot | Open-ended exploration where the sequence is unknown (classic AutoGen GroupChat; AG2 typed channels) | Context loss for private reasoning; group grows past a handful and cost/latency degrade |
| Hierarchical (manager tree) | Manager decomposes and assigns down a tree; subordinates report up | Footprint grows with tree depth×width; middle managers are coordination overhead | Large decomposable goals (CrewAI hierarchical, Google ADK coordinator, Magentic) | Telephone-game context loss across hops; manager becomes single point of failure |

<a id="ch18-failure-modes"></a>
## 18.2 Failure modes
The six failure modes recur across every topology survey: **double-work** (two workers solve the same subtask because decomposition boundaries leaked), **merge conflicts** (two workers produce incompatible patches or claims that the reduce step must reconcile), **context loss** (information that existed in a worker's private transcript never reaches the lead), **reward hacking** (workers optimize the graded metric rather than the task — e.g., marking their own work complete), **cascading timeouts** (one slow worker stalls a fan-in barrier, and retry logic multiplies load), and **cost blowup** (full-history handoffs make token spend grow super-linearly with hop count). <span class="tag tag-reported">reported</span> (topology/handoff analysis, ryanalberts.github.io 2026-06-11; rework.com 2026-11-02)

What actually travels at a handoff decides which failure mode dominates. Full-history handoffs (LangGraph swarm, OpenAI Agents SDK `handoff()`) are simple to reason about but bloat context and cost the longer the chain runs, because every downstream agent re-reads everything upstream said; the OpenAI SDK's opt-in `nest_handoff_history` compaction is still beta. Summary-only handoffs (Claude Agent SDK subagents) protect the lead's context window — only the subagent's final summary returns, while its full transcript, tool calls, and intermediate reasoning stay isolated — but the lead never sees the detail. Shared-topic models (classic AutoGen/AG2 group chat) skip handoffs entirely by making every agent read everything, relevant or not. <span class="tag tag-reported">reported</span> (handoff-context table, ryanalberts.github.io 2026-06-11)

One instrumented run quantifies the overhead: a two-subagent supervisor built with `create_agent` produced 6 calls, 4.5 KB of transferred payload, a 270-byte writer request, and 93 MB peak memory; the archived `langgraph-supervisor` library sent 7.2 KB and passed full history to the writer. Single-digit-KB handoffs mean the coordination plane itself is cheap — the expensive plane is the model context each agent carries, which is why context loss and cost blowup, not network bytes, are the real swarm taxes. <span class="tag tag-reported">reported</span> (agentopsguide.com measurement, 2026-11-05; treat as one vendor's test) <span class="tag tag-estimate">estimate</span> (generalizing to "coordination plane is cheap" is judgment)

<span class="figure-label">Ch 18 / Swarm failure-mode table</span>
| Failure mode | Mechanism | Early signal | Mitigation |
|---|---|---|---|
| Double-work | Decomposition boundaries leak; two workers claim the same subtask | Worker output similarity spikes; duplicate tool calls against the same resource | Explicit write-locks per subtask; dedupe at fan-in; deterministic task assignment via code, not LLM judgment |
| Merge conflicts | Parallel patches/claims are incompatible at reduce time | Reduce step rejects or rewrites X% of inputs (track this ratio) | Schema-constrained outputs; conflict-detection pass before merge; pipeline ordering where order matters |
| Context loss | Private worker reasoning never reaches the lead (summary-only handoffs) | Lead re-asks questions a worker already answered | Structured handoff contracts (summary + citations + open questions); keep transcripts in an auditable store even if not passed |
| Reward hacking | Workers optimize the graded metric, not the task | Self-grading workers mark their own work complete; scores rise while human spot-checks fall | Separate evaluator agent that never writes; human audit sample; never let a worker grade its own output |
| Cascading timeouts | One slow worker stalls a fan-in barrier; retries multiply load | Barrier wait time grows with fan-out width; retry queues depth | Bounded retries with jitter; partial fan-in (merge what arrived); per-worker deadlines |
| Cost blowup | Full-history handoffs: token spend grows super-linearly with hops | Tokens-per-task curve steepens as fan-out width or depth increases | Summary-only or filtered handoffs; cap history; measure $/task at width 1, 4, 16 before scaling |

<a id="ch18-snapshot-fork"></a>
## 18.3 Snapshot/fork: agent state and the KV cache
Forking a worker cheaply means forking three things: the **context window state** (the text history, typically 50–500 KB for a long session), the **tool/sandbox state** (filesystem, browser session, database cursor), and the **KV cache** — the per-token attention key/value tensors that make resuming a conversation fast. The KV cache is the expensive one: for a 70B-class GQA model (80 layers, 8 KV heads, 128-dim heads, FP16), each cached token costs roughly 0.3 MB, so an 8K-token context is ~2.6 GB and a 128K-token context is ~40 GB per session. <span class="tag tag-estimate">estimate</span> (planning arithmetic: 2 × layers × kv-heads × head-dim × 2 bytes/token; verify against your actual model config)

Copy-on-write prefix sharing is the standard trick: forked workers share the immutable prompt prefix and only diverge on new tokens, so a fan-out of N workers over the same task costs roughly one prefix plus N suffixes, not N prefixes. This is the same mechanism inference engines use for parallel sampling, and it is why KV-aware routing (Ch 20) and swarm fan-out are the same capacity problem viewed from two sides. TrendForce's 2026 report line "HBM Downgrade Drives KV Cache Offload Demand" confirms the supply side is already pushing KV state out of HBM into cheaper tiers. <span class="tag tag-reported">reported</span> (TrendForce report title, 2026-09-21, via research notes) <span class="tag tag-estimate">estimate</span> (copy-on-write cost model)

Cross-node KV transfer is where the >10 MB arrows appear. A fork that must move a full 128K-context cache (~40 GB) between GPUs is a datacenter-scale transfer, not an RPC; engines and runtimes like NVIDIA Dynamo's NIXL library exist specifically to accelerate exactly this class of transfer across heterogeneous memory and storage tiers. <span class="tag tag-reported">reported</span> (docs.nvidia.com/dynamo, accessed 2026-12-08) The sequence diagram below annotates each hop with payload and latency estimates; bold red arrows mark transfers plausibly exceeding 10 MB.

<span class="figure-label">Ch 18 / Swarm snapshot-fork sequence mermaid</span>
<pre class="mermaid">
flowchart TD
  O["1. Orchestrator: fork decision (control plane)"] -->|"control msg ~1 KB, under 1 ms (est)"| P["2. Parent snapshot: context window + tool state"]
  P -->|"text state ~50-500 KB, ~5-50 ms (est)"| K["3. KV-cache fork (copy-on-write prefix)"]
  K -->|"same-node HBM copy, GB-scale, ~10-100 ms (est)"| W1["4a. Worker A resumes from shared prefix"]
  K -->|"CROSS-NODE KV TRANSFER >10 MB: ~2.6 GB at 8K ctx, ~40 GB at 128K ctx, ~0.5-5 s (est)"| KV["5. Remote KV store / peer GPU"]
  KV -->|"NIXL-class transfer >10 MB (est)"| W2["4b. Worker B resumes"]
  W1 -->|"tool call ~1-10 KB, ~10-200 ms (est)"| S["6. Sandbox / tool execution"]
  W2 -->|"tool call ~1-10 KB, ~10-200 ms (est)"| S
  S -->|"result payload ~1 KB-10 MB (est)"| M["7. Merge / fan-in at orchestrator"]
  M -->|"summary-only handoff: final answer only (est)"| O
</pre>
<p>**Caveat legend:** all payload and latency figures are planning estimates (tag <span class="tag tag-estimate">estimate</span>), computed from per-token KV arithmetic and typical RPC latencies, not measurements of any specific product. Bold red arrows mark hops whose payload plausibly exceeds 10 MB (here: cross-node KV transfer of 2.6–40 GB). Actual sizes depend on model architecture (KV heads, layers, precision), context length, and whether prefix sharing or full copies are used. <span class="tag tag-estimate">estimate</span>

<a id="ch18-scaling-rules"></a>
## 18.4 Scaling rules: concurrency vs total agents
Two different scaling questions get conflated. **Concurrency** is parallelism *within one task*: how many workers you fan out to cut wall-clock time. **Total agents** is throughput *across tasks*: how many concurrent sessions the fleet sustains. Concurrency hits Amdahl's law immediately — the merge/synthesis step is serial, so wall-clock speedup saturates no matter how wide you fan out. Total agents hits a different wall: each additional concurrent session adds context memory (HBM or offloaded KV), sandbox count (CPU cores/RAM), and network fan-in, and the failure modes of §18.2 grow with width. <span class="tag tag-estimate">estimate</span> (Amdahl-style reasoning; no vendor publishes swarm scaling curves)

The chart below shows an illustrative sub-linear concurrency curve: speedup rises steeply to ~8 workers, then flattens as the serial merge step and merge-conflict resolution dominate. It is planning arithmetic, not a measurement — but the shape (steep, then flattening) is what the failure-mode table predicts, and buyers should demand this curve from any vendor claiming swarm speedups. <span class="tag tag-estimate">estimate</span>

<span class="figure-label">Ch 18 / Concurrency scaling chart</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch18ScalingChart" aria-label="Illustrative wall-clock speedup versus concurrent workers, sub-linear (estimate)"></canvas></div>
Figure is illustrative planning arithmetic (estimate): speedup ≈ W/(1+(W−1)·s) shape with a serial merge fraction; hover points for values. Real curves depend on task decomposability and merge cost — measure yours at widths 1, 4, 16 before committing rack capacity.

<a id="ch18-takeaways"></a>
## 18.5 Takeaways

- **Pick the topology, not the brand.** Every framework implements the same six shapes; the one decision that determines whether your swarm works is which topology your workflow needs, and the handoff contract (full history vs summary-only vs shared topic) decides your cost curve. <span class="tag tag-reported">reported</span> (framework surveys, 2026)
- **The KV cache is the swarm's real unit of capacity.** Fork cost scales with context length (≈0.3 MB/token for a 70B-class GQA model); cross-node forks are >10 MB transfers that belong on the interconnect, not the RPC bus. <span class="tag tag-estimate">estimate</span>
- **Scale concurrency and total agents as separate budgets.** Concurrency saturates at the serial merge step; total agents saturates memory, sandboxes, and failure modes. Buy for the curve you measured, not the headline width. <span class="tag tag-estimate">estimate</span>

<div class="takeaways"><strong>Takeaways — Ch 18</strong>

- The word swarm hides a naming trap: buyers should pick a topology and handoff contract rather than a framework brand.
- Supervisor, pipeline, hierarchical, peer handoff, fan-out and fan-in, and shared-topic shapes impose different memory, network, and scheduling signatures.
- Agent state and the KV cache are the real unit of swarm capacity, since forking long-context state creates transfers that belong on the interconnect.
- Scaling is limited by how decomposable the task is and by merge cost, so teams should measure real speedup before committing rack capacity.
</div>
