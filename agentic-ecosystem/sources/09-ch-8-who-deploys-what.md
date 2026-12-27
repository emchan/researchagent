[← Back to main report](#main)

## Operator patterns
Agentic capacity is being deployed by four operator patterns, and the patterns are not interchangeable: **frontier labs** buy at GW scale and dual-source silicon; **hyperscalers** sell managed capacity and own-silicon inference; **neoclouds** resell substrate under financing pressure; **enterprises** gate agent admission harder than they buy capacity. The deployments table below maps each pattern to its hardware posture with a confidence column, because the evidence classes differ: capacity announcements (OpenAI–AMD), audited registration disclosures (Cerebras), and press-reported use-case counts (JPMorgan) prove different things.

The 2026 signature move is dual-sourcing at frontier scale. Meta commits 6GW of custom AMD MI450 capacity <span class="tag tag-reported">reported</span> while maintaining NVIDIA relationships; OpenAI's 6GW AMD deployment (announced 2025-10-06) sits alongside its Microsoft/NVIDIA footprint <span class="tag tag-reported">reported</span>. When the largest buyers hedge, every downstream buyer's negotiation position improves — but only if they can actually run two stacks, which is why portability (Ch 20) is the durable investment.

The enterprise pattern is the quiet one: JPMorgan's 400+/450+ production use cases <span class="tag tag-reported">reported</span> (conflicting counts, both shown) run on infrastructure the bank controls, with outside agents blocked from direct account access <span class="tag tag-reported">reported</span> (CNBC, 2026-10-13). Enterprises are not waiting for the ecosystem to mature; they are defining maturity as "admit agents only under mandates."

<span class="figure-label">Ch 8 / Deployments table</span>
| Operator | Agent pattern | Hardware posture | Confidence |
|---|---|---|---|
| OpenAI | Frontier training + serving; agent products at scale | 6GW AMD GPU deployment (announced 2025-10-06); Helios racks online through deployment partners from H2 2026; plus Microsoft/NVIDIA footprint | reported (newsroom.amd.com; datacenterdynamics.com) |
| Meta | Llama-class training + product agents (Muse/Instinct — blocked by some banks) | 6GW custom MI450 commitment; dual-source with NVIDIA | reported |
| Anthropic | Claude-class serving; agent products | Up to 2GW AMD capacity; order book thinner than headlines per one analysis | reported capacity; unverified order-book depth (ainvest.com) |
| Google | Gemini-class serving + internal agents | Own TPU stack: Ironwood pods to 9,216 chips; $12/chip-hr on-demand | reported (mlq.ai; developers.googleblog.com) |
| JPMorgan Chase | Agentic banking: risk, compliance, payments; outside agents blocked by default | Self-controlled fleet; ~$18B annual tech budget; 400+/450+ production use cases | reported (Forbes/Councils; neuralfactory.ai; CNBC) |
| Cerebras | Throughput inference supplier | 750MW inference agreement disclosed in 2026 registration statement; wafer-scale systems | reported (arXiv 2610.07094) — audited disclosure class |
| Neoclouds (CoreWeave, Lambda, peers) | Rented GPU substrate resale | Not verified in this pass — see Ch 23 bust-exposure table for the financing view | unverified |

## Frontier lab footprints
The frontier labs are the only buyers whose commitments are large enough to move silicon roadmaps. Three data points dominate 2026: OpenAI's 6GW AMD deployment, Meta's 6GW custom MI450 commitment, and Anthropic's up-to-2GW AMD capacity <span class="tag tag-reported">reported</span>. Add Google's internal TPU footprint (Ironwood, pods to 9,216 chips) and the AMD-anchored commitments total ≥14GW announced — against an AMD order book that one analyst considers thinner than headlines imply <span class="tag tag-unverified">unverified</span> (ainvest.com). Both readings can be true simultaneously: announcements are strategic signals (supplier leverage, talent signaling) as well as procurement intentions.

Revenue/compute signals are harder to verify than commitments; this chapter therefore reports what is disclosed and marks the rest. The Cerebras registration statement (750MW inference agreement, IPO to $40B+ market cap) is the highest-evidence-class disclosure in the set because it is audited; Groq's ~$20B acquisition <span class="tag tag-reported">reported</span> (newsletter.chipstrat.com) is a consolidation signal rather than a footprint.

<span class="figure-label">Ch 8 / Frontier lab footprint table</span>
| Lab | Revenue / compute signal | Commitments | Notes |
|---|---|---|---|
| OpenAI | Not verified in this pass (revenue figures out of scope) | 6GW AMD GPU deployment (announced 2025-10-06); Helios racks from H2 2026 via deployment partners | Multi-vendor posture: AMD + Microsoft/NVIDIA; announced capacity ≠ energized capacity |
| Meta | Capex guidance up to $145B for 2026 (Fortune) reported | 6GW custom MI450; dual-source NVIDIA | The dual-source template; custom silicon commitment at GW scale |
| Anthropic | Not verified in this pass | Up to 2GW AMD capacity | Order book thinner than headlines (ainvest.com) — unverified |
| Google DeepMind | Ironwood list price $12/chip-hr on-demand (us-central1) reported | Own TPU generations (7th-gen Ironwood); pods to 9,216 chips | Vertical integration: silicon → pod → managed service |
| Cerebras (supplier-lab hybrid) | IPO'd to $40B+ market cap | 750MW inference agreement disclosed in 2026 registration statement | Audited disclosure = strongest evidence class here |

## Hyperscaler platforms
The three US hyperscalers have converged on the same commercial goal — managed agentic capacity — with different silicon strategies. Google leads on vertical integration (Ironwood: dual-chiplet, 192GB HBM ~7.37 TB/s per chip, 2 TensorCores with four 256×256 MXU BF16 units, 4 SparseCores, 6 ICI links @200GB/s, 2,307 TFLOPS BF16 / 4,614 TFLOPS FP8 per chip <span class="tag tag-reported">reported</span>). AWS leads on merchant-silicon integration (Trainium3: 144GB HBM3e, 4.9 TB/s, 2.52 PFLOPS MXFP8/MXFP4 <span class="tag tag-reported">reported</span>). Microsoft couples Azure capacity with OpenAI's multi-vendor compute; its ~$170B 2026 guidance was cut on third-party data-center delays <span class="tag tag-reported">reported</span> — the clearest public evidence that facilities, not chips, gate expansion.

For buyers, the platform comparison matters less than the price floor each platform sets. Ironwood's $12/chip-hr on-demand list price is the only verified per-chip-hour anchor in this research pass; it anchors every other inference price conversation downward. The comparison table below keeps dimensions symmetric so no platform is scored on dimensions where data is missing.

<span class="figure-label">Ch 8 / Hyperscaler platform comparison table</span>
| Dimension | AWS | Azure / Microsoft | Google Cloud |
|---|---|---|---|
| Own-silicon inference | Trainium3: 144GB HBM3e, 4.9 TB/s, 2.52 PFLOPS MXFP8/4 reported | unverified (Maia-class efforts not verified this pass) | Ironwood: 192GB HBM ~7.37 TB/s/chip; 2,307 TFLOPS BF16 / 4,614 FP8 reported |
| NVIDIA posture | NVIDIA-based instances alongside Trainium | Azure + OpenAI multi-vendor compute (Rubin generation entering volume production 2026) | NVIDIA available; TPU-first for own workloads |
| Scale-up fabric | Trainium3 interconnect (details not verified this pass) | NVLink6 class via Rubin NVL144 (260TB/s/rack) reported | ICI: 6×200GB/s per chip; pods to 9,216 chips reported |
| 2026 capex signal | Part of $700–828B combined guidance (Fortune) reported | ~$170B guidance (cut from prior outlook; DC delays) reported | Up to $205B guidance reported |

## Managed pricing
Pricing in this section is a snapshot with a hard date caveat: figures were verified 2026-12-08 and managed prices move with capacity, commitments, and promotional posture. The only verified per-unit anchor is Google's Ironwood on-demand list price ($12/chip-hr, us-central1) <span class="tag tag-reported">reported</span>; everything else in the table is either a commitment figure (Cerebras 750MW) or explicitly not captured. Do not extrapolate a token price from a chip-hour price without knowing the model, batch shape, and KV strategy — Ch 25's claim audit is the right lens for vendor per-token marketing.

<span class="figure-label">Ch 8 / Managed pricing table (indicative snapshot — date caveat 2026-12-08)</span>
| Offering | Indicative price | Basis / caveat | Confidence |
|---|---|---|---|
| Google Cloud TPU Ironwood | $12 / chip-hr on-demand (us-central1) | List price; committed-use and regional prices differ; snapshot 2026-12-08 | reported (mlq.ai; developers.googleblog.com) |
| AWS Trainium3 instances | Not captured in this pass | Console pricing varies by commitment; check at purchase | unverified |
| Azure / OpenAI serving | Not captured in this pass | Enterprise agreements typically confidential; capex guidance (~$170B) is the public signal instead | unverified |
| Cerebras inference capacity | 750MW agreement (capacity-scale, not per-unit) | Disclosed in 2026 registration statement — audited class | reported (arXiv 2610.07094) |
| Neocloud GPU-hours | Not captured in this pass | Highly promotional/commitment-dependent; re-check per vendor | unverified |

## Named enterprise customers
Enterprise evidence in 2026 is strongest in financial services, which is also where the gating patterns are most mature. JPMorgan is the anchor case: 400+ production AI use cases by early 2026 (Forbes/Councils) or 450+ with ~$1.5B annual value (neuralfactory.ai) — present both, tag both, and note that even the bank's own communications don't agree on the count <span class="tag tag-reported">reported</span>. The block on outside agents (Meta's Muse, Instinct-class) from directly accessing accounts <span class="tag tag-reported">reported</span> is the clearest statement by any enterprise that agent admission control, not model quality, is the binding constraint.

The Kinexys/Hyundai Card agentic-payments PoC — a digitally signed AI agent mandate managing Euro liquidity <span class="tag tag-reported">reported</span> — is the first widely documented instance of the pattern this book expects to spread: agents admitted as *contracted counterparties* with cryptographic mandates rather than trusted services. Benchmark evidence (Ch 2/Ch 9 context) supports the caution: SWE-bench Verified spreads of ~15 points across harnesses <span class="tag tag-reported">reported</span> mean enterprises cannot outsource trust to leaderboards; they must build the gate.

<span class="figure-label">Ch 8 / Named enterprise customers table</span>
| Cloud / provider context | Customer | Reported outcome |
|---|---|---|
| Self-controlled fleet (multi-vendor) | JPMorgan Chase | 400+ production AI use cases by early 2026 (Forbes/Councils); alternative count 450+ with ~$1.5B annual value (neuralfactory.ai); outside agents blocked from account access (CNBC 2026-10-13) |
| JPMorgan payments network (Kinexys) | Hyundai Card + JPMorgan | Agentic-payments PoC: digitally signed AI agent mandate managing Euro liquidity; doctrine: "enforceable controls, not prompts" |
| AMD (via deployment partners) | OpenAI | 6GW deployment announced; Helios racks online from H2 2026 |
| AMD (direct commitment) | Meta; Anthropic | 6GW custom MI450; up to 2GW respectively |
| Self / wafer-scale | Cerebras inference customer(s) | 750MW agreement disclosed in registration statement; customer identity not disclosed in verified sources |

<div style="border:2px solid var(--accent);border-radius:10px;padding:10px 14px;margin:1.2em 0" data-detail="Three takeaways from Ch 8">
<span class="figure-label">Ch 8 / Key takeaways</span>

- **Dual-sourcing is now the frontier-lab template.** Meta (NVIDIA + 6GW MI450) and OpenAI (AMD 6GW + Microsoft/NVIDIA) hedge by design; buyers should expect supplier leverage to improve — if they can run two stacks.
- **One verified price anchor beats ten marketing per-token claims:** Ironwood $12/chip-hr <span class="tag tag-reported">reported</span>. Everything else in the pricing table is marked unverified on purpose.
- **Enterprise trust is built, not inherited.** JPMorgan blocks outside agents and uses signed mandates (Kinexys/Hyundai Card) — the admission-control pattern other regulated industries will copy.

</div>
<div class="takeaways"><strong>Takeaways — Ch 8</strong>

- Operator patterns are not interchangeable: labs buy capacity at very large scale, hyperscalers sell managed platforms, neoclouds resell substrate under financing pressure, and enterprises gate agent admission.
- Dual-sourcing has become the template among the largest buyers, improving leverage for those able to operate across more than one stack.
- Most managed-pricing claims remain unverified, so a small number of credible price anchors are worth more than broad marketing comparisons.
- Regulated payments point toward admitting agents as contracted counterparties with cryptographic mandates rather than as implicitly trusted services.
</div>

<a id="who-rents-spacex"></a>
## Who rents from SpaceX (Starlink capacity, Starshield, launch)
SpaceX's 2026 customer base splits into three rental markets: <b>connectivity</b> (Starlink
consumer/enterprise/mobility subscriptions and Starshield government contracts), <b>launch</b>
(dedicated missions and rideshare slots), and <b>spectrum</b> (the FCC-approved EchoStar 65 MHz
transfer adds capacity SpaceX leases out as service). For the agentic ecosystem the relevance is
twofold: Starlink is the default backhaul for remote/off-grid edge racks (Ch 11, Ch 14), and
space-based compute is becoming an agentic frontier (Planet Labs + Google <i>Project Suncatcher</i>
flies Google TPUs in orbit, launched on SpaceX Transporter-18).

<div class="tablewrap scrollmax freeze-first">
| Rental market | Named renters / customers | What is rented | Source (2026) | Confidence |
|---|---|---|---|---|
| Aviation connectivity | American Airlines (>500 narrowbodies from Q1 2027); Lufthansa Group (850 aircraft by 2029); Vietjet (120 aircraft); Southwest, Virgin Atlantic, Iberia, Aer Lingus | In-flight Starlink Wi-Fi (enterprise fleet agreements) | aa.com, Lufthansa newsroom, Vietjet | high |
| Maritime connectivity | Angelicoussis Group (140+ vessels); Maersk; Carnival; cruise & fishing fleets | Starlink maritime / high-performance service packages | Starlink case study, SpaceX S-1 | high |
| Government / defense | U.S. Space Force (Starshield, >$6B multi-year LEO comms + sensing); U.S. Navy COMSUBLANT (Global Priority 10TB packages); NRO (NROL-95, NROL-136 launches) | Starshield secure network; Starlink service packages; dedicated national-security launches | SpaceX Q2/Q3 2026 results; GovTribe SOW; NRO press | high |
| Mobile network partners | SoftBank, NTT Docomo, Spark NZ (Starlink Mobile / direct-to-device) | Carrier partnerships for satellite-to-cell service | SpaceX Q2 2026 results | medium |
| Launch — dedicated | NASA (CCtCap Crew-15/16/17 mod, $946M; total $5.92B; Roman Space Telescope); NRO; USSF | Falcon 9 / Crew Dragon missions | NASA | high |
| Launch — rideshare | 391 operators / 63 countries / 1,736 spacecraft across 24 rideshare missions; named: Planet Labs + Google (Suncatcher), Iceye, Satellogic, Tomorrow.io, Spire, Unseenlabs, Kepler, Loft Orbital; aggregators Exolaunch, SEOPS, D-Orbit, Maverick | Transporter / Bandwagon rideshare slots | Polaris Intelligence, Exolaunch, Via Satellite | high |
| Consumer connectivity | 13.6M subscribers (Q3 2026), ARPU $69/mo | Residential / roaming Starlink service | SpaceX Q3 2026 results | high |</div>
**Takeaways — who rents from SpaceX**

- Connectivity is now the largest revenue line (Q3 2026: $5.2B connectivity vs $1.1B launch), and its renters are fleets (aviation/maritime) and governments, not just consumers.
- Rideshare has become the on-ramp for agent-adjacent space assets: 78% of rideshare spacecraft are commercial and EO/sensing constellations (Iceye, Satellogic, Spire) ride Falcon 9 roughly every 4 months.
- Starshield (>$6B, U.S. government) makes SpaceX a sovereign-grade connectivity vendor — relevant to Ch 7 compliance analysis for agentic deployments in regulated domains.

;</section>
<section class="chapter" id="ch9">
