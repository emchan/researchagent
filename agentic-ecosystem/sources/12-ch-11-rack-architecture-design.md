# Ch 11 — Rack architecture design

[← Back to main report](#main)

<a id="ch11-compute"></a>
## Compute: what goes in the rack
A modern agentic rack mixes three compute roles that were once separate machines: GPU/accelerator trays for model inference and prefill, CPU hosts for sandboxes, orchestration, and KV offload, and DPU/NIC silicon that moves bytes between them. The compute table below maps current options to design guidance. The CPU side is now a first-class citizen: Intel's Xeon 6+ "Clearwater Forest" launched June 1, 2026 with up to 288 Darkmont E-cores per socket on Intel 18A (LGA 7529, 12-channel DDR5, 96 PCIe 5.0 lanes + CXL, 330–450 W, 576 MB L3), AMD ships EPYC 9965 "Turin Dense" with 192 Zen 5c cores / 384 threads per socket (500 W default TDP, cTDP 450–500 W, 12-channel DDR5 to 6000/6400 MT/s, 128 PCIe 5.0 lanes, 384 MB L3, $11,988 at 1k-unit tray pricing), and AWS's Graviton5 (GA June 10, 2026) packs 192 Neoverse V3 cores on TSMC 3nm with PCIe Gen6 and DDR5-8800. <span class="tag tag-reported">reported</span>

Intel's own rack reference design — up to 128 CPUs, 36,864 E-cores, and 384 TB of DDR5 in a 100 kW envelope — is effectively a CPU-sandbox rack spec, and commercial customers for Xeon-based disaggregated racks (Together.AI, Vector Core Compute per the research notes) confirm the pattern: agentic platforms are being sold as CPU+accelerator+memory combos, not GPU-only. <span class="tag tag-reported">reported</span>

Design guidance for agents: size the GPU side for model footprint and KV bandwidth (Ch 12), and size the CPU side for concurrent sandbox count and session state. A 2-socket EPYC 9965 node gives 384 cores/768 threads; a 2-socket Clearwater Forest node gives up to 576 E-cores. Which wins depends on whether your agents are throughput-bound (dense cores, cheap threads) or latency-bound (fewer, faster threads) — see the Ch 15 Design E pros/cons table. <span class="tag tag-estimate">estimate</span> (derived from reported core counts)

<span class="figure-label">Ch 11 / Compute table</span>
| Component | Current options (2026-12) | Design guidance for agents |
|---|---|---|
| GPU / XPU accelerators | NVIDIA Vera Rubin (288 GB HBM4/GPU; 19.2 vs 22 TB/s — vendor pages disagree); AMD MI455X (432 GB HBM4, up to 23.3 TB/s per AMD; 19.6 TB/s in some coverage); Intel Crescent Island (Xe3P, 160–480 GB LPDDR5X variants reported, 350 W air-cooled, sampling 2H 2026) | Pick by memory footprint per session, not FLOPS: agentic decode is bandwidth/latency-bound; prefer SKUs whose HBM capacity holds your longest working context without offload |
| CPU host (sandbox/orchestration) | Intel Xeon 6+ Clearwater Forest (up to 288 E-cores/socket, 330–450 W); AMD EPYC 9965 (192c/384t, 500 W); AWS Graviton5 (192 Neoverse V3 cores, PCIe Gen6) | Size for concurrent sandboxes × per-sandbox RAM (Ch 15 Design C/E); E-core density favors many small sandboxes, P-core/SMT favors fewer heavy ones |
| NIC / DPU | NVIDIA ConnectX-9 in Rubin racks; AWS Nitro v7 (1.6 Tbps/card, 4× prior gen; C9gn instances at 600 Gbps); BlueField/IPU-class DPUs for offload | Scale-out NIC speed sets the cross-rack agent-step budget (Ch 13); DPU offload of encryption/migration is an estimate-grade TCO lever until measured |
| Memory (host side) | 12-channel DDR5 per socket (EPYC 9965: 614 GB/s per socket per AMD; up to 9 TB per socket system capacity per AMD family table); CXL pooling (Ch 12) | Host DRAM is the cheapest tier for KV/snapshot spill; CXL expanders add capacity but carry a measured software tax (Ch 12) |
| Storage | NVMe tiers; X9gd-class instances with 11.4 TB NVMe (AWS) | Snapshot/restore and KV spill to NVMe is 10× slower than CXL per Penguin's vendor claim — tier deliberately, not accidentally |
| Switch silicon | 800G/1.6T Ethernet and InfiniBand; co-packaged optics switches (below) | Non-blocking scale-out matters more than oversubscribed "AI fabric" marketing; require per-port sustained bisection numbers |

<a id="ch11-network"></a>
## Networking: GPU rack vs CPU sandbox rack
GPU racks and CPU sandbox racks have opposite network profiles, and conflating them is the most common design error. A GPU rack is dominated by two fabrics: a scale-up domain (NVLink6 at 260 TB/s per Rubin rack; AMD Helios claims 1.4 PB/s scale-up bandwidth across 72 MI455X + 18 EPYC "Venice" CPUs) where all-to-all collectives and KV movement happen at near-memory speeds, and a scale-out fabric (800G-class NICs such as ConnectX-9) for pipeline/tensor parallelism across racks. <span class="tag tag-reported">reported</span>

A CPU sandbox rack is dominated by front-end and east-west traffic: request/response RPCs (KB-scale), artifact and snapshot movement (MB–GB), and mass egress to tools/APIs. Its requirements are connection rate and jitter, not raw bisection: an agent step is many small messages, and a swarm fan-out is a burst of concurrent connections. AWS's Nitro v7 claim of 4× message rate (not just 4× bandwidth) is the right metric to ask every NIC/DPU vendor about. <span class="tag tag-reported">reported</span> (vendor claim); the read-across is <span class="tag tag-estimate">estimate</span>.

The two fabrics should be physically separable (separate leaves, separate queues) even when they share cabling infrastructure, because a sandbox egress storm must never stall a KV transfer between prefill and decode workers. <span class="tag tag-estimate">estimate</span> (design judgment from the flow diagrams in Ch 13)

<span class="figure-label">Ch 11 / Network requirements table</span>
| Dimension | GPU / accelerator rack | CPU sandbox rack |
|---|---|---|
| Scale-up domain | NVLink6 260 TB/s per Rubin rack; Helios 1.4 PB/s scale-up (72 GPUs) reported | Usually none; socket-level coherence only (UPI/Infinity Fabric) |
| Scale-out fabric | 800G-class (CX9); collectives-sensitive; wants non-blocking leaf-spine reported | 25–200G per node often sufficient; message-rate/jitter bound estimate |
| Front-end / north-south | Shared with scale-out; API ingress is small relative to fabric | Dominant cost: agent→tool/API egress, per-session connections |
| Failure tolerance | Job-level checkpoint/restart; one bad GPU stalls a collective | Sandbox-level isolation; a crashed sandbox is retried, not rolled back |
| Security boundary | Model weights = crown jewels; encrypt at rest, restrict debug access | Untrusted code execution; per-tenant isolation tiers (Ch 17) |
| Telemetry to watch | NVLink/IB counters, KV transfer latency, HBM utilization | Connection rate, p99 RPC latency, sandbox start/resume time |

<a id="ch11-control"></a>
## Control plane per rack
The control plane is the software that decides where each agent step runs. It spans baseboard management (BMC/Redfish for power and thermal per tray), a rack scheduler that places sessions against sandbox pools and KV locality, a KV-aware router that keeps cache affinity, and an audit path that records every model call and tool invocation for compliance (Ch 7, Ch 13). NVIDIA Dynamo's router is the shipped reference for KV-aware selection: route to a decode worker first, then choose a prefill worker via round-robin or KV-aware selection, with NIXL carrying the KV transfer between pools. <span class="tag tag-reported">reported</span>

Keep the control plane out of the data path where possible: metrics-only global control planes (Ch 13 residency diagram) let a multi-region deployment comply with residency rules without moving payloads across borders. The diagram below is the per-rack view; Ch 13 adds the per-step and per-region views.

<span class="figure-label">Ch 11 / Control plane mermaid</span>
<pre class="mermaid">
flowchart TB
  API[Client / API gateway] --> ORCH[Orchestrator: session state, policy]
  ORCH --> SCHED[Rack scheduler: place session on sandbox pool]
  SCHED --> SBX[Sandbox microVM pool: untrusted tool code]
  SBX --> ROUTER[KV-aware router: cache-affinity selection]
  ROUTER --> PREFILL[Prefill workers: GPU trays]
  ROUTER --> DECODE[Decode workers: GPU trays]
  PREFILL -- "KV transfer (NIXL, GB-scale, estimate)" --> DECODE
  SCHED -. "metrics only" .-> CTRL[Control plane: BMC/Redfish, power caps, telemetry]
  CTRL -.-> FAC[Facility: CDU, busway, 800VDC planned]
  ORCH --> AUDIT[Audit log: every model call + tool call]
  AUDIT --> COMPLIANCE[Compliance store: region-scoped]
</pre>
<p class="small" style="color:var(--muted)">Dashed edges are control/metrics paths; solid edges carry payloads. Payload sizes and latencies annotated in Ch 13 / Agent-step sequence mermaid. Control-plane topology is design judgment (<span class="tag tag-estimate">estimate</span>) consistent with shipped components (Dynamo router, <span class="tag tag-reported">reported</span>).

<a id="ch11-topology"></a>
## Rack topology at a glance
Click or focus each card to see the detail bar explanation. The topology separates six planes that buyers often collapse into one: scale-up, scale-out, sandbox, CXL/pooled memory, storage/KV, and management.

<span class="figure-label">Ch 11 / Rack topology infographic</span>
<div class="cards">
<div class="card" tabindex="0" data-detail="Scale-up domain: NVLink6 260 TB/s per Rubin rack; Helios 1.4 PB/s. All-to-all collectives + KV movement at near-memory speed. Do not interleave tenant traffic here. [reported figures; topology judgment = estimate]">### Scale-up domainNVLink6 / Infinity Fabric — 260 TB/s (Rubin), 1.4 PB/s (Helios) <span class="tag tag-reported">reported</span>
</div>
<div class="card" tabindex="0" data-detail="Scale-out fabric: 800G-class NICs (CX9), non-blocking leaf-spine. Carries pipeline/tensor parallelism and cross-rack KV. Message rate matters as much as bandwidth for agent steps. [reported NIC class; design judgment = estimate]">### Scale-out fabric800G Ethernet/IB — collectives + cross-rack KV <span class="tag tag-reported">reported</span>
</div>
<div class="card" tabindex="0" data-detail="Sandbox pool: CPU racks running Firecracker microVMs (~125 ms boot, ~5 MB overhead, up to 150/s per host per vendor-reported figures) or gVisor containers (~25 ms per Modal claim). Untrusted code lives here; isolation tiers in Ch 17. [reported vendor figures]">### Sandbox poolMicroVM / gVisor — untrusted tool code <span class="tag tag-reported">reported</span>
</div>
<div class="card" tabindex="0" data-detail="CXL / pooled memory: Marvell Structera S 30260 (260-lane CXL 3.0, up to 4 TB/s aggregate, sampling Q3 2026) and Structera X 3406/3506 expanders (up to 9 TB DDR4 / 6 TB DDR5, 4-host sharing, sampling Q1 2027). Adds capacity, not bandwidth; measured software tax on shared pools (Ch 12). [reported vendor/press figures]">### CXL / pooled memoryStructera S/X, CMM-D — capacity tier <span class="tag tag-reported">reported</span>
</div>
<div class="card" tabindex="0" data-detail="Storage / KV tier: NVMe for snapshot + KV spill; Penguin MemoryAI claims an 11 TB CXL KV appliance '10x faster than NVMe-based approaches' (vendor claim). Tier KV deliberately: HBM → host DRAM → CXL → NVMe. [vendor claim tagged reported; ranking = estimate]">### Storage / KV tierNVMe + CXL KV appliances <span class="tag tag-reported">reported</span>
</div>
<div class="card" tabindex="0" data-detail="Management plane: BMC/Redfish per tray, power capping, thermal/CDU telemetry, audit. Metrics-only across regions to satisfy residency (Ch 13). Keep off the payload path. [design judgment = estimate]">### Management planeBMC/Redfish, power caps, audit <span class="tag tag-estimate">estimate</span>
</div>
</div>

<a id="ch11-optical"></a>
## Optical interconnects: maturity is uneven
Co-packaged optics (CPO) moved from demo to low-volume shipment in 2026. NVIDIA's Quantum-X Photonics InfiniBand switch (Q3450: 144 ports × 800 Gb/s = 115 Tb/s switching capacity) began low-volume shipments earlier in 2026, and the Ethernet sibling Spectrum-X Photonics (SN6810: 128 × 800G; NVIDIA quotes up to 409.6 Tb/s for the family) was slated for 2026 availability; early adopters named in coverage include IBM Cloud, Nebius, and Lambda. <span class="tag tag-reported">reported</span>

On the memory side, Marvell's Photonic Fabric Memory Appliance and optical pooling announcements extend CXL-style pooling past a single rack over optical links, and Marvell's Structera S 30260 (260-lane CXL 3.0 switch, up to 4 TB/s aggregate, sampling Q3 2026) plus Structera X 3406/3506 expanders (18 DDR4 slots up to 9 TB, or 12 DDR5 slots up to 6 TB, four-host sharing, sampling Q1 2027) are the electrical counterpart. <span class="tag tag-reported">reported</span> (vendor announcements)

Buyer guidance: treat CPO switch availability as "shipping, low-volume" and pluggable 800G/1.6T as the safe default for 2026–2027 builds; require vendors to state whether optics are field-replaceable and what the laser/spare strategy is before betting a fleet on CPO. Anything beyond the announced part numbers is <span class="tag tag-unverified">unverified</span>.

<span class="figure-label">Ch 11 / Optical interconnects infographic</span>
<div class="cards">
<div class="card" tabindex="0" data-detail="NVIDIA Quantum-X Photonics (InfiniBand CPO): Q3450, 144×800G, 115 Tb/s. Low-volume shipments began earlier in 2026 per coverage. Maturity: SHIPPING (low volume). [reported]">### Quantum-X Photonics <span class="tag tag-reported">reported</span>InfiniBand CPO — 144×800G, 115 Tb/s — maturity: shipping (low volume)
</div>
<div class="card" tabindex="0" data-detail="NVIDIA Spectrum-X Photonics (Ethernet CPO): SN6810, 128×800G; family up to 409.6 Tb/s per NVIDIA. Ethernet version slated 2026. Maturity: announced/rolling out 2026 — confirm per-SKU availability before ordering. [reported; per-SKU status unverified]">### Spectrum-X Photonics <span class="tag tag-reported">reported</span>Ethernet CPO — 128×800G — maturity: 2026 rollout, SKU-level status unverified
</div>
<div class="card" tabindex="0" data-detail="Marvell Structera S 30260: 260-lane CXL 3.0 switch, up to 4 TB/s aggregate, rack-level memory pooling; sampling Q3 2026. Structera X 3406/3506 expanders: 9 TB DDR4 / 6 TB DDR5, 4-host share, sampling Q1 2027. Maturity: SAMPLING. [reported vendor press 2026-03-17 and OCP coverage]">### Marvell Structera (CXL switching) <span class="tag tag-reported">reported</span>CXL 3.0 pooling switch — sampling Q3 2026 / Q1 2027
</div>
<div class="card" tabindex="0" data-detail="Pluggable 800G/1.6T optics remain the conservative default: field-replaceable, multi-vendor, no co-packaged laser risk. CPO's pitch is power per bit; demand the vendor's own power-per-bit measurement before switching. Maturity: SHIPPING. [reported baseline; power-per-bit claims unverified without vendor data]">### Pluggable 800G/1.6T baseline <span class="tag tag-reported">reported</span>Safe default for 2026–2027 builds; CPO power claims need per-vendor evidence
</div>
</div>
<span class="figure-label">Ch 11 / Takeaways</span>
<div style="border:2px solid var(--accent);border-radius:10px;padding:12px 16px;margin:1em 0">
<strong>Ch 11 takeaways</strong>

- Agentic racks are three fabrics in one: scale-up (NVLink6 260 TB/s / Helios 1.4 PB/s), scale-out (800G-class), and a front-end/sandbox network that is message-rate bound, not bandwidth bound. <span class="tag tag-reported">reported</span> speeds; separation is design judgment.
- CPU hosts are now sold as a product category (Intel's 128-CPU/384 TB DDR5/100 kW reference; Graviton5 192 cores; EPYC 9965 192c/500 W) — size them for sandbox count × RAM, not FLOPS. <span class="tag tag-reported">reported</span>
- CPO is shipping at low volume (Quantum-X Photonics 144×800G); pluggable 800G/1.6T remains the safe default, and CXL pooling silicon (Marvell Structera) is sampling now with measured software taxes on shared pools (Ch 12). <span class="tag tag-reported">reported</span>

</div>
Sources for this chapter (accessed 2026-12-08): AMD EPYC 9965 product page (amd.com) and 9005-series overview; Intel Xeon 6+ product brief (via CDW); HPCwire/NVIDIA CPO announcements (Quantum-X/Spectrum-X Photonics); Marvell press release 2026-03-17 (Structera S 30260) and StorageReview OCP coverage (Structera X 3406/3506); research notes analysis-qwen4-35b-a3b-part5-6.html (snapshot 2026-12-06) for Clearwater Forest, Graviton5, Helios, Nitro v7 figures; NVIDIA Dynamo documentation (docs.nvidia.com/dynamo).

<div class="takeaways"><strong>Takeaways — Ch 11</strong>

- A modern agentic rack combines accelerator trays, CPU hosts for sandboxes and orchestration, and DPU or NIC silicon that moves data between them.
- Scale-up, scale-out, and front-end sandbox networks carry different traffic shapes and should be sized separately instead of being treated as one fabric.
- Accelerator capacity should follow model footprint and KV bandwidth, while CPU hosts should follow concurrent sandbox count and session state.
- Optical interconnect maturity is uneven across approaches, so co-packaged optics claims need per-vendor evidence before they become design assumptions.
</div>
Regulation-, compliance-, and sovereignty-driven deltas to the rack design in this chapter are collected in [Ch 7c](#ch7c).

