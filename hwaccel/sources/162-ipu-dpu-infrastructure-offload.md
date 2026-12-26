# IPU/DPU and infrastructure offload across the hyperscalers

Where each cloud places its infrastructure offload silicon: endpoint DPU/IPU, switch/fabric-level
offload, on-die NIC + custom transport, or standards (UEC/OCP). "DPU" and "IPU" are vendor-coined
labels for the same job — moving hypervisor, network, storage and security work off the host CPU —
but the hyperscalers split that job differently: AWS and Microsoft put it in an endpoint card they
own; Google split it with Intel (E2000/Mount Evans) and brands the whole offload estate Titanium;
Meta puts almost none of it in an endpoint device and instead makes the *switches* the intelligent
fabric; NVIDIA/AMD/Intel sell the endpoint category as a product. Numbers below are as publicly
reported; undisclosed silicon details are marked `[not-checked]`, proprietary internals `[proprietary]`.

## 162.1 Master comparison

| Vendor | Endpoint silicon | Offload placement | Scale-out transport | Scale-up fabric | Public numbers |
|---|---|---|---|---|---|
| AWS | Nitro card (in-house) | Endpoint: virt, network (EFA), storage, encryption | SRD (out-of-order, multipath, endpoint-reassembled) over Ethernet | instance-to-instance via fabric; NCCL/libfabric over EFA | EFAv5: 900k+ interfaces per flat VPC; SRD tuned to 800 miles; 200 Gbps/card (2nd gen) |
| Microsoft | Azure Boost DPU (in-house, 1st gen 2024; 2026 gen = custom ASIC/FPGA hybrid) | Endpoint: hypervisor/virt, network, storage; Maia on-die NIC for AI traffic | Ethernet; Maia AI Transport Layer (ATL) on Maia | Maia 200: 2-tier, 6,144 accelerators; Maia 300: 12,288; HBM4 288 GB / 18 TB/s per accelerator | 2x power-per-throughput vs prior 200G Boost gen; ~50% of fleet Boost-enabled (Ignite 2026) |
| Google | Intel IPU E2000 / Mount Evans (co-designed; 200G, TSMC 7nm, ARM Neoverse cores) + Titanium umbrella | Endpoint: Andromeda vNet offload, NVMe/storage, packet processing; TPU fabric is separate (ICI/OCS) | Ethernet (Andromeda offloaded to IPU); TPU DCN 100 Gbps/chip | TPU: ICI 3D torus (8t) / Boardfly (8i), OCS between cubes; 9,216-chip superpods | C3 first public-cloud ASIC IPU; IPU roadmap 400G (Mount Morgan) then 800G |
| Meta | none at endpoint (third-party RoCE NICs: NVIDIA/Broadcom/AMD; MTIA as xPU) | Switch/fabric: deep-buffer Jerico3-AI (leaf) + Ramon3 (spine) switches, FBOSS NOS, OCP-SAI; NSF shallow-buffer variant | RoCEv2 over Ethernet (DSF 2-stage; BAG inter-region) | rack-level DAC copper; fabric scales to 18,432 XPUs (DSF L2) | 2x400G FR4 RDSW-FDSW optics; 18k-GPU single-fabric clusters |
| NVIDIA | BlueField DPU (product) + ConnectX NICs | Endpoint: virt/network/storage (DOCA); optional switch-level | RoCEv2 / InfiniBand (Quantum) | NVLink/NVSwitch within node+rack | CX-7 is the AMD-claimed comparison baseline |
| AMD | Pensando: Pollara 400 NIC, Vulcano 800 NIC, Salina 400 DPU (front-end) | Endpoint NIC/DPU; UEC-compliant transport | Ultra Ethernet 1.0 (Pollara), RoCEv2-compatible; UALoE scale-up | UALink-over-Ethernet (UALoE), up to 260 TB/s in rack (Helios MI455X) | Pollara claimed +10% RDMA vs CX-7, +25% vs RoCEv2 (vendor claim) |
| Intel | IPU E2000/Mount Evans (with Google); Mount Morgan / Hot Springs Canyon 400G; 800G next | Endpoint: IPDK open stack; programmable packet pipeline | Ethernet (RoCE/UEC member) | — | E2000: 200G, TSMC 7nm `[proprietary]` core count |
| Standards | UEC 1.0/1.1 spec; OCP ESUN + MRC | consortium: transport + link semantics for AI Ethernet | UE transport (loss-aware, multipath) | ESUN scale-up workstream | steering: AMD, Arista, Broadcom, Cisco, HPE, Intel, Meta, Microsoft (+Oracle); Google general member; NVIDIA joined later |

## 162.2 Where the intelligence lives

The same function list lands in different places per vendor; the placement choice is the real
architecture difference, not the marketing label:

| Function | AWS | Microsoft | Google | Meta |
|---|---|---|---|---|
| Hypervisor / virt offload | Nitro card | Azure Boost (endpoint) | IPU (E2000) + Titanium | host CPU (no endpoint DPU) `[not-checked]` |
| Network vSwitch / vNet | Nitro + EFA | Azure Boost | IPU offloads Andromeda | switch-level fabric (DSF) carries it instead |
| Storage (NVMe/EBS-like) | Nitro | Azure Boost | IPU NVMe offload | host/software |
| Encryption / isolation | Nitro (always-encrypted RDMA) | Boost crypto engines | IPU security isolation | fabric + host |
| Transport reliability & ordering | SRD (endpoint) | ATL on Maia NIC; Boost on Ethernet | Ethernet (Andromeda) | RoCEv2 in switch buffers (deep-buffer Jerico3) |
| Collective / AI traffic offload | EFA + NCCL plugin | Maia on-die NIC (1.4 TB/s unidir) | TPU ICI/OCS (not IPU) | none at endpoint; switches buffer |
| Endpoint CPU recovery | yes | yes | yes | no (spent on switch silicon instead) |

Reading: AWS/Google/Microsoft buy host-CPU recovery and isolation with an endpoint device; Meta buys
fabric determinism and vendor interchangeability with switch silicon + an open NOS (FBOSS/OCP-SAI) and
keeps endpoints dumb; NVIDIA/AMD/Intel monetize the endpoint category as product silicon. Google uniquely
splits the estate: general-compute offload on an Intel-co-designed IPU, while the TPU pod fabric (ICI +
optical circuit switching) is a separate, non-DPU scale-out/scale-up network.

## 162.3 Transport comparison

| Property | AWS SRD | RoCEv2 (Meta BE, generic) | UEC 1.x (Pollara/Vulcano) | Maia ATL | InfiniBand |
|---|---|---|---|---|---|
| Ordering | relaxed (out-of-order, endpoint reassembles) | strict per-QP (RC-like) | spec-defined congestion/loss handling `[not-checked]` details | vendor-defined | strict (credit-based) |
| Multipath | up to 64 paths per block, sender-controlled ECMP | flow-level ECMP (limited) | multipath by design | NIC-driven | adaptive routing |
| Endpoint role | Nitro card does reliability | NIC + switch buffers (deep-buffer switches at Meta) | NIC | on-die NIC | HCA |
| Loss response | fast retransmit, no head-of-line block | PFC/ECN pause-based | congestion control in spec | vendor | credit-based, lossless |
| Ecosystem lock | AWS-only | open (all vendors) | open consortium | Microsoft-only | NVIDIA-only |

The pattern across vendors: whoever owns the endpoint owns the transport (SRD, ATL, ICI/OCS); whoever
buys endpoints (Meta) pushes intelligence into switches and accepts RoCEv2; the consortium route (UEC)
exists so tier-2 clouds and enterprises get an out-of-box transport without building SRD-like silicon.

## 162.4 What offload buys, and what it does not

Buys: host CPU recovery (Microsoft claims the usual virt overhead disappears), line-rate encryption and
isolation between tenants, storage offload, faster failure adaptation (SRD multipathing around pulls),
and predictable tails (out-of-order delivery removes head-of-line blocking). Does not buy: scale-up
bandwidth (that is NIC/ICI/NVLink/UALoE territory), collective latency (needs on-die NICs or fabric
co-design, e.g. Maia's 1.4 TB/s NIC or TPU's ICI), or model-parallel semantics (those stay in the
collective libraries: NCCL/RCCL/oneCCL and the frameworks).

Gaps and open items: Azure Boost DPU silicon internals `[proprietary]`; Meta's switch silicon sourcing
and whether any endpoint offload exists in their AI zones `[not-checked]`; UEC 1.1 transport internals
beyond the spec `[not-checked]`; Google IPU core count/configuration `[not-checked]`. Nothing in this
chapter is reconstructed from vendor marketing alone where a public catalog exists.

## References

- AWS: "Introducing EFAv5" (aws.amazon.com/blogs/machine-learning, 2026-12); SRD transport doc (github.com/amzn/amzn-drivers, kernel/linux/efa/SRD.txt); "Second generation EFA" (2022); SRD paper (IEEE, 2020).
- Microsoft: "Azure Boost DPU" (techcommunity.microsoft.com, 2024-11); "Next generation of Azure Boost" + "What's New in Azure Boost — Ignite 2026" (techcommunity, 2026); Maia 200/300 architecture deep dives (techcommunity/azure.microsoft.com, 2026).
- Google: "Introducing C3 machines with Google's custom Intel IPU" + "Titanium underpins…" (cloud.google.com/blog, 2022-2023); TPU 8t/8i deep dive (2026).
- Intel: IPU roadmap fact sheet (download.intel.com, 2022); E2000 analysis (IEEE Xplore, 2023); Reuters launch coverage (2022-10-11).
- Meta: "Disaggregated Scheduled Fabric" (engineering.fb.com, 2025-10); "RoCE networks for distributed AI training at scale" (2024-08); "Inside Prometheus" / BAG (2026); OCP Summit posts (2024-2025).
- AMD: Pollara 400 / Vulcano 800 / Salina announcements (advancing AI 2025-2026); Arista+AMD white paper (2026-09).
- UEC: ultraethernet.org (spec 1.0/1.1, member lists); OCP ESUN/MRC workstreams.
