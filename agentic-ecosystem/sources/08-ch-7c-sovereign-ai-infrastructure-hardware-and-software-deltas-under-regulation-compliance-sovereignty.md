# Ch 7c — Sovereign AI infrastructure: hardware and software deltas under regulation, compliance, sovereignty

[← Back to main report](#main)

<a id="ch7c"></a>
## What sovereignty commits you to, in infrastructure terms
Sovereign AI is a jurisdiction's claim to control the full stack that produces and serves intelligence: data at rest and in flight, model weights, training and inference compute, cryptographic keys, and the audit trail that proves all of it. Regulation (the EU AI Act, China's two-stack market, sectoral rules in Ch 6 and Ch 7) and procurement (sovereign cloud, air-gapped national clusters) convert that claim into architectural requirements: residency becomes a scheduling dimension, trust boundaries become hardware features, and every "just use the nearest region" default becomes a compliance decision. Ch 7b covered one slice of this — where KV caches and stores may live; this chapter collects the full hardware and software delta list and where each delta lands in the physical stack (Ch 10–15).

## Hardware deltas
<span class="figure-label">Ch 7c / Hardware deltas by layer</span>
| Layer | Delta | Why it is forced | Stack reference |
|---|---|---|---|
| Site & facility | Residency-pinned sovereign datacenters; national grid, water, and permitting treated as sovereignty levers; jurisdiction borders as egress boundaries | Residency law, export controls, national AI strategy | Ch 14 facility checklist; Ch 15 reference racks | reported |
| Compute | Confidential-computing / TEE accelerators (HCC, SEV-SNP / CCA-class) for multi-tenant and cross-border trust; domestic or alternative silicon under export controls | Trust boundaries without physical separation; procurement sovereignty | Ch 11 rack design; Ch 24 vendor strategy | reported |
| Memory & cache | Larger local KV offload and on-prem caches so residency-pinned and air-gapped inference never depends on a cross-border peer | Erasure and residency rules make peer caches a liability | Ch 12 memory; Ch 7b | estimate |
| Network | Egress-filtered leaves and spines, border DLP, jurisdiction-aware sovereign WAN routing | Transfer restrictions; data-localization obligations | Ch 13 network flows | reported |
| Storage & keys | Encrypted-at-rest stores with jurisdiction-pinned keys; HSM and crypto custody; crypto-erasure support | Erasure rights; key-custody law | Ch 7b erasure propagation | reported |
| Attestation | Per-jurisdiction roots of trust and attestation services; sovereign CA hierarchy | Attestation must verify against a local trust anchor, not a foreign one | Ch 11; Ch 17 orchestration | estimate |
## Software deltas
<span class="figure-label">Ch 7c / Software deltas by layer</span>
| Layer | Delta | Why it is forced | Stack reference |
|---|---|---|---|
| Placement & scheduling | Residency as a first-class scheduling constraint, not a post-filter; placement-aware routing tables reviewed like DPIAs | Transfer restrictions; erasure reach | Ch 7; Ch 17 orchestration | reported |
| Control plane | Sovereign / national cloud stacks and on-prem profiles; federation vs centralization chosen per workload class | Sovereignty procurement; jurisdiction control | Ch 8 who deploys what | estimate |
| Compliance-as-code | Policy engines gating CI/CD and deploy: residency checks, model-card presence, logging completeness | Auditability obligations; EU AI Act logging duties | Ch 7 legal surface | estimate |
| Provenance & audit | Immutable audit logs, model cards, deletion certificates; eviction logs as erasure evidence | Erasure rights; provenance expectations | Ch 7b; App B confidence notes | reported |
| Confidential-computing runtime | Attested KV cache, encrypted cache blocks, cross-jurisdiction remote attestation | The TEE hardware delta needs a runtime that uses it | Ch 7b cache topology | unverified |
| Key management | Sovereign key hierarchies, BYOK / HYOK, per-jurisdiction custody | Key-custody law; crypto-erasure | Ch 7b | reported |
| Model strategy | Open weights as a sovereignty hedge; national model registries; jurisdiction-scoped eval tooling | Export controls; procurement sovereignty | Ch 6 two-stack market | estimate |
| Egress & DLP | Content-aware egress gates as a software layer over the network delta | Transfer restrictions; DLP obligations | Ch 13 network flows | estimate |
## What changes in the reference racks

- **Residency-pinned pod variant:** Ch 15 rack designs gain a profile where every component (compute, store, cache, keys) is jurisdiction-pinned and the pod has no cross-border data path by construction.
- **TEE node variant:** TEE-capable accelerators replace plain PCIe cards in multi-tenant sovereign racks, at a measured throughput and memory penalty that belongs in the TCO model.
- **Air-gapped profile:** no egress path at all; model and eval updates arrive by controlled media, so cache and store TTLs are enforced locally (Ch 7b TTL alignment).
- **Egress-gated leaf:** the leaf/spine pair gains a DLP and transfer-filter stage (Ch 13), sized for compliance rather than for peak throughput.
- **Key-custody unit:** HSM and key-custody hardware becomes a rack unit of its own, with its own audit trail and jurisdiction boundary.

## Cost consequences
Sovereignty stacks a duplication multiplier on top of everything else: per-jurisdiction pools, TEE overhead, egress gates, key-custody hardware, and the cache hit-rate decay of jurisdiction-scoped pools (Ch 7b). The [App E TCO calculator](../agentomics/tco-calculator.html#tco-calc) models ownership-versus-rental duplication but not cache hit-rate decay or TEE overhead; treat the multipliers together rather than adding them one calculator at a time.

## Open questions

- Whether TEE-accelerated inference will be accepted by regulators as a compliance boundary equivalent to physical residency. <span class="tag tag-unverified">unverified</span>
- Whether open-weight sovereignty hedges survive export controls that reach weights as well as silicon. <span class="tag tag-unverified">unverified</span>
- How sovereign key hierarchies interact with multi-jurisdiction attestation chains (who is the root of trust for a cross-border agent). <span class="tag tag-unverified">unverified</span>

<div class="takeaways"><strong>Takeaways — Ch 7c</strong>

- Sovereignty converts legal claims into architectural requirements: residency becomes a scheduling dimension, trust boundaries become hardware features, and routing defaults become compliance decisions.
- Hardware deltas concentrate in facility siting, TEE compute, egress-filtered network, storage encryption, and key custody; software deltas in placement, control plane, compliance-as-code, provenance, and the confidential-computing runtime.
- The reference racks and the TCO model both need a sovereignty profile; without one, the duplication multiplier is invisible until a border rule forces it.
</div>
