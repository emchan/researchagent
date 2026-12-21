# Chapter 2 — Compute evolution: CPUs, GPUs, accelerators

## What today's architectures constrain

The compute layer is where every other layer's preconditions land: matrix engines set the ceiling
on throughput per watt, cache/memory hierarchies set the achievable bandwidth, and the ISA sets
what is expressible. The canonical inventories live in [`hwaccel`](../../hwaccel/README.md)
(23 kernel families × 14 backends) and [`isagent`](../../isagent/README.md) (per-ISA warp/
matrix semantics); the hardware taxonomy lives in [`aihw`](../../aihw/README.md).

Observable today (`verified`):

- **Matrix engines are the growth axis.** Systolic arrays / tensor cores now dominate accelerator
  die area; general-purpose cores shrink to orchestration + data preparation roles. Scaling laws
  for loss-vs-compute ([Kaplan et al., arXiv:2001.08361](https://arxiv.org/abs/2001.08361)) and
  data-vs-params ([Hoffmann et al., arXiv:2203.15556](https://arxiv.org/abs/2203.15556)) made
  FLOPs-per-watt the organizing metric for accelerator roadmaps.
- **Kernel generation is becoming a software layer.** Triton-class DSLs and vendor kernel libraries
  decouple kernels from ISA details; this is a precondition for *any* future accelerator to reach
  software viability quickly.
- **Chiplets and reticle limits.** Reticle-size limits and yield economics push multi-die
  packages; the interconnect between dies becomes part of the compute layer (see Ch. 4).

## Preconditions that must be true for compute evolution paths

| Path (from disruptive) | Preconditions (what must be true) | Status |
|---|---|---|
| Continued accelerator scaling | Node yield + packaging economics hold; HBM supply grows; power envelope per rack rises ~2×/gen | announced |
| Near-/in-memory compute | Memory vendors ship logic-in-DRAM or HBM-logic stacks; compilers expose it | speculative |
| ISA convergence for AI | At least two non-CUDA ISAs reach parity of tooling (compiler, profiler, math libs) | announced |
| CPU role shift | Orchestration/data-prep workloads stay a meaningful fraction of cost | verified |

## Co-optimization opportunities at this layer

- **Kernel generation ↔ ISA evolution**: a portable kernel generator (Triton/Mojo-class) lowers
  the switching cost between ISAs, which is itself a precondition for multi-vendor accelerators
  to compete (see Ch. 6).
- **Quantization ↔ numerics**: quantized kernels (INT8/FP8/FP4) change which ISA extensions are
  worth adding; `tensorverify` defines what "correct" means for each (see
  [tensorverify](../../tensorverify/README.md)).

## References

- Kaplan et al., *Scaling Laws for Neural Language Models* — https://arxiv.org/abs/2001.08361
- Hoffmann et al., *Training Compute-Optimal LLMs (Chinchilla)* — https://arxiv.org/abs/2203.15556
- Megatron-LM (tensor parallelism) — https://arxiv.org/abs/1909.08053
- FlashAttention (memory-bound attention made compute-bound) — https://arxiv.org/abs/2205.14135
- Kernel/backend inventory: [hwaccel](../../hwaccel/README.md)
- ISA semantics: [isagent](../../isagent/README.md)