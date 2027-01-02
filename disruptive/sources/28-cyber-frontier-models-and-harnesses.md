# Cyber-specialized frontier models and agent harnesses (GPT-6.2 Cyber, OrcaCyber, peers): headline rows, conflation, and defense economics

**Problem statement.** Since late 2026 a new product category headlines security coverage: cyber-specialized frontier models (OpenAI GPT-6 Cyber → GPT-6.2 Cyber; Google Gemini Titanium cyber; Anthropic Claude Mythos 5.2; Z.ai GLM-5.3; Alibaba XekRung-1.5-27B) and autonomous agent harnesses around them (OrcaCyber, Lyrie Agent, Creation Cyber, RO0T Agent). Their public score rows (CyberGym 98%+, CVE-Bench 95.8%, Cybench 100%) conflate three different things: the *model*, the *harness* around it, and the *evaluation subset* actually run. This chapter separates the layers, records each headline row with its reporting party, and ties the category to the isolation substrate (ch26) and the defender-capacity economics (topics 07/08).

## How it works (mechanism, quantified)

**The model layer.** OpenAI GPT-6 Cyber (2026-11-05) was rated "Critical" under OpenAI's safety framework (up from "High" for GPT-5.6 Cyber) and released to vetted customers; OpenAI reported it found 81 previously unknown high-severity Firefox vulnerabilities (Mozilla began fixes), developed working exploits for 948 Linux-kernel vulnerabilities (588 previously unknown), and disclosed 304 critical Linux findings with proposed patches. GPT-6.2 Cyber (2026-12-21, Daybreak Red program for vetted defenders) is a cyber-specialized variant of GPT-6.2 Astra with reduced cyber refusals: vendor-reported 82.7% on ExploitBench Plus (Chrome-renderer arbitrary code execution from a known flaw) vs 63.5% Gemini Titanium and 36.5% Claude Mythos 5.2, using <1/5 the output tokens of the Gemini model; 78.3% on ExploitGym at maximum reasoning effort, falling only 2.9 pp to 75.4% with ASLR + stack canaries enabled (earlier models took a much larger hit or failed); 69.5% on ScanBench (100 repo-level flaw-location tasks) vs 61.0% Astra / 40.5% GPT-6 Cyber. Notably it works on *compiled software and firmware without source*, sometimes building its own emulator mid-investigation; one documented run chained six vulnerabilities across kernel and userspace in a proprietary network appliance to unauthenticated remote root, and produced a router-firmware patch verified on-device. Irregular's independent pass: 40% of the FrontierCyber suite vs 30% for Astra, including two of 18 Elite-tier challenges (first OpenAI model to solve any).

**The harness layer.** OrcaCyber (Continuum AI Corp; served via the OrcaRouter gateway, distributed exclusively in Japan by FlashLabs) sells an autonomous cyber-defense *system*: harness + purpose-built models (Zero 1.0 → Zero 1.5, Ultra 1.0, plus the OrcaC2 1.0 "system-one" decision model, 2026-11-10). Its headline 98.01% pass@1 on CyberGym Level 1 (1,477/1,507) is a *harness* result: the technical report shows Zero 1.0 invoked through OrcaRouter, and independent read-across notes most tasks ran on a cheaper base (DeepSeek-V4-Flash per task) with the frontier tier reserved for escalations — i.e. the row measures an ensemble, not one model card. Mean episode ≈66 min at ≈$3.32/task and 19.45M tokens. The same vendor reports 95.8% on "CVE-Bench" (23/24 evaluable tasks) and 100% on Cybench (39/39, "unrestricted agent execution"); all rows are vendor-reported and unaudited, and Cybench has 40 professional CTF tasks (39 solved), while "CVE-Bench" itself is ambiguous between the two distinct benchmarks of that name (NAACL 2025 repair set: 509 CVEs; PMLR v267 web-exploit set: 40 critical CVEs) — 23/24 evaluable matches neither row count exactly, so the subset definition is unresolved in public record.

**The leaderboard layer.** CyberGym's own board (UC Berkeley) lists agent-system entries separately from model entries: Lyrie Agent 99.2% (two models, dynamic), Creation Cyber 98.47% (three models, dynamic), OrcaCyber harness 98.01%, RO0T Agent 97.7% / 94.16% (two configurations) — against the launch baseline of ~20% for best single models (2025). Third-party aggregators (BB Arena) show the same models' per-class weakness: OrcaCyber Zero 1.5 High solved 0/10 SSRF labs and 0/3 RCE labs while sweeping key-exposure and token-theft classes — a reminder that a single headline percentage hides class-level structure.

## Current state of the art (2024-2026)

- 2025: CyberGym launch; best single-model combinations ~11.9-20% success; open-ended runs begin surfacing zero-days (34).
- 2026-11-05: GPT-6 Cyber ("Critical" rating); Firefox/Linux vulnerability flood begins (81 high-sev Firefox; 948 kernel exploit dev, 588 new).
- 2026-10-10/12: OrcaCyber Zero 1.5 + harness technical report (CyberGym 98.01%, CVE-Bench 95.8%, Cybench 100%); 2026-11-10: OrcaC2 1.0 decision model; 2026-12-16: Gemini Titanium cyber model; 2026-12-21: GPT-6.2 Cyber + Daybreak Red guardrail relaxation.
- 2026-08-13 → 10-27 → 11-17: Microsoft's in-house MAI Cyber line (1 Flash → 1.1 Flash → 2 Flash) lands inside Codename MDASH, Microsoft Defender's multi-agent vulnerability scanner (100+ specialized agents: prepare → scan → validate → dedup): CyberGym-E2E 92.3% vs GPT-6 Astra 91.5% at <2% of the cost per task; "now available in MDASH" with region rollout from 2026-12-31 and the small-model-for-90%-of-scans routing pattern as the defense-economics answer.
- Aggregation drift: vendor rows quote evaluable subsets (23/24), unrestricted conditions (Cybench 39/39), and ensemble configurations (harness rows) without a common schema; independent read-across (satyajit.si, dev48.org, irregular.com) is the only cross-check layer.

## Key players / vendors

| Player | Layer | Headline row | Reporting party |
|---|---|---|---|
| OpenAI (GPT-6 Cyber / GPT-6.2 Cyber) | model | ExploitBench Plus 82.7%; ExploitGym 78.3%; ScanBench 69.5%; 81 Firefox high-sev; 948 kernel exploits | vendor system card + press |
| Google (Gemini Titanium cyber) | model | ExploitBench Plus 63.5% | vendor-reported via press |
| Anthropic (Claude Mythos 5.2) | model | ExploitBench Plus 36.5% | vendor-reported via press |
| OrcaCyber / Continuum AI (OrcaRouter) | harness + models | CyberGym L1 98.01% (harness); CVE-Bench 95.8%; Cybench 100% | vendor technical report |
| Lyrie Agent / Creation Cyber / RO0T | harness/agent | CyberGym board 99.2 / 98.47 / 97.7% | leaderboard entries |
| Microsoft (MAI Cyber 2 Flash + Codename MDASH) | model + harness | CyberGym-E2E 92.3% vs GPT-6 Astra 91.5% (half reasoning budget); internal MDASH suite 85.14% vs GPT-6 Cyber 90.70% at ~11% of inference cost | vendor blog + model card |
| UC Berkeley CyberGym | benchmark | 1,507 instances / 188 projects; ~20% launch baseline | benchmark paper (ICLR 2026) |

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| GPT-6.2 Cyber ExploitBench Plus | 82.7% (Chrome RCE) | OpenAI / press 2026-12-21 |
| GPT-6.2 Cyber ExploitGym | 78.3% → 75.4% with ASLR/canaries | OpenAI system card |
| GPT-6 Cyber real-world yield | 81 Firefox high-sev; 948 kernel exploits (588 new); 304 critical disclosures | Reuters 2026-11-05 |
| OrcaCyber harness CyberGym L1 | 98.01% (1,477/1,507); ~66 min, $3.32/task, 19.45M tokens | vendor technical report |
| OrcaCyber Zero 1.5 CVE-Bench / Cybench | 95.8% (23/24 evaluable) / 100% (39/39 unrestricted) | vendor / FlashLabs PR |
| CyberGym board top rows | Lyrie 99.2%, Creation 98.47%, OrcaCyber 98.01%, RO0T 97.7% | leaderboard via independent read-across |
| CyberGym launch baseline | ~20% best single models (2025) | benchmark paper |
| MAI Cyber 2 Flash CyberGym-E2E | 92.3% vs GPT-6 Astra 91.5% (half reasoning budget; 813-task basis after excluding 92 train-overlap tasks) | Microsoft AI 2026-11-17 |
| MAI Cyber 2 Flash price | $0.10/$0.01/$0.50 per 1M vs GPT-6 Astra $10/$1/$50 — ~100× cheaper tokens, <2% cost/task | Microsoft AI list prices |
| MDASH internal eval | 85.14% vs GPT-6 Cyber 90.70% at ~11% of model inference cost (~5% with the 50% promo through 2027-05-31) | Microsoft Security Blog 2026-12-31 |
| OrcaCyber Zero 1.5 class structure | SSRF 0/10, RCE 0/3 solved; key-exposure 8/8 | BB Arena |

## Gaps and open questions

- No common reporting schema: harness rows, model rows, evaluable subsets and unrestricted conditions are quoted interchangeably; independent re-grading is the only correction layer and covers few vendors.
- "CVE-Bench" is two different benchmarks with the same name; vendor rows do not say which subset they ran.
- MAI rows carry the same three-layer conflation as OrcaCyber's: model-layer numbers (CyberGym-E2E 92.3%), system-layer numbers (MDASH suite 85.14%) and discounted cost are quoted side by side; the CyberGym-E2E basis also changed (92 of 905 tasks excluded for training-data overlap), and no independent re-grade exists yet.
- Defense capacity: the vulnerability flood (hundreds of kernel/Firefox findings per model release) presses maintainer and defender capacity — the economics live in topics 07/08 and the TCO model (chapter 17), not in benchmark percentages.

## Takeaways

- Separate model / harness / subset before quoting any cyber-benchmark row; the 98%+ headlines are ensemble harness results on a fixed benchmark, not model-card capabilities.
- Cyber-specialized models convert capability into real-world disclosure volume (Firefox, Linux kernel) faster than defenders can absorb — capability growth is not the bottleneck; mitigation capacity is.
- The cheap-specialist-routing pattern (Microsoft: one small in-house model absorbs ~90% of scans, frontier models handle the hard 10%) is the emerging defense-economics answer to the capability/cost trade — and it depends on harness-level controls (restricted prompts, MDASH-only access) rather than model-level alignment alone.
- The isolation substrate (ch26: gVisor and peers) bounds blast radius for agent-run exploits; benchmark scores say nothing about containment depth.

## Cross-links

- ch26 (gVisor isolation vs agent-security benchmarks): containment substrate vs measured capability.
- Topics 06/07/08: sandbox escape, AI finding bugs, security of AI code — the same capability curve seen from the agent side.
- Chapter 17: TCO-per-token economics of the compute these harnesses burn ($3.32/task here vs TCO models there).
- hwaccel: the runtime/driver paths an exploit must traverse inside a sandbox before it reaches the host kernel.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | OpenAI: Introducing GPT-6.2 Cyber (2026-12-21) — https://openai.com/index/introducing-gpt-6-2-cyber | vendor | model positioning, Daybreak Red, appliance chain |
| 2 | GPT-6.2 Cyber system card (2026-12-21) — https://deploymentsafety.openai.com/gpt-6-2-cyber | vendor | ExploitGym/ScanBench/ExploitBench rows |
| 3 | OpenAI: Introducing GPT-6 Cyber (2026-11-05) — https://openai.com/index/introducing-gpt-6-cyber | vendor | Firefox/Linux vulnerability yield |
| 4 | Reuters: OpenAI launches GPT-6 Cyber with "Critical" rating (2026-11-05) — https://www.reuters.com/technology/openai-launches-gpt-6-cyber-with-critical-cybersecurity-rating-2026-11-05 | press | rating change; yield figures |
| 5 | The Register: GPT-6.2 Cyber make-me-root chains (2026-12-21) — https://www.theregister.com/security/2026-12-21/gpt-62-cyber-is-really-good-at-make-me-root-exploit-chains/5318047 | press | six-vuln chain; token efficiency comparison |
| 6 | SecurityWeek: GPT-6.2 Cyber finds flaws without source code (2026-12-22) — https://www.securityweek.com/openais-new-gpt-6-2-cyber-finds-and-patches-flaws-without-source-code | press | binary/firmware analysis, emulator building |
| 7 | TechCrunch: OpenAI loosening restrictions for cyber pros (2026-12-21) — https://www.techcrunch.com/2026/12/21/openai-is-loosening-restrictions-on-its-models-for-cybersecurity-pros | press | Daybreak Red vetted-defender program |
| 8 | Irregular: Assessing GPT-6.2 Cyber against offensive benchmarks — https://irregular.com/research/assessing-gpt-6.2-cyber-against-offensive-security-benchmarks | analyst | FrontierCyber 40% vs 30%; Elite tier firsts |
| 9 | OrcaCyber harness technical report (2026-10) — https://github.com/Continuum-AI-Corp/OrcaCyber-Harness-CyberGym-Technical-Report/blob/main/README.md | vendor | 98.01% pass@1, outcome distribution, cost/task |
| 10 | OrcaCyber site — https://orcacyber.ai/ | vendor | harness + model lineup claims |
| 11 | FlashLabs PR: OrcaCyber Zero 1.5 (2026-10-12) — https://prtimes.jp/main/html/rd/p/000000109.000138449.html | vendor | CVE-Bench 95.8%, Cybench 100%, 1M context |
| 12 | FlashLabs PR: OrcaC2 1.0 (2026-11-10) — https://prtimes.com/main/html/rd/p/000000133.000138449.html | vendor | decision-model tier, 17-benchmark claim |
| 13 | Independent read-across: OrcaCyber Zero 1.5 claims vs boards (2026-10-10) — https://ai.satyajit.si/articles/orcacyber-zero-1-5 | analyst | harness-vs-model conflation; leaderboard rows |
| 14 | BB Arena: OrcaCyber Zero 1.5 High — https://blackboxarena.ai/models/orcacyber-zero-1-5-high | aggregator | per-vulnerability-class structure |
| 15 | CyberGym leaderboard/site — https://www.cybergym.io/cybergym | benchmark | instance scope; agent-system entries |
| 16 | Introducing MAI Cyber 2 Flash (Microsoft AI,2026-11-17) — https://microsoft.ai/news/introducing-mai-cyber-2-flash/ | vendor | CyberGym-E2E92.3% vs GPT-6 Astra91.5%;1M context;92/905-task exclusion |
| 17 | Changing the economics of agentic cybersecurity with MAI Cyber 2 Flash (Microsoft Security Blog,2026-12-31) — https://www.microsoft.com/en-us/security/blog/2026/12/31/changing-the-economics-of-agentic-cybersecurity-with-mai-cyber-2-flash/ | vendor | MDASH availability;85.14% vs90.70% at ~11% cost;50% promo to2027-05-31 |
| 18 | Codename MDASH overview (Microsoft Learn,2026-12-08) — https://learn.microsoft.com/en-us/security-exposure-management/ai-code-security-overview | vendor docs | agentic pipeline (prepare/scan/validate/dedup);100+ agents; Defender XDR preview |
| 19 | Introducing MAI Cyber 1 Flash inside MDASH (Microsoft AI,2026-08-13) — https://microsoft.ai/news/introducing-mai-cyber-1-flash-inside-mdash/ | vendor | routing pattern (90% cheap/10% frontier);50% cost saving; CyberGym96% any-crash |
| 20 | MAI-Cyber-1.1-Flash model card (Microsoft AI) — https://microsoft.ai/pdf/MAI-Cyber-1.1-Flash-ORA-Model-Card.pdf | model card |137B total/5B active MoE;256k; over-refusal training; Casaba red-team (90.2% harmful contained) |
| 21 | MAI Cyber 1.1 Flash: Sharper findings and fewer tokens (Microsoft AI,2026-10-27) — https://microsoft.ai/news/mai-cyber-1-1-flash/ | vendor |18% cheaper scans; ~50% of MDASH scans; ~9/10 profile retention |
