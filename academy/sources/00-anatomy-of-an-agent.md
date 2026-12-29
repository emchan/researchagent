# Anatomy of an agent viewed from each level

The main focus of the Academy is the **anatomy of an agent** — and the way an agent is
actually built is a stack of layers: an **agent** (loop, tools, memory) running on an
**LLM** (tokens, attention, context), running on **software** (kernels, serving stacks,
KV caches), running on **hardware** (GPUs, memory hierarchies, interconnects), running on
**silicon** (transistors, systolic arrays, HBM). Every layer buys speed, quality, or cost
by pushing work down a layer or pulling it up. This chapter is the map for the whole
Academy: each following chapter zooms into one level, and each level's section here ends
with a **cross-layer insight** — the same idea seen from two levels at once.

> **Interactive figure:** [Anatomy of an agent — interactive figure](anatomy-of-an-agent-figure.html) — a clickable five-level stack (agent loop → LLM → software → hardware → silicon) with a detail panel and a cross-layer walkthrough (follow a token down / a weight up).

<div class="fig-embed"><div class="fig-embed-bar"><span>Anatomy of an agent — interactive figure (embedded)</span><a href="anatomy-of-an-agent-figure.html" target="_blank" rel="noopener">Open full screen ↗</a></div><iframe src="anatomy-of-an-agent-figure.html" title="Anatomy of an agent — interactive figure" loading="lazy"></iframe></div>

## 1. The agent layer (the loop)

An agent is a loop, not a model: **perceive → plan → act → verify → repeat**. The loop
reads a context window (its "working memory"), calls tools (search, code execution, file
edits), observes results, and decides the next step. Everything distinctive about an agent
— planning, tool use, self-correction — is *software around* the model, plus the model's
ability to fill the next context window well.

- Worked example: a coding agent fixing a bug = read files (perceive), propose a patch
  (plan), run tests (act/verify), read failures (perceive again). The loop terminates on a
  verification signal, not on a feeling.
- Anatomy term: **agent scaffold** (or harness) = the code that owns the loop, the tool
  schemas, the context budget, and the stop conditions.

**Cross-layer insight:** the agent's context window is a *memory hierarchy* problem. The
loop's "working memory" is the LLM's KV cache; eviction/summarization is a cache-replacement
policy; tool outputs are DMA into that cache. See Ch. 5 (LLMs) and Ch. 9 (networking).

## 2. The LLM layer (tokens, attention, context)

The LLM turns a token sequence into a next-token distribution. Attention is a weighted
gather over prior tokens' key/value vectors; the **KV cache** stores those vectors so
decoding does not recompute them. Context length, batching, and quantization are the knobs
that decide how many agents' loops can run at once and how fast each token costs.

- Worked example: prefill (process the prompt in one parallel pass) vs decode (one token at
  a time) — the same matrix multiply shapes, two different bottlenecks (compute vs memory
  bandwidth). See Ch. 9 (prefill/decode disaggregation).
- Anatomy term: **context = memory**; prompt engineering is memory management.

**Cross-layer insight:** attention's quadratic gather is exactly the "all-to-all /
allgather" communication pattern when it spans devices (tensor parallelism, MoE dispatch).
The communication pattern of a layer equals its parallelism pattern. See Ch. 2 and Ch. 9.

## 3. The software layer (kernels, serving, verification)

Below the model is the software that makes tokens cheap: fused kernels (GEMM, attention,
normalization), serving stacks (continuous batching, paged KV), compilers/DSLs (Triton-class),
and formal verification of the tensor programs themselves. Software is where abstraction
meets cost: a bad kernel or a bad batch policy multiplies every token's price.

- Worked example: flash-attention fuses softmax(QK^T)V so the score matrix never lands in
  HBM — a software decision that changes a hardware bottleneck. See `hwaccel`.
- Anatomy term: **kernel family** = one mathematical shape (GEMM, matvec, reduction) with
  per-backend implementations. See the Kernel Academy track.

**Cross-layer insight:** every software abstraction here is a *cache hierarchy in disguise*
(register file → SRAM → HBM → DRAM → disk), and the same hierarchy appears again in silicon
(Ch. 1, Ch. 6). Work moves to the level with the cheapest bandwidth-per-watt.

## 4. The hardware layer (GPUs, memory, interconnect)

Hardware executes the kernels: SMs with tensor cores, SRAM hierarchies (register file,
shared/L2), HBM for capacity, NVLink/PCIe/InfiniBand for scale-up/scale-out, NICs and
collectives engines for communication. The hardware layer decides which parallelism is
cheap: tensor parallel wants fast all-reduce; expert parallel wants all-to-all; pipeline
parallel wants point-to-point.

- Worked example: an all-reduce over 8 GPUs is a ring of point-to-point links doing
  reduce-scatter + all-gather — communication volume per GPU is ~2(N-1)/N of the payload.
  See Ch. 9 (collectives) and `hwaccel` (NCCL/RCCL findings).
- Anatomy term: **fabric** = the interconnect topology (ring, mesh, rail-optimized) that
  collectives run on.

**Cross-layer insight:** coherence and ordering semantics (what a "write" means across
devices) are the same question at three levels: CPU cache coherence (Ch. 1), one-sided
RDMA put/get (Ch. 9), and silicon memory ordering models (Ch. 6). Messaging vs memory
semantics is the same axis everywhere.

## 5. The silicon layer (transistors to systolic arrays)

At the bottom, silicon: transistors as switches, SRAM cells as cache, systolic arrays as
matrix engines, HBM stacks as capacity, packaging/chiplets as the unit of scaling. Silicon
sets the physical budget — watts, die area, bandwidth-per-dollar — that every layer above
spends against.

- Worked example: a systolic array holds activations streaming across an array of
  multiply-accumulate units so weights stay resident in local SRAM — silicon choosing to
  move *data* instead of *instructions*. See `aihw`, Ch. 2.
- Anatomy term: **roofline** = compute bound vs memory bound; the same diagram explains a
  kernel, a GPU, and a whole datacenter tier.

**Cross-layer insight:** the agent loop's "verify" step is the software mirror of silicon's
error-correcting codes and RAS (reliability/availability/serviceability) features: redundancy
and checks at every level, because every level fails (transient faults from Ch. 1 up to
hallucinated tool calls).

## Putting the anatomy together (cross-layer walkthrough)

Follow one token through the anatomy: the **agent** loop writes a prompt (context budget);
the **LLM** layer prefill-parallelizes it into attention over KV cache; the **SW** layer
fuses that into kernels and batches it; the **HW** layer schedules it across SMs and links;
the **silicon** layer executes it as multiply-accumulates in SRAM/HBM. Now follow one
*byte* of a weight upward: it lives in HBM (silicon), is paged by the serving stack (SW),
is gathered by attention (LLM), and becomes a tool call the agent verifies (agent). Each
arrow across levels is a **cross-layer insight**: the same constraint (bandwidth, capacity,
redundancy, locality) re-expressed in each layer's vocabulary.

## Check yourself

1. Name the five levels of the agent stack from this chapter. Which subproject(s) study each?
2. Why is "context window" a memory-hierarchy term rather than a model-size term?
3. Which collective pattern matches tensor parallelism, and which matches MoE dispatch? Why?
4. Give one example of the same constraint appearing at two different levels (e.g. caching).

## Project references

- [researchagent root](../../index.html) — the stack map and subproject boundaries.
- [academy Ch. 2 (parallelism/GPUs)](02-parallelism-and-gpus.md) · [Ch. 5 (LLMs)](05-llms.md) · [Ch. 6 (kernels/systems)](06-kernels-and-systems.md) · [Ch. 9 (networking/collectives)](09-networking-and-collectives.md)
- Primary sources for the layer analogies: Vaswani et al., *Attention Is All You Need* (arXiv:1706.03762); Shoeybi et al., *Megatron-LM* (arXiv:1909.08053); Pope et al., *Efficiently Scaling Transformer Inference* (arXiv:2211.05102); NVIDIA/AMD/Intel architecture whitepapers as cited in `aihw` and `hwaccel`.
