# The Epoch Capabilities Index (ECI): one general-capability scale stitched from 50+ benchmarks

**Problem statement.** Every lab cherry-picks the benchmarks its model wins, and every benchmark saturates within 1–3 years, so "which model is better, and by how much, versus two years ago?" had no common answer. Epoch AI's **Epoch Capabilities Index (ECI)** answers it with one latent "general capability" score per model, fitted jointly from 50+ benchmarks by Item Response Theory (IRT) under a Bayesian model — the same machinery educational testing uses to compare students who sat different exams. This chapter records the method, the December 2026 leaderboard from Epoch's own CSV, the open-weights gap, and the caveats that travel with the number.

## How it works (mechanism, quantified)

**The IRT model.** Each model *m* has a latent capability C_m (its ECI); each benchmark *b* has a difficulty D_b (internally the "EDI") and a slope α_b. Expected performance is a logistic curve:

performance(m,b) = σ(α_b · [C_m − D_b]) = 1 / (1 + e^(−α_b·[C_m − D_b]))

A model scoring 50% has capability equal to the benchmark's difficulty; the slope says how fast scores separate near that point (steep slope = fewer ECI points needed to move the percentage). All parameters are fit **simultaneously** — capabilities, difficulties, slopes, and per-benchmark noise — so a hard new benchmark recalibrates the whole scale rather than patching one model's row.

**The statistical update (Nov 2026).** Epoch replaced its frequentist least-squares + bootstrap fit with a Bayesian model (MCMC, NUTS in PyMC, 4 chains): beta likelihood for scores in (0,1) (observed scores clipped to [0.001, 0.999]), per-benchmark learned noise, hierarchical priors, and posterior distributions instead of point estimates. ECI is reported as the posterior mean with a 90% credible interval (5th–95th percentile), and — the real payoff — the joint posterior gives **P(model A is more capable than model B)** directly, which the old bootstrap could not justify in this small-data regime.

**Scale anchors and normalization.** Scores are rescaled per benchmark so random guessing maps to 0 and the ceiling maps to 1 (e.g. FrontierMath v1's measured 43% error rate on Tiers 1–3 rescales its maximum). The scale itself is anchored by convention: **Claude 3.5 Sonnet = 130, GPT-5 = 150**. Epoch is explicit that absolute values are meaningless — only *differences* between models carry information (≈20 points ≈ the Claude 3.5 Sonnet → GPT-5 capability step). A model enters the fit only with at least four benchmark scores between 0.1 and 0.9 after normalization; where a model has several versions, its best score per benchmark is kept. Included benchmarks must be diverse, economically valuable, unsaturated and widely used, scored 0–1 (Elo leaderboards are excluded); scores come from Epoch-administered runs, benchmark creators, and developer reports (model cards) alike.

## Current state (December 2026, from Epoch's CSV)

From `epoch.ai/data/eci_scores.csv` (fetched for this chapter; 237+ models):

| Rank | Model | Org | ECI | 90% CI | Date |
|---|---|---|---|---|---|
| 1 | GPT-Ada | OpenAI | 177.3 | 172.6–182.7 | 2026-12-21 |
| 2 | Claude Opus 5.6 | Anthropic | 174.7 | 170.0–180.2 | 2026-12-21 |
| 3 | GPT-6.3 Astra | OpenAI | 174.7 | 170.5–179.2 | 2026-12-11 |
| 4 | Claude Fable 5.2 | Anthropic | 172.1 | 168.6–175.9 | 2026-11-09 |
| 5 | GPT-6.2 Astra | OpenAI | 171.0 | 167.8–174.7 | 2026-11-17 |
| 6 | Gemini 4 Neon | Google DeepMind | 170.9 | 167.6–174.6 | 2026-11-18 |

**The top is a statistical tie.** The 90% intervals of ranks 1–3 (and arguably to rank 6) overlap pairwise, so ECI cannot distinguish the top few models on general capability — price, speed, tooling and data policy are the deciding factors there, exactly as Epoch's Bayesian framing now lets you quantify ("probability A > B" rather than a forced ranking).

**Rate of progress.** The best model gained **+17.6 ECI points in 2026** (≈4 points/quarter; AI Workshop's calculation from Epoch data, Dec 16 2026, topped then by GPT-6.3 Astra at 174.9). GPT-Ada's Dec 21 entry extends that trajectory.

**The open-weights gap.** The best open-weight entry is Kimi K3.1 Pro (Moonshot, restricted use) at **161.1**, followed by Tencent Hy4 (160.3) and the best *unrestricted* entry, DeepSeek V4.1 Flash 1017 at **158.8** — a gap of roughly **16 points** (≈80% of the Sonnet-130→GPT-5-150 anchor step) behind GPT-Ada. Mistral 5 Flash Preview (160.1) is the strongest European open entry. The gap is real but narrower than the headline suggests: ranks ~25–35 are mixed open/closed.

## Key players / vendors

| Player | Role | Evidence |
|---|---|---|
| Epoch AI | Owns and publishes ECI (independent product; methodology paper with Google DeepMind AGI Safety researchers) | epoch.ai/eci documentation |
| Model labs (OpenAI, Anthropic, Google, Meta, Moonshot, DeepSeek…) | Supply benchmark scores (administered + reported) | CSV org/accessibility fields |
| Benchmark creators | Supply difficulty/slope signal via their benchmarks | Included-benchmarks list |

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| Top ECI (Dec 2026) | GPT-Ada 177.25 [172.55, 182.73] | Epoch CSV, 2026-12-21 |
| Anchor points | Claude 3.5 Sonnet = 130; GPT-5 = 150 | ECI FAQ / methodology read-across |
| 2026 frontier gain | +17.6 points (≈4/quarter) | AI Workshop calc., Dec 16 2026 |
| Best open weights | Kimi K3.1 Pro 161.08; best unrestricted DeepSeek V4.1 Flash 1017 158.75 | Epoch CSV |
| Frontier → open gap | ≈16 points | Epoch CSV (this chapter's calc.) |
| Model count | 237+ scored models (289 configurations per BenchLeader capture, Dec 27) | Epoch CSV; BenchLeader |

## Gaps and caveats (read before quoting an ECI)

- **One latent dimension.** ECI assumes a single general capability; highly specialized models score low despite domain strength (Epoch's own FAQ warning). Domain sub-indices exist but the headline is a projection.
- **Selection and reporting bias.** Scores mix Epoch-run, creator-run and developer-reported results; a lab can still choose *which* benchmarks to report, and the fit cannot see unreported ones.
- **Anchors are conventions.** 130/150 are definitions, not measurements; cross-year "points" are meaningful only because the anchors freeze the scale.
- **Inclusion rule sensitivity.** The ≥4-scores-in-(0.1,0.9) rule (stated as 0.05–0.95 on the data page, 0.1–0.9 on the methodology page) keeps saturated-only models out of the fit — good — but small roster changes move intervals.
- **Contamination is invisible to IRT.** A benchmark a model was trained on inflates its apparent capability identically to genuine skill; ECI weights by difficulty/slope, not by contamination risk.

## Takeaways

- ECI is the best public answer to "how much better than last year, on one scale?" — saturations are handled by construction (new hard benchmarks extend the scale instead of replacing it).
- Treat the top of the leaderboard as a **tie band**, not a ranking: with overlapping 90% intervals, P(A>B) from the Bayesian posterior is the honest comparison, and price/latency/tooling decide among the tied.
- For this repo: ECI is the capability telemetry layer under `llm`'s model-trend chapters and `agentomics`' cost-per-solved-task (capability per dollar needs a capability unit — ECI differences are that unit); Epoch AI remains on the disruptive source watchlist for exactly this tracking role.

## Cross-links

- `llm` chapters 1–3: model mechanisms and evolution that ECI compresses into one number per model.
- `agentomics` cost-per-solved-task: ECI differences as the capability term in unit economics (pin substrate first — agentic ch. 42).
- `disruptive` source watchlist: Epoch AI standing watch (training-compute trends, cost curves).

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Epoch Capabilities Index hub — https://epoch.ai/eci | vendor | index definition, views (time/compute/leaderboard/domain) |
| 2 | ECI methodology (IRT + Bayesian) — https://epoch.ai/data/eci-documentation/methodology | vendor | logistic model, beta likelihood, inclusion rule |
| 3 | ECI overview + FAQ — https://epoch.ai/data/eci-documentation | vendor | anchors, specialization caveat, benchmark selection principles |
| 4 | Included benchmarks / preprocessing — https://epoch.ai/data/eci-documentation/data | vendor | 0–1 rescaling, random-guessing and error-rate normalization |
| 5 | "Updating the ECI methodology to use a Bayesian model" (2026-11-04) — https://epoch.ai/publications/eci-bayesian-methodology | vendor | MCMC fit, credible intervals, P(A>B) |
| 6 | "Epoch's Capabilities Index stitches together benchmarks…" (2025-11-06) — https://epoch.ai/data-insights/interpreting-eci | vendor | saturation problem (1–3 years) motivating ECI |
| 7 | A Rosetta Stone for AI Benchmarks (arXiv 2512.00193) — https://arxiv.org/abs/2512.00193 | paper | methodology paper (Google DeepMind funded) |
| 8 | ECI scores CSV — https://epoch.ai/data/eci_scores.csv | data | Dec 2026 leaderboard + CIs quoted here |
| 9 | AI Workshop: "How Fast Is AI Improving?" (2026-12-16) — https://ai.blocksize.hr/blog/en/epoch-capabilities-index-ai-progress-2026 | analyst | +17.6 points in 2026; top-three tie analysis |
| 10 | FutureAI: "Epoch AI's Data for December 2026" (2026-12-25) — https://future-ainews.com/article/epoch-ai-data-december-2026 | press | top-10 table cross-check |
| 11 | Agitracker read-across of Bayesian update (2026-11-12) — https://agitracker.io/blog/epoch-eci-bayesian-ranking-probabilities | analyst | old-vs-new fit table; anchor conventions |
| 12 | Huegerich decomposition of ECI (2026-11-17) — https://hugetim.github.io/posts/eci-models/index.html | analyst | independent math walkthrough |
| 13 | BenchLeader ECI capture (2026-12-27) — https://www.benchleader.com/benchmarks/epoch_eci | aggregator | 289-configuration count |
