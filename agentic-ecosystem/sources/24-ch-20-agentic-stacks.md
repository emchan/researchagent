[← Back to main report](#main)

## Five deployment modes, one stack decomposition

Every agentic deployment, however it is bought, decomposes into the same five rows: <strong>control
plane</strong> (who owns orchestration, retry, and audit), **sandbox** (isolation tier for
tool execution — see Ch 17 / Isolation tiers table), **software** (the serving engines and
runtimes that are buyer-selectable: vLLM, SGLang, TensorRT-LLM, NVIDIA Dynamo, OpenVINO), <strong>KV
path</strong> (where cache affinity lives — HBM, host DDR5, CXL, or a dedicated KV tier; see Ch 12 /
Memory tier table), and **portability** (how much of the stack can move between providers
without a rewrite). The five-card grid below is the book's authoritative stack comparison; Part I and
Ch 16 summarize it, and this chapter owns it.

The honest boundary in every row is the same: what you can configure is not what you can see.
Managed endpoints expose an API and hide an engine; rented substrate exposes an engine and hides a
fleet; self-hosting exposes both and owns both. The <span class="tag tag-reported">reported</span>
claims below name shipped components (Dynamo's KV-aware router, CXL-attached KV tiers, Ray-style
orchestration); placements and offload benefits are <span class="tag tag-estimate">estimate</span>
planning judgments; managed-endpoint internals are <span class="tag tag-unverified">unverified</span>
by definition and are tagged as such wherever they appear.

Ch 20 / Software stacks by deployment mode infographic

<div class="cards" id="ch20-stack-cards">

  <div class="card" tabindex="0" role="button" aria-expanded="false" data-detail="Managed cloud: control plane = provider (agent framework + audit outside your boundary); sandbox = provider-managed (microVM/container opacity unverified); software = engine not buyer-selectable (vendor chooses vLLM/TensorRT-LLM/Dynamo class internally — unverified); KV path = provider-managed affinity, invisible; portability = lowest (API-shaped, engine-locked). Best when time-to-agent dominates and workload is API-shaped.">
    ### 1. Managed cloud endpoint
    **Control plane:** provider-owned <span class="tag tag-unverified">unverified</span> internals 
    **Sandbox:** provider-managed isolation tier 
    **Software:** engine not buyer-selectable 
    **KV path:** provider-managed cache affinity 
    **Portability:** lowest — API-shaped contract

  </div>

  <div class="card" tabindex="0" role="button" aria-expanded="false" data-detail="Rented GPU substrate: control plane = yours (Ray/K8s orchestration on rented instances); sandbox = your choice (Ch 17 tiers); software = buyer-selectable (vLLM, SGLang, TensorRT-LLM, Dynamo router); KV path = yours within the rented fleet (HBM → host DDR5 spill); portability = moderate (container images move, instance shapes and network topology do not). Best when engine choice or compliance geography binds.">
    ### 2. Rented GPU substrate
    **Control plane:** yours (Ray/K8s on rented instances) 
    **Sandbox:** your isolation choice 
    **Software:** vLLM / SGLang / TensorRT-LLM / Dynamo 
    **KV path:** yours within the fleet (HBM → DDR5 spill) 
    **Portability:** moderate — images move, topology does not

  </div>

  <div class="card" tabindex="0" role="button" aria-expanded="false" data-detail="Self-hosted: control plane = fully yours; sandbox = fully yours (bare metal → microVM); software = fully yours including OpenVINO on CPU sandboxes and quantized engines at the edge; KV path = fully yours across HBM/DDR5/CXL/NVMe tiers (Ch 12); portability = highest per-rack, lowest per-fleet (you own refresh, power, and cooling — Ch 10/Ch 14). Best when data residency, air-gapping, or sustained utilization beats rental.">
    ### 3. Self-hosted
    **Control plane:** fully yours 
    **Sandbox:** fully yours (Ch 17 tiers) 
    **Software:** fully yours (incl. OpenVINO CPU/edge) 
    **KV path:** all tiers yours (HBM/DDR5/CXL/NVMe) 
    **Portability:** high per rack, low per fleet

  </div>

  <div class="card" tabindex="0" role="button" aria-expanded="false" data-detail="Hybrid split: control plane = yours, spanning providers (the common 2026 pattern: burst to cloud, steady-state on-prem or reserved); sandbox = split by sensitivity (regulated tools on-prem, generic tools in cloud); software = two engines kept compatible (same KV schema, same tool contract); KV path = the hard row — cross-boundary KV transfer or replication becomes a product category (Ch 12/Ch 13); portability = the design goal (dual-stack abstraction). Best when residency rules and cost curves pull in opposite directions.">
    ### 4. Hybrid split
    **Control plane:** yours, spans providers 
    **Sandbox:** split by data sensitivity 
    **Software:** two engines, one contract 
    **KV path:** cross-boundary transfer/replication 
    **Portability:** the design goal

  </div>

  <div class="card" tabindex="0" role="button" aria-expanded="false" data-detail="Training / RL substrate: control plane = scheduler + checkpoint store (bandwidth-dominated, not latency-dominated); sandbox = rollout environments (often the largest ephemeral fleet in the stack); software = training frameworks + inference engines for rollouts (vLLM/SGLang classes for generation, native trainers for updates); KV path = optimizer state + checkpoint tiers, not serving cache; portability = checkpoint format is the contract. Best analyzed separately: the bottleneck shifts from TTFT to checkpoint bandwidth (Ch 16 / Training vs inference table).">
    ### 5. Training / RL substrate
    **Control plane:** scheduler + checkpoint store 
    **Sandbox:** rollout environments (ephemeral fleet) 
    **Software:** trainers + rollout engines 
    **KV path:** optimizer state / checkpoints 
    **Portability:** checkpoint format is the contract

  </div>
</div>

Ch 20 / Stack comparison table

| Row | Managed cloud | Rented substrate | Self-hosted | Hybrid split | Training / RL |
|---|---|---|---|---|---|
| Control plane | Provider unverified | Yours (Ray/K8s) | Yours | Yours, spans providers | Scheduler + checkpoint store |
| Sandbox | Provider-managed | Your tier choice | Fully yours | Split by sensitivity | Rollout environments |
| Software | Not buyer-selectable | vLLM / SGLang / TensorRT-LLM / Dynamo | All incl. OpenVINO | Two engines, one contract | Trainers + rollout engines |
| KV path | Provider-managed | Fleet-internal (HBM→DDR5) | All tiers (HBM/DDR5/CXL/NVMe) | Cross-boundary transfer | Optimizer state / checkpoints |
| Portability | Lowest | Moderate | High per rack | Design goal | Checkpoint format |
| Dominant bottleneck | API rate limits + egress | Instance supply + network | Power + cooling (Ch 10/Ch 14) | Boundary policy + transfer | Checkpoint bandwidth |

## Managed cloud

The managed endpoint is the only mode where the software row is not a decision you make: the
vendor selects the engine class (the vLLM/TensorRT-LLM/Dynamo family dominates public documentation),
and the internals behind the API are <span class="tag tag-unverified">unverified</span> by construction.
What you control is the agent framework above the API, the tool contract, and the audit trail you keep
outside the provider boundary. The engine-vs-connector boundary is the load-bearing distinction:
connecting to a managed endpoint is a contract negotiation, not an integration — rate limits, content
filters, and model routing decisions can change underneath a workflow that was tuned against last
quarter's behavior.

## Rented GPU substrate

Rented substrate moves the software row back to you: vLLM, SGLang, and TensorRT-LLM are all
runnable on rented instances, and NVIDIA Dynamo's router is the shipped reference for KV-aware
instance selection (<span class="tag tag-reported">reported</span> — docs.nvidia.com/dynamo; see Ch 11 /
Rack topology). The control plane is typically Ray or Kubernetes on top of the rental; the sandbox tier
is your Ch 17 choice. Portability is moderate and asymmetric: container images move between providers,
but instance shapes, network topology, and sustained-supply contracts do not — the rental market's
price and availability volatility is the real lock-in vector, not the software.

## Self-hosted

Self-hosting is the only mode where every row is yours, including the CPU-side software row:
OpenVINO-class runtimes on Xeon AMX servers for sandbox hosts and edge inference, quantized engines at
the far edge, and the full KV tier stack (HBM → host DDR5 → CXL-attached → NVMe spill) per Ch 12. The
cost of that control is paid in the physical rows: power delivery, cooling, and facility readiness
(Ch 10, Ch 14) become your control plane's problem. Self-hosting wins when data residency, air-gapping,
or sustained utilization makes the marginal rental premium exceed the operational burden — the
break-even arithmetic lives in Appendix E / TCO calculator.

## Hybrid split

The hybrid split is the pattern most 2026 enterprise deployments actually run: regulated tools and
sensitive-data sandboxes on-prem, burst capacity and public-model endpoints in cloud, one control plane
spanning both. Its hard row is the KV path — cross-boundary cache transfer or replication turns the
memory hierarchy of Ch 12 into a network problem (Ch 13 / Residency flow). The software row demands
two engine families kept compatible through a single tool contract; the portability row stops being a
property and becomes a design goal, with dual-stack abstraction as the deliverable.

## Training / RL substrate

Training and RL are analyzed separately because the bottleneck migrates: from time-to-first-token
to checkpoint bandwidth, from cache affinity to optimizer-state placement, from sandbox latency to
rollout-fleet throughput. The Ch 16 / Training vs inference table carries the obstacle comparison; the
stack row that matters here is portability — the checkpoint format *is* the contract between
training substrate and serving substrate, and RL loops couple the two tightly enough that a format
change is a migration project.

## Ray substrate, DPU/IPU offload, and KV-transfer connectors

Three cross-cutting rows deserve explicit treatment because they appear in every mode above.
**Ray-style orchestration** is the de facto control-plane substrate for rented and hybrid
deployments; its placements and cost benefits in this book are <span class="tag tag-estimate">estimate</span>
planning judgments, not measured results. **DPU/IPU offload** (network, storage, and
sandbox-isolation work pushed to infrastructure processors) is similarly placement-dependent: the
direction is shipped, the savings figures are <span class="tag tag-estimate">estimate</span>.
**KV-transfer connectors** are the newest product category of 2026 — cache affinity that
survives instance churn, cross-provider replication, and CXL-attached pooling (Ch 12) — and the
engine-vs-connector boundary between them is the line buyers should price first: connectors move bytes,
engines decide what the bytes mean.

<div style="border:2px solid var(--line,#2a3550);border-radius:10px;padding:12px 16px;margin:1em 0;">
<strong>Takeaways — Ch 20</strong>

- Five modes, five rows: decompose any stack into control plane, sandbox, software, KV path, portability — the rows where you have no choice (managed cloud software) are the rows that decide your portability bill later.
- The engine-vs-connector boundary is the first thing to price: connectors move bytes, engines decide meaning; KV-transfer connectors are 2026's newest product category and the least standardized row.
- Training/RL is a separate bottleneck regime (checkpoint bandwidth, not TTFT) — its portability contract is the checkpoint format, and RL loops couple training and serving substrate tightly enough that format changes become migration projects.

</div>
<div class="takeaways"><strong>Takeaways — Ch 20</strong>

- Whatever the deployment mode, the stack decomposes into control plane, sandbox, software, KV path, and portability, and the rows without buyer choice shape the later exit bill.
- Managed, rented, self-hosted, hybrid, and training-oriented modes differ mainly in what the buyer can configure versus what the buyer can actually see.
- Connectors move bytes while engines decide meaning, yet KV-transfer connectors are among the newest and least standardised parts of the stack.
- Orchestration substrates and DPU or IPU offload cut across every mode, and tightly coupled formats can turn routine change into a migration project.
</div>

<a id="harness-containerization"></a>
## Which agentic harnesses containerize by default
Census 2026-12: "sandbox" splits into three postures — <b>container-first</b> (the agent's
commands run inside a container by default), <b>OS-sandbox-first</b> (Seatbelt/bubblewrap/
seccomp constrain the host environment, no container), and <b>approvals-only</b> (no isolation
by default). Container-first harnesses give real filesystem isolation for untrusted commands;
OS-sandbox harnesses keep the host's toolchain but bound writes/network; approvals-only
harnesses rely on human gates. For this repo's own runs (podman goal-mode) we are
container-first by design.

<div class="tablewrap scrollmax freeze-first">
| Harness | Containerized by default? | Container lifecycle | Default isolation mechanism | Notes |
|---|---|---|---|---|
| OpenHands | Yes | Long-running per conversation: on-demand container, idle-TTL stop (default 20 min) with transparent resume; enterprise adds idle pause, 12 h session cap, delete-after | Docker sandbox (default & recommended runtime) | Agent server runs in-container; mounts bound what it sees |
| SWE-agent | Yes | Short-lived per task: container reset to clean state between attempts, torn down at task end | Docker container | Execution environment is a container by design |
| Terminal-Bench harnesses | Yes | Short-lived per trial: spin_up_terminal per trial, trial-scoped compose project, teardown after | Container per task | Benchmark definition requires isolation |
| Codex CLI | No container, but sandbox on by default | None locally (OS sandbox per command); cloud tasks get an ephemeral container/VM per task | Seatbelt (macOS), bubblewrap+seccomp (Linux); network off in workspace-write | Constrains the host environment, not a container |
| Claude Code | No | None locally; cloud sessions run a VM for the session lifetime | OS sandbox opt-in (/sandbox; Seatbelt/bubblewrap); cloud sessions = Anthropic VMs | Sandbox covers shell commands only when enabled |
| Cursor | Partial | Local: OS sandbox per command; cloud background agents: ephemeral container per task | OS sandbox in Auto-review mode (Seatbelt / Landlock+seccomp) | Background cloud agents run containerized |
| Gemini CLI | Opt-in | Opt-in container is session-scoped (lives while the CLI session lives) | -s / GEMINI_SANDBOX: Seatbelt, Docker, Podman, gVisor, LXC | Container available but not default |
| OpenAI Agents SDK | Configurable | Configurable: Docker client per session/run or hosted sandbox; Unix-local adds nothing | SandboxRunConfig: Docker / hosted / Unix-local | Unix-local adds no confinement on Linux |
| Kilo Code | No | n/a (no container by default) | OS sandbox exists, off by default | Approvals by default |
| Cline / OpenCode / Goose / Aider / LangGraph | No | n/a (approvals/permissions only) | Approvals / permissions only | Commands run in your shell; no isolation by default |</div>
**Sources:**
[harnesslab.co sandbox-vs-permissions table (2026-11)](https://harnesslab.co/blog/agent-sandbox-permissions);
[agentsandboxmcp.com census (2026-12-05)](https://agentsandboxmcp.com/coding-agents);
[Claude Code sandbox docs](https://code.claude.com/docs/en/sandbox-environments);
[Gemini CLI sandbox docs](https://geminicli.com/docs/cli/sandbox/);
[OpenHands Docker sandbox docs](https://docs.openhands.dev/openhands/usage/sandboxes/docker);
[Codex agent approvals & security](https://learn.chatgpt.com/docs/agent-approvals-security).

;</section>
<section class="chapter" id="ch21" data-part="Part V">
