# Compliance & regulation as design constraints
Regulation reaches agentic applications through two distinct channels. The first constrains *what the application may do*: permitted processing, disclosure duties, oversight rights, retention. The second constrains *where and how the infrastructure may run*: residency, tenancy isolation, key custody, auditability. Teams that treat compliance as a legal review after design pay for it in rework; teams that treat it as an input to architecture get systems that pass review by construction. The section above ([safety, privacy, policy, compliance](#safety-privacy-compliance)) lists the control patterns; this section traces how those patterns become design and infrastructure decisions, regime by regime, and what they cost.

## Regulatory map: what binds, and what it forces
Compliance / Table 1 — regime → binding obligation → application-design consequence → infrastructure consequence

<div class="tablewrap scrollmax freeze-first">
| Regime | Binding obligation (design-relevant) | Application-design consequence | Infrastructure consequence | Evidence |
|---|---|---|---|---|
| GDPR / UK GDPR / CCPA-CPRA | Lawful basis, purpose limitation, data-subject rights (access, erasure, portability), breach notification | Minimization becomes a retrieval property: the retriever must know the purpose of a query, not just its content; erasure must propagate to vector indexes, caches, and log stores — not just the source database | Residency pinning; deletion pipelines that cover embeddings and audit stores; DPIA artifacts per feature | reported |
| EU AI Act (phased 2025–2027) | Risk-tiered duties: transparency, human oversight, logging/traceability for high-risk systems; prohibited-practice list | Oversight is a product surface (what the human reviews, when, with what authority — see the safety section); model and prompt changes become controlled releases with retained eval evidence | Immutable run logs; model+prompt version registry; eval results retained as compliance artifacts, not CI byproducts | reported |
| HIPAA / HITECH | PHI handling, BAAs with vendors, minimum-necessary access, audit controls | PHI never enters general-purpose prompts or logs; retrieval scoped to consented corpora; de-identification before analytics | BAA-covered hosting regions; encrypted PHI stores with access audit trails; vendor BAA inventory as an operating artifact | reported |
| PCI-DSS 4.0 | Cardholder-data environment segmentation, key management, logging and monitoring | PAN tokenization/scrubbing before the model sees data; regulated paths keep deterministic, reviewable toolchains | Segmented network environments; HSM-backed keys; scan and audit cadence built into the release process | reported |
| FCRA / GLBA / SEC 17a-4 (finance) | Adverse-decision explainability, communication supervision, record retention | Decision records with reason codes; no silent model swaps on regulated paths; human-review queues for adverse outcomes | WORM / object-lock retention; reproducible inference snapshots (inputs, model version, seed/config) tied to decision records | estimate |
| FedRAMP / HITRUST / ISO/IEC 42001 (public sector, enterprise) | Contractual assurance; control mapping against NIST AI RMF categories | Control mapping designed in so the eval harness doubles as audit evidence; boundary definitions written before architecture freezes | Continuous monitoring; an evidence pipeline reusable across regimes; boundary/segmentation docs kept current | estimate |
| China PIPL / DSL; sector and state laws (health, education, biometrics) | Cross-transfer restrictions, localization, biometric consent | Per-jurisdiction feature flags and retrieval corpora; consent UX per regime | Separate regional stacks or sovereign cloud; egress gates between jurisdictions | unverified |
</div>
## Design consequences that recur across regimes

- **Minimization is a retrieval property.** Purpose limitation cannot be enforced by policy text alone: the retriever, the prompt assembler, and the tool layer must carry purpose context so that only permitted fields reach the model. A feature that cannot state its purpose cannot scope its retrieval.
- **Explainability is a product surface.** Reason codes, provenance chips, and oversight queues are UI deliverables with owners and SLAs, not log fields someone might query later.
- **Model change management is compliance infrastructure.** Versioned prompts and weights, eval gates in CI, and rollback drills make the release process double as the change-control process auditors ask to see.
- **Retention is an architectural guarantee.** TTLs enforced inside the vector store and log pipeline, deletion certificates per request class: "we deleted it" must be provable, not asserted.
- **Oversight is a workflow, not a checkbox.** Who reviews what, at what sampling rate, with what authority to halt — mirrored in the human-oversight patterns of the safety section, but owned by regulation rather than by incident history.

## Infrastructure consequences

- **Residency and sovereignty.** Region pinning, sovereign cloud, or air-gapped profiles per jurisdiction; each profile multiplies operating cost (regional redundancy, separate audit stores, duplicate eval runs). The agentic-ecosystem [TCO calculator](../agentic-ecosystem/index.html#appendix-e-tco-calculator-interactive) models the ownership-versus-rental side of that multiplier; the multi-datacenter side of the same constraint — KV cache pools, placement-aware routing, and erasure propagation under regulation — is [Ch 7b of the agentic-ecosystem book](../agentic-ecosystem/index.html#ch-7b-multi-datacenter-kv-caching-and-data-placement-under-regulation).
- **Tenancy isolation.** Regulated workloads push toward single-tenant VPCs and private links; isolation changes unit economics and shrinks the blast radius of every other design choice at the same time.
- **Audit infrastructure.** Append-only / object-lock logs and immutable evidence pipelines double as incident-response and regulator-reporting tools. Build the evidence pipeline once and project it per regime.
- **Key custody.** BYOK/HYOK/HSM shifts the trust boundary toward the customer; it also complicates incident response (emergency access, key rotation during an outage) and must be designed before the first regulated deployment, not retrofitted.
- **Egress and segmentation.** Compliance egress allow-lists shape what agent tool networks can reach; segmentation boundaries become product boundaries (which tools run in which environment, for which regime).

## Patterns that make compliance cheaper

- **Deployment profiles per jurisdiction.** One application codebase, N infrastructure profiles (region, tenancy, key custody, retention); profile selection is configuration, not a fork.
- **Policy-as-code gates.** Residency, retention, and disclosure assertions as CI tests and admission controls, so violations fail the build instead of the audit.
- **Evidence pipeline built once.** Run logs → audit trail → regulator report as a single pipeline with multiple projections; the same harness documents fairness and bias obligations.
- **Contract clauses as architecture requirements.** DPAs, SCCs, and BAAs arrive before code; they dictate region, tenancy, and deletion semantics the architecture must honor from the first commit.
- **Abstraction seams.** Model endpoint, vector store, and log sink sit behind seams that swap compliant backends per profile without touching application logic.

## Open questions

- Will EU AI Act high-risk obligations (logging, oversight, traceability) converge into a de facto baseline that enterprises demand contractually, or stay sector-specific and fragmented? <span class="tag tag-unverified">unverified</span>
- Will regulators treat cryptographic erasure (destroying the keys that protect a deleted vector) as equivalent to true deletion for data-subject rights? <span class="tag tag-unverified">unverified</span>
- How do agentic tool networks satisfy egress and segmentation duties when tools are added at runtime rather than at design time? <span class="tag tag-unverified">unverified</span>

<div class="takeaways"><strong>Takeaways — compliance &amp; regulation</strong>
- Regulation binds twice: once on what the application may do, once on where and how the infrastructure runs. Both traces must be designed in, never reviewed in.
- Minimization, retention, and oversight become architectural properties (retrieval scope, TTLs, oversight workflow); policy text alone fails audits.
- Compliance infrastructure — audit logs, version registries, eval gates — is reusable across regimes and doubles as reliability tooling.
- Per-jurisdiction deployment profiles plus policy-as-code gates keep multi-regime obligations from becoming multi-regime fork cost.
</div>
