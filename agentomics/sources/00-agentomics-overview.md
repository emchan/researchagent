# Agentomics — scope and map

Agentomics is the economics of *running* agent fleets: what a fleet costs to operate beyond the
token bill, how cost-per-solved-task is computed and compared across providers, and how provider
pricing shapes fleet design. It is the cost/economics lens that cuts across the report rather than
a single hardware or model story.

What lives here:

- **Tokenomics — the cross-provider price landscape.** Dated per-token prices for OpenAI,
  Anthropic, Google and this repo's own measured self-hosted baseline, plus an interactive
  log-scale price ladder (ch. 04).
- **Cache, batch, and context multipliers.** The modifiers behind the bill — cache reads
  (0.025×–0.1×), batch/async (0.5× everywhere), priority (~2×), context-length re-tiering
  (ch. 06).
- **Spot, idle, and sandbox economics.** Preemptible mechanics per cloud, committed-use
  ladders, chip-hour ownership anchors, pause-vs-warm and CPU-density levers (ch. 07).
- **Fleet economics** — the running costs of an agent fleet beyond tokens (orchestration, retries,
  isolation, storage, idle capacity). See the fleet-economics chapter below.
- **Unit economics** — cost per *solved* task, the figure that actually gets compared when vendors
  and fleets are evaluated side by side.
- **Pricing baseline** — a dated snapshot of provider API prices used as the denominator for the
  unit-economics math.
- **Scaling and capacity economics** — how fleet cost grows with load, batch, precision and
  parallelism, and where the capacity-planning breakpoints sit.

Related lenses elsewhere in the report: market sizing and deployment economics in
[agentic-ecosystem](../agentic-ecosystem/index.html), cost/latency/deployment trade-offs in
[applications](../applications/index.html), and long-run cost curves in
[disruptive](../disruptive/index.html). Hardware-side cost drivers (memory, interconnect, precision)
are covered in [aihw](../aihw/index.html) and [hwaccel](../hwaccel/index.html).
