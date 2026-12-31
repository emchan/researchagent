# 6. Kernels and systems: where the math meets the hardware

## The one-sentence idea

A **kernel** is one concrete piece of GPU work — a matmul, an attention block, a
normalization — written to run fast on real hardware; and almost every kernel's speed is
decided by a single question: is it starved of *arithmetic* to do, or of *data* to feed on?

## Compute-bound vs memory-bound: the kitchen analogy

Picture a chef (compute) and food deliveries (memory). If the chef chops faster than
deliveries arrive, the kitchen is **memory-bound**: the only fix is faster or better-timed
deliveries (bandwidth, caching, data reuse). If deliveries pile up while the chef is the
bottleneck, it is **compute-bound**: faster chopping (more arithmetic units, lower
precision) is the fix. Optimizing the wrong side wastes everything — this is the single
most useful diagnostic in this Academy:

- **Big matmuls** (training, prefill): compute-bound. The same weights are reused for many
  data rows, so arithmetic per byte fetched is high.
- **One-token decoding** (Chapter 5): memory-bound. Each token must stream the entire
  weight matrix through the GPU to be used once — arithmetic per byte is tiny. Hence
  quantization (smaller weights) speeds decoding almost directly.
- **Elementwise ops** (add, scale, activations): almost always memory-bound.
- **Attention:** shifts between regimes with sequence length and batch size — which is why
  the Kernel Academy gives it three separate sections.

## The optimizer's toolbox, in plain words

![Operator fusion reduces memory round-trips](../assets/fig-systems-fusion.svg)

- **Tiling:** cut the work into chunks sized to fit fast on-chip memory, so each byte
  fetched from main memory is reused many times before eviction.
- **Fusion:** merge several small operations into one kernel pass, avoiding round-trips
  to memory between them (the classic example: attention done as one fused kernel instead
  of materializing huge intermediate matrices).
- **Precision choice:** BF16/FP16/INT8 (Chapter 3) shrink both bytes moved and arithmetic
  cost; tensor cores make the arithmetic side nearly free at those formats.
- **Parallelism layout:** assign work so neighboring threads touch neighboring addresses
  (coalescing, Chapter 2) and enough warps are resident to hide latency (occupancy).

## Bigger than one chip: systems vocabulary

Frontier training and serving span many accelerators, split three ways that combine
freely: **data parallel** (same model, different data shards, periodically averaged),
**tensor parallel** (each matmul sliced across devices), and **pipeline parallel**
(different layers on different devices, work flowing like an assembly line). Inference
systems add scheduling concerns — batching many users' decodes together, [KV](../llm/index.html)-cache paging
(Chapter 5) — and the interconnect and memory hierarchy (Chapter 1, scaled up) decide how
much of the theoretical speed survives contact with reality. This is the home territory
of [`aihw`](../aihw/index.html), [`hwaccel`](../hwaccel/index.html), and
[`agentic-ecosystem`](../agentic-ecosystem/index.html).

## The capstone: the Kernel Academy track

Everything above converges in this subproject's **Kernel Academy track** (Chapter 98):
24 kernel families — [GEMM](../hwaccel/docs/kernels.html), attention in its three regimes, norms, quantization, collectives,
optimizers, and the Linux acceleration framework — each explained from first principles,
with a concept diagram, a plain reference implementation, its substitutes, and its
compute/memory-bound character. Read Chapters 1–5 first; the track assumes them.

**Check yourself**

1. A kernel's profiling shows the arithmetic units idle 70% of the time waiting on memory.
   Compute-bound or memory-bound, and name one fix for each side.
2. Why does fusing two elementwise passes into one kernel usually help even though the
   arithmetic count is unchanged?
3. In a 70B-parameter BF16 model served one token at a time, roughly how many gigabytes
   of weights must stream past the GPU per token? Connect this to Chapter 3's arithmetic.

**Go deeper in researchagent:** [`hwaccel`](../hwaccel/index.html) is the working kernel
catalog this track teaches toward; [`tensorverify`](../tensorverify/index.html) verifies
kernel outputs exactly; [`disruptive`](../disruptive/index.html) tracks what changes next.

<div class="takeaways"><strong>Takeaways — Ch 6</strong>
<ul>
<li>The first kernel diagnosis is whether it is compute-bound by arithmetic or memory-bound by data supply.</li>
<li>Big matmuls tend to be compute-bound, while one-token decoding and elementwise operations tend to be memory-bound.</li>
<li>Tiling, fusion, lower precision, and good parallelism layout reduce wasted memory traffic and latency.</li>
<li>Large systems combine data, tensor, and pipeline parallelism, with serving adding batching and KV-cache management.</li>
</ul></div>
