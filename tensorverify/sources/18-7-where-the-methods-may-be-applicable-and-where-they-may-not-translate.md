<a id="s7"></a>
# 7. Where the methods may be applicable, and where they may not translate

<a id="7-1-what-transfers-cleanly"></a>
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

<a id="7-2-where-the-methods-do-not-translate-as-is"></a>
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

<a id="7-3-a-decision-rule-for-a-new-hardware-target"></a>
## 7.3 A decision rule for a new hardware target
Combining Table 6.1 and the focus-area analysis yields a practical rule. A target is a <b>good</b> fit for the
existing methods when it exposes (i) a documented, versioned ISA contract, (ii) explicit synchronization
objects (barriers/semaphores/atomics), and (iii) a documented GEMM accumulation order. AMD CDNA and Intel
vISA satisfy all three and are the natural next ports. Trainium satisfies (ii)–(iii) but its semaphore/completion
semantics are compiler-internal, so R3 is favorable while R1/R5 require new axioms. TPU satisfies none of the three
at the kernel level and should instead be approached by verifying the compiler’s schedule against the
tensor-level specification. AMX/SME eliminate the concurrency problem and are the easiest numerical-semantics targets,
provided statements are parameterized over SME’s scalable VL.

<a id="s7chal"></a>
## 7.4 Challenges of formally verifying each ISA, ranked by difficulty
The ranking below is an assessment made for this survey (1 = easiest to verify formally, 5 = hardest). It reflects the size of the semantic contract a verifier must capture, not the availability of tooling alone — note how the two rankings diverge for NVIDIA PTX, which has the largest hazard surface but the most mature tooling.

<div class="tablewrap scrollmax freeze-first">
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
</div>
Ranking rationale: ranks 1–2 are targets where the hardware *removes* the concurrency problem (single-threaded matrix extensions); rank 3 targets have synchronous, documented matrix semantics but no formal memory model; ranks 4–5 are targets whose contract is large, partially underspecified, or compiler-mediated. The assessed difficulty is a survey judgement, not a figure reported by any of the surveyed systems.

<div class="infographic">
  <div class="ig-title">Infographic 7.1 — what translates, what does not (click a side)</div>
  <div class="ig-row">
    <button class="ig-node" data-detail="s7yes">✓ Transfers cleanly<span class="ig-sub">L3 spec · L2 model · methodology</span></button>
    <button class="ig-node" data-detail="s7no">✗ Does not translate as-is<span class="ig-sub">PTX-specific assumptions</span></button>
    <button class="ig-node" data-detail="s7rule">Decision rule<span class="ig-sub">for a new hardware target</span></button>
  </div>
  <div id="s7yes" class="ig-detail"><b>Transfers cleanly.</b> (1) The tensor-level specification layer (L3) — mathematical contracts are hardware-agnostic by construction. (2) The happens-before concurrency discipline (L2) — it generalizes to engine streams and warp-specialized pipelines unchanged. (3) The fail-closed methodology — reject what the contract does not document, rather than assuming. (4) The proof-engineering practice (Lean 4, SMT over the reals, exported proof artifacts) is portable tooling.</div>
  <div id="s7no" class="ig-detail"><b>Does not translate as-is.</b> (1) PTX memory-model specifics — scoped-op pairing and fence semantics are NVIDIA's contract; another ISA's weak-memory model must be mechanized from its own documentation (e.g., AMD's scoped atomics, Arm's memory model). (2) Tensor-core accumulation-order assumptions — each backend chooses its own reduction order. (3) Scheduling/liveness assumptions (warp scheduling, forward-progress guarantees) are architectural. (4) Undefined-behavior corners: what PTX leaves open, another ISA may define (or vice versa).</div>
  <div id="s7rule" class="ig-detail"><b>The decision rule (§7.3).</b> For a new target, ask in order: (1) Is there a stable, documented virtual ISA? → mechanize its used fragment, fail-closed. (2) Is synchronization explicit in the contract? → instantiate happens-before over threads or engine streams. (3) Is the GEMM accumulation order defined or bounded? → state L4 obligations accordingly. (4) Where is the trust boundary? → write it down as model × lowering × silicon. If the answer to (1) is no (opaque silicon), verification must move up to the compiler or the programming-model layer — which is exactly what happens on TPU.</div>
</div>
<div class="takeaways">
  ### Key takeaways — Section 7
  
    - What transfers: the layout-agnostic tensor spec, the happens-before discipline, the fail-closed methodology, and the Lean 4 proof engineering practice.
    - What does not: PTX-specific memory-model pairings, accumulation-order assumptions, scheduling/liveness assumptions, and undefined-behavior corners — each must be re-derived from the new contract.
    - The decision rule for a new target is a four-question audit (documented ISA? explicit sync? defined GEMM order? stated trust boundary?); if the first answer is no, verification moves up to the compiler layer.
  
</div>
