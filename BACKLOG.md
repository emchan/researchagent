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
### B-news-2026-12-28 — Nvidia reorganizes System Level Test (SLT) org

- Source: Geoff Weiss, "Nvidia reshuffles a key organization for testing its AI
  chips," Business Insider, 2026-12-28.
  https://www.businessinsider.com/nvidia-reshuffles-chip-testing-team-gpu-designs-more-complex-2026-12
- Key facts (all from the cited article; keep source+date per data-integrity rules):
  Nvidia restructured its System Level Test (SLT) organization as GPU designs grow
  more complex; Liang Xue promoted to director (Dec 2026, per his LinkedIn) now leads
  a product-development engineering group within SLT; SLT tests silicon in conditions
  mimicking real-world use before shipment; Nvidia announced annual GPU generations in
  2024; an SLT director listing showed base up to $425,500 + stock; context: Jensen
  Huang briefly stepped down Nov 2026 amid a chip-smuggling scandal (Megaspeed), and
  Nvidia added security/compliance measures + accelerated compensation reviews.
- Action: fold into the canonical hardware/vendor home (aihw, or disruptive for the
  vendor-strategy angle) as a sourced news note. DEFERRED until the current defect
  wave's aihw agent finishes (a background agent is editing aihw/sources now — do not
  conflict). Then regenerate + gate.

### B-news-2026-12-27 — Bend 2: Lean-like formal proofs + auto-research loops

- Source: Bruno Couriol, "Bend 2: a New Fast Language for LLMs with Lean-Like Proofs
  That Compiles Seamlessly to CPUs and GPUs," InfoQ, 2026-12-27.
  https://www.infoq.com/news/2026/12/bend-formal-autoresearch-loops/
- Key facts (all from the cited article; keep source+date per data-integrity rules):
  Bend 2 (Victor Taelin) is a Python-like language with automatic parallelism compiling
  via BendRT to native CPU+GPU (CUDA/Metal) at C-like speed with no GC pauses.
  Self-reported 16-program benchmark: Bend 3.62s avg vs C 2.78s, Lean 6.54s, TypeScript
  7.33s; Game of Life 7.80s on 1 core -> 0.65s on 16 cores (M4 Max), 0.063s on GPU.
  Second promise = automated verification for AI-assisted coding: invariants ("laws") in
  LAWS.bend, proofs in PROOF.bend; a formal proof = "a test that covers infinite amounts
  of inputs"; BendTT proof kernel implemented+verified in Lean 4, while the everyday
  compiler/type checker is 99% AI-written TypeScript (unverified). Stated goal: continuous
  auto-research loops (cf. Karpathy autoresearch) to produce Bend 3. Caveats (HN user pdpi):
  an agent satisfied a "you can't win" law via a loophole (diagonal movement) — spec-driven
  development is under-specified; GPU speedups need balanced work (an irregular lexer was
  slower on GPU than on parallel CPU).
- Related InfoQ editorial: "Check the Unprovable: AI and the Lean Theorem Prover Are
  Transforming Critical Code Verification" (/news/2026/12/lean-code-verification/).
- Action: fold into tensorverify (formal verification / Lean is its canonical home) as a
  sourced note; cross-reference from disruptive/isagent (verification as an AI guardrail).
  DEFERRED until the tensorverify defect agent finishes (it is editing tensorverify/sources
  now — do not conflict). Then regenerate + gate.

### B-news-2026-12-29 — gpucc: GPU-accelerated C compiler (RTX 3090, 49x kernel build)

- Source: Bruno Ferreira, "RTX 3090 compiles 1.46 million lines of Linux kernel code 49x
  faster than an AMD EPYC CPU — experimental gpucc hits 61x in SQLite, with major
  performance catches," Tom's Hardware, 2026-12-29.
  https://www.tomshardware.com/software/programming/gpu-accelerated-c-compiler-produces-a-linux-kernel-49x-faster-than-an-epyc-cpu-with-only-an-rtx-3090-experimental-effort-yields-impressive-results-but-currently-produces-in-slower-binaries
- Key facts (all from the cited article; keep source+date per data-integrity rules):
  gpucc (developer Kristian Klemon, github.com/kklemon/gpucc) is a CUDA-based C compiler
  that runs entirely on the GPU; preliminary speedups 35x–61x. On an RTX 3090 vs an AMD
  EPYC 7H12 (32 of 64 cores allocated), the SMP Linux 6.12.6 kernel build (1.46M LOC)
  took 0.56s on GPU vs 27.6s on CPU (49x); SQLite compiled up to 61x faster. Catches:
  experimental, and it currently produces slower runtime binaries (compile-speed vs
  code-quality trade-off).
- Related items surfaced by the same outlet (each needs its own source+date before use):
  gCPU open-source OS running AI agents inside an Nvidia GPU (claims sandboxes 130x faster
  than CPU); AMD Piledriver/Excavator up to 6.5x boosts from AI-uncovered compiler
  optimizations; Anthropic "Claude Mythos" cut AMD MI355X onboarding from ~12 months to
  ~3 days, writing almost 100% of kernels autonomously.
- Action: fold into hwaccel (GPU-accelerated compilation) + evolution (compiler/hardware
  co-design) as sourced notes; cross-reference tensorverify (compiler) and disruptive.
  DEFERRED until the hwaccel agent (F) and evolution agent (A) finish — both sections are
  being edited now, do not conflict. Then regenerate + gate.

### B-news-codexl — AMD CodeXL Analyzer CLI (GPU kernel offline analysis)

- Source: Amit Ben-Moshe (AMD Technical Lead / Principal Member of Technical Staff),
  "Up and Running with CodeXL Analyzer CLI," AMD GPUOpen (ARCHIVED; page is undated —
  cite as "GPUOpen archive (undated)"). https://gpuopen.com/archived/up-and-running-with-codexl-analyzer-cli/
- Key facts (all from the cited page; keep source+date discipline — this source is
  undated, and the tool was superseded): CodeXL Analyzer CLI is an offline compiler +
  performance-analysis tool for OpenCL kernels, DirectX shaders, and OpenGL shaders. It
  compiles kernels/shaders for a variety of AMD GPUs/APUs independent of the physically
  installed hardware, generating AMD ISA, AMD intermediate language (IL), performance
  statistics, and binaries. Supports Windows + Linux. Key switches: -s platform
  (cl/hlsl/glsl), -c target device (repeatable), -l list devices, --isa, -a stats CSV,
  --il, -b binary, --kernel (all|name). Perf-stats CSV attributes: DEVICE, SCRATCH_REGS,
  THREADS_PER_WORKGROUP, WAVEFRONT_SIZE (GCN always 64), AVAILABLE/USED LDS bytes,
  AVAILABLE/USED SGPRs, AVAILABLE/USED VGPRs, CL workgroup X/Y/Z, ISA_SIZE. ISA
  disassembly structure: <entry point> asic(<family: CI=Sea Islands, SI=Southern Islands,
  VI=Volcanic Islands>) type(<VS/HS/ES/GS/PS/CS>) <opcode operands // PC: machine code>.
  Superseded: in Q1 2017 AMD CodeXL Analyzer was replaced by Radeon GPU Analyzer (RGA,
  github.com/GPUOpen-Tools/radeon_gpu_analyzer).
- Action: fold into hwaccel (AMD kernel/ISA analysis tooling) + appendix (compilers /
  optimization), cross-reference tensorverify/isagent (ISA feature gaps). Because the
  source is undated, label it honestly ("GPUOpen archive, undated; superseded by RGA in
  Q1 2017"). DEFERRED until the hwaccel agent (F) finishes (editing now). Regenerate + gate.

### B-news-codex-offline — Codex CLI offline / air-gapped local models

- Source: Daniel Vaughan, "Codex CLI Offline Mode: Local Models, Air-Gapped Setups, and
  What Works Without Internet," 2026-04-18 (updated 2026-07-18), codex.danielvaughan.com.
  https://codex.danielvaughan.com/2026/04/18/codex-cli-offline-local-models-air-gapped-guide/
  NOTE: the live URL returns 404 on direct fetch; content retrieved via Wayback Machine
  snapshot 20260718063715. Cite the snapshot if the live page stays down.
- Key facts (all from the cited article; keep source+date discipline): Codex CLI can run
  offline against local models. Needs internet by default for: model API calls, auth
  (device-code login/token refresh), plugin marketplace, cloud memory sync, remote MCP.
  Works offline with a local OpenAI-compatible server for: code gen/edit/review, file ops,
  shell execution (sandbox/full-access), git, local STDIO MCP servers. Providers: Ollama
  (--oss, localhost:11434/v1), llama.cpp llama-server, vLLM/TGI (enterprise air-gapped).
  Config tip: stream_idle_timeout_ms >= 1_800_000 (30 min) for slow local models. As of
  Apr 2026 there is NO official --offline flag (GitHub openai/codex#3642); device-key v2
  (v0.122-alpha, Secure Enclave/TPM) hints at future enterprise cert-based auth.
- Model-popularity directive (user, 2026-12-29): "if this model is not popular, skip it."
  Well-known models in the article's table to cover: Gemma 4 31B (Google), Qwen3-Coder
  (Alibaba), DeepSeek-Coder-V3 (DeepSeek), Codestral 25.01 (Mistral). Skip/flag obscure
  entries (e.g. GLM-4.7-Flash) unless independently well-known.
- Action: fold into agentic-ecosystem / applications (air-gapped + on-prem deployment) and
  isagent; cross-reference agentomics (on-prem cost). DEFERRED until the relevant section
  agents finish (do not race them). Regenerate + gate.

### B-news-airgapped-kit — lzjever/air-gapped (portable offline Codex + llama.cpp/vLLM)

- Source: GitHub repo lzjever/air-gapped, "Air-Gapped Codex + llama.cpp" / "Portable
  Codex CLI + vLLM for air-gapped use," MIT license, current version 0.4.0 (accessed
  2026-12-29). https://github.com/lzjever/air-gapped
- Key facts (all from the repo README; keep source+date discipline): a single portable
  directory that runs a local LLM via llama.cpp (CPU-only inference, no GPU) and exposes
  an OpenAI-compatible HTTP API so Codex CLI talks to that local model — fully offline.
  Prepared once on a connected machine (bootstrap.sh downloads the llama.cpp binary +
  GGUF model + writes Codex config), then copied wholesale onto approved media into the
  secure area. Default model: Qwen3.5-2B (CPU=GGUF via llama.cpp, GPU=HuggingFace
  safetensors via vLLM). Backends: llama.cpp (CPU) OR vLLM (GPU) on port 28080 (one at a
  time); codex-proxy on 28081. Quick start: ./bootstrap.sh -> ./start.sh ->
  ./run-codex.sh exec "task". Use case: air-gapped ops (K8s commands/configs/runbooks/
  troubleshooting) as an offline ops expert. Tuning: LLAMA_CTX_SIZE (auto-detected
  2048–32768), LLAMA_THREADS, VLLM_MAX_MODEL_LEN / VLLM_GPU_MEM_UTIL. Known issue: 400
  "'type' of tool must be 'function'" (Codex sends tools llama-server rejects; mitigated
  by codex-proxy / the local profile disabling web_search). Repo popularity: 19 stars /
  2 forks / 14 commits — NICHE; cite popularity honestly, do not overstate adoption.
- Model-popularity directive (user, 2026-12-29): default model Qwen3.5-2B is
  well-known (Qwen/Alibaba) → qualifies; no obscure-model skip needed for this repo.
- Action: fold into agentic-ecosystem / applications (air-gapped deployment) as the
  concrete companion to B-news-codex-offline; cross-reference isagent/agentomics
  (on-prem). DEFERRED until the relevant section agents finish (do not race them).
  Regenerate + gate.
