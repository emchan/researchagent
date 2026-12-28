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

<div class="infographic">
  <div class="ig-title">Infographic 1.1 — the study in one picture (click a node)</div>
  <div class="ig-row">
    <button class="ig-node" data-detail="s1q1">Q1 · Cross-hardware<span class="ig-sub">do the methods transfer?</span></button>
    <button class="ig-node" data-detail="s1q2">Q2 · PTX vs. SASS<span class="ig-sub">is the abstraction too high?</span></button>
    <button class="ig-node" data-detail="s1sys">Five systems, one architecture<span class="ig-sub">TensorLean · TxVerify · SentryWard · cuda-oxide · MojoProof</span></button>
    <button class="ig-node" data-detail="s1scope">Scope<span class="ig-sub">7+ targets · 50 references</span></button>
  </div>
  <div id="s1q1" class="ig-detail"><b>Guiding question 1 — cross-hardware applicability.</b> Can the formal methods be applied to other hardware that mimics the same instruction set? Answer developed in <a href="#s6">Section 6</a>: yes, but conditionally — the method transfers to any target with a documented ISA contract, explicit synchronization, and a defined GEMM order.</div>
  <div id="s1q2" class="ig-detail"><b>Guiding question 2 — PTX vs. SASS.</b> How correct is it to verify at the PTX layer when PTX is lowered to SASS? Answer developed in <a href="#s5">Section 5</a>: correct <em>with respect to the PTX contract</em>, and the right boundary within NVIDIA — but the overall guarantee composes as model × lowering × silicon, and only the model is machine-checked.</div>
  <div id="s1sys" class="ig-detail"><b>The 2026 wave converges on a common architecture.</b> TensorLean, TxVerify, SentryWard, cuda-oxide, and MojoProof all pair a vendor-stable virtual ISA with a mechanized semantics, a concurrency model (happens-before / push-pull / rely&ndash;guarantee), and a tensor-level specification layer. The differences are in <em>where</em> each draws its trust boundary, not in the overall shape.</div>
  <div id="s1scope" class="ig-detail"><b>Scope of this survey.</b> Target hardware: NVIDIA PTX/SASS, AMD CDNA&nbsp;3/5 (MI300X, MI455X), Google TPU, AWS Trainium, Intel GPU (vISA), Intel Xeon AMX, Arm SME, and general systolic arrays. Focus areas: data movement, kernel fusion, GEMM semantics, coherence, data exclusivity, termination. 50 related-work references are summarized in <a href="#s9">Section 9</a>.</div>
</div>
<div class="takeaways">
  ### Key takeaways — Section 1
  
    - The question has moved from “can we verify a GPU kernel?” to “*at which layer, and against which contract?*” — every system in this survey answers that question differently.
    - The five 2026 systems converge on one architecture (stable virtual ISA + mechanized semantics + concurrency model + tensor-level spec); they differ mainly in where they place the trust boundary.
    - The overall correctness guarantee composes as <b>model × lowering × silicon</b>; formal verification pins down only the first factor, which is why the two guiding questions matter.
  
</div>
