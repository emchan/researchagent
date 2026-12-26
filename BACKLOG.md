# BACKLOG — remaining user-requested work

Open user-requested tasks live here. When an entry closes, move its record into the
owning subproject's `README.md` under `## Steering — user directives (append-only)`
and delete it from this file. Standing-coverage requests (textbook CPU MIPS/RISC-V
chapter, open-source GPU Vortex chapter, cross-ISA comparison) are recorded in
`academy/README.md` and `isagent/README.md` Steering sections and indexed in the
root `README.md` backlog table; they are covered, not open, so they do not appear
here. Future iterations: work this file to empty before declaring any wave COMPLETE.

## Open

### B1 — table cells wrap more than 2 lines (repo-wide)

- Requested by user: table cells must stop wrapping; widen columns / make tables
  scroll with a frozen first column instead of wrapping text.
- Current state: `researchagent-check-html` reports this class as WARN only; the
  per-table column widening / min-width floor fix has not been applied.
- Acceptance: 0 WARN of this class on every published main, or an honest per-table
  disposition recorded in the wrap census (see `REPORTING.md` doubleagent pass).

### B2 — isagent `[not-checked]` cell audit

- Queued by user 2026-12-16 (directive lived only in `/tmp/opencode/`, ephemeral;
  persisted here so it survives): census found 161 literal `[not-checked]` cells
  (sources/02-master-table 60, 06 23, 11 16, 10 13, 03 10, 09 10).
- Acceptance: resolve cells against primary vendor documentation → `[verified]`;
  re-census before/after into `isagent/PROGRESS.md`; regenerate isagent HTML;
  gate 0 FAIL.

### B4 — process: container doubleagent never completes

- The container doubleagent cycle (context-guard/timeout) has never completed;
  host self-audit has substituted for it. Full doubleagent/census + screenshot
  pack outstanding. Decide: bound the container step or keep host self-audit and
  say so in `REPORTING.md`.

## Open — 2026-12-24 directive batch (session goal: finish all pending items that don't require human interaction)

User directive batch received 2026-12-24 (single message, ~29 items). Each is a
research/content wave; work them to empty, closing entries here and recording in the
owning subproject's Steering section. Grouped by likely home:

### D1 — "openai gpt cyber" research (disruptive / applications)
RESOLVED 2026-12-25: OpenAI **GPT-6.2 Cyber** (released 2026-12-21; Daybreak Red
program), a cyber-specialized variant of GPT-6.2 Astra. Vendor-reported: ExploitBench
Plus 82.7% Chrome-renderer RCE (vs Gemini Titanium 63.5%, Claude Mythos 5.2 36.5%),
ExploitGym 78.3% (75.4% with ASLR/canaries), ScanBench 69.5%; binary/firmware analysis
without source (built its own emulator mid-investigation); chained six vulns in a network
appliance to unauthenticated root. Predecessor GPT-6 Cyber (2026-11-05, "Critical"
rating): 81 high-severity Firefox vulns, 948 Linux-kernel exploit dev (588 previously
unknown), 304 critical Linux disclosures. Sources: openai.com/index/introducing-gpt-6-2-cyber,
deploymentsafety.openai.com/gpt-6-2-cyber system card, The Register/SecurityWeek/Reuters
2026-12-21/22. DONE 2026-12-25: content delivered as disruptive deep-dive ch28
(28-cyber-frontier-models-and-harnesses.md, 15 references); gate 0 FAIL.

### D2 — AI agents + quantum vs crypto (disruptive / academy appendix)
DONE 2026-12-25: delivered as disruptive deep-dive ch29 (29-quantum-crypto-and-fab-impact.md,
21 references): resource trajectory, migration clocks, HNDL, classical ECC attacks.

### D3 — "orcacyber" research (identify)
RESOLVED 2026-12-25: **OrcaCyber** (Continuum AI Corp / OrcaRouter gateway; FlashLabs
Japan exclusive distribution) — autonomous cyber-defense harness + cyber-specialized
frontier models (OrcaCyber Zero 1.0/1.5, Ultra 1.0, OrcaC2 1.0 decision model).
Vendor-reported claims: CyberGym Level 1 pass@1 98.01% (1,477/1,507, harness around
Zero 1.0; leaderboard 3rd behind Lyrie Agent 99.2% and Creation Cyber 98.47%), CVE-Bench
95.8% (23/24 evaluable), Cybench 100% (39/39 unrestricted), HumanEval+ 93.9%, 1M context;
all self-reported, not independently audited. Sources: orcacyber.ai, orcarouter.ai,
Continuum-AI-Corp/OrcaCyber-Harness-CyberGym-Technical-Report (GitHub), prtimes.jp
2026-10-12/2026-11-10, satyajit.si read-against-the-boards analysis 2026-10-10.
DONE 2026-12-25: content delivered in disruptive deep-dive ch28, including the
harness-vs-model score conflation analysis (the 98% row is the harness/ensemble).

### D4 — state-snapshot + nondeterminism-fuzz debugging for agents (hwaccel / disruptive)
Tools that snapshot program state and fuzz nondeterminism so AI agents trigger bugs /
learn race-condition exploration: CRIU/checkpoint-restore, rr/replay, AFL++/syzkaller,
agent-driven sched-fuzzing; what exists vs gaps.

### D5 — foundries chapter wave (aihw; interactive figures)
Logic vs DRAM foundries and their differences; manufacturing-process differences;
packaging (CoWoS, EMIB, Foveros); 3D and 2.5D stacking; TSVs; wafer yield; wafer-scale
design; chip-to-chip and chip-to-wafer bonding. List all major digital and analog
foundries (incl. Texas Instruments and others) with major customers, capacity,
distinguishing factors, supplier reliance. Multi-patterning, EUV, DUV, lithography
and the stages in lithography. Plenty of interactive figures.

### D6 — BIS restrictions on GPUs to China (disruptive) — DONE 2026-12-25
DONE 2026-12-25: delivered as disruptive deep-dive ch30 (30-bis-remote-access-rule-china.md,
17 references): §744.24/§742.6 mechanics, 12M TPP threshold, grace period, China share
collapse (IDC 34%/28%), TrendForce cut, black-market +30%, counter-measures.
Potential new BIS restrictions: what changed, impact on China and global markets.

### D7 — open AI-stack map (isagent / hwaccel)
Aside from AMD, who has a completely open AI stack: map CUDA, Huawei CANN, Intel
SYCL/oneAPI, Google TPU/XLA, Amazon Trainium, Meta MTIA, Microsoft Maia, Cerebras,
Groq, etc. — per level which software is open source and where binary blobs appear
(firmware, microcode, closed kernels/libraries).

### D8 — quantum computing's effect on traditional logic fabs (aihw / D2 companion)

### D9 — register count vs register-memory operands (isagent / evolution) — DONE 2026-12-25
DONE 2026-12-25: delivered as isagent ch18 (18-operand-placement.md, 9 references):
three placement classes, class costs, compiler-compensation order.
RISC/MIPS many-register vs x86 register-to-memory operands: performance, security,
formal verification, and other factors.

### D10 — pooled-memory instruction + coherence + NUMA questions (aihw)
What instructions pooled/disaggregated memory needs (or whether traditional CPU/GPU
instructions suffice); coherence scope sizing; the right NUMA model.

### D11 — model distillation discussion (llm)
How many runs must be distilled to create a competitive model; distillation and RL
techniques; whether distillation alone reaches an open-weight frontier model or
additional innovation is needed.

### D12 — power management wave (aihw / evolution)
Power management protocols; conservation techniques (voltage/frequency scaling,
power gating); performance-per-watt effects for power-constrained data centers and
laptops.

### D13 — framework evolution discussion (hwaccel / llm)
torch → TensorFlow → PyTorch and the forces behind each shift; landscape changes
(MoE, kernel generators, NVL72) that may shift frameworks again (vLLM, SGLang,
others); likely paths forward and their drivers.

### D14 — synthetic + RL data creation (llm)
How synthetic/RL data is created; which areas are rich; which still require human
labeling; which companies hold the richest data sources; what can be distilled.

### D15 — space datacenters + 5G edge + decentralized (applications / disruptive)
SpaceX-style space datacenter proposal: reliability/power challenges and advantages;
5G edge datacenters; decentralized solutions.

### D16 — applications compute-share pie charts (applications)
Estimate each application's share of total compute; pie chart for total, one for CPU
compute, one for GPU compute.

### D17 — training hardware differences (llm / aihw)
Hardware differences needed for pretraining vs fine-tuning vs RL vs MoE.

### D18 — semantic routers / model routing (evolution / hwaccel)
What semantic routers and model routing mean for GPU, networking, and CPU design.

### D19 — root index: cost-of-tokens + electricity figures (root index)
Update cost-of-tokens and electricity-used on the main page to current sourced values.

### D20 — aihw per-vendor interactive product-line timelines (aihw)
Interactive timeline per vendor: product lines + features, click-through detail,
announced features, likely evolution and drivers.

### D21 — new "training" chapter (new chapter/home decision)
Pretraining, fine-tuning, RL, synthetic data, world models, simulation, training at
scale, network topology for scale-up/out; issues per model (Llama, Gemma, Gemini,
DeepSeek, GLM, Nemotron, LongCat, HY4); time split pretrain/FT/RL; model size, token
cost, GPU count/type; CPU features (memory sizing, bandwidth, PCIe, rollouts).

### D22 — memory vendors wave (aihw)
SK hynix, Micron, Samsung, CXMT, YMTC (+ https://spectrum.ieee.org/chinese-memory-industry);
Optane 3D XPoint and its difference vs NVMe; major flash storage providers/fabs;
memory vs flash storage; MLC/multi-bit-per-cell in memory — viable?

### D23 — wide-bus routing to memory (aihw)
Routing challenges of wide data busses to memory; ways to improve off-chip bandwidth;
the limitation and why it matters.

### D26 — academy reorg (academy) — PARTIAL, kernel split pending
DONE 2026-12-25: compilers (07), network topologies (10), gVisor (11), quantum (16)
moved to new top-level `appendix/` subproject (generator sibling of academy's); academy
keeps brief overview stubs pointing at appendix anchors; root index + README register
appendix. PENDING: kernel-academy details split (98-kernel-academy.md, 952 lines —
basics stay in academy, details move to appendix).

### D27 — disruptive/evolution flow review (disruptive / evolution)
Review content of disruptive and evolution; move content for better flow.

## Closed (records in Steering sections)

- 2026-12-24 — B3 isagent sidebar double-nav: closed. Page-specific CSS in
  `isagent/helpers/make_isa_html.py` hides the header's unnamed-nav chapter chips in
  every layout (nav#tabs is the chapter navigation in both); the back-link stays
  visible (directive: never hide back-links). Verified headless: 1 visible link in the
  unnamed nav, 18 in nav#tabs, both layouts. Commit 1048e09.

- 2026-12-19 — inbound link to `SPIR-V-port-summary.html` from the tensorverify
  main: remote already carried one after the history rewrite; local duplicate
  sentence removed, link confirmed live at
  `<PUBLISHED_ROOT>/tensorverify/SPIR-V-port-summary.html`.
- 2026-12-16 — academy worked collectives examples (MoE dispatch/combine +
  all-to-all, TP, reduce-scatter): done, `academy/sources/08`.
- 2026-12-18 — disruptive deepening wave (18 topics): done, see
  `disruptive/PROGRESS.md`.
- 2026-12-19 — agentic Ch 7b/7c sovereign-infrastructure chapters: done in
  worktree, awaiting commit.