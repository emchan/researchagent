# 8. Networking and collectives: how many GPUs act like one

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
| PCIe | CPU ↔ GPU, general I/O | moderate bandwidth, higher latency than on-package links |
| NVLink / NVSwitch | GPU ↔ GPU inside a node | very high bandwidth, lower latency |
| InfiniBand / RoCE Ethernet | node ↔ node fabric | high bandwidth, fabric latency; RDMA-capable |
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
  post a matching receive. Libraries such as NVSHMEM/rocSHMEM expose this model.

The difference matters: one-sided ops can lower latency and overlap communication with
compute (great for fine-grained MoE dispatch), but they need careful synchronization and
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

## How parallelism maps to collectives

| Parallelism | What is split | Collectives you pay |
| --- | --- | --- |
| **Data parallel** | same model, different data batches | all-reduce (or reduce-scatter + all-gather) of gradients |
| **Tensor parallel** | one matmul/layer sliced across devices | all-reduce / all-gather on every layer boundary (latency-critical at decode) |
| **Pipeline parallel** | layers staged across devices | point-to-point send/recv of activations between stages |
| **Expert parallel (MoE)** | different experts on different devices | all-to-all (dispatch tokens to experts, combine results back) |

A single training run usually combines several of these at once ("3D/4D parallelism").

## Tensor parallel, in one picture

Tensor parallel splits a single layer's math across GPUs so they compute parts of the same
operation at once. For a transformer MLP, one common pattern is: split the first linear by
columns (each GPU computes a slice, no communication), apply the nonlinearity locally, then
split the second linear by rows and **all-reduce** the partial sums so every GPU has the
full output. Attention uses a similar split across heads. The cost: a collective inside
every layer — cheap at prefill (big matrices, bandwidth-bound) but painful at decode (tiny
per-token work, latency-bound).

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

## KV transfer and prefill/decode disaggregation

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
  (Ch. 9 track) covers NCCL/RCCL/HCCL/DeepEP details and per-collective reference code.
- **Project context:** [`hwaccel/docs/collectives.md`](../hwaccel/docs/collectives.md) and
  the hwaccel findings; LLM serving/training notes in [`llm/`](../llm/README.md) and
  [`aihw/`](../aihw/README.md).
- **Sources (orientation):** NCCL/RCCL/HCCL and NVSHMEM/rocSHMEM documentation; MPI
  standard (two-sided vs one-sided); DeepEP (MoE dispatch/combine); vLLM/SGLang and
  DistServe/Splitwise-style papers on prefill/decode disaggregation `[reported]`.
