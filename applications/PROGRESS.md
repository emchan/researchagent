# applications — progress log

Running checkpoint of research facts gathered for `applications-research-qwen4-35b-a3b-2026-12-08.html`
(README directive: persist partial results as produced). Snapshot date: 2026-12-08. All web sources
accessed 2026-12-08 unless noted. Evidence tags: `reported` = vendor/press/leaderboard claim;
`estimate` = computed/judgment; `unverified` = could not confirm from a primary source.

## Deliverable status

| Deliverable | Status | Evidence |
|---|---|---|
| `applications-research-qwen4-35b-a3b-2026-12-08.html` | **complete** | 83 KB; Playwright render check 2026-12-09: 0 console/page errors, 0 missing anchors; 20 required sections; 4 sortable tables; 4 hand-rolled SVG figures; 2 workflow SVG diagrams; live search + outline + # permalinks; model+date attribution; AI disclaimer; references appendix with access dates + open questions |

## Fact base (research so far)

### Terminal-Bench
- Current official board: **Terminal-Bench 4.1 = 66 tasks**, same task set as 4.0 with **hardened
  verifiers** (correctness + reward-hacking resistance) — `reported` —
  https://snorkel.ai/leaderboard/terminal-bench ; org board https://hub.harborframework.com/orgs/terminal-bench/datasets/terminal-bench?tab=leaderboard
- Primary repo: https://github.com/laude-institute/terminal-bench ; site https://www.tbench.ai/ ;
  harbor framework https://github.com/harbor-framework/terminal-bench
- Published scores are board-dependent: GPT-5.5 84.7% (llmbenchmark.ai, Nov 2026,
  https://llmbenchmark.ai/benchmarks/epoch-terminal-bench); Meta 76.2%±2.4 and GPT-5.6 Luna
  (Codex CLI) 75.7%±2.6 on TB 2.1 board (snorkel.ai, Jun–Jul 2026); benchleader.com tracks
  tbench.ai current board. sdclabs.com: TB 2.0 top score rose 20% (Feb 2025) → 77.3% (early 2026).
- **Terminal-Bench-Science** announced Aug 2026 (Artificial Analysis; GPT-6 Astra max 63%,
  Claude Opus 5.5 xhigh 62%) — `reported`, secondary aggregator.

### τ-bench / τ²-bench
- Original: arXiv 2406.12045 (Yao, Shinn, Razavi, Narasimhan — Sierra); repo
  https://github.com/sierra-research/tau-bench (retail, airline; later added `telecom` troubleshooting
  domain; repo says "use τ²-bench as the latest version") — `reported`.
- Successor: https://github.com/sierra-research/tau2-bench — text half-duplex + **voice full-duplex**
  evaluation; releases added **banking** and **knowledge-retrieval** domains (agents must find info in
  large corpora before acting) — `reported` (GitHub releases).
- Board (cekura.ai summary, Nov 2026): tau2-bench text pass^1 top: Qwen3.5-397B-A17B 87.9%,
  Claude Opus 4.5 85.3%, GPT-5.2 84.8% — `reported` via aggregator; verify against repo leaderboard.
- longtermwiki.com: best 69.8%, median 58.8% (different board/normalization — illustrates board variance).
- Evaluator-disagreement study: arXiv 2611.14581 "When Evaluators of AI Agents Disagree" (native
  scoring vs LLM judges vs commit-boundary checks on tau2-bench commit 363133a, airline+retail).
- pass^k reliability metric is the τ-bench contribution (distinct from pass@k) — check original paper.

### AgentKernelArena
- Primary source fetched 2026-12-08: arXiv:2605.16819 (Younesian, Ouyang, Rafati, Rezagholizadeh,
  Zhou, Liu, Liu, Liu, Yang, Li, Liu, Li, Appia, Gu, Barsoum — AMD; submitted 16 May 2026;
  https://arxiv.org/abs/2605.16819 ; PDF /pdf/2605.16819 ; HTML /html/2605.16819v1).
- Abstract-confirmed facts: **196 tasks** spanning HIP-to-HIP, Triton-to-Triton, PyTorch-to-HIP;
  evaluates **complete agent workflows** in isolated workspaces with gated compilation/correctness/
  performance checks + centralized scoring + **unseen-configuration generalization protocol**;
  agents tested: Cursor Agent, Claude Code, Codex Agent; near-perfect compilation, high correctness;
  mean speedups up to **6.89x** (PyTorch-to-HIP), **6.69x** (HIP-to-HIP), **2.13x**
  (Triton-to-Triton); **PyTorch-to-HIP shows substantial correctness drops on unseen shapes**
  (agents hardcode shape-specific assumptions); HIP-to-HIP and Triton-to-Triton largely transfer.
- Per applications/README.md (paper version counts): HIP-to-HIP 24, Triton-to-Triton 148 (from
  vLLM/ROCmBench), PyTorch-to-HIP 24 = 196. Recheck against current repo revision before repeating.
- Repo: https://github.com/AMD-AGI/AgentKernelArena ; ROCm blog
  https://rocm.blogs.amd.com/software-tools-optimization/agent-kernel-arena/README.html ;
  OpenReview PDF exists. Hardware: AMD Instinct MI300X/ROCm in reported evaluations (README);
  repo docs reference gfx942/gfx1201 defaults + mi355x-runtime docs.

### Coding agents (SWE-bench Verified)
- Board variance is the story: llmstiger.com top Claude Opus 4.7 (max) 83.5% (median 56.4%, n=73);
  Kaggle board top Claude Opus 5.5 (Max) 98.2% w/ mini-swe-agent 2.4.6 harness at $1.79/task;
  Vals AI board top Claude Opus 5 97.0%, DeepSeek V4 Pro 96.4% (theaggregate.ai); benchleader
  bash-only top Claude Opus 4.5 76.8%; tokenando top Claude Opus 4.8 88.6%.
  → harness + board + attempt budget explain the spread; report per-board with dates.

### Finding security bugs
- SEC-bench: arXiv 2605.26548 (Lee et al.) — multi-agent scaffold auto-constructs repos with real
  vulnerabilities; NeurIPS version exists (bytez.com mirror).
- CVE-Bench: Zhu et al. 2025, cited 157 — sandbox for exploiting real web-app CVEs
  (https://experts.illinois.edu/en/publications/cve-bench-a-benchmark-for-ai-agents-ability-to-exploit-real-world/).
- CyberGym / ExploitGym (LinkedIn evaluation posts); CyberExplorer arXiv 2602.08023 (offensive
  security simulation); SecTest-Eval (OpenReview V4YGa3V2QO — PoC generation for 203 vulnerable
  C/C++ functions).
- ICLR 2026 paper (proceedings.iclr.cc ...c876a2935a90aff21874e14c07dc3e33): LLM agent pipeline
  confirmed **34 zero-day vulnerabilities**, all responsibly disclosed.
- Reference implementations (from applications/README.md): anthropics/defending-code-reference-harness
  (+ docs/blog-post.md find-and-fix guide), anthropics/oss-scanner, openai/codex-security.

### Medical
- PhysicianBench: arXiv 2605.02240 — LLM agents on physician tasks grounded in real EHR environments.
- TeleMedBench: arXiv 2611.38796 — multi-turn tool-use, 996 cases (579 public split from NEJM/BMJ
  case reports + MedEdPORTAL).
- MedScribe leaderboard: https://www.vals.ai/benchmarks/medscribe — SOAP note quality by section.
- Omission blindness: arXiv 2608.31016 — "LLM Judges Verify Presence, Not Absence"; omission is the
  dominant ambient-scribe error class in published audits.
- Ambient scribe scaling: Nature npj Digital Medicine 2026 (s41746-026-02554-0, cited 25) — barriers
  and opportunities; PMC13052704 ambient scribe documentation review.
- MedConv / ACI-BENCH: arXiv 2610.08161 — 300 encounters EN/DA/DE, Corti comparison.

### Hardware design (RTL) benchmarks
- VerilogEval v1/v2 (Liu et al. 2023), RTLLM v1.1/v2 (Lu et al., ASP-DAC; 50 designs each),
  CVDP, ChipBench — LeanHardware (arXiv 2612.05355) evaluates across all four, 329 designs, using
  official testbenches + Lean 4 formal assurance.
- RTL-BenchLS: arXiv 2606.08976 — 10,000+ formally verified RTL reasoning/generation tasks.
- RTL-BenchMT: https://github.com/hkust-zhiyao/RTL-BenchMT.
- Synthesis-in-the-loop evaluation: arXiv 2603.11287 — 32 models, 202 Verilog tasks (VerilogEval +
  RTLLM), 5 attempts each, staged pipeline (Icarus Verilog syntax → ...).
- Benchmarking LLMs for Verilog Design Flows: arXiv 2607.22759 — 50 curated tasks, reproducible
  platform, iterative refinement + AST-based repair.
- IEEE critical review (ieeexplore 11398091): GPT-4.1, Claude Sonnet 4, Llama 4 Maverick on
  VerilogEvalV2 + RTLLM-v2.0.

### Financial risk / payments
- JPMorgan: ~$18B annual tech budget, **400+ production AI use cases** by early 2026
  (councils.forbes.com "Agentic Banking Is Creating A New Category Of Financial Risk"); another
  source says **450+ use cases, ~$1.5B annual value** (neuralfactory.ai) — conflicting counts, report both `reported`.
- JPMorgan blocks outside AI agents (Meta Muse, Instinct) from direct account access
  (cnbc.com 2026-10-13) — access-control posture for third-party agents.
- JPMorgan payments blog: "AI Payment Agents Need Enforceable Controls, Not Prompts"
  (jpmorgan.com/payments/newsroom/ai-agent-controls-payments); Hyundai Card + Kinexys agentic
  payments PoC with **digitally signed AI agent mandate** managing Euro liquidity
  (jpmorgan.com/payments/newsroom/hyundai-card-kinexys-agentic-payments).
- SSRN comprehensive review: AI in banking risk management + AML (papers.ssrn.com 5161209).
- Vendor claims (Gradient Labs, Sardine via gradient-labs.ai) — `unverified` marketing, do not repeat as fact.

### Customer support
- supportrequest.ai/benchmarks: resolution 53–77% (p25–p75 style ranges), automation median 70%,
  containment median 74%, deflection median 75% — `reported` aggregator.
- Gamut: top-quartile deployments resolve ~59% autonomously vs bottom quartile 22%.
- Lorikeet (195 deployments): median AI resolution 70%, published range 15%–98.3%; "why most of
  them lie" — metric-definition sensitivity.
- myaskai.com: **metric naming moves the resolution rate by up to 17 points** (containment median
  58.2% vs one-touch resolution 75% vs "resolution" 72.5%).
- Crisp state-of-support: 2–5-agent teams' autonomous resolution rose 12%→39%; single-agent 20%→44%.
- mavenagi: 74% of orgs rolled back or shut down ≥1 agent post-deployment; rollback rate 81% among
  mature-governance orgs.
- Sierra: Airtable AI resolution rate hit 80% (sierra.ai/customers/airtable) — vendor case study.
- τ²-bench domains (retail/airline/telecom/banking/knowledge-retrieval) are the controlled
  customer-service reliability measure; synthetic users ≠ real-customer satisfaction.

### Deep research
- BrowseComp (OpenAI, https://openai.com/index/browsecomp/): o1-no-browsing 9.9%, OpenAI Deep
  Research ~51.5% (solves around half); human trainers gave up on 70.8% of 1,255 questions attempted.
- DeepResearch Bench: ICLR 2026 (cited 295); 100 tasks, 22 fields; RACE 5-facet scoring;
  https://deepresearch-bench.github.io/ ; https://github.com/Ayanami0730/deep_research_bench
- QUEST (arXiv 2605.24218): Quest-35B reaches BrowseComp 64.6%, DeepResearch Bench 48.2%,
  Mind2Web 2 30.7% — fully synthetic training tasks.
- AREX (arXiv 2607.21461): recursively self-improving deep-research agent.
- Related benchmark families: GAIA, WideSearch (Wong et al. 2026), DeepSearchQA;
  arXiv 2602.22675 (search-more-think-less efficiency).

## Open questions / to verify
- [ ] AgentKernelArena current repo task counts per category (24/148/24 from README's paper version).
- [ ] τ²-bench official leaderboard numbers vs aggregator summaries.
- [ ] Terminal-Bench 4.1 task count 66 — confirm on tbench.ai / GitHub release.
- [ ] JPMorgan use-case count discrepancy (400+ vs 450+).
- [ ] Which support benchmark numbers are independently reproduced vs vendor-reported.

## 2026-12-19 — Added "Compliance & regulation as design constraints" section (user request)

New `<section id="compliance-regulation-design">` added to both `applications/index.html` and
the research twin `applications-research-qwen4-35b-a3b-2026-12-08.html` (bodies identical; the
back-link line remains the only per-file difference). Content: regulatory-map table (GDPR/CCPA,
EU AI Act, HIPAA/HITECH, PCI-DSS, FCRA/GLBA/SEC 17a-4, FedRAMP/HITRUST/ISO 42001, PIPL/DSL →
binding obligation → application-design consequence → infrastructure consequence, evidence-chipped);
recurring design consequences (minimization as retrieval property, explainability as product
surface, model change management, retention as architectural guarantee, oversight workflow);
infrastructure consequences (residency/sovereignty, tenancy isolation, audit infrastructure, key
custody, egress segmentation); cost-reducing patterns (per-jurisdiction deployment profiles,
policy-as-code gates, evidence pipeline built once, contract clauses as architecture requirements,
abstraction seams); open questions; takeaways box. Cross-links to the safety section and to the
agentic-ecosystem TCO calculator (`../agentic-ecosystem/index.html#tco-calc`). README Scope gains a
third track describing the section. Outline nav is client-generated from `main section`, so the new
section appears automatically (verified in-browser: 21 outline entries, permalink, table + chips
render, 0 console errors). Both copies well-formed: 0 unclosed/mismatched tags.
Cross-link added to the ecosystem-side discussion: the residency bullet now links to
`agentic-ecosystem/index.html#ch7b` (Ch 7b — multi-datacenter KV caching and data placement
under regulation), added the same day.
- 2026-12-22 (host): added #isolation-substrate-choice section — quantified per-application-type
  substrate choice (runc vs gVisor vs Firecracker/Kata) from public benchmarks: syscall-profile
  mapping, full-cycle p50s, Firecracker boot/overhead/IOPS caps, gVisor spawn/syscall multipliers;
  sources linked (NSDI20, AgentConnect 2026-12, computingforgeeks 2026-11, HotCloud19, gVisor@Ant).
- 2026-12-22 (host): added #sandbox-escape-discussion section — six escape-vector classes with
  disclosed 2026 incidents (trust-handoff/config poisoning, permission-policy rewrite, egress
  misconfig, socket/privileged escape, harness self-modification, kernel/VMM), mitigations, and
  this repo's deliberate trade; 15 anchored sources.
- 2026-12-23 (host): added "Bug lifecycle: discovery, backporting, validation, adversary,
  cat-and-mouse" section — frontier-lab discovery pipelines (Google Naptime→BigSleep→PageBreak→
  Fortify: 13-year sandbox escape, 500+ XSS near-zero FP; BigSleep 94% vs syzbot 26% vs XBOW 12%
  fix rates; Anthropic CVD 5,279/1,424/910; MDASH 9,791→99→55; AIxCC 54 found/43 patched; ENISA
  95% TP); backporting economics (4.19: 30,109 patches, Levin+KH ~96%; 3.10: 6,597 backports,
  1,310 post-year-3, 99.86% success; UT Austin: 149/mo, 51-day propagation, 97.5% unmodified);
  validation window collapse (39.5% exploited on CVE day; TTE 63d→5d→-7d; DBIR 43d median, 26%
  remediated; CISA older>recent); AI trust cases (DiffTestGen 78.2% PRs, DiffSpec 1,901 tests,
  Cleverest <2min = WAFLGo 24h, OSS-Fuzz-Gen 87%/81% SR, 15 new vulns); AI adversary (SysEvolve
  257 CVEs→1,148 ranges, CyberArena/WarBench/BountyBench, TSE non-monotonic equilibrium); cat-and-
  mouse resolution (discovery commodity → fix throughput is the game; old internet-facing software
  is the asymmetric battleground). applications-research HTML predates this (static 2026-12-08
  writer artifact); README is the source of truth.
- 2026-12-23 (host): bug-lifecycle section — "AI backporting: research and practice" subsection:
  FixMorph (ISSTA'21, 75.1%), PatchNet (TSE'21), AUTOSSEL (Levin, in production, embeddings +
  multi-LLM voting), TSBPORT (CCS'23, 87.59%), PatchScope (FSE'25), PortGPT (S&P'26, 89.15%/62.33%,
  9/18 merged upstream), MIGGPT (NeurIPS'25, 74.07%), PatchGPT (FMSE'26, 50.96%), MSR'24 porting
  practices, Trail of Bits×Codex (149 CVE fixes, ~30min/backport, unfixed-CVE-per-branch table,
  95% LTS installs); selection-vs-execution maturity split; kernel ML policy forming (LWN 2025-12).
