# Agentomics — scope and map

Agentomics is the economics of *running* agent fleets: what a fleet costs to operate beyond the
token bill, how cost-per-solved-task is computed and compared across providers, and how provider
pricing shapes fleet design. It is the cost/economics lens that cuts across the report rather than
a single hardware or model story.

What lives here:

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
