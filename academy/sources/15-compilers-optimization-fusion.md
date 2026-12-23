# 15. Compilers that optimize for hardware: LLVM, MLIR, Neuron, CUTLASS, XLA, TensorRT — and what they can fuse

## The one-sentence idea

Every ML compiler is a pipeline that lowers a mathematical graph toward silicon, and
every pipeline performs the same two families of work — *optimization* (make each
operation cheaper) and *fusion* (collapse several operations into one kernel so
intermediates never reach slow memory); the only thing that differs between LLVM,
MLIR, Neuron, CUTLASS, XLA, and TensorRT is the level at which they draw the fusion
boundary and the hardware facts they use to decide where fusion stops.

## The universal optimization pipeline (what every compiler does)

Regardless of vendor, the work decomposes into four layers, each trading generality
for speed:

| Layer | Question it answers | Typical transforms |
| --- | --- | --- |
| Graph | Which ops exist, in what order, with what shapes? | dead-code/layer removal, constant folding, op rewrites (Conv+BN→Conv), layout choice |
| Tile/schedule | How is work split across threads/cores/SMs? | tiling, loop interchange, blocking, pipelining |
| Fuse | Which ops share one kernel? | producer/consumer fusion, epilogue fusion, horizontal fusion |
| Codegen | Which instructions/registers address each element? | instruction selection, vectorization, register allocation, scheduling |

Fusion is the optimization that matters most for memory-bound ML workloads: an
unfused chain of *k* ops on an *n*-byte tensor moves ~2·k·*n* bytes through HBM
(each intermediate spilled and refilled); a fully fused chain moves ~2·*n*. The
whole game is keeping intermediates in registers/shared memory/SBUF instead of
device memory — and the reasons a compiler *stops* fusing are the reasons listed
below.

## LLVM: the generic middle-end + target backends

LLVM is not an ML compiler; it is the optimizer everything else leans on. Its
middle-end runs a fixed pipeline over SSA IR, split into a *simplification* phase
(canonicalize: `mem2reg`/SROA promote allocas to registers, `instcombine`, GVN/CSE,
LICM hoists loop-invariant work, `simplifycfg`) and a late *optimization* phase
(that makes IR bigger: `loop-vectorize`, `slp-vectorizer`, `loop-unroll`,
runtime unrolling). Two vectorizers coexist: the **loop vectorizer** widens
consecutive iterations (the HPC-relevant one), the **SLP vectorizer** merges
independent scalars appearing in the same basic block. A Target Transform Info
(TTI) callback lets the middle-end query native vector width and instruction costs
so the vectorization factor is target-aware.

The backend then does instruction selection (middle-end ops → target virtual
registers), SSA machine-code optimizations (modulo scheduling, peephole), and
register allocation (infinite virtual registers → the concrete register file,
introducing spill code). **LLVM's "fusion" is not operator fusion** — it is loop
fusion / instruction combining / vectorization at the loop and instruction level.
ML-style operator fusion happens *above* LLVM (in MLIR, XLA, or the framework);
by the time IR reaches LLVM it is already scalar/loop form. This is why a
`temperature=0` mismatch cannot be fixed by LLVM: reduction order is decided by
the graph-level fusion and tiling, not by the backend (see the llm numerics note).

## MLIR: dialects as typed layers, Linalg as the fusion contract

MLIR makes the pipeline explicit: each dialect is a typed layer (see Ch 11 for the
tt→ttg→llvm→PTX path). The **Linalg** dialect is where fusion is decided, and its
design principle is that op semantics *declare and transport* the information that
traditional compilers must re-derive via analysis — `linalg.matmul` stays
`linalg.matmul` through tiling and fusion, so legality is never lost by premature
lowering to loops.

MLIR's Linalg fusion works by **tiling the last op in an acyclic dataflow graph,
then fusing its producers into the loops tiling produced**:

1. Tile the consumer over its *parallel* dims.
2. Follow SSA use-def from the consumer's operand to the producer op.
3. **Invert the producer's `indexing_map`** (an affine map from loop indices to
   tensor subscripts) and pull the consumer tile back into the producer's iteration
   space — computing *exactly* the producer iterations needed, in place.
4. Run the producer inside the consumer tile; feed the partial result directly. No
   giant temporary.

Because fusion is driven by `indexing_map` preimages rather than matching loop
nest shapes, **producer/consumer fusion works even when the implicit iteration
spaces do not match** — unlike classical Allen/Cocke loop fusion, which requires
identical iteration spaces. Two fusion flavors exist: *element fusion* (combine two
dependent pointwise generics into one, no loops involved) and *tile-and-fuse*
(requires tiling first to expose the loops).

**What MLIR cannot fuse (legality limits):**
- **Dependent reductions sharing a reduction axis** (e.g. softmax's
  `sum(exp(x−max))`): the stock tile/fuse infrastructure has no way to fuse a
  reduction whose consumer reduction depends on it over the same axis. An RFC
  (`structured.fuse_dependent_reduction_op`) proposes fusing an R1→E→R2 chain with
  automatic *online correction* (the flash-attention trick), currently legal only
  when R2 is a sum reduction and R1 appears factorizably in each summed term.
- **Filling a producer into a matmul along the reduction dim**: fusing a `fill`
  into a `matmul` is legal only if the matmul is tiled along *parallel* dims, not
  the reduction dim (reduction tile size must be 0).
- **A producer with multiple users outside the containing op** cannot be fused
  completely — it must be recomputed per consumer (rematerialization), with a
  duplication factor ≈ (output size / tile size). This is a *profitability* limit,
  not a legality one: cheap elementwise producers are worth recomputing (memory-bound
  kernels favor extra flops over DRAM traffic); expensive convolutions are not.

## AWS Neuron Compiler (neuronx-cc): graph fusion + explicit NKI tiling

The Neuron graph compiler (`neuronx-cc`, targets NeuronCore-v2..v4 / Trn2/Trn3/Inf2)
is MLIR-based: it ingests an MHLO graph and runs a family of **fusion sub-passes**
(`hilo::NeuronOpFusion`) before the Penguin/Tensorizer backend. Each sub-pass
recognizes an HLO idiom, packages matched ops into a `FusionCluster`, and lowers it
to one `mhlo.fusion` carrying a `FusionKind` tag. The reverse-engineered families:

| Fusion kind | What it does | Rewrites math? |
| --- | --- | --- |
| `DotLogistic` | dot + logistic (sigmoid) | no |
| `Elementwise` | seeded greedy **upward grower**: seeds at `reduce`/`concatenate`/`reshape`, walks SSA def-use operand-ward, pulls in elementwise producers under a single-cluster legality rule | no |
| `MulRedSqrt` | seeded at `mhlo.reduce` (layernorm-style mean/var → sqrt) | no |
| `Expm1` / `Log1p` | **expand** a precise primitive the hardware lacks into a tagged fusion (`expm1`→`exp(x)−1`, `log1p`→`log(x+1)`) preserving provenance | yes (rewrites) |

So Neuron fuses *existing* subgraphs without rewriting math (dot-logistic,
elementwise, log-sum-exp) and *expands* imprecise primitives into provenance-preserving
fusions. The hardware constraint that drives all of this: **NeuronCore has no hardware
cache** — SBUF offers ~20× HBM bandwidth (10 TB/s vs 0.5 TB/s) but the *programmer*
must manage every refill/spill. Fusion is therefore mandatory, not optional: a fused
kernel loads inputs once, keeps intermediates in SBUF, and writes only the final
output. The binding constraint is **all intermediates must fit in SBUF** — this works
for elementwise/reduction chains (intermediate size ≈ input size) but *fails when an
operation expands data size* (e.g. a matmul that blows up the free dimension).

TorchNeuron adds **Adaptive Eager Execution**: in eager mode it buffers consecutive
*eligible* ops and compiles/executes them as one fused unit, flushing on a timeout,
on `synchronize()`, or on **an op that cannot be fused**. Fusion here can change
intermediate precision (small numerical differences) — the same reduction-order story
as the numerics note.

## CUTLASS: template GEMM + Epilogue Visitor Trees (EVT)

CUTLASS is not a compiler but a **template library / code generator** for GEMM; its
"fusion" is the **Epilogue Visitor Tree (EVT)** — a composable tree of visitors
organized as an SSA compute graph over the accumulator. Because the epilogue runs
*before* the result is written to global memory, fusing elementwise work there removes
the read-back/write of the GEMM output entirely. CUTLASS 3.x EVT (Hopper, warp-specialized
kernels) supports:

- Tensor-tensor elementwise add/sub/mul/div; scalar broadcasts; **row broadcasts**
  (bias shape `(N,)` across M) and **column broadcasts** (bias `(M,)` across N),
  including combined row+column in one epilogue.
- Binary elementwise min/max; predefined activations (ReLU, sigmoid, tanh).
- **Scalar reductions** over the whole tile (`sum/max/min(accum)`); **per-row /
  per-column vector reductions** (`max(accum, dim=[0|1])`).

The economics (per the FAL/CUTLASS docs): elementwise epilogue ops are "relatively
easy to fuse because they do not require reductions or communication across rows or
columns" — each output element is independent. **What EVT cannot do:** arbitrary
prologue fusion (fusing *into* the GEMM's input side is much harder than the
epilogue), reductions that cross the row/column boundary in ways the tile shape does
not admit, and ops whose fusion would change the mainloop's dataflow (the mainloop is
a separate composition point from the epilogue). The EVT paper (ASPLOS'24) adds an
ILP-based partitioner for joint forward-backward graphs — evidence that even NVIDIA
treats fusion *partitioning* as a solved-by-optimization problem, not a free one.

## XLA: instruction fusion + layout assignment as the fusion gate

XLA (OpenXLA) calls fusion "its single most important optimization." It groups ops
(e.g. add→exp→matmul) into one kernel via several fusion kinds: **loop fusion** of
elementwise ops, **input fusion** of a reduction with the elementwise work feeding
it, and **output fusion** of elementwise work into a producer's epilogue. Invariants
of a fused XLA computation: no intermediate is materialized in HBM (all in registers
or shared memory), and a fusion compiles to exactly one GPU kernel.

XLA's `ShouldFuse` rules are the clearest statement of *what cannot be fused*:

- An explicit **"expensive ops" list** (convolution, sort, all-reduce) that should
  *not* be fused into many consumers — fusing an expensive producer into *k* users
  recomputes it *k* times.
- **Fusion would exceed the operand budget** (`xla_cpu_max_fusion_operands`).
- **Too many reductions in one fusion** (CPU: `kMaxReductionsInFusion = 5`) — else
  loop unrolling produces a giant LLVM module and compile times explode.
- **Custom fusions cannot be fused with anything.**
- **Scatter cannot root a multi-output fusion** (emitter doesn't support it).
- A reduction as **producer** of an elementwise consumer "is the case that breaks":
  the fused kernel needs the entire reduction result before the consumer starts,
  reintroducing the intermediate buffer fusion was meant to avoid. Compilers salvage
  this by fusing the consumer *into the reduction's epilogue* — which works when the
  consumer is elementwise and the reduction completes in one pass, and **fails when
  the consumer must combine multiple reduction outputs, as softmax does across a row
  and a column.**

XLA also separates fusion from **layout assignment**: it picks each tensor's physical
dimension order to suit the consumer, inserting `copy`/transpose when two consumers
want conflicting layouts. A consumer needing a layout the producer does not produce
usually *cannot* be fused profitably (a transpose inside the fused kernel is worse
than a separate one the layout pass can eliminate). The GPU emitters further partition
the graph so an op accessed at *different indices* by multiple users is not emitted
with them (else code size grows exponentially).

## TensorRT: a pattern-matched layer-fusion catalog

TensorRT's builder fuses only *recognized* patterns (the Layer Fusion Catalog):
Conv+ReLU (any conv type), Conv+GELU (FP16/INT8, Turing+), Conv+Clip, Scale+Activation,
Conv+ElementWise (no batch broadcast unless across batch), Padding+Conv (non-negative
padding only), Shuffle+Reduce (permute only, `keepDimensions` required), Conv+Scale
(disabled if scale has non-constant power), Softmax+Log/TopK, depthwise separable
conv (INT8, compute capability ≥ 7.2). It also **folds BatchNorm into Conv** at
build time (substitute `a·(Wx+b)+c`, fold `a` into weights, update bias once) and
**horizontally fuses** same-input/same-filter-size convs with different weights into
one wider kernel. Fusion is automatic at build time (no runtime API to disable it);
the *optimization level* changes which patterns fire. The practical consequence for
quantization-aware training: do **not** insert a quantize node between Conv>Bias>ReLU
or Conv>Bias>BN>ReLU, because those will be fused and the node will move.

## Triton / torch.compile (Inductor) — the cross-link

Ch 11 covers this path in full: Inductor emits Triton templates under `max_autotune`;
fusion happens at the **TTGIR layout-encoding** stage, where one kernel's TTGIR
already contains load+compute+store in a single SMEM/register budget. Inductor's
fusion is pointwise+reduction fusion over Triton; it inherits the same limits (a
reduction-producer breaks elementwise fusion; large matmuls stay their own kernels).

## What can fuse, and what cannot — the unified picture

**Generally fusible (cheap, elementwise, layout-compatible):**
- Elementwise chains (add/mul/activation) — fuse into producers and into GEMM epilogues.
- GEMM epilogue work: bias (row/col broadcast), activation, type conversion, scalar/vector reductions over the tile (CUTLASS EVT, XLA output fusion, TensorRT Conv+Bias+Act).
- Reduction *consumers* fed by cheap elementwise *producers* (input fusion) — producer recomputed per reduction step, but saved traffic dominates.
- layernorm/RMSNorm chains (Neuron `MulRedSqrt`, foreach-norm kernels), softmax fused with a preceding scale (Neuron NKI).
- Horizontal fusion: independent same-shape convs/GEMMs with different weights → one wider kernel (TensorRT, XLA multi-output).

**Generally NOT fusible (or unprofitable):**
- **Dependent reductions over a shared axis** (softmax row+column, flash-attention's online correction) — no stock tile/fuse support; needs a special transform (MLIR RFC, NKI hand-kernel).
- **Reduction as producer of elementwise consumer** that must combine multiple reduction outputs — reintroduces the intermediate buffer.
- **Expensive producers with many users** (conv, sort, all-reduce) — fusing recomputes them *k* times; compilers keep them as separate kernels.
- **Layout-conflicting consumers** — fusion would force an in-kernel transpose worse than a separate one; layout assignment inserts `copy` instead.
- **Gather/indirect-addressing consumers** — breaks the single-loop-nest assumption the vectorizer relies on.
- **Ops with cross-loop internal state** (scan, cumulative sum) — an elementwise producer fused into the recurrence would serialize it.
- **Data-expanding ops that overflow on-chip memory** (Neuron SBUF constraint) — fusion fails when intermediates exceed SBUF/SMEM/registers.
- **Custom fusion roots, scatter roots, fusion-size/operand-budget/reduction-count limits** — hard compiler caps (XLA) to bound compile time and register pressure.
- **Anything crossing a device/parallelism boundary** — all-reduce, cross-CTA reductions stay their own kernels (or become collectives).

The single quantity every fusion heuristic estimates is **recomputation cost vs saved
HBM traffic**. When the producer is cheap and memory-bound, duplicating it across
consumers wins; when it is expensive (a convolution) or the fusion would overflow
registers/SMEM/SBUF, the compiler splits. That one trade-off explains, across all six
compilers, why the fusion boundary lands where it does.

<div class="takeaways"><strong>Takeaways — Ch 15</strong>
<ul>
<li>Every ML compiler runs the same four layers — graph, tile/schedule, fuse, codegen — and fusion is the optimization that matters for memory-bound workloads (2·k·n bytes unfused vs 2·n fused).</li>
<li>LLVM is the generic optimizer everything leans on; its "fusion" is loop/instruction-level, not operator fusion — ML operator fusion happens above it (MLIR/XLA/framework).</li>
<li>MLIR Linalg fuses by inverting indexing maps and pulling consumer tiles back into producer iteration space, so fusion works across mismatched iteration spaces; dependent reductions over a shared axis are the hard case.</li>
<li>Neuron's graph compiler fuses via seeded greedy upward growers and expands imprecise primitives; fusion is mandatory because NeuronCore has no hardware cache and SBUF is the only fast memory.</li>
<li>CUTLASS fuses in the epilogue via Epilogue Visitor Trees (elementwise, broadcasts, tile reductions); prologue/mainloop fusion is much harder.</li>
<li>XLA's ShouldFuse rules are the clearest statement of fusion limits: expensive-op lists, operand/reduction budgets, custom-fusion and scatter roots, and the reduction-producer-that-breaks.</li>
<li>TensorRT fuses only recognized catalog patterns and folds BatchNorm into Conv at build time.</li>
<li>One quantity decides every fusion boundary: recomputation cost vs saved HBM traffic.</li>
</ul></div>

- **Sources (orientation):** LLVM docs (Passes.html, Vectorizers.html, CodeGenerator.html,
  NewPassManager.html); MLIR Linalg fusion source (Fusion.cpp), transform-dialect
  tutorials Ch0/Ch1, `structured.fuse_dependent_reduction_op` RFC (LLVM discourse,
  2026-08); AWS Neuron NKI perf guide + QKV kernel API + neuronx-cc internals
  (NeuronOpFusion six fusion sub-passes) + TorchNeuron adaptive-eager docs; CUTLASS
  EVT (Colfax "Epilogue Fusion in CUTLASS with EVT", NVIDIA CUTLASS docs fused-epilogue
  tutorial + operations.hpp, EVT ASPLOS'24 paper, FAL epilogue-fusion blog); OpenXLA
  (hlo_to_thunks layout assignment, gpu_architecture fusion invariants, gpu_fusible.cc,
  cpu_instruction_fusion.cc, "Operator Fusion in XLA" arXiv 2301.13062); NVIDIA
  TensorRT Layer Fusion Catalog + optimization docs; Quadric "How to Unlock the
  Power of Operator Fusion"; MerceMay "Operator Fusion and the Conditions That Block It."
  Cross-links: Ch 11 (PyTorch GEMM dispatch→doorbell, Triton/MLIR path), Ch 08
  (collectives/all-reduce as fusion boundary), llm numerics note (reduction order),
  hwaccel collectives doc.