# Ch 36 — Agent harnesses, subagents, and swarms

## The one-sentence idea

A **harness** is the code that owns the agent loop (tools, context budget, stop conditions,
sandbox); a **subagent** is a context-isolated worker forked from the harness to do one bounded
task and return a distilled summary; a **swarm** is a population of agents coordinating through
handoffs, shared state, or debate — each level trades token cost for parallelism, isolation,
and specialization, exactly like processes and IPC trade address spaces for isolation.

## The harness: the loop, made concrete

An agent is a loop (Ch 00); the **harness** (also *scaffold*) is the code that makes the loop
real. It owns five things the model does not:

| Harness responsibility | What it does | Failure mode when absent |
| --- | --- | --- |
| Loop control | perceive → plan → act → verify → repeat; stop conditions, retries, budgets | runaway loops, no termination |
| Tool schemas + dispatch | what tools exist, argument validation, routing tool calls | hallucinated tools, unvalidated calls |
| Context management | system prompt assembly, compaction/eviction, what enters the window | context pollution, truncation of the plan |
| Permissions + sandbox | least privilege, allowlists, isolation (container/VM/userspace kernel) | destructive actions, escape (see Ch 13) |
| Persistence | session threads, memory files, checkpoints, resumability | lost state across context truncation |

Worked example: this very repo is produced by a harness — `researchagent-podman.sh` runs
goal-mode prompts inside a container (sandbox + permissions), a context guard enforces strike
limits (loop control), and PROGRESS.md/checkpoint files persist state across sessions
(persistence). Every harness decision is a memory-hierarchy decision: the context window is
working memory, compaction is a cache-replacement policy, tool outputs are DMA into it
(Ch 00's cross-layer insight). Harness comparisons (Claude Code, Codex CLI, OpenCode, VS
Code/Copilot) are cataloged in the agentic-ecosystem Ch 21 infographic; the container-lifecycle
census behind sandbox choices is Ch 22 there.

## Subagents: fork with an address space

A subagent is the operating-system idea of a **process** applied to contexts: the orchestrator
forks a worker with its own context window (its *address space*), a bounded task description
(its *entry point*), and usually its own tool permissions; the worker explores, then returns a
**distilled summary** (its *exit code* + payload).

- **The compression argument**: search is compression — distilling insights from a vast corpus.
  Subagents facilitate compression by exploring in parallel with their own windows: each burns
  tens of thousands of tokens on raw exploration and returns ~1–2k distilled tokens to the lead
  (Anthropic's context-engineering write-up). The lead's context stays clean; the pollution is
  quarantined where it was generated.
- **Orchestrator-worker is the dominant production pattern** (2026): Claude Code dispatches
  background subagents to search large codebases while the main agent keeps working; Anthropic's
  Research system has a LeadResearcher that saves its plan to memory, spawns 3–5 subagents in
  parallel, and iterates — parallelizing both agent count and per-agent tool calls cut research
  time by up to 90% for complex queries.
- **Delegation is a budgeted resource**: platforms cap it — Claude's managed agents allow at most
  25 child threads per session (idle included), and delegation is one level deep by default.
  Deep hierarchies exist (supervisors of supervisors) but pay latency and information loss per
  layer.
- **Failure modes are prompt-shaped**: Anthropic's early agents spawned 50 subagents for simple
  queries, scoured the web for nonexistent sources, and distracted each other with excessive
  updates. The fix is task description discipline: each subagent needs an objective, an output
  format, tool/source guidance, and clear boundaries — without them, agents duplicate work,
  leave gaps, or miss information.
- **The cost is real**: multi-agent implementations typically use **3–10× more tokens** than
  single-agent for equivalent tasks (context duplication, coordination messages, handoff
  summaries); Anthropic's parallel research system ran ~15× a single chat. A capability-saturation
  threshold has been identified empirically — beyond it, extra agents don't improve performance;
  it predicted the effect of coordination in 94% of validation configurations on SWE-bench
  Verified and Terminal-Bench (Nature Machine Intelligence, 2026). More agents is a budgeting
  decision first, not a free win.

## Swarms: IPC without a single owner

A swarm generalizes the orchestrator: coordination moves out of one lead and into the topology.
The pattern families (each with a systems-programming analogue):

| Pattern | Control flow | Systems analogue | Token cost vs one agent | Best fit |
| --- | --- | --- | --- | --- |
| Sequential pipeline | fixed order, stage artifacts | `make` / build stages | 1× per stage | deterministic transforms |
| Parallel fan-out | dispatcher + merge | `fork()` + `wait()` | ~1× per branch | breadth-first research, batch analysis |
| Router | classify → dispatch specialist | load balancer | ~2× | triage across domains |
| Supervisor / orchestrator-worker | lead plans, workers return | parent process + pipes | 3–5× (Anthropic: 3–10×) | the default; clear decomposition |
| Hierarchical | supervisors of supervisors | process trees / cgroups | highest; hardest to bound | large cross-domain systems |
| Handoff (swarm) | agent transfers control + state to a peer | `exec()` replacing the process | ~1× active | support triage, expert routing (OpenAI Agents SDK, LangGraph `langgraph-swarm`: one active agent at a time) |
| Group chat / debate | shared thread, turn policy | shared transcript / RPC broadcast | grows with rounds | critique, review (Du et al.: 3 agents, 2 rounds) |
| Blackboard / shared state | publish–subscribe over one store | shared memory + scheduler | variable; contamination risk | MetaGPT message pool; collaborative build-on-findings |
| Generator–verifier | generate → check → retry loop | test harness | 2×+ | quality-critical output with explicit criteria |

Two structural facts dominate swarm design: (1) **only one agent can be "active" in a handoff
chain at a time** — a swarm is a state machine, not a crowd; (2) **shared state contaminates** —
a blackboard is inspectable and loosely coupled, but every message enters every reader's window,
so schema discipline is the safety mechanism. Anthropic's 2026 coordination-patterns guidance
collapses the zoo to five production patterns (generator-verifier, orchestrator-subagent, agent
teams, message bus, shared state) — the rest are composition primitives.

## When to use what (the decision rule)

1. **Single agent first.** If one context window holds the task, multi-agent only adds handoff
   loss and 3–10× cost.
2. **Parallelize breadth, not depth.** Fan-out for independent subtasks (research aspects, files,
   test angles); sequential/handoff for ordered transforms. Depth (hierarchy) is for genuinely
   multi-domain systems, and each layer loses information.
3. **Isolation is the product.** Subagents earn their cost when context pollution would degrade
   the main task (long exploration, untrusted inputs, per-task permissions). If the subtask is
   small, inline it.
4. **Verifier beats consensus.** Debate and broadcast raise quality on subjective tasks but cost
   rounds; a generator-verifier loop with an *explicit* criterion (tests, solver, gate) is cheaper
   and checkable — the same lesson as the bug-lifecycle funnel (precision-first triage converts
   volume into trust; see applications' bug-lifecycle section).
5. **Budget before you fork.** Count the multiplier: independent agents ~1.6×, centralized
   coordination ~3.9×, deliberate breadth (Anthropic Research) ~15×. If the task's value doesn't
   buy the parallelism, don't spend it.

**Cross-layer insight:** harness → subagent → swarm is memory hierarchy → process → distributed
system, in one chapter. The context window is the cache, the subagent is the process with its own
address space, the swarm is the IPC topology — and every level's failure mode (eviction thrash,
fork bomb, broadcast storm) has a systems predecessor with the same name.

<div class="takeaways"><strong>Takeaways — Ch 19</strong>
<ul>
<li>The harness owns loop control, tool schemas, context management, permissions/sandbox, and persistence — five responsibilities the model does not have.</li>
<li>A subagent is a fork with an address space: clean context window, bounded task, distilled return (~1–2k tokens from tens of thousands explored).</li>
<li>Orchestrator-worker is the dominant production pattern; parallel fan-out of 3–5 subagents cut Anthropic's research time by up to 90%.</li>
<li>Multi-agent costs 3–10× tokens (≈15× for deliberate breadth); a measured capability-saturation threshold predicted coordination effects in 94% of SWE-bench/Terminal-Bench configurations.</li>
<li>Swarm topologies (handoff, blackboard, debate, pipeline, hierarchical) are IPC patterns; handoff chains have exactly one active agent, and shared state contaminates without schema discipline.</li>
<li>Decision rule: single agent first, parallelize breadth not depth, isolation is the product, verifier beats consensus, budget before you fork.</li>
</ul></div>

- **Sources (orientation):** Anthropic engineering — "How we built our multi-agent research
  system" (2025-06: orchestrator-worker, plan-to-memory, 3–5 parallel subagents, 90% time cut,
  50-subagent failure mode), "Building effective agents" (2024-12: orchestrator-workers workflow),
  "Effective context engineering" (2025-09: sub-agent architectures, 1–2k-token distillation),
  "Multi-agent systems: when to use them" (2026-01: 3–10× token overhead), "Multi-agent
  coordination patterns" (2026-04: five production patterns); Claude Platform docs (managed
  agents: 25 child threads, one-level delegation, session threads); LangChain subagents docs
  (stateless workers, context isolation, tools-as-subagents); LangGraph `langgraph-swarm`
  (one active agent); Nature Machine Intelligence (2026-07: capability-saturation threshold,
  94% prediction on SWE-bench Verified/Terminal-Bench); AWS Well-Architected AGENTPERF05
  (collaboration model selection); pattern-comparison tables (Airbyte 2026-08, Vercel,
  chmltech 2026-11, DataAspirant 2026-09: 1.6×/3.9×/15× cost tiers); OpenAI Agents SDK
  handoffs; MetaGPT/ChatDev (hierarchical role teams); Du et al. (peer debate). Cross-links:
  Ch 00 (anatomy, context as memory), Ch 05 (LLMs, KV cache), Ch 13 (sandbox substrates),
  agentic-ecosystem Ch 21/20 (harness comparison, container lifecycle), applications bug-lifecycle
  (verification funnels).