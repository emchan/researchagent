# Chapter 5 — Applications & agent-layer evolution

## What today's architectures constrain

The application layer is where value is captured and where tolerance for infrastructure change is
lowest. Agent runtimes, agentic capacity (racks of small nodes — see
[`agentic-ecosystem`](../../agentic-ecosystem/README.md)), and on-device LLMs
([llama.cpp](https://github.com/ggml-org/llama.cpp), [MLX](https://github.com/ml-explore/mlx))
each impose different demands on the layers below: latency budgets, memory residency, batch shapes.

Observable today (`verified`):

- **Agentic capacity is being built as a hardware category.** Rack-scale small-node systems
  (Magic-NUC-class) are catalogued in `agentic-ecosystem`; they invert the batch-vs-latency trade
  (many small concurrent sessions vs one large batch).
- **On-device inference is real but constrained.** Quantized small models run on laptops/phones;
  the binding constraints are memory bandwidth and battery, not FLOPs.
- **Correctness is becoming a product feature.** Verified tensor kernels (`tensorverify`) and
  formal methods enter application stacks where wrong numbers are costly.

## Preconditions that must be true

| Path | Preconditions | Status |
|---|---|---|
| Agent runtimes become the dominant app shape | Tool-use reliability crosses a task-completion threshold; cost-per-task falls below human-alternative; standards for tool interfaces converge | announced |
| Agentic racks scale | Per-node cost + network shape favor many small nodes; power/land availability; orchestration software matures | announced |
| On-device LLMs normalize | NPU-class silicon in devices; quantized model quality at device size acceptable; privacy/regulatory pull | verified (device NPUs shipping) |

## Co-optimization opportunities

- **Applications ↔ compute (Ch. 2):** agent workloads are bursty and tool-bound; accelerator
  vendors that optimize for many-small-sessions (not just large batch) win this layer.
- **Applications ↔ verification (tensorverify):** app-level correctness contracts drive kernel-level
  verification requirements.

## References

- agentic ecosystem deep dive: [agentic-ecosystem](../../agentic-ecosystem/README.md)
- llama.cpp — https://github.com/ggml-org/llama.cpp
- MLX — https://github.com/ml-explore/mlx
- vLLM (serving stack) — https://github.com/vllm-project/vllm
- Application domains + benchmarks: [applications](../../applications/README.md)