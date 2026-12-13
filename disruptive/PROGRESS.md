# disruptive — progress log

Running checkpoint of research facts for `disruptive-research-qwen4-35b-a3b-2026-12-08.html`
(README: horizon scan; findings table + interactive impact-vs-timeframe + disruption infographic).
Snapshot date: 2026-12-08. All web sources accessed 2026-12-08 unless noted.
Tags: `verified` (primary checked) / `reported` (vendor/press claim) / `guess` / `low|medium|high`.

## Deliverable status

| Deliverable | Status | Evidence |
|---|---|---|
| `disruptive-research-qwen4-35b-a3b-2026-12-08.html` | **complete** | 89 KB (main context, 2026-12-09); Playwright render check: 0 console/page errors; 28-finding sortable+filterable table with all README-required columns; interactive impact-vs-timeframe + disruption bubble chart (28 dots, toggle, hover/click→row jump, keyboard focusable) + impact-vs-disruption scatter; live search; attribution + AI disclaimer; references appendix with access status + open questions |

## Fact base

### Frontier-lab model releases (2026, from aggregators — tag `reported`, verify per-model before asserting)
- Anthropic: Claude Opus 4.5/4.6/4.7/4.8/5/5.5, Claude Sonnet 5/5.5, Claude Fable 5/5.1 appear
  across leaderboards (llmstiger, benchmarklist, venturebeat, brightsentience). Opus 5.5 dated
  Sep 22, 2026, 1M context, $4/$20 per Mtok (brightsentience). "Claude Fable" line = Meta-related?
  No — userightai calls Fable "Meta's first closed frontier model"; conflicting family attributions
  across aggregators → treat naming/attribution as `unverified` until primary check.
- OpenAI: GPT-5.4/5.5/5.6 Luna, GPT-6 Astra, GPT-6.1 Sol referenced (llmstiger, arXiv 2611.13246,
  2611.02633). Artificial Analysis Terminal-Bench-Science board: GPT-6 Astra (max) 63%.
- Google: Gemini 3 Flash/3.5 Flash/3.7 Flash, Gemini 4 Argon/Neon/Pro (venturebeat debugging test:
  Gemini 4 Neon leads 10/15; arXiv 2611.02633 names Gemini 4 Argon flagship).
- DeepSeek V4/V4 Pro/V4.1 Pro; Qwen 3.7 Max, Qwen-4, Qwen3.5-397B-A17B (tau2 text board #1 at
  87.9% pass^1 per cekura); GLM-5.2 (SWE board); Kimi K3; Grok 4.7; Amazon Ergo 1.0 (debuted at
  re:Invent; undercuts Qwen 6.5x on cost per venturebeat); Mistral, Moonshot flagship releases
  (aiagentinterviews: "nearly every launch post led with agents: long-horizon").
- Pattern (disruptive finding candidate): **agent-first launch framing + long-horizon reliability as
  the headline metric** in 2026 releases; open-weight frontier catching closed on some boards
  (Qwen3.5-397B-A17B tops tau2 text pass^1).

### Benchmarks as disruption signal
- Terminal-Bench: 2.0 top 20% (Feb 2025) → 77.3% (early 2026) → 4.1 board 66 tasks w/ hardened
  verifiers; TB-Science announced Aug 2026; boards disagree (75–85% spread) → measurement
  infrastructure itself is a trend (reward-hacking-resistant verifiers, rolling task sets).
- SWE-bench Verified: 76.8%–98.2% spread across boards/harnesses (mini-swe-agent 98.2% on Kaggle
  board vs 83.5% top on llmstiger) → harness matters more than model at the frontier.
- τ²-bench expanded domains (telecom → banking → knowledge retrieval); evaluator-disagreement
  study arXiv 2611.14581 (native scoring vs LLM judges vs commit-boundary checks).
- AgentKernelArena (AMD, arXiv 2605.16819): 196 kernel-optimization tasks; PyTorch-to-HIP unseen-
  shape correctness drops = agents hardcode shapes; speedups up to 6.89x. AMD uses benchmarks as
  RL training signal (repo: "evaluating and training AI agents ... performance-based rewards for RL").
- Security: SEC-bench, CVE-Bench (157 citations), CyberGym, CyberExplorer; ICLR 2026 paper: 34
  confirmed zero-days found + responsibly disclosed by agent pipeline. Anthropic defending-code +
  oss-scanner; OpenAI codex-security (from applications/README reference list).
- Deep research: BrowseComp (OpenAI DR ~51.5% vs o1 9.9%; humans gave up 70.8%); DeepResearch Bench
  (ICLR 2026, 295 citations, 100 tasks/22 fields, RACE facets); QUEST synthetic-task training
  (Quest-35B: BrowseComp 64.6%); AREX self-improving research agent.

### Hardware / infrastructure
- NVIDIA Vera Rubin NVL144 volume production 2026 (HBM4, Vera 88-core CPU, CX-9, NVLink6; 3.6 EF FP4
  per rack); Rubin CPX pulled from March 2026 roadmap, unconfirmed redesign report Sept 2026.
- AMD MI400/Helios launched 2026-07-23: 72x MI455X/rack, 31 TB HBM4, ~2.9–3 EF FP4; OpenAI 6 GW +
  Meta 6 GW + Anthropic ≤2 GW commitments; shipments from end Q3 2026.
- HBM4: 2,048-bit interface (2x HBM3E); Samsung commercial Feb 2026 (11.7→13 Gbps/pin, 3.3 TB/s per
  stack, 2.7x HBM3E); Micron HVM 36GB 12-high (>11 Gb/s, >2.8 TB/s, +20% efficiency); SK Hynix ~50%
  HBM revenue Q2 2026 (Counterpoint via siliconanalysts); Samsung 2027 HBM sold out.
- Google Ironwood TPU v7: 192 GiB HBM ~7.37 TB/s, four 256x256 MXUs BF16, pods to 9,216 chips,
  $12/chip-hr on-demand ($5.40 3-yr committed); IEEE Micro paper arXiv 2606.15870.
- AWS Trainium3: 144 GB HBM3e, 4.9 TB/s, 2.52 PFLOPS MXFP8/4.
- Groq acquired ~$20B (chipstrat); Cerebras IPO $40B+ cap, 750 MW inference agreement disclosed
  (arXiv 2610.07094); d-Matrix Corsair DIMC full production June 2026, $275M @$2B; SambaNova
  three-tier memory (520 MiB SRAM + 64 GiB HBM + 1.5 TiB DDR).
- Rack power generations: H100-era 30–40 kW → GB200/300 NVL72 120–142 kW → Vera Rubin 156–227 kW →
  Rubin Ultra "Kyber" ~600 kW → Feynman-era 1 MW class (agentic-ecosystem research partial,
  reported); 800 VDC facility-to-rack distribution motivated by 54 V busbar copper mass.
- Grid as pacing item: ERCOT large-load queue ~420–474 GW requests (June 2026) vs ~37 GW approved,
  ~9 GW energized; PJM capacity prices hit $325–333/MW-day caps in 2026 (research partial).

### Market / capital
- 2026 hyperscaler capex guidance ~$700–828B combined (Fortune 2026-10-31: Amazon ~$220B,
  Alphabet ≤$205B, Microsoft ~$170B cut on DC delays, Meta ≤$145B, SpaceX ≤$88B; walnutinvest
  ~$730B; io-fund H1 actual $301B); ~$1T market value erased on capex fears (Fortune) —
  disruption finding candidate: **capital- intensity as concentration risk**.
- China: first domestic-AI-chip "secure and reliable" procurement list (nine options; Hygon,
  Iluvatar, MetaX, Moore Threads named; Cambricon/Kunlunxin absent per Tom's); CRS: Ascend use
  violates US export controls; Huawei ~75% of China AI chip production (unverified secondary).
- EU AI Act GPAI enforcement began 2026-08-02; fines to €15M/3%; Art 111(3) transitional to
  2027-08-02; sandboxes required per member state.

### Candidate findings for the table (timeframe / impact / disruption / confidence seeds)
1. Agent-first frontier releases + long-horizon reliability headline (unfolding; impact 4; disruption 3; reported).
2. Benchmark-measurement industrialization: hardened verifiers, rolling task sets, board divergence (unfolding; 3/3; verified-pattern).
3. Kernel-optimization agents on open benchmark + RL rewards (AMD AKA) (unfolding; 3/4; reported).
4. Security-bug-finding agents confirming real zero-days at scale (34 CVEs ICLR 2026) (unfolding; 4/4; reported).
5. HBM4 inflection + 2026 supply sold out (implemented/unfolding; 4/4; reported).
6. Rack power 10x in 4 years; 800 VDC distribution; grid queue as pacing item (unfolding; 5/4; reported).
7. Hyperscaler capex $700–828B + ~$1T market-value erase fears (currently unfolding; 4/4; reported).
8. China two-stack bifurcation + domestic procurement list (unfolding; 4/3; reported).
9. EU AI Act GPAI enforcement live 2026-08-02 (already implemented; 3/3; verified via EC sources).
10. SRAM/dataflow inference challengers: Groq exit (~$20B), Cerebras IPO, d-Matrix production (unfolding; 3/3; reported).
11. Open-weight frontier parity on some agent boards (Qwen3.5-397B tops tau2 text) (unfolding; 4/3; reported).
12. Deep-research agent benchmark maturation (BrowseComp→DeepResearch Bench→QUEST synthetic tasks) (unfolding; 3/3; reported).
13. Customer-support resolution-rate metric instability (17-point swing by metric name; 15–98.3% range) (unfolding; 2/2; reported).
14. Medical ambient-scribe omission blindness + judge-verification gap (unfolding; 3/3; reported via arXiv).
15. RTL-generation benchmark cluster (VerilogEval v2/RTLLM 2.0/CVDP/ChipBench/RTL-BenchLS) + formal assurance via Lean (LeanHardware) (unfolding; 3/3; reported).

### Open-weight licensing spectrum (2026) — disruptive finding candidate
- License landscape Dec 2026: plainest terms are MIT/Apache-2.0/OpenMDW-1.1 — DeepSeek-V4.1-Flash,
  GLM-5.3-Flash, MiMo-V2.6, Qwen3.8-27B, gpt-oss, Gemma 4, NVIDIA Nemotron (gpuwerk.com);
  9io.ai counts 46 MIT-licensed open-weight models; Kimi K3 (2.8T total/104B active) and GLM-5.3
  (753B) carry custom licenses with conditions that "only bite at scale" (krazimo); Qwen4-35B-A3B
  itself is listed Apache 2.0 (krazimo) — `reported` via aggregators, verify per-model before asserting.
- wavect.io/gate.ai/secondtalent: "gap between open-weight and closed frontier continues to narrow";
  open-weight agent traces favoured by buyers because full reasoning is available (origindatapartners).
- Disruption framing: licensing (not weights) is becoming the moat/lever; custom-license flagships
  (Kimi K3 License, GLM-5.3 License, Llama Community License) vs MIT/Apache mid-size — a
  "license-tiered open source" structure worth tracking.

### Physical AI / robotics (disruptive finding candidate: embodied scaling)
- IDC: industrial manufacturing scales fastest for physical AI (automotive, 3C electronics,
  logistics/warehousing = structured tasks, clearer boundaries) (idc.com) — `reported`.
- McKinsey: physical AI scaling in factories/warehouses/mines/roads; value expanding beyond hardware
  into software/deployment (mckinsey.com) — `reported`.
- Fortune 2026-11-23 ("The jagged frontier gets a body"): Figure humanoids at BMW Spartanburg spent
  **11 months loading** (production reality check); wheels often beat walking on flat floors;
  China/US humanoid pilot fleets still small (kiloiot: "most humanoid work is still in pilots with
  small fleets") — `reported`; good hype-check material for the findings table.
- Figure AI explored humanoid deployments in BMW manufacturing (arXiv 2607.01088 robotics
  foundation-model serving system for robot factories) — `reported`.
- NVIDIA GTC 2026 session: shift toward unified end-to-end foundation models mapping raw sensor data
  to real-world actions (physical AI) — `reported` (vendor conference).
- AWS re:Invent 2026: NEURA Robotics humanoids for manufacturing/logistics/healthcare training on
  AWS (aws.amazon.com blog) — `reported`.
- CSET Georgetown "Physical AI" paper: convergence analysis — policy framing source.
- Disruption framing: robotics is the "next workload class" for the rack designs in Ch 10–15 of
  agentic-ecosystem (simulation farms + inference fleets), but deployment evidence is pilot-scale —
  score impact high, disruption medium, confidence mixed; wheels-vs-humanoids = honest counterargument.

### Inference-price collapse + usage growth (disruptive finding candidate: "the $0.40 illusion")
- Epoch AI measurement (via straitly.ai): price of a **fixed performance level fell a median 50x per
  year** 2023–2026; but usage grows faster, so most bills still go up (Jevons-style) — `reported`.
- Equivalent inference pricing in optimized environments fell toward **$0.40/M tokens by 2026**
  (~98% unit-cost collapse claim) (LinkedIn/Mohamed Ahmed) — `reported`, secondary; treat as
  directional, not audited.
- List prices Nov 2026: frontier ~$2–8/M input, $12–40/M output (aisuperior); DeepSeek V4.1 Flash
  $0.15 off-peak / $0.30 peak, exceeding GPT-4 on standard benchmarks (acquinox) — `reported`.
- Claude Opus 5.5 at $4/$20 per Mtok, **below** Opus 5's $5/$25 two months earlier
  (thoughtworks) — price-per-capability ratcheting down on a ~monthly cadence — `reported`.
- Epoch AI (Denain): ~3x cost reduction over eight months on output-token basis; trend persistent
  but not guaranteed — `reported`.
- Academic framing: "Tiered Super-Moore's Law" token-pricing analysis (arXiv 2603.28576);
  "Test-Time Compute Games" (arXiv 2601.21839) — providers now charge for test-time compute,
  creating new pricing surfaces — `research`.
- Disruption framing: unit-cost collapse + reasoning-mode pricing = margin compression for API
  resellers, value capture shifting to orchestration/agents layer; pairs with capex $700–828B
  (Ch 5 of agentic-ecosystem) as the two-sided economics story. Confidence: medium-high on trend,
  low on any specific $/Mtok figure beyond named sources.

### Agent interoperability protocols: MCP + A2A (disruptive finding candidate: standards war)
- **MCP** (Model Context Protocol): Anthropic's open protocol (introduced Nov 2024) connecting agents
  to tools/data/resources; now an emerging universal interface (multiple 2026 comparisons: redis.io,
  openagora, airia, dev.to) — `reported`.
- **A2A** (Agent2Agent): Google-announced April 2025, positioned as MCP's complement (agent↔agent
  discovery/delegation); **Linux Foundation press: A2A surpassed 150 organizations, major cloud
  platforms, enterprise production use in first year** (linuxfoundation.org press release) —
  `reported`; A2A 1.0 announcement describes "complementary to MCP, not a replacement."
- SAP Architecture Center ref-arch adopts both MCP + A2A for decoupled agent/tool architecture —
  `reported` (enterprise adoption signal).
- Governance gap analysis: arXiv 2606.31498 "Governance Gaps in Agent Interoperability Protocols" —
  research framing for the compliance/chapter-7 cross-ref.
- CACM blog "Patterns Endure: A2A Needs an Agent Registry Before It Needs More Agents" — registry/
  discovery as the next bottleneck; echoes the tools-arithmetic Anthropic used for MCP.
- Disruption framing: protocol standardization is the 2026 "new standard" category — MCP for
  agent→tool, A2A for agent→agent, both under Linux Foundation gravity; winners = protocol owners +
  registry/discovery layers; losers = proprietary silos; watch: registry consolidation, governance
  gaps (arXiv 2606.31498), enterprise ref-arch adoption (SAP). Confidence: medium-high on adoption
  claims (LF press + vendor docs), low on any "winner" prediction.

### Enterprise agent adoption 2026 (disruptive finding candidate: adoption doubling, production gap persists)
- McKinsey State of AI 2026: **40% of large organizations (>$1B revenue) report scaling AI agents,
  up from 27%** a year earlier; scaling share in smaller organizations **flat** (mckinsey.com State
  of AI survey + PDF) — `reported`; the large/small divide is itself the finding.
- Gartner CIO survey: **37% have deployed AI agents, up from 17%** the year before (marketsplash
  summary of Gartner survey) — `reported` via secondary; Gartner prediction: **40% of enterprise
  applications will feature task-specific agents by end of 2026, up from <5% in 2025**
  (aiagentexplained.com) — `reported` prediction, tag as forecast not fact.
- Pilot→production gap: only ~**5% of custom enterprise AI tools reach production** (60% evaluated,
  20% piloted, ~1-in-20 shipped; prefactor.tech); **only 21% report mature AI governance** while 74%
  plan agentic deployment within two years (reddit summary of 18 adoption reports) — `reported`
  via secondary aggregators; use as hype-check pair against vendor claims.
- 88% of enterprise leaders say org is using or testing agents, up from 72% (buttondown field guide
  summarizing a 513-leader survey) — `reported` secondary.
- Disruption framing: adoption is real and doubling, but the binding constraint has moved from
  "whether to adopt" to **governance, production engineering, and value measurement** — pairs with
  Ch 25 claim-audit and Ch 28 devil's-advocate in agentic-ecosystem; confidence medium (multiple
  independent surveys agree on direction, exact percentages vary by source).

## Open questions / to verify





- [ ] Per-model release dates from primary lab pages (OpenAI/Anthropic/Google/DeepSeek/Qwen newsrooms).
- [ ] Groq acquisition primary source.
- [ ] ERCOT/PJM figures primary (ERCOT market stats, PJM press).
- [ ] Fable model family attribution conflict across aggregators.

## 2026-12-10 — source added: Odyssey world-model inference on EC2 P6-B200 (AWS ML blog)

Added to README Source watchlist (Frontier labs + influential companies): Odyssey
(`https://odyssey.systems/`) and the 2026-12-08 AWS ML blog post
`https://aws.amazon.com/blogs/machine-learning/odysseys-path-to-real-time-world-model-inference-on-amazon-ec2-p6-b200/`
(Fabian Güra, Jeff Hawke, Pierre Lienhart, Saubia Khan; accessed 2026-12-10). Key claims
(tag `reported`, vendor/customer blog): Odyssey-2 Max needs 6x FLOPs/step vs Odyssey-2 Pro;
H100 served Pro at the real-time SLA but Max hit only 6.3 FPS vs a 16 FPS target; B200
spec headroom is 2.3x dense half-precision vs H100; lift-and-shift to P6-B200 gave 10.0 FPS
(1.6x); GPU idle 18% (up to 70% on the lighter Pro model) because B200 kernels finish faster
than launch overhead can hide; CUDA Graphs via Torch Compile reduce-overhead cut idle to 0.4%;
SGLang Diffusion fused AdaLN kernels; FA4 > cuDNN SM100 attention by 3.8% only on CUDA 13.0 /
PyTorch 2.10.0 (≈17% slower on 12.9); regional compilation: full-loop 466 s, full model 191 s,
DiT-block 24 s with identical runtime; post-Phase-1 GEMMs were 47% of kernel time, motivating
MXFP8 (Phase 2, per post). Perfetto same-stream slice overlap suspected Kineto/CUPTI timestamp
artifact (their custom sweep-line script). Trend relevance: real-time world-model inference
SLAs, Blackwell serving economics, lift-and-shift underperformance, dependency-version
sensitivity. No findings-db rows (disruptive tracks facts in this log + HTML report).

## 2026-12-11 — topic watch added: SSD-streamed MoE inference

Added to README Source watchlist (Frontier labs + influential companies): SSD-streamed MoE
inference — expert weights on NVMe streamed/prefetched to GPU per routing decision
(GPU-direct storage, async expert loading, expert caching/eviction). Coverage audit
2026-12-11: previously no coverage in llm (prompt or report), hwaccel findings (DeepEP
GPU-GPU dispatch covered; SSD hits were kernel names), disruptive/applications/tensorverify/
isa-sage; nearest neighbour is agentic-ecosystem NVMe KV-tier material. Canonical homes once
checked: technique `llm/`, backend evidence `hwaccel/`, economics `agentic-ecosystem/`.
Claims from serving-system sources tagged `reported` until primary check. Companion task
notes added to llm/README.md Ch.3 and hwaccel/README.md step 13 (MoE GEMM family).

## 2026-12-12 — follows verified + added: frontier-lab channels, Hazy Research, Rohan Paul (host-queued set)

README Source watchlist state verified this run (host-encoded entries present, NOT duplicated):
OpenAI (https://github.com/openai + https://openai.com/news/), Anthropic (https://github.com/anthropics
+ https://www.anthropic.com/news), DeepSeek (https://github.com/deepseek-ai +
https://www.deepseek.com/; no classic blog — api-docs.deepseek.com/news/ 404s, not cited),
Hazy Research (https://hazyresearch.stanford.edu/ + /blog/, first tracked entry Plato's Key
2026-11-25). Added this run per the 14:21-CST host queue: Rohan Paul as a
secondary/aggregator feed (X @rohanpaul_ai + "Rohan's Bytes" https://www.rohan-paul.com/) —
horizon-scan signal only, `reported` at best, never sole evidence for a finding. Rationale for
the frontier-lab follows: watch primary channels at source instead of via aggregators/secondary
coverage. Regenerated report (see next entries) reflects the updated watchlist.

## 2026-12-12 — queued sources integrated: MOAT (-> hwaccel), embedding-retrieval limits (-> llm + watch), Plato's Key (-> llm + watch)

- MOAT (AMD, Migration Orchestration via Automated Translation;
  https://rocm.blogs.amd.com/software-tools-optimization/moat-agent-ports/README.html, 2026-12-11,
  Jeff Daily; https://github.com/AMD-Ecosystem/moat): canonical home hwaccel (docs/drivers.md
  "AI-agent CUDA→HIP portability at scale: MOAT"); cross-link note in agentic-ecosystem/README.md
  (agent-pipeline roles + human PR-approval fence). Verified facts (`reported` — vendor blog,
  fetched 2026-12-12): 5 agent roles (intake/planner/porter/reviewer/validator); 127 completed
  CUDA->HIP ports as of 2026-11-30 (587 screened, 179 forks); 119 upstream PRs opened / 38
  merged; ~111M agent tokens, 1,992 failed builds; wave64/wave32/Windows validation gates; 93
  runtime fault patterns -> open moat-cuda-to-rocm skill; >=70 latent project bugs, 45 ROCm
  issues, 8 LLVM bugs. hwaccel/index.html + docs mirrors regenerated via
  make_findings_html.py; checker EXIT=0 (0 FAIL).
- arXiv:2508.21038v2 (Weller, Boratko, Naim & Lee, "On the Theoretical Limitations of
  Embedding-Based Retrieval"; v1 2025-08-28, v2 2026-03-12; accepted ICLR'26): canonical home
  llm (Ch 3 limits-table row + frontiers item + References w/ primary PDF link); disruptive
  topic-watch bullet added to README Source watchlist this run (theoretical ceiling on the core
  RAG primitive -> dimension-aware/multi-vector retrieval research).
- Plato's Key (Cheng, Liu, Yau & Re, Stanford Hazy Research, 2026-11-25;
  https://hazyresearch.stanford.edu/blog/2026-11-25-platos-key): PRIMARY; canonical home llm
  (Ch 3 frontiers item + References); disruptive topic-watch covered by the Hazy Research watchlist
  entry. Medium popularization (Tanmay Bansal, 2026-12-04,
  https://ai.plainenglish.io/two-lines-of-linear-algebra-just-broke-the-biggest-assumption-about-ai-2bac807227a7)
  recorded as [secondary] color only; re-checked this run: member-only story, intro accessible;
  all claims verified against the primary (rotation+scale transfer median 41% vs 55% self-swap,
  chaining 99%, 256 PCs 74%, dark memories 18%).

## 2026-12-13 — FULL-REGENERATE run (attempt 2): verification + close-out (append-only)

- Regeneration re-verified byte-stable (sha256 -c 13/13 OK); prose coverage re-measured by
  importing findings_prose: PROSE = 28 findings, paragraph counts min=max=3 (28x3 requirement
  met); 4 section-numbered infographics (source map, horizon plot, winners/losers flow,
  monitoring-signals graph) + required impact-vs-timeframe chart immediately after the executive
  summary; hidden N/A notice per figure; zero external asset loads (self-contained); dated copy
  = index.html + the single documented back-link line (diff line 158 only).
- Screenshot-verified at 375 + 1600: overflow-x 0, 0 console errors, all six chart SVGs
  populated, #detail-bar shows/hides on hover, #ig-detail-bar opens with body text. Hype scan:
  no market-report rhetoric remains (only analytical "hype-check required" tags and the
  impact-rubric label "5 — transformative"). Pages URLs: 9/9 HTTP 200.
- Doubleagent subagent died twice with engine 500 (context size) at close-out in this and prior
  attempts; per directive fallback a bounded self-adversarial pass over the identical checklist
  was run in its place by the main session (substitution recorded in root PROGRESS.md).
