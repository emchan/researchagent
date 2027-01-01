<a id="s3"></a>
# 3. Approaches used to abstract the hardware capabilities

All five surveyed systems separate the same four concerns. Reading them side by side yields a reusable recipe for
abstraction; the differences are where each system draws its trust boundary.

<a id="3-1-layer-1-a-mechanized-semantics-of-a-stable-isa-fragment"></a>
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

<a id="3-2-layer-2-a-concurrency-model-that-tames-interleavings"></a>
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

<a id="3-3-layer-3-tensor-level-specifications-decoupled-from-layouts"></a>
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

<a id="3-4-layer-4-numerical-semantics-reals-first-then-bounded-round-off"></a>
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

<a id="3-5-trust-boundaries-compared"></a>
## 3.5 Trust boundaries compared
<div class="tablewrap scrollmax freeze-first">
| System | Subject of proof | Proved properties | Trusted (unmachine-checked) |
|---|---|---|---|
| TensorLean | Compiled PTX (Ampere/Hopper/Blackwell), symbolic shapes & launches | Data-race freedom; termination; functional correctness over ℝ; FP tolerance within ε; memory safety (writes-in-outputs, outputs-covered, reads-from-inputs) | PTX ISA manual reading; ptxas lowering; GPU hardware; approximate-instruction axioms; host code satisfying requires; developer assertions (each assertion is itself proved, so false ones fail) |
| TxVerify | Compiled PTX, sm_100a; core+assumption split | safe (no UB/races), progress, termination, result-over-reals; theorem statements audited for axiom use | Core manual readings; per-kernel assumptions (e.g., TcLdDataflow: treating tcgen05.ld reads as complete without tcgen05.wait::ld — TensorLean shows this assumption is unsound for FA-4) |
| SentryWard | Compiled PTX, Blackwell; fixed launch config | Well-synchronization (incl. deadlock-freedom), race freedom with swizzle-aware footprints, TMEM/barrier lifetimes, equivalence to a PyTorch reference over reals | Its reading of the PTX documentation; fences and full memory model unmodeled; data-dependent control limited; atomics only under an off-by-default assumption |
| cuda-oxide | post-mem2reg MIR of Rust kernels | Memory/barrier safety: bounds, races, disjoint writes, uniform barriers, TMEM lifecycle (0 sorryAx); checks erased for speed (2.118 PFLOP/s on B200) | Rust→MIR lowering; MIR→Lean transcription; MIR→PTX lowering (LLVM, ptxas); host launch checks; CUDA runtime |
| MojoProof | LLVM IR emitted by mojo build | Schedule independence (confluence), sound symbolic checker, elementwise/matmul kernel theorems, layout laws, FP error bounds for reductions/normalizations | IR semantics; LLVM optimizer; NVPTX backend; ptxas; driver; hardware (its T2–T7 chain) |
</div>

<div class="note"><b>Observation.</b> No surveyed tool machine-checks the <em>lowering</em> from the stable ISA to
native code, or the native code&rsquo;s execution on silicon. Every system therefore proves a theorem of the form
&ldquo;if the compiler and hardware honor the documented ISA contract, then the kernel is correct.&rdquo; This is
the same posture as verifying an OS against an ISA reference manual, and it is the correct posture &mdash; but it
is why the PTX-vs-SASS question (Section&nbsp;<a href="#s5">5</a>) matters: the contract, not the silicon, is the
proof&rsquo;s boundary.</div>

<div class="infographic">
  <div class="ig-title">Infographic 3.1 — the four abstraction layers (click a layer)</div>
  <div class="ig-row">
    <button class="ig-node" data-detail="s3L1">L1 · ISA fragment semantics<span class="ig-sub">mechanized, stable</span></button>
    <button class="ig-node" data-detail="s3L2">L2 · Concurrency model<span class="ig-sub">the transferable core</span></button>
    <button class="ig-node" data-detail="s3L3">L3 · Tensor spec<span class="ig-sub">layout-agnostic</span></button>
    <button class="ig-node" data-detail="s3L4">L4 · Numerical semantics<span class="ig-sub">where hardware diverges</span></button>
    <button class="ig-node" data-detail="s3tb">Trust boundaries<span class="ig-sub">what remains unproved</span></button>
  </div>
  <div id="s3L1" class="ig-detail"><b>Layer 1.</b> A vendor-stable virtual ISA (PTX, or a CDNA/vISA analogue) receives a machine-checked semantics for only the fragment the kernels use. Fail-closed scope: instructions outside the fragment are rejected, not assumed. This layer is portable in principle because the virtual ISA is part of the documented contract.</div>
  <div id="s3L2" class="ig-detail"><b>Layer 2.</b> Happens-before orders, push/pull discipline (CertiKOS), or rely&ndash;guarantee composition reduce the exponential space of thread/engine interleavings to a small set of observable events. This is the single most transferable idea in the survey: it generalizes from SIMT threads to engine streams (Trainium) and to warp-specialized producer/consumer pipelines (SentryWard) unchanged.</div>
  <div id="s3L3" class="ig-detail"><b>Layer 3.</b> The mathematical GEMM/attention contract (C = A·B + C, softmax(QKᵀ)V) is stated independently of memory layout, tiling, and thread mapping, so one spec refines to many backends. This layer transfers to <em>every</em> target, including ones with no threads at all.</div>
  <div id="s3L4" class="ig-detail"><b>Layer 4.</b> Specifications are proved over the reals, then discharged to floating point with IEEE-754 round-off bounds and tolerance semantics (<span class="mono">allclose(rtol, atol)</span>). This is the layer where hardware accumulation order can diverge — see the worked examples in <a href="#s3math">§3.6 below</a>.</div>
  <div id="s3tb" class="ig-detail"><b>Trust boundaries (Table 3.1).</b> Every system proves something <em>about a model</em>: the fidelity of the mechanized semantics, the correctness of the ISA→native lowering, and the correctness of the silicon remain trusted assumptions. The systems differ only in which of the three they surface explicitly (cuda-oxide names the PTX→SASS step as trusted; TensorLean's PTX weak-memory model is itself formally analyzed).</div>
</div>
<a id="s3math"></a>
## 3.6 Worked mathematical examples (interactive)
The mathematics below is the actual machinery used by the surveyed systems, shown in full. Click each topic to expand the worked example.

<div class="infographic">
  <div class="ig-title">Infographic 3.2 — five pieces of the verification mathematics (click to expand)</div>
  <div class="ig-row">
    <button class="ig-node" data-detail="mhb">Happens-before<span class="ig-sub">Lamport ordering</span></button>
    <button class="ig-node" data-detail="mwm">Weak-memory axioms<span class="ig-sub">PTX scoped ops</span></button>
    <button class="ig-node" data-detail="mgemm">GEMM accumulation<span class="ig-sub">non-associativity</span></button>
    <button class="ig-node" data-detail="mround">Round-off bounds<span class="ig-sub">γ<sub>n</sub> analysis</span></button>
    <button class="ig-node" data-detail="mterm">Termination variants<span class="ig-sub">ranking functions</span></button>
  </div>
  <div id="mhb" class="ig-detail">
    <b>Happens-before (Lamport, 1978).</b> For events <em>a</em>, <em>b</em> in an execution, <em>a</em> →<sub>hb</sub> <em>b</em> iff (i) both are in the same thread and <em>a</em> precedes <em>b</em> in program order; or (ii) <em>a</em> is a write to <em>x</em> and <em>b</em> a read of <em>x</em> by another thread, and <em>a</em> synchronizes-with <em>b</em> (release/acquire pairing); or (iii) by transitivity. <b>Axioms used:</b> irreflexivity (no event happens-before itself — violated executions are deadlocks/causal loops) and transitivity. <b>Worked example (message passing):</b>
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
<a id="s3code"></a>
## 3.7 Representative code samples
<p>Code samples from the surveyed systems are collected here (real code, each block labeled with its source; anything illustrative is marked as such).

<div id="codesamples-slot"><div class="cs-scope">
<style>
.cs-scope{max-width:none;margin:0;padding:0;font-size:inherit}
.cs-scope{font-family:Georgia,"Times New Roman",serif;max-width:1000px;margin:36px auto;padding:0 22px;line-height:1.6;color:var(--ink);background:var(--surface)}
.cs-scope h1{color:var(--accent);font-size:26px}
.cs-scope h2{color:var(--accent2);font-size:19px;border-bottom:1px solid var(--line-soft);padding-bottom:4px;margin-top:34px}
.cs-scope h3{font-size:15.5px;color:var(--ink);margin:18px 0 4px}
.cs-scope .warn{background:var(--warnbg);border:1px solid var(--warnline);padding:8px 12px;font-size:13px}
.cs-scope .src{font-size:12.5px;color:var(--muted);margin:2px 0 6px}
.cs-scope pre{background:var(--code);color:var(--codeink);padding:12px 14px;overflow-x:auto;border-radius:6px;font-size:13px;line-height:1.5}
.cs-scope code{font-family:Consolas,Menlo,monospace}
.cs-scope table{border-collapse:collapse;width:100%;margin:12px 0}
.cs-scope th,
.cs-scope td{border:1px solid var(--line-soft);padding:6px 9px;font-size:13.5px;text-align:left;vertical-align:top}
.cs-scope th{background:var(--accent);color:#fff}
.cs-scope .back{font-size:13px;margin-top:30px}
</style>
<div class="takeaways"><strong>Takeaways — 3. Approaches used to abstract</strong>- Abstraction techniques decouple the mathematical contract from layout, tiling, and thread mapping.- Happens-before, push/pull, and rely-guarantee models tame interleavings differently; choose per target.- Real-valued specs plus bounded round-off handling is where floating-point divergence enters.</div>
