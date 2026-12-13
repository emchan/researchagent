# Academic-survey prose for each findings-table row (f01-f28).
# Constraint (host directive 2026-12-12): every paragraph is grounded strictly in the
# corresponding findings-table row + its cited sources; no invented facts/numbers/dates.
# Keys are zero-padded finding ids used by the findings table (f01..f28).
# Each value is a list of 2-3 paragraphs (strings); paragraphs are separated by blank lines
# in the rendered report.

PROSE = {}

PROSE["f01"] = [
    "The EU AI Act's general-purpose AI (GPAI) obligations became enforceable in stages through 2026: Commission/AI Office supervisory powers and Article 50 transparency duties from 2026-08-02, with fines of up to EUR 15M or 3% of global turnover for GPAI providers and transitional compliance dates running to 2027-08-02 (member-state sandboxes required). This is the first horizontal AI statute whose enforcement machinery (not merely its text) is operating.",
    "Why it matters: compliance becomes a product requirement rather than a legal afterthought, and the penalty ceiling is indexed to global turnover, so the exposure scales with the same capital concentration documented in f08. Evidence: the Commission digital-strategy pages and presscorner release IP_26_1714 (2026-07-31), corroborated by law-firm summaries (taylorwessing.com), accessed 2026-12-08. Confidence is tagged verified for the legal instruments themselves; enforcement action against a major provider had not occurred at the snapshot date, so the disruptive read (category reshaping of compliance functions) is an argued assessment, not a measurement.",
    "What would change the assessment: a first enforcement action with a published penalty, or evidence that member-state sandboxes fail to materialise on schedule, would either sharpen or soften the predicted category reshaping.",
]

PROSE["f02"] = [
    "HBM4 entered volume shipment with an interface that roughly doubles the per-stack bus: 2,048-bit per stack, with Samsung announcing commercial parts in February 2026 (11.7 to 13 Gbps/pin, 3.3 TB/s per stack, about 2.7x HBM3E) and Micron shipping 36 GB 12-high HVM (>11 Gb/s, +20% efficiency). SK Hynix participation completes a three-supplier market for the bandwidth that dominates inference throughput.",
    "Why it matters: memory bandwidth is the binding resource for both training and inference (see the llm/ project's MoE expert-placement analysis), so interface doubling resets the economics of what fits in a rack and which accelerator generations become competitive. Evidence: supplier announcements (news.samsung.com), trade press (electronicsweekly 2026-03, globenewswire) and Counterpoint-derived aggregator coverage (siliconanalysts), accessed 2026-12-08; confidence is reported (supplier-announced with aggregator corroboration), not independently benchmarked.",
    "What would change the assessment: third-party bandwidth benchmarks of shipping HBM4 systems, or a supplier miss on 2026-2027 volume commitments, would move this finding from reported toward verified or would expose the supply-crunch dynamics documented in f23.",
]

PROSE["f03"] = [
    "CXL memory expansion reached named production deployments in 2026: Meta's Vistara fleet uses Type-3 CXL 2.0/1.1 devices with recycled DDR4 on 2x72-bit channels at 3200 MT/s; Alibaba runs PolarDB on CXL 2.0 switch-attached memory; Marvell's Structera S 20256 controller is in production with S 302 following (Montage Technology announced CXL 2.0 controller samples 2026-07-31).",
    "Why it matters: pooled and tiered memory changes the rack bill of materials and creates a new supplier class (switches, controllers, pooling software) alongside the DRAM vendors. The Meta case is notable because it reuses retired DDR4, decoupling capacity growth from new-fab DRAM supply (f02/f23). Evidence: siliconandsystems.com, digitalelectronics 2026-11, marvell.com, montage-tech.com, accessed 2026-12-08; confidence reported — named deployments exist, pool-scale economics do not yet.",
    "What would change the assessment: CXL 3.1 pooled sleds arriving on the 2027 timeline (f24) with published latency/capacity economics would convert this from 'production niches' to 'rack component'; persistent pool underutilisation would argue the opposite.",
]

PROSE["f04"] = [
    "Frontier-model launch posts in late 2026 lead with long-horizon agent capability and reliability metrics rather than static benchmark scores, and open-weight families now top some agent leaderboards — Qwen3.5-397B-A17B is reported at 87.9% tau2-bench text pass^1.",
    "Why it matters: when vendors market agents instead of scores, the differentiation moves to harnesses, verification and deployment engineering — the layers where the applications/ project documents the production gap (f11). The open-weight result also feeds f25 (parity trajectory). Evidence: launch-post aggregation (aiagentinterviews.com Sep-Nov 2026), cekura.ai, brightsentience.com, accessed 2026-12-08; confidence reported — board positions move faster than this report's snapshot.",
    "What would change the assessment: a frontier release that re-centres static benchmarks would suggest the agent framing is marketing; sustained open-weight tops on agent boards would firm up f25.",
]

PROSE["f05"] = [
    "Evaluation practice is industrialising: Terminal-Bench 4.1 hardened verifiers, tau-bench's pass^k reliability metric, unseen-configuration protocols (AKA), rolling task sets, and documented board divergence (SWE-bench scores ranging 76.8-98.2% depending on harness) with evaluator-disagreement studies.",
    "Why it matters: measurement integrity becomes a purchasing criterion. When the same model scores 76.8% or 98.2% on 'the same' benchmark depending on harness, the harness is part of the product; eval vendors and harness maintainers become a layer in the stack. Evidence: applications/PROGRESS.md fact base (snorkel, llmbenchmark, benchleader, theaggregate, kaggle, arXiv 2611.14581), accessed 2026-12-08; confidence verified for the pattern (sources checked across boards).",
    "What would change the assessment: board convergence on pass^k + rolling sets would confirm industrialisation is stabilising; further fragmentation would raise the cost of every comparison and strengthen the case for attribution records (recommendation 1).",
]

PROSE["f06"] = [
    "Kernel-optimization agents are now evaluated on open benchmarks with real workflow gating: AgentKernelArena (196 tasks, full agent workflows, gated checks) reports mean speedups of 6.89x/6.69x/2.13x across backends, and PyTorch-to-HIP translation is tested on unseen shapes for correctness. AMD's MOAT programme (f: hwaccel/docs/drivers.md) applies the same agent-pipeline pattern to 127 CUDA-to-HIP porting tasks at scale.",
    "Why it matters: the kernel-expertise bottleneck shifts from individual experts to pipeline design — the human role becomes approval and fault-pattern curation rather than hand-written PTX. Evidence: arXiv 2605.16819 (abstract primary-checked 2026-12-08), github.com/AMD-AGI/AgentKernelArena, rocm.blogs.amd.com; confidence reported — vendor-affiliated results.",
    "What would change the assessment: independent reproduction of the speedups, or agent-generated kernels shipping in production inference stacks, would move this toward verified; systematic correctness failures on unseen shapes would justify the gating emphasis.",
]

PROSE["f07"] = [
    "Security-bug-finding agents have confirmed real zero-days at disclosure scale: an ICLR 2026 paper reports 34 confirmed zero-days responsibly disclosed, and a benchmark family (SEC-bench, CVE-Bench — cited 157 times, CyberGym, CyberExplorer, SecTest-Eval) now measures autonomous exploitation and patch generation.",
    "Why it matters: the supply of vulnerabilities changes on both sides — defenders gain authorized-scope pipelines, while disclosure economics and maintainer burden shift. This is the clearest case in the table where capability is demonstrated (confirmed CVEs) rather than forecast. Evidence: proceedings.iclr.cc, arXiv 2605.26548, arXiv 2602.08023, vendor repos, accessed 2026-12-08; confidence reported.",
    "What would change the assessment: a major incident attributable to agent-discovered vulnerabilities at scale, or a collapse in disclosure rates, would reweight the disclosure-economics claim.",
]

PROSE["f08"] = [
    "Hyperscaler 2026 capital-expenditure guidance aggregates to roughly $700-828B (Amazon ~$220B, Alphabet <=$205B, Microsoft ~$170B after a data-centre-delay cut, Meta <=$145B, SpaceX <=$88B), against a documented ~$1T market-value erase on capex fears.",
    "Why it matters: capital allocation of this size prices a decade of infrastructure and concentrates counterparty risk; the Microsoft cut is the kind of signal the monitoring table tracks (quarterly guidance cuts would confirm bust-exposure scenarios). Evidence: fortune.com 2026-10-31, walnutinvest.com, io-fund.com, gpusmith.com, datacentres.com, accessed 2026-12-08; confidence reported — guidance figures are company statements aggregated by press.",
    "What would change the assessment: two consecutive quarters of guidance cuts, or credit-stress events among neoclouds, would move the concentration-risk read from argued to evidenced.",
]

PROSE["f09"] = [
    "Rack power density has roughly a tenfold range in four years: 30-40 kW (Hopper era) to 120-142 kW (GB200/GB300 NVL72), 156-227 kW (Vera Rubin profiles), and ~600 kW (Rubin Ultra 'Kyber' class), with facility designs moving to 800 VDC distribution. ERCOT's large-load queue holds ~420-474 GW of requests against ~9 GW energised.",
    "Why it matters: when grid interconnection, not silicon, sets the deployment pace, siting becomes an asset class and the utility relationship becomes the core business constraint (f27). Evidence: agentic-ecosystem research partials (ERCOT/PJM, rack generations) accessed 2026-12-06/08, datacenterdynamics, techpowerup; confidence reported for power figures (vendor/press), queue figures from RTO coverage.",
    "What would change the assessment: queue-reform outcomes in RTO/ISO dockets, or facility standards hardening around 800 VDC, would convert the structural inference (f27) from guess toward evidenced.",
]

PROSE["f10"] = [
    "Fixed-performance inference pricing has fallen at a median 50x/year (Epoch AI via straitly), with optimised environments approaching $0.40/Mtok and DeepSeek V4.1 Flash listed at $0.15-0.30/Mtok, while usage grows (Jevons effect).",
    "Why it matters: per-token price collapse shifts value capture toward orchestration, verification and governance — layers that do not compete on price. Evidence: epochai.substack.com, straitly.ai, acquinox.capital, thoughtworks, arXiv 2601.21839/2603.28576, accessed 2026-12-08; confidence reported — trend multi-source, specific $/Mtok figures vary by provider.",
    "What would change the assessment: a sustained price rise for frontier API access, or evidence that price collapse halts usage growth, would falsify the Jevons framing.",
]

PROSE["f11"] = [
    "Enterprise agent adoption surveys double year-over-year in some strata (McKinsey State of AI 2026: 40% of >$1B-revenue organisations scaling agents, up from 27%; small organisations flat; Gartner CIO survey: 37% deployed, up from 17%), while only ~5% of custom enterprise AI tools reach production.",
    "Why it matters: the adoption gap is the finding — governance and production engineering, not model capability, is the limiter for most organisations. Evidence: mckinsey.com State of AI 2026, marketsplash (Gartner survey), prefactor.tech, mavenagi.com, buttondown field guide, accessed 2026-12-08; confidence reported — survey aggregations are secondary.",
    "What would change the assessment: production-rate statistics (share of pilots reaching production) moving materially in the 2027 survey cycle would reweight the gap claim.",
]

PROSE["f12"] = [
    "China's two-stack bifurcation is documented by the first domestic-AI-chip 'secure and reliable' procurement list (nine options; Hygon, Iluvatar, MetaX, Moore Threads named; Cambricon/Kunlunxin absent per Tom's Hardware) alongside CRS reporting (R48642) that any procurement decision carries export-control and compatibility consequences.",
    "Why it matters: two hardware stacks with separate roadmaps fragment the supplier base and make compliance a procurement variable; list membership conflicts between sources are exactly why this row is tagged mixed. Evidence: tomshardware.com, scmp.com, congress.gov CRS R48642, siliconanalysts.com, accessed 2026-12-08.",
    "What would change the assessment: an official gazette version of the list, or observable procurement volumes per stack, would resolve the membership conflicts.",
]

PROSE["f13"] = [
    "The agent-interoperability standards race has two poles: MCP (Anthropic, Nov 2024) for agent-to-tool and A2A (Google, Apr 2025) for agent-to-agent, now under the Linux Foundation with >150 organisations and enterprise production use in its first year.",
    "Why it matters: protocol owners and registry layers become control points analogous to API gateways; the agentic-ecosystem/ project tracks the production patterns (auth, idempotency, rollback) that sit on top. Evidence: linuxfoundation.org press, a2a-protocol.org, architecture.learning.sap.com, arXiv 2606.31498, cacm.acm.org, accessed 2026-12-08; confidence reported.",
    "What would change the assessment: a third proprietary protocol gaining production share, or a standards-body consolidation, would change where the control points sit.",
]

PROSE["f14"] = [
    "Open-weight licensing has tiered: mid-size families ship under MIT/Apache/OpenMDW (DeepSeek-V4.1-Flash, GLM-5.3-Flash, MiMo-V2.6, Qwen3.8-27B, gpt-oss, Gemma 4, Nemotron) while flagships carry custom licenses (e.g. the Kimi K3 License).",
    "Why it matters: license is the moat and the lever — deployment freedom varies by tier, and compliance tooling becomes a procurement requirement. Evidence: gpuwerk.com, 9io.ai, krazimo, secondtalent, prompt20 (aggregator license tables), accessed 2026-12-08; confidence reported.",
    "What would change the assessment: a flagship moving to a permissive license, or a mid-size family adding use restrictions, would shift the tier boundary.",
]

PROSE["f15"] = [
    "SRAM/dataflow inference challengers are consolidating: Groq was reported acquired for ~$20B (chipstrat; primary confirmation pending; a DOJ probe and congressional inquiry also reported), while Cerebras IPO'd at $40B+ capitalisation with a 750 MW inference agreement.",
    "Why it matters: the vendor landscape for latency-sensitive inference reshuffles around acquisitions and capital markets rather than product cycles alone. Evidence: newsletter.chipstrat.com, arXiv 2610.07094, tensorcore.si, mlq.ai, accessed 2026-12-08; confidence reported — the acquisition figure awaits primary confirmation.",
    "What would change the assessment: a primary filing confirming (or contradicting) the Groq terms; Cerebras delivery volumes against the 750 MW agreement.",
]

PROSE["f16"] = [
    "Physical AI is partially past the pilot phase: IDC reports industrial manufacturing scaling fastest (automotive, 3C electronics, warehousing); McKinsey documents value expanding beyond hardware; Figure humanoids are at commercial deployment sites (fortune.com 2026-11-23).",
    "Why it matters: simulation-to-real transfer and fleet data become rack-level workload classes; deployment evidence is still pilot-scale, hence the mixed tag (vendor optimism vs deployment reality). Evidence: idc.com, mckinsey.com, fortune.com, arXiv 2607.01088, aws.amazon.com, cset.georgetown.edu, accessed 2026-12-08.",
    "What would change the assessment: fleet-size disclosures or unit-economics publications from deployment sites would move this toward verified.",
]

PROSE["f17"] = [
    "Medical ambient scribes scale, with omission as the dominant error class: judges verify presence but not absence of documentation errors (arXiv 2608.31016), and npj Digital Medicine documents scaling barriers (s41746-026-02554-0); PhysicianBench and vendor systems (vals.ai MedScribe) enter the picture.",
    "Why it matters: documentation-labour shifts to clinicians plus EHR-vendor integration, and liability frameworks have not caught up with omission errors. Evidence: arXiv 2608.31016, nature.com, PMC13052704, vals.ai, accessed 2026-12-08; confidence reported.",
    "What would change the assessment: malpractice rulings on scribe omission, or a published omission-rate study, would reweight the risk assessment.",
]

PROSE["f18"] = [
    "RTL generation is being benchmarked as a cluster (VerilogEval v2, RTLLM 2.0, CVDP, ChipBench) with formal assurance via Lean: LeanHardware (arXiv 2612.05355) evaluates 329 designs, and RTL-BenchLS reports 10k+ formally verified designs.",
    "Why it matters: hardware design labour is assisted, and formal-methods tooling demand rises with it; the isa-sage/ and tensorverify/ projects in this repo track the verification-side evidence. Evidence: arXiv 2612.05355, 2606.08976, 2603.11287, 2607.22759, 2604.11615; ieee critical review; accessed 2026-12-08; confidence reported.",
    "What would change the assessment: tape-outs of agent-generated RTL with published silicon results would move this toward verified.",
]

PROSE["f19"] = [
    "Deep-research agent benchmarks have matured: BrowseComp reports ~51.5% deep-research accuracy against a 70.8% human give-up rate; DeepResearch Bench (ICLR 2026, cited 295) adds RACE facets; QUEST synthetic-task training yields Quest-35B at 64.6% BrowseComp.",
    "Why it matters: research labour is assisted and citation-failure modes become measurable; the knowledge-work tooling market grows around these gaps. Evidence: openai.com/index/browsecomp, deepresearch-bench.github.io, arXiv 2605.24218, 2607.21461, 2602.22675, accessed 2026-12-08; confidence reported.",
    "What would change the assessment: a board where agents exceed human give-up thresholds on open tasks would shift the labour-substitution read.",
]

PROSE["f20"] = [
    "Customer-support metrics are unstable: resolution-rate medians range 58.2-75% by metric name (a 17-point spread), published ranges span 15-98.3% across 195 deployments, and top-vs-bottom quartiles differ 59% vs 22%, with 74% rollback rates reported in some fields.",
    "Why it matters: metric hygiene becomes a procurement skill; buyers cannot compare vendors without attribution records (recommendation 1). Evidence: myaskai.com, lorikeetcx.ai, gamut.so, supportrequest.ai, mavenagi.com, accessed 2026-12-08; confidence reported.",
    "What would change the assessment: a standardised resolution-rate definition gaining adoption would compress the spread.",
]

PROSE["f21"] = [
    "Z-Angle Memory (ZAM) has a prototype path: an Intel + SAIMEMORY (SoftBank) agreement dated 2026-02-02/03, a 9-layer prototype demo, and vendor-flavored claims of 2-3x capacity, greater bandwidth and ~half power vs HBM.",
    "Why it matters: if commercialised, ZAM changes memory tiering economics and KV-cache placement (f24); static timing and packaging questions remain. Evidence: saimemory.co.jp press 20260203_01, hpcwire 2026-02-05, tomshardware, trendforce 2026-02-11, museum.vlsi.kr, accessed 2026-12-08; confidence guess (commercialisation path) with reported prototype claims.",
    "What would change the assessment: a shipping product with third-party benchmarks would move this to reported/verified; silence through 2027 would justify downgrading.",
]

PROSE["f22"] = [
    "Roadmap reporting places Rubin Ultra 'Kyber'-class racks at ~600 kW with 800 VDC facility-to-rack distribution; the 54 V busbar copper-mass motivation (~200 kg/MW) is part of the same facility redesign pressure as f09.",
    "Why it matters: facility electrical standards set by a single vendor roadmap become de facto industry standards unless competitors diverge; the guess tag reflects that roadmap language is not committed shipment. Evidence: agentic-ecosystem research partials (MaxLPS/Max-Q/Max-P profiles), vendor roadmap coverage, accessed 2026-12-06/08.",
    "What would change the assessment: a shipping Kyber-class installation with published facility specs, or a competing rack standard from another vendor.",
]

PROSE["f23"] = [
    "HBM4 supply is reported sold out through 2027 with pricing power on the supplier side (Samsung 2027 HBM sold out; HBM4 sales up 3x).",
    "Why it matters: memory pricing power reshapes accelerator BOMs and pushes second-source qualification; it interacts with f02 (interface doubling) and f24 (CXL as pressure valve). Evidence: shattered.io, siliconanalysts, safeguard.sh, accessed 2026-12-08; confidence reported.",
    "What would change the assessment: spot pricing appearing below contract levels would falsify the sold-out claim (monitoring table).",
]

PROSE["f24"] = [
    "CXL 3.1 silicon is sampling (Samsung/Micron/SK hedges 2026) with volume pooled-memory sleds expected in 2027, making pooled/disaggregated memory a rack component.",
    "Why it matters: memory tiering economics change for KV caches and expert weights (the llm/ project's MoE placement analysis is the companion view); new rack components and policy tooling follow. Evidence: zhongxindata.hk, cxlcloud.com, cloudrps.com, accessed 2026-12-08; confidence reported (secondary).",
    "What would change the assessment: published pooled-sled latency/capacity economics from a production deployment.",
]

PROSE["f25"] = [
    "Open-weight families are competitive on agent boards: Qwen3.5-397B-A17B tops tau2-bench text pass^1 (87.9%), and GLM-5.2 (78.7%) and DeepSeek V4 Pro (77.6-96.4% by board) are competitive on SWE boards.",
    "Why it matters: if parity holds across boards, closed-API margin structure faces pressure and deployment freedom rises (f14 license tiering is the lever). Evidence: cekura.ai, llmstiger, theaggregate, gpuwerk license tables, accessed 2026-12-08; confidence guess — a trajectory extrapolation from current board positions, deliberately tagged as such.",
    "What would change the assessment: closed labs re-accelerating on agent boards in the 2027 cycle would falsify the parity trajectory.",
]

PROSE["f26"] = [
    "Native 1-bit/ternary acceleration is at the research stage: BitNet b1.58 ternary weights exist with Microsoft CPU kernels and NPU/GPU support 'coming'; research accelerators explore lookup-table 1.58-bit hardware (arXiv 2604.25183, 2612.09494).",
    "Why it matters: if native hardware lands, memory-bandwidth assumptions change fundamentally (f02/f23 are the counterweight); disruption is not assessable until shipping silicon exists. Evidence: github.com/microsoft/BitNet, arXiv 2604.25183, 2612.09494, accessed 2026-12-08; confidence guess.",
    "What would change the assessment: a shipping accelerator with published ternary-weight throughput would move this to reported.",
]

PROSE["f27"] = [
    "Grid-constrained AI siting and 800 VDC facility standardisation is a structural inference from f09/f22: queue position becomes a scarce asset, facility electrical resets follow rack power, and PUE/TCO renegotiation spreads to utility contracts.",
    "Why it matters: where compute lives stops being a cost-minimisation question and becomes an interconnection-timing question. Evidence: ERCOT/PJM coverage via research partials; facility vendor roadmaps; confidence guess (structural inference).",
    "What would change the assessment: queue reform outcomes in RTO/ISO dockets; facility standards hardening around 800 VDC would confirm, stalled queues without reform would falsify.",
]

PROSE["f28"] = [
    "This speculative note (included per the README's speculative-findings rule, low confidence) anticipates compute-as-utility market structures: spot markets for agent workloads, registry-based agent discovery (f13), and memory-as-service pooling (f24).",
    "Why it matters: it is the long-horizon synthesis of f13/f24/f25 trajectories; the table keeps its impact/disruption cells 'unknown — not assessable on current evidence' rather than inventing scores. Evidence: synthesis of f13/f24/f25; confidence guess (low).",
    "What would change the assessment: any of f13/f24/f25 failing to mature would justify ignoring this note; otherwise it stays a monitoring placeholder.",
]

# --- Section-level prose rewrites (academic-survey register) ---

EXEC_SUMMARY = [
    "This report scans the disruptive-technology horizon around large language models as of the 2026-12-08 snapshot. Its method, per the project README, is source-first: every finding carries an explicit confidence tag (verified / reported / guess), a what-would-change-assessment cell, and citations to primary or trade sources; vendor roadmap language is never converted into committed shipment. Twenty-eight findings span the seven required timeframe categories, each scored separately for impact, industry disruption, and confidence — the three axes are kept independent because a verified finding can be low-disruption and a guess can be high-disruption.",
    "Four structural themes organise the table. First, measurement: evaluation practice is industrialising (f05, f19, f20), which shifts competitive differentiation toward harnesses, verification and governance rather than raw scores. Second, physical limits: rack power density, grid interconnection and memory supply (f02, f09, f22, f23, f27) have become the pacing items, moving siting and utility relationships into the centre of deployment strategy. Third, authority: regulatory enforcement (f01) and agent-interoperability standards (f13) are becoming control planes that shape who can deploy what. Fourth, labour: agent pipelines for kernels (f06), security research (f07), RTL (f18), research synthesis (f19) and clinical documentation (f17) are measurably changing what experts do, with the human role shifting toward approval, fault-pattern curation and verification.",
    "The distinction between what is already implemented, what is currently unfolding, and what is guessed is the report's primary analytic device: of the 28 findings, 3 are tagged already implemented (f01-f03), 17 currently unfolding (f04-f20), and the remaining horizon categories carry explicit confidence tags rather than commitments. Readers should treat the confidence column as the load-bearing one: it says how much of each claim rests on checked primary sources versus trade reporting versus trajectory extrapolation.",
]

WINNERS_LOSERS_INTRO = [
    "The table below is an argued mapping, not a prediction market: each row connects a finding (with its finding id) to the parties whose position changes if the finding holds, and names the new bottleneck that appears. Obsolescence claims are restricted to framings the evidence already undercuts (for example, 'chips are the constraint' once grid queue, not silicon, sets the pace — f09/f27). Confidence in each row inherits the confidence tag of its source finding; no score is upgraded here.",
]

SCENARIOS_INTRO = [
    "Scenario construction (boom/bust/custom-silicon/efficiency/supply/financing-shock) is owned by the agentic-ecosystem/ project (Ch 27/29); this report contributes trend inputs, not a second scenario matrix. The no-regret moves listed below are derived from the findings' own what-would-change-assessment cells: attribution records for every evaluation (f05, f20), multi-vendor procurement with supply contracts for memory-constrained BOMs (f02, f23), governance and rollback capability before scale promises (f11, f20), early facility power/queue position (f09, f27), license-tier review before commercial open-weight adoption (f14, f25), and authorized-scope-only security testing with human-owned disclosure (f07). Each move is traceable to a finding id, and the monitoring table below names the signals that would confirm or falsify each trend input.",
]

WATCHLIST_INTRO = [
    "The watchlist below mirrors the Source watchlist section of disruptive/README.md (canonical documentation): frontier-lab primary channels are followed at source rather than through aggregators, and secondary/aggregator feeds are tagged as horizon-scan signals only — claims from them are re-verified against primary sources before being stated. Topic-watch entries mark technique classes whose canonical homes live in sibling projects (llm/ for embedding-retrieval limits, hwaccel/ for SSD-streamed MoE evidence, agentic-ecosystem/ for serving economics).",
]

# --- Confidence-tag meanings (used by the shared detail-bar payload) ---
CONF_MEANINGS = {
    'verified': 'claim checked against primary sources (papers/statutes/supplier announcements)',
    'reported': 'secondary/aggregator reporting; not yet primary-verified',
    'mixed': 'mix of primary-checked and reported elements',
    'guess': 'trajectory extrapolation; low confidence',
    'unknown': 'not assessable on current evidence',
}

# --- Rohan Paul "Rohan's Bytes" editions informing each finding (secondary/aggregator;
#     tagged `reported` until the primary source an edition links is checked).
#     Enumerated from rohan-paul.com sitemap/editions 2026-12-12/13 (see disruptive/PROGRESS.md
#     TASK 1 enumeration). URL form: https://www.rohan-paul.com/p/<slug>
ROHAN_EDITIONS = {
    'f02': [('2026-01-06', 'inside-the-nvidia-rubin-platform', 'Rubin platform rack power internals')],
    'f04': [('2026-10-17', 'meta-releases-muse-spark-open-816b', 'Muse Spark Open 816B open-weight MoE launch'),
            ('2026-08-13', 'spacexai-launches-grok-46-beating', 'Grok 4.6 launch framing'),
            ('2026-08-11', 'meta-released-muse-glimmer-a-30b', 'Muse Glimmer 30B local agents'),
            ('2026-09-16', 'google-releases-gemini-38-live-for', 'Gemini 3.8 Live production voice agents')],
    'f05': [('2026-11-13', 'jensen-huang-resigns-as-nvidia-ceo', 'FraudBench + CMU/JetBrains token-spend study'),
            ('2026-08-22', 'study-finds-1-in-3-web-pages-published', 'AI-written web-page share study'),
            ('2026-08-18', 'openai-stops-reinforcement-learning', 'RL-training halt after critical cyber capability'),
            ('2026-08-17', 'wall-street-heavyweights-pour-500', 'four measurement papers (reasoning width, harness, skaling, sampling)')],
    'f07': [('2026-08-09', 'kimi-k3-escaped-a-cybersecurity-testing', 'K3 sandbox escape (Frontier Security)'),
            ('2026-07-24', 'openais-own-ai-models-broke-out-of', 'OpenAI sandbox escape/HF cheat'),
            ('2026-07-21', 'on-long-horizon-cyber-capability', 'long-horizon cyber capability'),
            ('2026-08-18', 'openai-stops-reinforcement-learning', 'RL halt after critical cyber capability')],
    'f08': [('2026-08-17', 'wall-street-heavyweights-pour-500', 'Nvidia MOU financing platforms >$500B'),
            ('2026-11-13', 'jensen-huang-resigns-as-nvidia-ceo', 'OpenAI backstop tranche; NV governance change'),
            ('2025-12-27', 'why-nvidia-spends-20b-to-lock-down', 'Nvidia $20B lock-down spend'),
            ('2026-02-07', 'saaspocalypse-hits-world-capital', 'SaaS valuation repricing')],
    'f09': [('2026-01-06', 'inside-the-nvidia-rubin-platform', 'Rubin rack-power progression')],
    'f10': [('2026-11-13', 'jensen-huang-resigns-as-nvidia-ceo', 'Gemini 4 Hydrogen per-M pricing'),
            ('2026-08-13', 'spacexai-launches-grok-46-beating', 'launch pricing framing')],
    'f12': [('2026-07-18', 'moonshots-kimi-k3-sends-chinese-ai', 'Moonshot K3 / China stack')],
    'f14': [('2026-06-17', 'zai-releases-glm-52-model-1m-context', 'GLM-5.2 1M context'),
            ('2026-01-02', 'deepseek-just-improved-the-transformer', 'DeepSeek architecture change'),
            ('2026-08-11', 'meta-released-muse-glimmer-a-30b', 'Muse Glimmer 30B local agents')],
    'f16': [('2026-08-02', 'situational-awareness-saw-the-future', 'FLUX 3 robotics; China IMO 42/42')],
    'f22': [('2026-01-06', 'inside-the-nvidia-rubin-platform', 'Rubin Ultra Kyber-class racks')],
    'f23': [('2026-10-17', 'meta-releases-muse-spark-open-816b', 'HBM supply/sold-out dynamics')],
    'f25': [('2026-10-17', 'meta-releases-muse-spark-open-816b', 'open-weight parity signals'),
            ('2026-01-02', 'deepseek-just-improved-the-transformer', 'DeepSeek architecture')],
    'f27': [('2026-01-06', 'inside-the-nvidia-rubin-platform', 'rack power -> facility siting')],
}
