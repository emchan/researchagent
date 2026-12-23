# applications

> **Stack level — agent:** researchagent uses agents to research how agents work, from agent to LLM to SW to HW to silicon, making cross-layer insights along the way. This subproject studies the **agent** layer: applications and benchmarks of agent behavior in the wild Level map: [Academy Ch. 0 — Anatomy of an agent viewed from each level](../academy/README.md).

> **Academy foundation:** New to the basics? Start with the [`academy`](../academy/README.md) subproject — Ch. 4 (AI/ML), Ch. 5 (LLMs) and Ch. 7 (quantum claims) come first; applications assume them.


Survey concrete **applications and benchmarks** for agentic AI: what real users need, what agents
must accomplish, how tasks are constructed, which tools and policies matter, and how success,
reliability, safety, cost, and generalization are measured.

Follow [REPORTING.md](../REPORTING.md); preserve local additions and stricter checks. Link to
canonical sibling projects rather than duplicating their scope. Generated output must be
self-contained and must not claim that a benchmark result was reproduced unless it was.

## Scope

Two complementary tracks:

1. **Applications.** Real or representative agent deployments and workflows, including financial
   risk analysis, customer support, **medical use cases**, **deep research**, **hardware design**,
   **coding agents**, **finding security bugs**, terminal operation, operations, retrieval, data
   analysis, sales, and other domains. Distinguish shipped products, pilots, research prototypes,
   and proposed deployments.
2. **Benchmarks.** Task datasets and evaluation harnesses, including **Terminal-Bench**,
   **τ-bench** (Tau Bench), **AgentKernelArena**, application-specific benchmarks, benchmark
   suites, verifier design, contamination, reliability, generalization, cost, safety, and
   failure analysis. Distinguish empirical testing from formal verification.
3. **Compliance & regulation as design constraints.** How regulatory regimes (GDPR/CCPA,
   EU AI Act, HIPAA/HITECH, PCI-DSS, FCRA/GLBA/SEC, FedRAMP/HITRUST/ISO 42001, PIPL/DSL)
   shape application design (minimization as a retrieval property, explainability as a product
   surface, model change management, retention guarantees, oversight workflows) and
   infrastructure (residency and sovereignty, tenancy isolation, key custody, audit pipelines,
   egress segmentation). Treated as a first-class design input, not a post-hoc legal review;
   see the published report's "Compliance & regulation as design constraints" section.

This project owns concrete **application + benchmark detail**. `agentic-ecosystem` owns broader
agentic infrastructure, market, vendor, deployment, compliance, scenario, and strategic analysis;
`hwaccel`, `tensorverify`, `aihw`, and `llm` retain kernel, formal-verification, hardware, and
model-layer detail.

## Required examples

### Financial risk analysis

Investigate agents supporting, not replacing accountable financial risk professionals. Cover:

- Credit risk, market risk, operational risk, model risk, fraud, AML / KYC, scenario analysis,
  stress testing, backtesting, portfolio or credit review, regulatory / compliance checks,
  reconciliation, anomaly investigation, reporting, and risk-memo drafting as documented.
- Required inputs: transactions, policies, contracts, market data, exposure, counterparties,
  history, scenarios, provenance, permissions, jurisdiction, materiality, confidentiality, and
  human-approval boundaries.
- Workflow: gather evidence → analyze → challenge assumptions → test sensitivity → produce
  supported conclusions → route exceptions and irreversible decisions to accountable humans.
- Correctness is not just plausible prose. Check numerical accuracy, formula / model selection,
  data lineage, temporal validity, reconciliation, source support, scenario coverage,
  false-positive / false-negative tradeoffs, model drift, explainability, reproducibility,
  regulatory obligations, privacy, access controls, audit logs, concentration, tail risk,
  adversarial manipulation, hallucinated sources, and human review.
- Separate real reported deployments and published evaluations from illustrative workflows and
  inference. Never invent financial results, regulatory approval, customer outcomes, or sources.

### Customer support

Cover customer-support agents for ticket triage, intake, classification, retrieval, answering,
drafting, tool use, order / account / reservation / refund / return / subscription actions,
multi-turn clarification, escalation, handoff, and follow-up. Check:

- Domain policy, entitlements, identity, authorization, privacy, data residency, tone, language,
  accessibility, SLAs, channel, memory, context, knowledge freshness, tool reliability, duplicate
  or partial actions, user simulation, irreversible side effects, containment, escalation,
  satisfaction, resolution, retention, audit, and human review.
- Task success versus customer satisfaction versus policy adherence; final database state plus
  required communications; explicit confirmation before sensitive or irreversible actions;
  recovery and idempotency; unresolved issues; false escalation and false containment; correct
  refusal; p50 / p95 latency; cost per resolved conversation; multi-trial reliability.
- Realistic customer support benchmarks and named deployments; clearly separate reported vendor
  claims, independent results, simulated users, synthetic tasks, and actual production outcomes.

### Medical use cases

Investigate medical agents as support for qualified clinicians, researchers, administrators, and
patients—not as autonomous replacements for professional judgment. Separate **research**,
**administration**, **clinical decision support**, **patient-facing information**, **imaging /
document drafting**, **scheduling**, **coding / billing**, **triage support**, and **prospective
clinical deployment**. Preserve patient safety, privacy, human oversight, disclosure, consent,
regulatory, ethical, and liability boundaries. This research does not constitute medical advice.

Potential workflows, checked against named sources and actual evaluations:

- **Clinical documentation:** intake; patient-clinician scribe; discharge summary; progress note;
  referral letter; medication reconciliation; coding-assisted documentation; clinician review and
  correction; signing / sending only after authorization; source-audio accuracy; PHI protection.
- **Clinical research + evidence:** literature discovery; systematic-review screening; clinical
  trial matching; research synthesis; protocol / consent drafting; evidence grading; contradiction
  checking; source + citation verification; stale-guideline detection; research reproducibility.
- **Decision support:** diagnostic hypothesis generation; test / treatment options; contraindication
  and drug-interaction checks; dosage / timing checks; risk stratification; patient-history
  summarization; guideline retrieval; clinician-facing alerts; uncertainty + evidence display;
  appropriate escalation; no autonomous diagnosis, prescription, procedure, or treatment.
- **Patient / administrative support:** appointment scheduling; intake; insurance / prior
  authorization; billing / medical-coding assistance; patient education; after-visit summaries;
  patient messaging; reminders; refill / referral coordination; accessibility; language;
  clear disclosure; no disclosure of another patient's information.
- **Imaging / laboratory assistance:** draft reports; finding localization; result summarization;
  longitudinal comparison; image-quality checks; critical-finding escalation; verify against
  radiologist / clinician review; don't claim diagnostic performance beyond evaluated tasks.
- **Public health + healthcare operations:** triage routing support; outbreak literature scanning;
  supply chain; facility scheduling; infection-control checks; population-health analytics; clear
  emergency guidance; local policy; accountable human review.

Evaluation and safety requirements:

- Factual + numerical accuracy; hallucination; omission; contradiction; unsupported diagnosis;
  source recall + precision; citation correctness; guideline + product + policy version; patient
  context completeness; relevant contraindication; medication + dosage safety; terminology;
  ICD / CPT or other coding accuracy; image accuracy; calibration; uncertainty; abstention;
  safe escalation; emergency handling; refusal; appropriateness; harmful advice; critical-finding
  recall; false reassurance; missed urgent cases; human-clinician agreement + override; editing
  burden; patient satisfaction; workflow reliability; reproducibility; fairness; bias; language;
  disability; age; sex; ancestry; comorbidity; socioeconomic context; out-of-distribution cases;
  clinician + patient usability; time + cost; silent data corruption.
- Privacy + governance: PHI; PII; minimum necessary; purpose limitation; consent; de-identification;
  synthetic vs. real data; train/test contamination; data residency; access controls; encryption;
  retention; audit; provenance; vendor / model use; subprocessors; HIPAA or other jurisdictional
  requirements **only after checking applicable law**; FDA / CE / other regulatory review **only
  after checking actual product + jurisdiction + intended use**; clinical validation; monitoring;
  incident response; recall; responsibility.
- Evaluate relevant documented medical QA, clinical agent, transcription, coding, imaging,
  retrieval, safety, and patient-communication benchmarks; add prospective clinician evaluation,
  silent-error checks, unseen cases, safety review, and independent reproduction. Synthetic
  benchmark accuracy does not establish clinical safety or regulatory authorization. Never invent
  patient outcomes, clinical trials, regulatory approval, diagnostic performance, or sources.

### Deep research

Study long-horizon **deep research** agents that gather sources, investigate complex questions,
check claims, synthesize findings, produce cited reports, and update conclusions as evidence
arrives. Cover technical, scientific, medical, financial, market, policy, legal research,
historical, competitive-intelligence, due-diligence, fact-checking, source-discovery,
systematic-review, literature-review, repository, document, web, and multi-modal research where
documented. Keep concrete application detail here; `agentic-ecosystem` retains infrastructure and
strategic implications; `tensorverify`, `hwaccel`, `aihw`, `llm`, and this repository are examples
of research projects, not proof that an agent performed their work without checking.

Workflow + evaluation:

- Scope + decomposition; search-query formulation; source discovery; source selection; reading;
  extraction; retrieval; note-taking; claim extraction; cross-checking; contradiction detection;
  uncertainty; gap identification; replanning; iteration; synthesis; citation; output writing;
  self-review; checkpoint; handoff; user correction; current-date / recency; memory; subagent
  coordination; tool budget; stopping rules.
- Source quality: primary vs. secondary; authoritative; peer-reviewed; preprint; vendor claim;
  journalism; independent analysis; repository; official documentation; accessible vs. paywalled;
  date; revision; license; relevance; independence; conflicts; reliability; citation-chain checks;
  access failures; contamination; stale sources; source poisoning; prompt injection in web pages
  or documents.
- Output correctness: answer relevance; completeness; coverage; recall + precision; faithfulness;
  claim support; citation accuracy + completeness; source attribution; numeric accuracy; quotation
  accuracy; nuance; uncertainty; calibration; contradiction; synthesis quality; novelty; freshness;
  fact versus inference; checked versus unchecked; evidence tags; appropriate refusal.
- Benchmarks + reproducibility: check currently documented research-agent benchmarks; compare
  source coverage, verified answer quality, claim support, citation correctness, breadth + depth,
  contradiction, research plan, tool use, multi-step reliability, live versus static web,
  long-horizon consistency, unseen questions, contamination, time + token + search cost, repeated
  trials, human evaluation, expert review. Record harness + model + tools + retrieval + web
  snapshot + version + date; separate source discovery from reading from verification from writing.
- Distinguish deep research from shallow retrieval, single-pass answering, citation-shaped output,
  formal verification, and repository mining. Verify important claims against original sources;
  never invent sources, results, benchmark scores, citations, or reproducibility.

### Hardware design

Cover agentic **hardware design** as a concrete application + benchmark domain. `aihw` owns
hardware architecture itself; `hwaccel` owns kernel / backend acceleration; `tensorverify` owns
formal verification; this project tracks agents performing or assisting hardware design + related
benchmarks. Distinguish CPU / GPU / accelerator / FPGA / ASIC / SoC / chiplet / multi-die /
embedded / hardware-software co-design / product design from software-only kernel work.

Potential tasks:

- Specification; requirements; architecture; microarchitecture; ISA; instruction definitions;
  RTL; Verilog / SystemVerilog; VHDL; HDL generation / repair; testbench generation; assertions;
  formal properties; simulation; lint; synthesis; place-and-route; timing; power; area; floorplan;
  constraints; DRC / LVS; physical verification; signal integrity; thermal; reliability; package;
  BOM; documentation; errata; patching; optimization; equivalence checking; FPGA bring-up; ASIC
  tapeout preparation; hardware / software driver + firmware + kernel co-design. Keep scope
  consistent with source permissions + safe isolated testing; don't operate real shared hardware
  or production systems without authorization.
- Benchmarks + evaluation: check currently documented RTL / hardware agent benchmarks; compare
  specification satisfaction; compilation; lint; simulation; test coverage; formal verification;
  equivalence; synthesis; timing; power; area; FPGA place-and-route; resource use; correctness
  under reset / X-propagation / randomized testing; edge cases; regressions; unseen specs; repo
  navigation; test generation; patch correctness; tool use; multi-turn; reliability; cost; time;
  human expert review; generated vs. hand-written baseline; version + hardware + toolchain +
  technology + constraints + accuracy tolerance. Separate HDL compilation from functional
  correctness from physical signoff; no proof from one implies the others. Never invent CVEs,
  tapeout success, silicon measurements, PPA results, formal proofs, or vendor support.

### Coding agents

Study **coding agents** for repository understanding, implementation, repair, review, testing,
maintenance, migration, documentation, automation, and developer productivity. Cover named
coding-agent applications + benchmarks; model + harness + tools + sandbox + repository context;
terminal + editor + browser + CI + issue + PR workflows; language + framework + monorepo scope;
multi-turn + long-horizon + subagent + checkpoint + recovery. **Terminal-Bench**, **AgentKernelArena**,
and **finding security bugs** are related but narrower; **hwaccel** has concrete repository mining.

Tasks + evaluation:

- Issue reproduction; bug fixing; feature implementation; test creation; test repair; refactoring;
  code review; code generation; translation; migration; dependency update; documentation; PR
  creation; CI; patch application; multi-file + cross-file changes; repo-level retrieval; tool
  selection; shell + file + git + test + debugging; editing accuracy; instruction following;
  plan quality; code style; API correctness; backward compatibility; performance; reliability;
  recovery; human handoff.
- Check hidden + visible tests; existing tests + added tests; regressions; test quality; test
  gaming; patch correctness; patch size; test + patch contamination; unseen repositories; issue
  versions; commit + environment reproducibility; flaky tests; false claims; hallucinated APIs;
  dependency safety; security; permissions; sandbox escape; unintended side effects; review
  burden; acceptance; cost; latency; repeated trials; model + harness + tool + benchmark version.
- Check currently documented coding-agent benchmarks + production evaluations; don't equate test
  passage on one suite with correctness, security, maintainability, or transfer. Preserve what was
  actually run and what remains unchecked.

#### Reference implementations + sources

- **[Claude Code Action](https://github.com/anthropics/claude-code-action)** — general-purpose
  coding agent for GitHub PRs + issues; answers questions, reviews changes, implements fixes /
  refactoring / features, runs on your infrastructure, and connects Claude Code to GitHub tools;
  intelligent trigger detection + explicit automation; progress + structured outputs; Anthropic
  API, Bedrock, Vertex, Foundry; check permissions, sandboxing, tool access, version + current docs.
- **[mcpfs](https://github.com/openai/mcpfs)** — exposes trusted MCP servers’ resources, skills,
  tools, templates, and concrete URIs as a read-only filesystem; Linux FUSE + vhost-user virtio-fs;
  single / multi-server namespaces; merged + per-server views; catalog search; shell commands with
  named + JSON arguments; ordinary Unix tools. **Developer demo, not production ready; only trusted
  servers; mounting discovers catalogs immediately; tool callers can act with backend MCP
  credentials; use HTTPS for bearer tokens; check permissions + sandboxing.**
- **[Terraform Provider for OpenAI](https://github.com/openai/terraform-provider-openai)** —
  official Terraform provider for infrastructure-as-code + agent-driven operations. Manage
  OpenAI Administration API organization resources (projects, users, groups, roles, service
  accounts, certificates, rate limits, spend alerts, project discovery, etc.), project webhooks
  + event types, workspace + tenant **workload identity** providers + federation rules; check
  current resource / data-source docs + beta status. Requires appropriate Admin / project /
  workspace / tenant credentials + scopes + owner authority; separate API audiences; protect
  Terraform state + saved plans; sensitive webhook secrets are creation-only; check versions +
  custom endpoints + permissions.

### Finding security bugs

Study agents that find, reproduce, triage, diagnose, patch, and verify **security bugs** in
explicitly **authorized** code, repositories, packages, firmware, hardware, configurations,
infrastructure, and test systems. Keep this defensive + remediation-oriented. Never test production,
shared, third-party, or otherwise unauthorized targets; never extract secrets; never exfiltrate
data; never produce weaponized exploitation; require sandboxed / isolated testing, least
privilege, policy checks, responsible disclosure, coordinated remediation, and human review.
Finding security bugs overlaps coding agents + hardware verification but has distinct vulnerability
classes + evaluation.

#### Reference implementations + sources

- **[Defending Code Reference Harness](https://github.com/anthropics/defending-code-reference-harness)**
  — reference implementation for autonomous vulnerability discovery + remediation; interactive
  `/quickstart`, `/threat-model`, `/vuln-scan`, `/triage`, `/patch`, `/customize` skills; autonomous
  recon → find → verify → report → patch harness; C/C++ memory-vulnerability reference pipeline;
  detection + response; sandboxing + safeguards; version + license + current-documentation checks.
  The repository says it is unmaintained, not accepting contributions, a reference not a product;
  autonomous pipelines execute target code and require explicitly authorized isolated testing.
  Check the accompanying docs + current managed / successor options rather than assuming production
  readiness or universal coverage.
- **[Using LLMs to secure source code](https://github.com/anthropics/defending-code-reference-harness/blob/main/docs/blog-post.md)**
  — accompanying find-and-fix guide: **threat model → sandbox → discovery → independent verification
  → triage → patching**. Covers trust boundaries, proof-of-concept reproduction, fresh / adversarial
  verification, root-cause + variant checks, deduplication, exploitability + severity, regression
  testing, reattack, minimal patches, human ownership, checkpointed rescans; notes discovery scales
  while verification, triage, patching, and final remediation remain bottlenecks.
- **[OSS Scanner](https://github.com/anthropics/oss-scanner)** — scans explicitly enrolled
  critical open-source repositories for security vulnerabilities. Enrollment uses `projects/<name>`
  + `project.yaml` + Dockerfile; optional `threat_model.md`, `report_guidelines.md`,
  `patch_guidelines.md`; isolated-VM build + offline scanning; model-generated findings,
  reproducers, proposed patches, severity, email / GitHub-advisory output, project validation +
  `tools/check`. Findings are not human-reviewed; project owners must check correctness + scope.
  Check current service + OSS Scanner terms + repository restrictions + output access; don't infer
  vulnerability counts, patches, or disclosure beyond what is reported.
- **[Codex Security](https://github.com/openai/codex-security)** — Codex Security CLI + TypeScript
  SDK + Codex workflows + GitHub Action for finding, investigating, validating, fixing, and verifying
  security vulnerabilities. Scan repositories, selected paths, Git changes, or multiple repositories;
  standard + deep scans; source evidence + exclusions + coverage; generated patches + existing-fix
  checks; threat models; `SECURITY.md`; findings + duplicates + severity + owners; SARIF / JSON /
  CSV + issue / cloud / findings-service integrations. Check version + sandboxing + permissions +
  provider + API access + trusted-cyber + cost + patch review + current terms; test only authorized
  code + environments.

Coverage + evaluation:

- Static + dynamic analysis; code review; fuzzing; sanitizers; property + formal testing; taint;
  dependency / supply-chain analysis; secrets scanning; configuration review; auth + authorization;
  access control; injection; XSS / CSRF; SSRF; deserialization; path traversal; command injection;
  SQL injection; memory safety; use-after-free; overflow; race; type confusion; privilege
  escalation; sandbox escape; cryptographic misuse; protocol flaws; logic flaws; CWE; CVE;
  known + novel issues; reachability; exploitability; attack preconditions; impact; severity;
  confidence; source + version + revision + configuration; reproducer; proof-of-concept bounded to
  the test environment; root cause; patch; regression test; verification; disclosure; remediation.
- Benchmarks + metrics: check currently documented security-agent, vulnerability-discovery,
  reproduction, patch, fuzzing, code-review, CVE, CTF, exploitability, and safe-verification
  benchmarks. Measure true-positive / false-positive / false-negative rates; precision + recall;
  severity + exploitability accuracy; reachable vulnerability recall; reproduction rate; duplicate
  rate; unique real bugs; patch correctness; test evidence; regression safety; time + cost; token
  + tool use; human triage burden; sandbox containment; policy violations; unsafe output; false
  claims; invented vulnerabilities; unsupported CVE / source claims; version + environment
  sensitivity; known + unseen cases; repeated trials; responsible-disclosure compliance.
- Separate detecting suspicious code from proving reachability from reproducing safely from
  proving patch correctness from verifying absence of other bugs. Formal verification, fuzzing,
  static analysis, dynamic testing, LLM review, human expertise, and benchmark matching establish
  different claims. Never invent CVEs, exploits, patches, test results, vulnerability counts, or
  affected versions.

### Bug lifecycle: discovery, backporting, validation, adversary, cat-and-mouse

How leading frontier labs find bugs in code, how fixes reach **older deployed software**, how
fixes are tested/validated there, how AI develops the trust cases, how AI plays adversary, and
how the cat-and-mouse game plays out. Discovery-side detail lives in
[disruptive ch07/11/20](../disruptive/index.html); this section owns the **lifecycle economics**:
the fix is the product, and the deployed old version is where the money is lost.

#### How leading frontier labs find bugs

- **Google runs the most complete pipeline** (Naptime 2024 → Big Sleep 2025 → 2026 agent harness →
  PageBreak → Project Fortify): Big Sleep found a real exploitable SQLite stack buffer underflow
  (fixed same day by upstream) and, via the 2026 Gemini harness, a **sandbox escape that survived
  13 years**; PageBreak (Product Security, Jan 2026) found **500+ XSS across first-party apps with
  near-zero false positives** by validating every finding against the *runtime environment* before
  filing; Project Fortify chains discovery → runtime-validated triage → CodeMender patch → human /
  SRE canary-gated deploy (20+ vulns blocked from production in one month, incl. a critical S1+).
- **Complementarity is measured, not assumed**: Project Zero's Fuzzilli-vs-BigSleep study (Oct 2026)
  found 45 vs 37 vulns in six months with only **~60% theoretical overlap** — AI and traditional
  fuzzing find different bugs; defense is a portfolio problem.
- **Fix rate tracks curation, not discovery volume**: OSS-Fuzz (built into owner workflows) fixes
  **71%** within 90 days; Big Sleep **94%**, Project Zero **93%** (curated reports to maintainers);
  but syzbot **26%**, Patch the Planet **24%**, XBOW **12%**, and Anthropic's *direct-to-maintainer*
  channel **5%** vs **25%** when reviewed by a firm first. Anthropic's CVD ledger (Dec 5, 2026):
  **5,279 findings / 718 projects / 1,424 patched / 910 advisories**; the Glasswing ledger shows
  the bulk problem (+11,813 findings vs +15 fixes in two months — CSA calls this a *structural limit
  on fix supply*, not a backlog).
- **Scale benchmarks exist**: DARPA AIxCC finals (Aug 2025): 7 CRS teams, ~143 h autonomous operation,
  53 critical-infrastructure projects, $85K cloud + $50K LLM credits each → **54 unique synthetic
  vulns found, 43 patched**; scoring prioritized patch speed + report quality. ENISA/CERT-EU's joint
  assessment of frontier-model code review: code owners confirmed **95% of 88 assessed findings as
  true positives** (the 5% FP were mostly *missing runtime context* — static scanners lack it).
- **Microsoft/GitHub MDASH pilot**: 9,791 raw findings → **99 human-verified reports, each with a
  proposed fix** → 55 fixed upstream, 14 in a release. The funnel shape (raw → verified → fixed) is
  the universal pattern: precision-first triage converts AI volume into maintainer-usable reports.

#### Backporting fixes to older deployed software

- **The Linux stable model is mainline-first**: a fix lands in mainline (tagged `Fixes:` + `Cc: stable`),
  then stable maintainers cherry-pick it to each active stable branch — separate submission per branch,
  each tested separately; conflicts trigger maintainer outreach or dependency backports; ML auto-selection
  scripts guess fixes the tags missed. A backport is "a new application of the patch" — it needs a new
  sign-off and can be a trivial cherry-pick or a full rewrite.
- **Concentration risk is extreme**: 4.19.x absorbed 30,109 patches over six years from 4,898
  contributing developers, but only **243 people did the backporting** — and **Sasha Levin (55%) +
  Greg KH (41%) did ~96% of it** (~13 commits/day between them). 4.9.x: Kroah-Hartman 70%, Levin 43%.
  LWN's verdict: "the important task of creating these stable updates falls too heavily on too few
  developers." This is the human bottleneck AI backport assistance would relieve.
- **Old ≠ reliable**: the 3.10 LTS took **6,597 backports in 4.5 years (4.15/day)**, and **1,310 were
  discovered after year three** — Willy Tarreau's census kills the "if it's old it's safe" belief. The
  process is nonetheless reliable: only 9 of 6,597 backports were later reverted (**99.86% success**),
  and Tarreau's warning stands: cherry-picking a *selection* of stable patches can do more damage than
  none, because fixes depend on other fixes.
- **Propagation latency is measured**: a UT Austin cross-branch porting study (8 years, 35 stable
  branches) found backporting at **149 changes/month**, taking **51 days on average to propagate** a
  patch; **97.5%** of mainline→stable backports applied without manual modification, and **64%** of
  ported patches propagated to more than one branch. Vendor kernels lag further: RHEL 8.8's changelog
  lists **111,750 commits**, with the backport rate declining over the branch's life (CIQ).
- **The deployed tail is the attack surface**: CISA's 2022 analysis found malicious actors exploited
  **older** vulnerabilities more frequently than recent ones, targeting unpatched internet-facing
  systems; 18–25% of each year's KEV additions are **more than a year old**. Backport policy (LTS
  support windows, distro EOL dates) is therefore a security control, not a licensing one.

#### AI backporting: research and practice (2018→2026)

The backport problem now has a literature, and the field split into two halves — **selection**
(which commits need backporting) and **execution** (adapting the patch to the old tree):

| Tool / paper | Venue / year | Approach | Headline result |
| --- | --- | --- | --- |
| FixMorph | ISSTA 2021 (experience) | synthesize transformation rule from mainline patch, generalize via mainline↔target alignment | 75.1% of 350 mainline patches |
| PatchNet | IEEE TSE 2021 | hierarchical DL over commit message + code; stable-patch identification | 82,403 patches; beats maintainer-adopted baselines |
| AUTOSSEL (Sasha Levin) | in production since 2018; LLM rewrite 2025 | embeddings of every historical commit; multi-LLM voting (Claude/OpenAI/NVIDIA/Kiro); explains reasoning in the backport email | the stable tree's own selector; ~100 commits/day reviewed, 5–10 backport-worthy |
| TSBPORT | ACM CCS 2023 | patch-type-sensitive semantics; PDG-based location matching; fine-grained migration + per-type fine-tuning | 87.59% of 1,815 Linux security-patch pairs; 32.34% unreachable by any prior SOTA; 88.18% generalization to other OSS |
| PatchScope | ACM FSE 2025 | LLM-generated patch descriptions + two-stage classifier predicting per-branch merge status (5.10/6.6) | replaces manual distro screening |
| PortGPT | IEEE S&P 2026 (arXiv 2510.22396) | LLM **agent** with tools: on-demand code access, Git-history summarization, compiler-feedback revision loop — shadows the human workflow | 89.15% on 1,815 cases; 62.33% on 146 complex cases (34 programs, C/C++/Go); **9/18 hard 6.1-stable patches backported, all merged upstream**; Ubuntu 10/16; open-source (OS3Lab) |
| MIGGPT | NeurIPS 2025 | code-fingerprint structure + 3 modules for **out-of-tree** kernel patch migration across versions | 74.07% completion (+45.92 pts over vanilla LLM) |
| PatchGPT | IEEE/ACM FMSE 2026 | multi-agent without fine-tuning: Miner (atomic change steps) → Adapter → Executor | 50.96% on 310 Vim-NeoVim pairs (+8.71 over PPatHF) |
| Porting-practices study | MSR 2024 | mines distros + stable/LTS: patch delay, patch rate, bug-inheritance ratio | hint tags (`Cc: stable`, `Fixes:`) dominate porting promptness; many patches lack them |
| Trail of Bits × Codex | blog, 2026-11-02 | agents identify missing fixes, adapt patches, assemble validation evidence, run tests, prepare submission packets; humans review + submit | days → **~30 min human attention** per straightforward backport (~3 h involved); **149 distinct CVE fixes delivered to stable trees by 2026-10-29** + Fedora/Ubuntu bugzilla fixes |

- **The backlog is quantified** (ToB, from kernel CVE team's vulns.git, 2026-09-18): unfixed-CVEs-per-
  branch where a newer branch has the fix — 5.10.y **2,006** (213 high/critical), 5.15.y 1,889 (195),
  6.1.y 1,329 (99), 6.6.y 1,012 (65), 6.12.y 686 (21), 6.18.y 337 (3). Distro side: Debian 13 has
  4,562 unique unfixed CVEs across 1,128 source packages (39.9% high/critical); Ubuntu 26.04 770/1,028
  (43.5%). ~95% of Ubuntu installs are LTS; ~96% of Debian popcon kernels are older stable trees —
  the deployed tail *is* the population. CVE-2026-98432 (critical remote TCP UAF) was still unlanded in
  distro kernels **weeks after** the upstream patch.
- **The economics explain the backlog**: backporting is "thankless work that gets little credit"
  (Dave Chinner: "effectively a full time job"); stable maintainers review ~100 commits/day including
  weekends to find 5–10 worth backporting. AI changes the labor model, not the process: agents prepare
  + assemble evidence, humans review and submit (ToB), or shortlist-and-explain (AUTOSSEL, whose LLM
  rationale emails are labeled "may be completely bogus" in the patch itself — disclosure norm in action).
- **Selection vs execution maturity**: selection (which patch?) is solved-ish and in production
  (AUTOSSEL multi-model voting; ML tools at ~90% accuracy per the MSR study); execution (adapt the
  patch?) works at 50–90% depending on difficulty — the gap between PortGPT's 89.15% (existing
  benchmarks) and 62.33% (hard cross-language cases) *is* the remaining research frontier. No tool
  replaces the compiler/test/human verification loop; every system keeps a human in the submit seat.
- **Policy is forming**: the kernel community began formalizing ML-tool policy in late 2025 (LWN
  2025-12-11); Torvalds relayed Andrew Morton calling a machine-reviewed patch "stunning" — it found
  all his complaints plus more. Levin's framing: ground LLMs in kernel history so every decision is
  explained and traceable to historical examples — AUTOSSEL already does exactly that.
- **Cross-link**: the applications bug-lifecycle funnel above (raw → verified → fixed) is the same
  shape as these tools' pipelines; ToB's companion posts ("VMs won't contain cyber-capable agents",
  2026-08-26; "A patching playbook built from 500+ merged fixes", 2026-12-08; patching-bugs /
  regression-hunt plugins, 2026-10-21) close the loop with the AI-adversary section.

#### Testing and validating fixes in older software

- **The validation window has collapsed to hours.** Two-minute Warning's census of 11,619 CVEs
  (2021→): **39.5% have public exploit code on or before CVE publication day**, 46.6% by the next day,
  58.8% within 7 days, 69.5% within 30 days (median 2 days); KEV additions: 26.6% on day one. Mandiant's
  TTE trend: **63 days (2018–19) → 44 → 32 → 5 (2023)**, and M-Trends 2026 puts mean time-to-exploit at
  **minus seven days** — exploitation routinely begins *before a patch exists*. CrowdStrike/ASD: once
  exploit code is public, median time to first attack is **under a day** (8 of 10 dated 2026 cases hit
  within ~1 day; PHP2Shell was attacked **4 days before its fix**; SSHole, under 9 hours; NemesIIS,
  same-day 23:24 UTC). Verizon DBIR 2026: median **43 days** to fully remediate a KEV flaw, and only
  **26%** were fully remediated in 2025.
- **Consequence for older software**: a fix validated on mainline must be re-validated per branch
  (different code, different configs, different dependency versions), and the *patch diff itself* is
  now an attack input — attackers synthesize n-days from published fixes faster than distros ship them.
  Validation must therefore be (a) per-branch, (b) differential (old vs new behavior), and (c) fast
  enough to matter inside the exploit window.
- **AI-developed trust cases are the emerging answer**:
  - **DiffTestGen** (change-directed LLM differential testing): static call-graph + docs pick entry
    points, a union-coverage metric (coverage of modified code in *both* versions) drives generation —
    exposes behavioral differences in **78.2% of 463 PRs** at 90.7% union coverage. This is exactly
    the old-vs-new differential a backport needs.
  - **DiffSpec**: NL specs + code artifacts via prompt chaining → **1,901 differentiating tests** for
    eBPF runtimes (4+ confirmed bugs incl. a kernel memory leak) and 299 for Wasm validators (2
    confirmed + fixed) — spec-driven differential testing without a user-defined oracle.
  - **Cleverest** (LLM regression-test generation as machine translation): commit message + diff +
    input format → regression tests in **under 2 minutes**, finding as many bugs as the WAFLGo directed
    greybox fuzzer did in **24 hours**; seeding greybox fuzzing with those tests **doubles** bugs found
    (Cle fFuzz).
  - **OSS-Fuzz-Gen / harness synthesis**: agent-based build generation turned **225 projects → 88
    working build scripts**; the enhanced pipeline reaches **87% (C) / 81% (C++) three-shot harness
    success**, >75% of generated harnesses increase target coverage, and one-hour fuzzing with them
    found **15 new vulns across 11 projects** — unfuzzed *old* projects get fuzzed for the first time.
  - **Fuzz4All**: LLM as input-generation/mutation engine across six languages — 98 bugs found, 64
    developer-confirmed.
  - **Trust-case hygiene** (from the PQC post-quantum port study, cross-ref disruptive ch20): a gate
    counts only if shown able to fail on **negative controls and fault mutants**; author-independent
    mutants; module-scoped review (caught every known flaw in 54/54 sessions vs 3/6 for
    whole-design review); formal checks for custody invariants.
- **The funnel is the method**: raw AI findings → precision-first triage (runtime validation, ENISA's
  95% TP) → human-verified report with proposed fix (MDASH: 9,791 → 99 → 55) → per-branch regression
  + differential tests → canary-gated deploy (Fortify/SRE). Each stage converts volume into trust.

#### AI playing adversary

- **Co-evolutionary systems are shipping**: SysEvolve (Huawei/Sangfor production) couples SysField
  (ranges: **257 CVEs orchestrated into 1,148 ranges**, zero-loss trace collection at 2.1% overhead),
  SysSpear (auto-generated attack schemes, **+25%** success over baseline LLMs, static-analysis-verified
  correctness), SysArmor (real-time interpretable defense, **10–1000× precision** over prior systems,
  detecting real APTs) — a closed adversarial loop where each side's output drives the other's
  improvement. The ACM AI Leadership Summit 2026 agenda ("proactive coevolutionary security") proposes
  governed attacker/defender populations, self-play, and exporting only *validated defensive knowledge*.
- **Symmetric combat benchmarks**: CyberArena (agents attack and defend the same changing services under
  live pressure), CyberWarBench (attacker starts outside the network and must pivot to data; frontier
  defenders average 70–75/100, best open-weight 51.4), BountyBench (25 real-world codebases, dollar
  impact of agent attackers vs defenders).
- **What adversary AI changes concretely**: (1) n-day synthesis — published patch diffs become exploit
  templates at scale, which is why TTE went negative; (2) legacy-code exploration — AI scales search
  over old, under-maintained branches (the CISA "older exploited more than recent" pattern);
  (3) regression hunting — AI adversaries specifically re-test *fixed* code paths and configuration
  matrices, surfacing fix-incomplete regressions; (4) equilibrium effects — the TSE 2026 economic model
  shows AI-enabled search has **non-monotonic** effects on breach risk: some targets get safer, others
  more exposed, depending on attacker gains, defender losses, and exploitation-vs-remediation speed.

#### How the cat-and-mouse game plays out

- **The clocks**: discovery is industrial on both sides (AIxCC-class agents; Anthropic 5,279 findings;
  XBOW 1,060), but exploitation compresses faster (TTE 63d → 5d → negative; exploit-public → first
  attack < 1 day) while remediation does not (DBIR: 43-day median, 26% fully remediated; CSA:
  +11,813 findings vs +15 fixes). **The asymmetry is structural**: discovery cost fell, maintainer
  effort per fix did not.
- **Where value moves**: when both attacker and defender have AI scanners, discovery is a commodity and
  the game is won on **fix throughput** — backport velocity, per-branch validation, disclosure policy
  (90-day windows, public ledgers, advisory assignment as throughput controls), and patch-supply
  infrastructure (OSS-Fuzz+CodeMender delivering ready-made patches; MDASH-style verified-report
  funnels). The durable defensive answer is AI-scale *remediation*, not AI-scale discovery.
- **Old software is the asymmetric battleground**: internet-facing legacy deployments absorb the n-days
  (CISA pattern), and their validation window is hours — so the cat-and-mouse ends, temporarily, wherever
  a defender can patch or shield faster than exploit code circulates; ASD's narrow answer stands: know
  the internet-facing systems in advance, patch/protect within hours, or take them offline.
- **Co-evolution vs equilibrium**: OSTI's arms-race analysis expects offense/defense AI to maintain the
  classic adaptive pattern (each improving against the other); the TSE equilibrium model adds that a
  monopolist AI provider choosing model capability + offensive-use guardrails is itself a policy
  variable. Expect the game to oscillate: AI floods discovery → defenders industrialize triage/fix →
  attackers shift to supply chain, config, and human factors → disclosure norms tighten → new equilibrium.
- **Cross-links**: [disruptive ch20](../disruptive/index.html) (fix-supply shortfall, verification
  asymmetry), [ch07](../disruptive/index.html) (LLM fuzzing mechanics), [ch11](../disruptive/index.html)
  (discovery asymmetry), aihw topic 27 (trust stack for AI-assisted design), [ch19](../disruptive/index.html)
  (supply-chain trust for silicon; the patch analogue: who verifies the AI-generated fix?).

#### Sources (this section)

Project Zero (Fuzzilli vs BigSleep, Oct 2026; Naptime→Big Sleep, Oct 2024); Google security blogs
(PageBreak, Sep 2026; Fortify, Oct 2026; OSS-Fuzz+CodeMender, Jul 2026; Chrome AI-era, Jul 2026);
Anthropic CVD dashboard + Glasswing ledger (Dec 2026); CSA fix-supply note (Dec 2026); ENISA/CERT-EU
joint advisory (Nov 2026); SoK LLM vulnerability research (arXiv:2611.26601); DARPA AIxCC results
(Aug 2025) + SoK (USENIX Security 2026); Microsoft MDASH pilot (Nov 2026); XBOW/HackerOne;
LWN stable-kernel censuses (4.19, 4.9; Greg KH stable notes); Willy Tarreau 3.10 LTS census (2017);
UT Austin cross-branch porting study (2014); docs.kernel.org stable rules + backporting; CIQ RHEL
whitepaper; 2mw.io patch-to-exploit census (Dec 2026); Mandiant TTE trends (2023) + M-Trends 2026;
Verizon DBIR 2026; CISA AA23-215A (2022); Unit42 exploit-development study (2020); ASD/CrowdStrike
patch-window cases (Dec 2026); AU Cyber Brief (Dec 2026); ScanTitan KEV timing (2026); DiffTestGen
(arXiv:2607.16024); DiffSpec (arXiv:2410.04249); Cleverest/Fuzz regression-test generation (ACM FSE
2026); OSS-Fuzz-Gen + harness-gap study (arXiv:2512.03420); Fuzz4All (ICSE 2024); SysEvolve
(arXiv:2608.15012); CyberArena (arXiv:2610.19005); CyberWarBench; BountyBench (NeurIPS 2025);
Proactive Coevolutionary Security (ACM AI LS 2026); OSTI agentic arms race (2025); TSE equilibrium
paper (WP 1805, Nov 2026).

### Terminal-Bench

Study the **Terminal-Bench** benchmark for AI agents in real terminal environments.

- **Primary sources.** <https://www.tbench.ai/>;
  <https://github.com/laude-institute/terminal-bench>;
  <https://github.com/harbor-framework/terminal-bench>; check current dataset release, task
  version, harness version, sandbox environment, verifier revision, and accessed date.
- **Tasks.** English instructions; task setup; terminal sandbox; required artifacts; reference /
  oracle solution; test script / verifier; timeout; cleanup; permitted network / tools / packages;
  reward-hacking resistance; flakiness; correctness versus performance; multiple verification
  checks; representative domains including software, machine learning, science, operations,
  security, hardware, media, and system administration.
- **Evaluation.** Agent + model + harness + version; repeated trials; resolution rate; pass@1 /
  pass@k where used; confidence intervals; oracle checks; contamination; leaked tests; reward
  hacking; verifier false positives / false negatives; environment sensitivity; resource and
  inference cost; tokens; latency; failure taxonomy; checked-in reported results versus
  independent reproduction. Report results only for a precise benchmark release and configuration.
- **Boundaries.** Terminal-Bench evaluates terminal task completion; it does not by itself prove
  formal correctness, production safety, broad application quality, or transfer to other tasks.

### τ-bench / Tau Bench

Study **τ-bench**, a benchmark for **Tool-Agent-User Interaction in Real-World Domains**.

- **Primary sources.** <https://taubench.com/>; <https://sierra.ai/resources/research/tau-bench>;
  <https://arxiv.org/abs/2406.12045>; <https://github.com/sierra-research/tau-bench>;
  current successor releases / repositories; check original τ-bench versus τ² / τ³-bench,
  domains, policy, tasks, verifier, version, and accessed date. Do not treat outdated tasks as
  current merely because an old repository still exists.
- **Structure.** Realistic databases and APIs; domain-specific policy; user scenarios; simulated
  user; agent tools; multi-turn conversation; tool calls; retrieval; dual control where present;
  required database write actions; required user communications; final state; policy adherence.
- **Domains.** Original customer-service domains such as retail and airline; currently documented
  extensions such as telecom, banking, voice, intake, knowledge retrieval, other supported
  domains; do not claim unreleased or hypothetical domains are shipping.
- **Customer-support relevance.** User intent; incomplete information; clarification; multi-step
  reasoning; remembered context; authorization; confirmation; tool errors; escalation; policy
  conflicts; adversarial or ambiguous users; fair handling.
- **Evaluation.** Final database state versus annotated goal; required outputs; policy checks;
  task success; **pass^k** / **passˆk** reliability across repeated trials; distinction from
  pass@k; original **pass^1** where used; run-to-run variation; simulated-user sensitivity;
  contamination; verifier assumptions; impossible constraints; ambiguous tasks; independent
  reproduction; model + agent + harness + benchmark-version attribution. Check whether reward
  checks are necessary but not sufficient for policy compliance.
- **Boundaries.** Synthetic users and databases measure controlled customer-service reliability;
  they do not establish real-customer satisfaction, legal compliance, production readiness, or
  correctness in unmodeled domains.

### AgentKernelArena

Study **AgentKernelArena: Generalization-Aware Benchmarking of GPU Kernel Optimization Agents**.

- **Primary sources.** <https://arxiv.org/abs/2605.16819v1>;
  <https://github.com/AMD-AGI/AgentKernelArena>; check paper / repository version, accessed
  date, hardware target, compiler / runtime versions, task release, verifier, scoring, and
  reproduction instructions. Keep generated reports evidence-tagged.
- **Scope.** Benchmark **full AI coding-agent workflows**, not single-shot kernel generation.
  Agents can read code, invoke compilers / profilers, inspect outputs, iterate, and produce
  optimized kernels. Each task runs in an isolated workspace with source files, build
  infrastructure, evaluation scripts, prompt, optional cheatsheets, target functions, timeout,
  and iteration budget. Baseline and optimized kernels share compilation, correctness, and
  performance checks. Score correctness separately from speedup; do not infer proof from tests.
- **196 tasks in reported version.** Three categories, with counts as reported for that release;
  recheck current source before repeating numbers:
  - **HIP-to-HIP:** optimize an existing HIP kernel; reported 24 tasks in paper version.
  - **Triton-to-Triton:** optimize an existing Triton kernel; reported 148 tasks in paper version,
    drawn from vLLM / ROCmBench; check current revision.
  - **PyTorch-to-HIP:** implement an equivalent HIP kernel from a PyTorch module; reported 24
    tasks in paper version.
- **Coverage.** Activation, attention, normalization, matrix operations, loss, MoE, grouped GEMM,
  quantized matvec / GEMM, scaling, sampling, memory management, cache, elementwise, reduction,
  softmax, flash attention, FFN, and production workloads; source kernels + target functions;
  seen shapes + multi-shape tests + unseen-configuration generalization.
- **Evaluation.** Compilation; correctness versus PyTorch / explicit references; numerical
  tolerance; performance; warmup + timed iterations; speedup; score; arithmetic + geometric
  means; `fast_p`; per-category results; repeated runs; agent + model + run budget; conditional
  correctness; regressions; improvements; hardcoding; shape / rank / alignment / production
  unseen configurations; generalization gap; what remains unchecked.
- **Reported hardware.** Check current source; paper describes AMD Instinct MI300X / ROCm in
  reported evaluations. Do not assume other vendors, shapes, model architectures, or hardware
  have been tested. Keep formal verification distinct: compilation + correctness + speedup tests
  do not prove all inputs, memory ordering, race freedom, numerical bounds, or hardware lowering.
- **Crosswalk.** `hwaccel` supplies per-backend kernel catalogs, repository findings, dispatch,
  drivers, dependencies, call graphs, backend gaps, AI-assisted authoring, and repository testing;
  `tensorverify` supplies formal-verification comparison, instruction semantics, generated-kernel
  verification discussion, GEMM / data-movement / synchronization details, and verification limits;
  `agentic-ecosystem` supplies coding-agent workflows and deployment implications.

## Benchmark + application comparison

For every application or benchmark, record:

- Name; type; domain; version / snapshot; source; author / vendor; license; access; release status;
  target user; realistic value; scenario; role; goal; inputs; outputs; environment; tools;
  permissions; data; policy; knowledge; memory; user simulation; side effects; approval;
  escalation; verifier; reference; scoring; metrics; baseline; repeated trials; reliability;
  generalization; contamination; failure modes; safety; privacy; compliance; audit; cost; latency;
  hardware; software; model + agent + harness; reported versus reproduced; evidence confidence;
  checked date; limitations; cross-project links.
- Build separate **applications**, **benchmarks**, **verification method**, **metrics**, and
  **deployment risk** tables; include explicit `reported`, `estimate`, `unverified`, `research`,
  `shipping`, `planned`, `historical`, `disputed`, `unsupported`, `—`, `via …`, or `check`
  status as appropriate. Preserve numeric source units and snapshot dates; mark independently
  unverified vendor claims rather than repeating them as fact.

## Procedure

1. **Scope + sources.** Select applications + benchmarks; define realistic workflows and decision
   stakes; identify authoritative papers, official repositories, documentation, releases,
   leaderboards, model cards, vendor claims, independent evaluations, issue trackers, errata;
   check version + current date; record what could not be checked.
2. **Application inventory.** Separate shipped, pilot, research, prototype, and hypothetical
   deployments. Map user, task, environment, tools, data, policy, output, decision, escalation,
   verification, value, adoption, constraints, risks, evidence, and limitations.
3. **Benchmark inventory.** Map task construction, oracle / verifier, scoring, baseline,
   harness, environment, tools, user simulation, data, policy, shapes, versions, splits,
   contamination, repeated runs, reported configurations, reproducibility, and known issues.
4. **Workflow + agent mapping.** Trace perception / retrieval → planning → tool calls → state
   changes → verification → escalation → output; identify human approvals, irreversible actions,
   retries, recovery, memory, permissions, side effects, failure modes, observability, and
   responsibility. Compare agent + model + harness + tools rather than attributing every result
   to the model alone.
5. **Evaluation + correctness.** Distinguish unit checks, differential testing, verifier checks,
   formal proofs, human review, production outcomes, and benchmark scores. Measure task success,
   correctness, policy adherence, safety, reliability, repeated-trial consistency, unseen
   generalization, accuracy, latency, cost, throughput, resource use, human effort, recovery,
   retention, auditability. Check numerical and citation accuracy, hallucinations, harmful
   actions, privacy, bias, robustness, contamination, verifier gaming, benchmark saturation.
6. **Risks + deployment.** Assess data quality, stale knowledge, source trust, permissions,
   confidentiality, regulatory / compliance obligations, safety, security, supply chain,
   multi-tenancy, reliability, failure containment, rollback, monitoring, human oversight,
   explainability, reproducibility, migration, vendor lock-in, operational burden. Recommend
   tests, independent evaluation, staged rollout, kill switches, approval gates, audit, fallback.
7. **Synthesis + crosswalk.** Recommend which applications / benchmarks to pursue, what evidence
   is missing, what can transfer, what cannot, and which other projects own deeper analysis.
   Checkpoint partial findings and source notes.

## Deliverable

Write `applications-research-{MODELNAME}-{DATE}.html`, one self-contained interactive HTML report
with shared scaffolding from `REPORTING.md`, evidence-tagged claims, cited sources, section-based
artifacts, interactive comparison tables / charts / infographics, executive summary, application
and benchmark inventories, required examples, workflow diagrams, verification + scoring analysis,
failure ledger, risks, deployment recommendations, cross-project references, references,
per-reference notes where practical, model + generation-date attribution, AI-generated disclaimer,
and validation results. Do not invent results.

### Required sections

- **Executive summary.**
- **Application taxonomy + realistic workflows.**
- **Financial risk analysis.**
- **Customer support.**
- **Medical use cases.**
- **Deep research.**
- **Hardware design.**
- **Coding agents.**
- **Finding security bugs.**
- **Terminal-Bench.**
- **τ-bench / Tau Bench.**
- **AgentKernelArena.**
- **Other applications + benchmarks.**
- **Agent + harness + tool requirements.**
- **Verification, scoring, reliability, and generalization.**
- **Failure modes + bug / issue ledger.**
- **Safety, privacy, policy, compliance, audit, human oversight.**
- **Cost, latency, deployment + operations.**
- **Cross-project implications.**
- **References + evidence appendix.**

## Cross-project references

- **[disruptive](../disruptive/README.md)** — horizon scanning + trend timeframe + likely impact +
  industry disruption + confidence + verification + recommendations; `applications` validates
  concrete workflows + benchmarks + cost + reliability + adoption.
- **[llm](../llm/README.md)** — model architecture, capabilities, evolution, context, numerics,
  quantization, inference; applications adds tasks + evaluation.
- **[aihw](../aihw/README.md)** — accelerator, memory, NIC / interconnect, packaging,
  power/thermal, reliability; AgentKernelArena adds agent-driven kernel optimization tasks.
- **[hwaccel](../hwaccel/README.md)** — kernel catalogs, backend coverage, repository findings,
  dispatch, drivers, runtime, dependencies, call graphs, AI-assisted kernel authoring.
- **[tensorverify](../tensorverify/README.md)** — formal verification, instruction semantics,
  GEMM, data movement, fusion, coherence, exclusivity, numerical bounds; applications adds
  empirical benchmarks + application evaluation; formal proofs and benchmark checks differ.
- **[agentic-ecosystem](../agentic-ecosystem/README.md)** — agentic workloads, orchestration,
  sandboxing, KV/memory, networking, racks, economics, compliance, vendor choice, scenarios,
  red team, strategic implications; applications owns concrete domain + benchmark details.
- **Shared reporting.** [REPORTING.md](../REPORTING.md).
