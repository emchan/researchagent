# Abstract

Formal verification has only recently reached *production* tensor kernels. The 2026 wave of tools
  — <b>TensorLean</b>, <b>TxVerify</b>, <b>SentryWard</b>, <b>cuda-oxide</b>, and <b>MojoProof</b> — converges on a
  common architecture: a formally specified, vendor-stable *intermediate* instruction set; a mechanized
  semantics for the fragment of that ISA that the kernels use; a concurrency model (happens-before, push/pull,
  or rely–guarantee) that tames thread and engine interleavings; and a tensor-level specification layer that
  decouples the mathematical computation from memory layouts and floating-point tolerances. This report
  (i) surveys what each target instruction set actually supports for data movement, barriers, GEMM
  semantics, coherence, and data exclusivity; (ii) describes the abstraction techniques used to model
  hardware capabilities; (iii) collects the formal verification results; and (iv) answers the two
  guiding questions of the <span class="mono">tensorverify</span> study — <b>cross-hardware applicability</b>
  and the correctness of verifying at the <b>PTX layer</b> when PTX is later lowered to SASS. We argue that
  verifying at the stable virtual-ISA layer is the correct level and is portable in principle, but that the
  guarantee is only as strong as three un-machine-checked trust assumptions: the fidelity of the mechanized
  semantics, the correctness of the ISA–to–native lowering, and the correctness of the silicon. We
  identify the specific semantic gaps at the PTX layer (underspecified tensor-core accumulation order, the full
  weak-memory model, and asynchronous-engine completion) and map where each method transfers to AMD, TPU,
  Trainium, Intel, and CPU matrix extensions, and where it does not.

<b>Keywords:</b> formal verification · GPU kernels · PTX · SASS · Lean 4 · happens-before · data-race freedom · tensor cores · systolic arrays · cross-hardware portability

- This survey maps how formal verification of tensor kernels works at the PTX layer and where it transfers to other hardware.- The guarantee composes as model x lowering x silicon; only the model is machine-checked.- Three gaps recur: tensor-core accumulation order, the weak-memory model, and async-engine completion.

<a id="overview"></a>
# Executive summary — interactive overview

Click a tab, then click the cards / nodes to reveal detail. Everything below is embedded in this single file — no external assets.

### TensorLean

PTX-level Lean 4 verification of production kernels. 4 theorems; 2,078 instances over 143 kernels; 1,180 proved; <b>66 unique bugs</b> found.

[→ Section 4.1 results](#s4)

### TxVerify

Lean 4 verification of *compiled* production GPU kernels at the PTX level; race-freedom and functional correctness.

[→ Section 4.2](#s4)

### SentryWard

Automatic verification for *warp-specialized* kernels (producer/consumer warps); models barrier and shared-memory hand-off.

[→ reference entry](#ref-03)

### cuda-oxide

Rust <span class="mono">#[verify]</span> attribute discharges GPU-kernel obligations to Lean 4 at compile time.

[→ reference entry](#ref-02)

### MojoProof

Machine-checked proofs for compiled Mojo GPU kernels, expressed in Lean.

[→ reference entry](#ref-07)

### lean_kernel_verify

PTX → KIR → Lean pipeline; <span class="mono">native_decide</span>; P0/P1 specs for Triton/TLX and CuTe DSL kernels.

[→ reference entry](#ref-08)

### Cross-hardware applicability

<b>Real but conditional.</b> The method transfers to any target with a documented ISA contract, explicit synchronization, and a defined GEMM order. The tensor-spec layer transfers everywhere; “thread” generalizes to an engine instruction stream.

[→ Section 6 scorecard](#s6)

### PTX vs. SASS

<b>Correct w.r.t. the PTX contract, not a proof about silicon.</b> The guarantee composes as model × lowering × silicon; only the model is machine-checked. Gaps: tensor-core accumulation order, full weak-memory model, async-engine completion, undefined behavior.

[→ Section 5](#s5)

### model × lowering × silicon

The overall correctness guarantee is a product of three factors; verifying at PTX pins down only the first. A cross-hardware proof must *re-derive* its assumptions rather than inherit them.

[→ Section 7 decision rule](#s7)

### NVIDIA PTX / SASS

reference case

Virtual ISA + weak memory model; the baseline every other target is compared against.

### AMD CDNA 3 / 5

closest port

Buffer ops + <span class="mono">s_barrier</span> workgroup barriers + scoped atomics map cleanly onto happens-before; MI300X/MI455X.

### Intel vISA / AMX

high transfer

vISA is a documented virtual ISA; AMX collapses concurrency to single-threaded tile semantics.

### AWS Trainium

medium

Engine streams (MME/SGEMM/VME) map onto happens-before; synchronization is compiler-managed.

### Google TPU

medium

Verification shifts to the compiler (XLA); the systolic array itself is largely opaque at kernel level.

### Arm SME

simplifying

Streaming SVE mode + outer-matrix instructions; single-threaded tile semantics remove most races.

Source: [Functional Programming in Lean, §1.9 “Summary”](https://lean-lang.org/functional_programming_in_lean/Getting-to-Know-Lean/Summary/) (lean-lang.org) · source code: [github.com/leanprover/fp-lean](https://github.com/leanprover/fp-lean). Summarized faithfully; see [notes/lean-lang-fpi.html](notes/lean-lang-fpi.html) and Functional Programming in Lean (official Lean 4 book).

### Arm SME

verification difficulty 2/5 — easiest tier

Single-threaded per PE: the warp-race bug class does not exist. Challenges: streaming-mode transitions (SMSTART/SMSTOP, SVCR), ZA accumulator semantics, SVE scalability.

### Intel Xeon AMX

verification difficulty 2/5 — easiest tier

Concurrency collapses to ordinary SMP coherence. Challenges: tile coherence with ordinary memory, tile configuration state, accumulation order in TMUL.

### AMD CDNA 3 / 5

verification difficulty 3/5

CDNA3: synchronous MFMA; CDNA5: synchronous WMMA (<span class="mono">V_WMMA_*</span>) — both with documented shapes, *easier* to model than PTX's async tensor ops. Challenges: no formally analyzed weak-memory model; s_barrier + scoped atomics; CDNA5 block-scaled FP4/6/8.

### Intel vISA

verification difficulty 3/5

Documented virtual ISA with PTX-like structure — the same Layer-1 mechanization applies. Challenges: graphics-oriented classes (send/compute messages, barriers); per-generation lowering is trusted; thin formal tooling.

### NVIDIA PTX (→ SASS)

verification difficulty 4/5

Richest hazard surface: weak memory with scoped ops; underspecified tensor-core accumulation order; async-engine completion; UB corners; undocumented SASS lowering. Best-documented contract and most mature tooling.

### AWS Trainium

verification difficulty 4/5

Kernel-visible contract is engine-stream semantics, not threads; synchronization is compiler/SDK-managed, so the verifier must identify guaranteed vs. author-provided orderings; opaque NoC.

### Google TPU

verification difficulty 5/5 — hardest

Opaque at kernel level: systolic-array dataflow and synchronization live in the compiler (XLA); no kernel-visible memory model. Verification must move up the stack.

### Other systolic arrays

verification difficulty 4–5/5

Vendor-specific interconnects and dataflow schedules; typically opaque; no public weak-memory model. Apply the §7.3 decision rule.

Full table with challenges and mitigations: [Table 7.1 (§7.4)](#s7chal). Difficulty is an assessment made for this survey (1 = easiest, 5 = hardest).

- The 2026 tool wave (TensorLean, TxVerify, SentryWard, cuda-oxide, MojoProof) shares one architecture: stable virtual ISA, mechanized fragment semantics, concurrency model, tensor-level spec.- Verified-at-PTX is portable in principle; end-to-end silicon assurance is not claimed by any tool surveyed.- Read the scorecards with their caveats: proof strength depends on semantics fidelity.

- The transferable core is the tensor-spec layer plus an explicit concurrency model.- What does not transfer automatically: lowering fidelity and silicon behavior.- Use the per-ISA challenge table to scope any new verification effort.

<a id="s1"></a>
# 1. Introduction and guiding questions

GPU kernels are the computational core of modern AI: they implement matrix multiplication, attention,
normalization, and reduction operators for both training and inference. The same optimizations that make them
fast — dynamic scheduling, warp specialization, software pipelining, asynchronous copy engines,
low-precision arithmetic — also make them extraordinarily hard to reason about. A single correctness bug
can silently corrupt frontier-model training and live serving, as recent postmortems document
<span class="mono">[37,38]</span>. Formal verification promises correctness across *all* inputs, launch
configurations, and schedules, and for the first time in 2026 that promise is being kept at production scale.

This survey reports the findings of the <span class="mono">tensorverify</span> study, organized around the two
questions posed in the project README:

  - <b>Cross-hardware applicability.</b> How can the formal methods be applied to other hardware that mimics
  the same instruction set — AMD GPUs (MI300X / CDNA 3 and MI455X / CDNA 5), TPUs, Trainium, Intel
  GPUs, Xeon CPUs with AMX, Arm CPUs with SME, and other systolic-array implementations?
  - <b>PTX vs. SASS.</b> How correct is it to verify at the PTX layer when PTX is subsequently converted to
  SASS? Is anything missing when the abstraction is too high at the PTX layer and SASS behaves differently on
  other kinds of hardware?

The sources studied are the TensorLean paper <span class="mono">[1]</span>, the seven related-work
links enumerated in the README (TxVerify, cuda-oxide’s provably-safe-kernels announcement, the FormL4
autoformalization paper, SentryWard, the AMBER benchmark, the Lean4Code editor, and MojoProof), and the six
instruction-set references listed in the README’s ISA-references section. Section [2](#s2)
surveys what each instruction set supports; [3](#s3) describes the abstraction techniques;
[4](#s4) collects verification results; [5](#s5) and [6](#s6) answer the two
guiding questions; [7](#s7) summarizes applicability per focus area; and
[References](#refs) lists all cited work.

### Key takeaways — Section 1

    - The question has moved from “can we verify a GPU kernel?” to “*at which layer, and against which contract?*” — every system in this survey answers that question differently.
    - The five 2026 systems converge on one architecture (stable virtual ISA + mechanized semantics + concurrency model + tensor-level spec); they differ mainly in where they place the trust boundary.
    - The overall correctness guarantee composes as <b>model × lowering × silicon</b>; formal verification pins down only the first factor, which is why the two guiding questions matter.
  

<a id="s2"></a>
# 2. What the instruction sets support

The seven hardware families in scope differ along five axes that matter for verification:
<b>data movement</b> (how tiles reach the compute arrays), <b>execution model</b> (SIMT threads vs. independent
engine streams vs. a single CPU thread), <b>synchronization</b> (barriers, semaphores, none),
<b>GEMM semantics</b> (explicit accumulation into named registers/memory vs. implicit systolic accumulation),
and <b>coherence / exclusivity</b> (who may observe or mutate a cell while another accesses it).
Table 2.1 summarizes; the subsections detail each family.

| Family | Execution model | On-chip memory & data movement | Synchronization | GEMM semantics | Coherence / exclusivity concerns |
|---|---|---|---|---|---|
| NVIDIA PTX(Ampere–Blackwell) | SIMT warps (32 lanes); warp specialization; independent thread scheduling within a warp | Registers, shared memory / TMEM, global; cp.async, TMA (bulk tensor copy), cluster barriers; ldmatrix/stmatrix | mbarrier (phases, expect_tx bytes), named bar.sync, warp collectives (shfl), wgmma/tcgen05 commit–wait groups, fence.proxy.async | mma.sync, wgmma, tcgen05.mma: accumulate into registers (Hopper) or Tensor Memory (Blackwell); accumulation order across the K dimension is not pinned by the ISA | Weak memory model with scoped release–acquire (CTA/cluster/device/system); separate async-engine memory paths require proxy fences; races are silent |
| AMD CDNA 3(MI300X) | SIMT wavefronts of 64; workgroups map to CTA-like units; scalar + vector ALUs | LDS (local data share = shared memory), global HBM; buffer/global loads with swizzled layouts; no TMA equivalent in CDNA 3 (async loads arrive with CDNA 5-era features) | Workgroup barriers (s_barrier), atomic counters in LDS/global, wavefront-level ops | V_MFMA_* matrix-FMA instructions (e.g., F32_16x16x16F16, F32_32x32x8F16): explicit accumulator vector registers (AGPRs on CDNA 3); fixed, documented shapes | AMD documents a GPU memory model (Lustig-style); scoped atomics; exclusivity is programmer-managed via barriers/atomics, with no proxy-fence notion for copy engines |
| AMD CDNA 5(MI455X) | Wave32-only wavefronts (the ISA doc states the device supports only wave32; CDNA3 is wave64); WMMA matrix ops replace MFMA; block-scaled FP8/BF8, FP6/BF6, FP4 with 8-bit scale factors (E8M0/E5M3/E4M3, block 16/32) | As above plus new async/block-scaled copy paths; larger LDS granularity | As above; CDNA5 adds Asynchronous Memory Load/Store (§10.8) with ASYNCcnt/TENSORcnt counters + Tensor DMA descriptors (§10.11.4) | WMMA family (V_WMMA_*, 16x16 tiles, K=4/32/64/128; sparse V_SWMMAC_*) — the CDNA5 ISA doc contains no MFMA instructions; accumulation into vector registers | Same weak-model concerns; low-precision formats widen the floating-point tolerance question (Section 5) |
| Google TPU | No SIMT: per-core VEC / SCALAR / MXU (matrix unit) pipelines; XLA compiles HLO to a fixed instruction schedule | Unified buffer (2D SRAM), VMEM/OMEM, DMA between HBM and buffers; MXU is a 128×128 systolic array | No programmer-visible barriers: the compiler orders engine streams; inter-core collectives are explicit | MXU matmul: implicit systolic accumulation along K in FP32; accumulation order fixed by the dataflow, not by the programmer | Exclusivity is structural: one core owns a buffer region; races between engines are prevented by compiler-inserted ordering, so verification targets the compiler more than the kernel |
| AWS Trainium(NeuronCore-v2) | Four heterogeneous engine streams per core (Tensor, Vector, Scalar, GpSimd), each with its own sequencer, plus a Sync engine and 16–32 DMA engines per device | 24 MiB SBUF (128 partitions × 192 KiB) + 2 MiB PSUM (dedicated accumulation buffer); DMA scatter–gather; Tensor Engine is a 128×128 systolic array reading SBUF, writing PSUM | Hardware atomic semaphores between engines; the Neuron compiler inserts the synchronizations; NKI exposes them as ISA-level dependencies | LoadStationary/MultiplyMoving pair: stationary operand cached in the array, moving operand streamed; near-memory read-accumulate-write into PSUM, controllable only by the Tensor Engine | Engine contention is explicit: VectorE/GpSimdE cannot access SBUF in parallel; VectorE/ScalarE cannot access PSUM in parallel; PSUM accumulation ownership is exclusive to TensorE — a hardware-enforced data-exclusivity model |
| Intel GPU(vISA / Xe) | SIMT-ish: workgroups of threads over vector engines; vISA is Intel’s documented virtual ISA, lowered by the compiler to hardware | SVM (shared virtual memory) loads/stores/atomics, LSC typed/untyped load-store, surface/3D-sampler paths, URB writes | BARRIER (thread-group), NBARRIER (named), SBARRIER (split-phase), FENCE, WAIT (thread dependencies), YIELD | DPAS/DPASW (Dot Product Accumulate Systolic): Intel’s systolic-array instruction on XEHP+; DP4A for integer dot products | vISA is a stable contract like PTX; fences and the full memory model are only partially specified — the same “abstraction too high” question arises at the vISA→hardware boundary |
| Intel Xeon AMX | Single-threaded CPU extension: tile registers (TMUL accumulates 16×16×64 blocks of BF16/INT8 into tile rows) | ZMM vector registers + 8 tile registers; no shared-memory hierarchy inside a core; coherence via the standard x86 memory model across cores | None inside the instruction (one thread owns its tiles); cross-thread ordering is ordinary CPU acquire/release | TDPBFP16PS/TPBVP8INT32-style TMUL: implicit systolic accumulation along K into FP32/INT32 tile accumulators | Exclusivity is trivial within a thread (private tiles); the interesting questions are FP semantics of the accumulator and NUMA/cache coherence across threads |
| Arm SME | Single-threaded CPU extension: streaming SVE mode; ZA outer storage holds the matrix accumulator; SVCR controls streaming mode | Z registers (VL-wide) + ZA tile storage; streaming mode moves data ZA↔Z without explicit software management | None inside the instruction; cross-thread ordering is the Arm weak memory model (acquire/release, barriers) | FMOPA/FMOPS (outer-product accumulate): implicit accumulation into ZA; scalable VL means tile shapes are implementation-defined | Same as AMX, plus a portability wrinkle: because VL and ZA shape scale with the implementation, a proof parameterized over VL is needed for cross-chip transfer |
| Other systolic arrays | Varies (TPU MXU, Trainium TensorE, Intel DPAS, AMX TMUL, SME ZA, GroWafer/tenstorrent-class meshes) | Typically SRAM banks feeding a PE mesh with weight-stationary or output-stationary flow | Typically none at ISA level; ordering is compiler- or dataflow-imposed | Implicit, hardware-managed accumulation along the contraction dimension; order fixed by the mesh dataflow | Exclusivity of the accumulator is structural; verification burden shifts to the compiler that schedules the streams |

## 2.1 NVIDIA PTX: the reference case

PTX is NVIDIA’s documented virtual ISA (version 9.5 is the reference used by the surveyed tools). It spans
Ampere (<span class="mono">sm_80</span>), Hopper (<span class="mono">sm_90a</span>), and Blackwell
(<span class="mono">sm_100a</span>/<span class="mono">sm_120</span>) in one textual layer, and it exposes:
scalar/vector/predicate registers; shared memory and (on Blackwell) Tensor Memory (TMEM); warp collectives;
asynchronous copy (<span class="mono">cp.async</span>, TMA); barrier objects with phase parity
(<span class="mono">mbarrier</span>); named barriers; cluster-wide barriers; and asynchronous tensor-core
instructions (<span class="mono">wgmma</span> on Hopper, <span class="mono">tcgen05.mma</span> on Blackwell) with
commit–wait group semantics. Crucially, PTX carries a formally analyzed *weak memory model*
<span class="mono">[15]</span> with scoped release–acquire ordering, and a proxy-fence mechanism
(<span class="mono">fence.proxy.async</span>) that orders thread writes against asynchronous-engine accesses.
TensorLean formalizes 108 PTX instruction families across the three architectures; TxVerify covers roughly 160 of
the ~190 PTX 9.5 instructions, explicitly rejecting the rest (<span class="mono">wgmma</span>, texture/surface,
video, <span class="mono">wmma</span>, calls) rather than guessing.

## 2.2 AMD CDNA: MI300X and MI455X

CDNA 3 (MI300X) uses wavefronts of 64 threads, a local data share (LDS) playing the role of shared memory, and
<span class="mono">V_MFMA</span> matrix-FMA instructions with *explicit, documented shapes* accumulating into
architectural vector registers (AGPRs). Unlike PTX’s <span class="mono">wgmma</span>/<span class="mono">tcgen05</span>,
which are asynchronous and completion-tracked through commit groups, MFMA instructions are synchronous vector
instructions: their semantics (including accumulation order within one instruction) are part of the documented
ISA, which makes them *easier* to model than PTX’s async tensor ops but offers less overlap hardware
exposure. CDNA 5 (MI455X) replaces MFMA with the WMMA family (<span class="mono">V_WMMA_*</span>, wave32-only) and adds block-scaled FP8/BF8, FP6/BF6, FP4 formats + Asynchronous Memory Load/Store
paths; the README’s CDNA 5 ISA reference is the authoritative source for those encodings. The TensorLean
paper itself lists “extending TensorLean to other GPU architectures, such as AMD” as future work
(§8), confirming that the AMDGPU ISA fragment (MFMA on CDNA3 / WMMA on CDNA5 + LDS + barriers + scoped atomics) is the natural next
target for the same methodology.

## 2.3 TPU, Trainium, and other systolic arrays

TPUs and Trainium invert the GPU abstraction: instead of thousands of SIMT threads, they expose a few
*independently sequenced engine streams* feeding systolic arrays from software-managed SRAM. Trainium’s
NeuronCore-v2 runs four engines (Tensor, Vector, Scalar, GpSimd) plus a Sync engine and DMA engines, with
<b>hardware atomic semaphores</b> for cross-engine dependencies and a dedicated PSUM accumulation buffer whose
read-accumulate-write is controllable *only* by the Tensor Engine. The NKI compiler inserts engine
synchronizations automatically. For verification this is a double-edged abstraction: the hardware enforces much of
the data-exclusivity discipline that PTX leaves to the programmer (a win), but the semaphore semantics live in
the compiler and the microarchitecture rather than in a richly documented ISA contract (a loss — there is no
Trainium equivalent of the PTX ISA manual’s memory-model section). TPU programming is even further from
thread semantics: XLA schedules VEC/SCALAR/MXU streams, so correctness questions attach to the compiler’s
scheduling rather than to a kernel program.

## 2.4 Intel GPUs (vISA), Xeon AMX, and Arm SME

Intel’s vISA is the closest structural analogue to PTX among non-NVIDIA targets: a documented *virtual*
ISA with a stable instruction list (arithmetic incl. <span class="mono">DPAS</span>/<span class="mono">DPASW</span>
systolic dot-product-accumulate, LSC load/store/atomic, SVM shared-virtual-memory ops, and synchronization via
<span class="mono">BARRIER</span>/<span class="mono">NBARRIER</span>/<span class="mono">SBARRIER</span>/<span class="mono">FENCE</span>/<span class="mono">WAIT</span>).
It is lowered by Intel’s compiler to Xe hardware, exactly as PTX is lowered by <span class="mono">ptxas</span>
to SASS. AMX and SME are CPU-side matrix extensions: single-threaded tile accumulators (TMUL into tile registers;
<span class="mono">FMOPA</span>/<span class="mono">FMOPS</span> into ZA) with no intra-instruction concurrency, so
the verification problem collapses to GEMM semantics and floating-point tolerance rather than to races. SME adds a
portability wrinkle absent from AMX: the vector length and tile shape are implementation-defined (scalable), so
statements must be parameterized over VL to transfer across chips.

### Key takeaways — Section 2

    - PTX is the only target here with a *formally analyzed* weak-memory model (Lustig et al., ASPLOS ’19) — that is what makes it the reference case for the whole survey.
    - Instruction categories (data movement, compute, synchronization, exclusivity) are present in every family, but their *contract quality* varies: documented shapes (CDNA MFMA) are easier to model than asynchronous commit-group-tracked tensor ops (PTX wgmma/tcgen05).
    - The README's required ISA comparison is [Table 2.1](#s2) above; the transfer consequences are scored per target in [Table 6.1](#s6).
  

<a id="s3"></a>
# 3. Approaches used to abstract the hardware capabilities

All five surveyed systems separate the same four concerns. Reading them side by side yields a reusable recipe for
abstraction; the differences are where each system draws its trust boundary.

## 3.1 Layer 1 — a mechanized semantics of a stable ISA fragment

Every serious verifier fixes a *documented, vendor-stable* instruction layer as its subject and mechanizes
its semantics:

  - <b>TensorLean</b> formalizes a small-step operational PTX semantics in Lean 4 following the PTX ISA
  9.5 manual, covering 108 instruction families across Ampere, Hopper, and Blackwell, including integer, bit-level,
  and floating-point arithmetic, warp collectives, and the asynchronous engines (<span class="mono">cp.async</span>,
  TMA, <span class="mono">wgmma</span>, <span class="mono">tcgen05</span>). Machine states hold per-thread registers,
  global/parameter/shared/TMEM memories, barrier states, and an <span class="mono">inflight</span> queue of pending
  asynchronous operations; execution advances by interleaved small steps in which either a thread/warp executes an
  instruction or an engine completes a ready operation.
  - <b>TxVerify</b> splits its trusted base into a shared <b>core</b> — “the rules that the PTX manual
  states clearly, with conservative readings where it is vague” (about 160 of ~190 PTX 9.5 instructions;
  unsupported forms are rejected explicitly, not approximated) — plus per-kernel <b>assumptions</b> listed in
  each theorem for human review. Lean checks the proof; <span class="mono">Tests/Kernel/Statements.lean</span>
  audits that theorem statements use only Lean’s three standard axioms.
  - <b>SentryWard</b> reads compiled PTX directly and models “our reading of the PTX documentation,”
  explicitly stating that fences and the full PTX memory model are *not* modeled and that the hardware model
  follows an incomplete reading.
  - <b>MojoProof</b> takes the LLVM IR that <span class="mono">mojo build</span> emits for each kernel, so proofs
  are about the code that runs rather than a hand-written copy; it documents its trust boundary as a chain
  (T2–T7: IR semantics, LLVM optimizer, NVPTX backend, <span class="mono">ptxas</span>, driver, hardware).
  - <b>cuda-oxide</b> verifies at the post-mem2reg MIR level of a Rust compiler: attributes like
  <span class="mono">no_oob_idx</span>, <span class="mono">no_data_race</span>, <span class="mono">uniform_barriers</span>,
  and <span class="mono">tmem_lifecycle</span> are compiled to Lean 4 theorems mid-compilation, and proven bounds
  checks are *erased* before PTX emission.

The common principle: <b>verify against the ISA contract, not against one silicon</b>. PTX (or vISA, or the
AMDGPU ISA) is the vendor’s published semantics; the mechanized model is a conservative reading of that
contract. This is what makes the methods generation-portable within a vendor: one PTX-level proof covers every
architecture whose <span class="mono">ptxas</span> honors the contract.

## 3.2 Layer 2 — a concurrency model that tames interleavings

The hardest abstraction is concurrency. The surveyed tools each instantiate a classic concurrency theory:

  - <b>Symbolic happens-before graphs</b> (TensorLean; conceptually shared by SentryWard and TxVerify). Nodes are
  symbolic instruction executions <span class="mono">op@⟨cta,tid,iteration⟩</span>; edges are program
  order plus synchronization edges (<span class="mono">hb_sync</span>) that pair each releasing arrival or
  asynchronous completion with its matching acquiring wait, indexed by an *occurrence* count computed
  statically from prior operations along program order. TensorLean proves seven well-formedness conditions
  (Uniform, Parity, Exact-Arrivals, Exact-Bytes, In-Order, NotLapped, Init) under which the static graph is sound
  (Theorem 1), and proves a <b>weak-memory reduction</b> (Theorem 2): for a race-free kernel with sound,
  acyclic happens-before, every weak-memory execution has an equivalent sequentially consistent execution reaching
  the same final memory. This is the formal justification for reducing all thread schedules to one finite,
  sequential reasoning — the same reduction Lamport’s happens-before formalizes for distributed systems
  <span class="mono">[16]</span> and Lustig et al. formalize for PTX <span class="mono">[15]</span>.
  - <b>Push/pull with rely–guarantee interfaces</b> (TensorLean, inspired by CertiKOS/push-pull semantics
  <span class="mono">[17,18]</span>). Each thread group owns a local memory view; at each synchronization edge a
  releasing group *pushes* its writes (or a folded loop invariant) and an acquiring group *pulls* them.
  Synchronizing loops that wait on each other are composed by exchanging per-iteration events and folding all
  *N* iterations into a closed-form contextual invariant; composition of groups is proved sound (Theorem 4)
  by induction along happens-before.
  - <b>Barrier-phase accounting</b> (SentryWard, TxVerify): barriers and mbarriers must “behave the same way
  in every schedule,” which also rules out deadlocks; TMA byte counts, tensor-memory lifetimes, and swizzled
  footprints are checked with SMT-decided address overlap.
  - <b>Schedule independence as a theorem</b> (MojoProof): for elementwise and matmul kernels, one complete,
  fault-free, race-free run from a well-formed memory proves that *every* thread schedule ends with the same
  memory blocks (<span class="mono">Grid.confluent</span>, <span class="mono">Grid.start_sound</span>) —
  confluence in the sense of concurrent semantics, with traces allowed to differ but observations identical.
  - <b>Safety-only contracts</b> (cuda-oxide): six declarative clauses (bounds, races, disjoint writes,
  uniform barriers, TMEM lifecycle) proved per kernel at compile time; functional correctness is deliberately
  out of scope, mirroring what “safe Rust” means on the CPU.

## 3.3 Layer 3 — tensor-level specifications decoupled from layouts

TensorLean’s key scaling insight is that kernel correctness is an *extensional* property, so the
specification splits into five components: <span class="mono">requires</span> (precondition),
<span class="mono">spec_math</span> (the mathematical tensor function), <span class="mono">spec_mut</span> (the
in-place state update), <span class="mono">spec_layout</span> (indices → memory addresses), and
<span class="mono">spec_tol</span> (floating-point tolerance, e.g., PyTorch’s
<span class="mono">allclose(rtol,atol)</span>). The first three are shared by *all* compiled instances of a
kernel template — FlashAttention-3’s forward kernel specializes into 220 instances whose shared attention
computation is specified in 113 lines — while only the layout and tolerance are per-instance. The tool then
lowers the tensor-level spec automatically to a Hoare triple over PTX memory. This layer is vendor-neutral by
construction: a TPU or Trainium backend would need its own <span class="mono">spec_layout</span> and engine model,
but the same <span class="mono">spec_math</span>/<span class="mono">spec_mut</span> tensor operators
(<span class="mono">Tensor.softmax</span>, <span class="mono">Tensor.cat</span>, …, built on Mathlib) apply
unchanged.

## 3.4 Layer 4 — numerical semantics: reals first, then bounded round-off

TensorLean proves functional correctness in two stages: first over exact reals <span class="mono">ℝ</span>
(e-graph anti-unification folds unrolled tile reductions; verified algebraic rewriting collapses masked,
round-up-bound, and butterfly-indexed terms to the specification’s closed form; SMT discharges the residual
index equalities), then by *inductively inferring round-off bounds*: for every term of the real-valued
symbolic memory it tracks value ranges plus absolute/relative tolerance pairs
<span class="mono">(atol, rtol)</span>, propagated per PTX instruction (IEEE 754 rounding adds
<span class="mono">u·|Z|</span>; approximate instructions like <span class="mono">ex2.approx.ftz.f32</span>
are admitted via an *axiom* stating their documented ulp bound). The result: each output element is proved
within the user’s tolerance of its real value. SentryWard and TxVerify stop at the real-arithmetic stage
(their equivalence checks treat floating point as exact reals), which is sound for control-flow and indexing bugs
but cannot catch finite-precision overflow/NaN cases — exactly the class of bug TensorLean reports in
FlashAttention’s loss kernel (<span class="mono">-inf - (-inf) = NaN</span> poisoning a running sum).

## 3.5 Trust boundaries compared

| System | Subject of proof | Proved properties | Trusted (unmachine-checked) |
|---|---|---|---|
| TensorLean | Compiled PTX (Ampere/Hopper/Blackwell), symbolic shapes & launches | Data-race freedom; termination; functional correctness over ℝ; FP tolerance within ε; memory safety (writes-in-outputs, outputs-covered, reads-from-inputs) | PTX ISA manual reading; ptxas lowering; GPU hardware; approximate-instruction axioms; host code satisfying requires; developer assertions (each assertion is itself proved, so false ones fail) |
| TxVerify | Compiled PTX, sm_100a; core+assumption split | safe (no UB/races), progress, termination, result-over-reals; theorem statements audited for axiom use | Core manual readings; per-kernel assumptions (e.g., TcLdDataflow: treating tcgen05.ld reads as complete without tcgen05.wait::ld — TensorLean shows this assumption is unsound for FA-4) |
| SentryWard | Compiled PTX, Blackwell; fixed launch config | Well-synchronization (incl. deadlock-freedom), race freedom with swizzle-aware footprints, TMEM/barrier lifetimes, equivalence to a PyTorch reference over reals | Its reading of the PTX documentation; fences and full memory model unmodeled; data-dependent control limited; atomics only under an off-by-default assumption |
| cuda-oxide | post-mem2reg MIR of Rust kernels | Memory/barrier safety: bounds, races, disjoint writes, uniform barriers, TMEM lifecycle (0 sorryAx); checks erased for speed (2.118 PFLOP/s on B200) | Rust→MIR lowering; MIR→Lean transcription; MIR→PTX lowering (LLVM, ptxas); host launch checks; CUDA runtime |
| MojoProof | LLVM IR emitted by mojo build | Schedule independence (confluence), sound symbolic checker, elementwise/matmul kernel theorems, layout laws, FP error bounds for reductions/normalizations | IR semantics; LLVM optimizer; NVPTX backend; ptxas; driver; hardware (its T2–T7 chain) |

## 3.6 Worked mathematical examples (interactive)

The mathematics below is the actual machinery used by the surveyed systems, shown in full. Click each topic to expand the worked example.

This trace shows the two-thread message-passing pattern used throughout the survey: thread 0 writes the payload *x* and then a release-flag; thread 1 acquires that flag and reads *x*. The release/acquire pairing creates a happens-before chain that forces the read to observe the write — the exact obligation the race-freedom theorems discharge.

Code: This trace shows the two-thread message-passing pattern used throughout the survey: thread

<code>T0:  W(x)=1        T1:  R(flag)=1 (acquire)
     W(flag)=1      R(x)
     (release)       ...must observe x=1 if W(flag) →hb R(flag) →hb R(x)</code></pre>
    With the release/acquire pairing above, the happens-before chain forces the read of *x* to observe 1; without it (relaxed ops only), an execution with `R(x)=0` is legal — this is exactly the data race that the race-freedom theorems exclude. TensorLean's symbolic happens-before graph makes this ordering a proof obligation rather than a test oracle.
  </div>
  <div id="mwm" class="ig-detail">
    <b>PTX weak-memory model (per Lustig et al., ASPLOS ’19; PTX ISA 9.x).</b> Each memory operation carries a *scope* (.cta / .gpu / .sys) and a *type* (.relaxed / .acquire / .release / .sc). Two operations are *morally strong* with respect to each other when they are properly scoped and ordered; only morally-strong pairs impose ordering. <b>Worked example (litmus test, message passing):</b>
    <p class="code-expl" data-expl="1">This litmus test contrasts PTX memory-ordering types on the same message-passing pattern: the release store and acquire load on the right impose ordering (the read must see the write), while two relaxed operations on the left impose none (a stale read is legal). It is the concrete form of the weak-memory axioms the PTX-level verifier must model.

Code: This litmus test contrasts PTX memory-ordering types on the same message-passing pattern:

<code>T0: st.relaxed.gpu  [x], 1      T1: ld.acquire.gpu  r1, [flag]
    st.release.gpu  [flag],1     ld.relaxed.gpu     r2, [x]
PTX guarantees: if r1 == 1 then r2 == 1   (release→acquire synchronizes)
PTX permits:    r1 == 1 ∧ r2 == 0  ONLY IF the pairing is broken
                (e.g., both sides .relaxed → no ordering, data race)</code></pre>
    <span class="mono">fence.sc</span> establishes a total order over all scoped operations (sequentially consistent); the weaker types exist so hardware can optimize — and the verifier must know exactly which pairings the ISA promises. TensorLean formalizes this fragment of the PTX model; tools that assume “GPU = SC” over-approximate guarantees here.
  </div>
  <div id="mgemm" class="ig-detail">
    <b>GEMM accumulation is non-associative.</b> Floating-point addition is not associative, so the *order* of accumulation changes the result. <b>Worked example (IEEE-754 binary32, round-to-nearest-even):</b> with *a* = 1.0, *b* = *c* = 2<sup>−24</sup>:
    <p class="code-expl" data-expl="1">This computes the same three FP32 operands in two association orders to demonstrate that floating-point addition is not associative: the left association rounds back to 1.0 while the right association yields 1.0000001192…. It is why a GEMM specification must bound accumulation-order error rather than fix one order.

Code: This computes the same three FP32 operands in two association orders to demonstrate that f

<code>(a + b) + c = (1.0 + 2^-24) + 2^-24 = 1.0 + 2^-24 = 1.0
               [1 + 2^-24 is exactly halfway between 1.0 and
                1 + 2^-23; ties-to-even rounds back to 1.0]
a + (b + c) = 1.0 + (2^-24 + 2^-24) = 1.0 + 2^-23 ≈ 1.0000001192
→ different results from the same three operands</code></pre>
    Split-K tiling, tensor-core reduction trees, and engine-stream splits all choose different accumulation orders — so a spec that fixes an order over-constrains some backends, and a spec that bounds the error must quantify order effects. TensorLean's semiring loop invariants state the accumulation contract at the level of the mathematical sum, then bound the deviation per backend.
  </div>
  <div id="mround" class="ig-detail">
    <b>Round-off and tolerance bounds (Higham).</b> For binary32 the unit round-off is *u* = 2<sup>−24</sup>; every basic operation satisfies |fl(*x* ∘ *y*) − (*x* ∘ *y*)| ≤ *u*·|*x* ∘ *y*|. For a length-*n* inner product computed in any order, the sequential bound is |*ŝ* − *s*| ≤ γ<sub>n</sub> Σ|*x<sub>i</sub> y<sub>i</sub>*| with γ<sub>n</sub> = *nu*/(1 − *nu*). <b>Worked example:</b> summing *n* = 2<sup>24</sup> products of magnitude 1 in FP32 gives γ<sub>n</sub> ≈ 1 (bound ≈ *n*·u·Σ — i.e., catastrophic cancellation is *possible*, not guaranteed absent); in practice tree reductions keep the effective *n* per accumulator at log<sub>2</sub>*n*. The verification obligation is therefore: prove the real-valued spec first (Layer 3), then discharge to FP with an explicit γ<sub>n</sub> or pairwise-error bound (Layer 4), and match it to the consumer's tolerance semantics |*a* − *b*| ≤ atol + rtol·|*b*|.
  </div>
  <div id="mterm" class="ig-detail">
    <b>Termination via ranking functions.</b> A loop terminates iff there is a variant *V*: states → well-founded order (e.g., ℕ) that strictly decreases every iteration. <b>Worked example (GEMM K-loop):</b> let *V* = (K − k) for loop counter *k*; each iteration decrements *V* by a proven-positive amount, so *V* is a ranking function and the loop terminates. For warp-specialized kernels the same idea applies to *shared* state: barrier arrival counts and queue occupancy serve as variants, and the absence of a ranking function is exactly how deadlocks (cyclic waits between producer and consumer warps) are excluded. TensorLean's Termination theorem discharges this per kernel instance; the proof-to-code ratio of 0.1:1–0.5:1 reported for the 2026 systems is measured on obligations of this shape.
  </div>
</div>
## 3.7 Representative code samples
<p>Code samples from the surveyed systems are collected here (real code, each block labeled with its source; anything illustrative is marked as such).

- Abstraction techniques decouple the mathematical contract from layout, tiling, and thread mapping.- Happens-before, push/pull, and rely-guarantee models tame interleavings differently; choose per target.- Real-valued specs plus bounded round-off handling is where floating-point divergence enters.

# Code samples: formal verification of tensor kernels

- Samples pair each kernel with its specification so proof obligations are inspectable, not narrative.- Canonical (reference) and real (paper-derived) snippets are labeled separately.- Illustrative specs mark the obligations a kernel must satisfy even where no machine proof exists yet.

<a id="spirv-port"></a>
# SPIR-V port (TensorLean)

**Plain-language companion:** [The SPIR-V Port, Explained Like You're in First Year](SPIR-V-port-summary.html) — what it is, why it exists, how it's checked, and what's still missing, with a PTX-vs-SPIR-V proof appendix.

The SPIR-V port — an in-progress port of TensorLean's PTX verification stack to
SPIR-V/Vulkan (branch `spirv-port-attempt`, base `d83b242`;
nothing pushed upstream) — now lives in its own repository,
`tensorlean-spirv`, and is no longer part of this project. That repo
holds the port plan and gap list (`SPIRV_PORT.md`), the port modules
(`Syntax`, `Semantics`, `Workgroup`,
`Symbolic`, `Theory`, `Bridge`,
`Vulkan`, `SymArray`), the upstream diff, the producer
toolchain, and the RADV/ACO validation runbooks.

# Summary

| # | Source | Language | What it shows |
|---|---|---|---|
| 1 | TensorLean paper, Listing (arXiv:2612.05654v1) | Lean 4 | TensorLean kernel specification (operator library import + spec) |
| 2 | TensorLean paper | Lean 4 | Happens-before relation (inductive definition) |
| 3 | TensorLean paper | Lean 4 | Data-race predicate |
| 4 | TensorLean paper | Lean 4 | Correctness_PTX: the top-level kernel correctness predicate |
| 5 | TensorLean paper | Lean 4 | mbarrier synchronization predicates (arrive/TMA/wgmma) |
| 6 | TensorLean paper | Lean 4 | mbar_full_sync / mbar_empty_sync / bar_AppendKV_sync / append_kv_correct |
| 7 | TensorLean paper | Lean 4 | writes_in_outputs lemma |
| 8 | TensorLean paper | Lean 4 | ex2_approx axiom (floating-point approximation) |
| 9 | TensorLean paper | PTX | PTX snippet (mul.f32 etc.) |
| 10 | TensorLean paper | CUDA/C++ | CUDA append_kv kernel (half-precision KV cache append) |
| 11 | TensorLean paper | CUDA/C++ | Producer/consumer warp pipeline (CUDA) |
| 12 | TensorLean paper | Triton/Python-ish | Triton-style tiled loop |
| 13 | TensorLean paper | Triton/Python-ish | FlashAttention forward kernel skeleton (sm_90) |

## 1. TensorLean kernel specification (operator library import + spec)

Source: TensorLean paper, Listing (arXiv:2612.05654v1) — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This is the TensorLean kernel specification header: it imports the Tensor.* operator library and states the kernel's mathematical contract (head count, rotary dimensions, cache layout) as Lean propositions before any PTX is examined. Its purpose is to fix the specification layer (L3) so the compiled kernel can be checked against it.

Code: This is the TensorLean kernel specification header: it imports the Tensor.* operator libra

<code>import TensorLean    -- the Tensor.* operator library
-- H: the number of heads, head < H     (Figure , line )
-- D, r: the head and rotary dimensions (Figure , line )
abbrev Key    := Tensor ℝ [1, H, D]
abbrev KCache := Tensor ℝ [..., H, D]

spec append_kv (H D r:ℕ) (input: ... × Key × ...)
               (state: KCache) where
  requires : Prop :=  -- ensured by host-side function
    r ≤ D ∧ r % 16 = 0
  spec_math ... := ...
  spec_mut (input,state): KCache := -- apply_K_contiguous (Fig. )
    let k_new  := Tensor.rotary(input.k, ...)
    let state' := Tensor.cat(state, k_new)
    state'
  spec_layout : List Entry :=
    [{ source := k_cache             -- source variable k_cache
       tensor := state[..., head, d] -- bound logical tensor
       layout := ... + head * D + d }, ...]
  spec_tol : List Entry :=           -- FA-3 official configuration
    [{ tensor := state'[...]
       ε      := allclose(rtol=1e-3, atol=1e-3)}, ...]</code></pre>
## 2. Happens-before relation (inductive definition)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This defines the happens-before relation as an inductive predicate with three constructors — program order (po), synchronization (sync), and transitivity (trans) — giving the verifier a minimal, machine-checkable causality relation instead of enumerating thread interleavings.

Code: This defines the happens-before relation as an inductive predicate with three constructors

<code>inductive hb : Node → Node → Prop
  | po    {src dst : Node} : po src dst → hb src dst
  | sync  {src dst : Node} : hb_sync src dst → hb src dst
  | trans {src mid dst : Node} :
      hb src mid → hb mid dst → hb src dst</code></pre>
## 3. Data-race predicate
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This is the data-race predicate: two distinct nodes race when at least one writes, they address the same location, and neither happens-before the other (in either direction, with the fence condition). Proving its negation for every pair is what “race-free” means here.

Code: This is the data-race predicate: two distinct nodes race when at least one writes, they ad

<code>def race (node₁ node₂ : Node) : Prop := node₁ ≠ node₂ ∧
  (node₁.write ∨ node₂.write) ∧ node₁.addr = node₂.addr ∧
  ¬ (hb node₁ node₂ ∧ hb_fence node₁ node₂) ∧
  ¬ (hb node₂ node₁ ∧ hb_fence node₂ node₁)</code></pre>
## 4. Correctness_PTX: the top-level kernel correctness predicate
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This is the top-level kernel correctness predicate: for every input and state, the kernel's output must match the mathematical specification and the mutated memory state must match the specification, under the requires-precondition. It composes the safety, progress, and functional-correctness obligations into one statement the prover discharges per kernel.

Code: This is the top-level kernel correctness predicate: for every input and state, the kernel'

<code>def Correctness_PTX (kernel : PTX) : Prop :=
  ∀ (input : In) (state : State),
  let output := spec_math(input, state)
  let state' := spec_mut(input, state)
  { requires(input, state) ∧
    (∀ i, mem[spec_layout(input)(i)] = input[i]) ∧
    (∀ i, mem[spec_layout(state)(i)] = state[i]) }
  kernel
  { (∀ i, mem'[spec_layout(output)(i)]  output[i]) ∧
    (∀ i, mem'[spec_layout(state)(i)]  state'[i]) ∧
    (∀ addr ∉ spec_layout(output) ∪ spec_layout(state),
       mem'[addr] = mem[addr]) }</code></pre>
## 5. mbarrier synchronization predicates (arrive/TMA/wgmma)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This family of propositions states the mbarrier synchronization obligations (arrive, full/empty, wgmma) as universally quantified Lean propositions over barrier, node, and group variables — the machine-checked form of the producer/consumer handshake that warp-specialized kernels must satisfy.

Code: This family of propositions states the mbarrier synchronization obligations (arrive, full/

<code>def mbar_arrive_sync : Prop := ∀ (b : Barrier) (e w : Node),
  e.op = .arrive b ∧ w.op = .wait b ∧
  occ_arrive b e = occ_wait b w → hb_sync e w</code></pre>
## 6. mbar_full_sync / mbar_empty_sync / bar_AppendKV_sync / append_kv_correct
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

These mbarrier synchronization predicates (full/empty/bar-AppendKV) capture when a barrier phase is considered satisfied, tying the hardware mbarrier protocol to the happens-before order so that race-freedom follows from the protocol rather than from testing.

Code: These mbarrier synchronization predicates (full/empty/bar-AppendKV) capture when a barrier

<code>def mbar_full_sync : Prop :=                      -- 
 ∀ (cta : dim3) (tid np nc : ℕ), 128 ≤ tid ∧ np < N ∧ nc < N ∧
 np%2 = nc%2 ∧ np/2 = nc/2 →
 hb_sync (mbar_full[np%2]. @ ⟨cta,0,[np]⟩)
         (mbar_full[nc%2].wait @ ⟨cta,tid,[nc]⟩) ∧
 hb_sync (TMA_LOAD @ ⟨cta,0,[np]⟩)
         (mbar_full[nc%2].wait @ ⟨cta,tid,[nc]⟩)</code></pre>
## 7. writes_in_outputs lemma
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This lemma states that every write performed by the kernel lands in the declared output buffers — the “writes-in-outputs” property that rules out out-of-bounds or unintended memory corruption at the specification level.

Code: This lemma states that every write performed by the kernel lands in the declared output bu

<code>lemma writes_in_outputs : Prop :=
  ∀ (w : Write) (θ : Instance), w.guard θ →
    ∃ (T : Tensor) (i : Index), T ∈ outputs ∧
      i ∈ T.shape ∧ spec_layout T i = w.addr θ
lemma outputs_covered : Prop :=
  ∀ (T : Tensor) (i : Index), T ∈ outputs ∧
    i ∈ T.shape → ∃ (w : Write) (θ : Instance),
      w.guard θ ∧ spec_layout T i = w.addr θ
lemma reads_from_inputs : Prop :=
  ∀ (x : Read) (θ : Instance), x.guard θ →
    ∃ (T : Tensor) (i : Index), T ∈ inputs ∧
      i ∈ T.shape ∧ spec_layout T i = x.addr θ</code></pre>
## 8. ex2_approx axiom (floating-point approximation)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This axiom states the floating-point approximation guarantee for the hardware ex2 (base-2 exponential) instruction used by the softmax/attention kernels: the computed value is within a bounded number of ulps of the exact value. It is the bridge between the real-valued specification and the bounded-round-off layer (L4).

Code: This axiom states the floating-point approximation guarantee for the hardware ex2 (base-2

<code>axiom ex2_approx (x : FP32) :
  let expected := FP32.round(2^x)
  let approx := ex2.approx.ftz.f32(x)
  |approx - expected| ≤ 2 * FP32.ulp(expected)</code></pre>
## 9. PTX snippet (mul.f32 etc.)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This is a raw PTX snippet from the paper (a rotary-embedding kernel body): it loads the left/right K halves and the cos/sin tables and multiplies them. It illustrates the PTX layer the verifier targets — registers, scoped loads, and arithmetic — before any SASS exists.

Code: This is a raw PTX snippet from the paper (a rotary-embedding kernel body): it loads the le

<code> %x, %rK_left, %cos;
 %y, %rK_right, %sin;
 %z, %x, %y;
 %out, %z;</code></pre>
## 10. CUDA append_kv kernel (half-precision KV cache append)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This CUDA append_kv kernel appends a new key/value to a paged KV cache in half precision, using the FastDivmod trick to avoid a division per page lookup. It is the production kernel whose correctness (append_kv_correct) the paper proves at the PTX level.

Code: This CUDA append_kv kernel appends a new key/value to a paged KV cache in half precision,

<code>void append_kv(half *k, half *k_cache, ...) {
  __shared__ half k_smem[2][kBlockN][kHeadDim];
  __shared__ mbarrier mbar_full[2], mbar_empty[2];
  if (threadIdx.x == 0) {                   // producer
    for (np = 0; np = 128) {           // consumers
    for (nc = 0; nc < N; ++nc) {
      mbar_full[nc%2].wait((nc/2)%2);
      // calling Figure 1's buggy apply_K_contiguous
      apply_K_contiguous(k_smem[nc%2], k_cache, ...);
      mbar_empty[nc%2].arrive();
    }
    bar_AppendKV.arrive();
}}</code></pre>
## 11. Producer/consumer warp pipeline (CUDA)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This producer/consumer warp-pipeline skeleton shows the mbarrier wait/arrive pattern between producer and consumer warps: the producer fills a tile and signals; the consumer waits on the parity bit and drains it. It is the structure SentryWard's well-synchronization check targets.

Code: This producer/consumer warp-pipeline skeleton shows the mbarrier wait/arrive pattern betwe

<code>// producer

for (int ptile = blockIdx.x;
     ptile < total_blocks;) {
  
  ...  // load Q, K, V
  int next = atomicAdd(
    tile_count_semaphore, 1)
    + gridDim.x;
  
  bar_empty.sync();
  *tile_count_smem = next;
  bar_full.arrive();
  
  ptile = next; }</code></pre>
## 12. Triton-style tiled loop
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This Triton-style tiled loop performs a row-wise reduction (softmax numerator/denominator) over blocks of size B, rescaling the running maximum and sum as new blocks arrive — the online-softmax pattern that avoids a second pass over the row.

Code: This Triton-style tiled loop performs a row-wise reduction (softmax numerator/denominator)

<code>for (start = 0; start < n; start += ) {
  x = X[row, start : start+B];
  ; }</code></pre>
## 13. FlashAttention forward kernel skeleton (sm_90)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

T<div class="takeaways">**Takeaways — TxVerify**- TxVerify verifies compiled production kernels at the PTX level.- Race-freedom and functional correctness are stated against the same spec layer as other tools.- README samples are starting points; claims need the paper's evaluation context.</div>
his is the FlashAttention forward-kernel skeleton for sm_90 (Hopper): shared-memory tiling, the online softmax state (running max m and sum d), and the rescaling step when a new block raises the maximum. It is the kernel class whose synchronization the paper's mbarrier propositions govern.

Code: void FlashAttnFwdSm90(...) {

<code>void FlashAttnFwdSm90(...) {
  __shared__ mbarrier bar_V, bar_O; // init: phase = 0
  if (tid = 128) {          // consumers
    for (int w = 0; w  1
}}}</code></pre>
# TxVerify — README code samples
<p class="src">Source: [https://github.com/mlc-ai/tx-verify](https://github.com/mlc-ai/tx-verify) README (fetched 2026-12-06)

## bash

These are the TxVerify build/run commands: fetch the Lean cache, then run the build script that verifies the compiled PTX of the target kernels. They show how a user invokes the verifier end-to-end.

<code>lake exe cache get
Tools/build.sh                                  # lake --wfail build, serialized
lake env lean Tests/Kernel/Statements.lean             # theorem statements and axioms
lake env lean Tests/Kernel/Contract.lean               # contract text (rerun after comment-only edits)
TXVERIFY_BUILD=1 env -u PYTHONPATH python3 -m pytest -q -p no:cacheprovider tests
python3 Tools/contract_index.py --check         # rule index in Core/README.md
python3 Tools/coredoc.py --check                # docs/core is current
python3 Tools/reading_uses.py --lean            # interpretation disclosures
pre-commit run --all-files                      # text checks, quotes, lint</code></pre>
# SentryWard — README code samples
<p class="src">Source: [https://github.com/gpu-verifier/sentryward](https://github.com/gpu-verifier/sentryward) README (fetched 2026-12-06)

## bash

These are the SentryWard install and invocation commands: install the package, then run the synchronization/race/lifetime checks against a kernel library. They illustrate the tool's command-line surface.

<code>pip install sentryward                # the synchronization check, including race freedom
pip install "sentryward[reference]"   # adds PyTorch for reference equivalence</code></pre>
## bash
<p class="code-expl" data-expl="1">This SentryWard example runs the synchronization check (including the well-synchronization and race-freedom obligations) over a kernel, showing the verifier's check categories in one command.

<code># Run the synchronization check, including race freedom
sentryward kernel.ptx --input input.json > output.json

# Override one analysis assumption for this invocation
sentryward kernel.ptx --input input.json --assume order_independent_atomics

# Accepted keys and repository defaults
sentryward --list-assumptions

# Also check equivalence to a PyTorch reference
sentryward kernel.ptx \
  --input input.json \
  --reference reference.py \
  --reference-binding reference_binding.json \
  --timeout 500 \
  --memory-limit-mib 81920 > output.json</code></pre>
## python
<p class="code-expl" data-expl="1">This<div class="takeaways">**Takeaways — SentryWard**- SentryWard targets warp-specialized kernels where producer/consumer hand-off dominates.- Barrier and shared-memory modeling is the technical center of gravity.- Its samples show the concurrency model explicitly, unlike purely functional checkers.</div>
 Python example drives SentryWard programmatically: import the verifier, call verify on a kernel, and inspect the result — the library API surface for embedding the checks in a build pipeline.

Code: ThisTakeaways — SentryWardSentryWard targets warp-specialized kernels where producer/consu

<code>from sentryward import verify

result = verify(
    "kernel.ptx",
    input="input.json",
    reference="reference.py",                    # optional
    reference_binding="reference_binding.json",  # optional
    timeout_seconds=500,
    memory_limit_mib=None,                       # default budget: 90% of the memory the process may use
    assumptions={"order_independent_atomics": True},  # optional
)
print(result["result"], result["checks"])</code></pre>
## sh
<p class="code-expl" data-expl="1">These MojoProof setup commands install the package with its reference-dependency extra and create a virtualenv, the first steps toward machine-checking a compiled Mojo kernel.

`python -m pip install ".[reference]"`</pre>
## sh
<p class="code-expl" data-expl="1">These MojoProof build commands create the Lean environment and run the example kernels, showing how the proofs are built and exercised from a clean checkout.

<code>make venv
build/venv/bin/python -m pip install ".[reference,dev]"
make rerun-examples</code></p<div class="takeaways">**Takeaways — MojoProof**- MojoProof machine-checks compiled Mojo kernels in Lean.- It tests whether non-CUDA front ends can reach the same assurance level.- Treat sample proofs as existence proofs for the flow, not kernel guarantees.</div>
re>
## sh
<p class="code-expl" data-expl="1">This MojoProof command reruns the example kernels with custom run arguments, illustrating how the proof artifacts are regenerated against different kernel configurations.

`make rerun-examples EXAMPLE_RUN_ARGS="--name pytorch__aten_MultiMarginLoss__sm_100a --timeout 500"`</pre>
# MojoProof — README code samples
<p class="src">Source: [https://github.com/Robertboy18/MojoProof](https://github.com/Robertboy18/MojoProof) README (fetched 2026-12-06)

## sh

This fetches a reference file (a Lean toolchain or source) from GitHub, illustrating the bootstrap step for reproducing the verification environment.

<code>curl [https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh](https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh) -sSf | sh
source ~/.elan/env
git clone [https://github.com/Robertboy18/MojoProof](https://github.com/Robertboy18/MojoProof)
cd MojoProof
lake exe cache get
lake build</code></pre>
## lean
<p class="code-expl" data-expl="1">This MojoProof example imports a verified kernel module (Vsub) and prints its axioms, showing how a consumer checks exactly which assumptions a proved kernel relies on.

<code>import MojoProof.Kernels.Vsub

#print axioms MojoProof.Kernels.vadd.correct
#print axioms MojoProof.Kernels.vsub.correct</code></pre>
## sh
<p class="code-expl" data-expl="1">This command type-checks the Axioms.lean file with the project's Lean toolchain, the standard way to confirm the axiom set a proof depends on.

`lake env lean Axioms.lean`</pre>
# lean_kernel_verify (Meta) — README code samples
<p class="src">Source: [https://github.com/facebookresearch/lean_kernel_verify](https://github.com/facebookresearch/lean_kernel_verify) README (fetched 2026-12-06)

## code

This lean_kernel_verify (Meta) example shows the input layout — kernel sources plus a case file on a public host — that the PTX→KIR→Lean pipeline consumes to produce its P0/P1 evidence.

<code>kernel sources + case file (public host entry point, config, small concrete inputs)
  |  host adapter (frontend/ttgir/: TLX/Triton, frontend/cute/: CuTe DSL): the real
  |  host code and compiler on a CPU, device queries patched, launches recorded
  v
the PTX of every compiled kernel + every launch (grid, block, cluster, parameters,
decoded TMA descriptors)
  |  frontend/ptx/: one PTX op table and program slicing for every kernel language; an
  |  instruction it has no row for, or cannot translate exactly, stops the variant
  v
KIR (JSON): roles, structured control flow, exact-width integer expressions, events
  |  frontend/kir.py checks the contract; frontend/emit_lean.py writes Lean
  v
lean/KV: every role of every CTA evaluated per input into event traces, then per spec
  |  the theorem KV.Holds .<spec> kernel input or its negation
  v
report.md / report.json: a verdict per (variant, input, spec), findings at source file:line</code></pre>
## bash
<p class="code-expl" data-expl="1">These are the lean_kernel_verify setup commands: clone the repository and run the verification suite, illustrating how Meta's pipeline is invoked from source.

<code>git clone [https://github.com/facebookresearch/lean_kernel_verify](https://github.com/facebookresearch/lean_kernel_verify)
cd lean_kernel_verify
export LEAN_TOOLCHAIN_DIR=/path/to/lean-4.34.0-linux   # or Lean 4.34.0's lean on PATH

python3 -I scripts/lkv.py check tests/lean/pipeline_ok.kir.json \
  tests/lean/floor_tile_tail.kir.json --out /tmp/lkv_check</code></pre>
## code
<p class="code-expl" data-expl="1">This is a lean_kernel_verify run log: the pipeline reports 0 failures and 0 errors across its evidence classes, the output format users see when a kernel passes the P0/P1 checks.

<code>[lkv] lean 1/2 pipeline_ok: 0 FAIL, 0 ERROR, 0 UNDECIDED, 15 notes (0.4 s)
[lkv] lean 2/2 floor_tile_tail: 2 FAIL, 0 ERROR, 0 UNDECIDED, 0 notes (0.5 s)
...
[lkv] result: FAIL (exit status 1); FAIL: 2 certain violation(s) (P0-3: 2)</code></pre>
## bash
<p class="code-expl" data-expl="1">This runs the full Lean test suite for the verification harness, the regression entry point for the project's proofs.

<code>tests/lean/run_all.sh                    # Lean layer: verdicts, counterexamples and notes of every KIR fixture
python3 -I tests/ptx/test_translate.py   # PTX translator, pure Python (also the other tests/ptx/test_*.py but test_gpu_*)
python3 -I tests/e2e/test_e2e.py Unit    # lkv.py's reading of Lean's output, its report and command line</code></pre>
## code
<p class="code-expl" data-expl="1">This shows the agent-skill packaging (SKILL.md) that wraps the same verification workflow for AI coding agents, illustrating how the harness is exposed to automated tooling.

<code>SKILL.md       the same workflow as an Agent Skill, for coding agents
frontend/      Layer 1: ptx/ (the PTX translator, one for every kernel language),
               ttgir/ (TLX/Triton) and cute/ (CuTe DSL): the host adapters and their KIR
               assembly, with the legacy IR translators; kir.py (the KIR contract),
               emit_lean.py (KIR to Lean)
lean/KV/       Layer 2: the KIR AST, the evaluator and the specs (Spec/)
scripts/       lkv.py (run, check, export) and the Lean build and check scripts
references/    the documentation below
tests/         lean/ (Lean layer), ptx/ (PTX translator), ttgir/ and cute/ (host adapters),
               e2e/ (lkv.py end to end)</code></pre>
<p class="back">[← back to findings](findings-qwen4-35B-A3B.html)

## 3.8 Common functions side-by-side: Lean vs Python vs Triton

The same mathematical function — matmul, softmax, attention — written three ways: a Python reference (the semantics a consumer expects), a Triton kernel (what runs on the GPU), and the Lean specification (what a prover checks). Python/Triton blocks marked *canonical* were written for this survey; blocks marked *real* are copied from the TensorLean paper (arXiv:2612.05654v1). The semantic deltas between the columns are exactly the verification obligations of [§3.6](#s3math): accumulation order, tolerance, and synchronization.

### Matmul (GEMM): C = A·B

<b>Python reference</b> (canonical, written for this survey) — the loop order *is* the semantics; FP addition is not associative (§3.6):

This Python reference implements textbook matmul with an explicit sequential accumulation order, making the order-of-operations semantics explicit — the semantics a verifier must capture and a tensor-core backend may reorder.

Code: This Python reference implements textbook matmul with an explicit sequential accumulation

<code>import numpy as np

def matmul_reference(A: np.ndarray, B: np.ndarray) -> np.ndarray:
    M, K = A.shape; _, N = B.shape
    C = np.zeros((M, N), dtype=A.dtype)
    for i in range(M):
        for j in range(N):
            acc = A[i, 0] * B[0, j]
            for k in range(1, K):
                acc += A[i, k] * B[k, j]   # sequential order IS the semantics
            C[i, j] = acc
    return C</code></pre>
<p class="small"><b>Triton kernel</b> (canonical) — block-tiled; <span class="mono">tl.dot</span> accumulates in FP32 on tensor cores, whose intra-instruction reduction order is hardware-defined (the §5.2 gap):

This Triton kernel is block-tiled and accumulates with tl.dot into an FP32 accumulator; the tensor-core reduction order inside tl.dot is hardware-defined, which is the accumulation-order gap discussed in §5.2.

Code: Triton matmul kernel (canonical) — block-tiled, FP32 accumulation

<code>@triton.jit
def matmul_kernel(a_ptr, b_ptr, c_ptr, M, N, K,
                  BM: tl.constexpr, BN: tl.constexpr, BK: tl.constexpr):
    pid_m, pid_n = tl.program_id(0), tl.program_id(1)
    offs_m = pid_m * BM + tl.arange(0, BM)
    offs_n = pid_n * BN + tl.arange(0, BN)
    offs_k = tl.arange(0, BK)
    acc = tl.zeros((BM, BN), dtype=tl.float32)      # FP32 accumulator
    for k in range(0, tl.cdiv(K, BK)):
        a = tl.load(a_ptr + offs_m[:, None]*K + (k*BK+offs_k)[None, :])
        b = tl.load(b_ptr + (k*BK+offs_k)[:, None]*N + offs_n[None, :])
        acc = tl.dot(a, b, acc)                       # tensor-core MMA
    tl.store(c_ptr + offs_m[:, None]*N + offs_n[None, :], acc)</code></pre>
<p class="small"><b>Lean specification</b> (real, TensorLean paper) — the kernel contract as a <span class="mono">Prop</span>; note the explicit dimension guards and the layout-mapped memory state:

This real TensorLean specification states the kernel contract as Lean propositions with explicit dimension guards and layout-mapped memory state, fixing the mathematical semantics independently of any tiling or thread mapping.

Code: Lean specification (real, TensorLean paper) — kernel contract

<code>let kHeadDim := 96; let D := 80; let r := 80
∀ head (d: ℕ), d < kHeadDim/2 + r/2 →
  k_cache[head*D+d] ↦
    if d < D then rotary(k, ...)[head][d]
             else 0</code></pre>
<p class="small">…wrapped in the top-level correctness predicate (real, TensorLean paper):

This is the top-level kernel correctness predicate: for every input and state, the kernel's output must match the mathematical specification and the mutated memory state must match the specification, under the requires-precondition. It composes the safety, progress, and functional-correctness obligations into one statement the prover discharges per kernel.

Code: Correctness predicate for PTX kernels (real, TensorLean paper)

<code>def Correctness_PTX (kernel : PTX) : Prop :=
  ∀ (input : In) (state : State),
  let output := spec_math(input, state)
  let state' := spec_mut(input, state)
  { requires(input, state) ∧
    (∀ i, mem[spec_layout(input)(i)] = input[i]) ∧
    (∀ i, mem[spec_layout(state)(i)] = state[i]) }
  kernel
  { (∀ i, mem'[spec_layout(output)(i)]  output[i]) ∧
    (∀ i, mem'[spec_layout(state)(i)]  state'[i]) ∧
    (∀ addr ∉ spec_layout(output) ∪ spec_layout(state),
       mem'[addr] = mem[addr]) }</code></pre>
<p class="small"><b>Semantic delta:</b> Python fixes one sequential order; Triton/tensor cores may reduce in a different (hardware-defined) order; the Lean spec states the mathematical sum and bounds the deviation (γ<sub>n</sub>, §3.6) — which is why a PTX-level proof must not assume accumulation order (§5.2).

### Softmax: y<sub>i</sub> = exp(x<sub>i</sub> − m) / Σ<sub>j</sub> exp(x<sub>j</sub> − m)

<b>Python reference</b> (canonical) — the max-subtraction is the numerical-stability contract:

This PyTorch reference computes a numerically stable softmax by subtracting the row maximum before exponentiation, preventing overflow; the stability contract (max-subtraction) is what the Triton and Lean versions must preserve.

Code: This PyTorch reference computes a numerically stable softmax by subtracting the row maximu

<code>import torch

def softmax_reference(x: torch.Tensor, dim: int = -1) -> torch.Tensor:
    x = x - x.max(dim=dim, keepdim=True).values   # prevent exp overflow
    e = torch.exp(x)
    return e / e.sum(dim=dim, keepdim=True)       # sums to 1 (± round-off)</code></pre>
<p class="small"><b>Triton kernel</b> (real, TensorLean paper) — the *online* (rescaled) form: a new row max rescales the running denominator, so no second pass is needed:

This Triton-style tiled loop performs a row-wise reduction (softmax numerator/denominator) over blocks of size B, rescaling the running maximum and sum as new blocks arrive — the online-softmax pattern that avoids a second pass over the row.

Code: Triton softmax kernel (real, TensorLean paper) — online rescaling form

<code>for (start = 0; start < n; start += ) {
  x = X[row, start : start+B];  m_new = max(m, );
  d = d *  + ;
  m = m_new; }</code></pre>
<p class="small"><b>Lean specification</b> (illustrative, written for this survey — the shape used by the surveyed systems):

This illustrative Lean specification lists the obligations a softmax kernel must satisfy: positivity, sum-to-one within tolerance, monotonicity in the input, and boundedness — the property set a verifier would discharge.

Code: Lean specification (illustrative) — obligations a softmax kernel must satisfy

<code>-- illustrative: the obligations a softmax kernel must satisfy
def softmax_correct (x : Row FP32) (y : Row FP32) : Prop :=
    (∀ i, 0 ≤ y i) ∧                          -- positivity
    (|Σ i, y i - 1| ≤ ε) ∧                      -- sums to 1 within tolerance
    (∀ i j, x i ≤ x j → y i ≤ y j) ∧           -- monotone in x
    (∀ i, y i ≤ 1)                               -- bounded</code></pre>
<p class="small"><b>Semantic delta:</b> the online rescaling changes the FP evaluation order versus the two-pass Python form; exp is transcendental, so each evaluation carries up to 1 ulp — the spec bounds the total deviation rather than fixing an order.

### Attention: softmax(QK<sup>⊤</sup>/√d)·V

<b>Python reference</b> (canonical):

This PyTorch reference computes a numerically stable softmax by subtracting the row maximum before exponentiation, preventing overflow; the stability contract (max-subtraction) is what the Triton and Lean versions must preserve.

Code: This PyTorch reference computes a numerically stable softmax by subtracting the row maximu

<code>import torch, torch.nn.functional as F

def attention_reference(q, k, v, scale=None):
    return F.scaled_dot_product_attention(q, k, v, scale=scale)</code></pre>
<p class="small"><b>Triton kernel</b> (canonical, condensed FlashAttention-style) — tiles over keys with a running max/sum and rescaling (the online softmax of the row above), plus the producer/consumer synchronization a warp-specialized kernel needs:

This Triton kernel is block-tiled and accumulates with tl.dot into an FP32 accumulator; the tensor-core reduction order inside tl.dot is hardware-defined, which is the accumulation-order gap discussed in §5.2.

Code: Triton attention kernel (canonical, condensed FlashAttention-style)

<code>@triton.jit
def attention_fwd(q_ptr, k_ptr, v_ptr, o_ptr, seqlen, d: tl.constexpr,
                  BM: tl.constexpr, BN: tl.constexpr):
    offs_m = tl.program_id(0) * BM + tl.arange(0, BM)
    m_i = tl.full((BM,), float("-inf"), tl.float32)   # running max
    l_i = tl.zeros((BM,), tl.float32)                 # running sum
    acc = tl.zeros((BM, d), tl.float32)
    for start in range(0, seqlen, BN):                 # online softmax over keys
        k = tl.load(k_ptr + (start + tl.arange(0, BN))[:, None]*d + tl.arange(0, d)[None, :])
        s = tl.dot(q_tile, tl.trans(k)) * scale
        m_new = tl.maximum(m_i, tl.max(s, 1))
        alpha = tl.exp(m_i - m_new)                    # rescale accumulator
        l_i = l_i * alpha + tl.sum(tl.exp(s - m_new[:, None]), 1)
        acc = acc * alpha[:, None] + tl.dot(tl.exp(s - m_new[:, None]), v_tile)
        m_i = m_new
    tl.store(o_ptr + offs_m[:, None]*d + tl.arange(0, d)[None, :], acc / l_i[:, None])</code></pre>
<p class="small"><b>Lean specification</b> (real, TensorLean paper) — the mbarrier synchronization predicates and the KV-cache append correctness property that a warp-specialized attention kernel must satisfy:

These mbarrier synchronization predicates (full/empty/bar-AppendKV) capture when a barrier phase is considered satisfied, tying the hardware mbarrier protocol to the happens-before order so that race-freedom follows from the protocol rather than from testing.

Code: These mbarrier synchronization predicates (full/empty/bar-AppendKV) capture when a barrier

<code>def mbar_full_sync : Prop :=                      --
 ∀ (cta : dim3) (tid np nc : ℕ), 128 ≤ tid ∧ np < N ∧ nc < N ∧
 np%2 = nc%2 ∧ np/2 = nc/2 →
 hb_sync (mbar_full[np%2]. @ ⟨cta,0,[np]⟩)
         (mbar_full[nc%2].wait @ ⟨cta,tid,[nc]⟩) ∧
 hb_sync (TMA_LOAD @ ⟨cta,0,[np]⟩)
         (mbar_full[nc%2].wait @ ⟨cta,tid,[nc]⟩)</code></pre>
<p class="code-expl" data-expl="1">This real TensorLean proposition states the KV-cache append correctness property: the appended key/value must land in the cache at the specified logical position, under the kernel's precondition.

Code: KV-cache append correctness proposition (real, TensorLean paper)

<code>def append_kv_correct : Prop :=
  ∀ (input: ... × Key × ...) (state: KCache),
  let state' := spec_mut(input, state)
  { requires ∧ mem[spec_layout(state)] = state ∧ ... }
  append_kv
  { mem'[spec_layout(state)]  state' ∧
    ∀ addr ∉ spec_layout(state), mem'[addr] = mem[addr] ∧ ... }</code></pre>
<p class="small"><b>Semantic delta:</b> attention composes all three problems — GEMM accumulation order (QK<sup>⊤</sup>), online-softmax rescaling, and producer/consumer synchronization (the mbarrier predicates above). This is why SentryWard targets exactly this kernel class, and why the happens-before model ([§3.6](#s3math)) is the load-bearing abstraction.

## 3.9 Lean cheat sheet

A compact reference for readers meeting Lean 4 here for the first time; the six conceptual pillars below are summarized from the official *Functional Programming in Lean* book (see the [executive-summary “Lean in a nutshell” tab](#ov-lean)).

| Area | Form | Meaning / notes |
|---|---|---|
| Language basics | def f (x : T) : U := e | definition (computational content; may be evaluated by #eval) |
| theorem t : P := proof / lemma | a proof of proposition P (theorem and lemma are the same kernel object) |
| structure Point where x y : Nat | product type (one constructor; accessors generated) |
| inductive Color \| red \| blue \| mix (a b : Color) | sum type with named constructors; recursion restricted to guarantee termination (§3.6) |
| class Add α where add : α → α → α / instance | overloading via type classes; resolution is automatic |
| namespace Foo … end, variable {α : Type}, example : … | scoping, implicit binders, anonymous goals |
| Functions | fun x => x + 1 | anonymous function (curried: every function takes exactly one argument) |
| (· - 1) | centered-dot shorthand for a one-argument anonymous function |
| def f \| 0 => … \| n+1 => … | pattern-matching equations; match/if branches evaluate only when needed |
| let x := e; body / do … | local definition; monadic (effectful) sequencing |
| Tactics (proof mode) | exact h, apply h, refine h ?_ | close the goal with a term / backward-reduce with a lemma / leave holes |
| rw [thm], simp, norm_num, ring, omega | rewriting; simplification; numeric normalization; ring identities; linear integer arithmetic |
| intro x, have h : P := …, show Q, calc | introduce binders; intermediate facts; change goal; chained equalities/inequalities |
| decide, native_decide | discharge decidable goals by computation (kernel-checked / native-checked — Meta's lean_kernel_verify uses native_decide) |
| aesop, omega, linarith, positivity | automation: general proof search; linear arithmetic; positivity side conditions |
| cases h, induction n, constructor, use w | case analysis; induction on datatypes; split ∧/∃ goals; witness introduction |
| exfalso, by_contra h | proof by contradiction |
| sorry ⚠ | admits the goal — the only way to “prove” something false; every surveyed system is fail-closed against it |
| Common type classes | Add Mul LE LT Ord BEq ToString | arithmetic, ordering, equality-testing, printing |
| Monad Applicative Functor | effectful sequencing (the book devotes chapters 4–6 to this) |
| DecidableEq Decidable | computable decision procedures (what decide needs) |
| Mathlib essentials | Nat Int Fin, List Array Option Sum | core data types; Fin n for bounded indices (kernel shapes, head dims) |
| Finset.sum + BigOperators | finite sums — the language of GEMM specs and tolerance bounds |
| Real NNReal, filters/topology | analysis for the numerical-semantics layer (round-off, limits) |
| GPU-verification patterns | inductive hb : Node → Node → Prop (po/sync/trans) | the happens-before relation as an inductive predicate (real TensorLean pattern; §3.6) |
| def race … : Prop, tolerance ≈ε, fail-closed scope | data-race predicate; floating-point approximation relation; reject undocumented instructions |

Further reading: *Functional Programming in Lean* (lean-lang.org) · *Theorem Proving in Lean 4* (leanprover.github.io) · *Mathematics in Lean* · Mathlib documentation · the Lean manual. Source code for the book: [github.com/leanprover/fp-lean](https://github.com/leanprover/fp-lean).

### Key takeaways — Section 3

    - Layering is what makes the methodology portable: the stable contract (L1) and the mathematical spec (L3) outlive any particular silicon; the concurrency model (L2) is the most transferable single idea.
    - Every system proves something *about a model* — the fidelity of the mechanized semantics, the lowering to native code, and the silicon itself remain trusted assumptions (Table 3.1).
    - The numerical layer (L4) is where hardware genuinely diverges: FP addition is non-associative, so GEMM accumulation order is a semantic choice that must be specified or bounded, not assumed (§3.6 worked examples).
  

<a id="s4"></a>
# 4. Formal verification results

## 4.1 TensorLean: production scale

TensorLean reports the largest evaluation to date: <b>2,078 kernel instances</b> covering all <b>143 kernels</b>
(80.8K source lines) of FlashAttention-2/-3/-4, DeepSeek DeepGEMM, and LinkedIn Liger Kernel, deployed in PyTorch,
vLLM, SGLang, DeepSeek-V3.2/V4 across Ampere, Hopper, and Blackwell. Results:

  - <b>2,068 (99.5%) instances supported</b>; <b>1,180 proved correct</b> end-to-end (race freedom, termination,
  functional correctness, FP tolerance) in a median of 40 seconds and at most 78 minutes per instance.
  - <b>66 unique, previously unknown bugs</b> uncovered across 888 of the remaining instances, in all three
  libraries: incorrect algorithms, numerical bugs, uninitialized memory, memory-access errors, data races,
  non-termination, and undefined behavior. 57 of 66 directly corrupt outputs or crash in real execution; the
  remaining 9 are latent races/deadlocks/UB not triggered under current <span class="mono">ptxas</span> or hardware
  scheduling. All 66 were reported upstream; several correspond to filed issues (e.g., FlashAttention #3014 KV-cache
  corruption, #3261 unawaited <span class="mono">tcgen05.ld</span>).
  - <b>Bug amplification structure:</b> 30 of 66 bugs live in shared library code or duplicated inlined code and
  therefore corrupt multiple kernels/instances (one DeepGEMM 2D-TMA-store race affects every masked-grouped
  instance with unaligned M; upstream tests missed it because they only test M=4096, a multiple of 128).
  - <b>Comparison:</b> on a 91-bug suite from 16 libraries, TensorLean detects <b>89/91</b> with zero misses and
  zero timeouts, while every baseline (SentryWard, Volta, FaialAA, GPUVerify, CUDA Sanitizer, cuFuzz, M2K) detects
  at most 17 by default and at most 52 even when hand-fed bug-triggering shapes.
  - <b>Effort:</b> one-time soundness proofs of 30.8K lines (Lean); per-library manual effort 1.5K–5.3K
  lines for 3.7K–43.8K lines of kernel source (0.1:1–0.5:1 proof-to-code ratio); functional correctness
  and FP tolerance dominate runtime (>70%), while race freedom and termination reduce to integer-index SMT queries.

The four mechanized theorems are the load-bearing results: <span class="thm"><span class="label">Theorem 1
(Happens-Before Graph Soundness)</span> — under conditions (1)–(7), every execution respects the static
graph.</span> <span class="thm"><span class="label">Theorem 2 (Weak-Memory Reduction)</span> — a race-free
kernel with sound, acyclic happens-before has, for every weak-memory execution, an SC execution reaching the same
final memory.</span> <span class="thm"><span class="label">Theorem 3 (Termination)</span> — Fed + NoCycle +
loop ranking functions imply every fair execution terminates.</span> <span class="thm"><span class="label">Theorem 4
(Composition)</span> — local group satisfaction plus interface compatibility compose to whole-kernel
correctness.</span>

## 4.2 TxVerify, SentryWard, cuda-oxide, MojoProof

  - <b>TxVerify</b> proves four properties (safe / progress / terminates / result-over-reals) for 13 kernels on
  <span class="mono">sm_100a</span>, from 9-instruction vector-add up to a 9,206-instruction tml-fa4 forward and
  4,897-instruction FlashAttention-4 forward, with per-kernel assumption lists (3–11 each) and an axiom audit
  of every theorem statement. TensorLean’s evaluation shows TxVerify’s per-kernel assumptions can be
  *unsound* (its <span class="mono">tcgen05.ld</span> assumption proves FA-4’s forward kernel
  race-free while TensorLean detects the unawaited-load races), illustrating the risk of assumption-based trust.
  - <b>SentryWard</b> proves well-synchronization, race freedom (swizzle-aware footprints, SMT-decided symbolic
  overlap), TMEM/barrier lifetimes, and PyTorch-reference equivalence over reals for Blackwell PTX; it has found
  real synchronization bugs in popular libraries (signal-before-write-complete; buffer reused while tensor core
  reads) and can prove synchronization operations *redundant* when the kernel still verifies without them.
  - <b>cuda-oxide</b> demonstrates that compile-time Lean verification need not cost throughput: a verified
  2-CTA persistent BF16 GEMM on B200 runs at 2.118 PFLOP/s, within 0.01–0.15% of the unchecked build,
  with 27 proven checks erased and zero spills.
  - <b>MojoProof</b> proves schedule independence (confluence) for every program, kernel theorems for vector
  add/mul/sub and Modular’s naive matmul at every stride, layout algebra laws, and FP error bounds for sums,
  butterflies, Welford statistics, softmax, layer norm, and RMS norm; it has filed 37 issues against Mojo/MAX.

## 4.3 What the results establish

Three conclusions follow from the aggregate results. <b>First</b>, formal verification of production kernels is now
empirically viable: the bottleneck is specification effort (dominated by memory layouts), not proof search.
<b>Second</b>, the bugs found are exactly the classes testing cannot reach: shape-dependent corruption (D=80 vs.
kHeadDim=96), latent races masked by <span class="mono">ptxas</span> reconvergence, NaN propagation through masked
softmaxes, and cross-CTA races on unaligned tile stores. <b>Third</b>, the tools disagree about <em>what counts as
proved</em> when an ISA is vague (TensorLean’s Theorem 2 vs. TxVerify’s assumptions vs.
SentryWard’s unmodeled fences) — a preview of the cross-hardware problem, where the “vague”
regions are larger.

## 4.4 Bug & issue ledger

Every bug and potential issue reported as found *by* formal verification in the surveyed work, with where it was found and assessed severity/likelihood. Rows marked (assessed) are severity/likelihood judgements made for this survey, not figures reported by the original sources.

- Results are ledgered as found bugs, potential issues, and abstraction-inherent risks separately.- Counts depend on kernel corpus and spec strength; compare like with like.- The ledger distinguishes tool-found defects from risks the PTX abstraction itself creates.

# Bug & issue ledger: formal verification of GPU / tensor kernels

tensorverify survey — compiled 2026-12-06. Sources fetched live: arXiv:2612.05654v1 (TensorLean paper), github.com/TensorLean/TensorLean, github.com/Robertboy18/MojoProof (incl. `docs/found-bugs.md`), github.com/mlc-ai/tx-verify, github.com/gpu-verifier/sentryward, github.com/facebookresearch/lean_kernel_verify.

<a id="table-1-bugs-and-potential-issues-found-using-formal-verification-methods"></a>
# Table 4.1. Bugs and potential issues found using formal verification methods

| ID | Bug / issue | Found by (tool/paper) | Where found (kernel/component) | Type | Severity (assessed) | Likelihood (assessed) | Status |
|---|---|---|---|---|---|---|---|
| TL-001 | flash_attn_varlen_func with a paged KV cache whose page table has no column crashes with an illegal memory access (SM90) #3165 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_varlen_func (paged KV, SM90) | Memory access error | High | Medium | Reported upstream |
| TL-002 | Paged KV cache with page_table.shape[1] * page_size >= 2**31 crashes with an illegal memory access (SM90): the forward kernel’s key count overflows 32 bits #3166 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — forward kernel (paged KV, SM90) | Numerical bug, Memory access error, Undefined behavior | High | Low | Reported upstream |
| TL-003 | compute_block_sparsity: data race on reduction_buffer can drop blocks with unmasked keys #3195 #3196 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — compute_block_sparsity (block-sparse) | Data race | High | Medium | Reported upstream |
| TL-004 | SM100 backward and MLA forward initialize mbarriers from every lane of a warp (mbarrier_init without elect_one) #3197 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — SM100 backward and MLA forward (mbarrier init) | Undefined behavior | Medium | Medium | Reported upstream |
| TL-005 | Latent data race in the sparse MLA backward’s dKGemmKernel (SM100): missing tcgen05.wait::ld before the accumulator is released to the MMA warp #3208 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — sparse MLA backward dKGemmKernel (SM100, TMEM) | Data race | Medium | Low | Reported upstream |
| TL-006 | Dangling mbarrier.arrive.expect_tx on pipeline_q full barrier at load-warp exit in FlashAttentionForwardSm100 #3258 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — FlashAttentionForwardSm100 (pipeline_q) | Incorrect algorithm implementation | High | Medium | Reported upstream |
| TL-007 | dQdQvGemmKernelH64 (SM100): missing fence.proxy.async.shared::cta between cp.async loads of sK/sV and tcgen05.mma #3260 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — dQdQvGemmKernelH64 (SM100) | Memory access error | High | Medium | Reported upstream |
| TL-008 | Latent TMEM data race in FlashAttentionForwardSm100: epilogue releases TMEM O to the MMA warp without tcgen05.wait::ld #3261 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — FlashAttentionForwardSm100 (TMEM epilogue) | Data race | Medium | Low | Reported upstream |
| TL-009 | Latent TMEM data race in FlashAttentionMLAForward1CtaSm100: correction_rescale releases O after tcgen05.st without tcgen05.wait::st #3262 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — FlashAttentionMLAForward1CtaSm100 | Data race | Medium | Low | Reported upstream |
| TL-010 | Nested barrier.cluster.arrive/wait in 2-CTA FlashAttentionMLAForwardSm100 and FlashAttentionSparseMLABackwardSm100 #3264 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — FlashAttentionMLAForwardSm100 / SparseMLABackwardSm100 (2-CTA clusters) | Non-termination, Undefined behavior | High | Medium | Reported upstream |
| TL-011 | Silent data corruption of KV cache in flash_attn_with_kvcache with non-interleaved rotary (head dim not 64/96/128/192/256) #3014 #3015 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_with_kvcache (apply_K_contiguous, RoPE) | Memory access error | High | Medium | Reported upstream |
| TL-012 | Cross-CTA data race and incorrect output and softmax_lse in split-KV flash_attn_varlen_func with seqused_q but no cu_seqlens_q #3104 #3105 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — split-KV flash_attn_varlen_func | Uninitialized memory, Memory access error, Data race | High | Medium | Reported upstream |
| TL-013 | flash_attn_with_kvcache does not append the new keys that no query attends to #3136 #3137 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_with_kvcache | Uninitialized memory | High | Medium | Reported upstream |
| TL-014 | flash_attn_combine crashes with "misaligned address" on out_partial / out views that pass its checks #3138 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_combine | Memory access error | High | Medium | Reported upstream |
| TL-015 | flash_attn_with_kvcache with an empty page table silently out-of-bound reads, and returns a wrong result #3142 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_with_kvcache (empty page table) | Memory access error | High | Low | Reported upstream |
| TL-016 | Backward: int overflow in the fp32 accumulators’ strides, sizes and block offsets (illegal memory access at batch 2 × 32 heads × 512K tokens) #3151 #3152 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — backward (fp32 accumulator strides) | Memory access error, Undefined behavior | High | Medium | Reported upstream |
| TL-017 | prepare_varlen_num_blocks_kernel divides by zero when no batch has a key #3184 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — prepare_varlen_num_blocks_kernel | Undefined behavior | Medium | Low | Reported upstream |
| TL-018 | Combine: int overflow in ceil_div(seqlen * num_heads, kBlockM) leaves out and softmax_lse unwritten, with no error #3192 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — combine (ceil_div) | Undefined behavior | Medium | Low | Reported upstream |
| TL-019 | Latent deadlock in the Hopper forward kernel: missing __syncwarp() after the producer warp’s barrier_O.wait #3193 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — Hopper forward kernel | Non-termination | Medium | Low | Reported upstream |
| TL-020 | flash_attn_combine silently returns without writing out or softmax_lse when its kernel fails to launch (e.g. batch size > 65535) #3194 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_combine | Uninitialized memory, Undefined behavior | Medium | Low | Reported upstream |
| TL-021 | Backward ignores seqused_q and seqused_k when cu_seqlens_q and cu_seqlens_k are not given: wrong dQ, NaN dK and dV #3236 #3237 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — backward (seqused_q/seqused_k handling) | Incorrect algorithm implementation, Uninitialized memory | High | Medium | Reported upstream |
| TL-022 | Standalone flash_attn_combine returns immediately without writing out or softmax_lse when num_splits == 1 #3243 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_combine (num_splits == 1) | Uninitialized memory | High | Medium | Reported upstream |
| TL-023 | Paged KV cache signed 32-bit int overflow in seqlen_k and ceil_div(seqlen_k, kBlockN) near 2^31 tokens #3269 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — paged KV (seqlen_k, near 2^31) | Numerical bug, Memory access error, Undefined behavior | Medium | Low | Reported upstream |
| TL-024 | 32-bit int overflow in stride_LSE, stride_LSE_log2, and stride_dPsum batch strides (h * seqlen_q >= 2^31) causes out-of-bounds reads and writes #3270 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — backward (stride_LSE / stride_dPsum) | Memory access error, Undefined behavior | Medium | Low | Reported upstream |
| TL-025 | Incorrect softmax_lse of causal ALiBi attention in flash_fwd_kernel and flash_fwd_splitkv_kernel #3001 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_fwd_kernel / flash_fwd_splitkv_kernel (causal ALiBi) | Incorrect algorithm implementation, Numerical bug | High | Medium | Reported upstream |
| TL-026 | Memory corruption and incorrect softmax_lse when flash_fwd_splitkv_kernel early returns #3004 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_fwd_splitkv_kernel (early return) | Uninitialized memory, Memory access error | High | Medium | Reported upstream |
| TL-027 | Incorrect softmax_lse from flash_attn_varlen_func in GQA decoding with paged KV #3039 #3040 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_varlen_func (GQA decoding, paged KV) | Memory access error | High | Medium | Reported upstream |
| TL-028 | flash_attn_with_kvcache: wrong output with cache_leftpad and no cache_seqlens (even-MN kernels attend past each sequence’s end) #3075 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_with_kvcache (cache_leftpad) | Memory access error | High | Medium | Reported upstream |
| TL-029 | 32-bit offsets overflow: the LSE, the split-KV accumulators, the split-KV key/value step, the combine kernel’s rows #3096 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — split-KV / combine (32-bit offsets) | Numerical bug, Memory access error | Medium | Low | Reported upstream |
| TL-030 | flash_attn_with_kvcache: the length of cache_batch_idx is not checked #3097 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_with_kvcache (cache_batch_idx) | Memory access error | Medium | Medium | Reported upstream |
| TL-031 | 32-bit offsets of softmax_d and softmax_lse overflow in the backward kernels and the forward kernel #3162 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — backward & forward (softmax_d/softmax_lse offsets) | Numerical bug, Memory access error | Medium | Low | Reported upstream |
| TL-032 | The split-KV combine kernel stores softmax_lse past its end when b * h * seqlen_q is not a multiple of its block size #3190 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — split-KV combine kernel | Memory access error | High | Medium | Reported upstream |
| TL-033 | out is NaN and softmax_lse is inf in rows with a masked key when softmax_scale is not positive or is below ~8.15e-39 #3191 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — forward (masked rows, softmax_scale) | Numerical bug | Medium | Low | Reported upstream |
| TL-034 | 32-bit int row-stride backward steps and dQaccum / dKVaccum strides overflow in flash_bwd_kernel.h and flash_bwd_preprocess_kernel.h #3238 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_bwd_kernel.h / flash_bwd_preprocess_kernel.h | Memory access error, Undefined behavior | Medium | Low | Reported upstream |
| TL-035 | flash_attn_with_kvcache silently fails to append new K/V rows outside the query attention window #3239 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_with_kvcache | Uninitialized memory | High | Medium | Reported upstream |
| TL-036 | 32-bit int row offsets, copy/write bounds, LSE strides, and launch grid overflow in flash_fwd_splitkv_combine_kernel #3245 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_fwd_splitkv_combine_kernel | Uninitialized memory, Memory access error, Undefined behavior | Medium | Low | Reported upstream |
| TL-037 | flash_attn_varlen_func reads block_table out of bounds and falls back to unpaged mode on a 0-column block_table #3246 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_varlen_func (block_table) | Memory access error | Medium | Low | Reported upstream |
| TL-038 | flash_attn_with_kvcache checks seqlen_q <= seqlen_k instead of seqlen_knew <= seqlen_k, rejecting valid GQA decode and missing oversized k_new #3257 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_with_kvcache (host checks) | Incorrect algorithm implementation, Memory access error | High | Medium | Reported upstream |
| TL-039 | Unpaged flash_attn_with_kvcache accesses out of bounds when cache_seqlens exceeds the KV-cache length #3259 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — flash_attn_with_kvcache (unpaged) | Memory access error | Medium | Low | Reported upstream |
| TL-040 | Paged KV cache signed 32-bit int overflow in seqlen_k and ceil_div #3266 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — paged KV (seqlen_k, ceil_div) | Numerical bug, Memory access error, Undefined behavior | Medium | Low | Reported upstream |
| TL-041 | Forward attention launches an invalid grid.x == 0 kernel instead of returning an empty tensor when seqlen_q == 0 #3267 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — forward (grid.x == 0) | Incorrect algorithm implementation | Medium | Low | Reported upstream |
| TL-042 | Backward attention fails to handle seqlen_k == 0 when seqlen_q > 0 #3278 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — backward (seqlen_k == 0) | Incorrect algorithm implementation, Uninitialized memory | Medium | Low | Reported upstream |
| TL-043 | head_dim == 0 bypasses host checks and crashes the backward kernel with an illegal memory access #3279 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | FlashAttention — backward (head_dim == 0) | Memory access error, Undefined behavior | Low | Low | Reported upstream |
| TL-044 | SM90 fp8_einsum("bhr,hdr->bhd", a, b, d, c) silently drops c and returns a @ b.T #476 #477 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | DeepGEMM — fp8_einsum (SM90) | Incorrect algorithm implementation | High | Medium | Reported upstream |
| TL-045 | 32-bit scale indices wrap in pack_fp32_into_ue8m0 (reads) and transpose_fp32 (writes) #490 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | DeepGEMM — pack_fp32_into_ue8m0 / transpose_fp32 | Numerical bug, Memory access error | Medium | Low | Reported upstream |
| TL-046 | SM90 masked grouped GEMMs write a group’s partial last M block into the next group’s rows, racing with that group’s stores (wrong d when M is not a multiple of BLOCK_M) #514 #515 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | DeepGEMM — masked grouped GEMMs (SM90) | Memory access error, Data race | High | Medium | Reported upstream |
| TL-047 | smxx_layout kernels (transpose_fp32, transpose_and_pack_fp32_into_ue8m0, pack_fp32_into_ue8m0) crash with CUDA_ERROR_MISALIGNED_ADDRESS on valid contiguous scale-factor slices whose data_ptr() is not 16-byte aligned #518 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | DeepGEMM — smxx_layout kernels | Memory access error | High | Medium | Reported upstream |
| TL-048 | SM90 fp8_fp4_mqa_logits reads up to 12 bytes past kv_sf when seq_len_kv % 4 != 0 #524 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | DeepGEMM — fp8_fp4_mqa_logits (SM90) | Memory access error | Medium | Medium | Reported upstream |
| TL-049 | Latent data race in SM100 MQA logits: zero-split tasks issue tcgen05.cp without tcgen05.commit #528 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | DeepGEMM — MQA logits (SM100) | Data race | Medium | Low | Reported upstream |
| TL-050 | SM90 fp8_fp4_paged_mqa_logits and metadata kernels read out of bounds when all context_lens == 0 #530 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | DeepGEMM — fp8_fp4_paged_mqa_logits / metadata kernels (SM90) | Memory access error | Medium | Low | Reported upstream |
| TL-051 | 32-bit unsigned index overflow on sqr_sum in SM90/SM100 tf32_hc_prenorm_gemm when num_splits * m > 2^32 #532 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | DeepGEMM — tf32_hc_prenorm_gemm (SM90/SM100) | Numerical bug, Memory access error, Data race | Medium | Low | Reported upstream |
| TL-052 | FP16 underflow and overflow of E8M0 scales in _upcast_from_mxfp #12226 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Triton — _upcast_from_mxfp (compiler) | Numerical bug | Medium | Medium | Reported upstream |
| TL-053 | ThreadSync missed st.bulk, causing a data race and wrong result in chunk_intra_token_parallel kernel on Blackwell (sm_120) #2699 #2700 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | TileLang — chunk_intra_token_parallel (Blackwell sm_120) | Data race, Miscompilation | High | Medium | Reported upstream |
| TL-054 | ThreadSync missed st.bulk, causing a data race and wrong result in deepseek_nsa_mean_pooling_fwd kernel from TileOPs on Blackwell (sm_120) #2703 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | TileLang — deepseek_nsa_mean_pooling_fwd (TileOPs, Blackwell sm_120) | Data race, Miscompilation | High | Medium | Reported upstream |
| TL-055 | RuntimeError on rows wider than 65536 and NaN in _softmax_multi_block_forward_kernel #1525 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — _softmax_multi_block_forward_kernel | Incorrect algorithm implementation, Numerical bug | Medium | Medium | Reported upstream |
| TL-056 | Experimental embedding kernels overflow int32 row offsets (illegal memory access past 2^31 output elements) #1570 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — experimental embedding kernels | Numerical bug, Memory access error | Medium | Low | Reported upstream |
| TL-057 | Row loops for i in range(0, n_cols, BLOCK_SIZE) wrap their int32 counter when n_cols is just below 2^31 (non-terminating loop and illegal memory access) #1573 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — row loops (int32 counter) | Numerical bug, Memory access error, Non-termination | High | Low | Reported upstream |
| TL-058 | _l2_swizzle in mlp.py counts tiles in int32 (wrong tile mapping when S or hidden_dim is within a block of 2^31) #1658 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — _l2_swizzle (mlp.py) | Numerical bug, Uninitialized memory, Memory access error | Medium | Low | Reported upstream |
| TL-059 | Multi-token attention mask kernels overflow int32 batch offsets (batch_id * stride_b) past 2^31 #1659 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — multi-token attention mask kernels | Numerical bug, Memory access error | Medium | Low | Reported upstream |
| TL-060 | Cross entropy, fused CE+TVD and GRPO’s log-softmax return NaN when a row’s first block of logits is all -inf #1660 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — cross entropy / fused CE+TVD / GRPO log-softmax | Numerical bug | Medium | Low | Reported upstream |
| TL-061 | Vocab-parallel CE treats every target of the rank whose shard crosses 2^31 as off-rank (vocab_start + n_cols wraps in int32) #1661 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — vocab-parallel CE | Numerical bug | Medium | Low | Reported upstream |
| TL-062 | GroupNorm kernels overflow int32 sample offsets (batch_idx * X_row_stride) past 2^31 elements #1692 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — GroupNorm kernels | Numerical bug, Memory access error | Medium | Low | Reported upstream |
| TL-063 | Qwen2-VL M-RoPE kernel overflows int32 cos/sin section offset (bs * sl * hd) at 2^31 elements #1693 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — Qwen2-VL M-RoPE kernel | Numerical bug, Memory access error | Medium | Low | Reported upstream |
| TL-064 | Experimental mm_int8int2 matmul kernel overflows int32 row offsets past 2^31 elements #1727 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — mm_int8int2 matmul (experimental) | Numerical bug, Memory access error | Medium | Low | Reported upstream |
| TL-065 | Fused neighborhood attention and mask kernels overflow int32 batch, head, and row offsets past 2^31 #1728 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — fused neighborhood attention / mask kernels | Memory access error | Medium | Low | Reported upstream |
| TL-066 | mHC Sinkhorn forward and backward kernels overflow int32 pid * stride_hn offsets past 2^31 #1729 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — mHC Sinkhorn forward/backward | Memory access error | Medium | Low | Reported upstream |
| TL-067 | _triton_rope overflows int32 batch offset (sl * cos_row_stride) when cos_bs > 1 #1730 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — _triton_rope | Numerical bug, Memory access error | Medium | Low | Reported upstream |
| TL-068 | Fused MoE kernels overflow int32 token/expert strides and loop bounds in fused_moe_kernels.py #1731 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — fused MoE kernels | Numerical bug, Memory access error, Non-termination | Medium | Low | Reported upstream |
| TL-069 | _attn_res_fwd_kernel and _attn_res_bwd_kernel overflow int32 block offsets (i * n_tokens) past 2^31 #1733 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | Liger Kernel — _attn_res_fwd_kernel / _attn_res_bwd_kernel | Numerical bug, Memory access error | Medium | Low | Reported upstream |
| TL-070 | MHCPostKernel: shared-memory write-write race due to wrong stride in x_out_shared indexing #1584 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | TileOPs — MHCPostKernel (shared memory) | Data race | High | Medium | Reported upstream |
| TL-071 | BatchNormFwdTrainKernel: intra-block global memory read-write race caused by missing barrier #1727 #1728 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | TileOPs — BatchNormFwdTrainKernel (global memory) | Data race | High | Medium | Reported upstream |
| TL-072 | EngramGateConvBwdKernel: inter-block global memory read-write race #1729 #1730 | TensorLean (arXiv 2612.05654 §6.2; repo bug table) | TileOPs — EngramGateConvBwdKernel (global memory) | Data race | High | Medium | Reported upstream |
| MJ-001 | #7735 Rows of C come back as zeros for large M (M = 70000, K = 32768), because the masked tile copy’s bound wraps in int32. | MojoProof (Lean proofs over compiled Mojo/MAX) | GPU matmul (layout.tile_io) | Numerical bug (int32 wrap) | High | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-002 | #7736 Row views that start 8 bytes past a 16-byte boundary crash with CUDA_ERROR_MISALIGNED_ADDRESS. | MojoProof (Lean proofs over compiled Mojo/MAX) | TileTensor.copy_from (GPU) | Memory access error | High | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-003 | #7737 With K = 0, C is left unwritten instead of becoming the zero matrix. | MojoProof (Lean proofs over compiled Mojo/MAX) | CPU matmul | Incorrect algorithm implementation | Medium | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-004 | #7738 composition gives a wrong layout when B’s stride doesn’t divide A’s first mode. | MojoProof (Lean proofs over compiled Mojo/MAX) | Layout algebra | Incorrect algorithm implementation | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-005 | #7739 gcd(Int.MIN, n) never returns for most n, e.g. gcd(Int.MIN, 6). | MojoProof (Lean proofs over compiled Mojo/MAX) | std.math | Non-termination | Medium | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-006 | #7740 A row comes out all NaN when an additive -inf mask covers its first 128 keys. | MojoProof (Lean proofs over compiled Mojo/MAX) | CPU flash attention | Numerical bug | Medium | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-007 | #7741 softmax_inline[logsoftmax=True] returns -inf on GPU where the CPU path is finite. | MojoProof (Lean proofs over compiled Mojo/MAX) | GPU log-softmax | Numerical bug | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-008 | #7742 acos returns 0 or pi instead of NaN outside [-1, 1] for Float32, Float16 and BFloat16. | MojoProof (Lean proofs over compiled Mojo/MAX) | std.math | Incorrect algorithm implementation | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-009 | #7743 tanh on Float16 and BFloat16 is far off on CPU (tanh(Float16(9)) is 0.866). | MojoProof (Lean proofs over compiled Mojo/MAX) | std.math | Numerical bug | Low | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-010 | #7753 On a sliced view such as x[:, 0:2] it reports wrong coordinates, for example (1, 1) for a nonzero at (1, 0), because idx2crd undoes a layout only when its modes nest. | MojoProof (Lean proofs over compiled Mojo/MAX) | CPU arg_nonzero | Incorrect algorithm implementation | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-011 | #7754 rms_norm_cpu ignores multiply_before_cast, so its bf16 results can be an ulp or two off from the GPU kernels’. | MojoProof (Lean proofs over compiled Mojo/MAX) | CPU RMS norm | Numerical bug | Low | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-012 | #7755 Integer sqrt is wrong for every value above Int.MAX, e.g. sqrt(UInt64(10**19)) returns 0. | MojoProof (Lean proofs over compiled Mojo/MAX) | std.math | Incorrect algorithm implementation | Medium | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-013 | #7756 ceildiv(5, Int.MIN) returns 1, and ceildiv(Int.MIN, 1) crashes with SIGFPE. | MojoProof (Lean proofs over compiled Mojo/MAX) | std.math | Numerical bug / crash | Medium | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-014 | #7757 A padded layout such as (2, 4):(6, 1) gets 8 floats where it spans 10, so its last element is written past the buffer. | MojoProof (Lean proofs over compiled Mojo/MAX) | TileTensor stack_allocation | Memory access error | High | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-015 | #7758 With a large non-transposed B (N = 65536, K = 32800), every element of C is wrong, and K = 65536 crashes, because the B tile offset wraps in int32. | MojoProof (Lean proofs over compiled Mojo/MAX) | GPU matmul (B tile offset) | Numerical bug (int32 wrap) | High | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-016 | #7761 Literals just below the smallest subnormal become 0.0 instead of rounding up, e.g. Float32(1e-45) and Float64(4.9e-324). | MojoProof (Lean proofs over compiled Mojo/MAX) | Float literals | Numerical bug | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-017 | #7762 idx2crd divides by zero on extent-1, stride-0 modes, so it fails on every BitTensorLayout at compile time and returns garbage after make_dynamic. | MojoProof (Lean proofs over compiled Mojo/MAX) | Layout idx2crd | Crash / incorrect result | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-018 | #7763 A runtime column slice such as m[:, 0:n] passes the row-major check, so both read it as if it were dense. | MojoProof (Lean proofs over compiled Mojo/MAX) | TileTensor as_span and reshape | Incorrect algorithm implementation | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-019 | #7764 x ** -n returns 0.0 instead of a subnormal whenever x ** n overflows, e.g. Float64(2) ** -1074.0. | MojoProof (Lean proofs over compiled Mojo/MAX) | Float ** | Numerical bug | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-020 | #7765 num_groups = 0 raises nothing and never writes the output, and two error messages print {C} and {num_groups} as text. | MojoProof (Lean proofs over compiled Mojo/MAX) | group_norm | Incorrect algorithm implementation | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-021 | #7771 == and != on nested Coords fail to compile, because __eq__ re-wraps each inner Coord into the same type. | MojoProof (Lean proofs over compiled Mojo/MAX) | std.utils.coord | Compile failure | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-022 | #7772 tanh(NaN) returns 1.0 instead of NaN on CPU for Float64, Float32, BFloat16 and Float16. | MojoProof (Lean proofs over compiled Mojo/MAX) | std.math | Incorrect algorithm implementation | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-023 | #7773 A negative shift gives wrong results on unsigned offsets, and the compile-time form fails to evaluate. | MojoProof (Lean proofs over compiled Mojo/MAX) | Layout Swizzle | Incorrect algorithm implementation | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-024 | #7774 On a vectorized view, fill writes only the first scalar of each element. | MojoProof (Lean proofs over compiled Mojo/MAX) | TileTensor.fill | Incorrect algorithm implementation | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-025 | #7775 Slices, vectorize, distribute, split and make_dynamic of a swizzled layout read the wrong elements, and tile doesn’t compile. | MojoProof (Lean proofs over compiled Mojo/MAX) | TileTensor views of a TwoLevelLayout | Incorrect algorithm implementation | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-026 | #7790 With a runtime block extent the outer strides come out as -6 and -2 instead of 12 and 4, and a runtime tiler stride doesn’t compile. | MojoProof (Lean proofs over compiled Mojo/MAX) | Layout blocked_product | Incorrect algorithm implementation | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-027 | #7791 upcast gives a stride-0 (broadcast) mode extent 0, and UpcastLayout turns a nested mode into 0:0. | MojoProof (Lean proofs over compiled Mojo/MAX) | Layout upcast | Incorrect algorithm implementation | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-028 | #7792 A literal -1 slice end is read as an open end, so t[:-1, :] keeps every row. | MojoProof (Lean proofs over compiled Mojo/MAX) | TileTensor slicing | Incorrect algorithm implementation | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-029 | #7793 The AMD output store goes through vectorize[4, 1] on a row-major C, so each MFMA tile’s stores start only on every fourth row. | MojoProof (Lean proofs over compiled Mojo/MAX) | tensor_core_mma example (AMD) | Incorrect algorithm implementation | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-030 | #7794 crd2idx doesn’t compile for a one-element nested coordinate like ((0, 2)), so l(l.idx2crd(i)) fails on rank-1 nested layouts. | MojoProof (Lean proofs over compiled Mojo/MAX) | std.utils.coord | Compile failure | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-031 | #7795 It fails to compile when a nested mode contains a static 1, and Layout.idx2crd fails on layouts nested two deep. | MojoProof (Lean proofs over compiled Mojo/MAX) | idx2crd | Compile failure | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-032 | #7796 The zero-alignment assert in align_up/align_down fires only when every lane is zero, and their docstrings are wrong for negative alignments. | MojoProof (Lean proofs over compiled Mojo/MAX) | std.math | Incorrect algorithm implementation / docs | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-033 | #7815 Literals just above the largest finite value become NaN instead of inf, e.g. Float16(70000.0) and Float32(4e38); formats without an infinity get a wrong finite value. | MojoProof (Lean proofs over compiled Mojo/MAX) | Float literals | Numerical bug | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-034 | #7831 In Float8_e4m3fnuz and Float8_e5m2fnuz, negative literals too small to represent become NaN instead of 0.0, e.g. Float8_e4m3fnuz(-1e-10), because 0x80, the sign bit alone, is their NaN. | MojoProof (Lean proofs over compiled Mojo/MAX) | Float literals | Numerical bug | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-035 | #7864 Float8_e8m0fnu literals come out as a power of two that changes from build to build, e.g. Float8_e8m0fnu(1.0), because the converter assumes a sign bit and the mantissa length wraps around. | MojoProof (Lean proofs over compiled Mojo/MAX) | Float literals | Numerical bug (non-deterministic) | Medium | Medium | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-036 | #7881 The vectorize docstring promises 2D blocks where each element is a contiguous run of scalars, and masked copy_from_async is per element, not byte-granular as documented. | MojoProof (Lean proofs over compiled Mojo/MAX) | TileTensor docs | Documentation bug | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| MJ-037 | #7898 The casting examples of SIMD.cast and SIMD.__init__ say float to int floors, but it truncates toward zero (Int64(Float64(-42.2)) is -42). | MojoProof (Lean proofs over compiled Mojo/MAX) | SIMD.cast docs | Documentation bug | Low | Low | Filed upstream (Modular/MAX); first fix merged per README |
| AGG-01 | SentryWard README claims it "has found synchronization bugs in popular kernel libraries, such as a signal sent before the asynchronous write it announces has completed, and a buffer reused while the tensor core is still reading it"; some reported upstream. No per-bug list published. | SentryWard (README claim) | Popular kernel libraries (unnamed) | Data race / synchronization bug (aggregate claim) | High | Medium | Some reported upstream (per README) |
| AGG-02 | TensorLean paper §6.3 bug-finding suite: 91 unique GPU kernel bugs across 16 open-source libraries, incl. 11 from SentryWard, 9 from M2K, 5 shared by FaialAA and Volta (plus the 66 TensorLean bugs). TensorLean detects 89/91; misses 2 (barriers in runtime-dependent branches; unordered shared-memory atomic histograms). | TensorLean paper §6.3 (reporting) | 16 open-source libraries (suite aggregate) | Aggregate count of prior-work bugs | n/a | n/a | n/a |
| AGG-03 | TxVerify README claims machine-checked correctness theorems (safe / progress / terminates / result) for 13 kernel instances incl. FlashAttention-4 forward, FlashMLA sparse decode, Inkling, tml-fa4, FlashKDA — but makes <em>no aggregate bug-count claim</em>. Per the TensorLean paper §7 it needs 1.44M lines of Lean in total. | TxVerify (README; no bug claim) | 13 verified kernel instances (sm_100a) | Aggregate claim (none found) | n/a | n/a | n/a |
| AGG-04 | TensorLean paper §7 critique: TxVerify’s unverified per-kernel assumptions (e.g. treating tcgen05.ld reads as complete without tcgen05.wait::ld) can be unsound and hide real bugs — TensorLean detects unawaited tcgen05.ld TMEM data races in FlashAttention-4 dKGemmKernel and the forward kernel, yet TxVerify wrongly proves that forward kernel race-free under its assumption. | TensorLean paper §7 (critique of TxVerify) | FlashAttention-4 forward kernel / dKGemmKernel (TMEM) | Verifier assumption unsoundness (hides races) | High | Medium | Documented in paper §7 |
| AGG-05 | lean_kernel_verify (LKV) README defines check classes P0-1..P0-7, P1-1, P1-2 (hangs, OOB/wrapped addresses, missing/duplicate output writes, mbarrier protocol errors, unsafe TMEM/SMEM reuse) and its bug_taxonomy.md cites 14 public bug reports (E1–E14, PyTorch/FlashAttention/CUTLASS) as design evidence — but the README makes <em>no aggregate bug-count claim</em> about bugs LKV itself found. | lean_kernel_verify (README; no aggregate claim) | TLX/Triton and CuTe DSL kernels (sm_100/103) | Aggregate claim (none found) | n/a | n/a | n/a |

- **TL-001…TL-072** (real, from a fetched source): transcribed from the "Correctness Bugs Found by TensorLean" table in the TensorLean repo README (github.com/TensorLean/TensorLean), which lists all 72 bugs it shares: 66 in FlashAttention-2/-3/-4 (19/14/10 issue rows), DeepGEMM (8) and Liger Kernel (15) — matching the paper’s Table 4 per-library counts (FA-2: 19, FA-3: 14, FA-4: 10, DeepGEMM: 8, Liger: 15; total 66) — plus 6 in Triton (1), TileLang (2) and TileOPs (3). The paper reports 66 unique, previously unknown bugs across 888 of 2,078 verified kernel instances (143 kernels, 80.8K LoC), all reported to developers; 57 of the 66 directly corrupt outputs or crash in real execution, 9 are latent races/deadlocks/UB untriggered under current ptxas/hardware scheduling. Paper Fig. 20 splits the 66 by code location: 12 shared-library, 18 duplicated-code, 18 intra-kernel shared-body, 18 compile-time-branch.
- **MJ-001…MJ-037** (real, from a fetched source): transcribed from MojoProof’s `docs/found-bugs.md`, whose 37 rows match the README’s claim that 37 issues were filed on Mojo/MAX (first fix merged). These are Mojo/MAX compiler/library bugs, not GPU-kernel-PTX bugs per se, but were surfaced by the same formalization effort.
- **AGG-01…AGG-05**: aggregate claims from the SentryWard README (sync bugs in popular kernel libraries, some reported upstream), the TensorLean paper’s 91-bug suite (§6.3), the TxVerify README (no bug-count claim — recorded honestly), the paper’s critique of TxVerify’s unsound assumptions (§7), and the LKV README (no aggregate claim — recorded honestly).
- **Assessment rubric (AI, not from sources).** Severity: High = silent corruption of outputs/KV cache/gradients, crashes or hangs in realistic configs; Medium = latent issues masked by current ptxas/hardware, or crashes in unusual configs; Low = degenerate/edge inputs only. Likelihood: Medium = triggers in specific but realistic configs (paged KV + GQA, long contexts, non-divisible dims); Low = extreme configs (≥2^31 elements, zero-size inputs). "n/a" for aggregate rows where severity does not apply.

- Table 4.1 collects bugs found by formal verification across the surveyed systems.- Severity reflects impact on correctness guarantees, not just crash frequency.- Reproduce from the cited sources before citing any entry as fact.

<a id="table-2-potential-issues-inherent-to-the-ptx-layer-abstraction"></a>
# Table 4.2. Potential issues inherent to the PTX-layer abstraction

| Issue | Why it matters | Severity (assessed) | Likelihood (assessed) | Mitigation |
|---|---|---|---|---|
| Tensor-core accumulation order underspecified | FP addition is non-associative; tensor-core MMA accumulation order depends on hardware and warp scheduling. Tools that treat FP as exact reals (TxVerify, SentryWard equivalence) cannot capture order-dependent round-off, and tolerance-based checks (allclose) can hide it. | High | Medium | TensorLean’s inductive round-off bound inference (§4.4) extends real-valued proofs to floating-point PTX; MojoProof models floats bit-for-bit; specify explicit tolerance contracts. |
| Full weak-memory model unmodeled by some tools | SentryWard: "Fences and the full PTX memory model are not modeled. The hardware model follows our reading of the PTX documentation, which does not specify every detail." TxVerify leaves relaxed lock-free reasoning out of scope. Weak hardware ordering can admit outcomes the model never considers (or assume more than the ISA guarantees). | High | Medium | TensorLean formalizes PTX semantics and proves happens-before soundness + weak-memory reduction (Thm 2) in Lean 4; conservative core readings with disclosed interpretations (TxVerify); race witnesses for failed checks (SentryWard). |
| Asynchronous-engine completion (TMA / cp.async / commit groups) | TMA loads complete on mbarriers, cp.async needs fence.proxy.async, tcgen05.ld/st need wait::ld/st, and tcgen05.cp needs a commit; missing waits produce latent races masked by current ptxas/hardware scheduling (e.g. TL-005, TL-008, TL-009, DG #528, TileLang st.bulk misses). | High | Medium | Model async engines as separate threads in the happens-before graph (TensorLean); LKV P1-1/P1-2 specs over tcgen05 and bulk async completion; SentryWard well-synchronization incl. TMA byte counts. |
| Undefined behavior | The PTX ISA leaves behavior undefined for constructs like mbarrier_init from every lane, integer division by zero, and signed overflow; UB can compile to anything, and some UB bugs are latent because ptxas/hardware scheduling currently masks them (paper: 9 of 66 bugs latent). | High | Medium | Treat PTX-ISA UB as verification failures (TensorLean category 7; LKV undefined_behavior verdicts); avoid relying on masking behavior; re-verify after toolchain changes. |
| Scheduling / liveness assumptions | Tools assume CTA-uniform guards and loop bounds (TensorLean’s "Uniform": 10 DeepGEMM instances unsupported due to dynamic mbarriers / atomic ticket queues), fixed problem sizes and launches (SentryWard), and case-file inputs only (LKV); guarantees are conditional on these assumptions and on warp-ahead readings for arrive-based protocols. | Medium | High | Disclose per-kernel assumptions (TxVerify Assumptions.lean + reading_uses.py); verify every compiled PTX instance; cross-check with dynamic testing (NaN-fill, unaligned shapes, all autotune configs per LKV taxonomy §5). |

Generated 2026-12-06 by an AI subagent for the tensorverify survey. Row counts: Table 4.1 = 114 rows (72 TensorLean + 37 MojoProof + 5 aggregate); Table 4.2 = 5 rows.

### Key takeaways — Section 4

    - Production-scale verification is real in 2026: 2,078 instances over 143 kernels with proof-to-code ratios of 0.1:1–0.5:1 — verification is no longer a research toy.
    - Verification finds bugs that testing misses: 66 unique bugs from TensorLean alone, all reported upstream; SentryWard and MojoProof have likewise filed real defects (37 on Mojo/MAX).
    - What is established is always relative to a contract: race-freedom, termination, and functional correctness *within floating-point tolerance* — and each system trusts a different part of the model × lowering × silicon chain.
  

<a id="s5"></a>
# 5. PTX vs. SASS: is verifying at the PTX layer correct?

The second guiding question asks whether verifying PTX is sound when <span class="mono">ptxas</span> subsequently
converts PTX to SASS, and what is lost if the PTX abstraction is “too high” relative to what SASS (or
other hardware) actually does. The answer has three parts.

## 5.1 Why PTX is the right layer — and what it guarantees

PTX is a *contract*, not an implementation. NVIDIA publishes its semantics (the PTX ISA manual, version
9.5 in the surveyed tools), guarantees forward compatibility of the textual layer across generations, and treats
<span class="mono">ptxas</span> as a conforming implementation: SASS must exhibit the behavior the manual
specifies. Verifying PTX therefore verifies against a specification that is (a) documented, (b) versioned, and
(c) stable across Ampere–Blackwell — precisely the properties a proof needs. TensorLean’s Theorem 2
makes the layer boundary precise: over a formalized PTX weak-memory model <span class="mono">[15]</span>, a
race-free kernel’s weak executions are indistinguishable from sequentially consistent ones <em>within the
model</em>. The empirical evidence supports the contract: 9 of TensorLean’s 66 found bugs are latent precisely
because current <span class="mono">ptxas</span>/hardware *happen to* mask them (e.g., ptxas reconverges the
32 warp threads before the FA-3 wait that the PTX semantics allows to diverge — the proof is right about the
ISA, and the compiler is more conservative than the ISA requires).

## 5.2 What is missing when the abstraction is too high

Five classes of behavior are invisible or underspecified at the PTX layer, and each becomes a concrete risk when
the same kernels run on other hardware:

  - <b>Tensor-core accumulation order (GEMM semantics).</b> The PTX ISA specifies that
  <span class="mono">mma</span>/<span class="mono">wgmma</span>/<span class="mono">tcgen05.mma</span> compute a
  matrix product, but the internal summation order along K — and hence the exact rounding of each
  intermediate — is not pinned down; it varies by architecture and instruction shape. A proof that treats the
  MMA as a real-valued matmul (SentryWard, TxVerify) or bounds its error only via the documented formats
  (TensorLean’s per-instruction round-off rules) cannot detect order-dependent numerical drift between, e.g.,
  Hopper <span class="mono">wgmma</span> and Blackwell <span class="mono">tcgen05</span>, nor between NVIDIA and an
  AMD <span class="mono">V_MFMA</span> (CDNA3) / <span class="mono">V_WMMA</span> (CDNA5) whose documented shapes imply a *different* fixed order. Where an ISA
  documents the order (CDNA MFMA/WMMA shapes; Trainium’s systolic dataflow), the semantics is actually *more*
  constrained than PTX’s.
  - <b>The full weak memory model.</b> PTX has scoped release–acquire (CTA/cluster/device/system), proxy
  fences between thread and async-engine paths, and relaxed atomics. SentryWard explicitly does not model fences or
  the full model; TensorLean does (extending Lustig et al. to PTX 9.5). A proof that assumes only
  “barriers order everything” is sound for race freedom but silent on visibility/ordering questions that
  a different memory model (AMD’s, Arm’s, or a TPU’s compiler-imposed one) would answer differently.
  - <b>Asynchronous-engine completion.</b> TMA/<span class="mono">cp.async</span>/<span class="mono">wgmma</span>
  completion is modeled through mbarrier phases, <span class="mono">expect_tx</span> byte counts, and commit–wait
  groups. The TxVerify unsoundness case shows the danger: an *assumption* that
  <span class="mono">tcgen05.ld</span> reads are complete without <span class="mono">tcgen05.wait::ld</span> proves
  a kernel race-free that is not. On hardware without proxy-fence semantics (Trainium semaphores; TPU compiler
  ordering), the equivalent assumption must be re-derived from that hardware’s own contract.
  - <b>Undefined and implementation-defined behavior.</b> Out-of-bounds accesses, misaligned accesses, and certain
  atomic forms have undefined or implementation-defined behavior in PTX; TensorLean reports 9 latent UB bugs that
  current compilers mask. A different backend may define those behaviors differently (trap, wrap, or silently
  succeed), so UB-containing kernels are the least portable class of all.
  - <b>Scheduling assumptions baked into proofs.</b> Termination proofs rely on fair-scheduler arguments
  (Theorem 3) and on PTX’s independent thread scheduling within a warp. Hardware that reconverges more
  aggressively (or less) changes which executions exist; the proofs quantify over *all* PTX-legal schedules,
  which is conservative, but a schedule the ISA forbids yet the hardware permits (or vice versa) is outside every
  proof’s reach.

## 5.3 “SASS behaves differently on other kinds of hardware”

SASS is undocumented, per-architecture machine code; there is no public SASS ISA contract, and NVIDIA reserves the
right to change it per generation. The README’s phrasing — SASS behaving differently “on other
kinds of hardware” — conflates two situations, and the distinction matters:

  - <b>Other NVIDIA architectures:</b> SASS differs (Ampere vs. Hopper vs. Blackwell encodings, TMEM only on
  Blackwell), but the PTX contract is enforced across all of them, so PTX-level proofs transfer. The observed
  latent-bug count (9 of 66) shows the contract is sometimes *stricter in practice* than on paper.
  - <b>Non-NVIDIA hardware:</b> there is no SASS to target at all. AMD runs AMDGPU ISA (CDNA3: MFMA/LDS/wave64; CDNA5: WMMA/LDS/wave32),
  Trainium runs Neuron engine streams, TPU runs XLA-scheduled VEC/SCALAR/MXU streams, Intel GPUs run Xe hardware
  behind vISA, and AMX/SME are CPU extensions. The correct statement is therefore: <em>the PTX layer does not
  translate; the methodology does.</em> Each target has (or needs) its own stable virtual-ISA contract — vISA
  and the AMDGPU ISA documents exist; TPU and Trainium contracts are thinner — and the same four-layer
  abstraction (Section [3](#s3)) must be re-instantiated against it.

### Key takeaways — Section 5

    - Verifying at PTX is correct *with respect to the PTX contract* and is the right abstraction boundary within NVIDIA — it is stable, documented, and has a formally analyzed memory model.
    - But the guarantee composes as <b>model × lowering × silicon</b>, and only the model is machine-checked; calling a PTX-level proof “a proof about the kernel” silently imports two trusted factors.
    - Five concrete gaps (accumulation order, weak-memory completeness, async-engine completion, UB, scheduling assumptions) mark exactly where a different hardware's contract will diverge — each must be re-derived per target.

<a id="s6"></a>
# 6. Cross-hardware applicability

The first guiding question asks how the formal methods apply to other hardware that mimics the same instruction
set. The transferable recipe, extracted from Section [3](#s3), is:
<b>(R1)</b> identify the target’s documented, stable ISA contract; <b>(R2)</b> mechanize a conservative
semantics of the used fragment in Lean; <b>(R3)</b> build the target’s happens-before/synchronization model
(threads, engines, or DMA); <b>(R4)</b> reuse the vendor-neutral tensor specification layer
(<span class="mono">spec_math</span>/<span class="mono">spec_mut</span> over Mathlib); <b>(R5)</b> re-derive the
numerical semantics (rounding rules, accumulation order, tolerance); and <b>(R6)</b> re-state the trust boundary.
Table 6.1 scores each target on these steps; the subsections discuss the interesting cases.

| Target | R1 contract | R2 semantics | R3 concurrency model | R4 tensor spec | R5 numerics | Key obstacle |
|---|---|---|---|---|---|---|
| AMD CDNA 3/5 | ✓ | ✓ | ✓ | ✓ | ● | CDNA3: wave64 + MFMA synchronous semantics simplify the happens-before model; CDNA5: wave32 + WMMA + async vector memory load/store (§10.8, ASYNCcnt) + Tensor DMA (TENSORcnt); FP formats (FP8/FP6/FP4 block scaling on CDNA5) need new round-off rules |
| Intel GPU (vISA) | ✓ | ✓ | ● | ✓ | ● | vISA is a documented virtual ISA (DPAS systolic, LSC/SVM, BARRIER/FENCE family); the vISA→Xe lowering is the un-contracted step, mirroring PTX→SASS |
| AWS Trainium | ● | ● | ✓ | ✓ | ● | Engine-stream concurrency maps cleanly onto happens-before (semaphores are explicit); but the semaphore/completion semantics live in the Neuron compiler, and PSUM accumulation exclusivity is a hardware rule that must be axiomatized |
| Google TPU | ● | ● | ● | ✓ | ● | No thread semantics: XLA owns scheduling; verification attaches to the compiler’s instruction schedule. The tensor-spec layer transfers unchanged; the “kernel” becomes a compiler artifact |
| Xeon AMX / Arm SME | ✓ | ● | ✗ | ✓ | ● | No SIMT races: the concurrency model collapses to the CPU weak memory model (already formalized for Arm/RISC-V); SME’s scalable VL forces parameterized statements; AMX/SME accumulation order is documented, simplifying FP proofs |
| Other systolic arrays | ● | ● | ● | ✓ | ● | Where the mesh dataflow fixes accumulation order, GEMM semantics are easier than PTX; where vendor docs are thin, the interpretive burden (TxVerify-style assumptions) grows |

## 6.1 AMD GPUs (MI300X, MI455X)

This is the closest transfer. The AMDGPU ISA is documented (the README’s CDNA 3 and CDNA 5
references), the execution model is SIMT (wavefronts of 64), and the memory model is a Lustig-style scoped model
analogous to PTX’s. The happens-before machinery of TensorLean/SentryWard transfers with substitutions:
<span class="mono">s_barrier</span> replaces <span class="mono">bar.sync</span>; wavefront-level collectives replace
warp shuffles; <span class="mono">V_MFMA</span> (CDNA3) / <span class="mono">V_WMMA</span> (CDNA5) replaces <span class="mono">mma</span>. Two simplifications and one
gap: MFMA/WMMA are synchronous (no commit–wait groups to model; CDNA5 adds ASYNCcnt/TENSORcnt wait counters), LDS bank behavior is documented rather than
reverse-engineered; but CDNA 3 lacks a TMA equivalent, so data-movement proofs must model buffer-gather loads
explicitly, and CDNA 5’s block-scaled FP8/FP6/FP4 formats require new per-instruction round-off rules in
the tolerance layer. The TensorLean authors themselves list AMD as future work (§8), and the TxVerify core+
assumption discipline suggests the AMDGPU fragment would slot into the same architecture with a new
“Core/” directory.

## 6.2 TPUs and Trainium: engine streams, not threads

On TPU and Trainium the “thread” of the happens-before graph is replaced by an <b>engine instruction
stream</b>. Trainium’s NeuronCore-v2 is the most favorable case: four sequenced engines plus DMA, with
hardware atomic semaphores as the explicit synchronization primitive and a Neuron compiler that inserts engine
synchronizations from data dependencies. A TensorLean-style verifier would model engine streams as groups, semaphores
as the synchronization objects, and the SBUF/PSUM hierarchy as the memory; the hardware-enforced exclusivity rules
(VectorE/GpSimdE cannot share SBUF ports; PSUM accumulation is TensorE-only) become <em>axioms that reduce proof
obligations</em> rather than obligations to discharge. The risk is contract thinness: NKI documents instruction
semantics and tile constraints, but completion-timing of DMA and semaphore fairness are microarchitectural; a
termination proof (Theorem 3 analogue) would need an explicit fairness assumption about engine scheduling.
TPU is the extreme case: XLA generates the instruction schedule, so “kernel verification” becomes
*compiler verification* — the tensor-spec layer (R4) still transfers, but the subject of proof moves
up the stack to the XLA/Metalite lowering, where no public ISA contract exists at all.

## 6.3 Intel GPUs, Xeon AMX, Arm SME

Intel’s vISA is structurally a PTX analogue: a documented virtual ISA with barriers
(<span class="mono">BARRIER</span>/<span class="mono">NBARRIER</span>/<span class="mono">SBARRIER</span>), fences,
SVM atomics, and the <span class="mono">DPAS</span> systolic instruction. The PTX-vs-SASS analysis maps one-to-one
onto vISA-vs-Xe-hardware: verify the contract, trust the lowering. AMX and SME remove the concurrency problem
entirely within a thread (private tile accumulators; ordinary CPU weak-memory coherence across threads), so the
verification content collapses to GEMM semantics and floating point — where both are *better* than
PTX: accumulation order is documented (AMX TMUL; SME <span class="mono">FMOPA</span>), and CPU FP semantics are
IEEE-conformant by default. SME’s scalable vector length is the one wrinkle: statements must be parameterized
over VL (as TensorLean parameterizes over shapes) for the proof to transfer across SME implementations.

## 6.4 Focus areas across hardware

| Focus area | Hardest targets | What the formal methods contribute | Residual risk after proof |
|---|---|---|---|
| Data movement | CDNA 3 (no TMA), TPU/Trainium (DMA engines, scatter-gather lists) | Layout-aware footprints (SentryWard swizzle-aware overlap), TMA byte-count phase accounting (TensorLean), DMA semaphore models | Microarchitectural timing of DMA completion; compiler-inserted syncs (Trainium/TPU) are trusted |
| Kernel fusion | All: fusion duplicates code across kernels (18 of TensorLean’s 66 bugs were duplicated-code bugs) | Tensor-level specs shared across instances; per-instance layouts as cases; bug-amplification analysis (Types 1–4) | Fused kernels change synchronization structure; each fusion variant re-enters the Uniform/NotLapped conditions |
| GEMM semantics | PTX (order unpinned), CDNA 5 block scaling, FP8/FP6/FP4 everywhere | Real-arithmetic equivalence + inductive round-off bounds; e-graph anti-unification folds unrolled reductions to closed form | Order-dependent drift across architectures; conservative worst-case bounds can fail valid kernels |
| Coherence | PTX weak model; cross-CTA races (DeepGEMM TMA-store bug); multi-GPU (out of scope) | Formalized weak-memory model (TensorLean, extending Lustig et al.); Theorem 2 reduces weak to SC for race-free kernels | Fences/relaxed atomics unmodeled by SentryWard; multi-GPU and NCCL-class kernels unverified everywhere |
| Data exclusivity | Warp specialization producer/consumer buffers; TMEM lifetimes; Trainium PSUM/Port contention | Race-freedom proofs (hb + SMT address disjointness); lifecycle proofs (TMEM/barrier use-after-free); hardware exclusivity rules as axioms (Trainium) | Unordered-cell patterns (same-value stores, commutative atomics) rely on TensorLean’s three-pattern classification; lock-free handshakes out of scope |
| Termination / deadlock | Data-dependent tile schedulers; runtime barrier indices (8 DeepGEMM instances unsupported) | Ranking functions + Fed/NoCycle difference constraints; automatic tile-loop invariants over semirings | Dynamic scheduler invariants need developer assertions; fair-scheduler assumption |

### Key takeaways — Section 6

    - Cross-hardware applicability is real but conditional: the method transfers to any target with a documented ISA contract, explicit synchronization, and a defined GEMM order — and to targets with *no* threads at all (AMX/SME), where the concurrency layer simplifies rather than transfers.
    - The happens-before model is the most portable component: “thread” generalizes to an engine instruction stream (Trainium MME/SGEMM/VME) with no change to the mathematics.
    - AMD CDNA is the closest port (synchronous MFMA/WMMA semantics are *easier* to model than PTX's async tensor ops); TPU shifts verification into the compiler; Intel/Arm CPU matrix extensions collapse the concurrency problem to SMP coherence.
  

<a id="s7"></a>
# 7. Where the methods may be applicable, and where they may not translate

## 7.1 What transfers cleanly

  - <b>The four-layer architecture</b> (ISA-fragment semantics → concurrency model → tensor spec →
  numerical tolerance) is hardware-agnostic. The tensor-specification layer in particular —
  <span class="mono">spec_math</span>/<span class="mono">spec_mut</span> built on Mathlib — is the same for
  every target, because matrix multiplication, softmax, and reduction mean the same thing on a GPU, a TPU, or a CPU
  matrix extension.
  - <b>Race-freedom and happens-before reasoning</b> transfer to any target with a scoped memory model and
  explicit synchronization: AMD CDNA (CDNA3: wave64 + <span class="mono">s_barrier</span> + scoped atomics; CDNA5: wave32 + WMMA + <span class="mono">s_barrier</span> + scoped atomics), Intel GPUs
  (vISA barriers/fences), and even multi-threaded CPU code (AMX/SME across cores, via the Arm/x86 weak models that
  are already formalized).
  - <b>GEMM semantics proofs</b> are *easiest* where the ISA documents the accumulation order — CDNA
  CDNA MFMA/WMMA shapes, AMX TMUL, SME <span class="mono">FMOPA</span>, and systolic meshes with fixed dataflow — because
  the round-off analysis has a single, known summation order, unlike PTX’s underspecified tensor-core order.
  - <b>Data-exclusivity discipline</b> is hardware-enforced on Trainium (PSUM accumulation is TensorE-only; engine
  port contention is serialized by the compiler), which *reduces* the proof obligation relative to PTX, where
  exclusivity is the programmer’s responsibility.

## 7.2 Where the methods do not translate as-is

  - <b>Multi-GPU / inter-device kernels.</b> TensorLean explicitly scopes out NCCL and DeepEP communication
  kernels <span class="mono">[1]</span>; the happens-before graph is per-GPU. Cross-device coherence (NVLink/Infinity
  Fabric/NeuronLink) needs a distributed-memory model that none of the surveyed tools provide.
  - <b>Randomized kernels.</b> Top-p/top-k sampling and other stochastic operators are out of scope for
  deterministic-equivalence proofs <span class="mono">[1]</span>; they require a probabilistic or distributional
  specification layer that does not yet exist in this line of work.
- <b>Data-dependent intra-group divergence and runtime barrier indices.</b> TensorLean’s Uniform and
  static-barrier conditions reject kernels that schedule warps via atomic ticket queues or compute mbarrier indices
  from runtime stage counts (10 DeepGEMM instances were unsupported for this reason). A target with looser
  control-flow discipline would need a more expressive occurrence-accounting theory.
  - <b>Compiler-scheduled targets (TPU).</b> When XLA, rather than a kernel author, owns the instruction schedule,
  “kernel verification” silently becomes “compiler verification.” The tensor-spec layer still
  applies, but there is no stable public ISA contract to anchor R1–R2, so the trust boundary moves into the
  compiler and the microarchitecture.
  - <b>Scalable, implementation-defined shapes (Arm SME).</b> Because VL and tile shapes scale with the
  implementation, proofs must be parameterized over VL; a statement proved for one SME chip does not automatically
  hold for another with a different VL, whereas AMX and CDNA have fixed tile shapes.
  - <b>Incompleteness.</b> Every sound-but-incomplete method can miss bugs: TensorLean’s unordered-cell
  rules leave atomic old-values unconstrained; SentryWard does not model fences; TxVerify’s per-kernel
  assumptions can be unsound (the <span class="mono">tcgen05.ld</span> case). “Verified” therefore always
  means “verified *relative to a stated trust boundary*,” and the boundary differs per target.

## 7.3 A decision rule for a new hardware target

Combining Table 6.1 and the focus-area analysis yields a practical rule. A target is a <b>good</b> fit for the
existing methods when it exposes (i) a documented, versioned ISA contract, (ii) explicit synchronization
objects (barriers/semaphores/atomics), and (iii) a documented GEMM accumulation order. AMD CDNA and Intel
vISA satisfy all three and are the natural next ports. Trainium satisfies (ii)–(iii) but its semaphore/completion
semantics are compiler-internal, so R3 is favorable while R1/R5 require new axioms. TPU satisfies none of the three
at the kernel level and should instead be approached by verifying the compiler’s schedule against the
tensor-level specification. AMX/SME eliminate the concurrency problem and are the easiest numerical-semantics targets,
provided statements are parameterized over SME’s scalable VL.

## 7.4 Challenges of formally verifying each ISA, ranked by difficulty

The ranking below is an assessment made for this survey (1 = easiest to verify formally, 5 = hardest). It reflects the size of the semantic contract a verifier must capture, not the availability of tooling alone — note how the two rankings diverge for NVIDIA PTX, which has the largest hazard surface but the most mature tooling.

| Rank | ISA / family | Key challenges of formal verification | Difficulty (assessed) | Why / mitigations |
|---|---|---|---|---|
| 1 | Arm SME | Streaming-mode state transitions (SMSTART/SMSTOP, SVCR, PSTATE.SM); ZA outer-storage accumulator semantics; SVE vector-length scalability; interaction with the Arm memory model | 2 / 5 | Matrix extension is single-threaded per processing element, so the warp-race class of bugs does not exist; mode transitions are documented state changes, not interleavings |
| 1 | Intel Xeon AMX | Tile coherence with ordinary memory (tile loads/stores vs. cache); tile configuration state; floating-point accumulation order in tile matrix-multiply-accumulate | 2 / 5 | Tile ops are single-threaded per core — the concurrency problem collapses to ordinary SMP coherence; documented tile semantics (TM0–TM7) |
| 3 | AMD CDNA 3 / 5 | No formally analyzed weak-memory model equivalent to PTX's (Lustig et al.); scoped atomics + s_barrier barriers; CDNA3 wave64 / CDNA5 wave32 semantics; CDNA5 block-scaled FP4/FP6/FP8 formats and async copy paths | 3 / 5 | CDNA3 MFMA / CDNA5 WMMA instructions are documented-shape matrix ops — accumulation order is part of the ISA contract, making them easier to model than PTX's async wgmma/tcgen05; CDNA5 adds ASYNCcnt/TENSORcnt wait counters; TensorLean lists AMD as future work (§8) |
| 3 | Intel vISA | Graphics-oriented instruction classes (send/compute messages, BARRIER/NBARRIER/SBARRIER); per-hardware-generation lowering is a trusted step; thin formal tooling relative to CUDA | 3 / 5 | Documented virtual ISA with PTX-like structure — the same Layer-1 mechanization strategy applies; the main cost is building the tooling, not capturing the semantics |
| 5 | NVIDIA PTX (→ SASS) | Richest hazard surface: weak-memory model with scoped ops and morally-strong ordering; underspecified tensor-core accumulation order (wgmma/tcgen05 commit groups); async-engine completion (TMA, cp.async); undefined-behavior corners; undocumented per-architecture SASS lowering; warp scheduling assumptions | 4 / 5 | Hard because the contract is large and partially underspecified — but it is the best-documented of the GPU targets and has the most mature tooling (TensorLean, TxVerify, SentryWard, lean_kernel_verify); verify at PTX and treat lowering + silicon as trusted |
| 5 | AWS Trainium | The kernel-visible contract is engine-stream semantics, not threads; synchronization is compiler/SDK-managed (Neuron SDK), so the verifier must identify which orderings are guaranteed vs. author-provided; opaque network-on-chip; partition/stride rules | 4 / 5 | Happens-before transfers unchanged (“thread” → engine stream), but the trust boundary is harder to state because the compiler mediates synchronization |
| 7 | Google TPU | Opaque at kernel level: systolic-array dataflow and synchronization live in the compiler (XLA); no kernel-visible memory model or barrier contract; verification must move up the stack | 5 / 5 | Not kernel-verifiable as such — the practical route is compiler-level verification (XLA/Mosaic passes) plus the documented collective semantics; this is why TPU rates “medium” in the transfer scorecard only at the compiler layer |
| 4–5 | Other systolic arrays | Vendor-specific interconnects and dataflow schedules; typically opaque at kernel level; no public weak-memory model | 4–5 / 5 | Apply the §7.3 decision rule: if there is no documented virtual ISA, verification moves to the compiler or the programming-model layer (as on TPU) |

Ranking rationale: ranks 1–2 are targets where the hardware *removes* the concurrency problem (single-threaded matrix extensions); rank 3 targets have synchronous, documented matrix semantics but no formal memory model; ranks 4–5 are targets whose contract is large, partially underspecified, or compiler-mediated. The assessed difficulty is a survey judgement, not a figure reported by any of the surveyed systems.

### Key takeaways — Section 7

    - What transfers: the layout-agnostic tensor spec, the happens-before discipline, the fail-closed methodology, and the Lean 4 proof engineering practice.
    - What does not: PTX-specific memory-model pairings, accumulation-order assumptions, scheduling/liveness assumptions, and undefined-behavior corners — each must be re-derived from the new contract.
    - The decision rule for a new target is a four-question audit (documented ISA? explicit sync? defined GEMM order? stated trust boundary?); if the first answer is no, verification moves up to the compiler layer.
  

<a id="s8"></a>
# 8. Conclusion

The state of the art in 2026 is no longer “can we verify a GPU kernel?” but “at which layer, and
against which contract?” TensorLean, TxVerify, SentryWard, cuda-oxide, and MojoProof collectively demonstrate
that production tensor kernels — FlashAttention-2/-3/-4, DeepGEMM, Liger — can be proved race-free,
terminating, and functionally correct within floating-point tolerance, at a proof-to-code ratio of 0.1:1–0.5:1,
and that doing so finds real bugs (66 unique, all reported upstream) that testing misses.

On the two guiding questions: <b>cross-hardware applicability</b> is real but conditional. The methodology transfers
to any target with a documented ISA contract, explicit synchronization, and a defined GEMM order; the
tensor-specification layer transfers everywhere; the concurrency model transfers to SIMT and engine-stream targets
alike, with the “thread” role generalized to an engine instruction stream. <b>PTX vs. SASS</b>: verifying
at the PTX layer is correct with respect to the PTX contract and is the right abstraction boundary within NVIDIA,
but it is not a proof about silicon. The guarantee composes as model × lowering × silicon,
and only the model is machine-checked. The concrete gaps at the PTX layer — underspecified tensor-core
accumulation order, the unmodeled full weak-memory model in some tools, asynchronous-engine completion, and undefined
behavior — are exactly the places where a different hardware’s contract will differ, and where a
cross-hardware proof must re-derive its assumptions rather than inherit them.

### Key takeaways — Section 8

    - Formal verification of production tensor kernels is now practical at scale, with proof-to-code ratios of 0.1:1–0.5:1 and a real bug-finding record (66 unique bugs from TensorLean alone).
    - Cross-hardware applicability is real but conditional on three contract properties: documented ISA, explicit synchronization, defined GEMM order.
    - The PTX-layer proof is correct with respect to the PTX contract but is not a proof about silicon; the guarantee is model × lowering × silicon, and a cross-hardware proof must re-derive its assumptions rather than inherit them.
  

<a id="s9"></a>
# 9. Reference / paper summary

Each reference from the project README’s related-work list, plus the six instruction-set references, summarized with title, authors, institution, link, five-bullet summary, and figures of interest. Entries are grouped by theme; every paper has its own subsection header, visible in the left-side outline. Where an affiliation could not be verified from the source, it is marked “not stated in source”; detailed per-article notes live in <span class="mono">notes/ARTICLENAME.html</span> and full-text copies in <span class="mono">references/ARTICLENAME.html</span>.

## TxVerify

**Title:** TxVerify — Lean 4 verification of compiled production GPU kernels at the PTX level · **Authors:** MLC community (individual authors not stated in source) · **Institution:** MLC community (mlc-ai organization) · **Link:** [https://github.com/mlc-ai/tx-verify](https://github.com/mlc-ai/tx-verify) · **Type:** repository

- Verifies compiled production GPU kernels directly at the PTX level in Lean 4 (Apache-2.0, ~106 stars, created Nov 2026), splitting each proof's resting conditions into a shared *core* — rules taken from the PTX ISA manual, with conservative readings where the manual is vague — and per-kernel *assumptions* listed in the kernel's theorem for a human to review.
- Every kernel's theorem `correct` states four properties for all launches and inputs meeting its precondition: *safe* (no undefined behaviour, no data race), *progress* (a non-growable execution has all threads exited and all asynchronous work finished), *terminates* (one bound covers every execution's counted events), and *result* (final memory satisfies the specification over the reals).
- Proved kernels target sm_100a and span 9 to 9,206 PTX instructions: trivial add/copy/reduction kernels, a TMA bulk copy on mbarrier, a tcgen05 MMA GEMM, TIRx RMSNorm (295 instructions), a TIRx production FP16 GEMM with 2-CTA MMA, TMA ring and cluster launch control (1,097), FlashAttention-4 forward with symbolic shapes (4,897), FlashMLA sparse decode with paged FP8 KV cache (3,612), an Inkling 2 Gluon decode kernel (2,856), a CuTeDSL tml-fa4 forward (9,206), and a CUTLASS FlashKDA forward recurrence (3,836).
- Scope is explicit and fail-closed: the core covers about 160 of the roughly 190 instructions in the PTX ISA 9.5 manual; an instruction form without a rule is rejected outright, so a kernel using one cannot be proved. wgmma, texture/surface, video and wmma instructions, function calls, stack allocation, and relaxed lock-free reasoning are out of scope.
- Trust model is auditable by construction: only the core, each kernel's Spec.lean (program + Pre/Post), and its Assumptions.lean are trusted; `Tests/Kernel/Statements.lean` checks that theorem statements use only Lean's three standard axioms, and a proof-structure lint checks for `sorry` and new axioms — a directly reviewable PTX-layer trust base for Blackwell tensor kernels.

**Figures of interest:** No extractable figures; see link. The repo's generated core reference (docs/core, produced from Lean comments) and the per-kernel assumption tables in the README are the closest diagrammatic material, showing exactly which PTX instruction forms carry a proof rule.

## Provably Safe and Fast GPU Kernels in Rust

**Title:** Provably Safe and Fast GPU Kernels in Rust · **Authors:** Nihal Pasham · **Institution:** not stated in source (individual blog post about the cuda-oxide project) · **Link:** [https://nihalpasham.github.io/posts/provably-safe-gpu-kernels/](https://nihalpasham.github.io/posts/provably-safe-gpu-kernels/) · **Type:** blog

- Describes cuda-oxide's `#[verify]` compile-time proof layer: safety properties (no_oob_idx, no_data_race, disjoint_writes, writes_all_elems, uniform_barriers, tmem_lifecycle) plus `#[launch_contract]` host preconditions are declared on Rust GPU kernels; mid-compilation — after stack variables become SSA registers and before loop unrolling — the compiler translates MIR instructions and barriers line-by-line into Lean 4, proves them, then erases the proven `mir.assert` bounds checks in memory before emitting PTX.
- Targets the three bug classes single-thread checking misses: out-of-bounds indexing, shared-memory races between threads, and divergent barriers; floating-point values are deliberately ignored in the proofs because float values never change which memory slot a thread touches.
- Headline result: a verified 2-CTA persistent BF16 GEMM on NVIDIA B200 (sm_100a, 338 MIR basic blocks) reaches 2.118 PFLOP/s, within 0.01% of unsafe `--unchecked-indexing` throughput at every size tested (4096³: 1,858.4 vs 1,855.5 TFLOP/s; 16384³: 2,118.4 vs 2,118.1), with 27 checks erased and 0 B spills.
- The GEMM exercises a full warp-specialized Blackwell pipeline: a producer warp streams tiles through a 7-stage, 224 KiB shared-memory ring via 2-CTA multicast TMA with hardware Cluster Launch Control; tensor-core warps issue cooperative tcgen05.mma into alternating 256-column halves of 512-column TMEM; epilogue warps unload TMEM windows to BF16 output.
- The trust boundary is stated explicitly: proved in Lean 4 with 0 sorryAx on the PostMem2Reg MIR model (slice/shared/TMEM bounds, race freedom across barrier phases and mbarrier handoffs, disjoint writes, uniform barriers); trusted and unproved are Rust→MIR lowering, the MIR→Lean transcription, LLVM/ptxas PTX emission, and host launch checks — so the PTX→SASS gap remains inside the TCB.

**Figures of interest:** The post embeds four interactive visuals (a SIMT-safety toggle for the three bug classes, the specify-&-verify compiler detour, a line-by-line MIR→Lean translation with bug injection, and a B200 throughput chart); none are extractable as static images — see link.

## SentryWard

**Title:** SentryWard — automatic formal verification for warp-specialized GPU kernels · **Authors:** not stated in source (gpu-verifier organization) · **Institution:** not stated in source · **Link:** [https://github.com/gpu-verifier/sentryward](https://github.com/gpu-verifier/sentryward) · **Type:** repository

- Static verifier for NVIDIA PTX kernels built for Blackwell (sm_100) warp-specialized kernels: given a kernel's PTX and launch configuration, it proves well-synchronization — barriers, mbarriers, and TMA byte counts behave identically in every schedule, ruling out deadlocks — and race freedom for every pair of conflicting accesses to global, shared, or tensor memory, across all schedules within the configured input scope and model assumptions.
- Optionally proves functional equivalence to a PyTorch reference in real arithmetic; every failed check ships with evidence (e.g., the two unordered accesses of a race), and inconclusive checks retain their specific result category and are never reported as a pass.
- Blackwell coverage includes TMA, tcgen05 MMA and tensor memory, mbarriers, thread-block clusters, and asynchronous copies; an SMT solver decides overlap for symbolic addresses, and footprints follow exact layouts including swizzling.
- Has found synchronization bugs in popular kernel libraries — e.g., a signal sent before the asynchronous write it announces has completed, and a buffer reused while the tensor core is still reading it — some reported upstream; because it checks every schedule, it can also prove a synchronization operation redundant (the kernel still verifies without it), with per-kernel removal counts and B200 timings published.
- Limitations that matter for cross-hardware transfer: problem sizes and launch configuration are fixed; branches may depend on the launch configuration but not on tensor data (beyond two stated exceptions); atomics are analyzed only under an order-independence assumption (off by default); fences and the full PTX memory model are not modeled; equivalence treats floats as reals and is incomplete.

**Figures of interest:** The pipeline diagram (above) shows the six-stage analysis chain from PTX specialization through the expression check.

## TensorLean (framework repository)

**Title:** TensorLean — formal verification framework for NVIDIA GPU kernels at the PTX level · **Authors:** Wei Qiang, Ganxiang Yang, Yi Rong, Ronghui Gu (per the companion paper) · **Institution:** Columbia University (Ronghui Gu also affiliated with CertiK) · **Link:** [https://github.com/TensorLean/TensorLean](https://github.com/TensorLean/TensorLean) · **Type:** repository

- Apache-2.0 framework, ~241 stars (as of 2026-12-05), homepage tensorlean.ai, created Nov 2026; contains TensorLean's Lean 4 PTX operational semantics and proof-checking core (lean/), tensor-level kernel specifications (specs/), and exported proofs (TensorLean.proof submodule).
- Positions itself as the first framework to formally verify production GPU kernels: developers write a kernel's tensor-level specification, and TensorLean proves the kernel's compiled PTX data-race free, terminating, and functionally correct against the specification within floating-point tolerance, on every input satisfying the preconditions and in every execution.
- Headline evaluation: 2,078 open-source kernel instances covering all 143 kernels of FlashAttention-2, -3, and -4, DeepSeek DeepGEMM, and LinkedIn Liger Kernel; 1,180 proved correct, and 66 unique previously unknown correctness bugs uncovered in the remaining 888 instances, plus 6 more bugs in Triton, TileLang, and TileOPs — 72 bugs total, all reported to developers.
- The repo maintains a linked bug table mapping each finding to its upstream issue/PR, spanning 32-bit int overflow in FlashAttention-3 strides and offsets, latent TMEM data races from missing `tcgen05.wait::ld`, mbarrier initialization without `elect_one`, nested cluster barrier non-termination, DeepGEMM's SM90 `fp8_einsum` silently dropping an addend, and Liger Kernel int32 offset overflows past 2^31.
- Key scalability idea for kernel verification: specifications are tensor-level and shared across kernels and their thousands of compiled instances, rather than per-instance; bug types observed concentrate in index arithmetic, synchronization protocol, and uninitialized memory — categories that recur across NVIDIA generations (SM90 Hopper vs SM100 Blackwell).

**Figures of interest:** The repository banner (above) summarizes the framework; the companion paper's Figure 3 (TensorLean overview) and Figure 19 (bugs by type and library) are the natural companions.

## TensorLean: Formal Verification of Production GPU Kernels

**Title:** TensorLean: Formal Verification of Production GPU Kernels (arXiv:2612.05654, cs.PL, submitted 2026-12-03) · **Authors:** Wei Qiang*, Ganxiang Yang* (*equal contribution), Yi Rong, Ronghui Gu · **Institution:** Columbia University (Ronghui Gu: Columbia University and CertiK) · **Link:** [https://arxiv.org/abs/2612.05654](https://arxiv.org/abs/2612.05654) · [PDF](https://arxiv.org/pdf/2612.05654) · **Type:** paper

- Method: given a kernel's compiled PTX, TensorLean builds a symbolic happens-before graph over formalized PTX semantics that captures all valid inputs, launch configurations, and concurrent schedules in a single run; on this graph it verifies data-race freedom and termination, reducing concurrent executions to finite, sequential ones.
- Four main theorems are mechanized in Lean 4: happens-before graph soundness; the weak-memory reduction (every execution on the PTX weak memory model has an equivalent sequentially consistent execution reaching the same final memory); termination via loop-rank functions; and functional correctness proved by induction along the happens-before order. The PTX weak memory model is formalized by extending Lustig et al. with cluster scope, mbarriers, and asynchronous-engine memory paths per PTX 9.5.
- Functional correctness over reals is discharged with SMT solvers via a push/pull model that computes PTX memory updates; the guarantee is then extended to the kernel's actual floating-point PTX through inductive round-off bound inference. Tile-loop invariants over semirings are inferred automatically, and user-provided assertion hints decompose proof goals.
- Results: 2,078 kernel instances across all 143 kernels of FlashAttention-2, -3, and -4, DeepSeek DeepGEMM, and LinkedIn Liger Kernel; 1,180 instances proved correct and 66 unique, previously unknown correctness bugs found in 888 of the remaining instances, all reported to developers; the paper also compares time-to-detection against state-of-the-art GPU kernel verifiers and bug detectors over 91 bugs from 16 kernel libraries.
- Relevance to the PTX-vs-SASS question: verification targets compiled PTX, so everything below PTX (ptxas → SASS, driver, hardware) sits in the trust base; the memory model is per NVIDIA's PTX ISA 9.5, so transferring the method to AMD CDNA, TPUs, Trainium, or AMX/SME CPUs requires re-formalizing the memory model and instruction semantics at the new ISA layer.

**Figures of interest:** No extractable figures; see link. The paper's Figure 3 (TensorLean overview), Figure 6 (happens-before relation of the append_kv kernel), and Figure 19 (bugs classified by type and library) are the most informative diagrams.

## TensorLean.proof

**Title:** TensorLean.proof — exported Lean 4 proof artifacts for production GPU kernels verified by TensorLean · **Authors:** TensorLean project (Wei Qiang, Ganxiang Yang, Yi Rong, Ronghui Gu) · **Institution:** Columbia University (per the companion paper) · **Link:** [https://github.com/TensorLean/TensorLean.proof](https://github.com/TensorLean/TensorLean.proof) · **Type:** repository

- Apache-2.0 repository of exported, machine-checked Lean 4 proofs for kernel instances verified by TensorLean; each instance lives in `<Library>/<Kernel>/<Instance>/` holding the exact compiled `kernel.ptx` that was verified or disproved alongside its proof files.
- Current counts: 174 verified instances and 30 formal bug disproofs, spanning FlashAttention-2, FlashAttention-3, FlashAttention-4, and DeepSeek DeepGEMM kernels — e.g., FA3 FlashAttnFwdCombine has 54 verified instances, FA2 flash_fwd_kernel 12 verified plus 4 bug disproofs, and several DeepGEMM SM90/SM100 GEMM impls carry both verified instances and disproofs.
- Every instance is decomposed into a fixed set of proof files: `Goal.lean` (top-level entry point), `DataRaceFree.lean`, `Termination.lean`, `Structural.lean` (structural safety and memory bounds), `Concrete.lean` (concrete PTX lowering correspondence), `Functional.lean`, `Tolerance.lean` (floating-point tolerance), and `BugDisproof.lean` (formal disproof of a bug).
- Verification is reproducible from scratch: clone TensorLean with submodules, `lake -d lean cache get`, build any individual goal (e.g., `FA2.flash_bwd_convert_dq_kernel.sm90_0a3cf1ea0b.Goal`), then run `python3 proofs/tools/verify.py --build`.
- Relevance: per-instance Lean artifacts make the PTX-level trust base auditable line by line, and bug disproofs are formal certificates of incorrectness rather than mere bug reports — a template for what a verified kernel corpus looks like and how bug findings can be machine-checked.

**Figures of interest:** No extractable figures; see link. The README's per-kernel table (library × kernel × verified instances × bug disproofs) is the most useful summary artifact.

## MojoProof

**Title:** MojoProof — machine-checked proofs for compiled Mojo GPU kernels, in Lean · **Authors:** Robertboy18 (individual author) · **Institution:** not stated in source (independent project; corpus kernels come from Modular's MAX examples) · **Link:** [https://github.com/Robertboy18/MojoProof](https://github.com/Robertboy18/MojoProof) · **Type:** repository

- Proves in Lean that the GPU kernels Mojo actually compiles do what they should, for every input and every launch size, with floating point modelled bit for bit; proofs read the LLVM IR that `mojo build` writes for each kernel, so they are about the code that runs, not a hand-written transcription.
- Proved results include schedule independence for every program (`Grid.confluent`/`Grid.start_sound`: any complete fault-free, race-free run implies every thread schedule ends in the same memory blocks), a sound symbolic checker (`Block.sound`), an elementwise-kernel family theorem (`Kernel.sound_map2`/`map2_real`), and three end-to-end kernel theorems (vadd/vmul/vsub) whose axiom check shows dependence only on Lean's three standard axioms.
- Also proved: Modular's naive matrix product meets the kernel theorem at every row stride with a dot-product error bound against the exact matrix product (`NaiveFam.sound`), tile-layer refinement to TorchLean's matrix product (`map2_refines`, `mat_refines`, `dot_meets`), algebraic laws for Mojo's layout library (crd2idx, coalesce, zipped_divide, Swizzle), and float error bounds for reductions and normalizations (softmax, log-sum-exp, layer norm, RMS norm, Welford statistics).
- Ecosystem feedback loop: 37 issues filed against Mojo and MAX during the work, with the first fix already merged; the repo documents exactly what is trusted (docs/TRUST.md: the IR semantics, then LLVM's optimizer, the NVPTX backend, ptxas, driver, and hardware) and welcomes contributions via coding agents.
- Cross-hardware relevance: Mojo is one language spanning NVIDIA, AMD, and Apple GPUs, and proofs are taken at the LLVM IR layer — a higher, more portable abstraction point than PTX; the IR→machine semantics still must be trusted per backend, but the kernel-level theorems themselves are backend-agnostic up to that boundary.

**Figures of interest:** No extractable figures; see link. The docs/proved.md statement inventory and the docs/TRUST.md trust ladder (T1–T7) function as the project's key reference diagrams.

## lean_kernel_verify (Meta)

**Title:** lean_kernel_verify (LKV) — Lean 4 formal verification for GPU kernels: every PASS is a proof, every FAIL is a source-line counterexample · **Authors:** Meta (facebookresearch organization; individual authors not stated in source) · **Institution:** Meta · **Link:** [https://github.com/facebookresearch/lean_kernel_verify](https://github.com/facebookresearch/lean_kernel_verify) · **Type:** repository

- MIT-licensed checker for Blackwell GPU kernels that detects hangs, out-of-bounds or wrapped addresses, missing or duplicate output writes, mbarrier protocol errors, named barriers not all reached by their warps, and unordered TMEM/SMEM/tensormap reuse — every check decided in Lean 4, with no GPU and no hand-written model of the kernel required.
- Pipeline: the kernel's real host code and compiler run on a CPU-only machine to produce its PTX and launches; a mechanical translator turns PTX into a small kernel IR (KIR, JSON) with roles, structured control flow, exact-width integer expressions, and events; Lean then evaluates every role of every CTA on the concrete inputs of a case file and proves each spec or its negation from one native evaluation per input (the trust of `native_decide`).
- One PTX translator and op table serve every kernel language — adapters exist for Triton/TLX (sm_100, sm_103) and the CuTe DSL (sm_100); CUDA C++ compiles to PTX but lacks an adapter yet. Constructs the translator cannot translate exactly are refused by name, citing the PTX instruction and its source line (fail-closed).
- Spec suite P0-1…P0-7 and P1-1/P1-2 covers in-bounds global access, role trip-count agreement (hang detection), output coverage exactly once, mbarrier protocol, mask-elision soundness, named-barrier convergence, reached global waits, ordered TMEM reuse, and ordered async-store source reuse; each (variant, input, spec) gets PASS / FAIL (a certain counterexample reported at the kernel's source line) / ERROR / UNDECIDED.
- Explicitly relevant to PTX-vs-SASS: verdicts cover only the case file's inputs; numerics, performance, and general race/deadlock freedom are not checked; nothing below PTX (ptxas, SASS) is verified — but the op table's TMA issuing rules are measured against Blackwell hardware for each ptxas version, an empirical calibration of exactly the PTX→SASS translation gap.

**Figures of interest:** No extractable figures; see link. The README's ASCII pipeline diagram (kernel sources → host adapter → PTX → KIR → Lean KV → report) is the most useful schematic of the verification flow.

## AgentKernelArena

**Title:** AgentKernelArena: Generalization-Aware Benchmarking of GPU Kernel Optimization Agents (arXiv:2605.16819v1, cs.CL, submitted 2026-05-16) · **Authors:** Sharareh Younesian, Wenwen Ouyang, Sina Rafati, Mehdi Rezagholizadeh, Sharon Zhou (core contributors), with Ji Liu, Yue Liu, Yuchen Yang, Hao Li, Ziqiong Liu, Dong Li, Vikram Appia, Zhenyu Gu, Emad Barsoum · **Institution:** AMD (verified: @amd.com correspondence; code at github.com/AMD-AGI/AgentKernelArena) · **Link:** [https://arxiv.org/abs/2605.16819v1](https://arxiv.org/abs/2605.16819v1) · [PDF](https://arxiv.org/pdf/2605.16819) · **Type:** paper

- Open-source AMD benchmark measuring AI coding agents on GPU kernel optimization as complete agent workflows rather than single LLM calls: 196 tasks spanning HIP-to-HIP optimization, Triton-to-Triton optimization, and PyTorch-to-HIP translation, evaluated in isolated workspaces with gated compilation, correctness, and performance checks plus centralized scoring.
- Experimental setup: production agents (Cursor Agent, Claude Code, Codex Agent) run on AMD Instinct MI300X with ROCm 7.1.1, PyTorch 2.10.0, and Triton 3.6.0; near-perfect compilation and high correctness rates on most categories, with the strongest configurations achieving mean speedups of up to 6.89× on PyTorch-to-HIP, 6.69× on HIP-to-HIP, and 2.13× on Triton-to-Triton tasks.
- An unseen-configuration generalization protocol tests whether optimizations transfer to input shapes the agent never observed: HIP-to-HIP and Triton-to-Triton optimizations largely transfer, while PyTorch-to-HIP exhibits substantial correctness drops — agents generating kernels from scratch frequently hardcode shape-specific assumptions.
- Task provenance: 48 HIP-to-HIP and PyTorch-to-HIP tasks, 118 Triton-to-Triton vLLM tasks, and 30 Triton-to-Triton tasks from ROCmBench; on Triton-to-Triton, optimization centers on `@triton.autotune` configurations (BLOCK_SIZE, num_warps, num_stages, AMD-specific waves_per_eu) rather than source rewriting, and HIP-to-HIP agents focus on coalescing, vectorization, fusion, and CDNA3-specific features.
- Relevance to this survey: the only entry that empirically measures cross-vendor kernel generation and optimization (NVIDIA Triton → AMD HIP) with correctness gating on MI300X; its finding that from-scratch generation hardcodes shapes is an empirical counterpoint to formal verification's whole-input-space guarantees, and its HIP/CDNA3 task mix is directly relevant to AMD-targeted transfer.

**Figures of interest:** Figure 1 (evaluation pipeline, above left) and Figure 2 (fused-MoE per-configuration speedups, above right) from the paper.

## LeanHardware: Bringing Formal Assurance to Vibe Hardware Development from Intent to RTL via Lean 4

**Title:** LeanHardware: Bringing Formal Assurance to Vibe Hardware Development from Intent to RTL via Lean 4 (arXiv:2612.05355) · **Authors:** Wenji Fang, Ziyi Yang, Peichen Xie, Xian Zhang, Ruize Tang, Tianyu Chen, Fan Yang, Jing Wang, Yao Lu, Mengming Li, Wenkai Li, Zhiyuan Yan, Hongce Zhang, Zhiyao Xie · **Institution:** HKUST and HKUST (Guangzhou) (verified from the arXiv HTML version) · **Link:** [https://arxiv.org/abs/2612.05355](https://arxiv.org/abs/2612.05355) · [PDF](https://arxiv.org/pdf/2612.05355) · **Type:** paper

- Closes two correctness gaps in AI-generated hardware: natural-language specifications may not capture designer intent, and generated RTL may not satisfy the resulting specification; the framework provides end-to-end assurance for "vibe hardware development" in two stages.
- Stage 1 uses executable LeanSpec models to surface specification uncertainties through concrete execution and clarify intended behavior via designer feedback; with the same backbone LLM this lifts RTL correctness from 81.5% to 96.0% on corrected benchmarks.
- Stage 2 generates Verilog, translates it into LeanRTL with a deterministic parser, and constructs Lean-checked refinement proofs against the clarified LeanSpec reference models, yielding unbounded refinement proofs for 79.0% (cycle-level) and 92.1% (transaction-level) of designs.
- Across 329 designs from four benchmarks it achieves 98%, 98%, 94%, and 91% functional correctness on VerilogEval, RTLLM, CVDP, and ChipBench; proof-guided correction helps weaker LLMs most, while for stronger LLMs clarification drives gains and proving mainly certifies.
- Relevance: establishes the executable-spec → deterministic RTL translation → refinement-proof pipeline as a certification pattern that maps onto GPU-kernel verification (PTX-level specs proven against tensor-level references) and can be re-instantiated for non-NVIDIA ISAs and accelerators.

**Figures of interest:** method overview and end-to-end workflow from intent to RTL:

## CircuitProver: Agentic Lean 4 Theorem Proving with Reusable Circuit Proof Library for Hardware Verification

**Title:** CircuitProver: Agentic Lean 4 Theorem Proving with Reusable Circuit Proof Library for Hardware Verification (arXiv:2607.27259) · **Authors:** Ziyi Yang, Wenji Fang, Chen Chen, Zhiyao Xie, Hongce Zhang · **Institution:** HKUST (Guangzhou) and HKUST (verified from the arXiv HTML version) · **Link:** [https://arxiv.org/abs/2607.27259](https://arxiv.org/abs/2607.27259) · [PDF](https://arxiv.org/pdf/2607.27259) · **Type:** paper

- Argentic Lean 4 verification framework supporting proof-accumulation and parameterized verification, motivated by the model-checking bottleneck: each design instance is verified separately and proof reasoning stays locked inside solver heuristics, forcing repeated reconstruction across related designs.
- Automatically translates parameterized hardware designs and their natural-language specifications into executable Lean 4 models, then iteratively builds machine-checked proofs from Lean feedback to establish compliance between hardware code and specification.
- Distills proving traces and verified theorems into reusable libraries: proof strategies steer future agent reasoning and verified lemmas are reused across related hardware verification tasks.
- Introduces the first benchmark suite for agentic hardware theorem proving; across 63 tasks CircuitProver proves all benchmarks, while a vanilla agent solves 92.1% and needs roughly twice as many proof rounds on average.
- Ablation: accumulated proof knowledge cuts redundant proof construction, reducing proof length by 16.3% and verification time by 23.2%. Relevance: the proof-library accumulation idea is the hardware counterpart of sharing tensor-level specifications across thousands of kernel instances, and the reusable-lemma pattern transfers to certifying kernels for other hardware families.

**Figures of interest:** agentic verification workflow and the reusable circuit proof library:

## VerilLean

**Title:** VerilLean — A Lean-embedded framework to verify Verilog modules · **Authors:** not stated in source (maintained by the GitHub organization "verilog-proof") · **Institution:** not stated in source · **Link:** [https://github.com/verilog-proof/VerilLean](https://github.com/verilog-proof/VerilLean) · **Type:** repository

- Early-stage Lean-embedded framework for verifying Verilog modules: 19 stars, 5 forks, 38 commits, README still marked "TBA", last pushed 2026-11-13, no license or releases declared.
- The source tree reveals the intended architecture: VerilLean/Lang/ contains Syntax.lean, Semantics.lean, Notation.lean, ModuleTrs.lean (module transformation), Analysis.lean, and Tester.lean — i.e., a formalization of Verilog syntax and semantics embedded directly in Lean.
- VerilLean/Lib/ supplies supporting Lean infrastructure (HMap, HMapLemmas, SZ), indicating hand-developed map/finite-map lemmas for reasoning about module state.
- The entry point Main.lean is still a "Hello!" stub, so the framework is a work in progress rather than a finished verification tool; no published results or benchmarks accompany it.
- Relevance: represents the "embed the HDL semantics in Lean, then prove properties" strategy — the same approach TensorLean applies to PTX — and would be the natural substrate for cross-ISA work if its Verilog semantics mature.

**Figures of interest:** No extractable figures; the most informative artifact is the repository file tree (Lang/ formalization modules), see link.

## Sparkle

**Title:** Sparkle HDL — A type-safe, formally verifiable HDL compiler in Lean 4, inspired by Clash · **Authors:** not stated in source (maintained by the GitHub organization "Verilean") · **Institution:** Verilean ("Shedding light on silicon with formal verification. Powered by Lean 4.") · **Link:** [https://github.com/Verilean/sparkle](https://github.com/Verilean/sparkle) · **Type:** repository

- Write hardware as Lean functions over Signals; circuits simulate cycle by cycle and #synthesizeVerilog emits SystemVerilog. Apache-2.0, ~198 stars, created 2026-01-16 and actively developed (last push 2026-12-05); topics include formal-verification, hardware-synthesis, risc-v.
- Verified-synthesis entries (#ved_u1, #ved_u1_deep, #ved_u1_packed, #ved_u2_hier, #ved_write_checked) return the synthesized IR module together with a kernel-checked theorem that the module computes exactly what the source declaration computes; unsupported circuit shapes are refused, not guessed.
- The produced theorem is an ordinary Lean theorem about a fixed term, so downstream Lake projects can depend on Sparkle at a pinned version and reuse the proof in their own developments.
- Documented workflow: write a pure Lean spec, prove safety/liveness/fairness, implement via the Signal DSL, then generate Verilog; a worked Round-Robin Arbiter example carries 10 formal proofs, and CI-maintained benchmarks compare RV32 JIT against Verilator, LiteX PicoRV32, and an 8-thread multicore.
- Relevance: demonstrates the "compiler is the verifier" pattern — dependent types plus kernel-checked synthesis theorems — which transfers directly to tensor-kernel compilers where a typed frontend could emit verified code for multiple backends.

**Figures of interest:** No extractable figures in the repository; the project hosts tutorial notebooks and benchmark dashboards at verilean.github.io/sparkle, see link.

## RTL2µSPEC

**Title:** Synthesizing Formal Models of Hardware from RTL for Efficient Verification of Memory Model Implementations (the "RTL2µSPEC" tool; MICRO 2021) · **Authors:** Yao Hsiao, Dominic P. Mulligan, Nikos Nikoleris, Gustavo Petri, Caroline Trippel · **Institution:** Stanford University (Hsiao, Trippel) and Arm Research (Mulligan, Nikoleris, Petri), verified from the paper's title page · **Link:** [https://fava.stanford.edu/05-rtl2uspec.pdf](https://fava.stanford.edu/05-rtl2uspec.pdf) · **Type:** paper

- Automatically synthesizes µSPEC memory-consistency-model (MCM) specifications directly from processor RTL written in Verilog/SystemVerilog, with modest user-provided design metadata, so the Check family of tools can consume RTL instead of hand-written axiomatic models.
- Method insight: the control-flow/data-flow graph (CDFG) representation of a design contains a subset of the target happens-before (µHB) structure, enabling synthesis of a complete set of µHB graphs with minimal designer input; the synthesized model is proven correct by construction.
- Case study: a four-core RISC-V V-scale (multi-V-scale) processor — rtl2µspec synthesizes a complete µspec model in 6.84 minutes, and subsequent Check-based MCM verification runs in under one second per litmus test.
- Known limitation: it assumes a single microarchitectural execution path (µPATH) per instruction; the follow-up RTL2MµPATH (MICRO 2024, same group) removes that assumption and extends the approach to hardware-security (side-channel) verification.
- Relevance: memory-consistency verification of ISAs is the coherence/exclusivity counterpart of GPU-kernel data-race-freedom proofs; the RTL-to-axiomatic-model synthesis pipeline is a template for deriving and checking memory models of tensor accelerators and non-NVIDIA hardware.

**Figures of interest:** No extractable figures embedded here; the paper contains diagrams of the µHB graph synthesis pipeline and the multi-V-scale case study, see link.

## riscv-formal

**Title:** riscv-formal — RISC-V Formal Verification Framework · **Authors:** not stated in source (maintained by the GitHub organization Symbiotic EDA) · **Institution:** Symbiotic EDA (Vienna) · **Link:** [https://github.com/SymbioticEDA/riscv-formal](https://github.com/SymbioticEDA/riscv-formal) · **Type:** repository

- Framework for formal verification of RISC-V processors (635 stars, Verilog, ISC license; dormant since 2022-04-06), composed of a processor-independent formal description of the RISC-V ISA, per-processor formal testbenches, and the RVFI (RISC-V Formal Interface) specification a core must implement.
- Uses the FOSS SymbiYosys formal verification flow; all properties are expressed as immediate assertions/assumptions for maximal compatibility with other tools.
- Current focus: formal models of all RV32I and RV64I instructions, formally verified against the models used in the RISC-V "Spike" ISA simulator, plus auxiliary proofs/scripts such as checking ISA-spec correctness against riscv-isa-sim.
- Example binding for PicoRV32 (cores/picorv32/); RVFI is implemented as an optional verification-only feature, and sequential equivalence checking can prove that a core's with-RVFI and without-RVFI versions are equivalent.
- Relevance: embodies the formal-ISA-model ↔ simulator ↔ RTL triple-check pattern; the RVFI interface is a clean abstraction boundary for ISA-level verification that can be mirrored when binding GPU-kernel verification methods to multiple hardware targets.

**Figures of interest:** No extractable figures; the README links to an introductory slide deck by Clifford Wolf (riscv-formal, 2017), see link.

## Surelog

**Title:** Surelog — SystemVerilog Pre-processor, Parser, Elaborator, UHDM Compiler · **Authors:** not stated in source (maintained by CHIPS Alliance) · **Institution:** CHIPS Alliance · **Link:** [https://github.com/chipsalliance/Surelog](https://github.com/chipsalliance/Surelog) · **Type:** repository

- Complete open-source SystemVerilog front-end in C++ (484 stars, Apache-2.0, actively pushed as of 2026-12-05): preprocessor, parser, and elaborator for design and testbench, covering IEEE 1800-2017 for simulation and the synthesizable subset of IEEE 1800-2023.
- Provides IEEE 1800 Design/TB C/C++ VPI and Python AST/UHDM APIs; compiles on Linux gcc, Windows msys2-gcc/msvc, and macOS.
- Validation results: Surelog's elaboration trees for BlackParrot and Ariane are equivalent to Verilator's, and Ibex plus OpenTitan's Earl Grey completely synthesize and run in hardware via the Surelog → UHDM → Yosys flow.
- Continuous integration sweeps open-source cores (Ibex, VeeR EH1/EL2, Syntacore SCR1, BlackParrot, Ariane CVA6, XiangShan, CV32E40P, and more) every other day, checking each netlist by formal equivalence against read_slang, opt-checks for dropped drivers, and Verilator co-simulation.
- Relevance: a production-grade SV parser/elaborator is prerequisite infrastructure for any RTL-level formal flow — it can feed designs into Lean-embedded semantics or model checkers, and UHDM offers a standardized AST for cross-ISA RTL analysis.

**Figures of interest:** No extractable figures; see link.

## svlint

**Title:** svlint — SystemVerilog linter · **Authors:** Naoya Hatta (GitHub: dalance) · **Institution:** PEZY Computing K.K., Kanagawa, Japan (per the author's GitHub profile) · **Link:** [https://github.com/dalance/svlint](https://github.com/dalance/svlint) · **Type:** repository

- SystemVerilog linter compliant with IEEE 1800-2017, written in Rust on top of the author's sv-parser; MIT license, 396 stars, last pushed 2025-11-06.
- Integrates with most text editors via svls, the companion SystemVerilog language server, giving incremental in-editor feedback on SV designs.
- Distribution via release binaries, cargo, or snap; ships a PDF manual, pre-written rulesets (e.g., parseonly.toml), and wrapper scripts such as svlint-parseonly.
- As a linter it checks syntax, style, and common misuse rather than functional correctness — it is a fast, cheap first filter, not a proof tool.
- Relevance: linting catches dialect and style violations early; for cross-hardware porting of GPU kernels (e.g., CUDA to HIP or vendor-specific dialects), such static checks are the first line of defense before heavier formal methods are applied.

**Figures of interest:** No extractable figures; the README embeds a terminal-demo screenshot of the linter in action, see link.

## ROHD Verification Framework (rohd-vf)

**Title:** ROHD Verification Framework — hardware verification and testbench framework · **Authors:** not stated in source (maintained by Intel) · **Institution:** Intel · **Link:** [https://github.com/intel/rohd-vf](https://github.com/intel/rohd-vf) · **Type:** repository

- Verification framework built on ROHD (Rapid Open Hardware Development) in Dart that organizes testbenches similarly to UVM but eliminates UVM's macros and boilerplate; BSD-3-Clause, 49 stars, last pushed 2026-11-07, published on pub.dev as rohd_vf.
- Testbench and hardware execute natively in Dart in a single fully-debuggable process — no black-box vendor simulator; ROHD Cosim bridges testbenches to designs written in other languages such as SystemVerilog.
- Testbenches are organized with modular base classes (Monitor, Driver, Sequencer, Agent, Env, Test, Scoreboard); a single commented example file contains a complete counter testbench with sequences and a scoreboard.
- Provides a ready/valid verification user guide and a methodology that scales from "peek and poke" on small designs to full UVM-style environments for complex ones, with drastically lower startup cost for experienced UVM users.
- Relevance: the "testbenches are just software" philosophy — modern language, composable objects, real debugging — is a methodology that can wrap GPU-kernel test harnesses (checking kernel outputs against golden references) in a maintainable, cross-project way.

**Figures of interest:** No extractable figures embedded here; the README links to a testbench-architecture diagram (doc/rohdvfdiagram1.png) showing the Monitor/Driver/Sequencer/Agent/Env hierarchy, see link.

## Clafer-to-Alloy compiler in Lean 4

**Title:** clafer-compiler-lean — Structural Clafer-to-Alloy compiler in Lean 4, with machine-checked preservation proofs · **Authors:** Kacper Bak (GitHub: kbak), software and security engineer · **Institution:** not stated in source (independent; Scottsdale, AZ, USA per GitHub profile) · **Link:** [https://github.com/kbak/clafer-compiler-lean](https://github.com/kbak/clafer-compiler-lean) · **Type:** repository

- Compiler from Clafer (class + feature modeling language) to Alloy for structural and behavioral models, written in Lean 4 with machine-checked preservation proofs for its supported model representations; MIT license, small project (1 star) created 2026-10-20 and actively pushed.
- Accepts Clafer source or a guarded resolved-IR format and emits static or temporal Alloy under explicit profiles and bounds; compilation itself does not run a solver, keeping the compiler a pure translation.
- Connects the independent mathematical specifications in the author's clafer-semantics repository to a working native compiler; preservation has explicit representation, scope, observation, and numeric-range assumptions, documented as static and behavioral proof contracts.
- Supported scope spans declarations/cardinalities/containment/references/inheritance (structural encoding), Boolean logic, sets/relations, finite quantifiers and integer arithmetic (static expressions), and temporal operators/lifetimes/transitions (behavioral profile), validated against a complete Appendix 6 telematics model.
- Relevance: a compact end-to-end example of building software against formal specifications — the "compiler with preservation theorems" pattern is directly analogous to certifying tensor-compiler lowering passes (proving a transformation preserves semantics), with Alloy emission enabling lightweight finite-model checking of configurations.

**Figures of interest:** No extractable figures embedded here; the README contains a mermaid flowchart of the proof boundary (checked Clafer → compiler → checked Alloy, bridged by an independent semantics repository), see link.

## lean4-alloy

**Title:** lean4-alloy — Alloy: write C shims from within Lean code · **Authors:** Mac Malone (GitHub: tydeu) · **Institution:** Lean FRO (per the author's GitHub profile) · **Link:** [https://github.com/tydeu/lean4-alloy](https://github.com/tydeu/lean4-alloy) · **Type:** repository

- Lean 4 library for embedding external FFI code (currently C) directly inside Lean via alloy c extern def; it generates the corresponding C shim function (e.g., LEAN_EXPORT uint32_t _alloy_c_l_myAdd) from the Lean declaration.
- Exploits Lake's module facets and precompileModules so shims are built automatically during module compilation and remain usable in interpreted contexts such as #eval and editing.
- Provides examples ranging from a minimal my_add setup to a more complete demonstration ("S"); the library is explicitly work-in-progress, with LSP support for embedded C and wrapped-C-structure utilities as open TODOs. Apache-2.0, 86 stars, last pushed 2025-07-13.
- By keeping C source inside Lean modules, the boundary between verified Lean code and unverified native code becomes explicit, versioned, and built in the same build graph.
- Relevance: GPU-kernel verification frameworks frequently must drive native toolchains (assemblers, vendor runtimes, simulators) from Lean; FFI shims of this kind let a verified Lean environment orchestrate external compilers and hardware interfaces without leaving the proof setting.

**Figures of interest:** No extractable figures; see link.

## NoCompiler (Not Only Compiler)

**Title:** NoCompiler: a typed assembly framework for machine-code generation, optimization, and formal verification in Lean 4 · **Authors:** not stated in source (h5i-dev project) · **Institution:** not stated in source · **Link:** [https://github.com/h5i-dev/NoCompiler](https://github.com/h5i-dev/NoCompiler) · **Type:** repository

- Typed assembly framework: assembly annotated with function signatures, memory permissions, and loop invariants as `#: ` comments that any assembler still accepts; the CLI auto-generates typed RV64 assembly from supported Rust and C/C++ functions.
- Two proof modes, both with checker soundness proved in Lean 4 against formal machine semantics: memory safety (arithmetic constraints plus memory capabilities) and functional equivalence (relational reasoning over machine-code transformations).
- Minimal trusted computing base: only the Lean kernel, formal machine semantics, contract semantics, and user-assumed contracts are trusted; compilers, assemblers, tactics, and proof authors are not. AArch64 semantics is based on Google DeepMind's formal AArch64 model; RISC-V semantics is tested against LLVM, QEMU, and Sail but not proved equivalent to Sail.
- Benchmarks: memory safety verified on 23 of 29 musl 1.2.5 functions (RV64) and 20 of 29 (AArch64) without modifying the original instructions; AI-driven rewrites cut estimated cycles by up to 62% versus Clang -O3, with each rewrite proved equivalent in Lean 4.
- 132 stars, Apache-2.0, Rust plus Lean, site nocompiler.dev; two work-in-progress papers cover memory safety and equivalence/AI-driven binary optimization. Directly relevant to the PTX-vs-SASS question: it verifies at the machine-code layer, independent of which compiler produced the bytes.

**Figures of interest:** the README embeds two animated benchmark GIFs (musl memory-safety verification; AI-optimized cycle counts vs. Clang -O3), and the project site shows a vision diagram of prompts and compiler output converging into Lean-verified machine code plus before/after typed RV64 listings.

## Nagini

**Title:** Nagini: a static verifier for Python 3 (tool paper: "Nagini: A Static Verifier for Python", CAV 2018) · **Authors:** Marco Eilers (developer); tool paper by Marco Eilers and Peter Müller · **Institution:** ETH Zurich, Programming Methodology Group · **Link:** [https://github.com/marcoeilers/nagini](https://github.com/marcoeilers/nagini) · **Type:** repository

- Automatic static verifier for statically typed Python 3, built on the Viper verification infrastructure, with two backends: Silicon (symbolic execution) and Carbon (verification-condition generation via Boogie), discharging obligations with Z3.
- Permission-based specification language (documented in the repo wiki) covering memory safety, functional correctness, termination, and information-flow security: non-interference is checked via product programs constructed at the Viper intermediate-language level (CAV 2021 paper).
- Developed at the Programming Methodology Group at ETH Zurich; the encoding is described in detail in Marco Eilers's 2022 PhD thesis, and modular reasoning about object relations was added in a 2026 paper with Peter Müller.
- Ships an MCP server (verify_file, verify_method, verify_snippet tools) and a VS Code plugin; widely used as a verification backend in LLM research, including SWE-Proof, Google's VeriGuard, VeriCodeBench, and JetBrains' LLM specification-inference benchmarks.
- 317 stars, MPL-2.0, Python, active development (1,696 commits). Relevance: a mature auto-active verification pipeline whose ownership/permission model maps directly onto data-exclusivity questions (which thread may access which memory) in kernel verification.

**Figures of interest:** No figures; see link.

## Kani Rust Verifier

**Title:** The Kani Rust Verifier: a bit-precise model checker for Rust · **Authors:** Amazon Web Services team (Amazon Science publication lists Remi Delmas, Zyad Hassan, Qinheping Hu, Rahul Kumar, Felipe Monteiro, Thanh Nguyen, Adrian Palacios, Celina Val, Michael Tautschnig, Justus Adam, Daniel Schwartz-Narbonne, Carolyn Zech) · **Institution:** Amazon Web Services (model-checking GitHub org) · **Link:** [https://model-checking.github.io/kani/](https://model-checking.github.io/kani/) · **Type:** docs

- Open-source bounded model checker for Rust: proof harnesses are compiled from Rust's Mid-level Intermediate Representation (MIR) into CBMC's bit-precise engine, automatically checking undefined behavior, panics, arithmetic overflows, and user assertions with no annotation required for the safety class.
- Harnesses are test-like: `kani::any()` introduces symbolic inputs, and Kani either proves the property for all inputs below a bound or returns a concrete counterexample; monthly releases stay synchronized with recent nightly Rust.
- Developed and funded by AWS; used internally on Firecracker (five rate-limiter bugs and one VirtIO bug found and fixed) and s2n-quic, and it anchors a crowd-sourced Rust standard-library verification campaign with over 16,000 harnesses verified per code change.
- Function contracts, loop contracts, quantifiers, and function stubbing extend bounded checking toward unbounded verification; concurrency support is limited, and the trust base includes rustc, CBMC, and the SMT solver — Kani is not a foundational proof artifact.
- About 3.8k stars, Rust, MIT/Apache-2.0. Relevance for GPU work: it demonstrates the harness-plus-bounded-checking pattern at scale, where the chosen bound plays the role tile sizes play when verifying kernel semantics.

**Figures of interest:** No figures; see link.

## Velvet

**Title:** Velvet: a multi-modal verifier for imperative programs in Lean · **Authors:** not stated in source (verse-lab) · **Institution:** not stated in source (verse-lab organization) · **Link:** [https://github.com/verse-lab/velvet](https://github.com/verse-lab/velvet) · **Type:** repository

- Dafny-style auto-active verifier for imperative programs embedded in the Lean proof assistant, seamlessly combining SMT-inspired proof automation with Lean's interactive proof mode in one unified environment.
- Programs are shallowly embedded in monads (`Id`, `Option`, `StateT`, `ExceptT` and stacks thereof), with ghost state erased from compiled code, angelic or demonic nondeterminism, and partial versus total correctness verified separately and then combined.
- `#derive_tester_for` turns a contract into an executable checker that runs on concrete or randomly generated inputs ("testing before proving"); each proved method yields a `<name>.spec` Lean theorem that Velvet reuses at call sites and that users can exploit in handwritten proofs.
- Program specifications and proofs have access to Mathlib; the root package deliberately avoids a Mathlib dependency so it builds in minutes, while larger case studies live in a separate Lake package.
- 147 stars, Apache-2.0, Lean; Quint's tool reference lists it as a research prototype published at CAV 2026. Part of the verse-lab ecosystem alongside Veil and Lentil, and a candidate substrate for verifying kernel-like imperative loops inside Lean.

**Figures of interest:** No figures; see link.

## Aristo

**Title:** Aristo: an SDK for verifiable intent · **Authors:** not stated in source (Aretta / aretta-ai) · **Institution:** Aretta (aretta-ai) · **Link:** [https://github.com/aretta-ai/aristo](https://github.com/aretta-ai/aristo) · **Type:** repository

- SDK for "verifiable intent": a one-line claim is written as an `#[aristo::intent]` attribute above each Rust function; the SDK hashes the function body alongside the claim, classifies the verification status, and flags drift loudly when the two diverge.
- Per-claim verification tiers chosen by what the claim is worth: inspection, tests, formal proof (`verify = "full"`, currently limited to design partners via Aretta's backend), or an AI critic (`verify = "neural"`).
- Agent-first by design: official skills install into Claude Code, Cursor, Codex, OpenCode, and Antigravity; a git hook keeps the intent index in step, and coding agents write and verify intent as they code while humans judge each verdict.
- Alpha stage, MIT-licensed ("and it stays MIT"); Rust workspace of aristo, aristo-core, aristo-macros, and aristo-cli, with other-language SDKs planned to shell out to this CLI as the single source of truth.
- 68 stars. Relevance: it makes intent a first-class, drift-checked artifact for agent-edited codebases — a lightweight, CI-friendly analogue of the contract checking that GPU kernel verification demands.

**Figures of interest:** No figures; see link.

## kern

**Title:** KERN: a zero-trust L0–L5 verification gateway for AI-generated code · **Authors:** not stated in source (newmathphys) · **Institution:** not stated in source · **Link:** [https://github.com/newmathphys/kern](https://github.com/newmathphys/kern) · **Type:** repository

- Zero-trust verification gateway sitting between an AI coding agent and the repository: it replaces the boolean "tests passed" with four-valued Belnap B4 verdicts backed by an SMT solver, keeping the gate closed unless a claim is machine-checkable.
- Core written in Zig 0.17 with a native Z3 proof-DAG checker that re-checks solver certificates ("trusted: 0 | holes: 0"); the Belnap join preserves contradictory evidence as B (surfaced as HTTP 409 Conflict) instead of silently letting one policy win.
- Contracts live as inline comments (`@kern:requires`/`@kern:ensures`) extracted to SMT-LIB for Python, Zig, C, and Rust; QF_BV bit-vector theory catches i32/u64 overflow and division-by-zero that an unbounded integer model misses, and counterexamples are replayed by an independent concrete evaluator.
- Can-fail discipline: every check in its own suite is proven capable of failing (227 CHECK targets, 274 fault-injection cases); 147 Lean 4 theorems with 0 sorry; blind audits of curl, redis, and tigerbeetle reported 35 findings with 0 false accusations.
- 16 stars, AGPL-3.0, with an MCP server exposing 9 tools and an in-browser WASM playground where sabotaging one byte of a Z3 certificate is rejected. Relevance: the zero-trust gate pattern and bit-vector overflow checking apply directly to fixed-point and integer tensor arithmetic.

**Figures of interest:** the README embeds three SVG diagrams: a hero image contrasting a passing pytest run with KERN blocking the same patch, `kern-architecture.svg`, and `kern-proof-flow.svg` (source AST to contract to Z3 lemma to verdict with CEGIS feedback).

## Leslie: TLA in Lean 4

**Title:** Leslie: TLA in Lean 4 — a shallow embedding of the Temporal Logic of Actions · **Authors:** not stated in source (GitHub user rupakm) · **Institution:** not stated in source · **Link:** [https://github.com/rupakm/leslie](https://github.com/rupakm/leslie) · **Type:** repository

- Shallow embedding of the Temporal Logic of Actions in Lean 4, providing a framework for specifying and verifying concurrent and distributed systems with machine-checked proofs; built with Lake against Lean 4 v4.27.0.
- Offers Abadi–Lamport refinement mappings with stuttering and invariants, multi-action specifications (`ActionSpec`) with gated atomic actions, and CIVL-style layered refinement with mover types and Lipton reduction.
- Supports round-based distributed algorithms under the Heard-Of model with proof rules for round invariants, plus cutoff theorems that reduce verifying symmetric threshold protocols for all n to finite model checking (n ≤ K); random trace simulation tests invariants before formal verification.
- Example suite includes 2PC, single-decree Paxos (14 actions, 2 sorry), ticket lock, a KV store with three safety properties, flood-min, leader election, and OneThirdRule consensus — the last a fully machine-checked agreement proof for arbitrary n using a lock invariant and pigeonhole reasoning.
- 20 stars, Apache-2.0, Lean; ported from the verse-lab Lentil implementation, which derives from the tchajed/coq-tla library. Relevance: TLA-style concurrency reasoning inside Lean is a direct template for specifying GPU thread interleaving and memory models.

**Figures of interest:** No figures; see link (the README contains an ASCII project-structure tree and example status tables).

## TLA+ (Wikipedia)

**Title:** TLA+ — Wikipedia background reference · **Authors:** Wikipedia contributors; TLA+ created by Leslie Lamport · **Institution:** not stated in source (encyclopedic reference) · **Link:** [https://en.wikipedia.org/wiki/TLA%2B](https://en.wikipedia.org/wiki/TLA%2B) · **Type:** docs

- Background reference on Leslie Lamport's Temporal Logic of Actions: untyped state variables, a next-state relation, and temporal operators (always, eventually, leads-to) for describing transition systems.
- Documents the surrounding ecosystem: the TLC explicit-state model checker, the Apalache symbolic checker, the TLAPS prover, the PlusCal imperative front end, and the TLA+ Toolbox IDE.
- Records industrial adoption, notably at AWS (Newcombe et al., "Use of Formal Methods at Amazon Web Services", 2015) and other infrastructure companies running distributed services.
- Frames the central caveat that motivates this survey's second theme: a TLA+ model is a specification separate from the implementation, so the model-to-code gap must be bridged by other means.
- Serves as the canonical baseline against which Lean-embedded successors (Leslie, Veil, Hydro Lean) and their automation claims are compared in the entries that follow.

**Figures of interest:** No figures; see link.

## TLA+ to Lean 4 Rosetta Stone

**Title:** TLA+ ↔ Lean 4 Rosetta Stone (Prove It curriculum reference) · **Authors:** Indicogni LLC · **Institution:** Indicogni LLC · **Link:** [https://indicogni.com/learn/prove-it/26-state-machines/05-spec-first-with-an-agent/](https://indicogni.com/learn/prove-it/26-state-machines/05-spec-first-with-an-agent/) · **Type:** docs

- Cross-reference mapping every core TLA+/PlusCal construct to its idiomatic zero-dependency Lean 4 counterpart (Core/Std, pinned to Lean v4.36.0), filterable by category: state and init, next and UNCHANGED, invariants, refinement, termination.
- Covers the full pipeline: `VARIABLES` to typed `structure`, Init predicates, Next-state relations with record-update syntax that keeps unmentioned fields unchanged, TLC bounded checking reproduced as pure-BFS `#guard` exploration, inductive invariants, refinement mappings with stuttering, and termination via `termination_by`.
- Each pattern is copyable into a Lean 4 environment; the page is part of Indicogni's "Prove It: Formally Verified Software in Lean 4" curriculum with 6 live labs and 4 capstones.
- Licensing is unusually open for curriculum material: code MIT, prose and SVG diagrams CC BY 4.0, zero cookies/analytics/tracking.
- Relevance: a practical bridge for engineers who think in Lamport state machines to carry that intuition into Lean proofs — the same bridge needed to specify GPU concurrency and memory behavior in a proof assistant.

**Figures of interest:** No embedded figures; the page is organized as copyable side-by-side TLA+/Lean 4 pattern cards.

## Hydro Lean vs. TLA+ vs. Veil

**Title:** Hydro Lean, TLA+ and Veil — comparison page of the Hydro documentation · **Authors:** Hydro project (co-led by open-source developers from the Sky Computing Lab at UC Berkeley, Amazon Web Services, and various participating institutions) · **Institution:** UC Berkeley Sky Computing Lab / AWS / participating institutions · **Link:** [https://hydro.run/docs/hydro-lean/using/comparison/](https://hydro.run/docs/hydro-lean/using/comparison/) · **Type:** docs

- Compares three verification stacks on one protocol (a voting quorum with a coordinator collecting votes until minYes yes votes arrive): TLA+ checked with TLC, a Veil 2.0 module, and Hydro Lean; every tool output quoted is from a real run.
- Central distinction: TLA+ and Veil verify a model — a transition system over global state whose correspondence to the implementation is kept by hand — while Hydro Lean verifies the program that runs, proving its contract at a denotational semantics and carrying it to byte-level process traces.
- Network nondeterminism is handled three ways: message variables in TLA+, relations updated by actions in Veil, and types in Hydro Lean (orderless streams plus an explicit batch decision), so interleaving reasoning is done once in a generated coupling theorem rather than per invariant.
- Quantified costs: TLC explores 104,976 distinct states in about one second for a small instance; Veil discharges 45 SMT obligations in seconds with counterexamples-to-induction guiding invariant search; Hydro Lean needs roughly 155 lines of hand-written proof but covers arbitrary sizes and data the decidable fragment abstracts away.
- Liveness differs as well: TLA+ uses weak fairness and leads-to, Veil checks temporal properties over finite instances, while Hydro Lean's liveness support is an early experiment covering only the `collect_quorum` stage. Relevance: a rare side-by-side cost/automation comparison for choosing where to specify concurrency and memory behavior.

**Figures of interest:** No embedded figures; the page is built around paired code listings and a final costs-and-automation comparison table.

## The internet discovers TLA+. Now what?

**Title:** The internet discovers TLA+. Now what? · **Authors:** Anna Mészáros, Szilvia Ujváry, Kseniia Strelbytska, Balázs Szilágyi, Ferenc Huszár · **Institution:** Reasonable · **Link:** [https://reasonable.io/blog/tla-tutorial/](https://reasonable.io/blog/tla-tutorial/) · **Type:** tutorial

- Blog tutorial (September 25, 2026) prompted by Boris Cherny's viral TLA+ tweet, in which he used Opus 5.5 to model parts of the Claude Agent SDK in TLA+ and Lean, sparking broad interest in formal models for agentic coding.
- Explains TLA+ transition systems, safety versus liveness, and fairness assumptions (WF/SF) through an interactive five-level leader-election playground: 38 states for three computers, and a six-step counterexample trace when a rule is broken.
- Catalogs what TLA+ alone cannot do: TLC only explores finite instances, the model is not the implementation, and linear temporal logic cannot express branching-time or strategic properties (contrasting CTL and ATL, relevant to multi-agent systems).
- Surveys routes into modern provers: Lean (interactive), Verus (auto-active, specs beside Rust), and Veil (Lean-based state-machine framework; credited with verifying a sync engine and fixing 17 bugs, liveness still future work).
- Reports Reasonable's pipeline: a TLA+-to-Verus transpiler, a prover–reviewer loop with an anti-cheat gatekeeper, and 16,459 real TLA+ specification/property pairs turned into 3,000+ machine-checked Verus proofs plus a 40-task evaluation set.

**Figures of interest:** the post embeds an interactive five-level TLA+ leader-election playground (hand-stepped state machine with model-checker counterexample traces) alongside banner imagery.

## Fizzbee

**Title:** Fizzbee: a formal specification language and model checker for distributed systems · **Authors:** not stated in source (fizzbee-io) · **Institution:** not stated in source (fizzbee-io) · **Link:** [https://github.com/fizzbee-io/fizzbee](https://github.com/fizzbee-io/fizzbee) · **Type:** repository

- Formal methods language and model checker designed for developers of distributed systems, microservices, and cloud applications, billed as the "easiest-ever formal methods language".
- Specifications use a Starlark-like Python-subset syntax; the built-in explicit-state model checker models crashes and interleavings for the user, and the tool can also estimate performance and reliability probabilistically.
- Ships a pattern library and tutorials for two-phase commit, saga, and leader election, plus model-based testing (MBT) that generates Go adapter code connecting real code to the checked specification.
- Provides four AI coding-assistant skills (`fizz-spec`, `fizz-check`, `fizz-debug`, `fizz-mbt`) for Claude Code, Cursor, Gemini CLI, and other Agent Skills-compatible tools, installable via `fizz install-skills`.
- 389 stars, Apache-2.0, Go with a Bazel build, Docker images for linux/amd64 and linux/arm64, and an online playground; Quint's tool reference groups it with TLA+ and Quint as the approachable successors for practicing engineers.

**Figures of interest:** No figures; see link.

## Veil

**Title:** Veil: multi-modal verification of transition systems · **Authors:** not stated in source · **Institution:** not stated in source (verse-lab organization / Lean community) · **Link:** [https://veil.dev/](https://veil.dev/) · **Type:** docs

- Foundational framework for specifying, model checking, and proving safety and liveness properties of state transition systems, built using Lean 4 and built with Verso; positioned in the tradition of Ivy with decidable-fragment automation.
- DSL for protocol models: modules, relations, actions with require guards, `safety`/`invariant`/`temporal` clauses, and weak-fairness temporal logic (𝒲ℱ, leads-to, eventually) over uninterpreted sorts.
- Capability set: concrete and symbolic model checking, random simulation, a counterexample-to-induction (CTI) generator for discovering inductive invariants, UPDR synthesis, SMT-backed push-button proofs with interactive Lean fallback, and symbolic trace queries (`sat trace`/`unsat trace`).
- Integrated IDE experience through the Veil Verifier VS Code extension (counterexample and trace panes in the Lean InfoView), a browser playground, and agent skills for translating existing TLA+ specifications.
- Apache-2.0; the Reasonable blog credits Veil with verifying a sync engine and fixing 17 bugs, and Hydro's comparison shows its SMT-backed invariant checker discharging 45 obligations in seconds for every instance at once.

**Figures of interest:** the homepage shows a sample Veil module (a Ring leader-election protocol) and a screenshot of the VS Code InfoView with counterexample-to-induction and satisfying-trace panes.

## A Reference of Formal Verification Tools

**Title:** A Reference of Formal Verification Tools · **Authors:** Quint / Informal Systems (curated team) · **Institution:** Informal Systems (Quint) · **Link:** [https://quint.sh/guides/formal-verification-tools](https://quint.sh/guides/formal-verification-tools) · **Type:** docs

- Curated survey (last updated September 26, 2026) grouping verification tools by approach: model checkers (TLA+, Quint, PlusCal, FizzBee, P, Spin/Promela, Ivy, Veil, Alloy, PRISM), proof assistants (Rocq, Isabelle/HOL, Lean 4, Agda), verification-aware languages (Dafny, F*, Why3, Idris), and verifiers for existing code (Kani, Verus, Prusti, Creusot, Stateright, Frama-C, CBMC, Gobra, Nagini, SPARK, Certora).
- Includes a comparison table of what each tool expresses, how it checks, and the maturity of its AI tooling (official, community, or research), with per-tool links to MCP servers and agent skills.
- Status notes useful for dating the field: Velvet is listed as a research prototype published at CAV 2026, Aristo as alpha with formal-proof tiers limited to design partners, and Bend 2 and LemmaScript flagged as new and worth watching.
- Selection guidance: weigh whether the tool can express the properties and adversarial surface, balance cost against level of guarantee, and keep continuous guardrails (conformance testing, code generation) so verified behavior does not rot with each pull request.
- Caveat directly relevant to GPU work: most existing-code verifiers check one program at a time, so bugs arising from interactions between services or processes — often the costliest — remain out of reach of that approach.

**Figures of interest:** No embedded figures; the page uses grouped tool cards and one large comparison table.

## Learning Formal Verification

**Title:** Learning Formal Verification — theorem proving with Lean and specifying systems with TLA+ · **Authors:** not stated in source (GitHub user unbalancedparentheses) · **Institution:** not stated in source · **Link:** [https://github.com/unbalancedparentheses/learning_formal_verification](https://github.com/unbalancedparentheses/learning_formal_verification) · **Type:** repository

- Curated learning-path repository (single README, 2 commits, 0 stars at collection time) combining two tracks: theorem proving with Lean 4 and specifying systems with TLA+.
- Lean track: Theorem Proving in Lean 4, Functional Programming in Lean, Mathematics in Lean, the Natural Number Game, metaprogramming in Lean 4, Certified Programming with Dependent Types, the Lean 4 type-theory paper by Ullrich and de Moura, and LeanDojo.
- TLA+ track: Lamport's Specifying Systems and video lectures, Hillel Wayne's Learn TLA+ and Practical TLA+, the official examples repository, the Dr. TLA+ series, plus production case studies (Raft TLA+ specification, CockroachDB's parallel-commits blog, Elasticsearch formal models, and the AWS Newcombe et al. 2015 paper).
- Also lists verified distributed-systems papers (IronFleet, Verdi, Chapar) and adjacent prover resources (Software Foundations for Coq, Concrete Semantics for Isabelle/HOL, Blanchette's Hitchhiker's Guide to Logical Verification in Lean 4).
- Relevance: an onboarding map for engineers entering formal verification of concurrent systems, and a compact bibliography for the survey's education angle; author affiliation not stated in source.

**Figures of interest:** No figures; see link.

## Process-Driven Autoformalization in Lean 4 (FormL4)

**Title:** Process-Driven Autoformalization in Lean 4 · **Authors:** Jianqiao Lu, Yingjia Wan, Zhengying Liu, Yinya Huang, Jing Xiong, Chengwu Liu, Jianhao Shen, Hui Jin, Jipeng Zhang, Haiming Wang, Zhicheng Yang, Jing Tang, Zhijiang Guo · **Institution:** The University of Hong Kong; Huawei Noah's Ark Lab; University of Cambridge; City University of Hong Kong; Sun Yat-sen University; HKUST · **Link:** [https://arxiv.org/html/2406.01940v1](https://arxiv.org/html/2406.01940v1) · [PDF](https://arxiv.org/pdf/2406.01940) · **Type:** paper

- Introduces FormL4 (Formalization for Lean 4), a benchmark evaluating LLM autoformalization of natural-language mathematics into Lean 4, covering questions, answers, formal statements, and proofs.
- Proposes a Process-Supervised Verifier (PSV) model that uses precise feedback from the Lean 4 compiler to improve autoformalization rather than relying only on outcome-level signals.
- Experiments show PSV improves autoformalization accuracy while needing less filtered training data; fine-tuning on data with detailed process information lets the model leverage that data more effectively.
- Relevant to LLM-driven verification of GPU/tensor kernels because it establishes that compiler-grade feedback loops (here, Lean elaboration errors) are the key training signal for turning informal specs into machine-checkable statements.
- Dataset and code released at github.com/rookie-joe/PDA; the paper spans 32 pages with 1 figure and 15 tables.

**Figures of interest:** — pipeline overview of the process-driven autoformalization approach (token forml4_overview).

## Construction-Verification: A Benchmark for Applied Mathematics in Lean 4 (AMBER)

**Title:** Construction-Verification: A Benchmark for Applied Mathematics in Lean 4 · **Authors:** Bowen Yang, Yi Yuan, Chenyi Li, Ziyu Wang, Liangqi Li, Bo Zhang, Zhe Li, Zaiwen Wen · **Institution:** Peking University; Ant Digital Technologies, Ant Group · **Link:** [https://arxiv.org/html/2602.01291v1](https://arxiv.org/html/2602.01291v1) · [PDF](https://arxiv.org/pdf/2602.01291) · **Type:** paper

- Introduces AMBER (Applied Mathematics BEnchmark for Reasoning), a Lean 4 benchmark spanning convex analysis, optimization, numerical algebra, and high-dimensional probability.
- Enforces a construction-verification workflow: the agent must first define an explicit solution (concrete value or executable algorithm) and then prove its correctness, unlike benchmarks that only verify declarative propositions.
- Beyond theorem proving, tasks include evaluation, algorithm design, and representation transformation — the constructive style closest to what kernel verification requires (synthesize a candidate, then certify it).
- Key finding: current models struggle with constructive tasks, and general-purpose reasoning models consistently outperform specialized theorem provers, attributed to "tactical overfitting" induced by proof-corpus fine-tuning.
- Suggests that for LLM-driven GPU/tensor kernel work, instruction-following versatility may matter more than prover-specific tuning when tasks demand synthesizing implementations, not just closing goals.

**Figures of interest:** No extractable figures; see link.

## How Powerful are LLMs in Generating Formal Program Specifications? (Coins)

**Title:** How Powerful are LLMs in Generating Formal Program Specifications? · **Authors:** Fanpeng Yang, Xing Li, Shuling Wang, Jie An, Zeyu Sun, Shenghua Feng, Wenhan Wang, Weiyi Wang, Naijun Zhan, Fanjiang Xu · **Institution:** Institute of Software, Chinese Academy of Sciences (ISCAS); University of the Chinese Academy of Sciences (UCAS); Peking University; Zhongguancun Lab · **Link:** [https://arxiv.org/html/2608.13077v2](https://arxiv.org/html/2608.13077v2) · [PDF](https://arxiv.org/pdf/2608.13077) · **Type:** paper

- Introduces Coins, a Rocq-based evaluation framework that assesses LLM-generated program specifications by instantiating them on trusted test cases and generating concrete proof obligations.
- Designed around the asymmetry of formal reasoning: a successful proof is reliable evidence of specification quality, while a proof failure is inherently ambiguous — avoiding conflation of proof difficulty with spec quality.
- Conducts a large-scale study on HumanEval with curated human-written Rocq specifications; finds specification generation remains a formidable challenge and that verification complexity can obscure genuine differences in specification quality.
- Concludes that accurate specification evaluation, rather than model scaling alone, is central to measuring LLM capability for specification synthesis; test-case-based formal reasoning is a more faithful and discriminative measure of progress.
- Directly relevant to kernel work: tensor kernels need precise pre/post-conditions, and Coins' instantiate-and-prove methodology is a template for grading LLM-written kernel specifications independently of implementation difficulty.

**Figures of interest:** No extractable figures; see link.

## VeriSoftBench: Repository-Scale Formal Verification Benchmarks for Lean

**Title:** VeriSoftBench: Repository-Scale Formal Verification Benchmarks for Lean · **Authors:** Yutong Xin, Qiaochu Chen, Greg Durrett, Işil Dillig · **Institution:** The University of Texas at Austin; New York University · **Link:** [https://arxiv.org/html/2602.18307v1](https://arxiv.org/html/2602.18307v1) · [PDF](https://arxiv.org/pdf/2602.18307) · **Type:** paper

- Benchmark of 500 Lean 4 proof obligations drawn from open-source formal-methods developments, packaged to preserve realistic repository context and cross-file dependencies (COLM 2026).
- Motivated by the observation that most LLM proof-automation benchmarks come from the Mathlib mathematics ecosystem, whereas software-verification proofs live in definition-rich codebases with substantial project-specific libraries.
- Finding 1: provers tuned for Mathlib-style mathematics transfer poorly to this repository-centric setting.
- Finding 2: success correlates strongly with transitive repository dependence — tasks whose proofs draw on large multi-hop dependency closures are less likely to be solved; Finding 3: curated dependency-closure context outperforms exposing the full repository but still leaves large headroom.
- Benchmark and evaluation suite released at github.com/utopia-group/VeriSoftBench; the dependency-closure result implies LLM kernel verifiers must manage context selection across large tensor-library codebases, not just single files.

**Figures of interest:** No extractable figures; see link.

## Lean4Code — Lean 4 Code Editor

**Title:** Lean4Code: a VSCodium-based Lean-native code editor · **Authors:** lean-dojo organization (contact listed as adkisson@wustl.edu) · **Institution:** lean-dojo / Washington University in St. Louis (per README contact) · **Link:** [https://github.com/lean-dojo/lean4code](https://github.com/lean-dojo/lean4code) · **Type:** repository

- Official build repo and releases for Lean4Code, a VSCodium-based code editor purpose-built for Lean 4 development across all three major operating systems.
- Created by the LeanDojo team to minimize the barrier to entry for getting started with Lean and the LeanDojo tooling, providing "a truly intuitive Lean experience."
- Built-in features: the VS Code Lean 4 extension downloaded and built in, automatic download and integration of LeanCopilot, and a one-click LeanDojo tracing experience.
- Ships an integrated agentic AI assistant, positioning the editor itself as a delivery vehicle for LLM-assisted proving rather than a plain text editor.
- Modest traction (19 stars per GitHub API at time of writing), but notable as the editor layer of the LeanDojo ecosystem that many LLM theorem-proving pipelines depend on.

**Figures of interest:** No extractable figures; see link.

## LeanDojo — AI-Assisted Theorem Proving in Lean

**Title:** LeanDojo: AI-Assisted Theorem Proving in Lean (project site) · **Authors:** Kaiyu Yang, Aidan Swope, Alex Gu, Rahul Chalamala, Peiyang Song, Shixing Yu, Saad Godil, Ryan Prenger, Anima Anandkumar (original LeanDojo paper) · **Institution:** Caltech; NVIDIA; MIT; UC Santa Barbara; UT Austin · **Link:** [https://leandojo.org/leandojo.html](https://leandojo.org/leandojo.html) · **Type:** repository

- Project site for LeanDojo, described as foundational infrastructure bridging Python-based machine learning and the Lean prover environment; the original LeanDojo library is now deprecated in favor of LeanDojo-v2.
- Original paper published at NeurIPS 2023: extracts proofs from Lean into training datasets (ASTs, file dependencies, proof states, tactics, premise annotations) and lets trained models interact with Lean's proof environment.
- Introduces ReProver, an encoder-decoder model that, given a proof state, retrieves premises from the math library and generates the next tactic — retrieval-augmented theorem proving.
- The site indexes the whole LeanDojo family: LeanAgent, LeanCopilot, LeanProgress, LeanIDE, TorchLean, FloatLib, LeanPDE, BRIDGE, ITPEval, and QuantumLean-Bench.
- Relevant to LLM-driven kernel verification because LeanDojo's data-extraction and prover-interaction layer is the standard substrate on which many Lean 4 proof-automation agents (including those targeting verified code) are built.

**Figures of interest:** No extractable figures; see link.

## LeanDojo-v2 — End-to-End Framework for AI-Assisted Lean 4 Theorem Provers

**Title:** LeanDojo-v2: An end-to-end framework for training, evaluating, and deploying AI-assisted theorem provers for Lean 4 · **Authors:** Ryan Hsiang, William Adkisson, Robert Joseph George, Anima Anandkumar (per project site) · **Institution:** National Taiwan University; Washington University in St. Louis; California Institute of Technology · **Link:** [https://github.com/lean-dojo/LeanDojo-v2](https://github.com/lean-dojo/LeanDojo-v2) · **Type:** repository

- End-to-end framework combining repository tracing, lifelong dataset management, retrieval-augmented agents, Hugging Face fine-tuning, and external inference APIs into one toolkit (166 stars; Python; homepage leandojo.org).
- Repository tracing automatically clones Lean repositories (GitHub or local) and instruments them to extract theorem information, proof states, and structured training data.
- Lifelong dataset management keeps repositories sorted by difficulty and appends new theorems without full retracing; supports HFAgent (local SFT/GRPO fine-tuning), ExternalAgent (HF Inference API), and LeanAgent (lifelong retrieval-augmented learning).
- Training options include SFTTrainer with LoRA support, GRPOTrainer for reinforcement learning, and RetrievalTrainer for dense premise selection; supports both whole-proof generation and sequential tactic-level proof search via Pantograph, plus LeanProgress step-prediction integration.
- Presented at NeurIPS Mathematical Reasoning and AI 2025; for kernel verification, it is the current open infrastructure for training prover agents that could be pointed at tensor-kernel proof obligations.

**Figures of interest:** No extractable figures; see link.

## Leanstral — Mistral AI's Open-Source Foundation for Trustworthy Vibe-Coding

**Title:** Leanstral: Open-Source foundation for trustworthy vibe-coding · **Authors:** Mistral AI (announced by Mistral) · **Institution:** Mistral AI · **Link:** [https://mistral.ai/news/leanstral/](https://mistral.ai/news/leanstral/) · **Type:** blog

- Released March 16, 2026: Leanstral is described as the first open-source code agent designed specifically for Lean 4, targeting high-stakes domains from frontier research mathematics to mission-critical software where human review is the bottleneck.
- Highly sparse architecture with 6B active parameters (Leanstral-120B-A6B), trained for operating in realistic formal repositories; weights released under Apache 2.0, available in Mistral vibe's agent mode and via a free API endpoint.
- Introduced FLTEval, an evaluation suite that scores models on completing all formal proofs and correctly defining new concepts in PRs to the Fermat's Last Theorem (FLT) project, moving beyond isolated competition-math problems.
- On FLTEval, Leanstral beats much larger open models (GLM5-744B-A40B ~16.6, Kimi-K2.5-1T-A32B ~20.1; Qwen3.5-397B-A17B needs 4 passes for 25.4) — Leanstral reaches 26.3 at pass@2 and 31.9 at pass@16.
- Cost story: Leanstral pass@2 scores 26.3 for $36 versus Sonnet 4.6's 23.7 for $549 and Opus 4.6's 39.6 for $1,650; specifically trained to work with lean-lsp-mcp, illustrating MCP-based tool integration for provers.

**Figures of interest:** No extractable figures; see link.

## Anthropic formal-math — Machine-Checked Lean 4 Formalizations

**Title:** anthropics/formal-math — Machine-checked Lean 4 formalizations published by Anthropic · **Authors:** Anthropic (project contributors include Claude, per README) · **Institution:** Anthropic · **Link:** [https://github.com/anthropics/formal-math](https://github.com/anthropics/formal-math) · **Type:** repository

- Collection of machine-checked Lean 4 formalizations published by Anthropic; ~2,037 stars per GitHub API at time of writing, language Lean, last updated December 2026.
- Each subdirectory is a self-contained Lake project with its own toolchain pin, README, and build instructions, following the Palomar submission template (Challenge.lean / Solution.lean / comparator.json / formalization.yaml) and submitted to the Palomar registry.
- Notable entries include zeta23 (majority of Riemann zeta zeros simple and on the critical line), 3sum-apsp (3SUM in O(n^1.9992), (min,+)-product and APSP bounds), eth (a refutation of the Exponential Time Hypothesis), vp-vnp (VP ≠ VNP for circuits), and lattices.
- Several projects are explicitly attributed to Claude as author in the README, making this a concrete artifact of LLM-produced research mathematics that has been mechanically checked.
- Relevance: provides packaging conventions (pinned toolchains, comparator files) that kernel-verification projects could reuse to publish and diff AI-generated proofs at scale.

**Figures of interest:** No extractable figures; see link.

## OpenAI Math — Mathematical Manuscripts and Lean Proof Artifacts

**Title:** openai/math — Mathematical manuscripts and supporting proof artifacts · **Authors:** An unnamed internal OpenAI model (per README); OpenAI · **Institution:** OpenAI · **Link:** [https://github.com/openai/math](https://github.com/openai/math) · **Type:** repository

- Repository of mathematical manuscripts and supporting proof artifacts produced by an unnamed internal OpenAI model; ~18,955 stars per GitHub API at time of writing, language Lean.
- Created because OpenAI expanded evaluations of open research problems after saturating existing mathematical benchmarks; some outputs build on earlier model-produced results.
- Current catalogue: 736 manuscripts organized into 376 families, each family grouping related papers (principal result, companion arguments, consequences, alternative proofs) and classified by mathematical discipline, with a manuscript map in CONTENTS.md.
- Results are at different stages of verification — not all have accompanying Lean formalizations — and OpenAI describes them as "raw research data, rather than polished academic papers," deferring to the math community on credit and precedence.
- For this survey it is the largest public artifact of LLM-driven mathematical output, useful as a baseline for what unaided LLM research produces versus what verified kernel work demands.

**Figures of interest:** No extractable figures; see link.

## LeanPDE: PDEs, rigorous numerics, and singularity formation in Lean

**Title:** LeanPDE — BlowupZoo, PDEAtlas, SymLean (companion paper: “Formalizing Leray–Hopf Nonuniqueness for the Unforced Navier–Stokes Equations”, arXiv:2612.04720) · **Authors:** Robert Joseph George, Changhe Yang, Peicong Song, Thomas Y. Hou, Anima Anandkumar · **Institution:** California Institute of Technology · **Link:** [https://leandojo.org/leanpde.html](https://leandojo.org/leanpde.html) · **Type:** library collection + paper (LeanDojo project; Apache-2.0)

- Collection of three Apache-2.0 Lean 4 libraries for PDEs (BlowupZoo, PDEAtlas, SymLean); with FloatLib and Mathlib, analysis and rigorous numerics live in one proof: infinite-dimensional estimates are Lean theorems, finite-dimensional inequalities are numerical certificates checked by Lean’s kernel — a solver or AI agent can find the numbers and nothing it does has to be trusted.
- BlowupZoo: Polymath-style map of blowup/nonuniqueness results — 945 results in ten families with 2,571 relations; a “ladder” of Lean proofs from the ODE u′ = uᵛ to Leray–Hopf nonuniqueness; 18 proof graphs open down to declarations.
- Headline result: complete formalization of the Hou–Wang–Yang computer-assisted proof that suitable Leray–Hopf solutions of the unforced 3D Navier–Stokes equations are not unique — over 117,000 numerical certificates checked in the kernel without trusting the compiler or runtime.
- PDEAtlas follows Evans’ *Partial Differential Equations* (chapters 2–12) with a Blueprint linking statements/proof ideas to Lean declarations; SymLean is a CAS inside Lean 4 (<span class="mono">#cas</span>, <span class="mono">cas</span>/<span class="mono">cega</span> tactics) where every answer returns as a kernel-checked theorem — heuristic or external algorithms need not be trusted.
- Relevance to this survey: the certified-numerics pattern (solver finds numbers, kernel checks certificates) is the same obligation shape as verified GEMM accumulation with bounded round-off (§3.6) — and it is the strongest public demonstration of AI-assisted mathematics being made trustworthy by Lean’s kernel.

**Figures of interest:** <figure class="fig" id="fig10"><img src="data:image/webp;base64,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" alt="The BlowupZoo map: clusters of results for ODEs, Burgers' equation, heat and wave equations, active scalars, conservation laws, 1D vorticity models, Euler and Boussinesq, Navier–Stokes, nonuniqueness and elliptic systems, with the blowup ladder path" loading="eager"><figcaption><b>Figure 9.10.</b> The BlowupZoo map: 945 results in ten families and the relations between them; the orange path climbs the blowup ladder from u&prime; = u&#7515; (level 0) to Navier&ndash;Stokes nonuniqueness (level 8) and unforced Navier&ndash;Stokes (level 9). Source: <a href="https://leandojo.org/leanpde.html">leandojo.org/leanpde.html</a> (see LeanPDE: PDEs, rigorous numerics, and singularity formation in Lean).</figcaption></figure>

## "If it compiles, it is correct (almost)" — LambdaClass Lean 4 for ZK

**Title:** If it compiles, it is correct (almost): an introduction to Lean 4 for ZK systems and engineering · **Authors:** LambdaClass (blog post) · **Institution:** LambdaClass · **Link:** [https://blog.lambdaclass.com/if-it-compiles-it-is-correct-almost-an-introduction-to-lean-4-for-zk-systems-and-engineering-2/](https://blog.lambdaclass.com/if-it-compiles-it-is-correct-almost-an-introduction-to-lean-4-for-zk-systems-and-engineering-2/) · **Type:** blog

- Published January 29, 2026 (19-minute read) by LambdaClass, part of their effort to bring formal methods into production systems, including formalizing the kernel of Concrete, their systems programming language, in Lean 4.
- Pedagogical arc: Lean 4 as both a functional language and interactive theorem prover; type theory vs. naive set theory; the typing judgment t : T; Curry-Howard isomorphism and its consequences for program correctness.
- Argues that "tests tell you what didn't fail; proofs tell you what can't fail," motivated by ZK stakes where a single bug can compromise billions of dollars, and by audits being human and incomplete.
- Includes a practical example: formally verifying an addition constraint common in ZK systems, with setup, proof walkthrough, and concrete examples; also covers certified code extraction (specs proven, then compiled to efficient C).
- Useful background for engineers transitioning to verified tensor/GPU kernel work: it demonstrates the exact compile-and-extract workflow that kernel verification projects (e.g., Lean-based PTX verifiers) build on.

**Figures of interest:** No extractable figures; see link.

## Bend 2 — A Fast Language That Blocks AI Mistakes via Proof

**Title:** Bend 2: a fast language that blocks AI mistakes via proof · **Authors:** bendlang organization (individual authors not stated in source) · **Institution:** not stated in source · **Link:** [https://github.com/bendlang/bend](https://github.com/bendlang/bend) · **Type:** repository

- Positions itself for a "post-AGI economy" where humans stop writing code and instead communicate intent to AIs in an ambiguity-free language: precise "laws," mechanically checked proofs, and a fast compiler.
- Performance targets: as fast as C on CPU and as fast as CUDA on GPU; README claims single-core speed rivaling hand-written C and scaling to 1000s of cores, with the entire language running on GPU with full memory unification.
- Proof-checking claim: the compiler "checks, in under a second, files that other projects would take minutes," with README benchmark GIFs comparing Bend vs. Isabelle, Agda, Lean, and Rocq.
- Parallelism is automatic — "no threads, no locks, no kernels to write": splitting work spreads calls across every core (demo splits pow2(20) over 4,096 GPU cores and folds back); topics include cuda, gpu, metal, dependent-types.
- Strong traction (~26,210 stars, TypeScript-based toolchain, homepage bend-lang.com); relevant as an alternative route to trustworthy AI-generated code: language-level linearity/purity blocking mistakes rather than post-hoc proof agents.

**Figures of interest:** No extractable figures; see link.

## Clara — Project Management for Teams That Work with Coding Agents

**Title:** Clara: project management for software teams that work with coding agents · **Authors:** sherwinvishesh (individual contributors not stated in source) · **Institution:** not stated in source · **Link:** [https://github.com/sherwinvishesh/clara](https://github.com/sherwinvishesh/clara) · **Type:** repository

- "Jira tracks work. Clara ships it." — guardrails and memory for AI-written code, living in your repo; ~961 stars, TypeScript, Apache-2.0, npm package clara-ipm, Node 22+.
- The board is a folder of Markdown files in the repository — no server, no database, no account; humans use a CLI or web board, agents use the same board over MCP (19 tools per README badge).
- Agents claim tickets, work in their own git worktrees, and hand work in for review; around the board sits a "second brain": a project wiki that agents keep, linked to every ticket, document, and code file they name.
- Topics include agile, ai-agents, claude-code, codex, coding-agents, kanban, model-context-protocol, and git-worktree — i.e., it is orchestration infrastructure for mixed human/agent engineering teams.
- Included here because LLM-driven formal verification at scale is a coordination problem: verified-kernel projects will need agent-facing task management (ticket claims, review handoff) of exactly this kind.

**Figures of interest:** No extractable figures; see link.

## Functional Programming in Lean (official Lean 4 book)

**Title:** Functional Programming in Lean · **Authors:** David Thrane Christiansen (original released by Microsoft Corporation, 2023, CC BY 4.0; current version modified by the author, © 2023–2025 Lean FRO, LLC) · **Institution:** Lean FRO / Lean community · **Link:** [https://lean-lang.org/functional_programming_in_lean/](https://lean-lang.org/functional_programming_in_lean/) · **Type:** book (source: [github.com/leanprover/fp-lean](https://github.com/leanprover/fp-lean))

- The official Lean 4 programming book; its chapter 1 “Getting to Know Lean” summary (§1.9) is the source for this article’s executive-summary [“Lean in a nutshell” infographic](#ov-lean) and the [§3.9 cheat sheet](#s39).
- Six conceptual pillars (per the §1.9 summary): evaluation of expressions (immutable variables, lazy branches); first-class curried functions (fun, centered dots, def/let); types as both lightweight specifications and arbitrary mathematics; structures (product) vs inductives (sum) with pattern-matching consumption; UTF-8 strings with copy-avoiding slices; recursion restricted so termination is provable.
- The book’s thesis matters for verification: types “express lightweight specifications for programs that are checked by the Lean compiler, obviating the need for certain classes of unit test” — the same Curry-Howard point the LambdaClass intro makes for ZK engineering (ref-46).
- Chapters 3–6 cover overloading/type classes and monads (Functor → Applicative → Monad → transformers); chapter 7 covers dependent types; chapter 8 covers programming, proving, and performance together.
- Relevance: the canonical on-ramp for readers new to Lean — every surveyed verification system (TensorLean, TxVerify, SentryWard’s Lean output, MojoProof, lean_kernel_verify) is read against this language baseline; the “termination must be provable” restriction is the language-level counterpart of the Termination theorem (§3.6).

**Figures of interest:** No extractable figures (the book is prose + code); the chapter/section navigation table and the §1.9 summary’s six concept blocks are the structural “figures” of interest. See [notes/lean-lang-fpi.html](notes/lean-lang-fpi.html) and Functional Programming in Lean (official Lean 4 book).

## CDNA 5 instruction set architecture

**Title:** AMD Instinct CDNA5 Instruction Set Architecture (PDF) · **Authors:** AMD · **Institution:** AMD · **Link:** [AMD CDNA5 ISA (PDF)](https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna5-instruction-set-architecture.pdf) · **Type:** ISA document

- Authoritative source for the CDNA 5 (MI455X-generation) instruction encodings; the README lists it as a primary ISA reference.
- Defines the WMMA (Wave Matrix Multiply Accumulate) family — <span class="mono">V_WMMA_*</span> (16x16 tiles, K=4/32/64/128; sparse <span class="mono">V_SWMMAC_*</span>); the doc contains no MFMA instructions; wave32-only execution; block-scaled FP8/BF8, FP6/BF6, FP4 with 8-bit scale factors (E8M0/E5M3/E4M3, block 16/32).
- Adds Asynchronous Memory Load/Store (§10.8) with ASYNCcnt/TENSORcnt counters + Tensor DMA descriptors (§10.11.4); wave32-only execution (the doc states the device supports only wave32; wave64 appears only in generic pseudocode/STATUS fields).
- Synchronization and exclusivity via <span class="mono">s_barrier</span> workgroup barriers, scoped atomics (WGP$/L2$/DEV/SYS scopes), and cache-scope controls — the fragment a TensorLean-style formalization would mechanize for AMD.
- The TensorLean paper itself lists extending to other GPU architectures (such as AMD) as future work (§8); this document is the contract such a port would be written against.

**Figures of interest:** No extractable figures (PDF); the instruction encoding tables and the matrix-instruction shape tables are the diagrams of interest. See AMD "CDNA5" Instruction Set Architecture Reference Guide and [notes/cdna5-isa.html](notes/cdna5-isa.html).

## MI300X (CDNA 3) instruction set architecture

**Title:** AMD Instinct MI300 (CDNA3) Instruction Set Architecture (PDF) · **Authors:** AMD · **Institution:** AMD · **Link:** [AMD MI300/CDNA3 ISA (PDF)](https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-mi300-cdna3-instruction-set-architecture.pdf) · **Type:** ISA document

- Defines the CDNA 3 ISA executed on MI300X: wavefronts of 64 threads, local data share (LDS) as the shared-memory analogue, and architectural vector registers (AGPRs).
- V_MFNA/V_MFMA matrix instructions carry explicit, documented shapes accumulating into AGPRs — synchronous vector instructions whose accumulation order is part of the documented contract.
- This documented accumulation order is precisely what PTX's asynchronous wgmma/tcgen05 commit-group tracking leaves underspecified (§5), making CDNA 3 an easier target to model.
- Data movement via buffer instructions; coherence/exclusivity via scoped atomics and semaphore barriers — the three pieces a happens-before formalization needs.
- Basis of the survey's §2.2 analysis and of the “closest port” score in Table 6.1.

**Figures of interest:** No extractable figures (PDF); matrix-instruction shape tables and the memory-hierarchy diagram are of interest. See AMD Instinct MI300 (CDNA3) Instruction Set Architecture Reference Guide.

## Intel AMX (tile architecture)

**Title:** Intel® Architecture Instruction Set Extensions Programming Reference (AMX; document 790021) · **Authors:** Intel · **Institution:** Intel · **Link:** [Intel AMX reference](https://www.intel.com/content/www/us/en/content-details/790021/intel-architecture-instruction-set-extensions-programming-reference.html) · **Type:** ISA document

- Defines the Advanced Matrix Extensions: tile registers TM0–TM7 (each 16 rows × 64 bytes) forming a per-core tile register file.
- Instruction families: tile configuration, tile zeroing, tile load/store (row-major), and tile matrix-multiply-accumulate with separate BF16 and INT8 datapaths.
- Tile matrix operations are single-threaded per core: the concurrency problem collapses to ordinary thread-level coherence, removing the warp-specialization bug class entirely (§6.3).
- Data movement is explicit (tile load/store) but has no thread-level synchronization obligations of its own — exclusivity reduces to standard SMP concerns.
- In the transfer scorecard (Table 6.1), AMX rates high-transfer precisely because it *removes* the L2 concurrency layer rather than transferring it.

**Figures of interest:** No extractable figures from the landing page; the tile-register layout diagram and the instruction-summary table in the full reference are of interest. See Intel® Architecture Instruction Set Extensions Programming Reference (AMX).

## Arm Scalable Matrix Extension (SME)

**Title:** Arm SME Overview: SME and SME2 (documentation 109246) · **Authors:** Arm · **Institution:** Arm · **Link:** [Arm documentation 109246](https://support.arm.com/documentation/109246/0101/SME-Overview/SME-and-SME2) · **Type:** ISA document

- Introduces streaming SVE mode: the ZA outer storage holds the matrix accumulator while streaming mode is enabled.
- SVCR (streaming SVE control register) governs entry/exit of streaming mode and the associated state — a hardware-managed context switch between vector and matrix execution.
- Outer-product matrix instructions accumulate into ZA; like AMX, the matrix extension is single-threaded per processing element, so data exclusivity is an SMP coherence question rather than a warp-race question.
- SME2 extends the instruction family (multi-vector outer products); the overview document is the README's cited reference.
- In the transfer scorecard, SME follows the AMX pattern: high transfer with a simplified concurrency layer.

**Figures of interest:** No extractable figures; the streaming-mode state diagram (SVE ↔ streaming SVE via SVCR) and the ZA storage-layout figure are of interest. See Arm SME Programmer's Guide (Scalable Matrix Extension; doc 109246_0101).

## Intel vISA (virtual ISA)

**Title:** Intel Graphics Compiler — vISA instruction set (documentation/visa/6_instructions.md) · **Authors:** Intel (IGC project) · **Institution:** Intel · **Link:** [vISA 6_instructions.md](https://github.com/intel/intel-graphics-compiler/blob/master/documentation/visa/6_instructions.md) · **Type:** ISA document (repo)

- vISA is Intel's documented *virtual* instruction set for Intel graphics hardware — structurally the closest non-NVIDIA analogue to PTX in this survey.
- Instruction classes include arithmetic (fp32/fp16), memory send/compute messages, send operations, and synchronization primitives; the compiler lowers vISA to each hardware generation.
- Being a virtual ISA with a documented contract, it supports the same Layer-1 mechanization strategy as PTX: formalize the used fragment, fail-closed on anything undocumented.
- The virtual→native lowering is again a trusted step in the model × lowering × silicon composition (§5); Intel's compiler is the analogue of ptxas.
- In the transfer scorecard, Intel GPUs rate high-transfer for exactly this structural similarity to the PTX case.

**Figures of interest:** The instruction-class tables in the markdown document are the figures of interest. See Intel VISA Instruction Set (intel-graphics-compiler documentation/visa/6_instructions.md).

## AWS Trainium / Inferentia2 architecture

**Title:** Trainium/Inferentia2 Architecture Guide for NKI (AWS Neuron documentation) · **Authors:** AWS · **Institution:** Amazon Web Services · **Link:** [AWS Neuron documentation](https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/guides/architecture/trainium_inferentia2_arch.html) · **Type:** architecture guide

- Describes the Trainium device: NeuronCore(s) with a Tensor Engine, on-chip SRAM/VMEM buffers, HBM, and a network-on-chip interconnect.
- Execution is organized as independently sequenced *engine streams* (matrix/vector engines) rather than SIMT threads — the architecture that motivated the survey's “thread → engine stream” generalization of happens-before (§6.2).
- Synchronization between engines is compiler/SDK-managed (Neuron SDK, NKI); the kernel-visible contract is the stream semantics, not individual thread interleavings.
- Data movement is explicit and buffer-oriented (DMA between HBM, SRAM, and VMEM), which maps cleanly onto the happens-before events used by the verified GPU kernels.
- In the transfer scorecard, Trainium rates medium-transfer: the concurrency model transfers, but the work shifts to identifying which synchronizations the compiler guarantees.

**Figures of interest:** Four architecture diagrams are embedded below (device block diagram, memory hierarchy, NeuronCore, Tensor Engine):

- The reference summaries map each system to its ISA fragment, concurrency model, and evidence class.- Secondary summaries never substitute for the primary paper or repo.- Access dates are recorded because tool versions move quickly.

<a id="refs"></a>
# References

Primary sources studied (the README’s related-work links), followed by instruction-set
references and supporting academic citations. Bracketed numbers in the text refer to this list.

  - Qiang, W., Yang, G., Rong, Y., & Gu, R. (2026). <b>TensorLean: Formal Verification of Production GPU Kernels.</b> arXiv:2612.05654. [https://arxiv.org/html/2612.05654v1](https://arxiv.org/html/2612.05654v1) · [PDF](https://arxiv.org/pdf/2612.05654)
  - MLC-AI. <b>TxVerify: Formal Verification of Compiled Production GPU Kernels in Lean.</b> [https://github.com/mlc-ai/tx-verify](https://github.com/mlc-ai/tx-verify)
  - Pasham, N. (2026). <b>Provably Safe and Fast GPU Kernels in Rust</b> (cuda-oxide <span class="mono">#[verify]</span> / Lean 4 compile-time proofs). [https://nihalpasham.github.io/posts/provably-safe-gpu-kernels/](https://nihalpasham.github.io/posts/provably-safe-gpu-kernels/)
  - gpu-verifier. <b>SentryWard: Automatic formal verification for warp-specialized GPU kernels.</b> [https://github.com/gpu-verifier/sentryward](https://github.com/gpu-verifier/sentryward)
  - Robertboy18. <b>MojoProof: Machine-checked proofs for compiled Mojo GPU kernels, in Lean.</b> [https://github.com/Robertboy18/MojoProof](https://github.com/Robertboy18/MojoProof)
  - Lu, J., Liu, Z., Wan, Y., Huang, Y., Wang, H., Yang, Z., Tang, J., & Guo, Z. (2024). <b>Process-Driven Autoformalization in Lean 4</b> (FormL4). arXiv:2406.01940. [https://arxiv.org/html/2406.01940v1](https://arxiv.org/html/2406.01940v1) · [PDF](https://arxiv.org/pdf/2406.01940)
  - Yang, B., Yuan, Y., Li, C., Wang, Z., Li, L., Zhang, B., Li, Z., & Wen, Z. (2026). <b>Construction–Verification: A Benchmark for Formalizing Applied Mathematics in Lean 4</b> (AMBER). arXiv:2602.01291. [https://arxiv.org/html/2602.01291v1](https://arxiv.org/html/2602.01291v1) · [PDF](https://arxiv.org/pdf/2602.01291)
  - lean-dojo. <b>Lean4Code: a VSCodium-based Lean-native code editor.</b> [https://github.com/lean-dojo/lean4code](https://github.com/lean-dojo/lean4code)

## Instruction-set references (from the README)

  - AMD. <b>AMD Instinct CDNA5 Instruction Set Architecture.</b> [CDNA 5 ISA (PDF)](https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna5-instruction-set-architecture.pdf)
  - AMD. <b>AMD Instinct MI300 (CDNA3) Instruction Set Architecture.</b> [MI300X / CDNA 3 ISA (PDF)](https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-mi300-cdna3-instruction-set-architecture.pdf)
  - Intel. <b>Intel® Architecture Instruction Set Extensions Programming Reference</b> (AMX; ID 790021). [Intel AMX reference](https://www.intel.com/content/www/us/en/content-details/790021/intel-architecture-instruction-set-extensions-programming-reference.html)
  - Arm. <b>Arm Scalable Matrix Extension (SME) Overview: SME and SME2.</b> [Arm documentation 109246](https://support.arm.com/documentation/109246/0101/SME-Overview/SME-and-SME2)
  - Intel. <b>Intel Graphics Compiler — vISA instruction set.</b> [vISA 6_instructions.md](https://github.com/intel/intel-graphics-compiler/blob/master/documentation/visa/6_instructions.md)
  - AWS. <b>Trainium/Inferentia2 Architecture Guide for NKI.</b> [AWS Neuron documentation](https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/guides/architecture/trainium_inferentia2_arch.html)

## Supporting academic and vendor references

  - Lustig, D., Sahasrabuddhe, S., & Giroux, O. (2019). A Formal Analysis of the NVIDIA PTX Memory Consistency Model. In <i>ASPLOS ’19</i>. Cited in TensorLean as the basis for its PTX weak-memory model.
  - Lamport, L. (1978). Time, clocks, and the ordering of events in a distributed system. <i>Communications of the ACM</i>, 21(7). The happens-before relation underlying the symbolic graphs.
  - Gu, R., et al. (2016). CertiKOS: An Extensible Architecture for Building Certified Concurrent OS Kernels. In <i>OSDI ’16</i>. Source of the push/pull concurrency discipline.
  - Gu, R., et al. (2018). Certified Concurrent Abstraction Layers. In <i>PLDI ’18</i>. Rely–guarantee composition used by TensorLean’s Theorem 4.
  - IEEE (2019). <i>IEEE Standard for Floating-Point Arithmetic</i>, IEEE Std 754-2019. Basis of the round-off/tolerance analysis.
  - de Moura, L., & Ullrich, S. (2021). The Lean 4 Theorem Prover and Programming Language. In <i>CADE 28</i>. The proof assistant underlying all five systems.
  - de Moura, L., & Bjørner, N. (2008). Z3: An Efficient SMT Solver. In <i>TACAS</i>.
  - Barbosa, H., et al. (2022). cvc5: A Versatile and Industrial-Strength SMT Solver. In <i>TACAS</i>.
  - NVIDIA (2026). <i>Parallel Thread Execution ISA, Version 9.5.</i> [PTX ISA](https://docs.nvidia.com/cuda/parallel-thread-execution/)
  - NVIDIA (2026). <i>CUDA Programming Guide.</i> [docs](https://docs.nvidia.com/cuda/cuda-programming-guide/)
  - Dao, T. (2024). FlashAttention-2: Faster Attention with Better Parallelism and Work Partitioning. In <i>ICLR</i>. See also Dao et al., FlashAttention, <i>NeurIPS</i> 2022; and FlashAttention-3/-4.
  - DeepSeek-AI (2025–2026). DeepSeek-V3, DeepSeek-V3.2, and DeepSeek-V4 technical reports ([arXiv:2412.19437](https://arxiv.org/abs/2412.19437) · [PDF](https://arxiv.org/pdf/2412.19437), [arXiv:2512.02556](https://arxiv.org/abs/2512.02556) · [PDF](https://arxiv.org/pdf/2512.02556), [arXiv:2606.19348](https://arxiv.org/abs/2606.19348) · [PDF](https://arxiv.org/pdf/2606.19348)). Source of the DeepGEMM kernels evaluated.
  - Hsu, P.-L., et al. (2025). Liger-Kernel: Efficient Triton Kernels for LLM Training. In <i>ICML 2025 CODEML Workshop</i>.
  - Paszke, A., et al. (2019). PyTorch: An Imperative Style, High-Performance Deep Learning Library. In <i>NeurIPS</i>. Source of the <span class="mono">allclose(rtol,atol)</span> tolerance semantics.
  - Kwon, W., et al. (2023). Efficient Memory Management for Large Language Model Serving with PagedAttention (vLLM). In <i>SOSP ’23</i>.
  - Betts, A., et al. (2012). GPUVerify: a verifier for GPU kernels. In <i>OOPSLA</i>. Baseline in TensorLean’s comparison.
  - Driscoll, B., et al. (2026). Equivalence Checking of ML GPU Kernels (Volta). In <i>OOPSLA</i>.
  - He, M., et al. (2026). M2K: Making the Model-Kernel Interface Explicit for Reliable CUDA Kernel Verification. In <i>SOSP</i>.
  - Liew, D., Cogumbreiro, T., & Lange, J. (2024). Sound and Partially-Complete Static Analysis of Data-Races in GPU Programs (FaialAA). In <i>OOPSLA</i>.
  - Li, G., & Gopalakrishnan, G. (2010). Scalable SMT-based verification of GPU kernel functions (PUG). In <i>FSE</i>.
  - Higham, N. J. (2002). <i>Accuracy and Stability of Numerical Algorithms</i>, 2nd ed. SIAM. Basis of the unit-roundoff bounds.
  - Moore, R. E., Kearfott, R. B., & Cloud, M. J. (2009). <i>Introduction to Interval Analysis</i>. SIAM. Used for real-value range inference.
  - Anthropic (2025). A postmortem of three recent issues. Cited for silent kernel-bug impact on frontier training.
  - OpenAI (2024). Unexpected responses from ChatGPT (status incident). Cited for silent-corruption impact.
  - NVIDIA (2026). Compute Sanitizer documentation. Dynamic baseline in the bug-finding comparison.
  - Martínez, G., et al. (2026). Kuiper: Correct and Efficient GPU Programming with Dependent Types and Separation Logic. In <i>PLDI</i>. Related DSL-by-construction approach.
  - George, R. J., Yang, C., Song, P., Hou, T. Y., & Anandkumar, A. (2026). <b>Formalizing Leray–Hopf Nonuniqueness for the Unforced Navier–Stokes Equations.</b> [arXiv:2612.04720](https://arxiv.org/abs/2612.04720) · [PDF](https://arxiv.org/pdf/2612.04720). LeanPDE project page: [https://leandojo.org/leanpde.html](https://leandojo.org/leanpde.html)
  - Christiansen, D. T. <b>Functional Programming in Lean.</b> Microsoft Corporation (2023, CC BY 4.0); current version © 2023–2025 Lean FRO, LLC. [https://lean-lang.org/functional_programming_in_lean/](https://lean-lang.org/functional_programming_in_lean/)

<a id="isa"></a>
# ISA references

The instruction-set references consulted for Section [2](#s2), reproduced from the project README:

  - <b>CDNA 5</b> — [AMD Instinct CDNA5 Instruction Set Architecture (PDF)](https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna5-instruction-set-architecture.pdf)
  - <b>MI300X (CDNA 3)</b> — [AMD Instinct MI300 (CDNA3) Instruction Set Architecture (PDF)](https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-mi300-cdna3-instruction-set-architecture.pdf)
  - <b>Intel AMX</b> — [Intel® Architecture Instruction Set Extensions Programming Reference](https://www.intel.com/content/www/us/en/content-details/790021/intel-architecture-instruction-set-extensions-programming-reference.html)
  - <b>Arm SME</b> — [Arm SME Overview: SME and SME2](https://support.arm.com/documentation/109246/0101/SME-Overview/SME-and-SME2)
  - <b>Intel vISA</b> — [Intel Graphics Compiler vISA instruction set](https://github.com/intel/intel-graphics-compiler/blob/master/documentation/visa/6_instructions.md)
  - <b>Trainium</b> — [Trainium/Inferentia2 Architecture Guide for NKI](https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/guides/architecture/trainium_inferentia2_arch.html)

- ISA manuals are the contract that verification models must match.- Where manuals are silent (accumulation order, async completion), the gap is recorded as an assumption.- Re-check revisions before reusing any ISA claim in a proof.
