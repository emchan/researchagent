# 10. Network topology: fat tree, dragonfly, torus — and what they mean for collectives, training, MoE

## The one-sentence idea

Topology is a budget: it decides which collective is cheap and which is ruinous, and every
production fabric is a bet that the workload's communication pattern matches the topology's
strengths — fat trees bet on switched paths and rail alignment, dragonflies bet on adaptive
routing through groups, tori bet on dimension-ordered neighbor links; the mismatches (all-to-all
on a torus, ECMP on few elephant flows, static torus slices for multi-tenancy) are where the
money and the research go.

## The topology zoo

| Topology | Type | Routing | Diameter | Bisection scaling | Production examples |
| --- | --- | --- | --- | --- | --- |
| Fat tree / Clos | indirect (switch-only switches exist) | ECMP, adaptive, DLB; lossless via PFC/ECN/DCQCN | O(log N) tiers | O(N) at 1:1 | every GPU cloud; NVIDIA SuperPOD; Meta RoCE; Spectrum-X |
| Rail-optimized fat tree | indirect + wiring discipline | same, but NIC *i* of every server → rail *i* leaf | 1 switch intra-rail | O(N) intra-rail | DGX SuperPOD (H100/GB200/Rubin), HGX B300 |
| Dragonfly | direct (every switch has endpoints) | minimal + global adaptive routing (valiant, UGALPS-style) | 3 hops (≤2 global) | groups × global links | Frontier (3-hop, 80 groups), Aurora (Slingshot-11, 300k+ ports); dragonfly+ = fat-tree groups |
| Torus / 3D / 6D torus | direct, neighbor-only | dimension-order (XYX…), escape VCs for deadlock | O(N^(1/d)) per dim | N^(1/2) (2D) → N^(2/3) (3D) | TPU v2/v3 (2D), v4 (3D + OCS), Blue Gene/L (3D), BG/Q (5D), Fugaku Tofu-D (6D) |
| Hybrids | torus cells + OCS/photonic switch layer | OCS circuit setup per job | depends | tunable | TPU v4 (electrical 4×4×4 cubes + 48 Palomar OCS), STON (2D torus supernodes + OCS), Morphlux (server-scale photonic), HammingMesh, ZCube, RailX |

Key structural facts: a **direct** network (dragonfly, torus) hangs endpoints off every switch and
buys bandwidth with non-minimal adaptive routing; an **indirect** network (Clos) spends switches on
pure interconnection and buys bandwidth with tiers and oversubscription choices. A torus's egress is
statically partitioned along its dimensions — which is exactly why small tenant slices get up to 66%
less bandwidth than full-rack slices (the multi-tenancy problem Morphlux/RFold attack), and why a
32×32×16 torus leaves ~88% of offered bandwidth unused for its natural patterns (HammingMesh's
motivation).

## Topology → collective: who is cheap, who is ruinous

| Collective | On a torus | On a fat tree (rail-aligned) | On dragonfly |
| --- | --- | --- | --- |
| All-reduce / reduce-scatter + all-gather | **native**: ring order = dimension order; torus gives optimal ring-collective performance with no packet switches | ring/tree channels pair GPUs by local index → same-rail, one leaf; double binary tree for O(log N) latency | works; SHARP has a dedicated QFT/dragonfly allocation algorithm |
| All-gather | beats Clos at moderate scale (torus outperforms on AG in the topology-role study) | PAT/Bruck gives logarithmic steps; NVLS multicast offload | group-local then global |
| All-to-all (MoE dispatch/combine, embeddings) | **the weak spot**: bisection scales N^(1/d); twisted torus buys ≤2×; STON fixes it by treating 2D tori as OCS-connected supernodes | ECMP entropy starvation (below); adaptive routing/DLB; in-network reduction (SHARP, INC-MoE) | global links are the bottleneck; adaptive routing load-balances |
| P2P / point-to-point (pipeline, KV transfer) | neighbor hops, deterministic | 1 switch intra-rail, 3 cross-rail | 3 hops minimal |

Measured evidence for the mismatches: a packet-level simulation (RDMA-ROCE-SIM, validated against
real GPUs) shows rail-optimized fabric giving **all 128 ring flows exactly 91.0 µs (1.03× the
theoretical floor, zero variance)** while a plain fat tree medians 178.7 µs with a worst flow at
959.9 µs (10.42× slowdown) — and naive ring ordering (0→1→2→… across rails instead of same-index)
costs 6.6× (2.73 ms → 18.0 ms). The fat-tree penalty is invisible below ~10 KB and severe above
~1 MB: topology only matters when collectives are large. And the ECMP paradox (Hedera, NSDI'10,
still the cleanest statement): one large flow per host loses **60.8%** of bisection bandwidth to
hash collisions; a thousand flows per host loses **2.5%** — collectives remove the entropy ECMP
needs, so "the fabric looks non-blocking on paper" while AllReduce sustains ~60% of line rate.

## What it means for training

- **Rail alignment is the dominant trick.** NIC *i* of every server plugs into rail *i*'s leaf;
  NCCL's rings/trees pair GPUs by local index, so the inter-server step of a hierarchical
  all-reduce (reduce over NVLink in-node → all-reduce same-index GPUs across nodes → all-gather over
  NVLink) becomes NIC *i* → leaf *i* → NIC *i*: one switch, eight rails working in parallel, never
  exchanging a byte. The SuperPOD H100 SU is 32 nodes = 8 rails × one 64-port leaf each (32 down +
  32 up = 1:1) + 4 spines; the spine carries only the cross-rail remainder. PXN extends the trick:
  cross-rail traffic is first moved over NVLink to the right GPU, then exits on the right rail.
  Vera Rubin NVL72 goes further: 2 planes × 4 rails, 2 ConnectX-9 per GPU, 16 SUs → 10k GPUs in a
  2-layer fabric.
- **Oversubscription is the budget decision.** 1:1 is rearrangeably non-blocking; 2:1 saves switches
  and optics but taxes every collective-heavy job. Meta's RoCE experience: fragmented rack allocation
  degraded training >30%; ECMP reassignment after a link failure collided flows fabric-wide; the
  short-term fix was 2× RTSW uplink capacity (deliberate 1:2 under-subscription), the long-term fix
  was routing evolution + **abandoning DCQCN tuning in favor of receiver-driven traffic admission
  inside the collective library** — the network stops being the congestion manager and the collective
  becomes one.
- **Parallelism maps to topology dimensions.** Tensor parallel lives in-node (NVLink); data/expert/
  pipeline parallelism map to fabric dimensions — on a torus, different parallelisms can occupy
  different dimensions (the topology-role study places them per-dimension and shows a single
  collective may live in one dimension only). Measured: Megatron-LM all-reduce 4.83 s on torus vs
  1.12 s on Clos; DeepSeek-V3 all-to-all 282 ms torus vs 26 ms Clos — but a **hybrid** (torus for
  neighbor patterns, switched layer for all-to-all) hits 1 ms AR / 17.6 ms ATA. The lesson is not
  "torus bad": torus wins all-gather and ring patterns at zero switch cost; the hybrid wins the
  mixed pattern.
- **Congestion control is topology-shaped.** PFC is the bludgeon (lossless but head-of-line blocking
  and hop-by-hop backpressure propagation); ECN marking + DCQCN rate control is the finer instrument;
  dynamic load balancing / packet spraying fixes ECMP entropy; Ultra Ethernet (UET) is the standards
  response. Every fabric ends up custom: Juniper's guidance is ECN-over-PFC; Meta bypassed DCQCN;
  Slingshot does packet-by-packet adaptive routing for unordered traffic and flow-by-flow for
  ordered (MPI envelopes).

## What it means for MoE inference

MoE expert parallelism turns every MoE layer into **two all-to-all collectives per block** (dispatch
out, combine back), with small (~7 KB) token-granular messages, runtime-determined destinations, and
load imbalance from the gating function — the pattern least matched to switched fabrics and most
sensitive to topology:

- **DeepEP** made GPU-initiated, token-level EP communication the reference design (IBGDA: GPU threads
  post NIC work requests directly; FP8 dispatch; NVLink weight/gradient exchange for redundant
  experts; IB virtual lanes for traffic isolation). It is "theoretically RoCE compatible" but tested
  on InfiniBand.
- **The EP-aware topology mitigation family** (dispatch-overhead observatory): predictive sample
  placement, adaptive expert relayout, hierarchical collectives, and EP-aware topology — the last
  being the topology answer: place experts so the all-to-all stays within a rail/dimension.
- **Hierarchical dispatch** is the recurring shape: aggregate tokens within the NVLink domain first,
  then one inter-node message per destination (NCCL EP's HT mode for 4096+ token batches; LL mode
  for 1–128 token decode uses full all-to-all mesh + double buffering). SwiftEP identifies the
  residual waste: redundant buffer copies and inefficient intra-server NVLink transfers — and warns
  that naive "buffer fusion" alone can *drop* bandwidth 85% via RNIC multi-level addressing overhead
  and fragmented small-message WQE costs.
- **In-network collectives** push the reduction into the switch: INC-MoE expresses dispatch as an
  in-network all-gather (switch multicast) and combine as an in-network reduce-scatter (switch
  reduction); because the two use opposite directions of the same links, running them concurrently
  cuts bandwidth-bound communication time by (N−2)/2(N−1) — 33% at 4 ranks, 43% at 8 — and OLMoE
  prefill TTFT drops up to 33% with +50% throughput. UBEP (SIGCOMM'26) re-architects EP for
  superpods: −52.4% all-to-all latency, −11.1% TPOT, attacking BSP serialization, sync overhead, and
  distance-agnostic scheduling of irregular token traffic.
- **Topology × parallelism interaction is measurable**: a controlled simulation study finds
  TP16EP2 runs 3.68–4.35× faster than TP2EP16 at fixed budget, intra-node-only topologies lose their
  advantage at high TP (PCIe paths concentrate), distributed NIC injection keeps multi-node times low,
  and RoCE+HPCC beats RoCE+DCQCN for every model — topology choice and parallelism choice are one
  decision, not two.
- **Decode is where the interconnect time goes**: the wafer-to-scale-out study contrasts DeepEP-style
  point-to-point all-to-all (group by destination, one unicast flow each) against all-gather variants
  that send each source's payload to all expert hosts including unselected ones — redundant payload
  costs ride on shared branches. For decode (small batches, latency-bound), the fabric question is
  tail latency of many small flows; for prefill/training (large batches), it is bisection bandwidth
  of the all-to-all.

## Other applications, same lens

- **HPC MPI**: dragonfly (Frontier, Aurora) buys ~30% cost efficiency over fat tree at exascale
  (fewer optical cables, direct network, adaptive routing); Fugaku's Tofu-D runs a 6D mesh/torus
  (24×23×24×2×3×2) with 6 on-chip network interfaces per node (40.8 GB/s injection) — torus
  dimension-order routing + escape VCs (bubble escape VC, dateline trick) is the classic
  deadlock-free recipe, and BG/Q's programmable dimension order + zone routing shows the torus
  discipline generalizes to 5D. Partitioned tori give each job its own interference-free sub-torus.
- **Embeddings / recommendation**: the all-to-all of small embedding vectors is bisection-bound —
  TPU v2/v3's 2D torus scaled that bandwidth as N^(1/2); v4's 3D torus scales N^(2/3), which is
  *why* embeddings got faster (SparseCore 3× vs v3, 5–30× vs CPU).
- **Multi-tenancy**: static torus partitions waste egress bandwidth on small slices (up to 66%);
  Morphlux (server-scale photonic fabric) recovers it (+66% tenant bandwidth, −70% fragmentation,
  1.72× finetuning throughput, 1.2 s failure replacement); RFold co-adapts job shapes and OCS
  topology at runtime (+57% utilization, up to 11× JCT reduction on a 4096-node torus simulator).
  Reconfigurability (OCS, photonic, folded tori) is the common thread: the topology stops being
  fixed infrastructure and becomes a per-job resource.
- **Disaggregated serving / KV transfer**: P2P-heavy patterns (prefill→decode) favor low-diameter
  neighbor or rail-aligned paths; the collective taxonomy of Ch 9 (two-sided vs one-sided) applies
  unchanged — topology decides the constant, the pattern decides the scaling.

**Cross-layer insight:** topology → collective → parallelism is the same optimization as the
memory hierarchy (Ch 01/02) and the harness memory model (Ch 17): put the frequently-coherent
things close (rails/dimensions/NVLink domains), pay for distance only when the pattern demands it,
and make the distance reconfigurable per job when the workload is heterogeneous. The fat tree, the
torus, and the dragonfly are three answers to "what is the cost model of distance?" — and the
hybrids (OCS-torus, rail-aligned Clos, photonic server fabric) are the admission that no single
answer fits every workload.

<div class="takeaways"><strong>Takeaways — Ch 10</strong>
<ul>
<li>Topology is a budget: fat trees bet on switched paths + rail alignment, dragonflies on adaptive routing through groups, tori on dimension-ordered neighbor links; each makes one collective class cheap and another expensive.</li>
<li>Rail alignment is the dominant training trick: NIC <em>i</em> of every server on rail <em>i</em>'s leaf makes the inter-server all-reduce step a one-switch affair (measured: zero variance, 1.03× floor vs 10.42× worst-case on a plain fat tree).</li>
<li>ECMP needs entropy collectives don't provide: one large flow per host loses 60.8% of bisection (Hedera); the fix is routing discipline (DLB/spraying), not more switches.</li>
<li>Torus bisection scales N^(1/d) — fine for ring/all-gather patterns (torus beats Clos on AG, zero switch cost), ruinous for all-to-all unless twisted (≤2×), supernode+OCS (STON), or hybridized.</li>
<li>MoE inference is two all-to-alls per block at ~7 KB granularity with runtime destinations: GPU-initiated token-level communication (DeepEP/IBGDA), hierarchical NVLink-first dispatch, EP-aware placement, and in-network reduction (INC-MoE: −33/43% comm time) are the mitigation family.</li>
<li>Topology × parallelism is one decision: TP16EP2 beats TP2EP16 3.68–4.35×; hybrid torus+switched topologies win mixed patterns (1 ms AR vs 4.83 s torus-only).</li>
<li>Reconfigurability is the frontier: OCS (TPU v4), photonic server fabric (Morphlux), shape-co-adapting schedulers (RFold) turn topology from fixed infrastructure into a per-job resource.</li>
</ul></div>

- **Sources (orientation):** Kim et al., "Technology-Driven, Highly-Scalable Dragonfly Topology"
  (ISCA 2008: 20%/52% cost savings, ≤1 global hop); Frontier system architecture (OLCF: 3-hop
  dragonfly, 80 groups, Slingshot L0/L1/L2); Aurora MPI scaling (CUG 2025: Slingshot-11 dragonfly,
  300k+ ports, packet/flow adaptive routing); dragonfly-vs-fat-tree cost study (IEEE 2024: ~30%
  cost efficiency); NVIDIA SHARP docs (fat-tree vs QFT/dragonfly allocation algorithms); Jouppi et
  al., TPU v4 (ISCA 2023: 3D torus + 48 Palomar OCS, wraparound doubles bisection, embeddings
  N^(1/2)→N^(2/3), OCS <5% cost); TPU v4 NSDI'24 resiliency paper (per-job torus/twisted-torus
  choice); Google Cloud TPU v4 docs (twisted torus +70% bisection); Blue Gene/L + BG/Q torus papers
  (3D/5D tori, dimension-order + bubble escape VC, zone routing); Fujitsu Tofu-D (6D mesh/torus,
  24×23×24×2×3×2, 6 TNIs/node); "On Topology's Role in ML Training Performance" (arXiv 2608.01707:
  torus vs Clos per-collective, hybrid results); STON (2D torus supernodes + OCS for all-to-all);
  Morphlux (SIGCOMM'26: photonic server fabric, +66% tenant bandwidth); RFold (arXiv 2510.03891:
  shape/topology co-adaptation, +57% utilization); HammingMesh (CACM: torus+fat-tree hybrid, 88%
  unused bandwidth observation); RailX (ETH: torus ring-collective optimality, twisted-torus ≤2×
  bisection); ZCube/ATOP (SIGCOMM'25: hop-count comparison table); RDMA-ROCE-SIM (rail-optimized
  91.0 µs zero-variance vs fat-tree 10.42× worst; ring-ordering 6.6×); Hedera (NSDI'10: 60.8% vs
  2.5% bisection loss); Meta RoCE (SIGCOMM'24: >30% degradation from fragmentation, 1:2
  under-subscription, DCQCN→receiver-driven admission); ECMP hash-collision analysis (BaaZ 2026);
  SuperPOD reference architectures (H100/GB200/Rubin: rail-aligned SUs, 8 rails, PXN, planes);
  DeepEP, UCCL-EP, UBEP (SIGCOMM'26), INC-MoE, NCCL EP, SwiftEP (NSDI'26), MoE-decode interconnect
  survey (arXiv 2612.24012), dispatch-overhead observatory (arXiv 2605.20982), topology×parallelism
  simulation (arXiv 2609.37828). Cross-links: Ch 9 (networking and collectives), Ch 17 (swarm
  topologies as IPC), Ch 8 (enqueue/doorbell), hwaccel collectives doc, Ch 01/02 (memory hierarchy
  analogy).