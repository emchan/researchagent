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

</div>

<div class="takeaways"><strong>Takeaways — Abstract</strong>- This survey maps how formal verification of tensor kernels works at the PTX layer and where it transfers to other hardware.- The guarantee composes as model x lowering x silicon; only the model is machine-checked.- Three gaps recur: tensor-core accumulation order, the weak-memory model, and async-engine completion.</div>
