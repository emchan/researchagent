# Understanding Popular LLM Architectures and Trends

> **Stack level — LLM:** researchagent uses agents to research how agents work, from agent to LLM to SW to HW to silicon, making cross-layer insights along the way. This subproject studies the **LLM** layer: model architectures, training, and inference Level map: [Academy Ch. 0 — Anatomy of an agent viewed from each level](../academy/README.md).

> **Academy foundation:** New to the basics? Start with the [`academy`](../academy/README.md) subproject — Ch. 4 (AI/ML) and Ch. 5 (LLMs: tokens, attention, training stages, inference) are the prerequisites.


Goal: research popular large language model (LLM) architectures and trends,
then produce a single self-contained, interactive HTML report.

## Sources

- Research note: [`sources/04-numerics-rounding-divergence.md`](sources/04-numerics-rounding-divergence.md)
  — why agents behave worse ("dumber") when numerics/rounding differ: FP non-associativity,
  batch/TP/GPU reduction-order flips, mantissa-bit perturbation scaling, cascade into reasoning
  chains and tool calls, mitigations (batch-invariant kernels, shape-deterministic reduction,
  margin regularisation).
- Use web search to find LLM survey papers from [arxiv.org](https://arxiv.org)
  in HTML format (e.g. `https://arxiv.org/html/<id>`).
- Extract popular LLM architectures from those survey papers.
- Refer to [Hugging Face](https://huggingface.co/models) for the most-starred
  (most-liked) LLM models.
- Check [llama.cpp](https://github.com/ggml-org/llama.cpp) and
  [Hugging Face Transformers](https://github.com/huggingface/transformers)
  for model support of popular models.

## Shared scaffolding + cross-project references

Follow [REPORTING.md](../REPORTING.md); preserve local additions and stricter checks.
Cross-reference sibling projects for canonical material rather than copying it; keep generated
reports self-contained.

- **[applications](../applications/README.md)** — concrete application domains + benchmarks,
  evaluation, reliability, safety, cost, verification, scoring, deployment; `llm` supplies model
  architecture + capability requirements.
- **[disruptive](../disruptive/README.md)** — horizon scan of model + research + infrastructure +
  application + benchmark trends; timeframe + likely impact + industry disruption + confidence;
  `llm` checks model-architecture details + sources + verification.
- **[aihw](../aihw/README.md)** — accelerator microarchitecture, numerics, memory,
  KV-cache, NICs, interconnects, chiplets, packaging, power/thermal, reliability, and hardware
  manuals; `llm` supplies model-architecture requirements.
- **[hwaccel](../hwaccel/README.md)** — real repository kernel/backend coverage, dispatch,
  drivers, runtime, quantization, attention, MoE, collectives, and non-CUDA optimization;
  `llm` supplies model-side workload requirements.
- **[tensorverify](../tensorverify/README.md)** — formal verification of tensor kernels,
  instruction semantics, GEMM, data movement, fusion, coherence, data exclusivity, and
  verification limits; model architecture alone does not establish kernel correctness.
- **[agentic-ecosystem](../agentic-ecosystem/README.md)** — agentic workloads, orchestration,
  KV/memory, networking, racks/fleets, cost, compliance, vendor choice, scenarios, and
  deployment; `llm` remains the canonical model-architecture survey.
- **[REPORTING.md](../REPORTING.md)** — common report scaffolding shared by all researchagent
  reports; this project adds its chapters, sources, TTS, and model/date requirements.

## Deliverable

Write `llm-research-{MODELNAME}-{DATE}.html` — one self-contained file (no build step, no external
assets) — with:

### Chapter 1 - Overview of popular LLM models

- Model architecture overview infographic showing major architectures.
- LLM fundamentals explaining the basic mathematics of how LLMs work.
- A minimal PyTorch example of a simple LLM.

### Chapter 2 - The evolution of LLMs

- Charts showing the progression of LLMs on a timeline.
- An analysis of LLM parameter count over time.
- An infographic showing LLM performance on benchmarks over time.

### Chapter 3 - Where LLMs are headed

- A summary of the most ancestral LLM mechanisms, including graphics.
- An infographic showing how LLMs have evolved over time.
- A discussion of current limits of LLMs and proposed research to address
  these issues.
- MoE expert placement and streaming strategies: HBM-resident vs host-/NVMe-resident experts,
  on-demand expert streaming/prefetch from SSD (GPU-direct storage), expert caching, and the
  latency/cost trade-offs vs KV-cache strategies (added 2026-12-11; no coverage before).
- Theoretical limits of embedding-based retrieval + cross-LLM representation alignment (added
  2026-12-12): single-vector top-k returnable subsets are dimension-bounded (Weller, Boratko,
  Naim & Lee, arXiv:2508.21038v2, ICLR'26; LIMIT dataset) and a closed-form rotation+scale
  transfers factual key representations between LLMs (Plato's Key, Stanford Hazy Research,
  2026-11-25); coverage in Ch 3 limits table + frontiers list + References.

### References

- Numbered references linking back to sources (survey papers, model cards,
  repositories).

## Interaction and page features

- Apply shared interaction, rendering-review, navigation, disclaimer, source/accuracy, and
  checkpoint requirements; make all infographics and charts interactive. Create a subagent to
  review the content for visual polish and accuracy. Use Playwright to ensure that all graphics,
  charts, tables render correctly and that no labels/titles overlap.
- State which model produced this file and on what date.
- Text-to-speech on the page:
  - show estimated time remaining (ETA),
  - remember current position across reloads,
  - highlight the sentence currently being read.
- Keep the shared floating AI-generated disclaimer and left-side outline.

## Accuracy notes

- Distinguish facts read from sources from inference; mark approximate or
  unreported numbers (e.g. parameter counts, benchmark scores) as approximate.
- Keep model-support claims for llama.cpp and Transformers tied to the checked
  repository versions.
- Follow shared source, evidence, no-invention, checked-vs-unverified, and verification rules;
  preserve this project's fact-versus-inference and approximate-number vocabulary.

## Steering — user directives (append-only)

- 2026-12-14 (user): Transformer block diagram: clicking a block must **update the caption/panel**
  (figcaption currently reads "N/A — no block selected" permanently; the detail panel updates but
  the caption does not).
- 2026-12-14 (user): Page theme should be **consistent with the root page** palette (see aihw
  steering item; apply the same rule here).
