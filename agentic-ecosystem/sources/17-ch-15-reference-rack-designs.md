# Ch 17 — Reference rack designs

This chapter assembles six reference rack designs (A–F) plus the host-platform options buyers actually weigh: server CPUs, custom accelerators, Intel on-chip engines, and unified-memory workstations. The designs are deliberately heterogeneous: no single rack fits every workload, and the honest read-across is that *the rack is a systems decision* — power envelope, memory tier, and isolation model co-determine what an agent fleet can afford. Every specification below is tagged <span class="tag tag-reported">reported</span> (vendor/press claim), <span class="tag tag-estimate">estimate</span> (planning arithmetic or judgment), or <span class="tag tag-unverified">unverified</span> (single-source or could not confirm). All planning arithmetic in this chapter is marked <span class="tag tag-estimate">estimate</span>; none of it is measured.

## Design A — dense inference / reasoning rack (today's air-cooled baseline)
Design A is the rack most operators can actually buy today: an air-cooled 42U buildout of current-generation 8-GPU nodes targeted at inference and reasoning-model serving, where long chain-of-thought sessions make memory bandwidth and KV capacity the binding constraints rather than raw FLOPS. The anchor for the power budget is the reported Hopper-era figure of roughly 30–40 kW per 8-GPU rack (research notes, sources accessed 2026-12-06); current 8-GPU nodes push higher, so we plan 45–70 kW per rack as an <span class="tag tag-estimate">estimate</span> range and treat anything above ~40 kW as a facility conversation, not a rack conversation (see Ch 16 for the cooling checklist).

The design principle is density per watt at the node boundary: 4–6 air-cooled 8-GPU nodes per 42U, each node exposing 8 accelerators over a scale-up fabric inside the node and Ethernet/InfiniBand scale-out between nodes. Reasoning models change the memory math: long generations inflate KV caches, which is exactly the pressure TrendForce describes as driving "HBM downgrade → KV-cache offload" behaviour (reported, research notes). A Design A rack therefore budgets host DRAM deliberately — 1–2 TB per node as an <span class="tag tag-estimate">estimate</span> — so KV offload tiers (host DRAM → NVMe) have somewhere to land when accelerator HBM is the scarce resource.

Design A is also the fallback design: if power delivery slips (the grid queue reality documented in Ch 12 — ERCOT realization rates of roughly 7% of requested load, reported), an air-cooled Design A rack is the one that can be squeezed into legacy colocation while liquid-cooled designs wait. Its weakness is ceiling: it cannot absorb the 150 kW+ class racks of Designs B and F, and its per-token economics lose to purpose-built racks at sustained scale.

<span class="figure-label">Ch 17 / Design A table — inference/reasoning rack reference specs</span>
| Dimension | Reference spec (planning) | Basis / confidence |
|---|---|---|
| Compute | 4–6 × 8-GPU air-cooled nodes per 42U (32–48 accelerators/rack) | estimate — template sized to air-cooled node power classes |
| Rack IT power | 45–70 kW planned; Hopper-era 8-GPU racks reported ~30–40 kW | reported anchor + estimate uplift |
| Cooling | Air only; hot-aisle/cold-aisle containment; rear-door heat exchange optional | estimate — standard facility practice |
| Memory (node) | 1–2 TB host DDR5 per 8-GPU node for KV offload tiers; accelerator HBM per current-gen parts (e.g., Rubin GPU reported 288 GB HBM4, techpowerup.com/350947) | estimate sizing; HBM figure reported |
| Network | Scale-up inside node; 200–400 Gb/s-class scale-out per node for KV/session traffic; front-end 25–100 Gb/s for API + sandbox traffic | estimate — see Ch 15 flow diagrams |
| Storage | NVMe scratch for KV spill and sandbox images; capacity sized to ~2× concurrent session footprint | estimate |
| Confidence | Medium — every number is a planning template, not a vendor SKU | estimate |

## Design B — NVIDIA Vera Rubin NVL144 (2027 planning rack)
Design B is the rack to plan *for*, not yet to buy at scale: NVIDIA's Vera Rubin NVL144 system is reported to enter volume production in 2026, pairing 144 Rubin GPUs with HBM4, 88-core Vera CPUs, ConnectX-9 NICs, and NVLink6; NVIDIA-quoted figures are ~3.6 EF FP4 inference / 1.2 EF FP8 training per rack, described as roughly 3.3× a GB300 NVL72 (datacenterdynamics.com, accessed 2026-12-08, <span class="tag tag-reported">reported</span>). Per-GPU, the Rubin die is reported at 288 GB HBM4 in 12-high stacks with up to 22 TB/s peak bandwidth per GPU — about 2.8× HBM3E (techpowerup.com/350947, accessed 2026-12-08, <span class="tag tag-reported">reported</span>). That 288 GB × 144 ≈ 41.5 TB of HBM4 per rack is the number that matters for agent KV capacity planning (arithmetic: <span class="tag tag-estimate">estimate</span>).

Power and cooling are the planning hazard. Research notes (sources accessed 2026-12-06) record Vera Rubin NVL72-class profiles at 156/187/227 kW across MaxLPS/Max-Q/Max-P profiles, with per-GPU guidance of ~1,800 W (Max-Q) to ~2,300 W (Max-P), and Rubin NVL72 described as 100% liquid-cooled at 45 °C warm-water inlet (research notes; <span class="tag tag-reported">reported</span> as press/vendor figures). Facility teams should treat 150–230 kW per rack as the planning envelope and confirm the exact profile with the vendor before committing floor space; anything beyond that is <span class="tag tag-unverified">unverified</span> until NVIDIA publishes final per-SKU TDPs.

Two caveats belong on every slide that cites Design B. First, social/single-source claims of a Rubin spec cut (HBM4 pin rates dropping from 11.7 to 9.6 Gbps) circulated but could not be confirmed against NVIDIA documentation — tag <span class="tag tag-unverified">unverified</span> and do not underwrite a purchase on them. Second, the Rubin CPX part was reportedly pulled from the March 2026 roadmap, and an unconfirmed September 2026 report describes a 168 GB HBM4 redesign targeting Q1 2027 (spheron.network) — <span class="tag tag-unverified">unverified</span>. Plan capacity around the confirmed NVL144 shape; treat CPX-derived capacity claims as contingent.

<span class="figure-label">Ch 17 / Design B figure — Vera Rubin NVL144 planning card</span>
<div class="cards">
  <div class="card" data-detail="Reported: volume production 2026; 144 Rubin GPUs w/ HBM4 + 88-core Vera CPUs + ConnectX-9 + NVLink6; ~3.6 EF FP4 inference / 1.2 EF FP8 training per rack; ~3.3x GB300 NVL72 (<a href='https://www.datacenterdynamics.com'>datacenterdynamics.com</a>, accessed 2026-12-08).">### Design B — headline <span class="tag tag-reported">reported</span>144 Rubin GPUs/rack · ~3.6 EF FP4 · ~1.2 EF FP8 · ~3.3× GB300 NVL72 · volume production 2026. Source: datacenterdynamics.com (2026-12-08).
</div>
  <div class="card" data-detail="Reported: Rubin GPU die carries 288 GB HBM4 via 12-high stacks, up to 22 TB/s peak per GPU, ~2.8x HBM3E (<a href='https://techpowerup.com/350947'>techpowerup.com/350947</a>, accessed 2026-12-08). Rack HBM total 288 GB x 144 = ~41.5 TB is planning arithmetic (estimate).">### Design B — memory tier <span class="tag tag-reported">reported</span>288 GB HBM4/GPU · up to 22 TB/s/GPU · ~41.5 TB HBM4/rack (arithmetic <span class="tag tag-estimate">estimate</span>). Source: techpowerup.com/350947.
</div>
  <div class="card" data-detail="Reported profiles 156/187/227 kW (MaxLPS/Max-Q/Max-P) per research notes (accessed 2026-12-06); 100% liquid, 45C warm-water inlet. Per-GPU guidance 1,800-2,300 W. Final per-SKU TDPs not yet public — treat envelope as provisional.">### Design B — power envelope <span class="tag tag-reported">reported</span> / <span class="tag tag-unverified">unverified</span>Plan 156–227 kW/rack · liquid-only · confirm profile before floor-space commitment.
</div>
  <div class="card" data-detail="Unverified: social claims of HBM4 pin-rate cut (11.7 to 9.6 Gbps) are single-source; Rubin CPX reportedly pulled from March 2026 roadmap; unconfirmed Sept 2026 report of 168 GB HBM4 redesign targeting Q1 2027 (spheron.network). Do not underwrite purchases on these.">### Design B — caveats <span class="tag tag-unverified">unverified</span>Spec-cut rumors unconfirmed · CPX roadmap slip · 168 GB redesign report unconfirmed.
</div>
</div>

## Design C — CPU sandbox warm-pool rack (Arm or dense x86)
Design C is the rack agents actually live in between model calls: a pool of short-lived execution sandboxes (code execution, browser automation, tool calls) where the dominant cost is idle capacity held against bursty demand. The isolation and snapshot mechanics that make warm pools cheap are covered in Ch 19; the rack consequence is that Design C is a *CPU and memory* design, not a GPU design, and its economics improve dramatically when sandboxes resume from snapshot in milliseconds instead of cold-booting.

Two credible host options anchor the design. On Arm, AWS Graviton5 is reported at 192 cores per socket with a 5× larger L3 cache (180 MB reported), DDR5-8800, and PCIe Gen6, shipping in M9g/C9g/R9g EC2 families (builder.aws.com, aws.amazon.com blogs, tomshardware/theregister coverage, accessed 2026-12-08, <span class="tag tag-reported">reported</span>); Arm-based server CPUs are taking a "much larger share" per TrendForce (research notes, <span class="tag tag-reported">reported</span>). On dense x86, the choice is between AMD EPYC 9965 (192 cores/384 threads, 500 W, 12-channel DDR5-6000/6400 — reported on amd.com and Phoronix) and Intel Xeon 6+ Clearwater Forest (up to 288 E-cores, detailed in Design E). Planning arithmetic: a 2-socket 9965 node presents 384 cores; at ~4 vCPU + 4 GB per sandbox as a planning unit, that is ~96 sandboxes per node on vCPU grounds, or ~250–280 per node if memory is the binding constraint and vCPUs are oversubscribed 2–3:1 (both <span class="tag tag-estimate">estimate</span>; oversubscription ratio is a policy knob, not a fact).

The warm-pool pattern changes the sizing question from "how many sandboxes peak concurrently" to "how fast can the pool rehydrate." A pool that keeps 20–30% spare warm capacity (estimate) absorbs bursts that would otherwise require cold provisioning measured in seconds-to-minutes; the snapshot/restore machinery (Ch 19) is what converts idle cores from waste into burst headroom. Design C racks are typically air-cooled, 15–30 kW per rack (estimate), and are the cheapest place in the fleet to buy resilience — which is why Ch 19's isolation-tier table matters more here than anywhere else.

<span class="figure-label">Ch 17 / Design C figure — warm microVM pool card</span>
<div class="cards">
  <div class="card" data-detail="Arm host option: Graviton5 reported 192 cores/socket, 180 MB L3 (5x prior gen), DDR5-8800, PCIe Gen6; M9g/C9g/R9g instances. Source: <a href='https://builder.aws.com'>builder.aws.com</a>, <a href='https://aws.amazon.com'>aws.amazon.com</a>, tomshardware/theregister (accessed 2026-12-08).">### Design C — Arm host <span class="tag tag-reported">reported</span>Graviton5: 192 cores · 180 MB L3 · DDR5-8800 · PCIe Gen6 · best $/sandbox when EC2-native.
</div>
  <div class="card" data-detail="Dense x86 option: EPYC 9965 = 192C/384T, 500 W, 12ch DDR5-6000/6400, 384 MB L3 (<a href='https://amd.com'>amd.com</a>, Phoronix); Xeon 6+ Clearwater Forest = up to 288 E-cores, 450 W flagship, DDR5-8000 (<a href='https://techpowerup.com/346941'>techpowerup.com/346941</a>, servethehome). See Design E for the full comparison.">### Design C — dense x86 host <span class="tag tag-reported">reported</span>EPYC 9965: 192C/384T · 500 W · or Clearwater Forest: up to 288 E-cores · 450 W.
</div>
  <div class="card" data-detail="Estimate: 2x192-core node = 384 cores; at 4 vCPU/4 GB per sandbox that is ~96 sandboxes/node on vCPU grounds, ~250-280/node if memory-bound with 2-3:1 vCPU oversubscription. Per rack (16 nodes): ~1,500-4,500 sandboxes. All arithmetic estimate-tagged.">### Design C — pool sizing <span class="tag tag-estimate">estimate</span>~96–280 sandboxes/node at 4 GB units · oversubscription is a policy knob · size to burst, not peak.
</div>
  <div class="card" data-detail="Estimate: air-cooled 15-30 kW/rack; warm pool of 20-30% spare capacity converts idle cores into burst headroom; snapshot/restore mechanics in Ch 19 determine whether cold-boot (seconds-minutes) or warm-resume (ms) applies.">### Design C — economics <span class="tag tag-estimate">estimate</span>15–30 kW/rack air-cooled · warm pool beats cold boot · cheapest resilience in the fleet.
</div>
</div>

## Design D — regulated, air-cooled enterprise rack
Design D exists for the large population of buyers who cannot or will not run liquid-cooled 150 kW racks: regulated enterprises (finance, healthcare, government-adjacent) that need agent workloads to satisfy residency, audit, and sector rules (Ch 7) inside facilities they control or lease from colocation providers with conservative power budgets. The defining constraint is not performance but *permission*: air-only cooling, existing facility power (commonly 8–20 kW per rack in legacy colocation — <span class="tag tag-estimate">estimate</span> based on typical enterprise contracts), and data-residency boundaries that may forbid moving KV state across regions.

The compute posture is CPU-first with optional small GPU nodes: Design D leans on the Design C warm-pool pattern (sandboxes at ~4 GB units), uses CPU inference or small accelerator nodes for serving, and treats the network as a compliance surface — front-end traffic terminates through inspection/gateway layers, and audit trails are a first-class output, not an afterthought (Ch 19's orchestration flow shows where audit hooks attach). Storage is sized for retention policies rather than throughput: NVMe for hot session state, object storage for audit archives, with encryption keys held in the customer's KMS/HSM boundary (estimate-tagged design pattern).

What Design D sacrifices is ceiling and cost-per-token at scale. It will not train frontier models and will rarely win a throughput bake-off against Designs A/B/F. What it buys is deployability *now*: no facility retrofit, no 26-month interconnection queue (Ch 12's ERCOT/PJM reality), and a compliance story that legal reviewers can sign. For many enterprises the correct 2026–2027 posture is Design D for regulated workloads plus rented capacity (Ch 22's managed stack) for everything elastic — not a single purist architecture.

<span class="figure-label">Ch 17 / Design D figure — regulated enterprise rack card</span>
<div class="cards">
  <div class="card" data-detail="Constraint hierarchy: permission > power > performance. Air-only cooling, 8-20 kW/rack legacy colocation budgets (estimate), residency rules may pin KV/state in-region (Ch 7).">### Design D — constraints <span class="tag tag-estimate">estimate</span>Air-only · 8–20 kW/rack typical legacy colocation · residency pins state in-region.
</div>
  <div class="card" data-detail="Compute posture: CPU-first warm sandbox pool (Design C pattern), optional small GPU nodes, CPU inference for low-QPS serving; all sizing is planning arithmetic (estimate).">### Design D — compute <span class="tag tag-estimate">estimate</span>CPU-first sandboxes @ ~4 GB units · small accelerator nodes optional · audit trail first-class.
</div>
  <div class="card" data-detail="Trade-off: sacrifices throughput ceiling and $/token at scale; buys deployability without facility retrofit and without interconnection-queue exposure (ERCOT realization ~7% of requested load, reported per research notes).">### Design D — trade-off <span class="tag tag-estimate">estimate</span>Lower ceiling · no retrofit · no grid-queue exposure · signable by legal review.
</div>
</div>

## Design E — hybrid perf/density CPU rack: 16×1U in 42U, air-cooled
Design E is the chapter's centerpiece CPU design and the one buyers should interrogate hardest: an air-cooled 42U rack holding 16 × 1U dual-socket nodes, planned against two concrete 2026 options — **Intel Xeon 6+ "Clearwater Forest"** (reported: up to 288 Darkmont E-cores per socket on Intel 18A, no SMT, no AVX-512 on these parts, flagship 6990E+ at 450 W TDP with 576 MB L3 and DDR5-8000 support; sources: techpowerup.com/346941, servethehome.com, etontechnology.com, accessed 2026-12-08, <span class="tag tag-reported">reported</span>) versus **AMD EPYC 9965 "Turin Dense"** (reported: 192 cores/384 threads, 2.25 GHz base, 3.7 GHz max boost, 384 MB L3, 12-channel DDR5-6000/6400, 500 W default TDP, 128 lanes PCIe Gen5; sources: amd.com product page, Phoronix review, SPEC result, accessed 2026-12-08, <span class="tag tag-reported">reported</span>). The rack is deliberately generalized: the same 1U/42U chassis, power, and cooling plan works with either socket, so the vendor decision is deferred to the point of purchase rather than baked into the facility.

The shared memory layout is the design's lever. Each node is 2-socket; each CPU brings 12 memory channels, so a node has 24 channels. A planning configuration of 24 × 64 GB DIMMs per node yields ~1.5 TB raw per node; after hypervisor/OS overhead (~15% as a planning haircut, <span class="tag tag-estimate">estimate</span>) that is ~1.25 TB usable. At the ~4 GB sandbox unit used throughout this book, one node holds roughly 300 concurrent sandboxes on memory grounds alone (arithmetic: 1,250 GB ÷ 4 GB ≈ 312; <span class="tag tag-estimate">estimate</span>), and a full 16-node rack roughly 4,800–5,000 (estimate). Whether memory or vCPUs bind first depends on the oversubscription policy: Clearwater Forest's 576 E-cores per 2U node (no SMT) gives ~1.6 GB of RAM per hardware thread at 1.5 TB, while the 9965's 384 threads give ~3.9 GB per thread — the Intel option is thread-rich per GB, the AMD option SMT-balanced. Both are planning figures; real capacity depends on sandbox image size, page sharing (KSM-style dedup can multiply effective density, <span class="tag tag-estimate">estimate</span>), and NUMA policy.

Power planning for Design E is refreshingly mundane, which is the point: 16 nodes × 2 sockets × 450 W (Intel flagship) = 14.4 kW of CPU alone; with the 500 W AMD part, 16 kW. Node-level totals (DIMMs, fans, PSU losses, NICs) land around 1.1–1.4 kW per node, so the rack lands at ~18–23 kW IT with overhead included (all <span class="tag tag-estimate">estimate</span> arithmetic from the reported TDPs above). That fits standard air-cooled colocation and avoids the CDU/plumbing conversation entirely — Design E is the design that scales with *existing* facilities, at the cost of leaving GPU-class throughput on the table for serving workloads.

<span class="figure-label">Ch 17 / Design E per-option spec table</span>
| Dimension | Intel Xeon 6+ Clearwater Forest option | AMD EPYC 9965 Turin Dense option |
|---|---|---|
| Core model | Up to 288 Darkmont E-cores/socket, Intel 18A; E-core-only, no SMT, no AVX-512 on these parts reported (techpowerup.com/346941) | 192 cores / 384 threads (SMT2), Zen 5c; 2.25 GHz base, 3.7 GHz max boost reported (amd.com) |
| Rack compute (16 nodes × 2 sockets) | 9,216 E-cores/rack (arithmetic estimate) | 6,144 cores / 12,288 threads/rack (arithmetic estimate) |
| Socket power | 450 W flagship TDP (6990E+; lower-profile 330 W parts exist) reported (dartpanel/etontechnology summaries) | 500 W default, cTDP 450–500 W reported (amd.com/Phoronix/SPEC) |
| Rack IT power (CPU + node overhead) | ~18–23 kW/rack estimate (14.4 kW CPU + node overhead) | ~18–23 kW/rack estimate (16 kW CPU + node overhead) |
| Memory / bandwidth | DDR5-8000 support reported; up to 1.5 TB RDIMM per system class (Wikipedia/servethehome) reported; 12ch/socket → ~768 GB/s/socket at 8000 MT/s (estimate arithmetic) | 12-channel DDR5-6000/6400; ~576 GB/s/socket at 6000 reported (hmc-tech/phoronix) |
| Shared memory layout (per node) | 24 channels/node; 24×64 GB = ~1.5 TB raw, ~1.25 TB usable after ~15% planning haircut (estimate) → ~300 sandboxes/node at 4 GB units; ~4,800–5,000/rack (estimate) |
| Cooling | Air-cooled 42U; standard containment; no CDU required estimate (envelope fits typical air-cooled colocation) |
| Upgrade path | Clearwater Forest → Diamond Rapids P-core parts (teased for 2027; techspot coverage) on the same Xeon 6 platform class reported/unverified (2027 timing not contractual) | Turin SP5 → AMD "Venice" EPYC (reported up to 256 cores in Helios materials, rocm.blogs.amd.com) — socket/platform continuity for Venice unconfirmed unverified |
<span class="figure-label">Ch 17 / Design E Intel vs AMD pros-cons table</span>
| Dimension | Intel Xeon 6+ Clearwater Forest | AMD EPYC 9965 Turin Dense |
|---|---|---|
| Core model | Up to 288 E-cores/socket (Darkmont, Intel 18A), no SMT, no AVX-512 on these parts — maximum threads-per-watt for E-core-friendly workloads | 192 cores / 384 threads (Zen 5c), SMT2, AVX-512 capable — balanced per-core performance with dense count |
| Rack compute (16×2U... 16×1U nodes) | 9,216 cores/rack estimate | 6,144 cores / 12,288 threads/rack estimate |
| Socket / rack power | 450 W flagship TDP → ~18–23 kW/rack estimate | 500 W default TDP → ~18–23 kW/rack estimate (CPU-only 16 kW vs 14.4 kW) |
| Memory / bandwidth | DDR5-8000 reported support; higher theoretical per-socket bandwidth at 12ch×8000 (~768 GB/s, estimate) | 12ch DDR5-6000/6400 (~576 GB/s reported); SMT gives more parallelism per GB of RAM |
| Platform / features | Intel 18A process headline; QAT/IAA/DSA/AMX on-die engines (table below); Xeon 6 platform continuity toward Diamond Rapids | SP5 ecosystem maturity; 128 lanes PCIe Gen5 per socket; Turin→Venice roadmap (Venice reported up to 256 cores in Helios materials) |
| Pros | Thread count per rack; E-core density; Intel engine offloads (compression/analytics/copy) can free cores for sandboxes; 18A efficiency story | SMT threads for sandbox oversubscription; AVX-512 for CPU inference; large L3-per-core balance; shipped 192C parts with SPEC-published results |
| Cons / risks | No SMT and no AVX-512 on these SKUs limits some inference paths; 2027 Diamond Rapids timing unverified; new-process ramp risk | Higher socket TDP (500 W); fewer cores/socket than CWF; Venice socket continuity unconfirmed unverified |
| Planning read-across | Choose CWF when sandbox count per rack and per-watt thread density dominate (Design C/E pools), or when QAT/IAA offload materially removes work from general cores | Choose 9965 when per-sandbox single-thread performance, AVX-512 CPU inference, or SMT-balanced oversubscription dominate; safest shipped-spec choice today |
<div class="chart-wrap" style="height:320px">
<span class="figure-label">Ch 17 / Design E density chart — cores &amp; threads per rack (planning arithmetic)</span>
<canvas id="ch15-density-chart" role="img" aria-label="Bar chart of cores and threads per Design E rack for Intel and AMD options"></canvas>
</div>

## Design F — AMD Helios (MI455X) rack
Design F is AMD's direct answer to the NVL-class rack: the Helios platform, launched 2026-07-23 at AMD's Advancing AI event, organizes 72 × Instinct MI455X GPUs plus 18 AMD EPYC "Venice" processors (each reported up to 256 cores) into a single rackscale domain with up to 31 TB of HBM4 per rack (≈432 GB per GPU — arithmetic cross-checks against AMD's rack figure: 72 × 432 GB ≈ 31.1 TB). AMD-quoted compute is up to 2.9 EF FP4 / 1.4 EF FP8 (OCP MXFP4/MXFP8) per rack, with memory bandwidth quoted at up to ~1.7 PB/s rack-aggregate — consistent with the 23.3 TB/s per-GPU figure circulating in press coverage (sources: amd.com Helios pages/PDFs, rocm.blogs.amd.com, nand-research, fierce-network, blofin; accessed 2026-12-08, <span class="tag tag-reported">reported</span>). Networking is Pensando-powered across front-end, scale-up (reported 260 TB/s scale-up domain, UALink-over-Ethernet), and scale-out (reported up to 43 TB/s aggregate per rack).

Shipments reportedly began end of Q3 2026, and the commitment stack is the story: OpenAI 6 GW, Meta 6 GW, and Anthropic at ≤2 GW are the publicly cited anchors (amd.com newsroom and press coverage, <span class="tag tag-reported">reported</span>). The skeptical counterweight is equally public: ainvest.com commentary characterizes the order book as "thinner than it looks" — a useful reminder that GW commitments are multi-year, contingent, and not the same as energized capacity (Ch 12's queue-realization data makes the same point at the grid level). Buyers should treat Helios availability as real-but-allocated: lead times and configuration flexibility are the practical constraint in 2026–2027, not existence.

Two fields in any Helios comparison must stay separated. *Reported*: the rack shape (72 GPUs + 18 CPUs), 31 TB HBM4, 2.9/1.4 EF, Pensando networking, Q3-2026 shipment start, and the GW commitments. *Unverified / not officially published*: total rack IT power draw (AMD materials emphasize compute and memory figures; no authoritative per-rack kW was confirmed in this snapshot — any kW figure you see is <span class="tag tag-unverified">unverified</span> until AMD publishes it), the MI450X 288 GB HBM4 spec-cut variant (reported only via TrendForce report titles in research notes), and Venice socket/platform continuity beyond the Helios announcement. Design F is the design to bake-off against Design B, not to assume about.

<span class="figure-label">Ch 17 / Design F table — AMD Helios MI455X, reported vs unverified</span>
| Field | Reported reported | Unverified / contingent unverified |
|---|---|---|
| Rack shape | 72 × MI455X + 18 × Venice EPYC (Venice reported up to 256 cores each); 18 × 4-GPU compute trays (amd.com, rocm.blogs.amd.com) | — |
| Memory | Up to 31 TB HBM4/rack (≈432 GB/GPU by arithmetic); up to 36 TB DDR5 per rack (rocm.blogs.amd.com) | MI450X 288 GB spec-cut variant appears only in TrendForce report titles (research notes) |
| Bandwidth | Up to ~1.7 PB/s memory bandwidth rack-aggregate; 23.3 TB/s per-GPU figure in press coverage; up to 43 TB/s scale-out aggregate; 260 TB/s scale-up domain (amd.com PDFs, rocm blogs) | Per-GPU 19.6 vs 23.3 TB/s figures differ across AMD documents — reconcile before citing either per-GPU |
| Compute | Up to 2.9 EF FP4 / 1.4 EF FP8 (OCP MXFP4/MXFP8) per rack (amd.com) | Sustained vs peak utilization in real agent workloads is unmeasured here |
| Networking | Pensando front-end; UALink-over-Ethernet scale-up; scale-out per AMD materials | — |
| Power / cooling | — | No authoritative per-rack kW confirmed in this snapshot; treat any kW figure as unverified until AMD publishes |
| Availability | Launched 2026-07-23 (Advancing AI); shipments reportedly began end of Q3 2026; OpenAI 6 GW + Meta 6 GW + Anthropic ≤2 GW commitments cited | ainvest.com: "order book thinner than it looks" — commitments are multi-year/contingent; allocation and lead times are the real constraint |

## CPU comparison — agentic rack host options
The CPU table below collapses the host-platform choice into comparable dimensions. Three caveats apply throughout: (1) core counts are per socket unless stated; (2) "threads" matters differently per architecture — SMT2 x86 threads are not equivalent to E-core-only or Neoverse cores for sandbox density; (3) roadmap parts (Venice, Diamond Rapids) are planning inputs, not purchase targets. The agentic-rack read-across column is judgment (<span class="tag tag-estimate">estimate</span>), not vendor fact.

<span class="figure-label">Ch 17 / CPU comparison table</span>
| CPU | Cores / threads | Memory | Power | Distinguishing features | Agentic-rack read-across |
|---|---|---|---|---|---|
| Intel Xeon 6+ Clearwater Forest (6990E+ class) | Up to 288 E-cores / no SMT reported | DDR5-8000 reported; up to 1.5 TB RDIMM class reported | 450 W flagship TDP reported | 576 MB L3; Intel 18A; QAT/IAA/DSA/AMX engines; no AVX-512 on these SKUs | Max sandbox threads/rack; offload engines free cores; E-core density suits warm-pool Design C/E |
| AMD EPYC 9965 (Turin Dense) | 192 / 384 reported | 12ch DDR5-6000/6400, ~576 GB/s/socket reported | 500 W default (cTDP 450–500) reported | SMT2; AVX-512; 128 lanes PCIe Gen5; SPEC-published 2P results | Safest shipped dense-x86 choice; SMT balances sandbox oversubscription; AVX-512 helps CPU inference |
| AWS Graviton5 | 192 reported | DDR5-8800; 12 memory controllers reported | not publicly confirmed in this snapshot unverified | 180 MB L3 (5× prior gen); PCIe Gen6; Neoverse V3 blocks; M9g/C9g/R9g instances | Cloud-native Design C pools; Arm ecosystem maturity is the TrendForce "larger share" story |
| NVIDIA Vera CPU (NVL144 host) | 88 cores reported (datacenterdynamics.com) | HBM4 ecosystem around Rubin GPUs; host DDR details not confirmed here unverified | part of 156–227 kW rack envelope (research notes) | Co-designed with Rubin GPUs, ConnectX-9, NVLink6 | Host CPU for Design B racks; not a standalone purchase decision in 2026 |
| AMD "Venice" EPYC (roadmap) | Up to 256 cores reported in Helios materials reported | — | — | Helios rack host; 18 per rack | Planning input for 2027; socket continuity unconfirmed unverified |

## Custom accelerators — TPU / Trainium / Maia / MTIA
Custom silicon changes the rack conversation by fixing the interconnect and the pricing model at the same time. Google's TPU Ironwood (7th generation) is the most completely documented: reported 192 GiB HBM at ~7.37 TB/s per chip, four 256×256 MXU arrays for BF16 (scaled from two 128×128 arrays in TPU v2 — IEEE Micro paper, arXiv 2606.15870), 2 TensorCores and 4 SparseCores per chip, 6 ICI links at 200 GB/s, dual-chiplet design, and pods reported up to 9,216 chips (~1,769 TB HBM/pod by arithmetic; two liquid-cooled configurations at 256 and 9,216 chips per datacenterdynamics). Published pricing is unusually transparent: $12.00/chip-hour on-demand us-central1, $8.40 with a 1-year commitment, $5.40 with 3-year (cloud.google.com/tpu/pricing, verified 2026-12-08, <span class="tag tag-reported">reported</span>), with flex-start reported at $6.00 in secondary coverage.

AWS Trainium3 is reported at 144 GB HBM3e, 4.9 TB/s, and 2.52 PFLOPS MXFP8/MXFP4 per chip (builder.aws.com, acecloud.ai, accessed 2026-12-08, <span class="tag tag-reported">reported</span>) — the lowest HBM capacity of the four, which matters for KV-heavy agent sessions and pushes offload design (host DRAM/NVMe tiers, Ch 14). Microsoft Maia and Meta MTIA have public announcements but materially thinner production detail in this snapshot; any Maia/MTIA performance or capacity figure beyond announcement-level should be treated as <span class="tag tag-unverified">unverified</span> until vendor documentation appears. The strategic read-across (judgment, <span class="tag tag-estimate">estimate</span>): custom accelerators convert the buyer's question from "which GPU" to "which interconnect + software stack am I marrying," and the committed-pricing models (TPU's $12/$8.40/$5.40 ladder) are now a real benchmark against which GPU cloud pricing must be defended.

<span class="figure-label">Ch 17 / Custom accelerator table</span>
| Accelerator | Reported status | Memory | Compute / bandwidth (reported) | Interconnect / scale | Pricing signal |
|---|---|---|---|---|---|
| Google TPU Ironwood (TPU7x) | reported — GA pricing published; two liquid-cooled sizes (256 and 9,216-chip configs, datacenterdynamics) | 192 GiB HBM/chip | 2,307 TFLOPS BF16 / 4,614 TFLOPS FP8; ~7.37 TB/s; 4× 256×256 MXU (IEEE Micro arXiv 2606.15870) | 6 ICI links @200 GB/s; pods to 9,216 chips (~1,769 TB HBM/pod, arithmetic estimate) | $12.00 on-demand / $8.40 1-yr / $5.40 3-yr per chip-hr us-central1 reported (cloud.google.com) |
| AWS Trainium3 | reported — specs via builder.aws.com / acecloud.ai | 144 GB HBM3e | 2.52 PFLOPS MXFP8/MXFP4; 4.9 TB/s | NeuronLink within UltraServer-class instances (details beyond snapshot: unverified) | Instance-based EC2 pricing; per-chip-hr not confirmed here unverified |
| Microsoft Maia | unverified — announcement-level only in this snapshot; production detail thin | — | — | — | — |
| Meta MTIA | unverified — announcement-level only in this snapshot; production detail thin | — | — | — | — |
| Contrast: NVIDIA Rubin (NVL144) / AMD MI455X (Helios) | reported — see Designs B and F | 288 GB HBM4 (Rubin) / ~432 GB (MI455X by arithmetic) | 22 TB/s per Rubin GPU; 2.9 EF FP4 per Helios rack | NVLink6 / UALink-over-Ethernet | Not publicly laddered per chip-hr in this snapshot |

<div class="chart-wrap" style="height:320px">
<span class="figure-label">Ch 17 / HBM per accelerator chart — capacity vs bandwidth (reported figures; see Design F caveat on MI455X bandwidth)</span>
<canvas id="ch15-hbm-chart" role="img" aria-label="Bar chart of HBM capacity and bandwidth per accelerator for Rubin, MI455X, Ironwood, Trainium3"></canvas>
</div>

## Intel accelerator engines — QAT / IAA / DSA / AMX in the agent rack
Intel's Xeon platform bundles fixed-function engines that matter disproportionately in agent racks because agent traffic is full of exactly the operations they accelerate: TLS termination and compression (QAT), scanning/analytics over documents and screenshots (IAA), bulk memory copy/move for snapshot and KV migration (DSA), and small-batch matrix math (AMX). The value proposition is not peak throughput — it is freeing general-purpose cores for sandboxes and KV management. Availability claims below are reported for shipped engine support; the "where it helps in an agent rack" column is judgment (<span class="tag tag-estimate">estimate</span>).

<span class="figure-label">Ch 17 / Intel accelerator engines table</span>
| Engine | What it offloads | Where it helps in an agent rack | Caveats |
|---|---|---|---|
| QAT (QuickAssist) | TLS handshake/record crypto, compression (deflate/gzip), crypto ops | Front-end API termination for sandbox traffic; compressing tool-call payloads and KV spill to storage/network; reducing CPU cost of TLS on busy Design C/E hosts | Offload effectiveness depends on driver/stack maturity; measure before crediting TCO |
| IAA (In-Memory Analytics Acceleration) | Filtering, scanning, compression, analytics over data in memory | Document/screenshots preprocessing for computer-use agents; log/audit scanning pipelines; speeding up data-analyst agent queries over large frames | Benefit is workload-shaped; idle on pure token-generation racks |
| DSA (Data Streaming Accelerator) | Memory copy/move/translate (batched), inter-process data movement | Snapshot/restore pipelines (Ch 19): moving microVM memory images and KV blocks between tiers with fewer CPU cycles; NUMA-aware placement of sandbox pages | Requires software that actually issues batched descriptors (DPDK/idxd-style stacks) |
| AMX (Advanced Matrix Extensions) | BF16/INT8 matrix multiply on CPU tiles | Small-batch CPU inference and embedding/rerank steps beside sandboxes; keeps a Design D enterprise rack useful for low-QPS serving without GPUs | Not a substitute for GPU throughput at scale; batch shape matters |

## XPU / unified-memory workstations
Unified-memory workstations have become a legitimate first mile for agent development: a developer box that can hold a quantized 70B-class model plus a browser-automation sandbox in one coherent memory pool, then ship snapshots to the fleet. The options below are the recognizable classes as of this snapshot; configurations change fast, so treat capacity figures as reported-at-launch and re-verify before purchase (<span class="tag tag-estimate">estimate</span> where this chapter does arithmetic).

<span class="figure-label">Ch 17 / XPU-unified-memory workstation table</span>
| Platform class | Unified memory (reported) | Relevance to agentic work | Status / caveat |
|---|---|---|---|
| NVIDIA DGX Spark-class (GB10) | 128 GB unified LPDDR5x class reported at launch | CUDA development path: prototype agent stacks locally, same software surface as datacenter Rubin racks | Bandwidth far below HBM classes; a dev box, not a serving rack |
| AMD Ryzen AI Max+ (Strix Halo) class | Up to 128 GB unified LPDDR5X class reported at launch | x86 + ROCm development; CPU/GPU unified pool for local inference and sandbox co-hosting | Consumer/prosumer platform; ECC and RAS vary by OEM |
| Apple M-series Ultra class | Up to 512 GB unified class reported at launch | Largest local unified pool in the class; strong for long-context local inference experiments | Closed stack; portability of snapshots to Linux fleets is the friction point |
| Cloud Arm instances (Graviton5 M9g class) | Instance RAM up to hundreds of GB per instance estimate | The "workstation" that scales: Design C warm pools are the same silicon class, rented | Not a desk; it is a rack slot — see Design C |

## Host-platform implications
The interactive cards below state the host-platform implication per vendor with the reasoning exposed on hover/click (the shared detail bar shows the full text). The consistent lesson across all six: *no supplier is the default answer*. The right host depends on which constraint binds first — power envelope (Designs B/F), sandbox density per watt (Designs C/E), compliance surface (Design D), or cloud-native elasticity (Graviton5). Each card carries confidence chips so readers can see which parts are reported, estimated, or unverified before acting.

<span class="figure-label">Ch 17 / Host-platform implications infographic</span>
<div class="cards">
  <div class="card" data-detail="Intel: Clearwater Forest gives up to 288 E-cores/socket (reported), no SMT/AVX-512 on these SKUs, 450 W flagship TDP; QAT/IAA/DSA/AMX engines can offload sandbox-adjacent work; Diamond Rapids 2027 timing unverified. Implication: thread-rich Design C/E pools; offload engines are a differentiator only if software uses them.">### Intel <span class="tag tag-reported">reported</span> <span class="tag tag-estimate">estimate</span>Density + on-die engines; watch AVX-512 absence and 2027 roadmap slip.
</div>
  <div class="card" data-detail="AMD: EPYC 9965 = 192C/384T shipped with SPEC results; Helios MI455X rack = 72 GPUs, 31 TB HBM4, 2.9 EF FP4 (reported); Venice up to 256 cores reported; commitments OpenAI 6 GW / Meta 6 GW / Anthropic <=2 GW with public skepticism (ainvest 'order book thinner than it looks'). Implication: strongest value challenger on both CPU and rack scale, but allocate early.">### AMD <span class="tag tag-reported">reported</span> <span class="tag tag-unverified">unverified</span>CPU value + Helios rack scale; commitments are real but contingent.
</div>
  <div class="card" data-detail="Arm/AWS: Graviton5 reported 192 cores, 180 MB L3, DDR5-8800, PCIe Gen6, M9g/C9g/R9g; TrendForce reports Arm taking a much larger share of server CPUs. Implication: cloud-native Design C warm pools; portability of x86 assumptions (AVX-512, some libraries) is the migration cost.">### Arm / AWS <span class="tag tag-reported">reported</span>Best $/sandbox in-cloud; migration cost is software portability, not silicon.
</div>
  <div class="card" data-detail="NVIDIA: Vera Rubin NVL144 reported volume production 2026, 144 GPUs/rack, ~3.6 EF FP4, 288 GB HBM4/GPU at up to 22 TB/s; power profiles 156-227 kW reported; spec-cut rumors and CPX roadmap changes unverified. Implication: plan facility for liquid + 150-230 kW/rack before committing; benchmark Helios against it.">### NVIDIA <span class="tag tag-reported">reported</span> <span class="tag tag-unverified">unverified</span>Highest documented rack compute; facility readiness is the gating item.
</div>
  <div class="card" data-detail="Google: TPU Ironwood reported 192 GiB HBM, ~7.37 TB/s, 4x 256x256 MXU, pods to 9,216 chips; published pricing ladder $12/$8.40/$5.40 per chip-hr. Implication: the only vendor publishing a committed-use price ladder — use it as the benchmark for every GPU quote.">### Google <span class="tag tag-reported">reported</span>Transparent pricing ladder; interconnect+stack lock-in is the trade.
</div>
  <div class="card" data-detail="Portfolio view (estimate): mix Designs C/E for sandboxes, Design A/B/F for serving per bake-off results, Design D for regulated residue; no single vendor covers all six designs at competitive terms in 2026-2027. Revisit at each generation boundary (HBM4 ramp, Venice/Diamond Rapids launches).">### Portfolio stance <span class="tag tag-estimate">estimate</span>No default supplier; re-bake at every generation boundary.
</div>
</div>

<div style="border:1px solid var(--accent2);border-radius:10px;padding:10px 14px;margin:1em 0">
<strong>Ch 17 takeaways</strong>

- **Air-cooled CPU racks are not legacy — they are the deployable present.** Design E lands at ~18–23 kW/rack (<span class="tag tag-estimate">estimate</span>) from reported 450–500 W sockets and fits facilities that cannot take Designs B/F's 150 kW+ liquid envelopes.
- **Memory per rack is the new differentiator.** Rubin 288 GB HBM4/GPU (reported), MI455X ~432 GB (arithmetic <span class="tag tag-estimate">estimate</span>), Ironwood 192 GiB, Trainium3 144 GB — the HBM4 generation doubles interface width to 2,048 bits/stack (Samsung commercial shipments Feb 2026 at 11.7 Gbps, 3.3 TB/s/stack = 2.7× HBM3E, reported), and supply tightness is already forcing spec downgrades and KV-offload design.
- **Separate reported from unverified in every rack conversation.** Helios power draw, Rubin spec cuts, CPX redesign, Maia/MTIA production detail, and Venice socket continuity are all <span class="tag tag-unverified">unverified</span> in this snapshot; only the tagged-reported figures should enter a purchase model.

</div>

## Four optimization points — ranked for rack/host design
Across Designs A–F the same four levers decide cost-per-token and cost-per-session; they are ranked below by how generally they pay off (rank 1 helps every design, rank 4 helps fewer but binds harder when it binds). Each row carries a gain, a cost, and a test of success so the ranking is falsifiable in a bake-off (Ch 24) rather than accepted on argument. All gain/cost figures are planning arithmetic: <span class="tag tag-estimate">estimate</span> unless an anchor is reported elsewhere in this chapter.

<span class="figure-label">Ch 17 / Four optimization points table (ranked; gain, cost, test of success)</span>
| Rank | Optimization point | Gain | Cost | Test of success |
|---|---|---|---|---|
| 1 | Memory bandwidth per dollar (channel population, DDR5/MRDIMM speed, NUMA locality) | Decode tokens/s per rack scales with aggregate bandwidth; the binding resource for decode-heavy families (Ch 18 anatomy table) | DIMM cost + power per channel; dense E-core SKUs trade per-core speed for channels (Design E Intel vs AMD table) | Matched decode throughput (tokens/s) at equal rack power, same model + precision + batch, on both candidate hosts |
| 2 | Sandbox density per watt (cores/RU, warm-pool hit rate) | Sessions per kW is the unit economics of agent platforms; Design E lands ~18–23 kW/rack air-cooled (estimate) vs 150 kW+ liquid classes | NUMA contention, serviceability, burst headroom for task-shaped arrival spikes (Ch 18) | Concurrent sandbox sessions per kW at SLA (p95 resume latency bounded), measured over a 24 h burst profile |
| 3 | KV / session locality (prefix-cache hit rate, NVMe spill tier) | Every avoided prefill is accelerator-seconds saved; TTFT p95 improves with locality (Ch 19 KV routing) | Storage tier + routing complexity; hot-prefix hotspotting; snapshot storage ~order of live sandbox memory (Ch 19) | Prefix-cache hit rate → $/token curve; TTFT p95 with vs without affinity routing at equal load |
| 4 | Scale-out network headroom for fan-out (NIC/rail capacity, offload) | Swarm completion time and checkpoint/storm resilience; fan-out events multiply concurrency (Ch 20) | NIC/switch capex + power; DPU/offload is optional-but-compounding (Ch 4 NIC table) | Fan-out p95 completion at N× concurrency without queue amplification (Ch 18 cascading-latency table) |
The ranking is deliberately ordinal, not cardinal: it says which lever to pull first when power or budget binds, not by how much. A facility with abundant power and scarce floor area re-ranks 1↔2; a regulated air-cooled enterprise (Design D) re-ranks 3 upward because residency forces locality. Re-run the ranking at every generation boundary — that is the point of the test-of-success column.

<div class="takeaways"><strong>Takeaways — Ch 17</strong>

- Several reference designs are needed because no single rack fits every workload, spanning air-cooled inference, future liquid-cooled accelerator racks, CPU sandbox pools, and regulated enterprise builds.
- Air-cooled CPU-dense designs remain the deployable present for facilities that cannot support the power and cooling envelopes of denser accelerator racks.
- Host-platform options including server CPUs, custom accelerators, on-chip acceleration engines, and unified-memory workstations interact with rack choice rather than sitting outside it.
- The optimisation ranking is ordinal rather than cardinal, so planners should pull the binding lever first and re-rank it as facility scarcity, residency duties, and hardware generations change.
</div>
