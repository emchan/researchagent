# Table 4.2. Potential issues inherent to the PTX-layer abstraction

<div class="tablewrap scrollmax freeze-first">
| Issue | Why it matters | Severity (assessed) | Likelihood (assessed) | Mitigation |
|---|---|---|---|---|
| Tensor-core accumulation order underspecified | FP addition is non-associative; tensor-core MMA accumulation order depends on hardware and warp scheduling. Tools that treat FP as exact reals (TxVerify, SentryWard equivalence) cannot capture order-dependent round-off, and tolerance-based checks (allclose) can hide it. | High | Medium | TensorLean’s inductive round-off bound inference (§4.4) extends real-valued proofs to floating-point PTX; MojoProof models floats bit-for-bit; specify explicit tolerance contracts. |
| Full weak-memory model unmodeled by some tools | SentryWard: "Fences and the full PTX memory model are not modeled. The hardware model follows our reading of the PTX documentation, which does not specify every detail." TxVerify leaves relaxed lock-free reasoning out of scope. Weak hardware ordering can admit outcomes the model never considers (or assume more than the ISA guarantees). | High | Medium | TensorLean formalizes PTX semantics and proves happens-before soundness + weak-memory reduction (Thm 2) in Lean 4; conservative core readings with disclosed interpretations (TxVerify); race witnesses for failed checks (SentryWard). |
| Asynchronous-engine completion (TMA / cp.async / commit groups) | TMA loads complete on mbarriers, cp.async needs fence.proxy.async, tcgen05.ld/st need wait::ld/st, and tcgen05.cp needs a commit; missing waits produce latent races masked by current ptxas/hardware scheduling (e.g. TL-005, TL-008, TL-009, DG #528, TileLang st.bulk misses). | High | Medium | Model async engines as separate threads in the happens-before graph (TensorLean); LKV P1-1/P1-2 specs over tcgen05 and bulk async completion; SentryWard well-synchronization incl. TMA byte counts. |
| Undefined behavior | The PTX ISA leaves behavior undefined for constructs like mbarrier_init from every lane, integer division by zero, and signed overflow; UB can compile to anything, and some UB bugs are latent because ptxas/hardware scheduling currently masks them (paper: 9 of 66 bugs latent). | High | Medium | Treat PTX-ISA UB as verification failures (TensorLean category 7; LKV undefined_behavior verdicts); avoid relying on masking behavior; re-verify after toolchain changes. |
| Scheduling / liveness assumptions | Tools assume CTA-uniform guards and loop bounds (TensorLean’s "Uniform": 10 DeepGEMM instances unsupported due to dynamic mbarriers / atomic ticket queues), fixed problem sizes and launches (SentryWard), and case-file inputs only (LKV); guarantees are conditional on these assumptions and on warp-ahead readings for arrive-based protocols. | Medium | High | Disclose per-kernel assumptions (TxVerify Assumptions.lean + reading_uses.py); verify every compiled PTX instance; cross-check with dynamic testing (NaN-fill, unaligned shapes, all autotune configs per LKV taxonomy §5). |
</div>
<div class="note">Table 3.1 rows are AI assessments synthesized from the fetched sources (SentryWard README limitations, TxVerify README scope, TensorLean paper §§4.1, 4.4, 6.1, 8); they are not a published taxonomy by any single author.</div>

Generated 2026-12-06 by an AI subagent for the tensorverify survey. Row counts: Table 4.1 = 114 rows (72 TensorLean + 37 MojoProof + 5 aggregate); Table 4.2 = 5 rows.

</div>
</div></div>
<div class="takeaways">
  ### Key takeaways — Section 4
  
    - Production-scale verification is real in 2026: 2,078 instances over 143 kernels with proof-to-code ratios of 0.1:1–0.5:1 — verification is no longer a research toy.
    - Verification finds bugs that testing misses: 66 unique bugs from TensorLean alone, all reported upstream; SentryWard and MojoProof have likewise filed real defects (37 on Mojo/MAX).
    - What is established is always relative to a contract: race-freedom, termination, and functional correctness *within floating-point tolerance* — and each system trusts a different part of the model × lowering × silicon chain.
  
</div>
