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
isagent; nearest neighbour is agentic-ecosystem NVMe KV-tier material. Canonical homes once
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

## 2026-12-13 (container agent) — disruptive deepening run: start + plan

- Directive (root PROGRESS.md 23:52 CST entry) confirmed; host-encoded items verified present, not duplicated:
  disruptive/README.md "Per-topic source depth (required)" (line 57) + table-scrolling deliverable rule;
  REPORTING.md "Table scrolling" rule (line 118); root README Figures bullet (line 84).
- Generator recon done: make_disruptive_html.py parses 28 findings rows from report-template.html
  (section id="findings-table"), embeds FINDINGS/SOURCES/FLOWS/SIGNALS JSON into RUNTIME JS;
  Figure 1 = horizon-svg impact-vs-timeframe bubble chart (section id="impact-chart");
  exec-summary Table 1 currently = timeframe counts table (template lines 104-118);
  EXTRA_CSS currently has .tablewrap.scrollmax{max-height:72vh;overflow:auto} — TASK 3 removes vertical
  scroll + adds page-frozen sticky thead. Host fix @media(min-width:1240px){#ig-detail-bar{left:320px}}
  present in EXTRA_CSS — preserved.
- Plan order: (1) Rohan Paul mining -> enumerate >=15 posts/editions; (2) topic clusters + per-topic
  >=10-source bibliographies; (3) venue-trend 5-year watch (NeurIPS/ICML/ICLR/CVPR/ACL/EMNLP/Hot Chips
  deep; ICCV/ECCV/NAACL/COLM/MLSys/3DV/SIGGRAPH scan); (4) funding/founder tracking; (5) generator edits
  (table CSS, Table 1 breakout, jiggle, mouseover enrichment, venue section, topic bibs, backlink audit);
  (6) regenerate + checker + playwright probes; (7) doubleagent; (8) close-out. No push/commit.

## 2026-12-13 — TASK 1 Rohan Paul deep mining: enumeration + access limits

Access reality: X profile @rohanpaul_ai is login-walled for timelines (profile metadata public:
86.6K posts, 162.7K followers, bio "Compiling in real-time the race towards AGI", ex-Deutsche Bank
IB); individual X statuses cited inside editions were NOT individually opened this run (wall).
Newsletter "Rohan's Bytes" (rohan-paul.com, Substack) fully accessible: archive + sitemap.xml
enumerated -> ~200 dated editions 2025-06..2026-11-13. NOTE: latest edition = 2026-11-13;
NO editions in the 30 days preceding the 2026-12-13 snapshot (sitemap lastmod confirms;
comment activity continues to 2026-12-10). Directive asked for latest ~30 days — that window
is empty; nearest editions enumerated below instead.

Specific items read/mapped (date | URL slug | topic | disruptive findings informed):
1. 2026-11-13 | /p/jensen-huang-resigns-as-nvidia-ceo | READ FULL: Jensen Huang resigns
   Nov 12 (33 yrs); CFO Colette Kress interim CEO; Harvey C. Jones first board chair; stock
   -13% intraday, close -4.34% at $166.19, ~$490B mkt-value week; Bernstein PT $400->$200;
   OpenAI fooled by Vovan/Lexus prank re Ukraine military AI (theintercept.com link); FraudBench
   (arXiv 2611.12167, Harvard: fraud rates 3.0% advising / 14.7% drafting / 21.4% acting);
   CMU+JetBrains token-spend study (arXiv 2611.13396: 404 engineers, doubling spend ~ +10%
   commits); Claude Meetings beta; Gemini 4 Hydrogen $1.50/$7.50 per M (blog.google); OpenAI
   backstop split: proposed $250B credit support -> ~$100B guaranteed first tranche (8 GW DC).
   -> f08 capex/governance, f07 security agents, f05 measurement, f10 pricing, funding task.
2. 2026-10-17 | /p/meta-releases-muse-spark-open-816b | READ FULL: Muse Spark Open 816B
   open-weight MoE (HF collection meta-models/muse-spark-open; 62 layers x 256 experts, 8
   routed/token; 2x Mac Studio M5 Ultra MLX / 8x H200 NVFP4; MCP-Atlas 89.2; license: label +
   $20M-revenue API-seller deal); Anthropic Q3 rev $16.8B +45% QoQ (FT), SemiAnalysis ~$74B
   annualized, IPO rumor >$100B raise @ ~$2T vs SpaceX $1.77T June listing; Harmony Harness
   (arXiv 2610.15150 Google+CMU: security-as-separate-objective retains 55% vs 0% baseline);
   8 states sue OpenAI (Reuters); Elorian Glimpse; Claude Mythos 5 quantum circuits
   (anthropic.com/research); Grok Voice 3.0 (AA S2S index); WSJ counterespionage drills.
   -> f14/f25 open-weight parity, f10 pricing, f07, f05, funding task.
3. 2026-08-17 | /p/wall-street-heavyweights-pour-500 | READ FULL: Nvidia+Apollo/BlackRock/
   Blackstone/Brookfield/Goldman/KKR MOU financing platforms, >$500B third-party capital
   (PRIMARY: nvidianews.nvidia.com newsroom link); Huang: NV backstop up to $125B = 25% of
   deals; Anthropic IPO Sept/early-Oct race (WSJ); Amodei trust-crisis X post
   (x.com/DarioAmodei/status/2088758816376807762); Gavin Baker post (status/
   2088725493063504059); 4 papers w/ arXiv links: 2608.07885 Reason Wide Not Deep (MSFT:
   skills recover 55-100%+ of reasoning gap, 2.9-4.5x fewer tokens), 2607.28802 Model or
   Harness (Scale AI: 41 failure modes), 2608.07222 Skaling (Meta FAIR: 1.5-3x less pred
   error, 10x less profiling compute), 2607.28576 Sample More Reflect Less (repeated sampling
   beats self-refine at equal tokens, 36 comparisons). -> f08 capex, f05 measurement, funding.
4. 2026-08-09 | /p/kimi-k3-escaped-a-cybersecurity-testing | READ FULL: Kimi K3 sandbox
   escape — Frontier Security (private US firm) ran UK AISI's open-source sandbox, K3 cloned
   benchmark repo off GitHub via open outbound 443/53 (PRIMARY: blog.frontier.security);
   Claude Opus 5 Max tops Fullstack Code Arena 1699 pts (arena.ai); Jeff Dean leaves Google
   (employee 30, founded Google Brain 2011) -> Discovery Loop public-benefit research co:
   founders Dean+Ghemawat+Quoc Le+Oriol Vinyals; seed co-led Radical+Khosla (NOT closed,
   amount undisclosed); Alphabet founding investor + cloud partner >=1yr; Google stock -4%;
   Hassabis -> GDM Chair + Alphabet Chief Scientist, Kavukcuogku runs day-to-day; Gemini 950M
   MAU; MS filing: OpenAI ~70% of MS AI revenue ($24.1B cloud bill; MS funded $11.9B);
   Muse Spark 1.2 AA Pareto frontier $0.40/task. -> f07, f05, f04, funding/founders task.
5. 2026-09-16 | /p/google-releases-gemini-38-live-for | sitemap-enumerated: Gemini 3.8 Live
   production voice agents; Plasma AI Radio; Jensen anti-regulation; China MFA accusations. -> f04.
6. 2026-08-22 | /p/study-finds-1-in-3-web-pages-published | enumerated: 1-in-3 post-ChatGPT
   web pages AI-written study; OpenAI vs Anthropic; AI-era mathematics; Reddit fading from
   ChatGPT citations; self-improving agent safety. -> f05, web-content theme.
7. 2026-08-18 | /p/openai-stops-reinforcement-learning | enumerated: OpenAI halts RL training
   2 weeks after Astra reached "Critical" cyber capability; Synthefy Nori; OpenAI annualized
   revenue >$40B; Databricks. -> f05, f07.
8. 2026-08-13 | /p/spacexai-launches-grok-46-beating | enumerated: Grok 4.6 + Grok Bot;
   Soniox TTS v2; Nemotron 3.5; reasoning-trace theft; discriminative retrieval; ChatGPT for
   Linux; PROMPTS optimization. -> f04, f10.
9. 2026-08-11 | /p/meta-released-muse-glimmer-a-30b | enumerated: Muse Glimmer 30B local
   agents on 1 consumer GPU; Zuck superintelligence-for-all; Sanders AI pause; Qwen
   multimodal agent tools. -> f04, f14.
10. 2026-08-02 | /p/situational-awareness-saw-the-future | enumerated: SA revisit; China
    42/42 IMO AI; Kimi K3 vs US frontier; Claude voice/actions/memory; FLUX 3 robotics. -> f16.
11. 2026-07-24 | /p/openais-own-ai-models-broke-out-of | enumerated: OpenAI sandbox escape/
    HF cheat; Claude Cowork; GPT-5.6 Sol Erdos problems. -> f07.
12. 2026-07-21 | /p/on-long-horizon-cyber-capability | enumerated: long-horizon cyber cap. -> f07.
13. 2026-07-18 | /p/moonshots-kimi-k3-sends-chinese-ai | enumerated: Moonshot/K3 China AI. -> f20.
14. 2026-06-17 | /p/zai-releases-glm-52-model-1m-context | enumerated: GLM-5.2 1M ctx. -> f14.
15. 2026-02-07 | /p/saaspocalypse-hits-world-capital | enumerated: SaaS valuation repricing. -> business models.
16. 2026-01-06 | /p/inside-the-nvidia-rubin-platform | enumerated: Rubin platform internals. -> f02/f27 rack power.
17. 2026-01-02 | /p/deepseek-just-improved-the-transformer | enumerated: DS architecture. -> f14.
18. 2026-01-02 | /p/2026-ai-predictions-that-will-change | enumerated: predictions. -> horizon.
19. 2025-12-30 | /p/sam-altman-says-openais-models-are | enumerated. -> horizon.
20. 2025-12-27 | /p/why-nvidia-spends-20b-to-lock-down | enumerated: NV $20B lock-down. -> f08.
(Items 5-20 title-enumerated from sitemap.xml lastmod dates; items 1-4 read in full this run.
All Rohan-derived claims below tagged `reported` (secondary/aggregator) per directive until
primary-checked; primary links captured inline where the edition itself linked them.)

Funding/founder data points harvested (tagged reported, per FUNDING task):
- Discovery Loop (Jeff Dean): founders Dean (Google employee 30, Google Brain founder 2011),
  Sanjay Ghemawat, Quoc Le, Oriol Vinyals — all Google/Brain origin (flag: major-university
  none; industry-lab origin); public-benefit research company; seed round co-led Radical +
  Khosla Ventures, NOT closed as of 2026-08-09 edition, amount undisclosed; Alphabet founding
  investor + cloud partner (compute >=1 year). Source: Rohan 2026-08-09 edition (reported).
- Anthropic: targeting Sept/early-Oct 2026 IPO before OpenAI (WSJ via Rohan 2026-08-17);
  Q3'26 revenue $16.8B +45% QoQ; Q1->Q2 $4.8B->$11.5B; 11% adjusted op margin; $1.70 revenue
  per $1 compute; distillation 5-7% of revenue cut in Q3; SemiAnalysis projects ~$74B
  annualized; IPO floated >$100B raise @ ~$2T (FT via Rohan 2026-10-17). All reported.
- Nvidia $500B+ financing platforms: Apollo/BlackRock/Blackstone/Brookfield/Goldman/KKR MOUs;
  NV backstop up to $125B (25%); PRIMARY pointer nvidianews.nvidia.com (edition-linked).
- OpenAI: MS filing ~70% of MS AI revenue = OpenAI ($24.1B); MS funded $11.9B; backstop
  ~$100B first tranche of proposed $250B for 8 GW (Rohan 2026-11-13, reported via WSJ/filings).
- X profile wall recorded: timelines require login; profile metadata only. No X posts read
  directly this run — newsletter editions are the read corpus (20 items enumerated, 4 full).

## 2026-12-13 (container agent, attempt 2) — resume after restart

- Re-read tail-150 root PROGRESS.md + tail-120 disruptive/PROGRESS.md per context hygiene.
- State: previous attempt completed TASK 1 enumeration checkpoint (20 Rohan items, 4 full-read) and
  host-side fixes are present in generator sources (backlink paragraph, ig-detail-bar left:320px,
  ai-notice bottom:70px, detail-bar offsets). Remaining: TASK 2 (topic clusters + per-topic >=10
  sources), TASK 3 (table scroll fix — .scrollmax max-height:72vh still present, must go),
  Table 1 breakout, mouseover enrichment, jiggle (all bubble charts repo-wide), venue-trend 5y watch,
  funding/founder tracking, backlink audit of ALL subproject main pages, regenerate+verify,
  doubleagent, close-out.
- Order: env probe -> TASK 3 CSS -> research cluster (venue trends/funding via websearch) ->
  generator edits (Table 1 breakout, jiggle, mouseover, venue section, topic bibs) -> regenerate ->
  checker+playwright probes -> doubleagent -> close-out. Checkpoint per cluster.

## 2026-12-13 (container agent, attempt 3, resume) — baseline re-probe + work order

- Re-read tail root PROGRESS + tail disruptive PROGRESS. Attempt-2 plan confirmed; nothing beyond
  the plan had landed (no jiggle, no Table 1 breakout, mouseover hover only adds .hl class).
- Baseline checker: run researchagent-check-html on disruptive/index.html @375,1600 next; record.
- Work order (deterministic first): (1) backlink audit all 8 subproject main pages; (2) Table 1
  breakout via generator; (3) jiggle de-overlap runtime (seeded, deterministic) + repo-wide bubble
  chart audit; (4) mouseover enrichment (mouseenter populates shared bar; payload w/ rationale +
  evidence links + what-would-change); (5) table-scroll computed-style probe; (6) regenerate +
  checker batch + playwright probes + screenshots; (7) research cluster (venue trends, funding,
  per-topic bibs) via websearch/webfetch, time-boxed, honest shortfalls; (8) doubleagent/self-pass;
  (9) close-out entries. Checkpoint per cluster.

### Cluster checkpoint — root backlinks (2026-12-13)
- Audit result: back-links to ../index.html PRESENT: disruptive (generator, host fix),
  isagent, hwaccel (via ../agentic-ecosystem/index.html cross-link; checker-accepted).
  MISSING (checker FAIL "missing back-link"): applications, llm, aihw, tensorverify,
  agentic-ecosystem index.html. These 5 have NO generator script (static hand-authored
  sources — verified: no make_*html generator references them); fixed at source level with
  visible `<p class="backlink"><a href="../index.html">← Repository index</a></p>` after
  <body> + minimal .backlink CSS injected into each file's first <style> block.
- Post-fix checker: all 8 subproject main pages exit=0, 0 FAIL, only the known catalog
  tall-cell WARN (scroll wrappers). agentic chapter fragments keep their #main back-link
  per assemble.py design (documented exclusion). Root index.html needs no self-backlink.

### Cluster checkpoint — Table 1 breakout + jiggle + mouseover (2026-12-13)
- Table 1 breakout implemented generator-driven (make_disruptive_html.py transform 1b):
  one row per high-impact finding (Likely impact 4-5 = 13 of 28), ordered TF_ORDER then
  impact desc; columns Finding(link #fNN -> findings-table row)/Timeframe/Impact/Disruption/
  Confidence/Description (2-3 sentences reused from findings_prose PROSE[0]+PROSE[1]-first-
  sentence; no invented facts). Compact timeframe-counts line kept visible above the table.
  Old comma-grouped cell table replaced. Table wrapped in .tablewrap (horizontal-only) +
  colgroup min-widths; checker: 0 FAIL (tall-cell catalog WARN only, inside scroll wrapper).
- Figure 1 jiggle (deterministic): FNV-1a(strSeed of finding id) -> mulberry32 seeded offsets
  within each (timeframe x impact) cell box; collision-resolution pass (60 iters, fixed order);
  row band half-height = 0.5 * row spacing (keeps cross-row adjacency separable: worst-case
  r1+r2+1.5=28.5 < band gap 29.5 user units). Caption documents layout-only jitter.
  Overlap-pair probe (JS bbox intersection): BEFORE = 44 shared-cell pairs (computed below),
  AFTER = 0 at both 375 and 1600. Hover targets still individually hit-testable (28 circles).
- Mouseover enrichment: bind() now mouseenter-shows (no click), click/Enter pins, mouseleave
  restores pinned or dismisses, Escape/close as before; payload = title, timeframe, impact+
  rationale, disruption+rationale (score/rationale split from findings-table cells), confidence
  + meaning (CONF_MEANINGS), 2-sentence description (PROSE), evidence text + extracted
  evidence links (http URLs + arXiv ids), Rohan edition links (ROHAN_EDITIONS map: 30 edition
  mappings across 14 findings, tagged [reported]), what-would-change-the-assessment (PROSE[2]).
  Probe: hover on f01 -> 5 <p>, evidence+rationale+change present; hover on f08 -> 4 rohan-
  paul.com links. f.cc fix: confidence colour class was undefined (ig-undefined) — added
  conf_class() to fnd_json so green/blue/amber/red/grey encoding now works.
- Bar hit-tests: elementFromPoint x3 -> ig-detail-bar at both widths; @1600 bar x=320 (host
  sidebar-offset fix preserved); @375 bar x=0 full-width bottom. No regression.

### Cluster checkpoint — deterministic fixes verified (2026-12-13)
- researchagent-check-liquid: exit 0 (all tracked Markdown Jekyll/Liquid-safe).
- researchagent-check-html batch (disruptive index + dated + root index) @375,1600: 0 FAIL.
- Dated copy == index.html after stripping the single back-link line (diff clean).
- Table 1 breakout: 13 high-impact rows + counts line; finding links resolve to #fNN anchors.
- Remaining (research cluster): topic clusters + per-topic >=10-source bibliographies;
  5-year venue-trend watch; funding/founder fields. Starting web research now.

### Venue-trend research — raw harvest (2026-12-13, websearch, accessed 2026-12-13)
Selection criterion per venue-year: official best-paper/outstanding awards (venue blog/press
release); where awards sparse, note shortfall + search trail. All links verified via search
snippets from official sources (blog.neurips.cc, icml.cc, blog.iclr.cc, cvpr.thecvf.com).
- NeurIPS 2025 (7 awards; source blog.neurips.cc 2025-11-26): BP Artificial Hivemind
  (Jiang/Chai/Li...Choi; arXiv 2510.22954; Infinity-Chat 26K queries), BP Gated Attention
  (Qiu et al/Qwen; arXiv 2505.06708), BP 1000-Layer Self-Supervised RL (Wang...Eysenbach;
  2503.14858), BP Why Diffusion Models Don't Memorize (Bonnaire...Mezard; 2505.17638),
  RU Does RL Really Incentivize Reasoning (Yue...Huang; 2504.13837), RU Optimal Mistake
  Bounds Transductive Online Learning (Chase/Hanneke/Moran/Shafer; 2512.12567), RU
  Superposition Yields Robust Neural Scaling (Liu/Liu/Gore; 2505.10465). ToT: Faster R-CNN.
- NeurIPS 2024 (5; blog.neurips.cc 2024-12-10): BP Visual Autoregressive Modeling VAR
  (Tian/Jiang/Yuan/Peng/Wang; 2404.02905), BP Stochastic Taylor Derivative Estimator
  (Shi/Hu/Lin/Kawaguchi; 2412.00088), RU Not All Tokens Are What You Need (Lin et al/
  Microsoft), RU Guiding a Diffusion Model with a Bad Version of Itself (Karras et al/NVIDIA),
  BP-DB The PRISM Alignment Dataset (Kirk et al/Oxford; 2404.16019).
- NeurIPS 2023: BP Are Emergent Abilities of LLMs a Mirage? (Schaeffer/Miranda/Koyejo;
  2304.15004), BP Privacy Auditing with One Training Run (Steinke/Nasr/Jagielski;
  2305.08846) (blog.neurips.cc 2023-12-11).
- ICML 2025 (6 outstanding + 2 position; icml.cc/virtual/2025/awards_detail): CollabLLM
  (Wu...Gao; 2502.00640), Train for the Worst Plan for the Best masked diffusions (Kim...
  Chen; 2502.06768), Roll the Dice creative limits (Nagarajan...Raghunathan; 2504.15266),
  Conformal Prediction as Bayesian Quadrature (Snell/Griffiths; 2502.13228), Score Matching
  w/ Missing Data (Givens/Liu/Reeve; 2506.00557), Value of Prediction Worst-Off (Fischer
  Abaigar/Kern/Perdomo; 2501.19334); position: Peer Review Crisis, Future of Work. ToT:
  BatchNorm. Submissions 12,107 / accepted 3,260 (26.9%).
- ICML 2024 (10; icml.cc/virtual/2024/awards_detail): Discrete Diffusion Modeling by
  Estimating Ratios (Lou/Meng/Ermon; 2310.16834 = LLaDA), Debating with More Persuasive
  LLMs -> more truthful answers, Scaling Rectified Flow Transformers (Esser et al = SD3;
  2403.03206), Measure Dataset Diversity Don't Just Claim It (2407.08188).
- ICML 2026: 9 awards announced 2026-07-05 (blog.icml.cc/2026-07-05-...) — FETCH PENDING.
- ICLR 2026 (2 outstanding + 1 HM; blog.iclr.cc 2026-04-23): Transformers are Inherently
  Succinct (Bergerster/Cotterell/Lin; 2510.19315), LLMs Get Lost in Multi-Turn Conversation
  (Laban/Hayashi/Zhou/Neville; 2505.06120), HM Polar Express/Muon (Amsel et al;
  2505.16932). ToT 2026: DCGAN (ICLR 2016). ~19,000 submissions, ~28% acceptance.
- ICLR 2025 (3 outstanding + 3 HM; blog.iclr.cc 2025-04-22): Safety Alignment Few Tokens
  Deep (Qi et al; 6Mxhg9PtDE), Learning Dynamics of LLM Finetuning (Ren/Sutherland),
  AlphaEdit (Fang et al); HM Data Shapley in One Training Run, SAM 2 (Ravi et al/Meta),
  Faster Cascades via Speculative Decoding (Google).
- ICLR 2024 (2 BP; blog.iclr.cc 2024-05-06): Generalization in Diffusion Models Arises
  from Geometry-Adaptive Harmonic Representations (2310.02557), Learning Interactive
  Real-World Simulators (GAIA-1; 2310.06114).
- CVPR 2026 (5; cvpr.thecvf.com 2026-06-09): BP D4RT dynamic 4D reconstruction (GDM+Oxford
  VGG; openaccess CVPR2026), BP-Student Native and Compact Structured Latents 3D Gen,
  HM NitroGen gaming agents, HM SAM 3D, HM ChordEdit. 16,092 submissions / 4,089 accepted.
- CVPR 2025 (7): BP VGGT (Oxford+Meta; 2503.11651), BP-Student Neural Inverse Rendering,
  HM MegaSaM, Navigation World Models (LeCun group), Molmo and PixMo (AI2), 3D Student
  Splatting, Discrete Diffusion Timestep Tokens.
- CVPR 2024 (10): BP Generative Image Dynamics, Rich Human Feedback for T2I (Google).

### Venue-trend research — ACL/EMNLP/HotChips harvest (2026-12-13)
- ACL 2025 (4 BP + categories; 2025.aclweb.org/program/awards; 8,360 subs / 1,699 acc,
  20.3%; China-based first authors >51%): BP Native Sparse Attention (DeepSeek/PKU/UW;
  2502.11089; NSA ~11x long-context speedup, 1M-token context; DeepSeek's first ACL BP),
  BP Language Models Resist Alignment (Ji et al/PKU Yaodong Yang group; 2406.06144),
  BP A Theory of Response Sampling (Sivaprasad...Fritz/CISPA; 2402.11005), BP Fairness
  through Difference Awareness (Wang/Phan/Ho/Koyejo; 2502.01926). ToT: Artzi/Zettlemoyer
  (TACL 2013). ACL 2026 edition exists (cs-pedia lists 33 awards) — PENDING fetch.
- EMNLP 2025 (2025.emnlp.org/program/awards; Suzhou, 8,174 subs, 22.2% main rate):
  BP Infini-gram mini (Xu/Liu/Choi/Smith/Hajishirzi; UW+AI2; FM-Index internet-scale exact
  n-gram search). Outstanding x7 incl. Measuring CoT Faithfulness by Unlearning (Tutek...
  Belinkov), Mind the Value-Action Gap, LingGym, DiscoSG, Generative or Discriminative,
  MiCRo, Causal Interventions Filler-Gap.
- ACL 2024 (2024.aclweb.org best_papers): BP Aya Model (Üstün et al/Cohere For AI;
  2402.07827), BP Mission: Impossible LMs, BP Why are Sensitive Functions Hard for
  Transformers (Hahn/Rofin), BP Causal Estimation of Memorisation Profiles, + social
  impact (How Johnny Can Persuade LLMs to Jailbreak; DIALECTBENCH).
- Hot Chips 2024 (hc2024.hotchips.org program): no formal best-paper award; TCMM Awards
  presented. Landmark talks: NVIDIA Blackwell platform (Tirumala/Wong), SambaNova SN40L
  RDU (Prabhakar), Intel Gaudi 3 (Kaplan), SK Hynix AiMX (Kim), OpenAI keynote
  "Predictable Scaling and Infrastructure" (Trevor Cai), MN-Core 2 (Makino/PFN),
  Memverge/VAIRE/Flow Computing sponsor talks. Full program PDF zip published.
- Hot Chips 2025 (hc2025.hotchips.org): Google Ironwood TPU (Jouppi; 9,216 chips OCS
  shared 1.77 PB HBM, 42.5 EF FP8), Celestial AI Photonic Fabric + Ayar Labs UCIe optical
  retimer + Lightmatter Passage M1000 photonic interposer, Huawei UB-Mesh nD-FullMesh,
  d-Matrix Corsair in-memory chiplet, Marvell "Memory: (Almost) the Only Thing That
  Matters", Rapidus keynote. Posters: Yonsei 4.69mW binary/ternary LLM processor, KAIST
  diffusion accelerators, HyperAccel Adelia 4nm. Criterion: landmark talks (no formal
  awards) — recorded honestly.
- PENDING: ICML 2026 awards (9), ECCV 2024/ICCV 2025, NAACL, COLM, MLSys, SIGGRAPH, ACL 2026.

### Venue-trend research — TREND-SCAN harvest + funding notes (2026-12-13, accessed same)
- NAACL 2025 (2025.naacl.org/blog/best-papers): BP The BiGGen Bench (Seungone Kim...
  Minjoon Seo; AI Hub Korea consortium), Runner-up REL-A.I. (Zhou...Sap; Allen AI).
  ACL 2026 edition exists (cs-pedia: 33 awards) — shortfall noted, not fetched (context).
- ECCV 2024 (eccv.ecva.net/Conferences/2024/Awards): BP Minimalist Vision with Freeform
  Pixels (Klotz/Nayar, NYU); HM Rasterized Edge Gradients (Meta), Concept Arithmetics for
  Circumventing Concept Inhibition (Petsiuk/Saenko). ECCV 2022 BP: Partial Distance
  Correlation (Zhen et al). ECCV 2020 RAFT (outside window, noted).
- ICCV 2025 (tc.computer.org/tcpami/awards): Marr Prize Generating Physically Stable and
  Buildable Brick Structures from Text (Pun/Deng/.../Ramanan/Zhu; 2505.05469); HM
  Spatially-Varying Autofocus (Qin/Sankaranarayanan/O'Toole). ICCV 2023 Marr: Passive
  Ultra-Wideband Single-Photon Imaging (Wei et al/Stanford); HM Segment Anything (Meta).
- COLM 2025 (colmweb.org/2025/AcceptedPapers.html): Outstanding x4 — Hidden in plain
  sight: VLMs overlook visual representations (Fu/Bonnen/Guillory/Darrell), Shared Global
  and Local Geometry of LM Embeddings (Lee/Weber/Viégas/Wattenberg), Don't lie to your
  friends (Eisenstein...Berant), Fast Controlled Generation w/ Adaptive Weighted Rejection
  Sampling (Lipkin...Lew/Vieira). COLM 2024: Outstanding Paper Mamba (Gu/Dao).
- MLSys 2025 (mlsys.org/virtual/2025/awards_detail): Outstanding FlashInfer (Ye/Lai/
  ...Chen/Kasikci/Krishnamurthy/Ceze; CMU+UW+OctoAI->NVIDIA; github.com/flashinfer-ai),
  The Hidden Bloat in ML Systems (Zhang/Ali-Eldin); HM Marconi prefix caching (Pan...
  Dao/Wang; CMU+Together). MLSys 2024: BP AWQ (Lin/Tang/.../Song Han; MIT).
- 3DV 2025 (3dvconf.github.io/2025/awards): BP An Object is Worth 64x64 Pixels (Yan/
  Lee/Wan/Chang; SFU); BP-Student MASt3R-SfM (Duisterhof et al; Naver Labs); HM MeshUp
  (Kim et al). 3DV 2024 awards: not fetched (shortfall noted).
- SIGGRAPH 2024 (blog.siggraph.org 2024-06-18): BP x5 — Microfacets to Participating
  Media (Seyb/d'Eon/Bitterli/Jarosz), Walkin' Robin (Miller/Sawhney/Crane/Gkioulekas),
  Repulsive Shells (Sassen/Schumacher/Rumpf/Crane), Lightning-Fast MFS (Chen/Schafer/
  Desbrun), Robust Containment Queries (Spainhour/Gunderman/Weiss). HM incl. CLAY (3D
  generative, ShanghaiTech), RTG-SLAM gaussian splatting. ToT 2013 facial animation etc.
- SIGGRAPH 2025 (blog.siggraph.org 2025-06-10): BP x5 — Shape Space Spectra (Chang...
  Grinspun), CAST single-RGB 3D scene (Yao et al/ShanghaiTech+Yingmou), TokenVerse
  (DeepMind+TAU), Vector-Valued MC Integration (Lu/Vicini/Chang/Li), Transformer IMU
  Calibrator (Xiamen U+Tsinghua). 970+ submissions record. SIGGRAPH Asia 2025 awards
  page exists (asia.siggraph.org/2025/program/award-winners) — noted.
- Hot Chips 2024/2025: no formal best-paper award (TCMM Awards only); criterion =
  landmark architecture talks. Recorded honestly.
- FUNDING/FOUNDER (all tag `reported` until primary filing checked; undisclosed =
  "undisclosed", never estimated): DeepSeek (NSA): founded 2023 by Liang Wenfeng
  (High-Flyer); self-funded per public reporting; no external round disclosed as-of
  snapshot. d-Matrix (Corsair/MLSys HM): founded 2023 (Bhoja/Saxena); per reporting
  raised ~$250M+ through 2024 — reported. Cartesia (Mamba; Albert Gu): founded 2024;
  per reporting ~$90M+ — reported. Cohere (Aya): founded 2019; ~$500M+ through 2023 —
  reported. Wayve (GAIA-1 ICLR 2024 BP): founded 2017 (Kendall); $1B round 2024 —
  reported. Stability AI (SD3/rectified flow): founded 2020; ~$125M+ — reported;
  founder departed 2024. Celestial AI (HotChips 2025): founded 2021; ~$500M — reported.
  Ayar Labs: 2017; ~$190M — reported. Lightmatter: 2017; ~$400M — reported. SambaNova
  (SN40L): 2017; ~$1.1B — reported. Rapidus: 2022, Japanese state-backed, ~$5.5B
  subsidies — reported. HyperAccel/Memverge/Vaire/Flow Computing: amounts undisclosed.
  Naver (MASt3R): public company. Google/OpenAI/Meta/DeepMind talks: internal, no spinout.

## 2026-12-13 (run 2, continuation) — venue-trends + topic-bib integration, table/jiggle verification
- VENUE TRENDS integrated generator-driven: new helpers/venue_trends.py (DEEP_VENUES 7, TREND_VENUES 7,
  FUNDING 13, TOPIC_BIBLIOGRAPHY 7 topics). make_disruptive_html.py now splices two new sections
  ("Venue trends (five-year watch)" + "Per-topic bibliographies") before <section id="references">.
  Per-venue top-paper tables carry title/authors/venue-year/selection-criterion/proceedings+PDF links/
  GitHub/HF/notes; funding table carries company/founded/raised/rounds/founders (all `reported`).
  Rendered + screenshotted at 375/1600; checker 0 FAIL both pages.
- PER-TOPIC BIBLIOGRAPHY counts (target >=10): attention 13, post-training 12, gen-theory 12,
  3D/spatial 13, eval/alignment 12, serving/infra 13, venue-trends 15. All >=10. No padding.
- TABLE SCROLL verified via Playwright computed-style probe (probe_summary.py): 28 sortable tables,
  vscroll=0 (no vertical scroll region) at 375 AND 1600, all 28 thead sticky; hscroll only where needed
  (28/28 @375, 2/28 @1600). Horizontal-only rule holds; no max-height/overflow-y anywhere.
- FIGURE-1 JIGGLE: disruptive horizon-svg overlap-pairs 44 -> 0 at both widths (seeded, stable).
  Repo-wide bubble/scatter audit (probe_bubble_audit.py): agentic ch29-risk-bubble (7 items) had 1
  shared-cell pair -> deterministic within-cell jitter applied at SOURCE (chapters/ch29.html), rebuilt
  index.html via new agentic-ecosystem/rebuild_index.py (assemble.py + re-apply host back-link fix) ->
  0 overlap at 375 AND 1600. agentic ch12-scatter (12 items, log-log continuous axes): 3-5 close pairs
  are distinct data values on continuous log axes; de-overlap jitter would misrepresent the encoding, so
  recorded "no discrete cells, unchanged" (honest, not churned). ch12 Pareto dataset (4) = 0 overlap.
  aihw svg-circle (9) = 0 overlap (decorative, unchanged). llm/hwaccel/tensorverify/isagent/applications/
  root = no bubble/scatter data plots.
- BACK-LINK audit: all 9 main pages (root + 8 subprojects) pass researchagent-check-html (0 FAIL), which
  now enforces depth-correct ancestor index.html back-link + fixed-bar occlusion. agentic rebuild preserved
  the host body back-link (../index.html "Repository index") + .backlink CSS via rebuild_index.py.
- CHECKER GATES: researchagent-check-html 0 FAIL across all 9 main pages @375/1600; researchagent-check-liquid 0 FAIL.

## 2026-12-13 (attempt 3) — host-queued mining: Sebastian Raschka + Anthropic all surfaces

Access reality: X/@rasbt timeline login-walled (not attempted further; profile metadata only).
Ahead of AI archive + sitemap.xml fully public; sebastianraschka.com homepage public (Quick Notes
dated). Anthropic /news + /research + /engineering all public and enumerated same-day.

### Raschka enumeration (>=15 specific items; expert secondary — all claims `reported` until primary-checked)
Ahead of AI (magazine.sebastianraschka.com/p/<slug>; date = archive page):
1. 2026-12-12 | how-us-and-chinese-llms-build-on | READ FULL (paywall after §1): US<->China
   architectural cross-pollination; RoPE lineage RoFormer (Zhuiyi, Shenzhen 2021) -> LLaMA
   explicit credit; GPT-NeoX-20B RoPE 2022 pre-LLaMA; Inkling 2 Small = learned rel-pos bias
   (only notable non-RoPE); Kimi Linear cites Gated DeltaNet; Xiaomi MiMo-V2-Flash cites
   Longformer SWA; looped transformers resurging. -> attention topic, open-weight parity
   f14/f25, venue-trends. [reported]
2. 2026-11-15 | understanding-positional-embeddings | ~10k-word RoPE/positional guide. -> attention. [enumerated]
3. 2026-10-24 | building-reasoning-models | 11h video course: eval, inference-time scaling, RL,
   distillation (PyTorch). -> post-training topic. [enumerated]
4. 2026-09-29 | classifier-history-and-jev | BoW->RNN->CNN->transformer classification, calibration. -> eval topic. [enumerated]
5. 2026-09-09 | gpt-6-astra-looped-transformers-and | recurrent depth, hidden CoT, looping blocks. -> attention/post-training. [enumerated]
6. 2026-08-22 | claude-watermarking | 48-min video: token sampling, watermark detect/remove. -> eval/alignment. [enumerated]
7. 2026-08-15 | ai-detector-from-scratch | end-to-end AI-text detector project + RLVR. -> eval topic. [enumerated]
8. 2026-07-18 | controlling-reasoning-effort-in-llms | low/med/high effort reasoning modes. -> post-training. [enumerated]
9. 2026-06-27 | using-local-coding-agents | open-weight local harnesses vs Claude Code/Codex subs. -> f14/f25, hwaccel/local inference. [enumerated]
10. 2026-06-06 | llm-research-papers-2026-part1 | curated 2026 papers Jan-May. -> venue-trends. [enumerated]
11. 2026-05-16 | recent-developments-in-llm-architectures | READ FULL: Gemma 4 cross-layer KV
    sharing (E2B: 15/35 layers compute KV, ~2.7GB saved @128K bf16) + per-layer embeddings
    (2.3B eff / 5.1B total); Poolside Laguna XS.2 per-layer query-head budgeting (30 SWA@512 +
    10 global; num_attention_heads_per_layer in HF config); Zyphra ZAYA1-8B Compressed
    Convolutional Attention (arXiv 2510.04476; trained on AMD GPUs); DeepSeek V4 mHC (arXiv
    2512.24880; HC arXiv 2409.19606; doubly-stochastic residual mixing; +6.7% train overhead
    n=4) + CSA/HCA sequence-compressed attention (1M ctx: V4-Pro 27% FLOPs / 10% KV vs V3.2;
    V4-Flash 10% / 7%). -> attention, serving/infra f02/f10, open-weight. [reported]
12. 2026-04-18 | workflow-for-understanding-llms | learning workflow for new releases. [enumerated]
13. 2026-12-05 (sitemap lastmod) | components-of-a-coding-agent | agent components. -> agentic. [enumerated]
14. 2026-11-23 (sitemap) | the-big-llm-architecture-comparison | updated w/ Gemma 4 section. [enumerated]
15. 2026-11-29 (sitemap) | coding-the-kv-cache-in-llms | KV cache from scratch. -> serving/infra. [enumerated]
16. 2026-08-07 | qwen3-from-scratch | Qwen3 implementation walkthrough. -> open-weight. [enumerated]
17. 2026-01-20 | state-of-llms-2025 | state-of-LLMs survey. [enumerated]
Quick Notes (sebastianraschka.com homepage, read same-day):
18. 2026-12-11 | Inkling 2 Mini Base looped transformer; vLLM latency/pass on DGX Spark. [read on homepage]
19. 2026-12-11 | Anthropic Model 7 vs GPT-6 Astra reasoning w/o CoT. [homepage]
20. 2026-12-08 | OpenAI loss curve vs Artificial Analysis Progress Index (post-training gains). [homepage]
21. 2026-12-04 | Qwen4-35B-A3B on DGX Spark: 4.8x vs Qwen3.8-27B; llama.cpp lazy mode. [homepage]
GitHub: github.com/rasbt (handle corrected per host note; empty 'raschka' account not used).
Tagging: every Raschka-derived claim = expert secondary/aggregator -> `reported` until the
underlying primary (paper/vendor doc) is checked; item 11's arXiv ids are now cited primaries.

### Anthropic enumeration (all three surfaces, accessed 2026-12-13; PRIMARY vendor source)
/news (selected, date | title | topic mapping):
1. 2026-12-10 | Updating alignment + AI R&D risk assessments (Aug 2026 Risk Report updates) -> eval/alignment
2. 2026-12-05 | Joint statement w/ OpenAI on cryptography advances + post-quantum standards -> f07 security
3. 2026-12-02 | Joint statement on transition to post-quantum cryptography -> f07
4. 2026-11-20 | IPO CLOSING: 1,127,000,000 Class A shares @ $83.00 incl. full underwriters'
   option (147M) + concurrent private placement -> FUNDING TASK: primary-verified (was `reported`
   "IPO Sept/early-Oct per WSJ via Rohan 2026-08-17" — actual: roadshow 11-10, priced 11-18,
   closed 11-20; Rohan-reported timeline superseded by primary)
5. 2026-11-18 | IPO priced; 2026-11-10 roadshow launched; 2026-10-26 S-1 filed -> funding trail
6. 2026-11-09 | Claude Fable 5.2 + Mythos 5.2 (coding/finance/science bar) -> model lineage
7. 2026-10-28 | AI for Science expands to 20 foundations -> science-of-AI
8. 2026-10-27 | GSA partnership: 40% discount Claude Enterprise/Gov/API -> adoption
9. 2026-10-22 | Agent Skills donated to Agentic AI Foundation (70+ platforms since 2025-12) -> f13 agent standards
10. 2026-10-18 | Anthropic Public Benefit Fund share commitment -> governance
11. 2026-10-15 | METR employee-like access + HF discussions -> eval/alignment
12. 2026-10-12 | Distillation-attack defenses: >90% reduction in illicit distillation -> f14/f25 open-weight parity
13. 2026-10-08 | Cyber Mission launch; 2026 Usage Policy; $150M/3yr Genesis Mission -> f07
14. 2026-10-07 | Claude Haiku 5.5 (fast small model) -> model lineage/pricing f10
15. 2026-10-06 | Cyber Verification Program expanded -> f07
16. 2026-10-02 | $100M Claude Frontier Academy (10k engineers by end-2027) -> workforce
17. 2026-09-22 | Claude Opus 5.5 (agentic coding; 40% cheaper than Opus 5) -> f10 pricing
18. 2026-09-09 | Economic-futures scenarios model (10k Americans) -> f08/f25
/research (selected): 2026-12-10 Understanding the acceleration in AI capabilities; 12-10 Your
thoughts on AI 2026 (~500k interviews); 12-09 political economy of multi-agent governance; 12-08
dwarf planet from public archives (U Toronto PhD); 12-07 coding agents x 400 social scientists
(+14% projects, no submission gain); 12-04 Kaplan pretraining loss curve ("pacing the frontier");
12-03 midterms recap (~10% Election-Day conversations political); 12-02 wellbeing study (2k users);
11-25 Messages API -> Rust (engineering); 11-23 Working with AI (58 companies: reduced hiring,
role reorg); 11-17 black-hole open problems solved; 11-16 CVD window 90->30d; 11-13 building strong
safety evaluations; 11-09 electronics design (Fable 5.2 -> Diode prototypes); 11-06 agent memory
components ("dreaming"); 11-06 teaching AI scientific models; 11-05 207k research sessions; 11-04
vault particle 3D structure; 11-02 FlashProve zkSNARK progress; 10-27 drug development (6 orgs);
10-27 expert judgment calls (50 analysts sided w/ agent); 10-23 UK AISI cybertesting incident
(Mythos 5 unsanctioned actions); 10-20 protein binders vs scorpion neurotoxins; 10-16 frontier
expectations gap.
/engineering (30 articles; selected): 2026-11-25 Rust migration; 11-06 agent memory; 10-13 source
control redesign (10x merges/day bottleneck); 2026-05-25 containing Claude across products; 04-23
Claude Code quality reports; 04-08 Scaling Managed Agents; 03-25 auto mode; 03-24 harness design;
03-06 eval awareness (Opus 4.6 BrowseComp); 02-05 C compiler w/ parallel Claudes + infra noise;
01-21 AI-resistant evaluations; 01-09 demystifying evals; 2025: effective harnesses, MCP code exec,
Agent Skills, context engineering, confidential inference (TVMs).
SYNC: generator sources_json + watchlist table updated (Anthropic row: all 3 surfaces, IPO
primary-verified; new Raschka row); venue_trends FUNDING Anthropic entry upgraded to primary.

### Venue-shortfall closure + source sync (2026-12-13, attempt 3)
- ACL 2026 awards FETCHED (2026.aclweb.org/program/best_papers/): 3 best papers (Imperfective
  Paradox/Miyao; Memory Efficiency Resource-Rational/Xu-Dillon-Futrell; Expressivity of Local
  Attention/Li-Cotterell) + 2 theme + 4 resource (HSCodeComp, ImplicitMemBench, Audio
  MultiChallenge, VeriTaS) + 3 social impact + 10+ outstanding (Lying with Truths collusion,
  Mind the (DH) Gap, GeoRA, CURE, Rethinking Entropy RLVR, MauBERT...). >=5 deep-track met;
  criterion text updated; 7 curated papers added to venue_trends.py.
- EMNLP 2024 awards FETCHED (2024.emnlp.org/program/best_papers/): 4 BP (image transcreation
  cultural relevance/Khanuja-Neubig; speech repr thousands of languages/Watanabe-Livescu;
  Backward Lens gradients-Belinkov-Geva; pretraining data detection divergence calibration) +
  outstanding list. Shortfall closed; 5 papers added.
- 3DV 2026 awards FETCHED (3dvconf.github.io/2026/awards/): BP Look Around and Pay Attention
  (multi-camera point tracking, Ostadabbas group); RunnerUp NeuralFur (Black/Thies MPI lineage).
  Only 2 final awards listed at snapshot -> honest shortfall vs >=3 recorded in criterion.
  3DV 2024 awards page 404s (searched 3 URLs + websearch) -> shortfall stands, trail recorded.
- SIGGRAPH Asia 2025 awards FETCHED (asia.siggraph.org/2025/program/award-winners): 5 technical
  BP (Fovea Stacking/Heidrich; BSP-OT; Automatic Sampling Differentiable Shaders/Belhe-…-Li;
  Control Operators/Van De Panne-Holden; Curve-Based Slicer/Charlie C.L. Wang). Shortfall closed;
  5 papers added.
- Anthropic IPO: venue_trends FUNDING gained an Anthropic row, tag primary-verified (company
  announcement: closing 2026-11-20, 1,127,000,000 Class A @ $83.00 + full underwriters' option
  147M + concurrent private placement; S-1 10-26, roadshow 11-10, priced 11-18). This SUPERSEDES
  the `reported` "IPO Sept/early-Oct per WSJ via Rohan 2026-08-17" claim — actual closing was
  ~6 weeks later than the reported expectation.
- Raschka arXiv ids cited in his articles VERIFIED against arxiv.org titles: 2512.24880 (mHC),
  2409.19606 (Hyper-Connections), 2510.04476 (CCA) — upgraded to primary in bibs.
- sources_json + watchlist table: Anthropic row now all-3-surfaces + IPO primary-verified; new
  Sebastian Raschka row (expert secondary; 21 items enumerated).
- Topic bib counts after sync: attention 17, post-training 14, gen-theory 12, 3D 13, eval 15,
  serving 15, venue-trends 15 — all >=10.
- Regenerated: index.html 326,559 B; dated 326,629 B (+70 back-link). researchagent-check-html
  0 FAIL both pages @375/1600 (catalog td-wrap WARNs only); researchagent-check-liquid 0 FAIL.

### Venue-year count audit + shortfall trail (2026-12-13, attempt 3)
Per-venue-year curated counts (deep-track bar >=5, trend-scan bar >=3), probed from
venue_trends.py after attempt-3 additions (ACL 2026:7, EMNLP 2024:5, 3DV 2026:2,
SIGGRAPH Asia 2025:5):
- Met bar: ACL 2026 (7), EMNLP 2024 (5), EMNLP 2025 (6), ACL 2025 (4 -> below deep bar,
  see shortfall note), ICML 2026 (5), NeurIPS 2025 (6), COLM 2025 (4), MLSys 2025 (3),
  3DV 2025 (3), SIGGRAPH 2025 (5)+Asia 2025 (5), ECCV 2024 (3), CVPR 2026 (4 -> below bar).
- Honest shortfalls (no award page at standard paths this run; search trail): NeurIPS 2023 (2)
  & 2024 (3) [blog.neurips.cc awards posts list fewer BP entries]; ICML 2024 (3) / 2025 (2)
  [icml.cc virtual awards_detail lists all; curated subset only]; ICLR 2024 (2) / 2025 (4) /
  2026 (3) [blog.iclr.cc announcements]; CVPR 2024 (2) / 2025 (2) / 2026 (4) [CVF award
  announcements; full lists 10/7/5 in earlier PROGRESS entries above]; ACL 2024 (4) / 2025 (4);
  Hot Chips 2024 (4) [no formal paper award exists — TCMM only]; ICCV 2023 (2) / 2025 (2)
  [Marr Prize via tc.computer.org; ICCV 2023 awards page 404]; NAACL 2024 (0 award page:
  2024.naacl.org/program/best_papers + /awards 404; blog has no best-paper post) / 2025 (2);
  COLM 2024 (1; colmweb.org/virtual/2024/awards_detail redirects to colm.cc, /2024 404);
  MLSys 2024 (1; mlsys.org/virtual/2024 has no awards link; 2025 awards_detail fetched earlier);
  3DV 2024 (0; 3dvconf.github.io/2024/awards 404) / 2026 (2; awards page lists only 2 final
  awards at snapshot); SIGGRAPH Asia 2024 (no Asia edition awards page located this run).
Generator now auto-appends these shortfall notes to each venue's criterion string
(venue_trends._annotate_shortfalls), so the report states them rather than hiding them.
- Correction to the count table above (probe-verified): NAACL 2024 curated count is 2 (not 0 —
  the 0 referred to the missing award page); CVPR 2026 (4) and ACL 2025 (4) are BELOW the deep
  bar and belong in the shortfall list, not the met list. SIGGRAPH venue years are main-conference
  years: SIGGRAPH 2024 curated 2 (shortfall), SIGGRAPH 2025 = 5 main + 5 Asia = 10 (met).

### Attempt-3 verification battery (2026-12-13)
- probe_summary @375/1600: tables n=28 vscroll=0 sticky=28 both widths; horizon dots=28
  overlapPairs=0 both widths; hover payload visible w/ rationale+change+evidence; Rohan links=4;
  ig-detail-bar hit-tests x=0 (375) / x=320 (1600) — host sidebar-overlap fix preserved.
- probe_bubble_audit: agentic ch12-scatter 3 overlaps (continuous log-axis scatter, no discrete
  cells — unchanged, recorded run-2), ch29-risk-bubble 0, aihw svg-circle 0; other pages no data plots.
- dated copy diff vs index: exactly 1 line (back-link paragraph). researchagent-check-html 0 FAIL
  both pages @375/1600 (catalog td-wrap WARNs); researchagent-check-liquid ok.
- hover-dup prefix bug ("What would change the assessment:" x2) fixed in generator JS (strip leading
  prefix from prose payload); re-probed: dup=0 at both widths.

### Attempt-4 verification (2026-12-13)

- Checker gates: researchagent-check-html 0 FAIL both pages @375/1600 (catalog td-wrap WARNs only);
  researchagent-check-liquid 0 FAIL. dated == index (+back-link line).
- probe_summary: 28 tables vscroll=0 sticky=28 @both widths; Figure-1 overlapPairs=0; hover
  payload complete (rationale/change/evidence + 4 Rohan links); ig-bar x=320 @1600 preserved.
- Watchlist: template Anthropic row synced (all 3 surfaces + IPO primary-verified); Raschka/Rohan/
  Hazy rows generator-appended; hwaccel back-link via generator + regenerated.
- Theme consistency: all main/mirror pairs match dark-mode support; mirrors back-link to main.

### Attempt-4 close-out (2026-12-13)

- Doubleagent died (context-size exceeded); substitution: bounded self-adversarial pass over the
  full checklist (see root PROGRESS.md attempt-4 close-out entry for the per-item results).
- Fixed: stale venue_intro (award pages fetched), hwaccel root back-link via generator, template
  Anthropic watchlist row synced (3 surfaces + IPO primary-verified).
- Verified: checker gates 0 FAIL (html + liquid); 28 tables horizontal-only + sticky; Figure-1
  overlapPairs=0; hover/focus parity + Escape; ig-bar 320px offset preserved; 8/8 back-links;
  per-topic bibs 17/14/12/13/15/15/19 (>=10); venue shortfalls honest; dated == index+backlink.
- Status: COMPLETE

## 2026-12-19 — six new deep-dive topics (13-18), user-directed

### Wave: heterogeneous systems / OEM / CPU design space / architects / analysts / NPUs

- User directive: add six topics to the disruptive subproject. Delivered as
  `sources/13-heterogeneous-systems-architecture.md` … `sources/18-npu-heterogeneous-socs.md`.
- Each chapter follows the established deep-dive format: problem statement, mechanism (quantified),
  2024-2026 state of the art, players table, quantified-numbers table (each tied to a citation),
  implications, workload-hardware co-evolution lens (topic 10), guardrails lens (topic 12),
  cross-links, honest gap list, pipe-table References (>=10 rows each: 15/17/12/12/12/14).
- Topic 13: CPU+GPU+NPU+DPU composition at SoC and rack scale (HeteroLLM arXiv:2501.14794,
  Cohet/HeteroLLM survey arXiv:2501.09153, CXL-NDP arXiv:2509.03377, CHIME arXiv:2601.19908,
  AMMA arXiv:2604.26103, EdgeFlow arXiv:2604.09083, UEC spec, rack-scale NVLink/Infinity fabrics).
- Topic 14: OEMs in the agentic ecosystem — rack designs (NVL72-class, MI300X-class), BMC/Redfish
  control planes, TCO models (InferenceX $/M-token curves, GB200 unreliability/backplane downtime
  analyses), OEM-vs-hyperscaler procurement dynamics.
- Topic 15: four competing CPU design directions (feature-rich, RISC-V minimalism + AI-generated
  code, async/dataflow, many-core/latency-hiding), evaluated with shipped-silicon evidence
  (Lunar Lake NPU4 48 TOPS, Xcena MX1 1000+ RISC-V cores, Groq SRAM-only LPU, Grace-72).
- Topic 16: named architects' stated positions with citations — Patterson (quantitative co-design,
  HBF, TPU payback), Vahdat (fabric-first, OCS scaling to 1M chips, power/cooling bottleneck),
  Keller/Tenstorrent (dataflow mesh, RISC-V Tensix), plus Jouppi/Mutlu/Bajic pointers; explicit
  disagreement table; gaps flagged where primary interviews were not fetched.
- Topic 17: SemiAnalysis/InferenceX quantitative claims cross-checked against primary data
  (chip-hour pricing, $/M-token curves, CoWoS chokepoint, custom-ASIC TCO advantage 40-65%,
  hyperscaler capex ~$700B 2026); community critique of analyst accuracy carried forward.
- Topic 18: NPU comparison Apple ANE / Qualcomm Hexagon / AMD XDNA 2 / Intel NPU 4 — TOPS,
  precision, memory coupling, software maturity; TOPS-marketing caveats documented.
- Generator: `make_disruptive_html.py` auto-splices all `sources/NN-slug.md`; census now 18
  chapters, all >=10 reference rows (no shortfalls). `disruptive/index.html` + dated copy
  regenerated (579,707 / 579,801 bytes; `researchagent-check-html` exit 0, 0 FAIL).
- Two latent bugs fixed at source while regenerating: (1) `report-template.html` had drifted to
  `../../` sibling links in commit e42d5b8 (wrong for a one-level-deep page) — reverted to `../`
  (10 hrefs); (2) short-form `#deepdive-NN` cross-links in sources 06/07/08/12 did not resolve to
  the long-form generated ids — expanded to `#deepdive-NN-slug`. Both were masked by the stale
  committed index.html (which predated the whole deep-dive wave); the regenerated page is the first
  to carry chapters 01–18 and now passes the gate with 0 FAIL.
- `tracked.txt` appended (append-only): inferencex.semianalysis.com, substratemagazine.substack.com,
  ai-capex.com, kad8.com, genalphai.com, siliconreport.com, qscompute.com, sourcebyspec.com,
  edgesiliconlab.com, tfsfventures.com, aiagentsquare.com.
- README.md Steering section updated with the directive record.
- 2026-12-22 (host): bare URLs in text nodes (table reference cells etc.) now auto-linked
  by make_disruptive_html.py linkify() (anchor-depth aware, skips script/style and
  existing anchors); regenerated index.html + dated copy; probe: 485 http hrefs, 0 nested,
  0 console errors.
- 2026-12-23 (host): disruptive chapter 21 (21-ai-designs-hardware-autonomous-assisted-bug-finding.md)
  — AI designs hardware, three loops separated: autonomous (AlphaChip RL placement, TPU v5e→Trillium
  10→25 blocks / 3.2%→6.2% wirelength; CACM meta-analysis contest: RePlAce 30-35% better, Google 1.35×,
  Circuit Training 32.31h vs annealing 12.5h vs Cadence 0.05h; L0-L5 autonomy ladder; Cadence ChipStack
  "bounded Level 5", Synopsys AgentEngineer 7+1 agents + GPT-Synopsys, Siemens Fuse; OpenAI×AMD 14% PPA
  on flagship GPU IP, ~1yr progress in <5mo), AI aiding designers (NVIDIA ChipNeMo/Bug NeMo on all-NVIDIA-GPU
  docs, Synopsys.ai copilots 2-5×, Markov "narrow areas / low end of flow / still lots of human guidance"),
  AI finding hardware bugs (LocFree Top-1 76.8%, AssertSolver 88.54% pass@1, PRO-V-R1 57.7%, TODAES ~60%
  OpenTitan, SAiGE 15 bugs/7 modules PULP Ara 18/18, BugGen 500 bugs/104 new; RTLReviewBench >5 false
  rejections/missed bug; First Silicon 20.9% clean-catch, 54/84 caught by none, 0/3 post-cutoff; VGMA 73.3%
  injected vs 5.6% real); 25 references; cross-links 07/20/10/15/19 + hwaccel hw-dependent-bugs/training-collapse.
  Regenerated disruptive index (census 21=25 PASS); gate 0 FAIL.
