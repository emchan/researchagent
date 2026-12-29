<a id="s5"></a>
# 5. PTX vs. SASS: is verifying at the PTX layer correct?

The second guiding question asks whether verifying PTX is sound when <span class="mono">ptxas</span> subsequently
converts PTX to SASS, and what is lost if the PTX abstraction is “too high” relative to what SASS (or
other hardware) actually does. The answer has three parts.

<a id="5-1-why-ptx-is-the-right-layer-and-what-it-guarantees"></a>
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

<div class="thm"><span class="label">Verdict on Question 2.</span> Verifying at the PTX layer is <b>correct with
respect to the PTX contract</b>, and that contract is the right abstraction boundary: it is the layer vendors
freeze across generations, the layer the Lean semantics is read from, and the layer that survives architecture
changes within NVIDIA. It is <b>not</b> a proof about silicon: the guarantee composes as
&ldquo;Lean-model correctness &times; ptxas conformance &times; hardware conformance,&rdquo; and only the first factor
is machine-checked.</div>

<a id="5-2-what-is-missing-when-the-abstraction-is-too-high"></a>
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

<a id="5-3-sass-behaves-differently-on-other-kinds-of-hardware"></a>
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

<div class="infographic">
  <div class="ig-title">Infographic 5.1 — the composition chain (click each factor)</div>
  <div class="ig-row">
    <button class="ig-node" data-detail="s5model">① Model<span class="ig-sub">machine-checked</span></button>
    <span class="ig-arrow">×</span>
    <button class="ig-node" data-detail="s5lower">② Lowering<span class="ig-sub">trusted</span></button>
    <span class="ig-arrow">×</span>
    <button class="ig-node" data-detail="s5silicon">③ Silicon<span class="ig-sub">trusted</span></button>
    <span class="ig-arrow">=</span>
    <button class="ig-node" data-detail="s5guarantee">Overall guarantee<span class="ig-sub">only as strong as the weakest factor</span></button>
  </div>
  <div id="s5model" class="ig-detail"><b>① The model — the only machine-checked factor.</b> The PTX weak-memory semantics, the happens-before discipline, and the tensor-level spec are formalized in Lean 4 and proved. Verifying at PTX is correct <em>with respect to the PTX contract</em>: every theorem is a theorem about the model, no more and no less.</div>
  <div id="s5lower" class="ig-detail"><b>② The lowering — trusted, not proved.</b> ptxas (PTX→SASS) and every other backend lowering is an unproved translation. PTX specifies <em>what</em> must hold, not <em>how</em>; a lowering is free to choose any implementation that respects the contract. cuda-oxide names this step explicitly as trusted; Meta's lean_kernel_verify calibrates TMA rules against real Blackwell hardware per ptxas version rather than proving them.</div>
  <div id="s5silicon" class="ig-detail"><b>③ The silicon — trusted.</b> Actual scheduling, cache behavior, tensor-core accumulation order, and reset/power state are properties of physical hardware. No system in this survey proves anything about them; all rely on the vendor contract to carry the guarantee down.</div>
  <div id="s5guarantee" class="ig-detail"><b>The five concrete gaps at the PTX layer (§5.2).</b> (1) Tensor-core accumulation order is underspecified — the hardware may reorder reductions within tolerance semantics. (2) The full weak-memory model is not formalized by all tools (some assume more than PTX promises, or less). (3) Asynchronous-engine completion (TMA, cp.async, commit groups) has completion semantics that are easy to over-trust. (4) Undefined behavior in the PTX contract means &ldquo;anything may happen&rdquo; once crossed. (5) Scheduling assumptions (warp liveness, forward progress) are architectural, not logical. A cross-hardware proof must re-derive each of these for the new contract rather than inherit the PTX answers.</div>
</div>
<div class="takeaways">
  ### Key takeaways — Section 5
  
    - Verifying at PTX is correct *with respect to the PTX contract* and is the right abstraction boundary within NVIDIA — it is stable, documented, and has a formally analyzed memory model.
    - But the guarantee composes as <b>model × lowering × silicon</b>, and only the model is machine-checked; calling a PTX-level proof “a proof about the kernel” silently imports two trusted factors.
    - Five concrete gaps (accumulation order, weak-memory completeness, async-engine completion, UB, scheduling assumptions) mark exactly where a different hardware's contract will diverge — each must be re-derived per target.
</div>
