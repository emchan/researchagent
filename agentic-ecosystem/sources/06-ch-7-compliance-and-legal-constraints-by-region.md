# Ch 7 — Compliance and legal constraints by region

[← Back to main report](#main)

## Regional AI, data, and sector rules
The EU is the only jurisdiction in this snapshot with a dated, enforceable AI statute affecting agentic deployments: GPAI (general-purpose AI) obligations and Commission/AI Office enforcement powers apply from **2026-08-02** <span class="tag tag-reported">reported</span> (digital-strategy.ec.europa.eu; taylorwessing.com; EC presscorner IP_26_1714, 2026-07-31). Fines for GPAI breaches run to €15M or 3% of worldwide turnover, with a higher tier for prohibited practices <span class="tag tag-reported">reported</span>. Article 50 transparency obligations — marking synthetic content — also apply from 2026-08-02 <span class="tag tag-reported">reported</span>, which lands directly on agent-generated content pipelines (Ch 19's workflow diagrams assume marking hooks exist).

The transitional rule is the one procurement teams keep missing: models placed on the market *before* 2026-08-02 must still comply by **2027-08-02** under Art 111(3) <span class="tag tag-reported">reported</span>. That gives a one-year remediation window for installed bases — and it means 2027, not 2026, is the deadline that matters for legacy deployments. Member-state regulatory sandboxes are required by 2026-08-02 (Art 57) <span class="tag tag-reported">reported</span>; for builders, sandboxes are a compliance resource (supervised real-world testing) as much as a legal obligation.

Outside the EU, the binding constraints are sectoral and cross-border rather than AI-statute-shaped: US healthcare/financial rules (HIPAA, GLBA, state privacy regimes) and federal procurement authorization (FedRAMP-style) gate where regulated data may be processed; China's PIPL and related localization regimes gate what may leave the country. This chapter references those regimes at category level — the specific enforcement details were not re-verified in this pass and are tagged accordingly. The regional table below is the working map; Ch 13 turns it into flow diagrams.

<span class="figure-label">Ch 7 / Regional compliance table</span>
| Region | AI law / timing | Residency / transfer | Chip / export / supply | Agent-rack implication |
|---|---|---|---|---|
| European Union | AI Act GPAI obligations + Commission/AI Office enforcement from 2026-08-02 reported; fines to €15M / 3% worldwide turnover; higher tier for prohibited practices | GDPR regime (established); AI Act adds model-layer duties; Art 50 synthetic-content marking from 2026-08-02 reported | Not a chip-control regime; supply effects indirect | Conformity files, sandbox participation (Art 57, required by 2026-08-02), content-marking hooks in agent pipelines; legacy models must comply by 2027-08-02 (Art 111(3)) |
| United States | No federal AI statute in this snapshot; sectoral rules bind (HIPAA/health, GLBA/finance, state privacy) | Sector-driven residency; FedRAMP-style authorization for federal workloads unverified (category-level; details not re-verified this pass) | Export controls shape China stack (Ch 6); CRS R48642: any Huawei Ascend use may violate controls reported | Regulated-industry agents need sector gates (audit trails, human approval) more than geography; bank pattern: block outside agents (JPMorgan, CNBC 2026-10-13) |
| China | PIPL + localization regimes (category-level); "secure and reliable" procurement list now includes AI chips reported | Localization expectations for personal/information data; cross-border transfer constrained | 9 domestic AI chips listed (Hygon, Iluvatar CoreX, MetaX, Moore Threads); Cambricon/Kunlunxin absent reported; Huawei ~75% domestic production unverified | Two-stack separation (Ch 6): domestic stack for domestic procurement; no shared management plane with foreign-accessible fleets |
| Other APAC (Japan/Korea/Singapore etc.) | APPI (Japan), PIPA (Korea), PDPA (Singapore) category-level regimes; no single AI statute verified this pass | Mixed; financial and health sectors often impose de facto residency | Mostly foreign-accessible stack buyers; export-control exposure limited outside advanced-node purchases | Region-pinned inference for data-sensitive workloads; treat as unverified until per-country review |

## Residency and transfer
Residency requirements are where compliance becomes architecture. An agent session has at least five locational decisions: where the sandbox runs, where inference executes, where KV-cache/state is stored, where audit logs live, and where the control plane sits. Each regime in the table above constrains a different subset — GDPR/AI Act constrain EU personal data and model duties; PIPL/localization constrain China data; sectoral US rules constrain regulated content, not geography per se.

The flow diagram below maps rules to rack components (gateway, inference, audit store, long-term storage) using region subgraphs. It is deliberately schematic: payload sizes and latencies live in Ch 13's flow diagrams, and this chapter's job is the boundary map — which rule attaches to which component. The global control plane should be metrics-only (no personal data) in any multi-region design; that is the single most portable compliance pattern in the book.

<span class="figure-label">Ch 7 / Residency/compliance flow (boundary map: rules → gateway/inference/audit/store)</span>
<pre class="mermaid">
flowchart LR
  U[Agent user / API client] --> GW{Regional gateway}
  subgraph EU[EU region]
    GW --> EGIN[AI Act gate: GPAI conformity, Art 50 marking]
    EGIN --> EINF[Inference: region-pinned serving]
    EINF --> EAUD[(Audit store: EU-resident)]
    EAUD --> EST1[(Long-term store: GDPR-scoped)]
  end
  subgraph US[US region]
    GW --> USG[Sector gate: HIPAA/GLBA/state privacy]
    USG --> UINF[Inference: sector-pinned]
    UINF --> UAUD[(Audit store: sector-scoped)]
    UAUD --> USFed{Federal workload?} -->|yes| FRAMP[FedRAMP-style boundary]
  end
  subgraph CN[China region]
    GW --> CNG[Procurement-list gate: secure & reliable stack]
    CNG --> CNINF[Domestic-stack inference]
    CNINF --> CNAUD[(Audit store: domestic)]
  end
  CTRL[Global control plane: METRICS-ONLY, no personal data] -.-> GW
  CTRL -.-> EAUD
  CTRL -.-> UAUD
  CTRL -.-> CNAUD
</pre>
<p class="small" style="color:var(--muted)">Schematic boundary map; payload/latency annotations are in Ch 13. Mermaid renders client-side; if your environment blocks the CDN, the cards below carry the same content.

<div class="cards">
  <div class="card" data-detail="EU: AI Act GPAI duties from 2026-08-02; fines €15M/3%; Art 50 marking; sandboxes required (Art 57); legacy models compliant by 2027-08-02 (Art 111(3)).">### EU boundary <span class="tag tag-reported">reported</span><div class="small">Model-layer duties + content marking; dated and enforceable.</div></div>
  <div class="card" data-detail="US: sectoral gates (HIPAA/GLBA/state privacy) + FedRAMP-style federal authorization (category-level, unverified details this pass).">### US boundary <span class="tag tag-unverified">unverified</span><div class="small">Sector, not geography, is the primary gate.</div></div>
  <div class="card" data-detail="China: PIPL/localization + procurement-list curation; two-stack separation required (Ch 6).">### China boundary <span class="tag tag-reported">reported</span> (list) / <span class="tag tag-unverified">unverified</span> (transfer details)<div class="small">Domestic stack for domestic procurement; no shared plane.</div></div>
  <div class="card" data-detail="Global control plane: keep it metrics-only so compliance never requires crossing a residency boundary for orchestration telemetry.">### Portable pattern: metrics-only control plane <span class="tag tag-estimate">estimate</span><div class="small">Judgment synthesis; the most portable pattern across all three boundaries.</div></div>
</div>

## Government use
Government buyers impose requirements that propagate to every rack they touch: authorization regimes (FedRAMP-style in the US; procurement-list curation in China), auditability, and often physical sovereignty. The table below separates what is verified (China's list; EU AI Act dates) from what is category-level (US federal authorization specifics were not re-verified in this pass). Buyers should treat government-adjacent workloads as the strictest tier of the compliance hierarchy and design the looser tiers to inherit from it.

The JPMorgan pattern is the private-sector mirror of government use: an institution with legal obligations decides that outside agents may not directly access accounts <span class="tag tag-reported">reported</span> (CNBC, 2026-10-13) and instead requires enforceable controls — the signed-mandate PoC with Kinexys/Hyundai Card is what "enforceable" looks like in practice <span class="tag tag-reported">reported</span> (jpmorgan.com/payments). Expect government-style gatekeeping (credentials, mandates, audit) to become the default enterprise posture for agent admission, not the exception.

<span class="figure-label">Ch 7 / Government use table</span>
| Requirement | Rack meaning | Status / source |
|---|---|---|
| China "secure and reliable" procurement list | Only listed silicon may serve secure/relevant procurement; fleet composition is curated | reported — 9 domestic AI chips listed (tomshardware.com; scmp.com), accessed 2026-12-08 |
| US federal authorization (FedRAMP-style) | Cloud boundary + continuous monitoring for federal workloads; affects where agent state may live | unverified — category-level reference; specifics not re-verified this pass |
| EU public-sector AI use | GPAI conformity + Art 50 marking for public services; member-state sandboxes (Art 57) as testing path | reported — dates/fines verified (digital-strategy.ec.europa.eu; EC presscorner IP_26_1714) |
| Regulated-enterprise gatekeeping (bank pattern) | Outside agents blocked by default; admission via signed mandates + audit (JPMorgan/Kinexys PoC) | reported — CNBC 2026-10-13; jpmorgan.com/payments/newsroom |
| Sovereign/air-gapped deployments | Physically isolated racks (Ch 15 Design D); compliance simplicity for some regimes | estimate — pattern inference; no single named deployment verified this pass |

<div style="border:2px solid var(--accent);border-radius:10px;padding:10px 14px;margin:1.2em 0" data-detail="Three takeaways from Ch 7">
<span class="figure-label">Ch 7 / Key takeaways</span>

- **The EU has dates; use them.** GPAI obligations + enforcement from 2026-08-02, legacy-model compliance by 2027-08-02 (Art 111(3)), sandboxes required (Art 57) <span class="tag tag-reported">reported</span> — the 2027 date is the one procurement teams forget.
- **Compliance is an architecture input.** Five locational decisions per agent session (sandbox, inference, KV/state, audit, control plane); the metrics-only global control plane is the most portable pattern in the book.
- **Government-style gatekeeping is coming to enterprises.** JPMorgan's block on outside agents + signed mandates is the template; design agent admission (credentials, mandates, audit trails) before you design capacity.

</div>
<div class="takeaways"><strong>Takeaways — Ch 7</strong>

- Dated enforceable obligations make the European regime a concrete planning input, with transition timing that catches teams focused only on the initial start date.
- Outside that regime, sectoral and cross-border rules on health, finance, privacy, and public procurement still determine where regulated work may run.
- Compliance is an architecture input: sandbox location, inference location, state and KV handling, audit, and control-plane placement all need locational decisions.
- A metrics-oriented global control plane is the most portable pattern, and regulated organisations mirror it privately through enforceable agent mandates.
</div>
The infrastructure-side deltas these constraints force — hardware and software — are collected in [Ch 7c](#ch7c).

