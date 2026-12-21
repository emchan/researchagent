# Tracked follow: Amazon Ergo (Amazon-FMR)

User directive 2026-12-19: note https://huggingface.co/Amazon-FMR/Ergo.

- What: **Amazon Ergo** — a frontier **open-weights** Mixture-of-Experts model from
  Amazon Frontier Model Research (FMR), aimed squarely at software engineering and
  agentic workflows. Released **2026-12-01**.
- Why it matters here: another large open-weights frontier release to weigh against
  the closed leaders; relevant to `llm` (LLM-Trends-2026), `disruptive` (open-weight
  frontier + MoE inference economics), `hwaccel` (MoE expert-parallel / KV-cache
  serving), and `academy` Ch.5–6 (LLM + kernels) as a current datapoint.

## Model card (fetched 2026-12-19)

| Field | Value |
|---|---|
| Repo | https://huggingface.co/Amazon-FMR/Ergo (org `Amazon-FMR`, ~3.3k followers) |
| Architecture | Mixture-of-experts transformer; **256 routed experts/layer (8 active/token) + 1 shared** |
| Parameters | **1.1T total, 55B active per token** |
| Context window | **1,048,576 tokens (1M)**; max output 128K (131,072) |
| Precision | MXFP4 (626 GB); variants `Ergo-mxfp8` (1.17 TB), `Ergo-bf16` (2.22 TB, the base model) |
| License | Amazon Ergo Open-Weights License (free; run/fine-tune/modify/redistribute under an AUP) |
| Modalities | **Text only** — cannot read images/screenshots/diagrams in this release |
| Knowledge cutoff | June 2026 |
| Reasoning | Always reasons (fixed effort); more output tokens on easy tasks |
| Serving | Amazon Bedrock: $1/M input, $0.03/M cached input, $3/M output, >400 tok/s (Turbo ~2,200 in limited preview); zero data retention, AWS Nitro, zero operator access. Also SGLang + vLLM day-one support. |
| Sampling | temperature 1.0, top_p 0.99 |
| HF signals | ~3.35k likes, 34 discussions, 73,533 downloads last month; 23 finetunes, 71 quantizations, 3 adapters |

### Headline benchmarks (vendor-run, 2026-12-01 card)

- Agentic coding: DeepSWE pass@1 **74.2** (Kimi K3.1 Pro 77.9 leads); FrontierSWE v2
  **31.5** (best open-weights); Terminal-Bench 4.0 pass@1 **46.2** (Kimi 63.3 leads);
  ProgramBench almost-resolved **23.5**.
- FMR-Bench (internal AI SWE): pass@1 **65.4**; Ultra Long Horizon **20.5**; Code
  Quality Rubric **32.1** — Ergo tops the internal table, trails Kimi K3.1 Pro on
  several public agentic benchmarks.
- Science/ML: Terminal-Bench Science 0.1 **21.3**; FrontierML **24.5** (both behind Kimi).

## Rescan procedure

1. Watch the HF repo (discussions/34, model tree) and the launch blog
   (https://www.aboutamazon.com/amazon-ergo) for new variants, licenses, or evals.
2. Diff against the model card above; append dated changes here.
3. If Ergo changes a repo claim (open-weights frontier MoE scale, agentic SWE
   standings, 1M-context serving cost), extend the matching subproject source
   (`llm`, `disruptive`, `hwaccel`) and re-run generators + gates.
