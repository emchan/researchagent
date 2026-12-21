# OEMs in the agentic ecosystem: rack designs, BMC control planes, and TCO

**Problem statement.** The agentic ecosystem does not run on abstraction alone — it runs on racks, and racks are built by OEMs (Dell, HPE, Supermicro, Lenovo, and the Chinese/ODM long tail). Two questions matter for agent operators: (1) what do OEM rack/system designs *mean* for agentic deployment (factory-integrated vs integrator-assembled stacks, validated AI-factory reference designs, supply chain and lifecycle)? (2) how does OEM heterogeneity (topic 13) show up in shipped products, and what should agent operators standardize on? The answer in 2026: **the BMC/remote-management plane (Redfish/IPMI) is the de facto agentic control plane for physical infrastructure**, and TCO analysis shows license price is only 30-40% of true cost — the rest is integration, ops, and human supervision.

## How it works (mechanism, quantified)

**BMC as agentic control plane.** Every modern server ships a baseboard management controller: Dell iDRAC (PowerEdge), HPE iLO (ProLiant), Lenovo XClarity Controller (ThinkSystem), Supermicro BMC (ASAST2500/AST2600-based boards). IPMI (UDP 623) is the legacy protocol — formally frozen: in June 2020 its promoters (Dell, HPE, NEC, Intel) stated "no further updates to the IPMI specification are planned or should be expected," pointing to DMTF Redfish (RESTful JSON, spec v1.25.0 as of Sept 2026). Redfish defines a uniform resource hierarchy (`/redfish/v1/Systems`, `/Chassis`, `/Managers`) that is vendor-neutral: one script queries a mixed Dell/HPE/Lenovo fleet with minimal changes. For agent operators this means: **power-cycling, firmware updates, console access, sensor telemetry, and boot control are all API-addressable out-of-band, independent of guest OS** — the physical-layer complement to the software agent loop.

**Agentic ops tooling is arriving.** MCP servers now wrap BMC access (e.g., rackhands: single Go binary normalizing Redfish across iDRAC/iLO/XCC/Supermicro with IPMI fallback; read-only by default, dangerous ops — power, boot, bmc-reset, firmware, virtual-media — require explicit allow + single-use confirmation tokens bound to the exact request). This is the guardrails lens (topic 12) applied to physical infrastructure: agents get plan-then-confirm tokens, not ambient root.

**TCO structure of agentic deployment.** Multiple 2026 TCO frameworks converge: license/subscription is only 30-40% of 3-year TCO (aiagentsquare); "visible costs" (licensing) are 40-50% of long-term spend (Accio, 1500-deployment survey); the agentic loop itself makes autonomous agents 5-20x more expensive to run than a single API call (JServo). Cost layers: implementation, integration labor, infrastructure, IT labor, training/data prep, ongoing ops, human supervision. The "supervisor ratio" (human hours per 100 agent hours) is a first-class TCO line: mature deployments ~1:100, new ones ~1:5. Integration is often the largest single line in manufacturing/enterprise settings — legacy PLC/SCADA/MES/ERP with no clean APIs dominate the bill (TFSF Ventures).

**OEM heterogeneity → product shape.** Topic 13's coupling axes appear in OEM catalogs as: (a) homogeneous 8-GPU HGX-class nodes on Ethernet/IB scale-out; (b) integrated superchip racks (GB200 NVL72-class, ~120-140 kW/rack liquid-cooled); (c) custom-silicon appliances ( hyperscaler TPU/Trainium pods delivered as OEM-managed racks). Factory-integrated (NVIDIA DGX SuperPOD-class validated designs) shifts integration cost into the OEM bill but compresses deployment time; integrator-assembled (Supermicro/ODM boards + third-party GPUs) is cheaper per unit but pushes integration/validation into the operator's TCO.

## Current state of the art (2024-2026)

- **Redfish became the standard** across all four major OEMs; IPMI remains for legacy/fallback. Vendor feature gating differs (iLO "Advanced"/iDRAC "Enterprise+" paid tiers for virtual media/console).
- **AI-factory reference designs**: NVIDIA DGX SuperPOD, HPE Private Cloud AI, Dell AI Factory — validated stacks that bundle servers, networking, storage, and lifecycle tooling (OpenManage/OneView/XClarity Administrator equivalents).
- **Equipment-as-a-Service (EaaS)** shifts CAPEX→OPEX and transfers hidden-cost risk back to the OEM (F7I 2026 industrial TCO analysis).
- **Edge/on-prem LLM deployment surged** for data sovereignty: organizations adopt edge/on-prem to control sensitive data (arXiv:2607.13088); on-device SLM+NPU maturity raised the on-device-serviceable query fraction in 2025-2026 (ByteHub synthesis).
- **Agentic TCO tooling matured**: dedicated calculators (JServo, Accio) model the "agentic loop snowball" (5-20x single-call cost) and 3-year trajectories.

## Key players / vendors

| Role | Players | Notes |
|---|---|---|
| OEM BMC planes | Dell iDRAC9/10 + OpenManage; HPE iLO 6/7 + OneView; Lenovo XCC + XClarity; Supermicro BMC + IPMI/Redfish | Redfish-uniform query layer |
| Standard body | DMTF (Redfish DSP2046, v1.25.0 Sept 2026); SNIA/ OCP for rack specs | redfish.dmtf.org |
| AI-factory stacks | NVIDIA DGX SuperPOD, HPE Private Cloud AI, Dell AI Factory, Supermicro DCBMM | validated reference designs |
| Agentic infra tooling | rackhands MCP server (Redfish+IPMI, confirm-token guardrails); Prometheus/Grafana BMC exporters | bestmcp.it listing |
| Edge AI OEMs | camera/robotics OEMs choosing on-device for TCO+privacy+NDAA compliance | adiance edge-AI coverage |

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| License share of 3-yr agentic TCO | 30-40% | aiagentsquare.com TCO guide |
| Visible-cost (licensing) share | 40-50% | Accio (1500-deployment survey) |
| Agentic loop cost multiplier vs single API call | 5-20x | JServo TCO calculator |
| Supervisor ratio (mature vs new) | 1:100 vs 1:5 human:100 agent-hours | Accio/JServo |
| Edge camera deployment TCO (500 cams) | $50-100k/yr cloud fees → ~0 after hardware | adiance.com |
| IPMI spec frozen | June 2020 (Dell/HPE/NEC/Intel) | PCSP BMC explainer |
| Redfish spec version | 1.25.0 (Sept 14 2026) | PCSP BMC explainer |
| Hyperscaler 2026 capex | ~$700B combined (AMZN ~$200B, GOOG ~$190B, MSFT ~$190B, META $125-145B), ~75% AI | ai-capex.com |
| NVL72-class rack power | ~120-140 kW (liquid) — varies by source | vendor/OEM docs (gap) |

## Implications (security / performance / design)

- **Security**: BMC planes are high-value targets (IPMI's frozen spec + vendor quirks + default-credential history; Supermicro only moved to unique default passwords in Nov 2019). Agentic access to Redfish must be least-privilege, plan-confirmed, and audited — rackhands' two-key confirmation model is the pattern to copy. Guardrails lens (topic 12): treat BMC APIs as privileged tool-calls with interception, not as "infrastructure background noise."
- **Performance**: factory-integrated validated designs compress time-to-first-token for agentic workloads but lock you into OEM supply cadence; integrator-assembled wins on unit price and loses on integration labor (often the largest TCO line).
- **Design**: standardize on Redfish + OCP rack specs for the control plane; keep the *data plane* (NVLink vs Ethernet vs IB) as the negotiated variable per workload. Agent operators should demand machine-readable fleet manifests (SKU, firmware baseline, coherence domain) so agents can plan capacity/failure domains without human transcription.

## Workload–hardware co-evolution lens (topic 10)

OEM heterogeneity is topic 13's trade space rendered as purchasable SKUs. The co-evolution loop: workload mixes (agentic = bursty, long-context, tool-heavy) → OEM rack designs (NVL72-class dense domains vs scale-out) → TCO models that finally price supervision and integration. The 2026 shift to EaaS/OPEX pricing is the business-model expression of the same co-design.

## Guardrails lens (topic 12)

Physical-infrastructure guardrails are under-formalized: no TLA+/Lean model of a Redfish state machine (power/firmware/console transitions) exists in the reviewed literature; agent-driven firmware updates need staged rollout + rollback proofs. Runtime guardrails that exist in practice: Redfish RBAC, MCP confirm-tokens, read-only-by-default MCP servers, Prometheus alerting on BMC sensors.

## Cross-links

- topic 13 (this wave): heterogeneous rack trade space that OEMs ship
- topic 12: guardrails applied to BMC/control-plane tool-calls
- applications: edge AI TCO and on-prem LLM deployment patterns
- aihw: HBM/wafer-area tax shows up in OEM BOMs (topic 17)
- agentic-ecosystem: agent operators as the customers of these control planes

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | DMTF Redfish specification (DSP2046) — https://www.dmtf.org/standards/redfish | spec | chapter-sourced |
| 2 | rackhands: Redfish/IPMI BMC MCP server for humans and AI agents — https://bestmcp.it/command-line/rackhands | web | chapter-sourced |
| 3 | IPMI/BMC/Redfish for edge AI servers 2026 (vendor BMC comparison) — https://qscompute.com/blog/ipmi-bmc-redfish-out-of-band-management-edge-ai-2026 | web | chapter-sourced |
| 4 | iDRAC vs iLO vs XClarity vs IPMI comparison — https://www.prodisknetwork.com/blog/server-bmc-comparison-ilo-vs-idrac-vs-xcc-vs-ipmi | web | chapter-sourced |
| 5 | Dell vs HPE vs Lenovo vs Supermicro management planes — https://www.nexus-compute.com/blog/dell-vs-hpe-vs-lenovo-vs-supermicro | web | chapter-sourced |
| 6 | Out-of-band server management: IPMI, iDRAC, iLO, Redfish — https://www.hostiserver.com/community/articles/out-of-band-server-management-ipmi-idrac-ilo | web | chapter-sourced |
| 7 | Redfish, IPMI & BMC firmware automation hardening (UK 2026) — https://www.servnetuk.com/insights/redfish-firmware-fleet-automation-uk | web | chapter-sourced |
| 8 | iDRAC, iLO and IPMI explained (IPMI freeze notice, Redfish version history) — https://pcserverandparts.com/news/idrac-ilo-ipmi-explained-2026 | web | chapter-sourced |
| 9 | AI Agent TCO 2026 complete enterprise framework — https://aiagentsquare.com/blog/ai-agent-total-cost-ownership | web | chapter-sourced |
| 10 | AI Agent TCO calculator 2026 (Accio, 1500-deployment survey) — https://www.accio.com/wow/tool-ai-agent-tco-calculator.html | web | chapter-sourced |
| 11 | AI Agent TCO calculator (JServo, agentic loop snowball) — https://jservo.com/jservo-ai-blog/ai-agent-total-cost-of-ownership-calculator | web | chapter-sourced |
| 12 | Total Cost of Ownership for AI Agents in Manufacturing (integration as largest line) — https://www.tfsfventures.com/blog/total-cost-of-ownership-for-ai-agents-in-manufacturing | web | chapter-sourced |
| 13 | Securing LLMs in the Wild: Privacy and Security Challenges at the Edge — https://arxiv.org/abs/2607.13088 | arXiv | chapter-sourced |
| 14 | A Review on Edge Large Language Models: Design, Execution, and Applications — https://arxiv.org/abs/2410.11845 | arXiv | chapter-sourced |
| 15 | Cognitive Edge Computing: Comprehensive Survey on Optimizing Large Models and AI Agents — https://arxiv.org/abs/2501.03265 | arXiv | chapter-sourced |
| 16 | Edge AI cameras: why OEM partners choose on-device intelligence — https://www.adiance.com/blog/edge-ai-cameras-oem-on-device-intelligence-2026 | web | chapter-sourced |
| 17 | TCO for industrial assets 2026 (EaaS/OPEX pivot) — https://www.f7i.ai/blog/beyond-the-purchase-price-mastering-tco-total-cost-of-ownership-in-the-2026-industrial-landscape | web | chapter-sourced |
