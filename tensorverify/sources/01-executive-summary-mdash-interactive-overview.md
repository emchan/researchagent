# Executive summary — interactive overview

Click a tab, then click the cards / nodes to reveal detail. Everything below is embedded in this single file — no external assets.

<div class="tabs" role="tablist">
  <button class="tab-btn active" data-panel="#ov-systems">The five systems</button>
  <button class="tab-btn" data-panel="#ov-stack">Abstraction stack</button>
  <button class="tab-btn" data-panel="#ov-questions">Two guiding questions</button>
  <button class="tab-btn" data-panel="#ov-hardware">Hardware transfer</button>
  <button class="tab-btn" data-panel="#ov-lean">Lean in a nutshell</button>
  <button class="tab-btn" data-panel="#ov-isachal">ISA verification challenges</button>
</div>

<div id="ov-systems" class="tab-panel show">
  <div class="ov-grid">
    <div class="ov-card"><span class="ov-tag">arXiv:2612.05654</span><h3>TensorLean</h3>
      PTX-level Lean 4 verification of production kernels. 4 theorems; 2,078 instances over 143 kernels; 1,180 proved; <b>66 unique bugs</b> found.

      [→ Section 4.1 results](#s4)
</div>
    <div class="ov-card"><span class="ov-tag">MLC-AI</span><h3>TxVerify</h3>
      Lean 4 verification of *compiled* production GPU kernels at the PTX level; race-freedom and functional correctness.

      [→ Section 4.2](#s4)
</div>
    <div class="ov-card"><span class="ov-tag">gpu-verifier</span><h3>SentryWard</h3>
      Automatic verification for *warp-specialized* kernels (producer/consumer warps); models barrier and shared-memory hand-off.

      [→ reference entry](#ref-03)
</div>
    <div class="ov-card"><span class="ov-tag">Nihal Pasham</span><h3>cuda-oxide</h3>
      Rust <span class="mono">#[verify]</span> attribute discharges GPU-kernel obligations to Lean 4 at compile time.

      [→ reference entry](#ref-02)
</div>
    <div class="ov-card"><span class="ov-tag">Robertboy18</span><h3>MojoProof</h3>
      Machine-checked proofs for compiled Mojo GPU kernels, expressed in Lean.

      [→ reference entry](#ref-07)
</div>
    <div class="ov-card"><span class="ov-tag">Meta</span><h3>lean_kernel_verify</h3>
      PTX → KIR → Lean pipeline; <span class="mono">native_decide</span>; P0/P1 specs for Triton/TLX and CuTe DSL kernels.

      [→ reference entry](#ref-08)
</div>
  </div>
</div>

<div id="ov-stack" class="tab-panel">
  <div class="infographic">
    <div class="ig-title">Infographic 0.1 — Four abstraction layers (click a layer)</div>
    <div class="ig-row">
      <button class="ig-node" data-detail="ovL1">L1 &middot; ISA fragment semantics<span class="ig-sub">mechanized, stable</span></button>
      <button class="ig-node" data-detail="ovL2">L2 &middot; Concurrency model<span class="ig-sub">happens-before / push-pull</span></button>
      <button class="ig-node" data-detail="ovL3">L3 &middot; Tensor spec<span class="ig-sub">layout-agnostic</span></button>
      <button class="ig-node" data-detail="ovL4">L4 &middot; Numerical semantics<span class="ig-sub">reals &rarr; round-off</span></button>
    </div>
    <div id="ovL1" class="ig-detail"><b>Layer 1 &mdash; mechanized semantics of a stable ISA fragment.</b> A vendor-stable virtual ISA (PTX, or a CDNA/vISA analogue) is given a machine-checked semantics for only the fragment the kernels use. This is the layer that is <em>portable in principle</em>, because the virtual ISA is part of the documented contract.</div>
    <div id="ovL2" class="ig-detail"><b>Layer 2 &mdash; a concurrency model that tames interleavings.</b> Happens-before orders, push/pull discipline, or rely&ndash;guarantee composition reduce the exponential space of thread/engine interleavings to a small set of observable events. This is the most transferable idea across hardware.</div>
    <div id="ovL3" class="ig-detail"><b>Layer 3 &mdash; tensor-level specifications decoupled from layouts.</b> The mathematical GEMM/attention contract is stated independently of memory layout, tiling, and thread mapping, so the same spec can be refined to many backends.</div>
    <div id="ovL4" class="ig-detail"><b>Layer 4 &mdash; numerical semantics: reals first, then bounded round-off.</b> Specifications are proved over the reals, then discharged to floating point with IEEE-754 round-off / tolerance bounds (<span class="mono">allclose(rtol,atol)</span>). This is where hardware accumulation order can diverge.</div>
  </div>
</div>

<div id="ov-questions" class="tab-panel">
  <div class="ov-grid">
    <div class="ov-card"><span class="ov-tag">Guiding question 1</span><h3>Cross-hardware applicability</h3>
      <b>Real but conditional.</b> The method transfers to any target with a documented ISA contract, explicit synchronization, and a defined GEMM order. The tensor-spec layer transfers everywhere; “thread” generalizes to an engine instruction stream.

      [→ Section 6 scorecard](#s6)
</div>
    <div class="ov-card"><span class="ov-tag">Guiding question 2</span><h3>PTX vs. SASS</h3>
      <b>Correct w.r.t. the PTX contract, not a proof about silicon.</b> The guarantee composes as model × lowering × silicon; only the model is machine-checked. Gaps: tensor-core accumulation order, full weak-memory model, async-engine completion, undefined behavior.

      [→ Section 5](#s5)
</div>
    <div class="ov-card"><span class="ov-tag">Composition</span><h3>model × lowering × silicon</h3>
      The overall correctness guarantee is a product of three factors; verifying at PTX pins down only the first. A cross-hardware proof must *re-derive* its assumptions rather than inherit them.

      [→ Section 7 decision rule](#s7)
</div>
  </div>
</div>

<div id="ov-hardware" class="tab-panel">
  <div class="ov-grid">
    <div class="ov-card"><h3>NVIDIA PTX / SASS</h3><p class="ov-lbl">reference case</p>
<div class="meter"><span style="width:100%"></span></div>Virtual ISA + weak memory model; the baseline every other target is compared against.
</div>
    <div class="ov-card"><h3>AMD CDNA 3 / 5</h3><p class="ov-lbl">closest port</p>
<div class="meter"><span style="width:88%"></span></div>Buffer ops + <span class="mono">s_barrier</span> workgroup barriers + scoped atomics map cleanly onto happens-before; MI300X/MI455X.
</div>
    <div class="ov-card"><h3>Intel vISA / AMX</h3><p class="ov-lbl">high transfer</p>
<div class="meter"><span style="width:80%"></span></div>vISA is a documented virtual ISA; AMX collapses concurrency to single-threaded tile semantics.
</div>
    <div class="ov-card"><h3>AWS Trainium</h3><p class="ov-lbl">medium</p>
<div class="meter"><span style="width:62%"></span></div>Engine streams (MME/SGEMM/VME) map onto happens-before; synchronization is compiler-managed.
</div>
    <div class="ov-card"><h3>Google TPU</h3><p class="ov-lbl">medium</p>
<div class="meter"><span style="width:55%"></span></div>Verification shifts to the compiler (XLA); the systolic array itself is largely opaque at kernel level.
</div>
    <div class="ov-card"><h3>Arm SME</h3><p class="ov-lbl">simplifying</p>
<div class="meter"><span style="width:70%"></span></div>Streaming SVE mode + outer-matrix instructions; single-threaded tile semantics remove most races.
</div>
  </div>
</div>
<div id="ov-lean" class="tab-panel">
  <div class="infographic">
    <div class="ig-title">Infographic 0.2 — Lean in a nutshell — six ideas from the official &ldquo;Getting to Know Lean&rdquo; summary (click a node)</div>
    <div class="ig-row">
      <button class="ig-node" data-detail="leanEval">Evaluating expressions<span class="ig-sub">computation = evaluation</span></button>
      <button class="ig-node" data-detail="leanFun">Functions<span class="ig-sub">first-class, curried</span></button>
      <button class="ig-node" data-detail="leanTypes">Types<span class="ig-sub">specifications &amp; mathematics</span></button>
      <button class="ig-node" data-detail="leanData">Structures &amp; inductives<span class="ig-sub">product vs. sum types</span></button>
      <button class="ig-node" data-detail="leanStr">Strings &amp; slices<span class="ig-sub">UTF-8 + cached count</span></button>
      <button class="ig-node" data-detail="leanRec">Recursion<span class="ig-sub">termination is provable</span></button>
    </div>
    <div id="leanEval" class="ig-detail"><b>Evaluating expressions.</b> In Lean, computation occurs when expressions are evaluated: sub-expressions are replaced by their values following the usual order of operations. <span class="mono">if</span>/<span class="mono">match</span> branches are not evaluated until the condition or match subject is known. Variables are immutable placeholders for values — like mathematics, not addresses — whose values come from global <span class="mono">def</span>s, local <span class="mono">let</span>s, named arguments, or pattern matching.</div>
    <div id="leanFun" class="ig-detail"><b>Functions.</b> Functions are first-class values: passed as arguments, saved in variables, used like any other value. Every Lean function takes exactly one argument; multi-argument functions use <em>currying</em> (providing the first argument returns a function expecting the rest); zero-argument functions use the <span class="mono">Unit</span> type. Three ways to write them: anonymous <span class="mono">fun</span>, centered-dot shorthand (<span class="mono">(· - 1)</span>), and <span class="mono">def</span>/<span class="mono">let</span> with an argument list or pattern-matching notation.</div>
    <div id="leanTypes" class="ig-detail"><b>Types.</b> Lean checks that every expression has a type. Types express lightweight specifications checked by the compiler — obviating certain unit tests — and, unlike most languages, can express <em>arbitrary mathematics</em>, unifying programming and theorem proving. <span class="mono">3</span> can be an <span class="mono">Int</span> or a <span class="mono">Nat</span>: two separate expressions that happen to be written the same way. Types are first-class, so polymorphism needs no special syntax; writing types explicitly improves error messages and clarifies intent.</div>
    <div id="leanData" class="ig-detail"><b>Structures and inductive types.</b> <span class="mono">structure</span> introduces a product type (one constructor, any number of arguments; an accessor function per field); <span class="mono">inductive</span> introduces a sum type (many distinct constructors). Constructors are inert holders of data — not active object-oriented initializers. Both are consumed by pattern matching: knowing how to create a value implies knowing how to consume it. New datatypes are never equivalent to existing ones, even with identical definitions.</div>
    <div id="leanStr" class="ig-detail"><b>Strings and slices.</b> Strings are sequences of characters (Unicode code points); at run time a String is a UTF-8 byte array plus a cached character count. Because Lean is pure and functional, operations like trimming would normally copy; instead many string functions return <em>string slices</em> — a reference plus starting and ending positions — which are updated in place, avoiding copying.</div>
    <div id="leanRec" class="ig-detail"><b>Recursion.</b> Recursive definitions are restricted: on the logical side, circular definitions could lead to inconsistency, so Lean must be able to prove every recursive function terminates — typically by structural descent (each recursive call on a structurally-smaller input) or other termination evidence. Likewise, recursive inductive types may not have a constructor taking a function <em>from</em> the type, since that would encode non-terminating functions.</div>
    Source: [Functional Programming in Lean, §1.9 “Summary”](https://lean-lang.org/functional_programming_in_lean/Getting-to-Know-Lean/Summary/) (lean-lang.org) · source code: [github.com/leanprover/fp-lean](https://github.com/leanprover/fp-lean). Summarized faithfully; see [notes/lean-lang-fpi.html](notes/lean-lang-fpi.html) and Functional Programming in Lean (official Lean 4 book).

  </div>
</div>
<div id="ov-isachal" class="tab-panel">
  <div class="ov-grid">
    <div class="ov-card"><h3>Arm SME</h3><p class="ov-lbl">verification difficulty 2/5 — easiest tier</p>
<div class="meter"><span style="width:40%;background:#1a7f37"></span></div>Single-threaded per PE: the warp-race bug class does not exist. Challenges: streaming-mode transitions (SMSTART/SMSTOP, SVCR), ZA accumulator semantics, SVE scalability.
</div>
    <div class="ov-card"><h3>Intel Xeon AMX</h3><p class="ov-lbl">verification difficulty 2/5 — easiest tier</p>
<div class="meter"><span style="width:40%;background:#1a7f37"></span></div>Concurrency collapses to ordinary SMP coherence. Challenges: tile coherence with ordinary memory, tile configuration state, accumulation order in TMUL.
</div>
    <div class="ov-card"><h3>AMD CDNA 3 / 5</h3><p class="ov-lbl">verification difficulty 3/5</p>
<div class="meter"><span style="width:60%;background:var(--partial)"></span></div>CDNA3: synchronous MFMA; CDNA5: synchronous WMMA (<span class="mono">V_WMMA_*</span>) — both with documented shapes, *easier* to model than PTX's async tensor ops. Challenges: no formally analyzed weak-memory model; s_barrier + scoped atomics; CDNA5 block-scaled FP4/6/8.
</div>
    <div class="ov-card"><h3>Intel vISA</h3><p class="ov-lbl">verification difficulty 3/5</p>
<div class="meter"><span style="width:60%;background:var(--partial)"></span></div>Documented virtual ISA with PTX-like structure — the same Layer-1 mechanization applies. Challenges: graphics-oriented classes (send/compute messages, barriers); per-generation lowering is trusted; thin formal tooling.
</div>
    <div class="ov-card"><h3>NVIDIA PTX (→ SASS)</h3><p class="ov-lbl">verification difficulty 4/5</p>
<div class="meter"><span style="width:80%;background:var(--no)"></span></div>Richest hazard surface: weak memory with scoped ops; underspecified tensor-core accumulation order; async-engine completion; UB corners; undocumented SASS lowering. Best-documented contract and most mature tooling.
</div>
    <div class="ov-card"><h3>AWS Trainium</h3><p class="ov-lbl">verification difficulty 4/5</p>
<div class="meter"><span style="width:80%;background:var(--no)"></span></div>Kernel-visible contract is engine-stream semantics, not threads; synchronization is compiler/SDK-managed, so the verifier must identify guaranteed vs. author-provided orderings; opaque NoC.
</div>
    <div class="ov-card"><h3>Google TPU</h3><p class="ov-lbl">verification difficulty 5/5 — hardest</p>
<div class="meter"><span style="width:100%;background:var(--no)"></span></div>Opaque at kernel level: systolic-array dataflow and synchronization live in the compiler (XLA); no kernel-visible memory model. Verification must move up the stack.
</div>
    <div class="ov-card"><h3>Other systolic arrays</h3><p class="ov-lbl">verification difficulty 4–5/5</p>
<div class="meter"><span style="width:90%;background:var(--no)"></span></div>Vendor-specific interconnects and dataflow schedules; typically opaque; no public weak-memory model. Apply the §7.3 decision rule.
</div>
  </div>
  Full table with challenges and mitigations: [Table 7.1 (§7.4)](#s7chal). Difficulty is an assessment made for this survey (1 = easiest, 5 = hardest).

</div>
<div class="takeaways"><strong>Takeaways — Executive summary</strong>- The 2026 tool wave (TensorLean, TxVerify, SentryWard, cuda-oxide, MojoProof) shares one architecture: stable virtual ISA, mechanized fragment semantics, concurrency model, tensor-level spec.- Verified-at-PTX is portable in principle; end-to-end silicon assurance is not claimed by any tool surveyed.- Read the scorecards with their caveats: proof strength depends on semantics fidelity.</div>
<div class="takeaways"><strong>Takeaways — Summary</strong>- The transferable core is the tensor-spec layer plus an explicit concurrency model.- What does not transfer automatically: lowering fidelity and silicon behavior.- Use the per-ISA challenge table to scope any new verification effort.</div>
