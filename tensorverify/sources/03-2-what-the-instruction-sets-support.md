<a id="s2"></a>
# 2. What the instruction sets support

The seven hardware families in scope differ along five axes that matter for verification:
<b>data movement</b> (how tiles reach the compute arrays), <b>execution model</b> (SIMT threads vs. independent
engine streams vs. a single CPU thread), <b>synchronization</b> (barriers, semaphores, none),
<b>GEMM semantics</b> (explicit accumulation into named registers/memory vs. implicit systolic accumulation),
and <b>coherence / exclusivity</b> (who may observe or mutate a cell while another accesses it).
Table 2.1 summarizes; the subsections detail each family.

<div class="tablewrap scrollmax freeze-first">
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
</div>

<a id="2-1-nvidia-ptx-the-reference-case"></a>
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

<a id="2-2-amd-cdna-mi300x-and-mi455x"></a>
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

<a id="2-3-tpu-trainium-and-other-systolic-arrays"></a>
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

<a id="2-4-intel-gpus-visa-xeon-amx-and-arm-sme"></a>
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

<div class="infographic">
  <div class="ig-title">Infographic 2.1 — instruction families at a glance (click a family)</div>
  <div class="ig-row">
    <button class="ig-node" data-detail="s2nv">NVIDIA PTX / SASS<span class="ig-sub">reference case</span></button>
    <button class="ig-node" data-detail="s2amd">AMD CDNA 3 / 5<span class="ig-sub">MI300X · MI455X</span></button>
    <button class="ig-node" data-detail="s2syst">TPU · Trainium<span class="ig-sub">engine streams</span></button>
    <button class="ig-node" data-detail="s2intel">Intel vISA · AMX<span class="ig-sub">virtual ISA + tiles</span></button>
    <button class="ig-node" data-detail="s2arm">Arm SME<span class="ig-sub">streaming SVE</span></button>
  </div>
  <div id="s2nv" class="ig-detail"><b>NVIDIA PTX.</b> A stable <em>virtual</em> ISA with a documented weak-memory model (scoped operations, .relaxed/.acquire/.release/.sc semantics, fence.sc). Tensor-core ops (wgmma, tcgen05.mma, TMEM) are asynchronous and completion-tracked through commit groups — the source of the accumulation-order gap analyzed in <a href="#s5">Section 5</a>. SASS is undocumented per-architecture; PTX→SASS lowering is a trusted, unproved step.</div>
  <div id="s2amd" class="ig-detail"><b>AMD CDNA.</b> CDNA&nbsp;3 (MI300X): wavefronts of 64, LDS as shared memory, V_MFMA matrix-FMA with explicit documented shapes accumulating into AGPRs. Unlike PTX's async wgmma/tcgen05, MFMA instructions are <em>synchronous vector instructions</em> — their semantics (including accumulation order within one instruction) are part of the documented ISA, making them easier to model. CDNA&nbsp;5 (MI455X) replaces MFMA with the WMMA family (<span class="mono">V_WMMA_*</span>, wave32-only) and adds block-scaled FP8/BF8, FP6/BF6, FP4 formats + Asynchronous Memory Load/Store paths.</div>
  <div id="s2syst" class="ig-detail"><b>TPU &amp; Trainium.</b> Systolic arrays replace the thread model with <em>engine streams</em>: independently sequenced data-path engines (e.g., Trainium's matrix/vector engines) coordinated by compiler-managed barriers and a network-on-chip. Verification shifts toward the compiler (XLA for TPU; NKI/Mojo-frontends for Trainium); the array itself is largely opaque at kernel level, so happens-before generalizes &ldquo;thread&rdquo; → &ldquo;engine stream&rdquo; rather than disappearing.</div>
  <div id="s2intel" class="ig-detail"><b>Intel vISA &amp; AMX.</b> vISA is Intel's documented <em>virtual</em> ISA for graphics hardware (instruction classes documented in the intel-graphics-compiler repo) — structurally the closest analogue to PTX among non-NVIDIA targets. Xeon AMX adds tile registers (TM0–TM7) with tile configuration, zeroing, load/store, and tile matrix-multiply-accumulate instructions (BF16 and INT8 datapaths); because AMX tile ops are single-threaded per core, the concurrency problem collapses to ordinary thread-level coherence.</div>
  <div id="s2arm" class="ig-detail"><b>Arm SME.</b> Streaming SVE mode: the ZA outer storage holds the matrix accumulator while SVCR controls streaming mode; outer-product instructions accumulate into ZA. Like AMX, SME's matrix extension is single-threaded per PE, so data exclusivity and coherence reduce to standard SMP concerns rather than warp-specialized races.</div>
</div>
<div class="takeaways">
  ### Key takeaways — Section 2
  
    - PTX is the only target here with a *formally analyzed* weak-memory model (Lustig et al., ASPLOS ’19) — that is what makes it the reference case for the whole survey.
    - Instruction categories (data movement, compute, synchronization, exclusivity) are present in every family, but their *contract quality* varies: documented shapes (CDNA MFMA) are easier to model than asynchronous commit-group-tracked tensor ops (PTX wgmma/tcgen05).
    - The README's required ISA comparison is [Table 2.1](#s2) above; the transfer consequences are scored per target in [Table 6.1](#s6).
  
</div>
