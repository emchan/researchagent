# Ch 3 — Customer agentic deployments

[← Back to main report](#main)

## Named deployments
This chapter catalogs what is publicly documented about real agentic deployments as of the 2026-12-08 snapshot. The evidence hierarchy matters: a signed capacity agreement (OpenAI–AMD 6GW) is a different species of evidence than a press mention of "AI use cases." The table below keeps those separations visible in a confidence column, and every row's underlying figures were verified against the sources listed in the research partial (research/analysis-qwen4-35b-a3b-part1-2.html).

The deployments split into three archetypes: **capacity commitments** (GW-scale agreements between labs/foundations and silicon or cloud providers), **production use-case fleets** (an enterprise running hundreds of agent workloads on its own or rented infrastructure), and **controlled pilot patterns** (signed-mandate proofs-of-concept like JPMorgan's agentic-payments work with Hyundai Card and Kinexys). Buyers should locate themselves in one archetype before copying another's architecture.

<span class="figure-label">Ch 3 / Named deployments table</span>
| Customer | Cloud / provider | Public deployment | Workload | Infrastructure signal | Confidence |
|---|---|---|---|---|---|
| OpenAI | AMD (announced 2025-10-06, "AAI 2026 OpenAI update") | 6GW AMD GPU deployment; Helios racks online through deployment partners starting H2 2026 | Frontier training + inference | AMD Helios: 72× MI455X/rack, 31TB HBM4, ~2.9–3 EF FP4/rack; shipments began end Q3 2026 | reported (newsroom.amd.com; datacenterdynamics.com) |
| Meta | AMD | 6GW custom MI450 commitment | Frontier training + inference (Llama-class) | Dual-source posture alongside NVIDIA; custom silicon at GW scale | reported |
| Anthropic | AMD | Up to 2GW AMD capacity | Claude-class serving + training | One analysis notes the AMD order book is thinner than headlines imply | reported capacity; unverified order-book depth (ainvest.com) |
| JPMorgan Chase | Self-hosted + vendor mix (blocks outside agents) | 400+ production AI use cases by early 2026 (Forbes/Councils); another source: 450+ use cases, ~$1.5B annual value (neuralfactory.ai) | Agentic banking: risk, compliance, payments | ~$18B annual tech budget; blocks Meta Muse/Instinct-class agents from direct account access (CNBC 2026-10-13) | reported (conflicting counts presented both ways) |
| JPMorgan + Hyundai Card + Kinexys | JPMorgan payments network (Kinexys) | Agentic-payments PoC: digitally signed AI agent mandate managing Euro liquidity | Agentic treasury/payments | "Enforceable controls, not prompts" — mandate signing as the control primitive | reported (jpmorgan.com/payments/newsroom) |
| Cerebras (as supplier of inference capacity) | Cerebras (IPO'd; $40B+ market cap) | 750MW inference agreement disclosed in 2026 registration statement | High-throughput inference | Wafer-scale substrate; registration-statement disclosure = audited signal | reported (arXiv 2610.07094) |
| Government / regulated enterprise (general pattern) | Varies; often air-gapped or sovereign cloud | No single named public deployment verified in this pass | Compliance review, document agents | EU AI Act GPAI obligations live 2026-08-02; member-state sandboxes required (Art 57) | unverified — pattern inferred, see Ch 7 |

## Cloud homes and provider footprints
Where deployments live is as informative as their size. The hyperscalers have each picked a silicon posture: Google runs its own TPU stack (Ironwood, 7th gen, pods to 9,216 chips, $12/chip-hr on-demand us-central1 <span class="tag tag-reported">reported</span>); AWS ships Trainium3 (144GB HBM3e, 4.9 TB/s, 2.52 PFLOPS MXFP8/MXFP4 <span class="tag tag-reported">reported</span>) alongside NVIDIA-based instances; Microsoft couples Azure capacity with OpenAI's multi-vendor compute (including the AMD 6GW and NVIDIA Rubin generations). Meta is the outlier: a frontier lab that buys capacity directly at GW scale from AMD while also deploying NVIDIA — the template for dual-source fleets.

Neoclouds and specialist suppliers complicate the picture in useful ways. Groq was acquired for ~$20B <span class="tag tag-reported">reported</span> (newsletter.chipstrat.com), Cerebras went public with a disclosed 750MW inference agreement <span class="tag tag-reported">reported</span>, d-Matrix Corsair entered full production in June 2026 <span class="tag tag-reported">reported</span>, and SambaNova's three-tier memory architecture (520 MiB on-chip PMU SRAM + 64 GiB co-packaged HBM + up to 1.5 TiB DDR <span class="tag tag-reported">reported</span>) shows memory-hierarchy thinking applied to inference boxes. Public information about CoreWeave's and Lambda's specific customer rosters was not verified in this research pass and is therefore left <span class="tag tag-unverified">unverified</span> rather than guessed.

<span class="figure-label">Ch 3 / Provider footprints table</span>
| Provider | Named customer / partner | Deployment | Implied agent workload |
|---|---|---|---|
| AMD (silicon) via deployment partners | OpenAI (6GW), Meta (6GW custom MI450), Anthropic (≤2GW) | Helios racks (72× MI455X + 18 Venice EPYC; 31TB HBM4/rack) online from H2 2026; shipments began end Q3 2026 | Frontier training bursts + large-scale serving |
| Google Cloud | Internal + external tenants (Ironwood pods) | 7th-gen TPU pods to 9,216 chips; $12/chip-hr on-demand (us-central1) | Gemini-class serving; batch research agents |
| AWS | Anthropic and enterprise tenants (roster not fully verified here) | Trainium3 (144GB HBM3e) + NVIDIA-based capacity | Mixed: managed agent endpoints + rented GPU substrate |
| Microsoft Azure | OpenAI | ~$170B 2026 capex guidance (cut from prior outlook on third-party DC delays) | OpenAI serving at scale; enterprise agent platforms |
| Meta (self-build + AMD) | Internal | 6GW custom MI450 commitment | Llama-class training + product agents (Muse/Instinct — blocked by some enterprise banks) |
| Cerebras | Undisclosed inference customer(s) | 750MW inference agreement (2026 registration statement); IPO to $40B+ cap | Throughput-optimized inference |
| Groq (acquired) | Acquirer undisclosed in verified sources | ~$20B acquisition | Low-latency inference (pattern-level) |

## Workload families
Agentic workloads cluster into families with distinct shapes. The families below match the workflow chapters (Ch 19) and the benchmark coverage (Ch 8): coding agents, deep-research swarms, customer service, financial compliance, computer use, and data analysis — plus training/RL as the capital-intensive outlier. What differs between families is not the model but the session shape: where state lives (sandbox vs KV cache vs database), how bursts arrive, and what the failure mode costs.

Two families deserve special attention in 2026. Financial compliance workloads are the most contractible (JPMorgan's 400+/450+ use cases <span class="tag tag-reported">reported</span> prove production viability) and the most gated (outside agents blocked from account access <span class="tag tag-reported">reported</span>). Computer-use/browser agents are the least standardized: screenshot-heavy token patterns make them expensive per completed task, and benchmark coverage is weakest exactly where vendor claims are loudest.

<span class="figure-label">Ch 3 / Workload families table</span>
| Family | Named examples / benchmarks | Workload shape | What matters | Rack implication |
|---|---|---|---|---|
| Coding agents | Terminal-Bench 4.1 (66 tasks, hardened verifiers); SWE-bench Verified boards | Long-lived sandbox sessions, bursty tool calls, checkpoint/restore | Sandbox CPU density, storage IOPS, isolation tiers | Dense CPU sandbox pool + warm VM pool (Ch 15 Design C) |
| Deep-research swarms | τ²-bench knowledge-retrieval domain; research-swarm products (Ch 19) | Fan-out retrieval, merge, retry loops | Network egress, KV reuse, dedupe | Scale-out NIC headroom; snapshot/fork path (Ch 18) |
| Customer service | Ambient scribes (MedScribe; omission-blindness arXiv 2608.31016) | Streaming, region-pinned, escalation gates | Residency, audit trail, latency | Region-pinned inference + tamper-evident logs |
| Financial compliance | JPMorgan use-case fleet; Kinexys signed-mandate PoC | Deterministic gates, adversarial review, human approval | Enforceable controls, mandate signing | Key management + audit store as first-class rack services |
| Computer use | Browser-agent products (Ch 19 comparison) | Capture→model→execute loop; vision tokens | Vision token cost, loop latency | GPU near browser farm; egress shaping |
| Data analyst | Text-to-SQL + code sandbox patterns | Query, sandbox execution, validate, report | Sandbox safety, result validation | Shared with coding-agent pool |
| Training / RL | Frontier lab footprints (Ch 8) | Sustained multi-week jobs; checkpoint storms | Interconnect, HBM capacity, checkpoint bandwidth | Scale-up domain size; storage tiering |

## Evidence limits: announced vs shipped vs measured
Every deployment claim in this chapter is classified along three independent axes, because vendors and press mix them constantly: **announced** (a commitment or intention exists), **shipped** (hardware is delivered, installed, or in production), and **measured** (an audited or independent figure exists for what is actually running). The evidence class beats the announcement size: a registration-statement disclosure (Cerebras 750MW) outranks a GW headline, and a shipping date (Helios end Q3 2026) outranks both. The table below keeps the three axes separate per deployment and states what each evidence class does *not* show — the question buyers should ask before copying an architecture.

<span class="figure-label">Ch 3 / Evidence discipline table</span>
| Deployment | Announced | Shipped | Measured (independent) | What the evidence does not show |
|---|---|---|---|---|
| OpenAI × AMD 6GW | reported 2025-10-06 announcement | reported Helios racks online through deployment partners from H2 2026; shipments began end Q3 2026 | unverified none public | Installed rack count vs commitment, utilization, training-vs-inference split, per-rack power actually drawn |
| Meta 6GW custom MI450 | reported | unverified no independent shipping confirmation this pass | unverified | Whether "6GW" is committed power, delivered silicon, or both; timeline per GW |
| Anthropic ≤2GW AMD | reported capacity | unverified | unverified order-book depth disputed (ainvest.com analysis, unverified) | Order-book depth behind the headline; whether capacity is reserved, delivered, or scheduled |
| JPMorgan use-case fleet (400+/450+) | reported (conflicting counts shown both ways) | reported production use cases claimed (Forbes/Councils; neuralfactory.ai — secondary) | unverified no audited per-use-case figure | Infrastructure footprint, per-use-case ROI, which use cases are agents vs classic automation |
| Cerebras 750MW inference | reported | reported disclosed in 2026 registration statement | reported audited-class disclosure (highest evidence class in this chapter) | Customer identity, contract term, whether MW is committed or metered |
| Groq ~$20B acquisition | reported (newsletter.chipstrat.com — secondary) | unverified close terms not independently confirmed | unverified | Acquirer identity, what capacity moves with the deal |
| EU regulated pattern (public sector) | unverified pattern inferred from regulation (Ch 7) | unverified no single named deployment verified this pass | unverified | Everything deployment-side; only the rule dates are firm (GPAI obligations 2026-08-02; Art 57 sandboxes) |
The discipline this table enforces: never upgrade an evidence class by inference. An announced GW is not shipped capacity; a shipped fleet is not a measured benchmark; a measured vendor number is not an independent one. Ch 25's claim-patterns table turns the same discipline into detection tests; this chapter applies it deployment by deployment.

## 2026–2030 trajectory (with forecast vintages)
The trajectory below is an <span class="tag tag-estimate">estimate</span> synthesis, not a forecast: it extrapolates from verified 2026 anchors (capex guidance, HBM4 ramp, ERCOT queue, EU AI Act dates) and should be re-baselined each quarter. The "Forecast vintage" column names which vintage of forecast each row rests on, so a future re-baseline can say precisely what changed: vintage = the date and evidence base of the projection, not the period projected.

<span class="figure-label">Ch 3 / Trajectory table</span>
| Period | Workloads | Racks / memory | Facilities / power | Economics | Forecast vintage |
|---|---|---|---|---|---|
| 2026 H2 (actual/near-actual) | Compliance + coding agents in production; research swarms emerging | Helios MI455X shipping (end Q3); Rubin NVL144 volume production; HBM4 commercial (Samsung Feb) | ERCOT queue ~420–474 GW requested; PJM capacity at $325–333/MW-day caps | Guidance $700–828B; H1 actuals $301B — gap open | vintage 2026-Q4 (this book): shipping dates + published guidance + queue filings |
| 2027 | Agent mandates standardized (signed-agent pattern spreads beyond banks); Terminal-Bench-Science-class domain boards normalize | HBM4 allocation rationing eases as 3 suppliers scale; KV offload tiers become standard | Queue position = asset class; on-site generation contracts rise | estimate: guidance-to-actuals gap resolves via credit or cuts; cost/token falls faster than list prices | vintage 2026-Q4 analyst synthesis (this book); re-baseline quarterly |
| 2028 | Multi-agent swarms as default delivery for research/analyst work; computer-use standardized | Memory hierarchy (SRAM/HBM/DDR/NVMe) designed per workload family, not per vendor | Regulated air-cooled enterprise racks (Ch 15 Design D) as compliance niche | estimate: inference share shifts toward custom silicon; portability layer differentiates stacks | vintage 2026-Q4 judgment (this book); no primary source beyond 2027 |
| 2029–2030 | Agents as contracted counterparties (mandates, insurance, liability) | Unknown — depends on Ch 27 scenario (boom/bust/efficiency shock) | Unknown | unverified: beyond 2028 this table declines to forecast | no vintage — deliberate refusal; a forecast here would be unsourced |

<span class="figure-label">Ch 3 / Deployments at a glance infographic (interactive cards with confidence tags)</span>
<div class="cards">
  <a class="card" href="#ch-8-who-deploys-what" data-detail="OpenAI–AMD 6GW: announced 2025-10-06; Helios racks online through deployment partners from H2 2026. Confidence: reported (AMD newsroom; datacenterdynamics).">### OpenAI × AMD — 6GW <span class="tag tag-reported">reported</span><div class="small">Largest single announced agentic-compute commitment. See Ch 8 footprint table.</div></a>
  <a class="card" href="#ch-8-who-deploys-what" data-detail="Meta 6GW custom MI450 + dual-source NVIDIA posture. Confidence: reported.">### Meta — 6GW MI450 <span class="tag tag-reported">reported</span><div class="small">Dual-source template: buy from two silicon suppliers at once.</div></a>
  <a class="card" href="#ch-8-who-deploys-what" data-detail="Anthropic ≤2GW AMD; order book thinner than headlines per ainvest.com (unverified). Confidence: reported capacity / unverified depth.">### Anthropic — ≤2GW <span class="tag tag-reported">reported</span><div class="small">Skeptical read: headline GW ≠ shipped racks.</div></a>
  <a class="card" href="#ch-4-detailed-customer-needs-by-segment" data-detail="JPMorgan: 400+/450+ production use cases, ~$18B tech budget, blocks outside agents, signed-mandate PoC. Confidence: reported (conflicting counts both shown).">### JPMorgan fleet <span class="tag tag-reported">reported</span><div class="small">The gatekeeping enterprise: demand at scale, trust at zero.</div></a>
  <a class="card" href="#ch-8-who-deploys-what" data-detail="Cerebras: 750MW inference agreement disclosed in 2026 registration statement; IPO to $40B+. Confidence: reported (audited disclosure).">### Cerebras 750MW <span class="tag tag-reported">reported</span><div class="small">Registration-statement disclosure = highest evidence class.</div></a>
  <a class="card" href="#ch-7-compliance-and-legal-constraints-by-region" data-detail="EU public-sector pattern: GPAI obligations from 2026-08-02; sandboxes required (Art 57); transitional compliance by 2027-08-02 (Art 111(3)). Confidence: reported regulation; deployment pattern unverified.">### EU regulated pattern <span class="tag tag-unverified">unverified</span><div class="small">No single named deployment verified this pass; rules are (Ch 7).</div></a>
</div>

<div style="border:2px solid var(--accent);border-radius:10px;padding:10px 14px;margin:1.2em 0" data-detail="Three takeaways from Ch 3">
<span class="figure-label">Ch 3 / Key takeaways</span>

- **Evidence class beats announcement size.** A registration-statement disclosure (Cerebras 750MW) and a shipped-rack date (Helios end Q3 2026) are stronger evidence than GW headlines; the Anthropic order-book skepticism <span class="tag tag-unverified">unverified</span> shows why.
- **The gatekeeping enterprise is a deployment pattern, not an anomaly.** JPMorgan's block on outside agents + signed-mandate PoC defines how regulated buyers will admit agents; design for mandates from day one.
- **Trajectory is only honest to ~2027.** Beyond that, this chapter marks cells <span class="tag tag-estimate">estimate</span>/<span class="tag tag-unverified">unverified</span> on purpose; re-baseline quarterly against Ch 27 scenarios.

</div>
<div class="takeaways"><strong>Takeaways — Ch 3</strong>

- Evidence class matters more than announcement size: signed commitments and shipped deployments are stronger signals than broad press mentions.
- Documented deployments fall into capacity commitments, production enterprise fleets, and controlled pilots built around signed mandates.
- Where capacity lives is informative, because major providers have adopted different silicon and platform postures rather than a single template.
- The forward trajectory is a synthesis to be re-baselined regularly, with forecast vintage tracked so later revisions can explain what changed.
</div>
