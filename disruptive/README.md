# disruptive

> **Stack level — cross-layer (horizon scanning):** researchagent uses agents to research how agents work, from agent to LLM to SW to HW to silicon, making cross-layer insights along the way. This subproject studies the **cross-layer (horizon scanning)** layer: horizon scanning across every level of the stack, grouped by timeframe Level map: [Academy Ch. 0 — Anatomy of an agent viewed from each level](../academy/README.md).

> **Academy foundation:** New to the basics? Start with the [`academy`](../academy/README.md) subproject — Ch. 4–7 (AI/ML, LLMs, kernels/systems, quantum) are the skim-first basics behind every horizon claim.


Survey **upcoming trends and potentially disruptive findings** in AI, hardware, software,
research, applications, infrastructure, and business models. Watch influential frontier labs,
companies, repositories, research papers, conference proceedings, hardware presentations, and
product / research releases. Distinguish what is already shipped from what is merely announced,
researched, funded, planned, or speculative.

Follow [REPORTING.md](../REPORTING.md); preserve local additions + stricter checks. Keep generated
reports self-contained; use sibling projects for canonical details rather than copying them.

## Goal

Identify what to pay attention to, when it may matter, how large the consequences could be,
whether findings are **verified** or **guesses**, what evidence supports them, what would
change the assessment, and what researchers / engineers / investors / product teams / policy
makers should do.

For every finding, answer:

1. **What changed or might change?**
2. **Why does it matter?**
3. **What is the timeframe?**
4. **What is the likely impact?**
5. **How disruptive could it be to industry?**
6. **Is it verified, or is it a guess? What is confidence?**
7. **Which labs, companies, repositories, papers, products, hardware, benchmarks, or projects
   are involved?**
8. **What evidence supports it, and what evidence is missing?**
9. **What would confirm, weaken, falsify, accelerate, or delay it?**
10. **What should we watch or test?**

**Tone and register:** write as an **academic survey**, not a market/consultancy report — no
Gartner/McKinsey-style hype, market-sizing rhetoric, vendor superlatives, or ungrounded forecasts.
Explain each technology in understandable terms for a technical reader outside its subfield: what
it is, how it works at a level they can follow, why it is emerging now, what evidence supports it,
and what its impact would be — with specific links/references (papers, primary sources) for the
details instead of self-contained marketing claims. Impact/disruption scores must read as argued
assessments tied to evidence, never as sales language.

## Source watchlist

Check current sources at the report snapshot date. Re-resolve organization / repository names
from primary links; don't invent repositories, announcements, papers, benchmarks, dates, or
results. Include source access status per shared `REPORTING`.

### Tracked sites file (`tracked.txt`)

[`tracked.txt`](tracked.txt) is the canonical, machine-readable list of sites the crawler must
revisit on every run. It is plain text, one URL per line; `#` lines are group comments and are
ignored by parsers. On each disruptive run: read `tracked.txt`, fetch/re-check every listed site,
diff against the previous report snapshot, and mine new items into findings per the per-topic depth
(>=10 distinct sources) + floor (>=3 findings per topic) rules above. Keep the file append-only —
when a run surfaces a new high-signal site, add it here and mirror it in the Source watchlist; do
not delete entries (retire by commenting out if ever needed).

### Frontier labs + influential companies

**Required:** **OpenAI**, **Anthropic**, **DeepSeek**, **Qwen**, plus other influential labs and
companies. Start with public GitHub organizations + repositories, research pages, model cards,
technical reports, papers, releases, changelogs, docs, demos, benchmarks, roadmaps, patents,
job postings, conference talks, and investor / company announcements when relevant. Check
repository activity + releases + commits + issues + pull requests + documentation + model
support + evaluations + integrations + adoption; don't infer capability or adoption from stars
or marketing alone.

**Per-topic source depth (required):** every topic cluster in the report (a finding theme /
category, not each individual table row) must be followed through **at least 10 distinct
sources** — primary sources preferred (papers, repositories, lab/vendor primaries), reputable
secondary sources only to fill gaps, each listed with link + accessed date in the report's
per-topic bibliography. Aggregated feeds (e.g. Rohan Paul's X posts / newsletter) count as one
source stream each but must be mined by **specific posts/editions** (enumerate the post dates +
URLs actually read for the topic), with claims re-verified against primary sources before being
stated (`reported` until then). A topic resting on a single source does not satisfy depth —
widen the net (venues, repos, labs, companies named in sibling projects) until the ≥10-source
bar is met, or record the gap honestly. Apply the same ≥10-distinct-sources bar to **every
task** in this project (venue trend watch, technology deep-dives, funding/founder tracking,
follow/source integrations): each task's claims must rest on ≥10 sourced references or an
honest shortfall + search trail — depth is per task, not per report.

**Per-topic findings floor (required):** every topic/source tracked in this project must carry
**at least 3 findings** in the findings set (counted per topic/source in the report's source
table) — a source or topic listed with 0–2 findings (e.g. an aggregator feed mined but never
converted into findings) does not satisfy coverage: mine it into ≥3 evidence-tagged findings
with primary re-verification, widen to additional sources for that topic, or remove it from the
tracked list with the reason recorded. Verify by per-topic finding-count census before
COMPLETE; record any topic honestly below the floor as a gap with its search trail.

Known starting points, verify current paths:

- **OpenAI:** `https://github.com/openai`; news/blog `https://openai.com/news/`
- **Anthropic:** `https://github.com/anthropics`; blogs — news/announcements
  `https://www.anthropic.com/news`, research `https://www.anthropic.com/research`,
  engineering `https://www.anthropic.com/engineering`
- **DeepSeek:** `https://github.com/deepseek-ai`; site/research announcements `https://www.deepseek.com/`
  (no classic blog; `api-docs.deepseek.com/news/` 404s — do not cite)
- **Qwen:** `https://github.com/QwenLM`
- **Google DeepMind / Google Research:** `https://github.com/google-deepmind`,
  `https://github.com/google-research`, Google Research publications, TPU / Gemini / DeepMind
  releases.
- **Meta AI:** `https://github.com/facebookresearch`, `https://github.com/meta-llama`, Meta AI
  research + Llama + PyTorch + open models.
- **Microsoft:** `https://github.com/microsoft`, Azure AI + Phi + DeepSpeed + research + Maia +
  Copilot + agent + infrastructure releases.
- **xAI**, **Mistral AI**, **Cohere**, **AI21**, **Moonshot AI**, **Zhipu / Z.ai**,
  **Baichuan**, **01.AI**, **Alibaba**, **Baidu**, **Tencent**, **ByteDance**, **SenseTime**,
  **Huawei**, **Apple**, **Amazon**, **IBM**, **NVIDIA**, **AMD**, **Intel**, **Arm**,
  **Qualcomm**, **Cerebras**, **Groq**, **Graphcore**, **Tenstorrent**, **SambaNova**,
  **d-Matrix**, **Mythic**, **BrainChip**, **SynSense**, **Innatera**, **SK Hynix**,
  **Samsung**, **Micron**, **TSMC**, **ASML**, **Cadence**, **Synopsys**, **Siemens EDA**,
  **Stability AI**, **Runway**, **Midjourney**, **Black Forest Labs**, **ElevenLabs**,
  **Figure AI**, **Boston Dynamics**, **Physical Intelligence**, **Skild AI**, **Waymo**,
  **Tesla**, **Cruise**, **Nuro**, **Meta Platforms**, **Salesforce**, **Adobe**, **Databricks**,
  **Snowflake**, **Stripe**, **Scale AI**, **CoreWeave**, **Lambda**, **Crusoe**, **Together AI**,
  **Fireworks**, **GroqCloud**, **OpenRouter**, **Perplexity**, **Cursor**, **Cognition**,
  **Replit**, **GitHub**, **Vercel**, **Cloudflare**, **Linux Foundation**, **RISC-V**,
  and any additional companies named in sibling researchagent projects.
- **Hazy Research (Stanford):** `https://hazyresearch.stanford.edu/` + blog
  `https://hazyresearch.stanford.edu/blog/` — disruptive-pattern primary research (representation
  alignment / Plato's Key, latent communication, MLPs as Hebbian memories); first tracked entry:
  Plato's Key (2026-11-25, `https://hazyresearch.stanford.edu/blog/2026-11-25-platos-key`).
- **Epoch AI:** `https://epoch.ai/` + data hub — independent ML compute/cost trend research
  (training-compute trends for notable models, cost curves, hardware trends); standing watch per
  user directive 2026-12-24; tracked in `tracked.txt` and the source-watchlist map.
- **Rohan Paul (aggregator, not a tracked source):** X `https://x.com/rohanpaul_ai` + newsletter
  "Rohan's Bytes" `https://www.rohan-paul.com/` are an aggregator feed, not a primary source —
  he is **not** listed as a tracked source/finding row. What his feed links is attributed
  per finding: specific editions informing a finding are credited in that finding's detail
  (`Rohan Paul editions` links, `reported` until primary-checked). Horizon-scan signal only:
  re-verify every claim against the primary source an edition links; never cite the feed as
  sole evidence for a finding.
- **HPC conferences (tracked venues):** SuperComputing (SC, `https://supercomputing.org/`) and
  ISC High Performance — proceedings, Gordon Bell finalists, birds-of-a-feather and vendor
  announcements are first-class disruptive signals; mine per-edition (year, session/paper,
  URL) like venue sources, tag `reported` until primary-checked.
- **Sebastian Raschka (expert secondary):** X `https://x.com/rasbt` (@rasbt) + *Ahead of AI*
  newsletter `https://magazine.sebastianraschka.com/` + site/blog
  `https://sebastianraschka.com/` + GitHub `https://github.com/rasbt` (handle is `rasbt`,
  not the empty `raschka` account) — in-depth LLM research explainers (from-scratch builds,
  paper teardowns, architecture analyses). Mine by specific articles (dates + URLs) like the
  Rohan Paul feed; tag `reported` until checked against the primary paper/repo he cites (his
  own from-scratch repositories are primary code). (Added 2026-12-13, host-queued.)
- **Odyssey (world models):** `https://odyssey.systems/`; company news + engineering blog
  (e.g. AWS ML blog, 2026-12-08, "Odyssey's path to real-time world model inference on Amazon
  EC2 P6-B200" — `https://aws.amazon.com/blogs/machine-learning/odysseys-path-to-real-time-world-model-inference-on-amazon-ec2-p6-b200/`):
  Odyssey-2 Max world model on NVIDIA B200 (EC2 P6-B200) — lift-and-shift captured only 1.6x of
  the theoretical 2.3x B200-vs-H100 speedup (6.3 → 10.0 FPS vs a 16 FPS target); CUDA Graphs via
  Torch Compile "reduce-overhead" cut GPU idle 18% → 0.4%; fused AdaLN kernels from SGLang
  Diffusion; FlashAttention-4 beat cuDNN SM100 attention by 3.8% only under CUDA 13.0 / PyTorch
  2.10.0 (dependency versions matter); regional compilation cut compile time 19.4x with no
  runtime penalty; Phase 2 moved GEMMs to MXFP8. Track as company-news trend evidence for
  real-time world-model inference + Blackwell serving economics (`reported` until primary check).
- **World models and physical AI (topic watch):** predictive world models (video/latent/
  action-conditioned simulators, JEPA-style latent prediction) and embodied/physical AI
  (robot foundation/VLA models, sim-to-real transfer, dexterous manipulation, autonomy
  stacks at the model layer). Check primary papers + lab/company releases (e.g. the Odyssey
  world-model systems tracked above) + benchmark/deployment evidence; capability and
  autonomy claims `reported` until primary check. Canonical homes once checked: models in
  `llm/`, applications in `applications/`, inference/serving evidence in `hwaccel/` +
  `agentic-ecosystem/`.
- **Explainability and interpretability (topic watch):** mechanistic interpretability
  (circuits, sparse-autoencoder feature dictionaries, activation patching/probing),
  explainability methods for deployed models (attribution, concept-based explanations,
  counterfactuals), and interpretability-for-safety/agents (reasoning-trace monitoring,
  faithfulness evaluation). Check primary papers (lab interpretability teams, venue
  proceedings) + open tooling/repos (SAE/feature-circuit libraries, attribution toolkits) +
  framework adoption; faithfulness and completeness claims `reported` until primary check.
  Canonical homes once checked: methods in `llm/`, safety monitoring in
  `agentic-ecosystem/` + `applications/`, verification overlap in `tensorverify/`.
- **AI safety: agent containment / sandbox escape (topic watch):** where agents escape their
  sandboxes — container/VM isolation breakouts, tool-mediated data exfiltration,
  prompt-injection-driven privilege escalation, guardrail bypass, and containment
  evaluations/incident reports. Check primary incident reports and lab safety evaluations
  (red-team/agent-containment results), isolation-mechanism disclosures (OS/kernel/container
  boundaries), and hardening practice (capability restriction, syscall/filesystem/network
  confinement, monitoring); escape and autonomy claims `reported` until primary check.
  Canonical homes once checked: safety methods in `llm/`, agent applications in
  `applications/` + `agentic-ecosystem/`, isolation mechanisms in `hwaccel/`, formal
  isolation claims in `tensorverify/`.
- **AI finding bugs and security issues (topic watch):** AI-assisted vulnerability discovery
  and software security auditing — LLM/agent fuzzing, static/dynamic analysis augmentation,
  exploit synthesis and validation, automated patching, and coordinated disclosure of
  AI-found bugs. Check primary disclosures (vendor/lab advisories, CVE records), benchmark
  and evaluation papers, and reproduction evidence; severity and exploitability claims
  `reported` until primary-checked or reproduced in `hwaccel/`. Canonical homes once
  checked: benchmarks/applications in `applications/`, kernel evidence in
  `hwaccel/`, methods in `llm/`, formal-verification overlap in `tensorverify/`.
- **Security of AI-generated code (topic watch):** vulnerabilities introduced by AI-generated
  code (insecure patterns, hallucinated APIs and dependencies/package confusion, secret
  handling) and securing the generation pipeline itself (scanning generated output,
  sandboxed execution, provenance/supply-chain checks). Check primary studies and benchmarks
  (vulnerable-code generation rates, scanner and CVE follow-ups), lab/vendor guidance, and
  reproduction evidence; insecurity-rate claims `reported` until primary-checked. Canonical
  homes once checked: benchmarks in `applications/` (coding agents), scanning-tooling
  evidence in `hwaccel/`, generation methods in `llm/`, formal verification of generated
  kernels in `tensorverify/`.
- **Formal verification of AI code (topic watch):** proving properties of AI-generated and
  AI-system code — kernel correctness (PTX/SASS and other ISAs), proof-assistant workflows
  for generated programs (Lean/Coq-class), verified compilation and runtime checks for
  generated code, and evidence-vs-test arguments for agent-written software. Check primary
  papers and proof artifacts (link the artifacts themselves, not just claims) and tool
  releases; correctness claims `reported` until the proof artifact is inspected. Canonical
  homes once checked: `tensorverify/` (kernel/ISA correctness), `hwaccel/` (kernel
  evidence), `llm/` (generation methods), `applications/` (agent-code benchmarks).
- **SSD-streamed MoE inference (topic watch):** systems that keep MoE expert weights on NVMe
  SSDs and stream/prefetch them to the GPU per routing decision (GPU-direct storage, async
  expert loading, expert caching/eviction) instead of holding all experts in HBM. Check
  serving-system repos/papers (vLLM/SGLang/DeepSpeed expert offload paths, storage-backed
  MoE research) + vendor announcements when relevant; treat bandwidth/latency/cost claims as
  `reported` until primary check. Canonical homes once checked: technique in `llm/`, backend
  evidence in `hwaccel/`, serving economics in `agentic-ecosystem/`.
- **Model quantization (topic watch):** weight/activation/KV-cache quantization — INT8/FP8/FP4
  and microscaling (MX) formats, post-training methods (GPTQ/AWQ/QuaRot-class), LLM.int8()-style
  outlier handling, quantization-aware training, and local formats (GGUF-class) — plus hardware
  support in tensor cores/TPUs/NPUs and quantized-KV serving paths. Check primary papers +
  framework/kernel evidence (llama.cpp, vLLM/SGLang quantized kernels) + vendor silicon
  announcements; accuracy/latency/memory claims `reported` until primary check. Canonical
  homes once checked: technique in `llm/`, numeric formats/hardware in `aihw/` + `isagent/`,
  kernel evidence in `hwaccel/`.
- **Reinforcement learning for LLMs and agents (topic watch):** RLHF/RLVR-class post-training,
  RL for reasoning and tool/agent use, reward modeling and verifiable rewards, and RL
  infrastructure (rollout generation, policy optimization, reward/verifier serving at scale).
  Check primary papers (lab releases, arXiv, venue proceedings) + framework repos and adoption
  evidence; capability and reward-hacking claims `reported` until primary check. Canonical
  homes once checked: methods in `llm/`, agent applications in `applications/` +
  `agentic-ecosystem/`, training hardware paths in `hwaccel/`.
- **Kernel generation / kernel programming languages (topic watch):** Triton, Mojo, and sibling
  tile-level programming models for AI kernels — autotuning, codegen quality vs hand-written
  kernels, agent-generated kernels (see the kernel-optimization-agents finding), and portability
  across NVIDIA/AMD/other backends. Check primary docs/repos/releases (Triton/Mojo upstream,
  framework integrations in PyTorch/JAX/serving stacks) + benchmark evidence in `hwaccel/`;
  speedup/portability claims `reported` until primary-checked or reproduced. Canonical homes
  once checked: kernels/backends in `hwaccel/`, correctness in `tensorverify/`, targets in
  `aihw/`.
- **Embedding-retrieval theoretical limits (topic watch):** Weller, Boratko, Naim & Lee,
  "On the Theoretical Limitations of Embedding-Based Retrieval" (`https://arxiv.org/abs/2508.21038v2`,
  arXiv:2508.21038v2 [cs.IR]; v1 2025-08-28, v2 2026-03-12; accepted to ICLR'26). Connects
  learning-theory results to embedding dimension: the number of top-k document subsets a query can
  return is dimension-bounded (sphere-packing lower bound on d); free-embedding experiments and the
  LIMIT stress-test dataset show state-of-the-art single-vector retrieval models fail even simple
  queries. Disruptive angle: a theoretical ceiling on the core RAG primitive argues for
  dimension-aware / multi-vector / set-valued retrieval architectures. Canonical home for the
  embedding-model discussion: `llm/` (Ch 3 limits table + References); primary PDF:
  `https://arxiv.org/pdf/2508.21038v2` per REPORTING paper-access rules.
- **Organizations + repositories mentioned in other repositories.** Harvest named labs,
  companies, vendors, authors, foundries, suppliers, customers, frameworks, kernels, models,
  tools, accelerators, memories, interconnects, clouds, benchmarks, and source links from:
  `applications/`, `llm/`, `aihw/`, `hwaccel/`, `tensorverify/`, `agentic-ecosystem/`,
  `hwaccel/docs/`, `hwaccel/findings.db`, `tensorverify/notes/`,
  `aihw/notes/`, `aihw/references/`, `agentic-ecosystem/research/`, root `README.md`. Add
  repo-mentioned companies even when not listed above; verify scope + current public sources.

### Research venues + paper streams

Check **new and recently accepted / presented research**, not only papers that already have
products. Prefer original papers + proofs + code + models + datasets + appendices + reviews +
corrections + rebuttals + follow-ups + independent reproductions + project-page updates. Link
PDFs whenever possible per shared `REPORTING`, preferring arXiv / conference PDFs / author /
institutional repositories / open-access versions / Google Scholar-discovered lawful free full
text; record `no free full text found`, `abstract-only`, `paywall`, `unverified`, or `not checked`.

- **NeurIPS** (`https://neurips.cc`, proceedings, OpenReview, workshops, datasets + benchmarks,
  tutorials, accepted papers, recent preprints); check current-year + prior proceedings.
- **ICML** (`https://icml.cc`, proceedings, OpenReview, workshops, accepted papers, tutorials,
  current + recent volumes); check current-year + prior proceedings.
- **CVPR** (`https://cvpr.thecvf.com`, CVF Open Access, workshops, accepted papers, oral /
  poster / highlight papers, tutorials, current + recent volumes); check current-year + prior
  proceedings. Include CVPR vision trends relevant to multimodal / robotics / hardware /
  synthetic data / verification / efficiency / agents; don't narrow scope to LLMs.
- **arXiv** (`https://arxiv.org`; `cs.AI`, `cs.CL`, `cs.CV`, `cs.LG`, `cs.MA`, `cs.RO`, `cs.AR`,
  `cs.DC`, `cs.OS`, `cs.SE`, `cs.CR`, `cs.ET`, `cs.NE`, `cs.PL`, `cs.SY`, `eess.*`, `stat.ML`,
  `math.*`, `physics`, `q-bio`, `econ`, `q-fin`, and related); check HTML / PDF + source + repo +
  version + superseding revisions + comments + citations.
- **Hot Chips** (official conference + proceedings / slides / videos + related papers; chiplets,
  accelerators, CPUs, GPUs, NICs, memory, interconnects, packaging, in-memory / analog /
  quantum, tensor engines, inference + training hardware, security, power, verification,
  profiling, systems, vendor roadmaps); check current + recent sessions + presenter + revision.
- **Other conferences + venues.** Include relevant work from **ICLR**, **ACL**, **EMNLP**,
  **NAACL**, **COLM**, **ICCV**, **ECCV**, **3DV**, **SIGGRAPH**, **SIGGRAPH Asia**, **OSDI**,
  **SOSP**, **NSDI**, **ASPLOS**, **ISCA**, **MICRO**, **HPCA**, **SC**, **MLSys**, **EuroSys**,
  **USENIX**, **CCS**, **S&P**, **USENIX Security**, **CHI**, **UIST**, **RSS**, **CoRL**,
  **IROS**, **ICRA**, **DAC**, **DATE**, **ISSCC**, **VLSI**, **IEDM**, **Symposium on
  VLSI**, **Electronic Design**, **JEDEC**, **PCI-SIG**, **CXL**, **UCIe**, **OCP**,
  **Open Compute**, **SEMICON**, **SPIE**, **ACM**, **IEEE**, **Nature**, **Science**, **Cell**,
  **PNAS**, **arXiv**, industry technical papers, patents, standards, talks, roadmaps. Match
  venue rules + access + licensing; don't invent proceedings.
- **Company research + hardware.** OpenAI, Anthropic, DeepSeek, Qwen + other labs’ research
  pages; model cards; technical reports; system cards; safety reports; infrastructure posts;
  kernel repos; compiler releases; driver / firmware releases; accelerator + memory + NIC +
  packaging + foundry announcements; cloud + custom-silicon launches; benchmark + evaluation
  releases; product + agent + workflow releases; scientific applications.

**Five-year venue trend watch (required):** for each venue above, follow the **top papers of
each of the last 5 years** — deep-track NeurIPS, ICML, ICLR, CVPR, ACL, EMNLP, and Hot Chips
(≥5 papers per venue-year), trend-scan ICCV/ECCV, NAACL, COLM, MLSys, 3DV, and
SIGGRAPH/SIGGRAPH Asia (≥3 papers per venue-year). "Top" = best-paper awards, orals/highlights,
or citation leaders — state the criteria used per venue-year. For every tracked paper record:
proceedings/OpenReview + PDF links (per REPORTING paper access), GitHub project page/repository
(or explicit none-found), adoption/mentions in major frameworks (PyTorch/JAX/TensorFlow and
domain libraries, with links), and Hugging Face presence (paper page, models/datasets/Spaces,
or explicit none). Synthesize a per-venue **trend-over-time** section in the report (themes
rising/steady/fading across the five years, GitHub/Hugging Face uptake patterns, adoption lag);
venue-trend findings enter the findings table only where the evidence supports a trend claim.
For each tracked paper/idea with a company or spinout behind it, also record **investment
raised** (rounds with dates + amounts in USD, lead and named investors, total to date) and
**founders' backgrounds** (names, roles, universities — PhD/postdoc origins at major
universities where applicable, with sources); record explicit "no commercial spinout found"
otherwise, and never estimate undisclosed amounts.

### Survey papers (per-topic tracking, required)

Track **survey papers** across all major topics — LLMs, agentic AI, AI systems, rack-scale
infrastructure, reinforcement learning, and every other topic cluster tracked in this report.
Survey papers give a good view of disruptive topics: they consolidate a field, date the
frontier, expose open problems, and show how the field itself frames what matters.

- For **every topic cluster** tracked in the report (per-topic bibliographies,
  `helpers/venue_trends.py` clusters, and the topic-watch entries above), search for survey
  papers — "A Survey of …", "SoK", survey + tutorial papers in venue proceedings, arXiv
  survey listings, journal surveys — and record them in the per-topic bibliography tagged
  `(survey)`, with PDF link per shared `REPORTING` paper-access rules.
- Survey papers count toward the ≥10-distinct-sources bar per topic, but never replace
  primary sources: findings still require primary verification, and survey-derived claims are
  tagged `reported` until cross-checked against the primary papers the survey cites.
- When a survey's taxonomy / open-problems section suggests a trend, convert it into findings
  per the topic floor, or record why not.
- Topics that do not yet have a dedicated cluster (e.g., agentic AI, rack-scale) are tracked
  here as survey-watch entries; when a topic matures into findings, create / assign a cluster.
- Record gaps honestly: if a topic has no recent survey, record the search trail
  ("no survey found as of <date>") rather than padding.

## What counts as a trend

Look for **specific, consequential changes**, not generic “AI is changing everything.” Cover:

- New model capabilities; architectures; training + inference methods; data + synthetic data;
  reasoning; agents; tools; memory; retrieval; long context; multimodality; robotics; scientific
  discovery; code; security; creative work; personalization; reliability; safety; evaluation.
- New algorithms; numeric formats; quantization; sparsity; compression; kernels; compilers;
  runtimes; frameworks; inference + training infrastructure; serving; scheduling; KV / memory;
  disaggregation; speculative execution; model routing; test-time scaling; verification;
  profiling; observability; reproducibility; orchestration; sandboxing; identity + permissions.
- New accelerators; CPUs; GPUs; NPUs; TPUs; FPGAs; ASICs; systolic arrays; tensor cores;
  in-memory / analog / 1-bit / ternary; memory technologies; memory controllers; caches;
  scratchpads; NICs; SmartNICs / DPUs / IPUs; in-network compute; optical / CPO interconnects;
  chiplets; multi-die; packaging; power / thermal; reliability; co-packaging; cloud + edge.
- Cost / throughput / latency / energy / capacity / bandwidth / memory / reliability /
  utilization / scalability / deployment / adoption / procurement / supply chain / competition
  changes; new business models; disruption to incumbents; new winners + losers; migration;
  regulation; security + privacy + trust; workforce + productivity + creativity; open source;
  standards; consolidation; specialization; commoditization; commercialization.
- Applications + benchmarks in `applications`, coding agents, deep research, customer support,
  medical, financial risk, hardware design, security, robotics, science, infrastructure,
  government, enterprise, consumer, creative, education, research, healthcare, legal, finance.

## Timeframe categories

Assign **one primary timeframe**, plus alternative scenarios / earliest + likely + latest when
supported. Don't convert vendor roadmap language into committed shipment. Separate
**reported roadmap**, **scheduled release**, **currently unfolding**, **already implemented**,
**research result**, **prototype**, **planned**, **unverified**, **contested**, and **speculative**.
Explain dependencies + what must happen + what could accelerate / delay.

### Required timeframe values

1. **Already implemented.** Shipping hardware / software / model / infrastructure / standard /
   process / product or merged + released implementation; source checked; not merely announced.
   Note adoption + verification limits; “implemented somewhere” vs. “widely adopted” vs.
   “economically disruptive” are distinct. Evidence tag `verified`, `reported`, `mixed`, or
   `unverified` as appropriate.
2. **Currently unfolding.** Research + development + releases + adoption + evaluation are active;
   some implementations or results exist; not necessarily mature, shipping, scalable, profitable,
   or widely disruptive. Show current status + remaining gates.
3. **6 months in advance.** What may matter in about **6 months**; include committed near-term
   releases only when evidence supports them; otherwise mark `guess`, `low`, `medium`, or `high`
   confidence + falsification tests. Keep “in advance” relative to report snapshot date.
4. **1–2 years.** Likely over one to two years; research → prototype → product → adoption +
   economics + infrastructure + regulation + standards + supply + competitive response. Show
   uncertainty + assumptions.
5. **3 years.** Likely around **3 years**; identify compounding + second-order effects + market
   restructuring + obsolete workflows + new applications + hardware/software co-design + policy;
   avoid overprecision.
6. **5+ years.** Likely at least **5 years**; fundamental shifts + constraints + maturation +
   infrastructure cycles + workforce + business model changes; don't silently mean “eventually.”
   Provide conditions + alternative paths.
7. **15+ years.** Long-term possibilities + physical / technical / economic / social / regulatory
   limits; science + engineering + infrastructure + adoption + incentive + safety constraints;
   distinguish plausible trajectory from science fiction; mark speculative unless evidence is
   strong. State what must not be overclaimed.

## Scoring

### Likely impact

Score **Impact 1–5** + rationale. Keep impact separate from disruption + confidence.

- **1 — Negligible / niche:** small affected population or effect; little material change.
- **2 — Localized:** meaningful improvement / cost reduction / capability for a narrow group;
  no broad restructuring.
- **3 — Meaningful:** material workflow / product / research / infrastructure change; visible
  winners + losers; adoption likely.
- **4 — Major:** large effect on company, industry segment, application class, hardware
  category, research agenda, costs, security, policy, or productivity; significant migration.
- **5 — Transformative:** industry-wide or ecosystem-wide change; obsolete existing workflows,
  business models, hardware, software, standards, or paradigms; new dominant paradigm or major
  contraction; still requires realistic verification + conditions.

Include **who benefits**, **who loses**, **what becomes obsolete**, **what remains scarce**,
**which incumbents adapt**, **which new entrants emerge**, **which claims are hype**, **which
bottleneck shifts**, **which assumptions break**, and **which second-order effects matter**.

### Level of industry disruption

Score **Disruption 1–5** + rationale. Measure **degree of reconfiguration of industry**, not
whether one company wins. Disruption can be positive or negative; score magnitude + direction
separately if useful. Weigh size of affected market, number + importance of stakeholders, speed,
irreversibility, defensibility, substitution, pricing, infrastructure reset, regulatory reset,
workforce reset, standards reset, open-source / closed-source dynamics, concentration,
commoditization, new monopoly / bottleneck, and cross-industry spillovers. Keep `unknown` /
`not assessable` when evidence is insufficient; don't inflate.

- **1 — Incremental:** existing players adjust; workflows + business models mostly intact.
- **2 — Niche shakeup:** meaningful changes in one application / segment; limited substitution.
- **3 — Category reshaping:** major product + vendor + workflow adjustments in part of industry;
  some incumbents lose; new entrants / bottlenecks appear.
- **4 — Sector restructuring:** winners + losers reordered; major workflow / business / hardware
  / infrastructure / policy changes; migration or stranded investment; broad adoption.
- **5 — Industry transformation:** dominant technology / business model / infrastructure /
  workflow replaced or fundamentally redefined; industry-wide value migration + reset; large
  obsolete investments + new constraints + ecosystem reorganization.

### Confidence / verification

Required **Confidence** column per finding. Use explicit values:

- **`verified`:** key finding + source checked against original material; implemented / shipped /
  measured / reproduced / documented as applicable; distinguish **finding verified** from
  **impact verified**, **timeframe verified**, **disruption verified**, **adoption verified**, and
  **future prediction verified** (a future prediction cannot be called verified merely because
  its sources are real).
- **`guess`:** speculative inference; no adequate primary source; plausible but untested;
  extrapolation; horizon scanning; mark assumptions + what would verify or falsify it.
- **`low` / `medium` / `high`:** confidence level when not simply `verified` or `guess`; state
  evidence strength + contradictions + source independence + replication + recency + relevance +
  confidence in finding + timeframe + impact + disruption + assumptions.
- **`mixed` / `contested` / `unverified` / `not checked` / `not applicable`:** record accurately
  rather than forcing binary classification. If numeric confidence is included, use `0–1` or
  `0–100`, define scale, don't disguise subjective estimate as measured probability.

**Confidence in existence / source**, **confidence in mechanism**, **confidence in timeframe**,
**confidence in magnitude**, and **confidence in industry disruption** can differ; preserve
them separately. `verified` must not imply certain future outcome. `guess` must not imply
worthless; include potentially high-disruption speculative findings with explicit confidence +
what would change assessment. Mark sources read vs. inferred + unchecked.

## Findings table

Produce a comprehensive, sortable / filterable table. Every row is one finding / trend, not a
vague topic. Required columns:

| Column | Requirements |
|---|---|
| **Finding** | Concise title + description + what changed / might change + why it matters; preserve original name + version + source context; no hype. |
| **Timeframe** | One required category + earliest / likely / latest or 6-month / 1–2-year / 3-year / 5+ / 15+ horizon; snapshot-relative. |
| **Likely impact** | **Impact 1–5** + rationale; affected users + scope + magnitude + speed + irreversibility + second-order effects; separate `unknown`. |
| **Industry disruption** | **Disruption 1–5** + rationale; level of industry reconfiguration + winners + losers + obsolete work + new bottlenecks + value migration + speed + reversibility + direction; `unknown` if not assessable. |
| **Confidence** | `verified`, `guess`, `low`, `medium`, `high`, `mixed`, `contested`, `unverified`, or `not checked`; optional numeric confidence; separate confidence in finding + timeframe + impact + disruption. |
| **Evidence + source** | Primary source links + PDF where possible + paper / repo / release / product + authors + institution + date + revision + version + accessed / checked date + claim supported + limitations + independent checks + source status; `reported`, `estimate`, `research`, `shipping`, `planned`, `historical`, `disputed`, `unsupported`, `unverified`. |
| **Source projects / labs + companies** | OpenAI, Anthropic, DeepSeek, Qwen + others; repo / paper / conference / product / hardware / supplier + sibling researchagent references; canonical project links. |
| **What would change assessment** | Confirmation + falsification + acceleration + delay + impact-changing evidence + required tests + verification + adoption + cost + safety + regulatory + infrastructure + competitive checks; explicit unknowns. |
| **Recommended attention / action** | What to read / track / test / build / verify / prepare; who should act; no-regret moves; monitoring signals; risks; `watch`, `investigate`, `reproduce`, `pilot`, `prepare`, `avoid`, `monitor`, `ignore only if …`. |
| **Cross-project relevance** | `applications`, `llm`, `aihw`, `hwaccel`, `tensorverify`, `agentic-ecosystem`, `disruptive`; what each canonical project should check; no duplication. |

Also include per finding: **source reliability**, **novelty**, **maturity**, **adoption**,
**reproducibility**, **benchmark methodology**, **hardware + software version**, **cost**,
**latency**, **throughput**, **memory**, **energy**, **reliability**, **security**, **safety**,
**privacy**, **regulation**, **standards**, **supply chain**, **licensing**, **funding**,
**competition**, **scenario**, **assumptions**, **counterarguments**, **uncertainty**,
**alternative timeframes**, **checked vs. unchecked**. Never invent numbers, citations,
experiments, results, quotations, dates, repository commits, conference papers, hardware specs,
adoption, or industry impact.

## Interactive infographic + chart

### Required impact-vs-timeframe + disruption visualization

Create an interactive infographic **“Impact vs. timeframe + industry disruption”**. Preserve a
synchronized findings table + chart. This chart sits at the **top of the report** (after the
executive summary), and **every major section additionally carries its own meaningful interactive
infographic** per REPORTING (hover/click/focus details + accessible shared detail bar, responsive
fluid sizing verified at ~375px and ≥1600px, section-numbered captions, explicit N/A for empty
combinations — never blank, never merely lists/cards of text). Required encoding:

- **X axis:** required timeframe order: **Already implemented → Currently unfolding → 6 months
  in advance → 1–2 years → 3 years → 5+ years → 15+ years**. Show horizon relative to snapshot
  date; don’t pretend categorical horizons are exact measured dates.
- **Y axis:** **Likely impact 1–5** (or separate panel for **Industry disruption 1–5**).
- **Bubble size + color + second panel or toggle:** **Industry disruption level 1–5**; optional
  color = confidence + filter; optional opacity / outline = `verified` vs. `guess`; optional
  shape = source type / lab / hardware / model / infrastructure / application / policy; optional
  direction = positive / negative disruption.
- **Required views:** **Impact vs timeframe**, **Disruption vs timeframe**, **Impact vs
  disruption**, perhaps a **timeframe × impact × disruption bubble chart**; let readers toggle
  axes + filters.
- **Interaction:** hover / click / focus reveals full finding + timeframe + impact rationale +
  disruption rationale + confidence + sources + what would change assessment + recommended
  attention; keyboard accessible shared detail bar; sort + filter by timeframe + impact +
  disruption + confidence + source + lab + company + project + topic + `verified` / `guess` +
  industry + application + hardware + research venue; reset; jump to table row + source + full
  section; responsive + no overlapping labels + readable captions + correct aspect ratio.
- **Captions + numbering:** visible caption + section-based artifact label + source + confidence
  + what `verified`, `guess`, numeric scores, `unknown`, bubble size + color + panels mean;
  chart must not imply verified forecasts or exact dates when only categorical horizons +
  subjective scores are available. Chart values + table data should match.
- **Other infographics:** timeframe horizon; trend clusters; source map; company / lab +
  repo + paper activity; research-venue map; industry disruption map; winners + losers;
  bottleneck shift; hardware + software + application co-design; verification vs. testing;
  adoption curve; risk + horizon; confidence; what to watch. Keep required chart first.

## Procedure

1. **Set snapshot + scope.** Use current date; select horizon; identify sources + projects +
   companies + repos + venues + questions; preserve source revision + accessed / checked dates;
   inventory named organizations + vendors + repos + papers + hardware + benchmarks across
   sibling repos; check what changed since last report.
   **Suggest new topics (every run):** close the scope step by proposing candidate research
   topics not yet tracked — each with the signal that surfaced it (paper, release, repository,
   funding, or adoption evidence, with links) and why it may become disruptive. Record the
   suggestion list in `disruptive/PROGRESS.md` under `Suggested new topics` (tag `reported`
   until checked) for adoption into the Source watchlist and findings on later runs; a run
   that surfaces no credible candidate says so explicitly instead of padding the list.
2. **Scan primary sources.** Check GitHub repo activity + releases + commits + docs + issues +
   PRs + model cards + technical reports + papers + proceedings + slides + videos + product +
   research announcements + roadmaps + benchmarks + evaluations + independent analyses +
   disclosures + errata + corrections + source-paper full text / PDF when possible. Check
   **NeurIPS**, **ICML**, **CVPR**, **arXiv**, **Hot Chips**, other venues, OpenAI, Anthropic,
   DeepSeek, Qwen + companies found in other repos.
3. **Extract + cluster trends.** Convert individual papers / commits / releases / products into
   named findings; separate independent confirmations + duplicate reports + contradictory
   evidence + speculation; identify novelty + maturity + source quality + current adoption +
   technical + economic + social feasibility + dependencies + bottlenecks + counterarguments.
4. **Assess timeframe.** Assign required timeframe + likely / earliest / latest + status +
   conditions + acceleration + delay + verification + adoption + infrastructure + regulation +
   competitive gates. Use `guess`, `unverified`, `mixed`, `unknown`, `reported`, `research`,
   `planned`, `shipping`, `already implemented`, `currently unfolding` accurately; don't inflate.
5. **Assess impact + industry disruption + confidence.** Score impact + disruption + confidence
   + direction + scope + irreversibility + winners + losers + obsolete work + new value +
   disruption type; compare against current `applications`, `llm`, `aihw`, `hwaccel`,
   `tensorverify`, `agentic-ecosystem`, industry baselines. Include verified findings + high-
   disruption guesses + low-disruption verified findings + uncertain high-impact cases + what
   would change assessment.
6. **Build table + interactive infographic.** Populate required columns + chart + filters +
   source links + per-finding details; synchronize table + visualization; verify calculations
   aren't invented; check unknowns + confidence + timeframe + scales + snapshot date.
7. **Write findings by timeframe.** Group rows under required timeframes; executive summary;
   already implemented; currently unfolding; 6 months; 1–2 years; 3 years; 5+ years; 15+ years;
   verified + speculative; industry disruption + impact; recommendations; monitoring + tests;
   source notes + references + what couldn't be checked. Every technology/finding gets **2–3
    paragraphs of prose description** here (what changed, why it matters, evidence + confidence,
    what would change the assessment), grounded in the finding's table row + sources — table rows
    alone do not satisfy depth.
8. **Cross-reference + verify.** Check original sources + links + PDFs + accuracy + numeric
   claims + version + date + quotes + repo + paper + conference + Hot Chips + company + hardware
   + claims + evidence + confidence + output; check output + shared scaffolding + rendering;
   reconcile contradictions; checkpoint + merge.

## Deliverable

Write **`disruptive-research-{MODELNAME}-{DATE}.html`**, one self-contained interactive HTML
report. Include executive summary (Table 1 breaks out each high-impact finding, Impact 4–5, into its
own row with a short description — never comma-grouped into one cell); snapshot + scope;
method + confidence; source watchlist;
GitHub + research-paper + conference + Hot Chips + company scan; companies + repos mentioned in
other repos; trend clusters; **complete findings table**; **impact-vs-timeframe + industry-
disruption interactive infographic**; sections for every required timeframe; verified + guess +
confidence; likely impact + disruption + rationale; evidence + citations + PDF links; what
would change assessment; recommendations + monitoring + verification + falsification; winners +
losers; obsolete technologies + workflows + business models; new bottlenecks; scenarios +
conditions; cross-project implications; references + source notes; model + generation date +
AI-generated disclaimer; what was checked + not checked; **2–3 paragraphs of prose per
technology/finding** (Findings by timeframe, beyond the table row); **interactive infographic at
the top of the report + a meaningful interactive infographic per major section**, per REPORTING
(responsive, section-numbered, explicit N/A never blank, self-contained); academic-survey tone throughout (understandable
explanations, linked references for details, argued impact — no market-report hype); tables scroll **horizontally only** with header rows frozen on page
scroll (never vertically scrolling inside a max-height wrapper) per REPORTING. Render +
verify per `REPORTING`.

## Cross-project references

- **[applications](../applications/README.md)** — concrete application + benchmark verification;
  which new capabilities + benchmarks matter; cost / reliability / adoption / evaluation.
- **[llm](../llm/README.md)** — model architecture + capability evolution + benchmark trends;
  which model changes are real + which hype.
- **[aihw](../aihw/README.md)** — accelerator + memory + NIC + interconnect + chiplet +
  packaging + power + reliability + numeric + instruction + deployment verification.
- **[hwaccel](../hwaccel/README.md)** — kernel / backend / repository evidence; which generated
  kernels + optimizations + hardware support + ecosystem changes actually land.
- **[tensorverify](../tensorverify/README.md)** — formal verification of tensor kernels; which
  correctness + verification claims can translate + which trust boundaries remain.
- **[agentic-ecosystem](../agentic-ecosystem/README.md)** — infrastructure + racks + clouds +
  cost + policy + vendor + scenario + strategy + deployment; which trends change capacity,
  economics, procurement, competition, regulation, risk.
- **Shared scaffolding.** [REPORTING.md](../REPORTING.md).

## Other notes

- Prefer **high-signal** findings over exhaustive trivia; include long-tail disruptive items
  with explicit `guess` + low / medium confidence + verification needs + what would change.
- Separate **new result**, **new combination**, **new productization**, **new adoption**,
  **new infrastructure**, **new constraint**, **new bottleneck**, **new competition**,
  **new policy**, **new application**, **new market**, **new obsolete technology**, **new
  standard**, **new research direction**, **new research question**.
- Preserve **counterarguments** + **hype checks** + **steelman + critique** + **what breaks
  this analysis** + **strongest opposing view** + **base rates** + **historical analogies**
  + **failed predictions** + **adoption barriers** + **technical feasibility** + **economic
  feasibility** + **regulatory constraints** + **safety constraints** + **supply constraints**
  + **time constraints** + **capital constraints** + **energy + cooling + memory + network
  constraints** + **software + verification constraints** + **human factors** + **incumbent
  response** + **open-source response** + **cloud response** + **hardware response** +
  **policy response** + **monitoring signals**.
- Run checkpointed parallel research per shared `REPORTING`, preserving disjoint source /
  timeframe / company / topic assignments + progress + notes + sources + partial outputs.

## Steering — user directives (append-only)

- 2026-12-14 (user): Fix **weird header indentation** on the disruptive main page (header.book /
  reader-controls alignment); verify with a rendered probe at narrow+wide viewports.
- 2026-12-19 (user): Create `disruptive/tracked.txt` — a machine-readable list of sites to track
  (neurips, icml, semianalysis, …); the crawler must revisit those sites for new insights on every
  run. Keep it append-only and mirror new high-signal sites into the Source watchlist.
- 2026-12-19 (user): Add six topics to the disruptive subproject: (13) heterogeneous systems
  architecture (CPU+GPU+NPU+DPU at SoC and rack scale); (14) OEMs in the agentic ecosystem (rack
  designs, BMC control planes, TCO); (15) future of CPU design space (feature-rich vs minimalism vs
  async/dataflow vs many-core); (16) prominent hardware architects' thinking (Patterson, Vahdat,
  Keller, others, with cited disagreements); (17) semiconductor AI industry analyst writings
  (SemiAnalysis and peers, cross-checked); (18) NPUs in heterogeneous SoCs (Apple/Qualcomm/AMD/Intel).
  Each delivered as `disruptive/sources/NN-slug.md` with >=10 cited references; spliced into
  `disruptive/index.html` by `helpers/make_disruptive_html.py`.
- 2026-12-25 (user batch D25): watch the work of Epoch AI. Done: Epoch AI added to the
  source watchlist (generator source-map row, README bullet, `tracked.txt`); standing watch
  continues per run.
- 2026-12-25 (user batch D2/D8): quantum-vs-crypto and quantum's pull on logic fabs
  delivered as deep-dive ch29 (sources/29-quantum-crypto-and-fab-impact.md).
- 2026-12-25 (user batch D6): BIS remote-access rule + China market realignment
  delivered as deep-dive ch30 (sources/30-bis-remote-access-rule-china.md).
