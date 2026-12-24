# 9. Networking and collectives: how many GPUs act like one

## The one-sentence idea

One accelerator is fast; a frontier model needs *many* of them, so the real question becomes "how do they share work and results without spending all their time waiting on each other?"

## Bandwidth and latency: the pipe and the wait

Two numbers describe a connection. **Bandwidth** is how much data per second the pipe can
carry (like the width of a highway). **Latency** is how long it takes the first byte to
arrive (like the time to drive to the highway). A wide, far-away pipe moves bulk data well
but feels slow for tiny messages; a nearby narrow pipe is the opposite.

This is why distributed training cares about *both*: gradient buckets are big (bandwidth
matters), but every decoding step may need a tiny synchronization (latency matters).

| Link (illustrative) | Typical role | Character |
| --- | --- | --- |
| [PCIe](../aihw/index.html) | CPU ↔ GPU, general I/O | moderate bandwidth, higher latency than on-package links |
| [NVLink](../hwaccel/docs/collectives.html#1-the-common-collectives) / [NVSwitch](../hwaccel/docs/collectives.html#1-the-common-collectives) | GPU ↔ GPU inside a node | very high bandwidth, lower latency |
| [InfiniBand](../hwaccel/docs/collectives.html#1-the-common-collectives) / RoCE Ethernet | node ↔ node fabric | high bandwidth, fabric latency; [RDMA](../hwaccel/docs/collectives.html#1-the-common-collectives)-capable |
| Plain TCP/Ethernet | general networking | flexible, but software overhead is higher |

`[secondary]` Numbers vary by generation; treat the rows as character, not a spec sheet.

## Topologies: who can talk to whom directly

A **topology** is the shape of the connections. In one machine, GPUs may be fully connected
through an NVSwitch; across machines, nodes connect through a fabric switch. The shape
matters because a collective can be fast only if its data movement matches the wires.

![Collective operations and topology: all-reduce, all-gather, reduce-scatter, all-to-all on a small fabric](../assets/fig-collectives.svg)

## Messaging vs memory semantics

There are two ways for machines to move data:

- **Messaging (two-sided) semantics.** Both sides participate: one process calls *send*,
  the other calls *receive*. The message is matched, buffered, and delivered. This is the
  classic MPI/NCCL-style mental model — safe and explicit, but both peers must coordinate.
- **Memory (one-sided) semantics.** The initiator acts alone: a *put* writes into remote
  memory, a *get* reads it, atomics update it — often over **RDMA** (remote direct memory
  access), which lets the NIC move data without waking the remote CPU. The target does not
  post a matching receive. Libraries such as [NVSHMEM](../hwaccel/docs/collectives.html#5-who-provides-collectives)/rocSHMEM expose this model.

The difference matters: one-sided ops can lower latency and overlap communication with
compute (great for fine-grained [MoE](../hwaccel/docs/collectives.html#41-how-an-moe-layer-communicates) dispatch), but they need careful synchronization and
symmetric memory layout. Messaging is simpler to reason about; memory semantics can be
faster for irregular, data-dependent traffic.

## Collectives: the group conversations

A **collective** is an operation a *group* of ranks performs together. (A "rank" is just
one participant — usually one GPU process.) The four you will see everywhere:

| Collective | What each rank ends with | Intuition |
| --- | --- | --- |
| **All-reduce** | the reduced (e.g. summed) result over everyone's input | everyone contributes; everyone gets the combined answer |
| **All-gather** | the concatenation of everyone's input | everyone shares their piece; everyone gets the whole |
| **Reduce-scatter** | one slice of the reduced result (often called "allscatter") | combine, then split the result so each rank keeps one slice |
| **All-to-all** | a different slice from every other rank | everyone sends something different to everyone else |

(Variants: **broadcast** = one-to-many; **reduce** = many-to-one; **scatter/gather** =
one-to-many/many-to-one data distribution. "All-to-all-v" allows different sizes per peer.)

### Worked example: an all-reduce sum on 4 ranks

Imagine 4 GPUs each hold one number (a gradient shard): `[2, 5, 1, 4]`. An all-reduce
(sum) gives every GPU the total `12`. A **ring** all-reduce does this in two phases:

```python
# 4 ranks hold one value each; all-reduce (sum) gives every rank the total.
vals = [2, 5, 1, 4]          # rank 0..3
total = sum(vals)            # reduce: 2+5+1+4 = 12
result = [total] * len(vals) # all: every rank gets the same result
print(result)                # [12, 12, 12, 12]
```

Real rings pipeline this in chunks (bandwidth-optimal for large buffers), while **tree**
all-reduces cut latency for small messages. Reduce-scatter is the first half (each rank
ends with one summed chunk); all-gather is the second half (chunks exchanged so all have
the full sum). That is why reduce-scatter + all-gather = all-reduce.

### Worked example: reduce-scatter on 4 ranks

Now give every rank a *vector* of 4 chunks, not just one number:

| Rank | Chunk 0 | Chunk 1 | Chunk 2 | Chunk 3 |
| --- | --- | --- | --- | --- |
| 0 | 1 | 2 | 3 | 4 |
| 1 | 10 | 20 | 30 | 40 |
| 2 | 100 | 200 | 300 | 400 |
| 3 | 1000 | 2000 | 3000 | 4000 |

First **reduce**: sum chunk-by-chunk across ranks → `[1111, 2222, 3333, 4444]`.
Then **scatter**: rank *r* keeps only chunk *r* of that sum:

<p class="figure-label">Code: Reduce-scatter (sum): each rank keeps one summed chunk</p>
```python
# reduce-scatter (sum): every rank keeps ONE summed chunk.
#   rank 0 -> [1111]   rank 1 -> [2222]   rank 2 -> [3333]   rank 3 -> [4444]
```

That is the whole trick. Nobody ends with the full vector — each rank owns the slice it
will update (in ZeRO/FSDP training, exactly the gradient shard it must apply to its
parameter shard), so the next step can stay local. Cost check: reduce-scatter moves
`(N-1)/N · S` bytes per rank, about **half** an all-reduce (`2(N-1)/N · S`) — because
all-reduce is reduce-scatter *plus* all-gather. Pairing the two (as in ZeRO-1/2 and
FSDP gradient handling) buys the same maths for less traffic and no full-gradient
replica.

*Deeper / production:* [`hwaccel` collectives §1 (cost table)](../hwaccel/docs/collectives.html#1-the-common-collectives)
and [§2 training map (ZeRO/FSDP rows)](../hwaccel/docs/collectives.html#2-where-collectives-appear-in-training).

## How parallelism maps to collectives

| Parallelism | What is split | Collectives you pay |
| --- | --- | --- |
| **Data parallel** | same model, different data batches | all-reduce (or reduce-scatter + all-gather) of gradients |
| **Tensor parallel** | one matmul/layer sliced across devices | all-reduce / all-gather on every layer boundary (latency-critical at decode) |
| **Pipeline parallel** | layers staged across devices | point-to-point send/recv of activations between stages |
| **Expert parallel (MoE)** | different experts on different devices | all-to-all (dispatch tokens to experts, combine results back) |

A single training run usually combines several of these at once ("3D/4D parallelism").

## Tensor parallel, in one picture

> **Simple animation:** [Tensor parallelism — a simple animation](tensor-parallel-animation.html) —
> a step-through of the column-parallel → row-parallel → all-reduce pattern below, with a GPU-count
> selector and a parallelism ledger.

Tensor parallel splits a single layer's math across GPUs so they compute parts of the same
operation at once. For a transformer MLP, one common pattern is: split the first linear by
columns (each GPU computes a slice, no communication), apply the nonlinearity locally, then
split the second linear by rows and **all-reduce** the partial sums so every GPU has the
full output. Attention uses a similar split across heads. The cost: a collective inside
every layer — cheap at prefill (big matrices, bandwidth-bound) but painful at decode (tiny
per-token work, latency-bound).

### Worked example: one tensor-parallel MLP on 2 ranks

Say the first linear (+ nonlinearity) has already produced hidden units
`h = [1, 2, 3, 4]`, and the second linear computes a scalar output
`y = h₀·1 + h₁·2 + h₂·3 + h₃·4`. Split the hidden dimension by rows of the second weight:

| Rank | Owns (hidden slice) | Local partial sum |
| --- | --- | --- |
| 0 | `h₀, h₁ = 1, 2` with weights `1, 2` | `1·1 + 2·2 = 5` |
| 1 | `h₂, h₃ = 3, 4` with weights `3, 4` | `3·3 + 4·4 = 25` |

```python
# tensor-parallel row linear: partial sums, then one all-reduce.
partials = [5, 25]        # rank 0 partial, rank 1 partial (computed locally)
y = sum(partials)         # all-reduce (sum) -> 30 on BOTH ranks
print(y)                  # 30  (= 1 + 4 + 9 + 16, the unsplit result)
```

No communication was needed for the first (column-parallel) linear — each rank had the
same input rows and computed different output columns locally. The bill arrives at the
row-parallel boundary: **one all-reduce per layer** (twice per transformer layer counting
attention), on the critical path, with nothing to overlap it against at decode time.
Variants swap that all-reduce for a reduce-scatter + all-gather pair when the next layer
is column-parallel — same maths, different placement of the copies (see the
reduce-scatter example above).

*Deeper / production:* [`hwaccel` collectives §2 (tensor-parallel row)](../hwaccel/docs/collectives.html#2-where-collectives-appear-in-training)
and [§3 tensor-parallel decode](../hwaccel/docs/collectives.html#3-where-collectives-appear-in-inference).

## MoE dispatch and combine

A **Mixture-of-Experts (MoE)** layer has many "expert" feed-forward networks but routes
each token to only a few (top-k). Because experts live on different ranks, two
data-dependent all-to-all phases happen per MoE layer:

1. **Dispatch:** send each token's hidden state to the rank(s) owning its selected experts
   (all-to-all-v, because token counts per expert are uneven).
2. **Combine:** send expert outputs back to the token's origin and sum them by the routing
   weights.

![MoE dispatch and combine: tokens routed to experts across ranks, then combined back](../assets/fig-moe-dispatch.svg)

This traffic is irregular and latency-sensitive at decode, which is why systems use
specialized kernels (e.g. DeepEP-style dispatch/combine) and often prefer one-sided/memory
semantics to overlap movement with compute.

### Worked example: MoE dispatch/combine is two all-to-alls back to back

Put 8 experts on 4 ranks (2 per rank: rank 0 owns E0/E1, rank 1 owns E2/E3, rank 2 owns
E4/E5, rank 3 owns E6/E7). Routing here is top-1 for clarity — with top-k, each token is
duplicated k times in dispatch and its partial results are weighted-summed in combine.
Each rank starts with 2 tokens:

| Token | Origin rank | Chosen expert | Destination rank |
| --- | --- | --- | --- |
| a | 0 | E2 | 1 |
| b | 0 | E4 | 2 |
| c | 1 | E0 | 0 |
| d | 1 | E6 | 3 |
| e | 2 | E1 | 0 |
| f | 2 | E3 | 1 |
| g | 3 | E5 | 2 |
| h | 3 | E7 | 3 (local — no movement) |

**The all-to-all underneath dispatch.** Count tokens per (origin → destination) pair —
this matrix is the dispatch plan, and every entry is a *different* chunk (unlike
all-reduce, where everyone receives the same sum):

| Origin ↓ / Dest → | 0 | 1 | 2 | 3 |
| --- | --- | --- | --- | --- |
| 0 | 0 | 1 (a) | 1 (b) | 0 |
| 1 | 1 (c) | 0 | 0 | 1 (d) |
| 2 | 1 (e) | 1 (f) | 0 | 0 |
| 3 | 0 | 0 | 1 (g) | 1 (h, local) |

Because row counts differ (0s and 1s here; in real batches, skewed by hot experts), this
is **all-to-all-v**: ranks first exchange counts/offsets (metadata), then move
variable-size hidden states. Each rank then runs its local experts as a grouped [GEMM](../hwaccel/docs/kernels.html)
(rank 0: E0 on c, E1 on e; rank 1: E2 on a, E3 on f; …).

**Combine is the same all-to-all, reversed.** Results travel back along the transpose of
that matrix to their origin ranks, where top-k outputs are multiplied by the routing
weights and summed. Token h never leaves rank 3 in either phase. So per MoE layer:
`route → dispatch (all-to-all-v) → grouped GEMM → combine (all-to-all-v) → weighted sum`
— forward does it twice, backward more, which is why expert parallelism is the most
communication-hungry (and most imbalance-sensitive) form of parallelism in the table above.

*Deeper / production:* [`hwaccel` collectives §4.1 (how an MoE layer communicates)](../hwaccel/docs/collectives.html#41-how-an-moe-layer-communicates),
[§4.3 (why MoE collectives are harder than all-reduce)](../hwaccel/docs/collectives.html#43-why-moe-collectives-are-harder-than-all-reduce),
and the [§1 all-to-all / all-to-all-v cost rows](../hwaccel/docs/collectives.html#1-the-common-collectives).

## [KV](../llm/index.html) transfer and prefill/decode disaggregation

Chapter 5 introduced **prefill** (process the prompt, compute-bound, builds the KV cache)
and **decode** (generate one token at a time, memory-bandwidth-bound, reads the KV cache).
A serving system can run them on the same GPU — or **disaggregate** them: prefill on one
pool of GPUs, decode on another. Disaggregation needs **KV transfer**: move the cached keys
and values for a request from the prefill worker to the decode worker over the fabric.

That turns a memory-layout problem into a networking problem: KV blocks must be addressed,
moved (often via RDMA/memory semantics to avoid copies), and placed into the decode worker's
paged KV cache fast enough that the first generated token is not delayed. It ties together
everything in this chapter — bandwidth/latency, topology, and messaging-vs-memory semantics.

## Questions to test yourself

1. A 1 GB gradient buffer is all-reduced across 8 GPUs. Which matters more, bandwidth or
   latency? What about a 4 KB tensor-parallel activation at decode time?
2. Why does reduce-scatter + all-gather equal an all-reduce? (Hint: use the 4-rank example.)
3. A sender writes directly into a remote GPU's buffer without the remote CPU posting a
   receive. Is that messaging or memory semantics? Name one reason it helps MoE dispatch.
4. Why does tensor parallel add a collective *inside* every transformer layer, while
   pipeline parallel adds communication only at stage boundaries?
5. When prefill and decode run on different GPUs, what must be transferred, and why is
   latency visible to the user?

## Where to go next

- **Deeper mechanics:** the [Kernel Academy collectives section](#22-collectives-all-reduce--all-gather)
  (Ch. 14 track) covers [NCCL](../hwaccel/docs/collectives.html#5-who-provides-collectives)/RCCL/HCCL/DeepEP details and per-collective reference code.
- **Project context (production collectives):** [`hwaccel/docs/collectives.md`](../hwaccel/docs/collectives.md) —
  [§1 common collectives + costs](../hwaccel/docs/collectives.html#1-the-common-collectives),
  [§2 training (tensor/expert parallel, ZeRO/FSDP)](../hwaccel/docs/collectives.html#2-where-collectives-appear-in-training),
  [§3 inference (tensor-parallel decode, EP decode)](../hwaccel/docs/collectives.html#3-where-collectives-appear-in-inference),
  [§4.1 MoE dispatch/combine](../hwaccel/docs/collectives.html#41-how-an-moe-layer-communicates);
  [LLM](../llm/index.html) serving/training notes in [`llm/`](../llm/README.md) and [`aihw/`](../aihw/README.md).
- **Sources (orientation):** NCCL/RCCL/HCCL and NVSHMEM/rocSHMEM documentation; MPI
  standard (two-sided vs one-sided); DeepEP (MoE dispatch/combine); vLLM/SGLang and
  DistServe/Splitwise-style papers on prefill/decode disaggregation `[reported]`.

<div class="takeaways"><strong>Takeaways — Ch 9</strong>
<ul>
<li>Bandwidth describes how much data a link carries, while latency describes how long the first byte takes to arrive.</li>
<li>Two-sided messaging coordinates both peers, whereas one-sided RDMA-style memory operations can act without a posted receive.</li>
<li>All-reduce equals reduce-scatter followed by all-gather, while all-to-all sends different slices to each rank.</li>
<li>Data, tensor, pipeline, and expert parallelism each impose different collectives and communication patterns.</li>
<li>Disaggregated serving must transfer the KV cache from prefill to decode workers efficiently over the fabric.</li>
</ul></div>
