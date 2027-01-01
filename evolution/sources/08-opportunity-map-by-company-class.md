# Chapter 8 — Opportunity map by company class: what each class can actually collect

This chapter states, per company class, the **biggest opportunity** on the table and the
**highest-likelihood payoff item** — the move with the best ratio of probability to return given
what the class already owns. Claims about vendor strategy are read against the public record
(announcements, standards work, silicon shipped); where a vendor's internal roadmap is not public
the cell is marked `[not-checked]` rather than guessed. Cross-links: hwaccel ch. 162 (IPU/DPU
infrastructure offload), the disruptive trends atlas, and the interconnect evolution chapter (04).

## 8.1 Opportunity table

| Company class | Biggest opportunity | Highest-likelihood payoff item | What kills it | Evidence anchors |
|---|---|---|---|---|
| CPU companies (Intel, AMD, Arm, RISC-V vendors) | Host CPU is not dead — offload (DPU/IPU) *raises* saleable core count per server and improves TCO, and memory-bound inference (KV cache, MoE routing, decode latency) is CPU+memory territory | CXL memory pooling + chiplet core growth for memory-bound inference tiers; Arm server attach via Neoverse-class cores (Graviton-style designs prove the channel) | Software ecosystem lag on new ISAs; hyperscaler in-house silicon absorbing the attach; CXL switch/memory ecosystem timing `[not-checked]` | hwaccel ch. 162; isagent ch. 2/3 (feature gaps); evolution ch. 2 |
| GPU companies (NVIDIA, AMD) | Rack-scale scale-up + the collective library moat (NVLink/NVSwitch, CX-class NICs, NCCL/RCCL) keeps training leadership and extends into inference cost-per-token; AMD gets share from price/openness | NVIDIA: scale-up domain bundling (GPU+NIC+switch+software) sold as a rack; AMD: open-ecosystem (UEC/Infinity Fabric) mid-tier inference pods where sovereignty/price matters | CUDA moat erosion via UEC/open stacks; memory bandwidth wall on decode; export/sovereignty fragmentation `[not-checked]` | disruptive trends (scale-up); hwaccel ch. 162; evolution ch. 2/4 |
| CPU/GPU companies (AMD, Apple, Qualcomm-class) | Integration: one package/memory pool across CPU+GPU removes the PCIe hop and doubles as an inference footprint story (unified memory = large KV cache locality) | AMD: server+GPU combo pods priced against NVIDIA's rack; Apple: unified-memory on-device inference as a privacy/latency moat; Qualcomm: NPU+CPU edge inference attach | Unified-memory software stack maturity; vendor lock-in backlash; edge workload economics unproven at fleet scale `[not-checked]` | evolution ch. 2/7; isagent ch. 9 (mobile) |
| Networking companies (Broadcom, Marvell, Arista, Cisco, UEC members) | The interconnect is now part of the compute product: scale-up Ethernet (ESUN/UALoE-class), UEC transport, optical circuit switching, NIC/DPU productization for tier-2 clouds and enterprises | Switch+NIC bundles standardized on UEC for tier-2/enterprise AI fabrics; custom XPU-attached NICs co-designed with accelerator vendors | Hyperscaler in-house fabrics (Meta DSF/NSF-style) absorbing the mid-market; standards timing slip; Ethernet losing scale-up share to proprietary links `[not-checked]` | hwaccel ch. 162; evolution ch. 4; UEC spec releases |
| Cloud providers (AWS, Azure, GCP, Oracle, Meta-class) | Cost-per-token is the product: endpoint DPU + owned transport (Nitro/EFA/SRD, Azure Boost + ATL, Titanium/IPU) moves the network/memory cost curve off the host CPU and off the public interconnect | Own endpoint DPU + transport differentiation (already shipped by AWS/Azure/GCP/Meta); Meta-style open switch-level fabric to keep vendor interchangeability and negotiating power | Silicon program execution risk; transport standardization commoditizing the differentiation; demand cyclicality `[not-checked]` | hwaccel ch. 162; agentomics tokenomics; evolution ch. 6 |

## 8.2 Reading the table

**CPU companies** lose the naive "more cores" story but win the memory story: decode and MoE
routing are bandwidth- and latency-bound, which is CXL pooling and large-core server territory, not
peak-FLOP territory. The highest-likelihood item is the unglamorous one: keep the host attach rate
by making offload *increase* saleable cores, and sell the memory-bound inference tier.

**GPU companies** own the rack-scale domain today; the highest-likelihood payoff is packaging the
scale-up domain (link + NIC + switch + collectives) so that the moat is system-level, not die-level.
AMD's parallel highest-probability item is not beating NVIDIA at the frontier but being the
price/openness option for sovereignty-sensitive and mid-tier fleets.

**CPU/GPU companies** monetize integration: removing the host-device hop is a real bandwidth and
latency win for KV-cache-resident inference, and unified memory is a privacy story as well as a
performance one. The payoff probability is highest where the software stack already exists (AMD
server+GPU, Apple on-device); the edge NPU story is the least-proven cell in the table.

**Networking companies** are the quiet winners if scale-up Ethernet standards land: every accelerator
vendor needs NICs and fabrics, and the tier-2/enterprise market will not build hyperscaler-grade
silicon in-house. The kill condition is the same one clouds create for everyone: hyperscaler
in-house fabrics shrinking the addressable mid-market.

**Cloud providers** already run the highest-probability play in the table — endpoint DPU + owned
transport is shipped, not roadmap — because it converts capex differentiation into a recurring
cost-per-token advantage. The Meta-style open-fabric variant is the hedge: interchangeability keeps
pricing power when any single accelerator vendor gets too comfortable.

## References

- hwaccel ch. 162: IPU/DPU infrastructure offload across AWS/MS/Google/Meta/NVIDIA/AMD/Intel + UEC/OCP.
- Evolution ch. 2 (compute evolution), ch. 4 (interconnect evolution), ch. 6 (ecosystem economics).
- `[not-checked]` marks vendor-internal roadmap cells with no public record.
