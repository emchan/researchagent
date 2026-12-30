<a id="hardware-coevolution"></a>
# How LLM evolution evolves hardware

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

## Quantified couplings (each row carries source + date)

The prose above is qualitative; every coupling it describes has been measured or vendor-quoted
somewhere in the public record. The table collects the load-bearing numbers with their sources;
the canonical homes own the derivations, so this table is a pointer index, not a second source of
truth.

| Coupling | Quantified reading | Source (canonical home) |
|---|---|---|
| Compute vs bandwidth vs fabric growth | peak server FLOPs ~3.0×/2yr vs DRAM bandwidth ~1.6×/2yr vs interconnect ~1.4×/2yr | "AI and Memory Wall," [arXiv:2403.14123](https://arxiv.org/abs/2403.14123) via [disruptive topic 10](../disruptive/index.html#deepdive-10-workload-hardware-co-evolution) |
| Memory-bound decode | A100 critical arithmetic intensity 156 FLOP/byte (312 TFLOP bf16 ÷ 2 TB/s HBM) | [arXiv:2405.08944](https://arxiv.org/abs/2405.08944) via disruptive topic 10 |
| Batching does not free attention | attention compute-to-memory ratio 0.5–1.0 FLOP/byte, constant with batch size | [arXiv:2503.08311](https://arxiv.org/abs/2503.08311) via disruptive topic 10 |
| KV cache caps concurrency | ~30 concurrent requests at 8192 context (34B model, A100-NVLink) | [arXiv:2405.01814](https://arxiv.org/abs/2405.01814) via disruptive topic 10 |
| MoE needs a fast scale-up domain | GB200 NVL72 rated 10× Hopper for MoE (expert traffic stays on NVLink across 72 GPUs) | NVIDIA rating via [disruptive topic 10](../disruptive/index.html#deepdive-10-workload-hardware-co-evolution) |
| MoE without P2P pays in host DRAM | consumer cross-GPU MoE traffic ~1/6 of NVLink bandwidth | [arXiv:2610.09424](https://arxiv.org/abs/2610.09424) |
| One-sided collectives cut dispatch cost | 1.2–3.0× faster MoE dispatch+combine vs DeepEP on Blackwell | [arXiv:2611.13188](https://arxiv.org/abs/2611.13188) |
| Precision ladder buys throughput | NVFP4-pretrained 12B matches BF16 loss at 3.7% lower training cost; FP4 inference 3.7× FP8 throughput at scale | [arXiv:2509.25149](https://arxiv.org/abs/2509.25149) via [disruptive topic 01](../disruptive/index.html#deepdive-01-quantization) |
| HBM4 raises the per-stack ceiling | JEDEC JESD270-4 (April 2025): 2,048-bit interface, 32 channels, 8 Gb/s baseline → ~2 TB/s/stack; vendor parts 2.8–3.3 TB/s | vendor claims, canonical tier table: [agentic-ecosystem Ch. 12](../agentic-ecosystem/index.html#ch12-tiers) |
| Rubin-class capacity per GPU | 288 GB HBM4, up to 22 TB/s peak per GPU (~2.8× HBM3E) | techpowerup.com/350947, accessed 2026-12-08, via [agentic-ecosystem Ch. 15](../agentic-ecosystem/index.html) |

<div class="takeaways"><strong>Takeaways — hardware co-evolution</strong>- Every model-shape shift (dense scale, MoE, long context, reasoning decode) moves the bottleneck down the stack: FLOPS → bandwidth → fabric → facility.- The couplings are quantified, not rhetorical: 3.0×/1.6×/1.4× growth rates, 156 FLOP/byte critical intensity, 10× MoE ratings, ~2 TB/s HBM4 stacks — each with a cited source.- Co-design is bidirectional: cheap fast fabric made sparse MoE and long context practical; the model shapes then forced the fabric.- Canonical homes own the derivations; this chapter indexes them (disruptive topics 01/10, agentic-ecosystem Ch. 12/15, evolution Ch. 2–4).</div>
