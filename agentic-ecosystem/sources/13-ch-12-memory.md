[← Back to main report](#main)

<a id="ch12-tiers"></a>
## Memory tiers: the agentic memory hierarchy
Agentic workloads touch more memory tiers in one session than a training job does: HBM holds weights and active KV, host DDR5 holds session state and spill, CXL-attached memory holds pooled KV for other sessions, and NVMe holds snapshots. The tier table below uses vendor-reported figures where available and marks derived numbers as estimates. The defining 2026 change is HBM4: JEDEC published JESD270-4 in April 2025 (2,048-bit interface, 32 channels, 8 Gb/s baseline → ~2 TB/s per stack), and all three DRAM makers now ship or sample faster parts — Samsung claims 11.7 Gb/s base, up to 13 Gb/s, and up to 3.3 TB/s per stack with 24–36 GB 12-high (48 GB 16-high planned); SK hynix reports >10 Gb/s; Micron reports >11 Gb/s and >2.8 TB/s per stack, with 36 GB 12-high volume shipment in Q1 2026 designed for NVIDIA Vera Rubin. <span class="tag tag-reported">reported</span>

Supply reality shapes what you can buy: TrendForce forecasts HBM bits +40–55% in 2027 with blended ASP +121–122% YoY to $3.70/Gb, and vendors are downgrading HBM capacity per device (MI450X at 288 GB vs MI455X at 432 GB) — which is exactly why KV-cache offload to cheaper tiers became a product category in 2026. <span class="tag tag-reported">reported</span>

Latency ordering is stable even as capacities move: SRAM < HBM < local DDR5 < CXL-attached < RDMA-fetched < NVMe. The scatter chart below plots capacity vs bandwidth on log axes so the frontier is visible across four orders of magnitude; the Pareto frontier is computed from the plotted points and is therefore an <span class="tag tag-estimate">estimate</span> artifact, not a vendor claim.

<span class="figure-label">Ch 12 / Memory tier table</span>
| Tier | Capacity (typical 2026 part) | Bandwidth | Latency vs DDR5 | Holds for agents | Cost pressure |
|---|---|---|---|---|---|
| On-package SRAM (LPU-class) | ~500 MB/package (Groq 3 LPU); 4 GB/package (Trainium3SR preview) | ~150 TB/s (Groq LPU, reported via trackers) | Orders of magnitude below DRAM estimate | Decode state for latency-critical loops; whole small models | HBM/SRAM compete for the same advanced packaging (CoWoS) reported |
| HBM4 (per stack) | 24–48 GB per stack (Samsung 24–36 GB 12-high; Micron 36 GB shipping, 48 GB 16-high sampling) | JEDEC baseline ~2 TB/s; vendor parts 2.8–3.3 TB/s per stack | Lower latency than DDR5 for streaming access estimate | Weights + active KV; 288 GB/GPU (Rubin) to 432 GB (MI455X) | ASP forecast +121–122% YoY to $3.70/Gb in 2027; Samsung asking $4.5–4.9/Gb vs HBM3E LTA ~$1.50 reported |
| HBM3E (installed base) | 288 GB/GPU (MI355X-class); up to 36 GB/stack | ~8 TB/s total per 8-stack GPU (computed from AMD's 8 Gb/s × 1,024-bit figures: ~1 TB/s/stack) | Baseline | Current-gen inference GPUs (B200/B300/MI355X) | Share falling 69%→40% of HBM shipments in 2027 per TrendForce reported |
| Host DDR5 (12-channel) | Up to 9 TB per socket system capacity (AMD EPYC family table); 12 ch × 6000–6400 MT/s | 614 GB/s per socket (AMD figure for EPYC 9965); HMC lists 576 GB/s — flag discrepancy | Baseline (this is the reference) | Session state, KV spill, sandbox RAM | 16Gb DDR5 chip $8.70 (Oct 2025) → $48 (Sep 2026), +451% reported |
| LPDDR5X (integrated/XPU) | 128 GB unified (DGX Spark GB10; Strix Halo up to 96 GB GPU-allocatable); Crescent Island 160–480 GB variants reported (sources disagree) | 256–273 GB/s (Strix Halo / DGX Spark) | Lower power per bit than DDR5 RDIMM estimate | Desk-side/edge inference, dev boxes | Capacity-per-watt play while DDR5 contracts tighten estimate |
| CXL-attached DDR4/DDR5 | Up to 9 TB DDR4 / 6 TB DDR5 per Structera X controller; Penguin MemoryAI appliance 11 TB (3 TB DDR5 + up to 8×1 TB CXL AICs) | Structera X: up to 256 GB/s aggregate PCIe 6.0 across 4 hosts; per-host share is a fraction estimate | Adds ~µs-scale software overhead when shared across hosts (3–5 µs/lock measured, SC26) | Pooled KV cache across inference servers | Vendor pitch: KV tier "10× faster than NVMe-based approaches" (Penguin claim, reported) |
| NVMe / SSD | TB-scale per node (e.g., 11.4 TB NVMe instances) | ~14 GB/s per PCIe 5.0 x4 drive (arithmetic); arrays aggregate | 100 µs–ms class estimate | Snapshots, cold KV, audit logs | Cheapest $/GB but slowest resume; DDR4 scarcity even pushes CXL-DDR4 products (Penguin, Dec 2026) reported |
<span class="figure-label">Ch 12 / Bandwidth-capacity chart</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch12-scatter" role="img" aria-label="Log-log scatter of memory capacity versus bandwidth with computed Pareto frontier"></canvas></div>
Log-log scatter: x = capacity (GB), y = bandwidth (TB/s). Points are vendor-reported part figures (tagged in the table above); the dashed "Pareto frontier" line is computed from the plotted points and is an <span class="tag tag-estimate">estimate</span>. Hover a point for its label.

<a id="ch12-pooled"></a>
## Pooled memory: shipping, sampling, and measured reality
2026 is when pooled memory became a purchasable category rather than a demo. Marvell's Structera S 30260 (260-lane CXL 3.0 switch, aggregate bandwidth up to 4 TB/s, rack-level pooling) began sampling in Q3 2026, following the XConn acquisition; Structera X 3406/3506 expanders (18 DDR4 slots up to 9 TB, or 12 DDR5 slots up to 6 TB, four-host sharing over up to 256 GB/s aggregate PCIe 6.0) sample in Q1 2027. Penguin Solutions shipped what it calls the first production-ready CXL KV-cache server (11 TB; compatible with NVIDIA Dynamo). SK hynix demoed second-generation CMM-DDR5 (256 GB, CXL 3.2) and an RDMA-based hybrid memory with XCENA; Montage demonstrated live CXL 3.2 dynamic-capacity-device pooling with 8 GB extent add/release between hosts. <span class="tag tag-reported">reported</span>

The measured reality is more nuanced than the press releases. UT Arlington/Intel researchers presented at SC26 a four-host shared CXL pool test: software-enforced locks cost 3–5 µs per lock (median 3.7 µs uncontended, 132 µs at p95 under contention), one-way cross-host visibility is ~0.94 µs (vs 1.91 µs for a 400 Gb/s RDMA write), a BFS graph benchmark was 35% slower on four hosts than one, while a hash-table workload scaled ~4× throughput. Translation: pooled memory helps embarrassingly-parallel, partitioned workloads (KV caches, per-host allocators) and hurts anything with shared mutable state. <span class="tag tag-reported">reported</span> (research presentation)

A research system (Beluga, arXiv) reportedly cut time-to-first-token 89.6% and raised throughput using KV cache in a commercial CXL switch-based pool — but until a commercial switch ships with confirmed cross-server coherence (CXL 3.0 Back-Invalidate support was unconfirmed on the tested platform), buyers should treat pooled KV as an optimization to benchmark, not a default. <span class="tag tag-reported">reported</span> (research/vendor demo); production readiness <span class="tag tag-unverified">unverified</span>.

<span class="figure-label">Ch 12 / Pooled memory table</span>
| Product / demo | What it does | Status | Relevance |
|---|---|---|---|
| Marvell Structera S 30260 (CXL 3.0 switch) | 260-lane switch, up to 4 TB/s aggregate; rack-level memory pooling across CPUs/GPUs/XPUs | Sampling Q3 2026 reported | The switching layer for pooled KV in GPU racks |
| Marvell Structera X 3406 / 3506 | Expanders: 18 DDR4 slots → up to 9 TB, or 12 DDR5 slots → up to 6 TB; 4-host sharing; PCIe 6.0 x16 host link | Sampling Q1 2027 reported | Capacity tier for KV/snapshot spill; DDR4 scarcity keeps the DDR4 SKU alive (Penguin CXL-8F2W-D4, Dec 2026) |
| Penguin MemoryAI KV cache server | 11 TB CXL-based KV appliance (3 TB DDR5 + up to 8×1 TB CXL AICs); NVIDIA Dynamo compatible | Production-ready per vendor reported | First productized "KV as a tier" for enterprise inference SLAs |
| SK hynix CMM-DDR5 (2nd gen) + XCENA MX1 | 256 GB CXL 3.2 module; MX1 = CXL 3.2 computational memory (PCIe 6.0 dual x8, up to 2 TB DRAM, RISC-V near-data cores for vector search); RDMA hybrid memory with SSD backing | Demos at OCP/FMS 2026; validation ongoing reported | Near-data vector search inside memory could collapse the RAG retrieval hop |
| Montage CXL 3.2 DCD demo | Dynamic capacity device: 8 GB extents added/released between hosts live, no restart; orchestrator + fabric manager | Live demo June 2026 reported | Proves elastic capacity for bursty agent fleets; multi-host extension shown in principle |
| UT Arlington / Intel SC26 study | Measured 4-host shared CXL pool: software lock tax 3–5 µs/lock; BFS 35% slower on 4 hosts; hash table ~4× throughput | Presented SC26 (Nov 2026 coverage) reported | The caution: shared mutable state over CXL is software-coherence-bound today |

<a id="ch12-coherence"></a>
## Coherence: five scopes, five different truths
"Coherent memory" means five different things in an agentic rack, and mixing them up causes most of the disappointing pooling results. Intra-socket coherence is hardware (snooping/directory within a CPU package). Multi-socket coherence is hardware across sockets (Infinity Fabric / UPI). Rack scale-up coherence is the interconnect vendors sell as one address space (NVLink6 260 TB/s per Rubin rack; NVLink-C2C at 1.8 TB/s between Vera CPU and Rubin GPU; Helios claims 1.4 PB/s scale-up). Inter-host CXL coherence is specified (CXL 3.x Back-Invalidate) but was not confirmed available on the tested four-host platform. And federated/RDMA "coherence" is application-level: no hardware coherence at all. <span class="tag tag-reported">reported</span> for the shipped mechanisms; the scope table is design taxonomy.

The federated table below lists the mechanisms that actually move data between agent sessions today, with the measured or vendor-reported cost of each. The pattern: hardware coherence is fast but bounded by the rack; software coherence is unbounded but pays µs-scale taxes per shared object.

<span class="figure-label">Ch 12 / Coherence scope table</span>
| Level | Mechanism | Domain | Caveat |
|---|---|---|---|
| Intra-socket | Hardware cache coherence (snoop/directory) | One CPU package | Not a bottleneck; not what buyers negotiate |
| Multi-socket | Infinity Fabric (AMD) / UPI (Intel) | 2 sockets (EPYC 9965 is 1P/2P) | Numa effects still apply; bandwidth ≠ one socket's local bandwidth |
| Rack scale-up | NVLink6 (260 TB/s/rack), NVLink-C2C (1.8 TB/s Vera↔Rubin), Helios 1.4 PB/s scale-up; NVLink Fusion opening NVLink to third parties | One rack / scale-up domain | Vendor-defined address space; cross-vendor scale-up is roadmap, not shipping unverified |
| Inter-host CXL | CXL 3.x Back-Invalidate (specified); software locks where unsupported | Rack-scale pool (4 hosts measured) | SC26 measurement: no cross-host coherence/atomics on the tested platform; software lock tax 3–5 µs reported |
| Federated / RDMA | RDMA writes, message passing, app-level consistency | Cross-region | No hardware coherence; 1.91 µs per 400 Gb/s RDMA write in the SC26 setup reported |
<span class="figure-label">Ch 12 / Federated coherence table</span>
| Mechanism | How it works | Why it fits agents |
|---|---|---|
| Software locks over CXL pool | Lamport-style fast mutex built from plain reads/writes; writers publish, readers invalidate | Works on today's hardware; pays 3.7 µs median / 132 µs p95 per lock — fine for partitioned KV, bad for shared mutable state |
| RDMA shared memory | Hosts exchange pointers over RDMA (SK hynix + XCENA tuning this path) | 1.91 µs/write at 400 Gb/s; avoids CXL lock tax for bulk transfers; no coherence, so protocol discipline is on the app |
| Shared KV cache via CXL pool | One KV store, many inference servers (XCENA MX1 demo; Beluga research: TTFT −89.6%) | Directly attacks the duplicate-KV-per-session problem; production coherence unconfirmed unverified |
| Dynamic capacity device (DCD) | Orchestrator adds/releases 8 GB extents between hosts live (Montage demo) | Matches bursty swarm concurrency: give memory to the session that needs it now |
| Near-data processing | RISC-V vector cores inside the memory controller run filters/searches in place (MX1) | Collapses the RAG retrieval hop; figures not yet published unverified |

<a id="ch12-unified"></a>
## Unified memory and the coherence cards
Unified memory collapses the tier question at desk-side scale: DGX Spark (GB10) offers 128 GB unified LPDDR5X at 273 GB/s in a 240 W box; AMD's Strix Halo (Ryzen AI Max+ 395) offers 128 GB at 256 GB/s with up to 96 GB GPU-allocatable, at $3,999 for AMD's "Ryzen AI Halo" desktop. These are development/edge devices, not rack replacements — but they define the portability target for agents that must run everywhere from desk to datacenter. <span class="tag tag-reported">reported</span> (vendor/third-party spec pages)

The coherence and unified-memory cards below link the scopes to the prose above; click or focus each card for the detail-bar explanation.

<span class="figure-label">Ch 12 / Coherence &amp; unified memory infographic</span>
<div class="cards">
<div class="card" tabindex="0" data-detail="Intra/multi-socket coherence is solved hardware (snooping, Infinity Fabric/UPI). EPYC 9965 is 1P/2P SP5; Clearwater Forest is LGA 7529. Do not spend negotiation capital here. [reported specs; judgment = estimate]">### Socket coherence <span class="tag tag-reported">reported</span>Hardware, solved — not a buying criterion
</div>
<div class="card" tabindex="0" data-detail="Rack scale-up: NVLink6 260 TB/s/rack, NVLink-C2C 1.8 TB/s, Helios 1.4 PB/s. This is where 'one big GPU' marketing lives; the address space is vendor-defined and does not cross vendors today. [reported figures; cross-vendor = unverified]">### Rack scale-up domain <span class="tag tag-reported">reported</span>260 TB/s – 1.4 PB/s — vendor-defined, rack-bounded
</div>
<div class="card" tabindex="0" data-detail="Pooled CXL: capacity without local bandwidth. Measured software tax on shared pools: 3–5 µs/lock (SC26). Use for partitioned KV, not shared mutable state, until Back-Invalidate support is confirmed. [reported measurements]">### Pooled CXL memory <span class="tag tag-reported">reported</span>Capacity tier with a measured software tax
</div>
<div class="card" tabindex="0" data-detail="Unified memory workstations: DGX Spark 128 GB @ 273 GB/s, 240 W; Strix Halo 128 GB @ 256 GB/s, up to 96 GB GPU-allocatable, $3,999 desktop. The portability target for dev → edge → rack. [reported third-party spec pages]">### Unified-memory boxes <span class="tag tag-reported">reported</span>128 GB class, 240–273 GB/s — dev/edge, not racks
</div>
<div class="card" tabindex="0" data-detail="KV path strategy: HBM → host DRAM → CXL pool → NVMe, with Dynamo-style KV-aware routing keeping cache affinity (Ch 13/Ch 20). Tier deliberately; the tier you skip becomes your TTFT. [architecture judgment = estimate; Dynamo behavior reported]">### KV path across tiers <span class="tag tag-estimate">estimate</span>HBM → DRAM → CXL → NVMe; route by cache affinity
</div>
</div>
<span class="figure-label">Ch 12 / Takeaways</span>
<div style="border:2px solid var(--accent);border-radius:10px;padding:12px 16px;margin:1em 0">
<strong>Ch 12 takeaways</strong>

- HBM4 doubles the interface (2,048-bit, JEDEC JESD270-4) and vendors ship 2.8–3.3 TB/s per stack, but supply drives spec downgrades (MI450X 288 GB vs MI455X 432 GB) and makes KV offload a product category. <span class="tag tag-reported">reported</span>
- Pooled CXL memory is now samplable/purchasable (Marvell Structera, Penguin 11 TB KV server, SK hynix CMM-DDR5), but the SC26 measurement shows shared mutable state pays 3–5 µs per software lock — pool partitioned KV, not shared state. <span class="tag tag-reported">reported</span>
- "Coherence" spans five scopes with five different cost models; only the rack scale-up domain (NVLink6 260 TB/s, Helios 1.4 PB/s) approaches memory-like behavior, and it is vendor-bounded. <span class="tag tag-reported">reported</span> figures; scope taxonomy is judgment.

</div>

Sources for this chapter (accessed 2026-12-08): JEDEC JESD270-4 HBM4 standard announcement (April 2025, via industry press); Samsung Semiconductor newsroom HBM4 release (2026-02-12); SK hynix newsroom (2025-09-12) and Q2 2026 call coverage; Micron HBM4 product page; aquanode.io HBM3E-vs-HBM4 comparison (2026-10-08); Marvell Structera press (2026-03-17) and StorageReview OCP coverage (2026-10-13); Penguin Solutions MemoryAI release (2026-03-16) and CXL DDR4 module release (2026-12-07); Tom's Hardware UT Arlington/Intel SC26 CXL study (2026-11-24); Montage Technology DCD demo blog (2026-06-22); StorageReview XCENA MX1 / SK hynix OCP coverage; research notes files (snapshots 2026-12-06).

<div class="takeaways"><strong>Takeaways — Ch 12</strong>

- A single agentic session touches several memory tiers, from accelerator memory for weights and active KV to host memory, pooled memory, and snapshot storage.
- Pooled memory is moving from sampling toward purchasable systems, but shared mutable state carries a coherence and locking cost.
- Coherence guarantees differ by scope, so unified-memory marketing should not be read as identical behaviour across local, pooled, and remote access.
- Supply pressure on premium memory is what turns KV offload into a product category, and routing should favour cache affinity across the latency hierarchy.
</div>
;</section>
<section class="chapter" id="ch13">
