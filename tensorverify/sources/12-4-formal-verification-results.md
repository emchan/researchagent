<a id="s4"></a>
# 4. Formal verification results

<a id="4-1-tensorlean-production-scale"></a>
## 4.1 TensorLean: production scale
TensorLean reports the largest evaluation to date: <b>2,078 kernel instances</b> covering all <b>143 kernels</b>
(80.8K source lines) of FlashAttention-2/-3/-4, DeepSeek DeepGEMM, and LinkedIn Liger Kernel, deployed in PyTorch,
vLLM, SGLang, DeepSeek-V3.2/V4 across Ampere, Hopper, and Blackwell. Results:

  - <b>2,068 (99.5%) instances supported</b>; <b>1,180 proved correct</b> end-to-end (race freedom, termination,
  functional correctness, FP tolerance) in a median of 40 seconds and at most 78 minutes per instance.
  - <b>66 unique, previously unknown bugs</b> uncovered across 888 of the remaining instances, in all three
  libraries: incorrect algorithms, numerical bugs, uninitialized memory, memory-access errors, data races,
  non-termination, and undefined behavior. 57 of 66 directly corrupt outputs or crash in real execution; the
  remaining 9 are latent races/deadlocks/UB not triggered under current <span class="mono">ptxas</span> or hardware
  scheduling. All 66 were reported upstream; several correspond to filed issues (e.g., FlashAttention #3014 KV-cache
  corruption, #3261 unawaited <span class="mono">tcgen05.ld</span>).
  - <b>Bug amplification structure:</b> 30 of 66 bugs live in shared library code or duplicated inlined code and
  therefore corrupt multiple kernels/instances (one DeepGEMM 2D-TMA-store race affects every masked-grouped
  instance with unaligned M; upstream tests missed it because they only test M=4096, a multiple of 128).
  - <b>Comparison:</b> on a 91-bug suite from 16 libraries, TensorLean detects <b>89/91</b> with zero misses and
  zero timeouts, while every baseline (SentryWard, Volta, FaialAA, GPUVerify, CUDA Sanitizer, cuFuzz, M2K) detects
  at most 17 by default and at most 52 even when hand-fed bug-triggering shapes.
  - <b>Effort:</b> one-time soundness proofs of 30.8K lines (Lean); per-library manual effort 1.5K–5.3K
  lines for 3.7K–43.8K lines of kernel source (0.1:1–0.5:1 proof-to-code ratio); functional correctness
  and FP tolerance dominate runtime (>70%), while race freedom and termination reduce to integer-index SMT queries.

The four mechanized theorems are the load-bearing results: <span class="thm"><span class="label">Theorem 1
(Happens-Before Graph Soundness)</span> — under conditions (1)–(7), every execution respects the static
graph.</span> <span class="thm"><span class="label">Theorem 2 (Weak-Memory Reduction)</span> — a race-free
kernel with sound, acyclic happens-before has, for every weak-memory execution, an SC execution reaching the same
final memory.</span> <span class="thm"><span class="label">Theorem 3 (Termination)</span> — Fed + NoCycle +
loop ranking functions imply every fair execution terminates.</span> <span class="thm"><span class="label">Theorem 4
(Composition)</span> — local group satisfaction plus interface compatibility compose to whole-kernel
correctness.</span>

<a id="4-2-txverify-sentryward-cuda-oxide-mojoproof"></a>
## 4.2 TxVerify, SentryWard, cuda-oxide, MojoProof

  - <b>TxVerify</b> proves four properties (safe / progress / terminates / result-over-reals) for 13 kernels on
  <span class="mono">sm_100a</span>, from 9-instruction vector-add up to a 9,206-instruction tml-fa4 forward and
  4,897-instruction FlashAttention-4 forward, with per-kernel assumption lists (3–11 each) and an axiom audit
  of every theorem statement. TensorLean’s evaluation shows TxVerify’s per-kernel assumptions can be
  *unsound* (its <span class="mono">tcgen05.ld</span> assumption proves FA-4’s forward kernel
  race-free while TensorLean detects the unawaited-load races), illustrating the risk of assumption-based trust.
  - <b>SentryWard</b> proves well-synchronization, race freedom (swizzle-aware footprints, SMT-decided symbolic
  overlap), TMEM/barrier lifetimes, and PyTorch-reference equivalence over reals for Blackwell PTX; it has found
  real synchronization bugs in popular libraries (signal-before-write-complete; buffer reused while tensor core
  reads) and can prove synchronization operations *redundant* when the kernel still verifies without them.
  - <b>cuda-oxide</b> demonstrates that compile-time Lean verification need not cost throughput: a verified
  2-CTA persistent BF16 GEMM on B200 runs at 2.118 PFLOP/s, within 0.01–0.15% of the unchecked build,
  with 27 proven checks erased and zero spills.
  - <b>MojoProof</b> proves schedule independence (confluence) for every program, kernel theorems for vector
  add/mul/sub and Modular’s naive matmul at every stride, layout algebra laws, and FP error bounds for sums,
  butterflies, Welford statistics, softmax, layer norm, and RMS norm; it has filed 37 issues against Mojo/MAX.

<a id="4-3-what-the-results-establish"></a>
## 4.3 What the results establish
Three conclusions follow from the aggregate results. <b>First</b>, formal verification of production kernels is now
empirically viable: the bottleneck is specification effort (dominated by memory layouts), not proof search.
<b>Second</b>, the bugs found are exactly the classes testing cannot reach: shape-dependent corruption (D=80 vs.
kHeadDim=96), latent races masked by <span class="mono">ptxas</span> reconvergence, NaN propagation through masked
softmaxes, and cross-CTA races on unaligned tile stores. <b>Third</b>, the tools disagree about <em>what counts as
proved</em> when an ISA is vague (TensorLean’s Theorem 2 vs. TxVerify’s assumptions vs.
SentryWard’s unmodeled fences) — a preview of the cross-hardware problem, where the “vague”
regions are larger.

<div class="infographic">
  <div class="ig-title">Infographic 4.1 — what each system establishes (click a system)</div>
  <div class="ig-row">
    <button class="ig-node" data-detail="s4tl">TensorLean<span class="ig-sub">2,078 instances · 143 kernels</span></button>
    <button class="ig-node" data-detail="s4tv">TxVerify<span class="ig-sub">compiled production kernels</span></button>
    <button class="ig-node" data-detail="s4sw">SentryWard<span class="ig-sub">warp-specialized</span></button>
    <button class="ig-node" data-detail="s4ox">cuda-oxide<span class="ig-sub">compile-time Rust proofs</span></button>
    <button class="ig-node" data-detail="s4mp">MojoProof / LKV<span class="ig-sub">Mojo · Meta</span></button>
  </div>
  <div id="s4tl" class="ig-detail"><b>TensorLean.</b> 4 theorems (data-race freedom, termination, structural correctness, functional correctness within tolerance); 2,078 verification instances across 143 production kernels; 1,180 proved; <b>66 unique bugs</b> found, all reported upstream; proof-to-code ratio 0.1:1–0.5:1; fail-closed over a ~160-instruction PTX 9.5 fragment. The bug ledger is tabulated in <a href="#s4bugs">§4.4 below</a>.</div>
  <div id="s4tv" class="ig-detail"><b>TxVerify.</b> Verifies <em>compiled</em> production GPU kernels at the PTX level (sm_100a; kernels from 9 to 9,206 PTX instructions); core/assumption split makes the trust model explicit; four properties per kernel (safety, progress, termination, result over the reals). Establishes that verification of real compiler output — not hand-written toy kernels — is practical.</div>
  <div id="s4sw" class="ig-detail"><b>SentryWard.</b> Targets warp-specialized kernels (producer/consumer warp pipelines) that general-purpose SIMT verifiers mishandle; checks well-synchronization, race freedom via SMT over symbolic addresses, resource lifetimes, and optional equivalence against a PyTorch reference. Has found real synchronization bugs upstream.</div>
  <div id="s4ox" class="ig-detail"><b>cuda-oxide (Nihal Pasham).</b> Rust <span class="mono">#[verify]</span> discharges GPU-kernel proof obligations to Lean 4 at compile time; proven bounds checks are erased before PTX generation, so verification need not cost performance — a 2.118 PFLOP/s verified BF16 GEMM on B200 within 0.01% of the unsafe kernel. The PTX→SASS lowering is explicitly named as trusted (unproved).</div>
  <div id="s4mp" class="ig-detail"><b>MojoProof &amp; lean_kernel_verify.</b> MojoProof machine-checks properties of compiled Mojo kernels read from <span class="mono">mojo build</span> LLVM IR (schedule independence, matmul error bounds, layout laws) and has filed 37 issues on Mojo/MAX. Meta's lean_kernel_verify runs a PTX→KIR→Lean pipeline with <span class="mono">native_decide</span> and a P0/P1 spec suite (hangs, out-of-bounds, output coverage, mbarrier protocol, TMEM reuse), CPU-only and fail-closed.</div>
</div>
<a id="s4bugs"></a>
## 4.4 Bug & issue ledger
Every bug and potential issue reported as found *by* formal verification in the surveyed work, with where it was found and assessed severity/likelihood. Rows marked (assessed) are severity/likelihood judgements made for this survey, not figures reported by the original sources.

<div id="bugtable-slot"><div class="bt-scope">
<style>
.bt-scope{max-width:none;margin:0;padding:0;font-size:inherit}
.bt-scope{font-family:Georgia,"Times New Roman",Times,serif;font-size:14px;color:var(--bt-ink);background:var(--surface);margin:0;padding:24px 16px}
.bt-scope .wrap{max-width:1100px;margin:0 auto}
.bt-scope h1{font-size:24px;margin:0 0 4px}
.bt-scope h2{font-size:19px;margin:28px 0 8px}
.bt-scope .banner{background:var(--bt-banner-bg);border:1px solid var(--bt-banner-line);color:var(--bt-banner-ink);padding:10px 14px;margin:14px 0 18px;border-radius:4px}
.bt-scope .meta{color:var(--muted);margin:0 0 14px}
.bt-scope table{border-collapse:collapse;width:100%;margin:8px 0 4px}
.bt-scope th{background:var(--accent);color:var(--th-ink);border:1px solid var(--line-soft);padding:5px 7px;text-align:left;font-size:13px;vertical-align:bottom}
.bt-scope td{border:1px solid var(--line-soft);padding:4px 7px;vertical-align:top}
.bt-scope tr:nth-child(even) td{background:var(--bt-zebra)}
.bt-scope code{font-family:"DejaVu Sans Mono",Consolas,monospace;font-size:12.5px;background:var(--bt-code-bg);padding:0 3px;border-radius:2px}
.bt-scope a{color:var(--accent)}
.bt-scope .note{background:var(--bt-note-bg);border-left:4px solid var(--accent);padding:8px 12px;margin:10px 0 20px;font-size:13px}
.bt-scope .small{font-size:12.5px;color:var(--bt-small)}
</style>
<div class="wrap">
<div class="takeaways"><strong>Takeaways — 4. Formal verification results</strong>- Results are ledgered as found bugs, potential issues, and abstraction-inherent risks separately.- Counts depend on kernel corpus and spec strength; compare like with like.- The ledger distinguishes tool-found defects from risks the PTX abstraction itself creates.</div>
