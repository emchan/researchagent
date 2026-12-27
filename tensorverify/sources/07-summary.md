<div class="tablewrap scrollmax freeze-first">
| # | Source | Language | What it shows |
|---|---|---|---|
| 1 | TensorLean paper, Listing (arXiv:2612.05654v1) | Lean 4 | TensorLean kernel specification (operator library import + spec) |
| 2 | TensorLean paper | Lean 4 | Happens-before relation (inductive definition) |
| 3 | TensorLean paper | Lean 4 | Data-race predicate |
| 4 | TensorLean paper | Lean 4 | Correctness_PTX: the top-level kernel correctness predicate |
| 5 | TensorLean paper | Lean 4 | mbarrier synchronization predicates (arrive/TMA/wgmma) |
| 6 | TensorLean paper | Lean 4 | mbar_full_sync / mbar_empty_sync / bar_AppendKV_sync / append_kv_correct |
| 7 | TensorLean paper | Lean 4 | writes_in_outputs lemma |
| 8 | TensorLean paper | Lean 4 | ex2_approx axiom (floating-point approximation) |
| 9 | TensorLean paper | PTX | PTX snippet (mul.f32 etc.) |
| 10 | TensorLean paper | CUDA/C++ | CUDA append_kv kernel (half-precision KV cache append) |
| 11 | TensorLean paper | CUDA/C++ | Producer/consumer warp pipeline (CUDA) |
| 12 | TensorLean paper | Triton/Python-ish | Triton-style tiled loop |
| 13 | TensorLean paper | Triton/Python-ish | FlashAttention forward kernel skeleton (sm_90) |</div>
<a id="1-tensorlean-kernel-specification-operator-library-import-spec"></a>
## 1. TensorLean kernel specification (operator library import + spec)
Source: TensorLean paper, Listing (arXiv:2612.05654v1) — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This is the TensorLean kernel specification header: it imports the Tensor.* operator library and states the kernel's mathematical contract (head count, rotary dimensions, cache layout) as Lean propositions before any PTX is examined. Its purpose is to fix the specification layer (L3) so the compiled kernel can be checked against it.

Code: This is the TensorLean kernel specification header: it imports the Tensor.* operator libra

<code>import TensorLean    -- the Tensor.* operator library
-- H: the number of heads, head < H     (Figure , line )
-- D, r: the head and rotary dimensions (Figure , line )
abbrev Key    := Tensor ℝ [1, H, D]
abbrev KCache := Tensor ℝ [..., H, D]

spec append_kv (H D r:ℕ) (input: ... × Key × ...)
               (state: KCache) where
  requires : Prop :=  -- ensured by host-side function
    r ≤ D ∧ r % 16 = 0
  spec_math ... := ...
  spec_mut (input,state): KCache := -- apply_K_contiguous (Fig. )
    let k_new  := Tensor.rotary(input.k, ...)
    let state' := Tensor.cat(state, k_new)
    state'
  spec_layout : List Entry :=
    [{ source := k_cache             -- source variable k_cache
       tensor := state[..., head, d] -- bound logical tensor
       layout := ... + head * D + d }, ...]
  spec_tol : List Entry :=           -- FA-3 official configuration
    [{ tensor := state'[...]
       ε      := allclose(rtol=1e-3, atol=1e-3)}, ...]</code></pre>
<a id="2-happens-before-relation-inductive-definition"></a>
## 2. Happens-before relation (inductive definition)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This defines the happens-before relation as an inductive predicate with three constructors — program order (po), synchronization (sync), and transitivity (trans) — giving the verifier a minimal, machine-checkable causality relation instead of enumerating thread interleavings.

Code: This defines the happens-before relation as an inductive predicate with three constructors

<code>inductive hb : Node → Node → Prop
  | po    {src dst : Node} : po src dst → hb src dst
  | sync  {src dst : Node} : hb_sync src dst → hb src dst
  | trans {src mid dst : Node} :
      hb src mid → hb mid dst → hb src dst</code></pre>
<a id="3-data-race-predicate"></a>
## 3. Data-race predicate
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This is the data-race predicate: two distinct nodes race when at least one writes, they address the same location, and neither happens-before the other (in either direction, with the fence condition). Proving its negation for every pair is what “race-free” means here.

Code: This is the data-race predicate: two distinct nodes race when at least one writes, they ad

<code>def race (node₁ node₂ : Node) : Prop := node₁ ≠ node₂ ∧
  (node₁.write ∨ node₂.write) ∧ node₁.addr = node₂.addr ∧
  ¬ (hb node₁ node₂ ∧ hb_fence node₁ node₂) ∧
  ¬ (hb node₂ node₁ ∧ hb_fence node₂ node₁)</code></pre>
<a id="4-correctness-ptx-the-top-level-kernel-correctness-predicate"></a>
## 4. Correctness_PTX: the top-level kernel correctness predicate
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This is the top-level kernel correctness predicate: for every input and state, the kernel's output must match the mathematical specification and the mutated memory state must match the specification, under the requires-precondition. It composes the safety, progress, and functional-correctness obligations into one statement the prover discharges per kernel.

Code: This is the top-level kernel correctness predicate: for every input and state, the kernel'

<code>def Correctness_PTX (kernel : PTX) : Prop :=
  ∀ (input : In) (state : State),
  let output := spec_math(input, state)
  let state' := spec_mut(input, state)
  { requires(input, state) ∧
    (∀ i, mem[spec_layout(input)(i)] = input[i]) ∧
    (∀ i, mem[spec_layout(state)(i)] = state[i]) }
  kernel
  { (∀ i, mem'[spec_layout(output)(i)]  output[i]) ∧
    (∀ i, mem'[spec_layout(state)(i)]  state'[i]) ∧
    (∀ addr ∉ spec_layout(output) ∪ spec_layout(state),
       mem'[addr] = mem[addr]) }</code></pre>
<a id="5-mbarrier-synchronization-predicates-arrive-tma-wgmma"></a>
## 5. mbarrier synchronization predicates (arrive/TMA/wgmma)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This family of propositions states the mbarrier synchronization obligations (arrive, full/empty, wgmma) as universally quantified Lean propositions over barrier, node, and group variables — the machine-checked form of the producer/consumer handshake that warp-specialized kernels must satisfy.

Code: This family of propositions states the mbarrier synchronization obligations (arrive, full/

<code>def mbar_arrive_sync : Prop := ∀ (b : Barrier) (e w : Node),
  e.op = .arrive b ∧ w.op = .wait b ∧
  occ_arrive b e = occ_wait b w → hb_sync e w</code></pre>
<a id="6-mbar-full-sync-mbar-empty-sync-bar-appendkv-sync-append-kv-correct"></a>
## 6. mbar_full_sync / mbar_empty_sync / bar_AppendKV_sync / append_kv_correct
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

These mbarrier synchronization predicates (full/empty/bar-AppendKV) capture when a barrier phase is considered satisfied, tying the hardware mbarrier protocol to the happens-before order so that race-freedom follows from the protocol rather than from testing.

Code: These mbarrier synchronization predicates (full/empty/bar-AppendKV) capture when a barrier

<code>def mbar_full_sync : Prop :=                      -- 
 ∀ (cta : dim3) (tid np nc : ℕ), 128 ≤ tid ∧ np < N ∧ nc < N ∧
 np%2 = nc%2 ∧ np/2 = nc/2 →
 hb_sync (mbar_full[np%2]. @ ⟨cta,0,[np]⟩)
         (mbar_full[nc%2].wait @ ⟨cta,tid,[nc]⟩) ∧
 hb_sync (TMA_LOAD @ ⟨cta,0,[np]⟩)
         (mbar_full[nc%2].wait @ ⟨cta,tid,[nc]⟩)</code></pre>
<a id="7-writes-in-outputs-lemma"></a>
## 7. writes_in_outputs lemma
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This lemma states that every write performed by the kernel lands in the declared output buffers — the “writes-in-outputs” property that rules out out-of-bounds or unintended memory corruption at the specification level.

Code: This lemma states that every write performed by the kernel lands in the declared output bu

<code>lemma writes_in_outputs : Prop :=
  ∀ (w : Write) (θ : Instance), w.guard θ →
    ∃ (T : Tensor) (i : Index), T ∈ outputs ∧
      i ∈ T.shape ∧ spec_layout T i = w.addr θ
lemma outputs_covered : Prop :=
  ∀ (T : Tensor) (i : Index), T ∈ outputs ∧
    i ∈ T.shape → ∃ (w : Write) (θ : Instance),
      w.guard θ ∧ spec_layout T i = w.addr θ
lemma reads_from_inputs : Prop :=
  ∀ (x : Read) (θ : Instance), x.guard θ →
    ∃ (T : Tensor) (i : Index), T ∈ inputs ∧
      i ∈ T.shape ∧ spec_layout T i = x.addr θ</code></pre>
<a id="8-ex2-approx-axiom-floating-point-approximation"></a>
## 8. ex2_approx axiom (floating-point approximation)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This axiom states the floating-point approximation guarantee for the hardware ex2 (base-2 exponential) instruction used by the softmax/attention kernels: the computed value is within a bounded number of ulps of the exact value. It is the bridge between the real-valued specification and the bounded-round-off layer (L4).

Code: This axiom states the floating-point approximation guarantee for the hardware ex2 (base-2

<code>axiom ex2_approx (x : FP32) :
  let expected := FP32.round(2^x)
  let approx := ex2.approx.ftz.f32(x)
  |approx - expected| ≤ 2 * FP32.ulp(expected)</code></pre>
<a id="9-ptx-snippet-mul-f32-etc"></a>
## 9. PTX snippet (mul.f32 etc.)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This is a raw PTX snippet from the paper (a rotary-embedding kernel body): it loads the left/right K halves and the cos/sin tables and multiplies them. It illustrates the PTX layer the verifier targets — registers, scoped loads, and arithmetic — before any SASS exists.

Code: This is a raw PTX snippet from the paper (a rotary-embedding kernel body): it loads the le

<code> %x, %rK_left, %cos;
 %y, %rK_right, %sin;
 %z, %x, %y;
 %out, %z;</code></pre>
<a id="10-cuda-append-kv-kernel-half-precision-kv-cache-append"></a>
## 10. CUDA append_kv kernel (half-precision KV cache append)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This CUDA append_kv kernel appends a new key/value to a paged KV cache in half precision, using the FastDivmod trick to avoid a division per page lookup. It is the production kernel whose correctness (append_kv_correct) the paper proves at the PTX level.

Code: This CUDA append_kv kernel appends a new key/value to a paged KV cache in half precision,

<code>void append_kv(half *k, half *k_cache, ...) {
  __shared__ half k_smem[2][kBlockN][kHeadDim];
  __shared__ mbarrier mbar_full[2], mbar_empty[2];
  if (threadIdx.x == 0) {                   // producer
    for (np = 0; np = 128) {           // consumers
    for (nc = 0; nc < N; ++nc) {
      mbar_full[nc%2].wait((nc/2)%2);
      // calling Figure 1's buggy apply_K_contiguous
      apply_K_contiguous(k_smem[nc%2], k_cache, ...);
      mbar_empty[nc%2].arrive();
    }
    bar_AppendKV.arrive();
}}</code></pre>
<a id="11-producer-consumer-warp-pipeline-cuda"></a>
## 11. Producer/consumer warp pipeline (CUDA)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This producer/consumer warp-pipeline skeleton shows the mbarrier wait/arrive pattern between producer and consumer warps: the producer fills a tile and signals; the consumer waits on the parity bit and drains it. It is the structure SentryWard's well-synchronization check targets.

Code: This producer/consumer warp-pipeline skeleton shows the mbarrier wait/arrive pattern betwe

<code>// producer

for (int ptile = blockIdx.x;
     ptile < total_blocks;) {
  
  ...  // load Q, K, V
  int next = atomicAdd(
    tile_count_semaphore, 1)
    + gridDim.x;
  
  bar_empty.sync();
  *tile_count_smem = next;
  bar_full.arrive();
  
  ptile = next; }</code></pre>
<a id="12-triton-style-tiled-loop"></a>
## 12. Triton-style tiled loop
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

This Triton-style tiled loop performs a row-wise reduction (softmax numerator/denominator) over blocks of size B, rescaling the running maximum and sum as new blocks arrive — the online-softmax pattern that avoids a second pass over the row.

Code: This Triton-style tiled loop performs a row-wise reduction (softmax numerator/denominator)

<code>for (start = 0; start < n; start += ) {
  x = X[row, start : start+B];
  ; }</code></pre>
<a id="13-flashattention-forward-kernel-skeleton-sm-90"></a>
## 13. FlashAttention forward kernel skeleton (sm_90)
<p class="src">Source: TensorLean paper — [arXiv:2612.05654v1](https://arxiv.org/html/2612.05654v1) (annotation macros stripped)

T<div class="takeaways">**Takeaways — TxVerify**- TxVerify verifies compiled production kernels at the PTX level.- Race-freedom and functional correctness are stated against the same spec layer as other tools.- README samples are starting points; claims need the paper's evaluation context.</div>
his is the FlashAttention forward-kernel skeleton for sm_90 (Hopper): shared-memory tiling, the online softmax state (running max m and sum d), and the rescaling step when a new block raises the maximum. It is the kernel class whose synchronization the paper's mbarrier propositions govern.

Code: void FlashAttnFwdSm90(...) {

```
void FlashAttnFwdSm90(...) {
  __shared__ mbarrier bar_V, bar_O; // init: phase = 0
  if (tid = 128) {          // consumers
    for (int w = 0; w  1
}}}
```
