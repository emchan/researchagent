<a id="hardware-coevolution"></a>
## How LLM evolution evolves hardware

Model evolution is not just an algorithmic story — every shift in how LLMs are trained and
served pulls a corresponding change in the hardware beneath them. <b>Dense parameter scaling</b>
(GPT-3 175B → LLaMA 3.1 405B) set the first pull: more matrix-engine FLOPS per dollar, and a
steady slide down the precision ladder (FP32 → BF16 → FP8 → FP4) as tensor cores /
TPU MXU / AMX / SME gained low-precision paths. Each precision step buys throughput but moves the
bottleneck from raw FLOPS to <b>memory movement</b>, which is why accelerator roadmaps now chase
bandwidth and interconnect as much as peak compute.

<b>Mixture-of-Experts</b> turned a compute problem into a memory-and-interconnect problem. Routing
across experts makes <b>expert residency</b> a HBM-capacity question and <b>expert dispatch</b> an
all-to-all fabric question; open-weight MoE tiers (DeepSeek V3 671B/37B-active, Qwen3-235B-A22B)
are only viable because scale-up interconnect got cheap enough to move activations between experts
and devices. Sparse routing also reshapes the kernel layer (grouped GEMMs, dispatch kernels), which
is where portable kernel generation lands.

<b>Long context</b> made the KV cache a first-class hardware object: context growth is a memory
<b>bandwidth and capacity</b> problem, answered by HBM tiers, pooling/disaggregation, and
architecture choices that shrink KV per token (grouped-query attention, MLA, and linear/SSM hybrids).
And <b>inference-time compute / reasoning</b> reshapes serving itself — long, bursty decode pushes
disaggregated prefill/decode, KV residency management, and batching across the interconnect.

The loop is bidirectional: hardware capability then enables the next model shape (sparse MoE and
long context only became practical on fast fabric + deep memory hierarchies). That co-design matrix —
which stack layer must provide what for each model-evolution path — is catalogued in the
[Evolution](../evolution/index.html) subproject; the hardware inventories live in
[hwaccel](../hwaccel/index.html), [aihw](../aihw/index.html) and
[isagent](../isagent/index.html).

| LLM-evolution trend | What it demands of hardware | Where it is catalogued |
|---|---|---|
| Dense scaling (175B → 405B+) | Matrix-engine FLOPS; lower precision (BF16/FP8/FP4); bandwidth, not just FLOPS | hwaccel, aihw |
| Mixture-of-Experts routing | HBM capacity for expert residency; all-to-all / scale-up fabric for dispatch; grouped-GEMM kernels | aihw, evolution |
| Long context / KV cache | Memory bandwidth + capacity; tiering/pooling; GQA/MLA shrink KV per token | aihw, evolution |
| Quantization / sparsity | INT8/FP8/FP4 + sparsity in ISA/extensions; portable kernel generation | isagent, tensorverify |
| Inference-time compute / reasoning | Bursty long decode; disaggregated prefill/decode; KV residency; batching over fabric | evolution, disruptive |
