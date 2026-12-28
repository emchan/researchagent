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

<div class="infographic">
  <div class="ig-title">Infographic 8.1 — the answers in three nodes</div>
  <div class="ig-row">
    <button class="ig-node" data-detail="s8q">The state of the art<span class="ig-sub">which layer, which contract?</span></button>
    <button class="ig-node" data-detail="s8a1">Answer 1: cross-hardware<span class="ig-sub">real but conditional</span></button>
    <button class="ig-node" data-detail="s8a2">Answer 2: PTX vs. SASS<span class="ig-sub">correct, not complete</span></button>
  </div>
  <div id="s8q" class="ig-detail"><b>The state of the art in 2026.</b> The question is no longer &ldquo;can we verify a GPU kernel?&rdquo; but &ldquo;at which layer, and against which contract?&rdquo; TensorLean, TxVerify, SentryWard, cuda-oxide, and MojoProof collectively demonstrate that production tensor kernels — FlashAttention-2/-3/-4, DeepGEMM, Liger — can be proved race-free, terminating, and functionally correct within floating-point tolerance, and that doing so finds real bugs testing misses.</div>
  <div id="s8a1" class="ig-detail"><b>Cross-hardware applicability: real but conditional.</b> The methodology transfers to any target with a documented ISA contract, explicit synchronization, and a defined GEMM order; the tensor-spec layer transfers everywhere; the concurrency model transfers to SIMT and engine-stream targets alike, with the &ldquo;thread&rdquo; role generalized to an engine instruction stream.</div>
  <div id="s8a2" class="ig-detail"><b>PTX vs. SASS: correct with respect to the PTX contract, not a proof about silicon.</b> The guarantee composes as model × lowering × silicon, and only the model is machine-checked. The concrete gaps — underspecified tensor-core accumulation order, the unmodeled full weak-memory model, asynchronous-engine completion, undefined behavior — are exactly the places where a different hardware's contract will differ, and where a cross-hardware proof must re-derive its assumptions rather than inherit them.</div>
</div>
<div class="takeaways">
  ### Key takeaways — Section 8
  
    - Formal verification of production tensor kernels is now practical at scale, with proof-to-code ratios of 0.1:1–0.5:1 and a real bug-finding record (66 unique bugs from TensorLean alone).
    - Cross-hardware applicability is real but conditional on three contract properties: documented ISA, explicit synchronization, defined GEMM order.
    - The PTX-layer proof is correct with respect to the PTX contract but is not a proof about silicon; the guarantee is model × lowering × silicon, and a cross-hardware proof must re-derive its assumptions rather than inherit them.
  
</div>
