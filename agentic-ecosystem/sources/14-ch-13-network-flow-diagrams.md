# Ch 13 — Network flow diagrams

[← Back to main report](#main)

<a id="ch13-intrarack"></a>
## Intra-rack and pod flows
Inside a rack, four networks coexist and they have very different traffic shapes: the scale-up domain (NVLink6 at 260 TB/s per Rubin rack; Helios claims 1.4 PB/s scale-up) carries tensor-parallel all-to-all and KV movement between GPU trays; the scale-out fabric (800G-class NICs such as ConnectX-9) carries pipeline-parallel and cross-rack traffic; the front-end network carries request/response and tool egress; and the sandbox network carries agent-generated traffic from CPU-hosted microVMs. Keeping these on separate leaves/queues is the difference between a predictable p99 and a noisy one. <span class="tag tag-reported">reported</span> speeds; separation is design judgment (<span class="tag tag-estimate">estimate</span>).

The diagram below annotates each edge with typical payload sizes and hop latencies. All payload/latency figures are <span class="tag tag-estimate">estimate</span> planning arithmetic unless a vendor figure is cited inline; thick arrows mark transfers that can exceed 10 MB (weights, KV blocks, snapshots, image batches).

<span class="figure-label">Ch 13 / Intra-rack mermaid</span>
<pre class="mermaid">
flowchart LR
  subgraph RACK[GPU rack — scale-up domain]
    G1[GPU tray 1..n\nHBM4 288-432 GB/GPU] -->|NVLink6 260 TB/s/rack\nall-to-all: MB-GB per step, sub-µs hops| G2[GPU tray 2..n]
    G2 -->|KV block transfer\nGB-scale ==>| KV[KV / prefix cache]
  end
  subgraph POD[Pod / row]
    KV ==>|cross-rack pipeline\nGB-scale, 10-100 µs/hop| SW[800G scale-out switch]
    SW ==>|tensor/pipeline parallel\nGB-scale bursts| RACK2[neighbor racks]
  end
  subgraph HOST[CPU sandbox racks]
    SBX[Firecracker microVMs\n~125 ms boot] -->|RPC KB-scale\n10-100 µs| FE[front-end / gateway]
    SBX ==>|snapshot/restore GB-scale| ST[NVMe / CXL pool]
  end
  FE -->|request KB-MB| SW
  G1 -.->|metrics only| FE
</pre>
<p class="small" style="color:var(--muted)">Legend: thick arrows (==>) = payload can exceed 10 MB. Payload sizes and latencies are <span class="tag tag-estimate">estimate</span> planning arithmetic; NVLink6 260 TB/s and 800G NIC classes are <span class="tag tag-reported">reported</span>. Caveat: real hop latency depends on topology, congestion, and NIC offloads — measure before trusting any number here.

<a id="ch13-step"></a>
## One agent step, end to end
A single agent step is a chain of small messages punctuated by large ones. The sequence below traces request → orchestrator → scheduler → sandbox → model → tools → audit with payload sizes and hop latencies. The small-message chain (RPCs, policy checks, token streaming) is latency-bound: tens of microseconds per intra-pod hop, dominated by serialization and queueing, not wire time. The large-message events — prompt batches with images, prefill→decode KV transfer, snapshot restore — are bandwidth-bound and are the ones that need bold-arrow treatment in any capacity model. <span class="tag tag-estimate">estimate</span> (all payload/latency figures are planning arithmetic unless tagged).

Two design consequences. First, the human-perceptible part of an agent step (hundreds of ms to seconds) is dominated by model compute and tool execution, not by the network — so network over-engineering inside the rack buys little unless you are moving KV or snapshots across racks. Second, the network matters exactly where state moves: KV between prefill and decode pools (Dynamo documents this path with NIXL transfers), and snapshots between sandbox hosts. <span class="tag tag-reported">reported</span> (Dynamo disaggregation design); the rest is judgment.

<span class="figure-label">Ch 13 / Agent-step sequence mermaid</span>
<pre class="mermaid">
sequenceDiagram
  participant U as User/client
  participant GW as Gateway (policy, auth, residency tag)
  participant O as Orchestrator (session state)
  participant S as Scheduler
  participant X as Sandbox (microVM)
  participant M as Model (prefill→decode)
  participant K as KV store / pool
  participant A as Audit log
  U->>GW: request (KB text, MB with attachments)
  GW->>O: routed request (KB) ~sub-ms intra-pod
  O->>S: place session (KB control)
  S->>X: start/resume sandbox (control KB, cold boot ~125 ms, warm ~ms)
  X->>M: prompt + tool results (KB-MB, image batches can exceed 10 MB)
  M->>K: prefill KV write (GB-scale per long context)
  K-->>M: decode reads KV (GB-scale, NIXL path)
  M-->>X: streamed tokens (KB chunks, tens of ms TTFT class)
  X->>A: tool call + model call events (KB each, async)
  X-->>U: final response (KB-MB)
  Note over X,K: Bold/large transfers: prompt image batches, KV blocks, snapshots — all >10 MB candidates
</pre>
<p class="small" style="color:var(--muted)">Caveat: payload sizes are <span class="tag tag-estimate">estimate</span> (typical agent traces: KB-scale RPCs, MB-scale multimodal prompts, GB-scale KV for long contexts); hop latencies assume intra-pod 800G-class fabric. A 128k-token context on a 70B-class GQA model implies GB-scale KV per session — see Ch 18 for the arithmetic.

<a id="ch13-residency"></a>
## Multi-region and residency flow
Residency rules are now a topology constraint, not a footnote. The EU combination (GDPR + EU AI Act), the US patchwork (HIPAA for health, GLBA for financial, state privacy laws, FedRAMP for government), and Asia's localization regimes (China's PIPL, Japan's APPI, Singapore/Korea's PDPA-class laws) all push the same architectural answer: keep payloads in-region, keep the control plane global but metrics-only. The diagram below shows region subgraphs with rule callouts and a global control plane that carries counts and health, never personal data. <span class="tag tag-estimate">estimate</span> (architecture pattern); the regulatory names are real instruments (Ch 7 has the regional table).

The metrics-only control plane is the load-bearing idea: a global orchestrator can schedule, rate-limit, and audit across regions without becoming a cross-border transfer itself. Where a workflow genuinely needs data to move (a EU customer question answered by a US model), the residency flow forces an explicit gateway decision — anonymize, tokenize, or refuse — and the audit log records which path was taken. That decision is a product policy, not a network setting. <span class="tag tag-estimate">estimate</span> (design pattern).

<span class="figure-label">Ch 13 / Residency flow mermaid</span>
<pre class="mermaid">
flowchart TB
  subgraph EU13[EU13 region]
    EUD[EU13 data stores + KV pool]
    EUG[EU13 gateway: GDPR consent, EU13 AI Act transparency]
    EUM[EU13 model endpoint]
    EUG --> EUM --> EUD
  end
  subgraph US13[US13 region]
    USD[US13 data stores]
    USG[US13 gateway: HIPAA/GLBA/state privacy, FedRAMP path]
    USM[US13 model endpoint]
    USG --> USM --> USD
  end
  subgraph CN13[China region]
    CND[CN13 data stores — PIPL localization]
    CNG[CN13 gateway: PIPL / local-model path]
    CNM[CN13 model endpoint]
    CNG --> CNM --> CND
  end
  subgraph APAC[Japan / APAC]
    APD[JP/KR/SG stores — APPI / PIPA / PDPA]
    APG[APAC gateway: consent + localization checks]
    APM[APAC model endpoint]
    APG --> APM --> APD
  end
  subgraph CTRL13[Global control plane — metrics only]
    C1[Scheduler: region health, queue depth]
    C2[Audit index: metadata, no personal data]
    C3[Policy engine: residency tags on every request]
  end
  EUG -. metrics only .-> C1
  USG -. metrics only .-> C1
  CNG -. metrics only .-> C1
  APG -. metrics only .-> C1
  C1 -. no payloads cross borders .-> C2
</pre>
<p class="small" style="color:var(--muted)">Callouts: GDPR/EU AI Act (EU), HIPAA/GLBA/state privacy/FedRAMP (US), PIPL (China), APPI (Japan), PIPA/PDPA (Korea/Singapore). Dashed edges are the only global paths, and they carry metrics/metadata only. Architecture pattern is <span class="tag tag-estimate">estimate</span>; specific legal instruments are real (details in Ch 7).

<a id="ch13-kv"></a>
## KV-transfer strategy
The KV transfer path is where network design meets memory economics (Ch 12). Three patterns cover most deployments: (1) co-located — prefill and decode share a rack, KV never leaves the scale-up domain; (2) disaggregated — prefill and decode are separate pools and KV moves over the scale-out fabric (Dynamo's documented pattern: route to a decode worker first, choose a prefill worker via round-robin or KV-aware selection, transfer via NIXL); (3) pooled — KV lives in a CXL or RDMA-accessible pool shared by many servers (XCENA/SK hynix demos; Beluga's reported 89.6% TTFT cut). <span class="tag tag-reported">reported</span> for shipped/demoed patterns.

Choose by session length and tenancy: short sessions favor co-located; long contexts and mixed tenancy favor disaggregated with KV-aware routing; fleet-wide memory scarcity favors pooling — but pooling imports the coherence tax measured in Ch 12. Whatever the pattern, the router should be cache-affinity-aware, because a prefix-cache hit is worth more than any link-speed upgrade. <span class="tag tag-estimate">estimate</span> (judgment from the shipped designs).

<span class="figure-label">Ch 13 / Takeaways</span>
<div style="border:2px solid var(--accent);border-radius:10px;padding:12px 16px;margin:1em 0">
<strong>Ch 13 takeaways</strong>

- Agent steps are small-message chains punctuated by >10 MB events (image batches, KV blocks, snapshots); capacity-plan the bold arrows, latency-plan the rest. All figures here are <span class="tag tag-estimate">estimate</span> arithmetic.
- Residency is a topology constraint: keep payloads in region (GDPR/AI Act, HIPAA/GLBA/FedRAMP, PIPL/APPI/PDPA), and keep the global control plane metrics-only so orchestration never becomes a cross-border transfer. <span class="tag tag-estimate">estimate</span> pattern.
- KV transfer pattern (co-located / disaggregated / pooled) should follow session length and tenancy; Dynamo-style KV-aware routing beats link upgrades for prefix reuse. <span class="tag tag-reported">reported</span> shipped pattern.

</div>
Sources for this chapter (accessed 2026-12-08): NVIDIA Dynamo documentation (docs.nvidia.com/dynamo — disaggregated serving, KV-aware routing, NIXL); research notes snapshots 2026-12-06 (NVLink6 260 TB/s, Helios 1.4 PB/s, CX9, Firecracker boot figures via vendor-reported sources); Ch 7 regional compliance table (sibling chapter).

<div class="takeaways"><strong>Takeaways — Ch 13</strong>

- Inside a rack and pod, several networks coexist with very different traffic shapes, and an agent step is a chain of small messages punctuated by large transfers.
- Capacity planning should focus on the large transfers such as KV blocks, snapshots, and image batches, while latency planning covers the intervening steps.
- Residency rules constrain topology across regions, favouring patterns that keep payloads in place and confine the global control plane to metrics.
- Co-located serving suits shorter sessions, while longer or mixed-tenancy work favours disaggregated serving with KV-aware routing, tempered by the coherence cost of pooling.
</div>
