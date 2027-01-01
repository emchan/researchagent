# Open questions [#](#open-questions)

- **FA4 CuTe-DSL body** (`flash_attn/cute/flash_fwd_sm100.py` etc.): recorded as inventory only; the tcgen05/TMA instruction sequence in the DSL is `not-checked`. Would change the attention-family completeness assessment if excerpted.
- **sycl-tla Xe epilogue visitor body** (FUSE-6): findings.md #6 documents register spills; the visitor body itself is `not-checked`. Excerpting it would ground the "fusion hurts occupancy" claim in code rather than findings alone.
- **DeepGEMM mainloop** (GEMM-1): the config block is excerpted; the TMA-load + MMA-issue mainloop (file L231+) is `not-checked`.
- **vLLM MLA device kernel** (MLA-1): host launcher excerpted; the CUTLASS MLA collective in `cutlass_sm100_mla/` is `not-checked`.
- **`hisparse`**: literal name not found; if it is an upstream-only or renamed kernel, locating it would close the long-tail gap.
- **Cross-backend numeric equivalence:** RoPE/softmax/attention online-softmax semantics are claimed equivalent across backends by structure, but no measured numeric-tolerance comparison is presented (would require running the kernels; out of scope for a source atlas).
- **Fusion correctness-vs-unfused:** `not-checked` for all vendor/compiler/graph fusion (emitted kernels not in source); source fusion (FUSE-1..5,8,9) has source-visible bodies but no test/benchmark was run here.
- **Performance:** no speedup, occupancy, or bandwidth claim is made anywhere; all such claims would require measured evidence (none presented).
<div class="takeaways"><strong>Takeaways — Snippets</strong>
- Snippets are abridged evidence, not drop-in code; provenance is recorded per snippet.
- PTX and inline-asm examples need the surrounding memory-model context to be safe.
- Prefer the cited source trees for anything load-bearing.</div>
