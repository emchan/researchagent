# Chapter 5 — Applications & agent-layer evolution

## What today's architectures constrain

The application layer is where value is captured and where tolerance for infrastructure change is
lowest. Agent runtimes, agentic capacity (racks of small nodes — see
[`agentic-ecosystem`](../../agentic-ecosystem/index.html)), and on-device LLMs
([llama.cpp](https://github.com/ggml-org/llama.cpp), [MLX](https://github.com/ml-explore/mlx))
each impose different demands on the layers below: latency budgets, memory residency, batch shapes.

Observable today (`verified`):

- **Agentic capacity is being built as a hardware category.** Rack-scale small-node systems
  (Magic-NUC-class) are catalogued in `agentic-ecosystem`; they invert the batch-vs-latency trade
  (many small concurrent sessions vs one large batch). Reference rack designs A–F now exist as a
  published category with per-design power/memory/isolation budgets
  ([agentic-ecosystem Ch. 15](../../agentic-ecosystem/index.html#ch15-hbm-chart)); e.g., the
  Vera Rubin NVL144 design carries ~41.5 TB of HBM4 per rack (288 GB × 144 — planning
  arithmetic, tagged `estimate` there).
- **Agentic workloads are prefill-heavy and sandbox-bound, not decode-bound.** The workload
  anatomy (canonical table: [agentic-ecosystem Ch. 16](../../agentic-ecosystem/index.html))
  shows repository context, source documents and tool outputs inflating the input side, so every
  tool call is also a CPU/memory event on sandbox racks — "tokens per second" alone understates
  the cost of an agent session by a large, workload-dependent factor. Supply-side mirror:
  TrendForce reports server CPUs (driven by agentic + inference demand) in short supply through
  2026, with Arm-based server CPUs taking a much larger share (`reported`).
- **Agent fleets are bought on cost-per-solved-task, not accuracy.** The unit-economics formula
  and its levers (tokens/attempt, attempts/solution, solve rate, verification, escalation) live
  in [agentomics Ch. 3](../../agentomics/index.html) (canonical home); output prices differ ~8×
  across tiers within a single provider family (e.g., $0.50/M vs $40/M output — fetched
  2026-12-22/29, [agentomics Ch. 4](../../agentomics/index.html)), and cache-read pricing
  (5–25× below input) makes stable-prefix agent loops dramatically cheaper per solved task than
  stateless chat at equal benchmark scores.
- **On-device inference is real but constrained.** Quantized small models run on laptops/phones;
  the binding constraints are memory bandwidth and battery, not FLOPs. Unified-memory device
  tiers are now purchasable at 96–128 GB class (DGX Spark GB10: 128 GB unified LPDDR5X; Strix
  Halo: up to 96 GB GPU-allocatable — `reported`,
  [agentic-ecosystem Ch. 12](../../agentic-ecosystem/index.html#ch12-tiers)).
- **Correctness is becoming a product feature.** Verified tensor kernels (`tensorverify`) and
  formal methods enter application stacks where wrong numbers are costly.

## Preconditions that must be true

| Path | Preconditions | Status |
|---|---|---|
| Agent runtimes become the dominant app shape | Tool-use reliability crosses a task-completion threshold; cost-per-task falls below human-alternative; standards for tool interfaces converge | announced |
| Agentic racks scale | Per-node cost + network shape favor many small nodes; power/land availability; orchestration software matures | announced |
| On-device LLMs normalize | NPU-class silicon in devices; quantized model quality at device size acceptable; privacy/regulatory pull | verified (device NPUs shipping) |
| Cost-per-solved-task becomes the buying criterion | Grading criteria version-pinned per task class; attempts/retries and escalation costs measured per workload; isolation substrate pinned so cost comparisons are like-for-like ([agentomics Ch. 3](../../agentomics/index.html) reading order) | announced |
| KV offload tiers become a standard app-stack feature | Vendor HBM-per-device downgrades persist (supply pressure); host-DRAM/NVMe tiers priced below HBM; schedulers treat KV as a managed object (Ch. 3) | announced |

## Co-optimization opportunities

- **Applications ↔ compute (Ch. 2):** agent workloads are bursty and tool-bound; accelerator
  vendors that optimize for many-small-sessions (not just large batch) win this layer.
- **Applications ↔ verification (tensorverify):** app-level correctness contracts drive kernel-level
  verification requirements.
- **Applications ↔ memory tiering (Ch. 3):** HBM-per-device downgrades under supply pressure push
  KV caching into host DRAM/NVMe tiers by necessity rather than choice — the app layer's session
  shapes (concurrency-bound vs context-bound fleets) decide which tier gets bought
  ([agentic-ecosystem Ch. 16](../../agentic-ecosystem/index.html)).
- **Applications ↔ ecosystem economics (Ch. 6):** agent egress to tools/APIs is north-bound by
  design, so facility network imports and per-token price ladders (agentomics Ch. 4) are
  application-layer inputs, not just infrastructure facts.

## References

- agentic ecosystem deep dive: [agentic-ecosystem](../../agentic-ecosystem/index.html) — workload anatomy (Ch. 16), reference rack designs (Ch. 15), first-principles limits (Ch. 10), memory tiers (Ch. 12)
- agentomics cost-per-solved-task formula + token price matrix: [agentomics](../../agentomics/index.html) (Ch. 3–4; price fetches dated 2026-12-22/29)
- llama.cpp — https://github.com/ggml-org/llama.cpp
- MLX — https://github.com/ml-explore/mlx
- vLLM (serving stack) — https://github.com/vllm-project/vllm
- Application domains + benchmarks: [applications](../../applications/index.html)