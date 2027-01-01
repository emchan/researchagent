# Ch 19 — Orchestration, snapshots, and scheduling

Chapters 15–16 sized the racks and dissected the workloads; this chapter covers the software layer that turns both into an economics: durable orchestration, sandbox isolation, snapshot/restore, KV-aware routing, and scheduling. The recurring theme is that *state is the product*. An agent session is a growing blob of state — sandbox memory, KV cache, tool results, workflow journal — and every design choice below is ultimately about where that state lives, how fast it can be moved, and what it costs to recreate it. Transfer sizes and latencies in the diagrams are planning figures tagged <span class="tag tag-estimate">estimate</span> unless a source is cited; none are measured in this book.

## Sandbox isolation tiers
Agent platforms execute untrusted or semi-trusted code (model-generated scripts, browser automation, customer-supplied data transformations), so the isolation tier is a security decision with a price tag attached. The table below compares the tiers buyers actually choose between: bare metal, OS containers, gVisor, lightweight VMs (microVMs), Kata-style container-in-VM, and WASM. The "start/resume" column is the one that matters for agentic economics: the distance between cold start and warm resume is what makes per-task isolation affordable rather than wasteful.

<span class="figure-label">Ch 19 / Isolation tiers table</span>
| Isolation tier | Used by / typical role | Start / resume | Trade-off |
|---|---|---|---|
| Bare metal / dedicated host | Frontier training clusters; highest-confidentiality inference; regulated enterprise anchors (Design D, Ch 17) | Cold: minutes–hours (provision, image, join fleet); resume: reboot-scale | Strongest boundary (physical/tenant), worst density and elasticity; idle capacity is pure waste |
| OS container (runc / Kubernetes) | General serving fleets, CI-style sandboxes, internal tooling | Cold: ~100 ms–seconds (image pull usually dominates); resume: process restart | Shared kernel: fast and dense, but weaker tenant isolation; syscall surface is the whole kernel |
| Kata Containers (container-in-VM) | Kubernetes multi-tenant estates wanting VM-grade boundaries with OCI tooling | Cold: ~1 s class (guest boot); snapshot-assisted resume shortens it (estimate) | VM isolation with container ergonomics; per-pod VM overhead in memory and boot |
| gVisor (runsc / sentry) | Multi-tenant serverless (e.g., GCP Cloud Run-class platforms); untrusted code at scale | Cold: sub-second (estimate); resume: process-level | User-space kernel intercepts syscalls: strong compromise, but syscall-heavy workloads pay interception overhead; no hardware VM boundary |
| microVM (Firecracker / Cloud Hypervisor) | AWS Lambda/Fargate-class services; agent sandbox warm pools (Design C, Ch 17) | Cold boot <125 ms vendor-reported for minimal guests (Firecracker project FAQ, accessed 2026-12-08, reported); snapshot restore: tens of ms in third-party minimal-config benchmarks (reported, third-party — varies with image size) | Hardware-virtualized boundary at container-like density (VMM overhead reported ~5 MiB per microVM); requires KVM-class host; memory image size = snapshot cost |
| WASM / WASI (WasmEdge, Spin-class) | Edge plugin execution, deterministic tool steps, policy hooks | Start: µs–ms (estimate); resume: near-instant instantiate | Strongest memory safety by construction, smallest syscall/OS surface; ecosystem maturity and native-interoperability limits |
The tier choice interacts with the snapshot strategy in a specific way: tiers with cheap, large state (microVM memory snapshots, container checkpoints) can afford to treat every task as ephemeral because state is preserved outside the compute; tiers with expensive state migration push complexity into the application. This is why the agent-sandbox industry converged on microVM warm pools (Design C) rather than plain containers for untrusted code: the isolation boundary is hardware, and the snapshot file is the unit of elasticity.

Two caveats keep this table honest. First, "start time" marketing rarely states the config: Firecracker's <125 ms figure is for minimal kernel/rootfs guests on KVM hosts (project FAQ, <span class="tag tag-reported">reported</span>); a 4 GB agent sandbox with full dependencies has a different budget, and the honest number for a given fleet is the one you benchmark (Ch 24's bake-off protocol). Second, isolation is not binary: a gVisor sentry inside a microVM inside a container is a real deployment shape, and each layer adds cost. Buyers should be able to state, per workload family (Ch 18), which boundary they are buying and why.

<div class="chart-wrap" style="height:320px">
<span class="figure-label">Ch 19 / Cold-start by isolation tier chart (log scale; mixed reported/estimate — see table above for per-bar provenance)</span>
<canvas id="ch17-startup-chart" role="img" aria-label="Log-scale bar chart of cold start times across isolation tiers"></canvas>
</div>

## Orchestration flow — request to audit
The canonical agentic request path runs: client request → orchestrator (durable workflow) → scheduler → sandbox → model serving → tools → audit. The flow diagram below annotates every hop with a transfer-size and latency figure (<span class="tag tag-estimate">estimate</span> unless cited); **bold arrows mark transfers above ~10 MB**, which is where network and storage engineering starts to matter: KV migration between sessions, microVM memory snapshots, and large tool results (screenshots, data frames, diffs). The same shape appears in Ch 15's agent-step sequence and Ch 20's swarm fork diagrams; this is the per-request canonical form.

<span class="figure-label">Ch 19 / Orchestration flow mermaid (sizes/latencies are estimates; bold ==&gt; arrows mark &gt;10 MB transfers)</span>
<pre class="mermaid">
flowchart LR
  U["Client / user request"] -->|"API request ~1-50 KB; RTT 10-200 ms (est.)"| ORCH17
  subgraph CTRL["Control plane"]
    ORCH17["Orchestrator — durable workflow, event-sourced, retries + idempotency"]
    SCHED17["Scheduler — KV-aware routing, bin-pack, priority classes, preemption"]
    ORCH17 -->|"step plan / journal append ~1 KB; sub-ms (est.)"| SCHED17
  end
  SCHED17 -->|"placement: create or warm-restore sandbox"| POOL
  subgraph DATA["Data plane"]
    POOL["Sandbox pool — microVM / gVisor / container (isolation tiers table)"]
    MODEL["Model serving — vLLM / SGLang / TensorRT-LLM class; prefix cache"]
    TOOLS["Tools — code exec, browser, search, DB, MCP endpoints"]
    POOL -->|"prompt + tool schema ~1-100 KB; TTFT 50 ms-2 s (est.)"| MODEL
    MODEL -->|"token stream ~10-100 B/token; inter-token 10-50 ms (est.)"| POOL
    POOL -->|"tool call ~KB-100 KB"| TOOLS
    TOOLS -->|"result ~KB-10 MB (screenshots, diffs, frames)"| POOL
  end
  POOL ==>|"KV migration / session resume ~10 MB-GB (BOLD >10 MB)"| MODEL
  POOL ==>|"snapshot write: memory image ~= guest RAM, GB-scale (BOLD >10 MB)"| SNAP[("Snapshot store — NVMe local / object remote")]
  SNAP ==>|"restore: tens of ms (third-party, minimal) - seconds (est., size-dependent)"| POOL
  ORCH17 --> AUDIT17[("Audit log — immutable, residency-scoped (Ch 7)")]
  TOOLS --> AUDIT17
  MODEL --> AUDIT17
  AUDIT17 -.->|"metrics-only cross-region control (Ch 15)"| ORCH17
</pre>
<p>
Three properties of this flow are load-bearing. **Durability**: the orchestrator's journal is the source of truth; sandboxes and KV state are disposable caches of it. A platform that loses a sandbox should rehydrate from snapshot or journal replay, not from user pain — which is why snapshot/restore (next section) is a scheduling primitive, not a backup feature. **Locality**: the scheduler's job is to keep a session's KV state near the replica that computed it (KV-aware routing, below); every cross-replica KV transfer is a bold-arrow event with a real byte cost. **Audit as output**: the audit log is written by the orchestrator, tools, and model gateway on the same event stream, so compliance evidence (Ch 7) falls out of the request path rather than being reconstructed afterward.

The latency budget is dominated by two terms most diagrams hide: time-to-first-token on a cold cache (prefill of the full prompt, 50 ms–2 s as a planning range, <span class="tag tag-estimate">estimate</span>) and sandbox cold-start (125 ms reported for minimal Firecracker guests, <span class="tag tag-reported">reported</span>; seconds for heavier images). Warm pools attack the second; prefix caching and KV-aware routing attack the first. Everything else in the diagram — journal appends, tool dispatch, audit writes — is sub-millisecond to millisecond-class at reasonable scale (<span class="tag tag-estimate">estimate</span>).

## Durable orchestration and scheduling policy
Durable orchestration means the workflow survives process loss: every step is an event, every side effect is idempotent or guarded, and retries are the normal case rather than the exception. The patterns are borrowed from distributed systems generally — event sourcing, saga-style compensation, queue-based backpressure — and applied to agents specifically: a coding-agent session that dies mid-PR should resume from its last checkpointed sandbox state, not restart from the user's prompt. The buyer-visible consequence is SLA shape: durable platforms sell completion-time guarantees; non-durable ones sell per-request latency and shift retry cost onto the customer.

Scheduling policy is where orchestration meets economics. The levers below are the ones that move the bill; each has a characteristic failure mode when set wrong, and each maps to a Ch 18 workload family. Priority classes and preemption are what let an enterprise co-locate deadline-batch jobs with hard-real-time customer service on one rack without either starving; warm-pool sizing is the burst-absorption knob; GPU sharing (MIG/time-slicing-class) trades isolation for utilization on small-model steps.

<span class="figure-label">Ch 19 / Scheduling levers table</span>
| Lever | What it controls | Failure mode if set wrong | Best fit (Ch 18 families) |
|---|---|---|---|
| Warm-pool sizing | Burst absorption vs idle spend | Too small: cold-start latency spikes at fan-out; too large: idle capital burn | Coding agents, research swarms (bursty fan-out) |
| Priority classes + preemption | Which workloads yield capacity under contention | Batch jobs preempting interactive sessions (SLA breach) or vice versa (starvation) | Mixed estates: Design D enterprises, hybrid clouds |
| KV-aware routing / session affinity | Prefill repeat cost and TTFT | Hotspotting on popular prefixes; cache thrash under fan-out | Long-context RAG, coding agents with repeated context |
| Bin-pack granularity (sandbox placement) | Density vs fragmentation | Memory fragmentation forces host swaps; over-bin-packing hurts tail latency | Design C/E CPU sandbox pools |
| Spot / preemptible for batch | Cost per token on tolerant workloads | Placement on latency-sensitive paths; checkpoint gaps on long jobs | Batch classification/summarization, fine-tuning sidejobs |
| Admission control / queueing | Offered load vs service rate | Unbounded queues convert bursts into latency cliffs; over-admission melts TTFT | All families; most visible to customers |
The queueing math behind these levers is deliberately simple to state and expensive to get wrong: when offered load approaches service rate, wait time rises nonlinearly, and agent workloads amplify the effect because a single "request" is itself a burst (one user prompt → N tool calls → M model steps). Platforms that instrument per-family queues (rather than one global queue) can apply family-specific policy — this is the operational version of Ch 18's anatomy table.

## Snapshot and restore
Snapshots are the unit of elasticity for agent state. The table below enumerates the snapshot types a serious platform maintains, with size and restore-latency planning figures; the key economic insight is that snapshot storage is cheap relative to recomputation, so the rational policy is "snapshot often, restore eagerly, recompute rarely." Firecracker-class microVM snapshot/restore is the most documented case: the project reports sub-125 ms cold boot for minimal guests and third-party benchmarks report tens-of-milliseconds restores for minimal configurations (both <span class="tag tag-reported">reported</span>, with the config caveats stated in the isolation table); larger guest images (a 4 GB sandbox unit from Design C) push restore toward the seconds range as page-in and image size grow (<span class="tag tag-estimate">estimate</span>).

<span class="figure-label">Ch 19 / Snapshot types table</span>
| Snapshot type | What it captures | Typical size | Restore path | Use |
|---|---|---|---|---|
| microVM memory snapshot (Firecracker-class) | Guest RAM + device/vCPU state | ≈ guest RAM per sandbox (4 GB unit → ~4 GB image; estimate) | Tens of ms (third-party, minimal config, reported) → seconds for large images (estimate) | Warm pools (Design C); swarm fork (Ch 20); session resume |
| Container checkpoint (CRIU-class) | Process tree: memory, fds, connections | RSS-dependent; MB–GB (estimate) | Seconds-class; network state re-establishment is the hard part (estimate) | Long-lived serving processes; migration between hosts |
| KV-cache / prefix store | Attention KV blocks for a prompt prefix or session | GB-scale for long contexts; model- and context-dependent (estimate) | Memory-map or RDMA/NVMe-of fetch; locality determines TTFT (estimate) | Prefix reuse across turns; KV-aware routing (below); cross-session resume |
| Golden disk/image snapshot | Booted rootfs with deps installed | 100 MB–GB (estimate) | Cold-boot path (125 ms-class for minimal guests, reported) | Pool pre-warm; fleet consistency; fast sandbox creation |
| Workflow journal (event log) | Orchestrator step history + side-effect markers | KB per step; MB per long session (estimate) | Replay; sub-second to seconds (estimate) | Durable execution; audit reconstruction; disaster recovery |
The restore path deserves scrutiny because "resume" means different things at different layers. A microVM snapshot restore puts the guest exactly where it paused — including in-memory state the application never checkpointed — which is powerful for untrusted-code sandboxing but can resurrect stale connections and clocks; well-designed platforms treat restored sandboxes as *resume-and-revalidate* (re-check credentials, re-verify network identity, reset timers). A KV snapshot restore is cheaper than prefilling the same prompt from scratch, which is why prefix-cache hit rate is effectively a cost metric: every avoided prefill is accelerator-seconds not spent.

Snapshot storage is the quiet line item: a warm pool of 5,000 sandboxes at 4 GB units is ~20 TB of snapshot data before deduplication (arithmetic: <span class="tag tag-estimate">estimate</span>), and KSM-style page dedup or delta snapshots can cut that substantially but add CPU cost on the write path. The planning rule of thumb for this book: budget snapshot storage at roughly the same order as live sandbox memory, treat it as NVMe-class (not cold object) for anything on the resume path, and replicate across failure domains only what compliance requires (Ch 7's residency rules may forbid cross-region snapshot replication entirely).

## Spot capacity and failover
Interruptible capacity is the cheapest compute in the ecosystem — and the most abused. The table below states, per capacity tier, the documented interruption risk, the checkpoint/resume cost a snapshot-resumable agent platform must carry, and when each tier is the right home for agent state. Discount ceilings below are vendor-stated maxima, not expected values; interruption mechanics were read from the vendors' own public pages on 2026-12-16 (source column).

<span class="figure-label">Ch 19 / Spot capacity table (capacity type, interruption risk, checkpoint/resume cost, snapshot-resumable-agent fit; pricing pages accessed 2026-12-16)</span>
| Capacity tier | Interruption risk (documented) | Checkpoint / resume cost | Fit for snapshot-resumable agents | Source (accessed 2026-12-16) |
|---|---|---|---|---|
| On-demand / pay-as-you-go | None capacity-driven; host maintenance events still apply (GCP: standard GPU VMs get 1 h advance notice) | Not required for capacity reasons; carried anyway for host-failure resume | Control plane, latency-critical decode, anything with an SLA obligation | reported vendor pricing pages below |
| Committed / reserved (Savings Plans, CUDs, Azure Reservations; TPU ladder $12/$8.40/$5.40 per chip-hour) | No capacity interruption; the risk is commitment term, not eviction | None required; checkpoint for host failure only | Baseline floor capacity; the only tier that belongs in an availability SLA | reported vendor pricing pages |
| Spot / preemptible | AWS: 2-minute interruption notice + earlier rebalance-recommendation signal; stop/hibernate option instead of terminate. GCP: notice duration configurable 120 s or 0 (default), shutdown best-effort ≤30 s, STOP/DELETE actions, no SLA. Azure: eviction on capacity reclamation or max-price exceedance; 30 s notice via scheduled events; Deallocate/Delete policies; no SLA | Snapshot write ≈ guest RAM per sandbox (4 GB unit → ~4 GB image); restore tens of ms (minimal config) → seconds (large images); GCP does not bill VM hours for preemptions <1 min after start | Burst sandbox pools, batch/RL rollouts, stateless fan-out workers with journal replay (Ch 20); not tightly-coupled stateful work | reported aws.amazon.com/ec2/spot/pricing; docs.aws.amazon.com spot best practices; cloud.google.com/compute/docs/instances/spot; azure.microsoft.com/en-us/pricing/spot |
| Spot GPUs (GCP GPU spot; AWS capacity-optimized fleets) | GCP: GPUs on spot VMs are preempted by default during maintenance events and cannot be auto-restarted; preemption probability is generally low but varies by day/zone; GPUs persist only for the life of the VM | Checkpoint of accelerator state is the expensive case (weights + KV); RL rollout frameworks checkpoint at step boundaries instead | Offline eval, batch fine-tuning, burst prefill; pair with MIG/instance-flexibility to pick lowest-preemption pools | reported cloud.google.com/compute/docs/instances/spot (GPUs section) |
| Scheduled / maintenance-event capacity (standard VMs, planned drains) | Planned, not random: GCP gives 1 h notice for maintenance on standard GPU VMs; AWS rebalance recommendations signal elevated risk before the 2-minute notice | Drain-and-replace: snapshot before the event, recreate after (MIG re-creates preempted VMs automatically) | Rolling fleet upgrades; the predictable window where checkpoint-before-drain is nearly free | reported cloud.google.com/compute/docs/instances/spot; docs.aws.amazon.com spot best practices |
The economics of the spot row are the reason this book exists at rack level: a snapshot-resumable platform converts an eviction from a loss into a checkpoint cost, so the effective price of completed work approaches the spot price plus checkpoint overhead. AWS explicitly documents the two failure modes buyers ignore — interruptibility is not guaranteed capacity, and failing over to on-demand during spot shortages can drive interruptions of your other spot instances. Azure states spot VMs carry no SLA and do not accrue EA discounts; GCP excludes spot from its Compute Engine SLA entirely. If a workload's SLA cannot be met by committed capacity underneath, spot is not the place for it — the tier table above is the ordering to enforce.

## KV-aware routing
KV-aware routing is the scheduler's most consequential policy because it directly buys TTFT and prefill savings. The naive policy — round-robin — treats every replica as stateless and pays full prefill on every request; prefix-hash routing sends a session (or any request sharing a prompt prefix) to the replica that already holds its KV, converting repeat prefill into a cache hit. At fleet scale the tension is classic: locality improves per-request latency but concentrates load, so the routing layer must blend affinity with utilization (bounded-load routing, replication of hot prefixes, or explicit KV migration between replicas — the bold-arrow path in the orchestration diagram).

<span class="figure-label">Ch 19 / KV routing strategies table</span>
| Strategy | What it optimizes | Cost / risk | Where it shows up |
|---|---|---|---|
| Prefix-hash / locality routing | TTFT + prefill FLOPS on repeated prefixes (system prompts, repo context) | Hotspotting on popular prefixes; affinity fights load balancing | vLLM/SGLang-class prefix caching; gateway-level consistent hashing |
| Session affinity (sticky routing) | Simplicity; keeps whole session on one replica | Imbalance under fan-out; failover loses KV state | Most managed endpoints; least sophisticated but cheapest to run |
| Disaggregated KV store / transfer | Migration without recomputation; pool-level KV tiering (HBM→DRAM→NVMe, Ch 14) | Network cost on >10 MB moves (bold arrows); consistency across replicas | Serving frameworks with KV connectors (Ch 22); RDMA/NVMe-of fabrics |
| Pure load-based (no locality) | Utilization; simplest scaling behavior | Worst TTFT under cache misses; pays full prefill repeatedly | Baseline for bake-offs; batch workloads with no repeat context |
| Hierarchical (local L1 → peer → store) | Balance: hot prefixes stay local, cold KV evicts down-tier | Complexity; eviction policy tuning is ongoing ops work | Large fleets mixing Ch 18 families; the target state for this book's reference designs |
The routing decision compounds with the isolation decision: a microVM warm pool gives you resume cheaply, a prefix cache gives you prefill cheaply, and a KV-aware router gives you both together — but only if the scheduler knows which workload family (Ch 18) each request belongs to. A customer-service request and a research-swarm subagent have opposite routing profiles (affinity vs fan-out), and a single routing policy will serve one of them badly. Mature platforms tag requests at admission and route per family; that tagging is the cheapest high-leverage software decision in the stack.

One open question this snapshot cannot resolve: how much of the KV-routing intelligence lives in the serving engine versus the gateway versus the orchestrator. The boundary is moving (engine-side prefix caching is table stakes; gateway-side affinity is common; orchestrator-side semantic routing is early), and vendor positioning papers will claim the boundary sits in their layer. Buyers should test the boundary empirically (Ch 24's bake-off protocol): measure TTFT under prefix-repeat workloads with routing on and off, and require vendors to show the KV transfer bytes on the wire.

<div style="border:1px solid var(--accent2);border-radius:10px;padding:10px 14px;margin:1em 0">
<strong>Ch 19 takeaways</strong>

- **State is the product; snapshots are the elasticity unit.** MicroVM snapshot restore (tens of ms for minimal configs, reported/third-party) turns idle capacity into burst headroom; budget snapshot storage at roughly the order of live sandbox memory and keep resume-path snapshots on NVMe-class storage.
- **Isolation tier is a price, not a virtue.** Bare metal, containers, gVisor, microVMs, and WASM each buy a different boundary at a different start/resume cost (isolation tiers table); state the boundary per workload family rather than adopting one tier everywhere.
- **Routing policy is cost policy.** KV-aware routing converts prefill FLOPS into cache hits; prefix-hash affinity, session stickiness, and disaggregated KV transfer optimize different things and fail differently. Tag requests by workload family at admission and route per family — it is the cheapest high-leverage software decision in the agentic stack.

</div>

<div class="takeaways"><strong>Takeaways — Ch 19</strong>

- State is the product in agent platforms, and durable orchestration, scheduling, snapshot and restore, failover, and KV-aware routing are what turn hardware into usable economics.
- Isolation tier is a priced security boundary rather than a virtue ranking, so the right choice should be stated per workload family.
- Cheap snapshot and restore makes tasks feel ephemeral because state survives outside the compute, turning idle capacity into burst headroom.
- The open boundary is where KV-routing intelligence lives across serving engine, gateway, and orchestrator, and that boundary is still moving.
</div>
