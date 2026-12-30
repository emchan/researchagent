# Ch 2

<h1><strong>Chapter 2 — The Evolution of LLMs</strong></h1>

This chapter presents the timeline of LLM development, parameter count growth over time, and performance benchmark trajectories.

<!-- Timeline -->
## The Evolution Timeline

<div class="timeline-container" id="llm-timeline"><figure class="fig" id="tl-infographic"><svg viewBox="0 0 1180 330" role="img" aria-label="LLM evolution timeline from neural networks to speculative decoding" style="width:100%;height:auto;background:var(--panel2);border:1px solid var(--line);border-radius:10px"><defs><marker id="ah2" markerWidth="8" markerHeight="8" refX="7" refY="3" orient="auto"><path d="M0,0 L7,3 L0,6 z" fill="#4a5a7a"/></marker></defs><line x1="40" y1="165" x2="1140" y2="165" stroke="#4a5a7a" stroke-width="2.5" marker-end="url(#ah2)"/><line x1="70" y1="165" x2="70" y2="150" stroke="#0b63d6" stroke-width="1.6"/><g class="tl-node" data-i="0" tabindex="0" role="button" aria-label="1980s: Neural Networks" style="cursor:pointer"><circle cx="70" cy="165" r="10" fill="#0b63d6" stroke="#fff" stroke-width="2"/></g><text x="70" y="92" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">1980s</text><text x="70" y="124" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">Neural Networks</text><line x1="150" y1="165" x2="150" y2="180" stroke="#0b63d6" stroke-width="1.6"/><g class="tl-node" data-i="1" tabindex="0" role="button" aria-label="2004: Word2Vec / GloVe" style="cursor:pointer"><circle cx="150" cy="165" r="10" fill="#0b63d6" stroke="#fff" stroke-width="2"/></g><text x="150" y="246" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2004</text><text x="150" y="278" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">Word2Vec / GloVe</text><line x1="230" y1="165" x2="230" y2="150" stroke="#0b63d6" stroke-width="1.6"/><g class="tl-node" data-i="2" tabindex="0" role="button" aria-label="2017: Transformer" style="cursor:pointer"><circle cx="230" cy="165" r="10" fill="#0b63d6" stroke="#fff" stroke-width="2"/></g><text x="230" y="92" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2017</text><text x="230" y="124" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">Transformer</text><line x1="310" y1="165" x2="310" y2="180" stroke="#0b63d6" stroke-width="1.6"/><g class="tl-node" data-i="3" tabindex="0" role="button" aria-label="2018: BERT / GPT-2" style="cursor:pointer"><circle cx="310" cy="165" r="10" fill="#0b63d6" stroke="#fff" stroke-width="2"/></g><text x="310" y="246" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2018</text><text x="310" y="278" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">BERT / GPT-2</text><line x1="390" y1="165" x2="390" y2="150" stroke="#0b63d6" stroke-width="1.6"/><g class="tl-node" data-i="4" tabindex="0" role="button" aria-label="2020: GPT-3 (175B)" style="cursor:pointer"><circle cx="390" cy="165" r="10" fill="#0b63d6" stroke="#fff" stroke-width="2"/></g><text x="390" y="92" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2020</text><text x="390" y="124" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">GPT-3 (175B)</text><line x1="470" y1="165" x2="470" y2="180" stroke="#0b63d6" stroke-width="1.6"/><g class="tl-node" data-i="5" tabindex="0" role="button" aria-label="2021: BERT-Large era" style="cursor:pointer"><circle cx="470" cy="165" r="10" fill="#0b63d6" stroke="#fff" stroke-width="2"/></g><text x="470" y="246" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2021</text><text x="470" y="278" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">BERT-Large era</text><line x1="550" y1="165" x2="550" y2="150" stroke="#0b63d6" stroke-width="1.6"/><g class="tl-node" data-i="6" tabindex="0" role="button" aria-label="2022: GPT-4 era" style="cursor:pointer"><circle cx="550" cy="165" r="10" fill="#0b63d6" stroke="#fff" stroke-width="2"/></g><text x="550" y="92" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2022</text><text x="550" y="124" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">GPT-4 era</text><line x1="630" y1="165" x2="630" y2="180" stroke="#0e7a41" stroke-width="1.6"/><g class="tl-node" data-i="7" tabindex="0" role="button" aria-label="2023: LLaMA / Mistral / Claude 3" style="cursor:pointer"><circle cx="630" cy="165" r="10" fill="#0e7a41" stroke="#fff" stroke-width="2"/></g><text x="630" y="246" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2023</text><text x="630" y="278" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">LLaMA / Mistral / Clau</text><line x1="710" y1="165" x2="710" y2="150" stroke="#0e7a41" stroke-width="1.6"/><g class="tl-node" data-i="8" tabindex="0" role="button" aria-label="2024: Gemini 1.5 / DeepSeek V2-V3 / Qwen 2.5" style="cursor:pointer"><circle cx="710" cy="165" r="10" fill="#0e7a41" stroke="#fff" stroke-width="2"/></g><text x="710" y="92" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2024</text><text x="710" y="124" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">Gemini 1.5 / DeepSeek </text><line x1="790" y1="165" x2="790" y2="180" stroke="#0e7a41" stroke-width="1.6"/><g class="tl-node" data-i="9" tabindex="0" role="button" aria-label="2024: LLaMA 3 family" style="cursor:pointer"><circle cx="790" cy="165" r="10" fill="#0e7a41" stroke="#fff" stroke-width="2"/></g><text x="790" y="246" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2024</text><text x="790" y="278" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">LLaMA 3 family</text><line x1="870" y1="165" x2="870" y2="150" stroke="#0e7a41" stroke-width="1.6"/><g class="tl-node" data-i="10" tabindex="0" role="button" aria-label="2024: Mistral Large / Claude 3.5" style="cursor:pointer"><circle cx="870" cy="165" r="10" fill="#0e7a41" stroke="#fff" stroke-width="2"/></g><text x="870" y="92" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2024</text><text x="870" y="124" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">Mistral Large / Claude</text><line x1="950" y1="165" x2="950" y2="180" stroke="#8a6d00" stroke-width="1.6"/><g class="tl-node" data-i="11" tabindex="0" role="button" aria-label="2024: Hunyuan-Large" style="cursor:pointer"><circle cx="950" cy="165" r="10" fill="#8a6d00" stroke="#fff" stroke-width="2"/></g><text x="950" y="246" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2024</text><text x="950" y="278" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">Hunyuan-Large</text><line x1="1030" y1="165" x2="1030" y2="150" stroke="#8a6d00" stroke-width="1.6"/><g class="tl-node" data-i="12" tabindex="0" role="button" aria-label="2024-25: Mamba / RWKV (SSMs)" style="cursor:pointer"><circle cx="1030" cy="165" r="10" fill="#8a6d00" stroke="#fff" stroke-width="2"/></g><text x="1030" y="92" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2024-25</text><text x="1030" y="124" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">Mamba / RWKV (SSMs)</text><line x1="1110" y1="165" x2="1110" y2="180" stroke="#8a6d00" stroke-width="1.6"/><g class="tl-node" data-i="13" tabindex="0" role="button" aria-label="2024-25: Speculative decoding + DPO" style="cursor:pointer"><circle cx="1110" cy="165" r="10" fill="#8a6d00" stroke="#fff" stroke-width="2"/></g><text x="1110" y="246" text-anchor="middle" font-family="system-ui,sans-serif" font-size="13" font-weight="700" fill="#17203a">2024-25</text><text x="1110" y="278" text-anchor="middle" font-family="system-ui,sans-serif" font-size="11.5" fill="#4a5a7a">Speculative decoding +</text></svg><span>N/A — no milestone selected; the panel below shows the overview.</span><figcaption><b>Figure: LLM evolution timeline.</b> Click or focus a milestone for its significance. Parameter counts are as publicly reported at the time (undisclosed counts marked ~).</figcaption></figure><div class="takeaways" id="tl-detail" aria-live="polite"><strong>LLM evolution timeline</strong>- Click any milestone above (or tab to it and press Enter) for what changed and why it mattered.- Read left to right: embeddings, then attention, then scale, then efficiency/alignment techniques.- Undisclosed parameter counts are shown as reported at the time, never reconstructed.</div></div>

<div class="info-bar alert-ai-generated">⚠️ Timeline includes only models with publicly reported parameters. Undisclosed parameter counts are marked as "~".</div>

<!-- Parameter Count Analysis Chart -->
## Parameter Count Growth Over Time

<div class="chart-area"><canvas id="param-growth-chart" role="img" aria-label="Bar chart of LLM parameter counts, 2017–2026"></canvas></div>
## Parameter growth detail (publicly reported figures)
<div class="tablewrap">
| Year | Model / family | Total params | Active params (MoE) | Context | Source / note |
|---|---|---|---|---|---|
| 2023 | LLaMA 2 / Mistral-7B | 7–70B | — | 4K | technical reports |
| 2024 | LLaMA 3.1 | 8 / 70 / 405B | — | 128K | Meta report |
| 2024 | DeepSeek V2 / Qwen2.5 | 70–236B | 21B (V2) | ~ | vendor reports |
| 2025 | DeepSeek V3 / R1 | 671B | 37B | 128K | open weights / tech report |
| 2025 | Qwen3-235B-A22B / Mixtral-8x22B | ~176–235B | 22B / ~7B | ~ | vendor reports |
| 2026 | Frontier proprietary | ~ undisclosed | ~ | ~ | counts no longer published |</div>

**Key observations:**

  - **GPT-1 → GPT-4o**: ~125M → undisclosed (est. 175B–1.8T) parameters — one of the fastest scaling curves in history.
  - **LLaMA family**: 3.09B → 65B → 8B/70B/405B — Meta's open-source line shows sustained scaling with increasing model sizes.
  - **Mistral**: 7B (2023) → 7B+ (Mistral Large, 2024) → MoE variants — demonstrates that smaller base models can be competitive via efficient attention patterns.
  - **DeepSeek / Qwen**: Entered the top tier in 2023–2024 with highly optimized training data curation and mix-of-Experts architectures.
  - **Mixtral-8x7B → Mixtral-8x22B (2025)**: MoE scaling showed that total parameters can increase while keeping per-expert sizes constant, improving compute efficiency.
- **2025–2026 MoE tiering**: total parameters keep climbing (DeepSeek V3 671B, Qwen3-235B) while *activated* parameters stay modest (37B / 22B) — growth now lives in routing, not dense width.
- **2026 frontier**: flagship proprietary models no longer disclose parameter counts; the public record shows “~” and growth shifts to context and inference-time compute.

<!-- Performance Benchmark Infographic -->
## Benchmark Performance Over Time

<div class="chart-area"><canvas id="benchmark-performance-chart" role="img" aria-label="Line chart of benchmark scores over time"></canvas></div>
## Benchmark trajectory detail (approximate, as reported)
<div class="tablewrap">
| Year | MMLU | MATH | HumanEval | Representative milestone | Note |
|---|---|---|---|---|---|
| 2019 | ~68 | ~45 | ~28 | BERT / GPT-2 | pre-scale era |
| 2020 | ~71 | ~48 | ~31 | GPT-3 (175B) | few-shot emergence |
| 2021 | ~75 | ~52 | ~35 | GPT-3.5 / LLaMA-1 | instruction tuning begins |
| 2022 | ~80 | ~56 | ~40 | ChatGPT / InstructGPT | RLHF alignment |
| 2023 | ~84 | ~62 | ~45 | GPT-4 / Claude 3 / LLaMA 2 | frontier closed+open |
| 2024 | ~89 | ~68 | ~52 | GPT-4o / Claude 3.5 / LLaMA 3.1 | multimodal + long context |
| 2025 | ~93 | ~74 | ~58 | DeepSeek V3 / Qwen3 / Claude 4 | MoE tiering |
| 2026 | ~95 | ~80 | ~65 | frontier (parameters undisclosed) | estimate; growth shifts to reasoning/inference-time compute |</div>

**Notes on benchmark scores:** Scores are approximate and sourced from published technical reports; the 2026 column is an extrapolation, not a reported figure. Many top models (GPT-4, Claude 3 Opus) have undisclosed performance data; values shown are estimates based on third-party evaluations.

<div class="info-bar alert-approximate">~ Benchmark scores are approximate or estimated. GPT-4o's exact score is undisclosed by OpenAI.</div>

## Capability trajectories beyond single benchmarks (Epoch Capabilities Index)

Single-benchmark tables like the one above saturate and get cherry-picked; the cross-model answer
now lives in a fitted latent scale. Epoch AI's **Epoch Capabilities Index (ECI)** fits one
"general capability" score per model from 50+ benchmarks by Item Response Theory under a Bayesian
model (updated Nov 2026: MCMC/NUTS, 4 chains, posterior means with 90% credible intervals). The
scale is anchored by convention — Claude 3.5 Sonnet = 130, GPT-5 = 150 — so only *differences*
carry information (≈20 ECI points ≈ that anchor step).

Key dated readings (all from the Epoch CSV via the canonical
[disruptive topic 31](../disruptive/index.html#deepdive-31-epoch-capabilities-index) chapter,
fetched for that chapter):

| Reading | Value | Source & date |
|---|---|---|
| Top entry (Dec 2026) | GPT-Ada (OpenAI) ECI 177.3, 90% CI 172.6–182.7 | Epoch CSV, 2026-12-21 |
| Top is a statistical tie | ranks 1–3 (arguably to 6) have overlapping 90% intervals — ECI cannot separate them | Epoch CSV, 2026-12-21 |
| 2026 frontier progress rate | +17.6 ECI points in 2026 (≈4/quarter) | AI Workshop calculation from Epoch data, 2026-12-16 |
| Open-weights gap | best open entry Kimi K3.1 Pro 161.1 vs GPT-Ada 177.3 ≈ 16 points (≈80% of the anchor step) | Epoch CSV, Dec 2026 |

The methodological point matters more than the leaderboard: when the top few models are a
statistical tie on general capability, price, speed, tooling and data policy decide adoption —
exactly the "2026 frontier: counts no longer published" row above. The full IRT derivation,
benchmark-inclusion criteria, and the rest of the December 2026 leaderboard live in the canonical
[disruptive topic 31](../disruptive/index.html#deepdive-31-epoch-capabilities-index) chapter;
this page does not restate them.

## Context-window growth (publicly documented)

The Context column of the parameter table above understates how fast the window grew, because
2026 frontier windows are vendor-reported and often tiered by price. Documented anchors:

| Model / family | Context | Source |
|---|---|---|
| GPT-3 (2020) | 2,048 tokens | paper, [arXiv:2005.14165](https://arxiv.org/abs/2005.14165) |
| LLaMA 2 (2023) | 4K | technical report, [arXiv:2307.09288](https://arxiv.org/abs/2307.09288) |
| LLaMA 3.1 (2024) | 128K | Meta report (as tabulated above) |
| Hunyuan-Large (2024) | 256K | [arXiv:2411.02265](https://arxiv.org/abs/2411.02265) |
| 2026 frontier proprietary | tiered by price/offer; `[not-checked]` per vendor page | — |

Context growth is a memory-system story as much as a model story: KV cache per token × window ×
concurrency is what actually has to fit in HBM (see the
[hardware co-evolution chapter](#hardware-coevolution) and
[evolution Ch. 3](../evolution/index.html)).

<div class="takeaways"><strong>Takeaways — Chapter 2: Evolution</strong>- Parameter growth slowed as training compute, data quality, and inference cost became the binding constraints.- Architectures converged on decoder-only transformers with RMSNorm, rotary embeddings, and grouped-query attention.- Benchmarks saturate quickly; capability claims need harness, data, and contamination caveats.- Cross-model capability is now measured on fitted latent scales (ECI), where the top few models can be a statistical tie — price/speed/tooling decide, not the headline score.- Context windows grew 2K→4K→128K→256K+ across 2020–2024 on documented anchors; 2026 frontier windows are vendor-tiered and not independently checked here.</div>
