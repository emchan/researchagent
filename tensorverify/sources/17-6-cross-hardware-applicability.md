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

<div class="tablewrap scrollmax freeze-first">
| Target | R1 contract | R2 semantics | R3 concurrency model | R4 tensor spec | R5 numerics | Key obstacle |
|---|---|---|---|---|---|---|
| AMD CDNA 3/5 | ✓ | ✓ | ✓ | ✓ | ● | CDNA3: wave64 + MFMA synchronous semantics simplify the happens-before model; CDNA5: wave32 + WMMA + async vector memory load/store (§10.8, ASYNCcnt) + Tensor DMA (TENSORcnt); FP formats (FP8/FP6/FP4 block scaling on CDNA5) need new round-off rules |
| Intel GPU (vISA) | ✓ | ✓ | ● | ✓ | ● | vISA is a documented virtual ISA (DPAS systolic, LSC/SVM, BARRIER/FENCE family); the vISA→Xe lowering is the un-contracted step, mirroring PTX→SASS |
| AWS Trainium | ● | ● | ✓ | ✓ | ● | Engine-stream concurrency maps cleanly onto happens-before (semaphores are explicit); but the semaphore/completion semantics live in the Neuron compiler, and PSUM accumulation exclusivity is a hardware rule that must be axiomatized |
| Google TPU | ● | ● | ● | ✓ | ● | No thread semantics: XLA owns scheduling; verification attaches to the compiler’s instruction schedule. The tensor-spec layer transfers unchanged; the “kernel” becomes a compiler artifact |
| Xeon AMX / Arm SME | ✓ | ● | ✗ | ✓ | ● | No SIMT races: the concurrency model collapses to the CPU weak memory model (already formalized for Arm/RISC-V); SME’s scalable VL forces parameterized statements; AMX/SME accumulation order is documented, simplifying FP proofs |
| Other systolic arrays | ● | ● | ● | ✓ | ● | Where the mesh dataflow fixes accumulation order, GEMM semantics are easier than PTX; where vendor docs are thin, the interpretive burden (TxVerify-style assumptions) grows |
</div>

<a id="6-1-amd-gpus-mi300x-mi455x"></a>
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

<a id="6-2-tpus-and-trainium-engine-streams-not-threads"></a>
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

<a id="6-3-intel-gpus-xeon-amx-arm-sme"></a>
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

<a id="6-4-focus-areas-across-hardware"></a>
## 6.4 Focus areas across hardware
<div class="tablewrap scrollmax freeze-first">
| Focus area | Hardest targets | What the formal methods contribute | Residual risk after proof |
|---|---|---|---|
| Data movement | CDNA 3 (no TMA), TPU/Trainium (DMA engines, scatter-gather lists) | Layout-aware footprints (SentryWard swizzle-aware overlap), TMA byte-count phase accounting (TensorLean), DMA semaphore models | Microarchitectural timing of DMA completion; compiler-inserted syncs (Trainium/TPU) are trusted |
| Kernel fusion | All: fusion duplicates code across kernels (18 of TensorLean’s 66 bugs were duplicated-code bugs) | Tensor-level specs shared across instances; per-instance layouts as cases; bug-amplification analysis (Types 1–4) | Fused kernels change synchronization structure; each fusion variant re-enters the Uniform/NotLapped conditions |
| GEMM semantics | PTX (order unpinned), CDNA 5 block scaling, FP8/FP6/FP4 everywhere | Real-arithmetic equivalence + inductive round-off bounds; e-graph anti-unification folds unrolled reductions to closed form | Order-dependent drift across architectures; conservative worst-case bounds can fail valid kernels |
| Coherence | PTX weak model; cross-CTA races (DeepGEMM TMA-store bug); multi-GPU (out of scope) | Formalized weak-memory model (TensorLean, extending Lustig et al.); Theorem 2 reduces weak to SC for race-free kernels | Fences/relaxed atomics unmodeled by SentryWard; multi-GPU and NCCL-class kernels unverified everywhere |
| Data exclusivity | Warp specialization producer/consumer buffers; TMEM lifetimes; Trainium PSUM/Port contention | Race-freedom proofs (hb + SMT address disjointness); lifecycle proofs (TMEM/barrier use-after-free); hardware exclusivity rules as axioms (Trainium) | Unordered-cell patterns (same-value stores, commutative atomics) rely on TensorLean’s three-pattern classification; lock-free handshakes out of scope |
| Termination / deadlock | Data-dependent tile schedulers; runtime barrier indices (8 DeepGEMM instances unsupported) | Ranking functions + Fed/NoCycle difference constraints; automatic tile-loop invariants over semirings | Dynamic scheduler invariants need developer assertions; fair-scheduler assumption |
</div>
<div class="infographic">
  <div class="ig-title">Infographic 6.1 — transfer scorecard (click a target)</div>
  <div class="ig-row">
    <button class="ig-node" data-detail="s6amd">AMD MI300X / MI455X<span class="ig-sub">closest port</span></button>
    <button class="ig-node" data-detail="s6syst">TPU &amp; Trainium<span class="ig-sub">engine streams</span></button>
    <button class="ig-node" data-detail="s6intel">Intel vISA / AMX<span class="ig-sub">virtual ISA + tiles</span></button>
    <button class="ig-node" data-detail="s6arm">Arm SME<span class="ig-sub">concurrency collapses</span></button>
    <button class="ig-node" data-detail="s6recipe">The transfer recipe R1–R6<span class="ig-sub">applies to any target</span></button>
  </div>
  <div id="s6amd" class="ig-detail"><b>AMD CDNA.</b> The natural next target: the AMDGPU ISA fragment (MFMA on CDNA3 / WMMA on CDNA5 + LDS + barriers + scoped atomics) maps onto the same happens-before machinery, and CDNA's <em>synchronous</em> MFMA instructions actually make accumulation order <em>easier</em> to model than PTX's async wgmma/tcgen05. TensorLean itself lists AMD extension as future work (§8). AgentKernelArena (AMD) shows the ecosystem direction: HIP-to-HIP and Triton-to-Triton benchmarking on MI300X.</div>
  <div id="s6syst" class="ig-detail"><b>TPU &amp; Trainium.</b> The &ldquo;thread&rdquo; role generalizes to an <em>engine instruction stream</em>: independently sequenced data-path engines with compiler-managed barriers. Happens-before transfers unchanged (it never mentioned threads); the work is in identifying which synchronizations the compiler guarantees versus which the kernel author must provide. On TPU, verification largely shifts up into the compiler (XLA); on Trainium, the NKI layer keeps a kernel-visible contract.</div>
  <div id="s6intel" class="ig-detail"><b>Intel vISA / AMX.</b> vISA is a documented virtual ISA — structurally the closest non-NVIDIA analogue to PTX, so Layer 1 transfers with modest re-instantiation. AMX tile ops are single-threaded per core: the concurrency problem collapses to ordinary thread-level coherence, removing the warp-specialization class of bugs entirely while leaving the numerical (L4) obligations intact.</div>
  <div id="s6arm" class="ig-detail"><b>Arm SME.</b> Same collapse as AMX: streaming-SVE outer products accumulate into ZA under SVCR control, single-threaded per PE. Data exclusivity becomes an SMP coherence question; the tensor-spec layer (L3) and numerical layer (L4) transfer unchanged.</div>
  <div id="s6recipe" class="ig-detail"><b>The six-step transfer recipe (§7.3).</b> R1: identify the target's stable virtual ISA contract. R2: mechanize the used fragment (fail-closed). R3: instantiate the concurrency model (happens-before over threads or engine streams). R4: re-derive the numerical/accumulation semantics for the target's order. R5: state the tensor-level spec layout-agnostically. R6: fix the trust boundary explicitly (model × lowering × silicon). Any target with a documented ISA contract, explicit synchronization, and a defined GEMM order can follow it.</div>
</div>
<div class="takeaways">
  ### Key takeaways — Section 6
  
    - Cross-hardware applicability is real but conditional: the method transfers to any target with a documented ISA contract, explicit synchronization, and a defined GEMM order — and to targets with *no* threads at all (AMX/SME), where the concurrency layer simplifies rather than transfers.
    - The happens-before model is the most portable component: “thread” generalizes to an engine instruction stream (Trainium MME/SGEMM/VME) with no change to the mathematics.
    - AMD CDNA is the closest port (synchronous MFMA/WMMA semantics are *easier* to model than PTX's async tensor ops); TPU shifts verification into the compiler; Intel/Arm CPU matrix extensions collapse the concurrency problem to SMP coherence.
  
</div>
