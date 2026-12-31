# Chapter 2 — Compute evolution: CPUs, GPUs, accelerators

## What today's architectures constrain

The compute layer is where every other layer's preconditions land: matrix engines set the ceiling
on throughput per watt, cache/memory hierarchies set the achievable bandwidth, and the ISA sets
what is expressible. The canonical inventories live in [`hwaccel`](../../hwaccel/index.html)
(23 kernel families × 14 backends) and [`isagent`](../../isagent/index.html) (per-ISA warp/
matrix semantics); the hardware taxonomy lives in [`aihw`](../../aihw/index.html).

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
- **The memory wall is the reason matrix engines win.** Over two decades, peak server FLOPs
  scaled ~3.0×/2yr while DRAM bandwidth scaled only ~1.6×/2yr and interconnect ~1.4×/2yr
  (["AI and Memory Wall," arXiv:2403.14123](https://arxiv.org/abs/2403.14123)). An operator is
  memory-bound when its arithmetic intensity falls below the machine's critical intensity —
  156 FLOP/byte for an A100 (312 TFLOP bf16 ÷ 2 TB/s HBM;
  [arXiv:2405.08944](https://arxiv.org/abs/2405.08944)) — which is why decode, attention, and
  MoE dispatch keep landing on the memory/interconnect side of the ledger rather than the FLOP
  side. The roofline analysis and its serving-strategy extensions live in
  [disruptive topic 10](../../disruptive/index.html#deepdive-10-workload-hardware-co-evolution)
  (canonical home); this chapter only draws the compute-layer consequence: die area follows the
  wall.
- **The precision ladder is now a hardware feature, not a software trick.** FP8 exists as E4M3/E5M2
  variants ([arXiv:2209.05433](https://arxiv.org/abs/2209.05433)); the OCP Microscaling (MX)
  standard adds a shared per-block scale over FP6/FP4/INT8 elements (OCP, MX v1.0, 2023), and
  NVIDIA's NVFP4 uses E2M1 elements with FP8-E4M3 block scales. NVIDIA reported that an
  NVFP4-pretrained 12B model matches BF16 training loss at 3.7% lower training cost, and that FP4
  inference reaches 3.7× the throughput of FP8 at scale
  ([arXiv:2509.25149](https://arxiv.org/abs/2509.25149)). Each rung down the ladder buys
  throughput but moves the bottleneck toward memory movement — the quantization design space
  (weight-only vs weight+activation vs KV, PTQ vs QAT vs training-in-low-precision) is catalogued
  in [disruptive topic 01](../../disruptive/index.html#deepdive-01-quantization).
- **Growth moved into routing, not dense width.** Frontier open weights now tier total vs activated
  parameters: DeepSeek V3 (671B total / 37B active), Qwen3-235B-A22B (235B / 22B), Hunyuan-Large
  (389B / 52B; [arXiv:2411.02265](https://arxiv.org/abs/2411.02265)). The compute-layer
  consequence is that a model's FLOPs-per-token and its bytes-per-token decouple: expert residency
  becomes an HBM-capacity question and expert dispatch an all-to-all fabric question (Ch. 4). The
  canonical parameter/count table lives in the [llm Ch. 2 timeline](../../llm/index.html).
- **Rack-scale is the sellable compute unit.** Vendor-announced rack figures now lead with aggregate
  precision throughput rather than per-die FLOPS — e.g., NVIDIA's reported ~3.6 EF FP4 inference /
  ~1.2 EF FP8 training per Vera Rubin NVL144 rack (~3.3× a GB300 NVL72; datacenterdynamics.com,
  accessed 2026-12-08, via
  [agentic-ecosystem Ch. 15](../../agentic-ecosystem/index.html#ch15-density-chart)). When the
  unit of sale is a rack, the interconnect between dies *is* part of the compute product (Ch. 4,
  Ch. 9).

## Preconditions that must be true for compute evolution paths

| Path (from disruptive) | Preconditions (what must be true) | Status |
|---|---|---|
| Continued accelerator scaling | Node yield + packaging economics hold; HBM supply grows; power envelope per rack rises ~2×/gen | announced |
| Near-/in-memory compute | Memory vendors ship logic-in-DRAM or HBM-logic stacks; compilers expose it | speculative |
| ISA convergence for AI | At least two non-CUDA ISAs reach parity of tooling (compiler, profiler, math libs) | announced |
| CPU role shift | Orchestration/data-prep workloads stay a meaningful fraction of cost | verified |
| MoE becomes the default frontier shape | All-to-all dispatch/combine stays inside a fast scale-up domain (expert traffic off the slow fabric); grouped-GEMM/dispatch kernels exist and are portable; expert residency fits the HBM tier | verified (open-weight MoE tiers shipping: DeepSeek V3, Qwen3, Hunyuan-Large) |
| Low-precision training normalizes (FP8→FP4) | Loss-matched low-precision recipes published (NVFP4 12B result, arXiv:2509.25149); correctness bar defined per format (tensorverify); block-scaled formats standardized (OCP MX v1.0) | announced |

## Co-optimization opportunities at this layer

- **Kernel generation ↔ ISA evolution**: a portable kernel generator (Triton/Mojo-class) lowers
  the switching cost between ISAs, which is itself a precondition for multi-vendor accelerators
  to compete (see Ch. 6).
- **Quantization ↔ numerics**: quantized kernels (INT8/FP8/FP4) change which ISA extensions are
  worth adding; `tensorverify` defines what "correct" means for each (see
  [tensorverify](../../tensorverify/index.html)). The MX/NVFP4 block-scaled tile shapes now mirror
  hardware matmul tile shapes — kernel shape following hardware shape is the workload–hardware
  co-design loop in miniature ([disruptive topic 01](../../disruptive/index.html#deepdive-01-quantization)).
- **MoE ↔ fabric ↔ compute**: expert parallelism forces two all-to-all collectives per MoE layer;
  NVIDIA rates GB200 NVL72 at 10× Hopper performance for MoE largely because expert traffic stays
  on NVLink across 72 GPUs (via
  [disruptive topic 10](../../disruptive/index.html#deepdive-10-workload-hardware-co-evolution)).
  The compute layer absorbs the model-shape change (grouped GEMMs, dispatch kernels); the
  interconnect layer pays for it (Ch. 4).

## References

- Kaplan et al., *Scaling Laws for Neural Language Models* — https://arxiv.org/abs/2001.08361
- Hoffmann et al., *Training Compute-Optimal LLMs (Chinchilla)* — https://arxiv.org/abs/2203.15556
- Megatron-LM (tensor parallelism) — https://arxiv.org/abs/1909.08053
- FlashAttention (memory-bound attention made compute-bound) — https://arxiv.org/abs/2205.14135
- "AI and Memory Wall" (FLOPs 3.0×/2yr vs DRAM 1.6× vs interconnect 1.4×; roofline/critical intensity) — https://arxiv.org/abs/2403.14123 ; companion KV/long-context analysis https://arxiv.org/abs/2405.08944
- FP8 formats (E4M3/E5M2) — https://arxiv.org/abs/2209.05433 ; NVFP4 pretraining (3.7% lower training cost, 3.7× FP4-vs-FP8 inference throughput) — https://arxiv.org/abs/2509.25149
- Hunyuan-Large (389B total / 52B activated open MoE) — https://arxiv.org/abs/2411.02265
- Quantization design space (canonical home): [disruptive topic 01](../../disruptive/index.html#deepdive-01-quantization)
- Memory-wall / MoE all-to-all quantified table (canonical home): [disruptive topic 10](../../disruptive/index.html#deepdive-10-workload-hardware-co-evolution)
- Rack reference designs incl. Vera Rubin NVL144 figures: [agentic-ecosystem Ch. 15](../../agentic-ecosystem/index.html#ch15-hbm-chart)
- Kernel/backend inventory: [hwaccel](../../hwaccel/index.html)
- ISA semantics: [isagent](../../isagent/index.html)