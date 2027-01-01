# Levers: what would have to change to move the price

Every number in this report is a *multiplier on an operator's bill*. This chapter
collects the levers behind those multipliers in one place — for each: what changes,
by how much (reported figures only), what breaks, and where the total-cost impact
is tracked. The structural capacity levers live with their mechanics in ch. 07; the
unit-price multipliers live in ch. 06. Interactive context for the hardware-side
levers is in the two scatter infographics —
[AI accelerators: speed vs capacity](infographics.html) and
[CPUs: density vs speed](infographics.html) — and fleet totals recompute in the
[TCO calculator](tco-calculator.html).

![Price multipliers versus standard-tier input price: cache read 0.025–0.1×, spot capacity 0.09–0.4×, batch 0.5×, standard input 1× baseline, priority 2×, long-context input 5×; reported prices fetched December 2026](../assets/fig-lever-multipliers.svg)

## 8.1 The multiplier table

| Lever | What changes | By how much (reported) | What breaks |
|---|---|---|---|
| Cache-hit routing | Stable prefixes (same system prompt + repo context) price reads at the cache tier | 0.025–0.1× of standard input [1] | Any prefix edit invalidates downstream entries; cache keys must match the provider's TTL rules |
| Batch / async submission | Deferred execution tier, standard across providers | 0.5× (derived from published batch rows) [1] | Latency windows (hours, not seconds); unsuitable for interactive agent loops |
| Spot / preemptible capacity | Commodity spare capacity for snapshot-resumable agents | 60–91% off on-demand (AWS/GCP/Azure) [2] | Eviction risk — needs checkpoint/resume, not usable for stateful long runs without it |
| Priority tier | Paid lane for latency-sensitive work | ~2× standard input [1] | Raises the floor of every task's cost; only worth it where latency is the product |
| Context re-tiering | Long prompts cross the long-context price band | long-prompt input priced up to 5× on one provider's >100K tier [1] | Truncation or summarization can change task outcomes; measure before cutting |
| Model routing | Easy tasks to cheap tiers, hard tasks to frontier tiers | output-price spread of ~8× across tiers in the fetched matrix [3] | Misclassification sends hard tasks to models that fail them twice — the retry tax (ch. 03) |
| CPU density | More cores per socket → more sandboxes per dollar | E-core classes at 192–288 cores/socket reported [2] | E-core parts trade per-core clock; compile/tail-bound work prefers performance cores |
| Precision | FP8/FP4 paths raise throughput per dollar | throughput-per-dollar gain, magnitude `[not-checked]` [4] | Accuracy drift per workload; must be re-validated per model |
| Accelerator capacity vs memory | Larger memory per device → fewer devices per workload | conditional hypothesis `[not-checked]` [4] | Capacity does not equal repository-analysis speed (see ch. 07 and the accelerator infographics) |
| Idle / warm pools | Pause instead of destroy; keep tails warm | tail-latency insurance at the cost of idle hours [2] | Idle is the largest waste line in agent fleets when utilization is low |
| Power / PUE | Facility-level multiplier on every compute dollar | tracked at fleet level in [agentic-ecosystem](../agentic-ecosystem/index.html) | Out of scope for unit pricing; links, not restated, per the canonical-home rule |

## 8.2 Applying the levers in order

The cheap, structural multipliers come first because they do not change the
workload: route stable prefixes to cache pricing (ch. 06), submit non-interactive
batches at the deferred tier (ch. 06), and move snapshot-resumable agent fleets to
spot capacity with checkpoint/resume (ch. 07). Only then do workload-changing
levers enter: context discipline (ch. 06), model routing (ch. 03's cost per solved
task), precision, and hardware-side capacity (the infographics above). Each step is
measurable against the same denominator — cost per solved task (ch. 03) — so the
lever stack can be A/B tested rather than asserted.

## 8.3 What is conditional, not claimed

Quantization gains, speculative-decoding gains, accelerator-memory-to-unit-count
trade-offs, and KV-cache reuse across patch iterations are **conditional
hypotheses**: the direction is argued in [llm](../llm/index.html),
[aihw](../aihw/index.html), and [hwaccel](../hwaccel/index.html), but the magnitude
is workload-specific and `[not-checked]` here. They are listed with the label
*subject to benchmarking* — never as achieved savings.

## References

- [1] Provider pricing pages as fetched 2026-12-22/29 — cache, batch, priority,
  and context tiers tabulated in ch. 06 (OpenAI, Anthropic, Google rows; per-row
  fetch dates in ch. 06).
- [2] Spot/preemptible discounts and CPU-density specs: ch. 07 (AWS/GCP/Azure
  spot rows, reported E-core/EPYC/Graviton core counts; fetched December 2026).
- [3] Output-price spread across tiers: ch. 03 §3.2 (fetched price matrix).
- [4] Precision and capacity levers: mechanism only — magnitudes `[not-checked]`
  pending representative benchmarks (open problem, ch. 07 §7.4 and
  ../BACKLOG.md).
