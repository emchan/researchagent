[← Back to main report](#main)

## Customers at a glance
This chapter converts the deployment patterns of Ch 3 into procurement requirements. Five segments behave differently enough that a single "best configuration" would be misleading: frontier labs buy capacity and interconnect at GW scale; hyperscalers buy memory and power at fleet scale; neoclouds buy financing structure and queue position; BYO operators buy rack designs and serviceability; self-hosted enterprises buy compliance and auditability. The table below is the chapter's map; the detailed pick tables that follow assume the reader has located their segment.

Buying behavior differs as much as infrastructure need. Frontier labs sign multi-year capacity commitments (OpenAI–AMD 6GW); hyperscalers guide capex publicly ($700–828B combined, Fortune 2026-10-31); neoclouds live or die on debt terms; enterprises gate admission of agents (JPMorgan blocks outside agents, CNBC 2026-10-13). A pick that is rational for one segment is negligent for another — which is why every ranked table below carries a rationale column.

<span class="figure-label">Ch 4 / Customers at a glance table</span>
| Segment | Use cases | Infrastructure need | Buying behavior |
|---|---|---|---|
| Frontier labs | Frontier training, RL, large-scale serving | Scale-up domain size, HBM capacity, checkpoint bandwidth, GW-scale power | Multi-year capacity commitments; dual-source silicon (Meta buys NVIDIA + AMD) |
| Big cloud providers | Managed inference, rented GPU substrate, agent platforms | Memory supply (HBM3e/HBM4), fleet utilization, price-per-token leadership | Capex guidance + custom silicon (Ironwood $12/chip-hr; Trainium3) |
| Neoclouds | Rented GPU substrate resold by the hour | Queue position, financing quality, utilization discipline | Debt-funded buildout; contracted-revenue coverage is the survival metric |
| BYO operators | On-prem agent platforms for regulated workloads | Rack design, serviceability, air-cooled density limits | Reference designs (Ch 15) + benchmark-gated acceptance |
| Self-hosted enterprises | Compliance review, customer service, internal coding agents | Sandbox isolation, audit trail, residency, enforceable controls | Gated admission (JPMorgan pattern); mandates + signed agent identity |

## Per-segment requirements
The three requirement dimensions below — agentic (sandbox/orchestration), inference/serving, and training/fine-tuning — map to different hardware emphases per segment. Frontier labs are interconnect-bound; clouds are memory-supply-bound; neoclouds are financing-bound; BYO and enterprise are isolation- and audit-bound. Reading a segment's row across tells you which pick tables matter most for you.

<span class="figure-label">Ch 4 / Segment requirement tables</span>
| Segment | Agentic (sandbox/orchestration) | Inference / serving | Training / fine-tuning |
|---|---|---|---|
| Frontier labs | Massive ephemeral sandbox fleets for RL rollouts; snapshot/restore at scale | HBM capacity + scale-up fabric dominate (Rubin NVL144: 260TB/s NVLink/rack) | Interconnect-bound; checkpoint bandwidth to storage tier is a first-class design |
| Big cloud providers | Managed endpoints; internals unverified — treat as black box (Ch 20) | Memory supply governs density: HBM4 (Samsung 3.3 TB/s/stack) vs HBM3e (Trainium3 144GB, 4.9 TB/s) | Own-silicon training (TPU pods to 9,216 chips) de-risks supplier leverage |
| Neoclouds | Thin orchestration layer; resold substrate | Utilization is the product; fragmentation risk if single-SKU | Rarely train; fine-tuning bursts on rented substrate |
| BYO operators | Warm microVM pools (Ch 15 Design C); dense x86 or Arm hosts | Air-cooled limits cap rack density; liquid only in purpose-built halls | Not typical; burst-rent instead |
| Self-hosted enterprises | Enforceable controls: signed agent mandates (JPMorgan/Kinexys pattern), audit stores | Region-pinned inference for residency; latency SLAs over throughput | Fine-tuning only; usually rented |

## CPU picks
The CPU's job in an agentic rack is broader than "host." It runs sandbox orchestration, front-end API serving, KV-cache management, and data movement — and in dense CPU racks (Ch 15 Design E) it *is* the compute. Three host families are viable in late 2026: AMD EPYC (9965 Turin Dense class), Intel Xeon 6+ (Clearwater Forest class), and Arm Neoverse-based hosts (AWS Graviton-class, NVIDIA Vera's 88-core CPU). The picks below are role-based: sandbox host vs inference-head/KV host vs training host.

Dense-core parts win sandbox hosting because sandboxes are concurrency-bound, not bandwidth-bound; wide-memory parts win KV-host roles because KV offload is bandwidth-bound. Arm hosts win where power-per-sandbox is the metric — which, given ERCOT queue reality, is increasingly everyone's metric.

<span class="figure-label">Ch 4 / CPU picks table</span>
| Segment | Sandbox host | Inference head / KV host | Training host | Why |
|---|---|---|---|---|
| Frontier labs | Dense-core x86 or Arm fleet (EPYC Turin Dense / Neoverse class) | Same host class as GPU nodes; Vera Rubin pairs 88-core Vera CPU per rack reported | GPU-node host CPUs; PCIe/NIC steering dominates | Rollout sandboxes are concurrency-bound; KV hosts are bandwidth-bound |
| Big cloud providers | Graviton-class Arm for managed sandboxes; x86 for compatibility SKUs | Custom host per accelerator (TPU host, Trainium host) | Own-silicon hosts (Ironwood/Trainium systems) | Fleet-scale power efficiency per sandbox |
| Neoclouds | Highest-core-count part per dollar per rack unit | Match GPU vendor reference hosts to keep warranties | Rare | Utilization economics; avoid proprietary lock-in |
| BYO operators | Dual-socket x86 (EPYC 9965 Turin Dense or Xeon 6+ Clearwater Forest class) — Ch 15 Design E generalizes both | Same dual-socket hosts | Not typical | Serviceability + spares commonality |
| Self-hosted enterprises | Dense x86 or Arm per Design E; prefer parts with long availability windows | Same | Not typical | Compliance stability beats peak density |

## GPU / accelerator picks
Accelerator picks in late 2026 span six credible families: NVIDIA Rubin/Blackwell-class, AMD MI455X (Helios), Google TPU Ironwood, AWS Trainium3, and the inference specialists (Cerebras wafer-scale, Groq post-acquisition, d-Matrix Corsair in full production since June 2026, SambaNova's three-tier memory boxes). No family is default; the ranked tables below encode rationale per segment, and Ch 8's benchmark evidence (SWE-bench Verified board spread, AgentKernelArena portability results) is the acceptance test.

<span class="figure-label">Ch 4 / GPU picks table</span>
| Segment | Inference / serving | Training / fine-tuning | Why |
|---|---|---|---|
| Frontier labs | Mixed fleet: Rubin NVL144 (3.6 EF FP4/rack) + MI455X Helios (~2.9–3 EF FP4/rack) — dual-source by design | Own scale-up fabric (NVLink6 / Infinity class); Ironwood pods for Google-internal | GW-scale commitments force supplier diversification (Meta pattern) |
| Big cloud providers | Own silicon first: Ironwood $12/chip-hr on-demand reported; Trainium3 2.52 PFLOPS MXFP8/4 reported; NVIDIA for elastic demand | TPU pods to 9,216 chips; Trainium clusters | Custom silicon de-risks NVIDIA dependence and sets price floor |
| Neoclouds | HBM-rich NVIDIA/AMD SKUs for resale; consider inference specialists (d-Matrix, SambaNova) for cost-per-token niches | Rarely; rent | Resale liquidity favors the most benchmarked SKU |
| BYO operators | Air-cooled 8-GPU class or Design E CPU-dense racks; avoid liquid-only SKUs unless hall supports it | Not typical | Facility limits dominate; serviceability second |
| Self-hosted enterprises | Smaller inference nodes + CPU sandbox pool; region-pinned | None on-prem typically | Compliance + audit simplicity; burst to cloud |

## Sockets, PCIe, and memory platform
Socket and PCIe decisions look like plumbing until they bind: GPU nodes need x16 Gen5-class links per accelerator plus NIC headroom; dual-socket CPU racks need memory channels filled symmetrically to hit rated bandwidth. The tables below stay at the level of publicly documented platform classes and tag anything not verified in this pass. Where a number is a vendor-spec figure rather than a measured one, it is tagged accordingly and should be confirmed against the current datasheet at purchase time.

<span class="figure-label">Ch 4 / Sockets/PCIe table</span>
| Platform class | Sockets | Host PCIe (class figure) | Recommended config | Rationale |
|---|---|---|---|---|
| AMD EPYC 9005-class (Turin / 9965 Dense) | 1–2 | Gen5-class, generous lane count per socket estimate (confirm datasheet) | Dual-socket for CPU-dense agent racks (Design E); 1-socket for inference heads | Dense cores per socket suit sandbox concurrency; Ch 15 Design E generalizes this |
| Intel Xeon 6+ (Clearwater Forest class) | 1–2 | Gen5-class estimate | Dual-socket hybrid perf/density racks; pair with QAT/IAA/DSA/AMX offload | Offload engines reduce host tax on data movement (table below) |
| Arm Neoverse hosts (Graviton-class, Vera CPU) | Single-socket typical | Varies by system; Vera Rubin pairs 88-core Vera CPU per rack reported | Best power-per-sandbox; buy as integrated systems, not loose parts | Power is the constrained resource (ERCOT queue) |
| GPU baseboard systems (HGX/Helios/NVL class) | n/a (appliance) | Scale-up fabric internal (NVLink6 / Infinity / ICI); scale-out via ConnectX-9-class / Pensando reported | Match NIC generation to fabric; front-end network separate from scale-out | Helios uses Pensando for front-end/scale-up/scale-out reported |
<span class="figure-label">Ch 4 / Memory by CPU/case table</span>
| CPU / host | Memory type | Channels (class) | Max capacity (class) | Bandwidth relevance |
|---|---|---|---|---|
| AMD EPYC 9005-class | DDR5 RDIMM | 12/socket estimate (confirm datasheet) | Multi-TB per socket with 128GB+ DIMMs | KV offload and sandbox pooling are bandwidth-bound; fill all channels |
| Intel Xeon 6+ (Clearwater Forest) | DDR5 / MRDIMM | 12/socket class estimate | Multi-TB per socket | MRDIMM raises bandwidth for KV-head roles; AMX assists small-batch inference |
| Arm Neoverse host (Graviton-class) | DDR5 | System-defined | System-defined | Power-per-GB is the metric; memory subsystem tuned by system vendor |
| Accelerator-attached (HBM4/HBM3e) | HBM4 2,048-bit/stack (Samsung 3.3 TB/s/stack reported); Trainium3 144GB HBM3e 4.9 TB/s reported | n/a | 31TB HBM4 per Helios rack reported; Ironwood 192GB/chip reported | HBM bandwidth sets decode throughput; capacity sets model+KV headroom |
<span class="figure-label">Ch 4 / Best memory by segment table</span>
| Segment | Agentic (sandbox DRAM) | Inference (KV/HBM) | Training | CXL / pooling |
|---|---|---|---|---|
| Frontier labs | Dense host DRAM for rollout sandboxes; snapshot to NVMe | HBM4 capacity first (Helios 31TB/rack) | HBM + checkpoint storage tier | Evaluate where utilization data justifies it |
| Big clouds | Arm-host DRAM pools; Graviton-class efficiency | Own HBM allocations (Samsung/Micron/SK hynix tri-source) | TPU/Trainium internal | Research stage; treat as unverified until benchmarked in-fleet |
| Neoclouds | Match GPU vendor reference to preserve support | Resale-relevant HBM tiers only | Rare | Avoid exotic tiers; liquidity risk |
| BYO operators | Fill channels symmetrically; DDR5 RDIMM standard | Per Design E shared-memory layout | n/a | Not yet; revisit 2027 |
| Self-hosted enterprises | Predictable capacity over peak bandwidth | Region-pinned HBM/DDR mix | n/a | Compliance may forbid cross-border pooling regardless of tech |

## Intel accelerators and I/O offload
Intel's in-CPU acceleration engines (QAT compression/crypto, IAA analytics, DSA memory movement, AMX matrix) are the most underappreciated line items in agent racks: they move data-plane work off general cores, which matters when cores are the scarce resource for sandboxes. Availability is broad on current Xeon Scalable classes; the table tags each engine's agent-rack use.

<span class="figure-label">Ch 4 / Intel accelerators table</span>
| Engine | What it offloads | Agent-rack use | Availability |
|---|---|---|---|
| QAT (QuickAssist) | Compression + crypto | KV-cache compression at rest; TLS termination for agent traffic | Shipping on Xeon Scalable classes reported |
| IAA (In-Memory Analytics Accelerator) | Filtering/search | RAG pre-filtering, log analytics for agent audit stores | Shipping reported |
| DSA (Data Streaming Accelerator) | Memory copy/transform | Snapshot/restore DMA for sandbox fork (Ch 18) | Shipping reported |
| AMX (Advanced Matrix Extensions) | Small-batch matmul on CPU | Embedding/rerank on sandbox hosts; keeps GPU free for decode | Shipping on Xeon 6 class reported |

## NICs and network I/O
Three network domains need distinct NIC decisions: scale-out training fabric, front-end/sandbox traffic, and DPU-class offload. The verified anchors are ConnectX-9 (paired with Vera Rubin NVL144 <span class="tag tag-reported">reported</span>) and AMD Pensando (front-end/scale-up/scale-out inside Helios <span class="tag tag-reported">reported</span>). Everything else is platform-class judgment and tagged as such.

<span class="figure-label">Ch 4 / NIC recommendations table</span>
| Domain | Recommendation | Verified anchor | Confidence |
|---|---|---|---|
| Scale-out training fabric | Match accelerator vendor reference fabric; demand measured all-reduce vs spec before acceptance | ConnectX-9 with Vera Rubin NVL144 reported; 260TB/s NVLink per rack is scale-up, scale-out is separate | reported anchor; config = estimate |
| KV-transfer / storage network | Separate rail or QoS-classed VLAN; size for checkpoint storms (training) or snapshot restore (agentic) | AgentKernelArena-style checkpoint traffic patterns (Ch 8) | estimate |
| Front-end / sandbox network | Use DPU-class offload where available to keep host cores for sandboxes | Pensando front-end/scale-up/scale-out in Helios reported | reported anchor; DPU generalization = estimate |
| DPU / infrastructure offload | Treat as optional-but-compounding: offload storage, telemetry, and policy enforcement off the host | Ch 20 stack cards list DPU/IPU offload as estimate-tagged | estimate |

## Ranked picks and planning mix
The ranked tables below are starting points for bake-offs, not conclusions. Rank 1 reflects best current evidence-for-effort; ranks 2–3 preserve optionality. Every pie chart in this section is an <span class="tag tag-estimate">estimate</span> planning mix — not measured market share — and exists to provoke the right conversation about where a marginal dollar goes first.

<span class="figure-label">Ch 4 / Ranked product picks tables (per segment)</span>
| Segment | Agentic picks (ranked) | Inference picks (ranked) | Training picks (ranked) |
|---|---|---|---|
| Frontier labs | 1) Dense Arm/x86 sandbox fleet 2) EPYC Turin Dense dual-socket 3) Xeon 6+ with DSA for snapshots | 1) Dual-source Rubin + MI455X 2) Ironwood for internal 3) specialist boxes (d-Matrix/SambaNova) for niches | 1) Own fabric scale-up domain 2) Helios racks 3) rented overflow |
| Big clouds | 1) Graviton-class managed sandboxes 2) x86 compatibility SKUs | 1) Ironwood ($12/chip-hr) 2) Trainium3 3) NVIDIA elastic | 1) TPU pods 2) Trainium clusters 3) NVIDIA for external customers |
| Neoclouds | 1) Highest-core x86 per RU 2) Arm where power-constrained | 1) Most-benchmarked NVIDIA SKU 2) MI455X Helios 3) specialist inference | Rare — rent rather than buy |
| BYO operators | 1) Design E dual-socket (EPYC 9965 or Xeon 6+) 2) warm microVM pool | 1) Air-cooled 8-GPU class 2) CPU-dense Design E for small models | Not typical |
| Self-hosted enterprises | 1) Design D/E air-cooled rack 2) mandate-signing + audit store as first-class services | 1) Region-pinned small nodes 2) cloud burst | None on-prem |
<span class="figure-label">Ch 4 / Planning-mix pie charts (one per segment — estimate-tagged planning mixes, not measured market share)</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch4-pie-frontier" aria-label="Frontier lab planning mix pie"></canvas></div>
<div class="chart-wrap" style="height:320px"><canvas id="ch4-pie-cloud" aria-label="Big cloud planning mix pie"></canvas></div>
<div class="chart-wrap" style="height:320px"><canvas id="ch4-pie-neocloud" aria-label="Neocloud planning mix pie"></canvas></div>
<div class="chart-wrap" style="height:320px"><canvas id="ch4-pie-byo" aria-label="BYO operator planning mix pie"></canvas></div>
<div class="chart-wrap" style="height:320px"><canvas id="ch4-pie-enterprise" aria-label="Self-hosted enterprise planning mix pie"></canvas></div>

<span class="figure-label">Ch 4 / Ranked preferences infographic (interactive cards — rank 1 visible, full ranking on hover/click)</span>
<div class="cards">
  <div class="card" data-detail="Frontier labs: 1) dual-source Rubin+MI455X inference 2) own scale-up fabric 3) dense sandbox fleet. Rationale: GW commitments force diversification; interconnect is the binding resource.">### Frontier labs — rank 1: dual-source accelerators<div class="small">Full ranking: dual-source → own fabric → sandbox fleet. Hover for rationale.</div></div>
  <div class="card" data-detail="Big clouds: 1) own silicon inference (Ironwood $12/chip-hr) 2) Trainium3 3) NVIDIA elastic. Rationale: custom silicon sets the price floor and de-risks supplier leverage.">### Big clouds — rank 1: own-silicon inference<div class="small">Full ranking: Ironwood → Trainium3 → NVIDIA elastic.</div></div>
  <div class="card" data-detail="Neoclouds: 1) most-benchmarked NVIDIA SKU 2) MI455X 3) specialists. Rationale: resale liquidity beats novelty; financing quality is the real product.">### Neoclouds — rank 1: liquid SKUs<div class="small">Buy what others benchmark; avoid single-SKU fragmentation.</div></div>
  <div class="card" data-detail="BYO operators: 1) Design E dual-socket CPU-dense rack 2) warm microVM pool 3) air-cooled GPU class if hall allows. Rationale: facility limits dominate; serviceability second.">### BYO — rank 1: CPU-dense hybrid rack<div class="small">Design E (Ch 15) is the generalizable answer for air-cooled sites.</div></div>
  <div class="card" data-detail="Self-hosted enterprises: 1) Design D air-cooled compliance rack 2) mandate signing + audit store 3) region-pinned inference. Rationale: enforceable controls, not prompts (JPMorgan pattern).">### Enterprise — rank 1: controls first<div class="small">Hardware last: buy the audit trail before the GPUs.</div></div>
</div>

## Segment needs radar (qualitative)
The radar below compresses the whole chapter into one qualitative view: how each segment weights seven infrastructure needs, on a 1–5 judgment scale. It is an <span class="tag tag-estimate">estimate</span> — a structured opinion derived from the picks tables above, not a measured market survey. Its purpose is to make disagreement cheap: if you think a segment's shape is wrong, move the polygon and re-argue from the picks tables, not from the chart.

<span class="figure-label">Ch 4 / Segment needs radar chart (qualitative, estimate-tagged; 1 = low need, 5 = binding constraint)</span>
<div class="chart-wrap" style="height:420px"><canvas id="ch4-radar-needs" role="img" aria-label="Radar chart of qualitative infrastructure needs by segment: sandbox CPU density, memory bandwidth and capacity, network and interconnect, storage and checkpoints, power efficiency, isolation and compliance, cost flexibility"></canvas></div>

<div style="border:2px solid var(--accent);border-radius:10px;padding:10px 14px;margin:1.2em 0" data-detail="Three takeaways from Ch 4">
<span class="figure-label">Ch 4 / Key takeaways</span>

- **Match the pick table to the segment before comparing vendors.** The same SKU is rank 1 for a neocloud and rank 3 for an enterprise; rationale columns exist so you can disagree productively.
- **CPU and memory choices are power choices in disguise.** With ERCOT queueing at ~420–474 GW requested vs ~9 GW energized <span class="tag tag-reported">reported</span>, power-per-sandbox and power-per-token beat peak throughput.
- **All planning-mix pies here are estimates.** They are conversation starters for your own bake-off (Ch 25 protocol), not market data.

</div>

<div class="takeaways"><strong>Takeaways — Ch 4</strong>

- There is no single best configuration, because frontier labs, hyperscalers, neoclouds, and enterprises optimise for very different constraints.
- Segment needs differ in kind: interconnect and capacity, memory and power, financing terms, or isolation and compliance can each become the binding issue.
- Ranked hardware picks only make sense inside their segment context, so the rationale column matters as much as the ranking itself.
- CPU and memory choices are also power choices, making power per sandbox or per token more informative than peak throughput alone.
</div>
;</section>
<section class="chapter" id="ch5">
