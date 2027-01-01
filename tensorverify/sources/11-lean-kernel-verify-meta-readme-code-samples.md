# lean_kernel_verify (Meta) — README code samples

Source: [https://github.com/facebookresearch/lean_kernel_verify](https://github.com/facebookresearch/lean_kernel_verify) README (fetched 2026-12-06)

<a id="code"></a>
### Code
```
This lean_kernel_verify (Meta) example shows the input layout — kernel sources plus a case file on a public host — that the PTX→KIR→Lean pipeline consumes to produce its P0/P1 evidence.

<code>kernel sources + case file (public host entry point, config, small concrete inputs)
  |  host adapter (frontend/ttgir/: TLX/Triton, frontend/cute/: CuTe DSL): the real
  |  host code and compiler on a CPU, device queries patched, launches recorded
  v
the PTX of every compiled kernel + every launch (grid, block, cluster, parameters,
decoded TMA descriptors)
  |  frontend/ptx/: one PTX op table and program slicing for every kernel language; an
  |  instruction it has no row for, or cannot translate exactly, stops the variant
  v
KIR (JSON): roles, structured control flow, exact-width integer expressions, events
  |  frontend/kir.py checks the contract; frontend/emit_lean.py writes Lean
  v
lean/KV: every role of every CTA evaluated per input into event traces, then per spec
  |  the theorem KV.Holds .&lt;spec&gt; kernel input or its negation
  v
report.md / report.json: a verdict per (variant, input, spec), findings at source file:line</code></pre>
```
### Shell
```
<p class="code-expl" data-expl="1">These are the lean_kernel_verify setup commands: clone the repository and run the verification suite, illustrating how Meta's pipeline is invoked from source.

<code>git clone [https://github.com/facebookresearch/lean_kernel_verify](https://github.com/facebookresearch/lean_kernel_verify)
cd lean_kernel_verify
export LEAN_TOOLCHAIN_DIR=/path/to/lean-4.34.0-linux   # or Lean 4.34.0's lean on PATH

python3 -I scripts/lkv.py check tests/lean/pipeline_ok.kir.json \
  tests/lean/floor_tile_tail.kir.json --out /tmp/lkv_check</code></pre>
```
### Code
```
<p class="code-expl" data-expl="1">This is a lean_kernel_verify run log: the pipeline reports 0 failures and 0 errors across its evidence classes, the output format users see when a kernel passes the P0/P1 checks.

<code>[lkv] lean 1/2 pipeline_ok: 0 FAIL, 0 ERROR, 0 UNDECIDED, 15 notes (0.4 s)
[lkv] lean 2/2 floor_tile_tail: 2 FAIL, 0 ERROR, 0 UNDECIDED, 0 notes (0.5 s)
...
[lkv] result: FAIL (exit status 1); FAIL: 2 certain violation(s) (P0-3: 2)</code></pre>
```
### Shell
```
<p class="code-expl" data-expl="1">This runs the full Lean test suite for the verification harness, the regression entry point for the project's proofs.

<code>tests/lean/run_all.sh                    # Lean layer: verdicts, counterexamples and notes of every KIR fixture
python3 -I tests/ptx/test_translate.py   # PTX translator, pure Python (also the other tests/ptx/test_*.py but test_gpu_*)
python3 -I tests/e2e/test_e2e.py Unit    # lkv.py's reading of Lean's output, its report and command line</code></pre>
```
### Code
```
<p class="code-expl" data-expl="1">This shows the agent-skill packaging (SKILL.md) that wraps the same verification workflow for AI coding agents, illustrating how the harness is exposed to automated tooling.

<code>SKILL.md       the same workflow as an Agent Skill, for coding agents
frontend/      Layer 1: ptx/ (the PTX translator, one for every kernel language),
               ttgir/ (TLX/Triton) and cute/ (CuTe DSL): the host adapters and their KIR
               assembly, with the legacy IR translators; kir.py (the KIR contract),
               emit_lean.py (KIR to Lean)
lean/KV/       Layer 2: the KIR AST, the evaluator and the specs (Spec/)
scripts/       lkv.py (run, check, export) and the Lean build and check scripts
references/    the documentation below
tests/         lean/ (Lean layer), ptx/ (PTX translator), ttgir/ and cute/ (host adapters),
               e2e/ (lkv.py end to end)</code></pre>
<p class="back">[← back to findings](findings-qwen4-35B-A3B.html)

</div></div>
<a id="s38"></a>
```
## 3.8 Common functions side-by-side: Lean vs Python vs Triton
The same mathematical function — matmul, softmax, attention — written three ways: a Python reference (the semantics a consumer expects), a Triton kernel (what runs on the GPU), and the Lean specification (what a prover checks). Python/Triton blocks marked *canonical* were written for this survey; blocks marked *real* are copied from the TensorLean paper (arXiv:2612.05654v1). The semantic deltas between the columns are exactly the verification obligations of [§3.6](#s3math): accumulation order, tolerance, and synchronization.

### Matmul (GEMM): C = A·B
<b>Python reference</b> (canonical, written for this survey) — the loop order *is* the semantics; FP addition is not associative (§3.6):

This Python reference implements textbook matmul with an explicit sequential accumulation order, making the order-of-operations semantics explicit — the semantics a verifier must capture and a tensor-core backend may reorder.

Code: This Python reference implements textbook matmul with an explicit sequential accumulation

<code>import numpy as np

def matmul_reference(A: np.ndarray, B: np.ndarray) -> np.ndarray:
    M, K = A.shape; _, N = B.shape
    C = np.zeros((M, N), dtype=A.dtype)
    for i in range(M):
        for j in range(N):
            acc = A[i, 0] * B[0, j]
            for k in range(1, K):
                acc += A[i, k] * B[k, j]   # sequential order IS the semantics
            C[i, j] = acc
    return C</code></pre>
<p class="small"><b>Triton kernel</b> (canonical) — block-tiled; <span class="mono">tl.dot</span> accumulates in FP32 on tensor cores, whose intra-instruction reduction order is hardware-defined (the §5.2 gap):

This Triton kernel is block-tiled and accumulates with tl.dot into an FP32 accumulator; the tensor-core reduction order inside tl.dot is hardware-defined, which is the accumulation-order gap discussed in §5.2.

Code: Triton matmul kernel (canonical) — block-tiled, FP32 accumulation

<code>@triton.jit
def matmul_kernel(a_ptr, b_ptr, c_ptr, M, N, K,
                  BM: tl.constexpr, BN: tl.constexpr, BK: tl.constexpr):
    pid_m, pid_n = tl.program_id(0), tl.program_id(1)
    offs_m = pid_m * BM + tl.arange(0, BM)
    offs_n = pid_n * BN + tl.arange(0, BN)
    offs_k = tl.arange(0, BK)
    acc = tl.zeros((BM, BN), dtype=tl.float32)      # FP32 accumulator
    for k in range(0, tl.cdiv(K, BK)):
        a = tl.load(a_ptr + offs_m[:, None]*K + (k*BK+offs_k)[None, :])
        b = tl.load(b_ptr + (k*BK+offs_k)[:, None]*N + offs_n[None, :])
        acc = tl.dot(a, b, acc)                       # tensor-core MMA
    tl.store(c_ptr + offs_m[:, None]*N + offs_n[None, :], acc)</code></pre>
<p class="small"><b>Lean specification</b> (real, TensorLean paper) — the kernel contract as a <span class="mono">Prop</span>; note the explicit dimension guards and the layout-mapped memory state:

This real TensorLean specification states the kernel contract as Lean propositions with explicit dimension guards and layout-mapped memory state, fixing the mathematical semantics independently of any tiling or thread mapping.

Code: Lean specification (real, TensorLean paper) — kernel contract

<code>let kHeadDim := 96; let D := 80; let r := 80
∀ head (d: ℕ), d < kHeadDim/2 + r/2 →
  k_cache[head*D+d] ↦
    if d < D then rotary(k, ...)[head][d]
             else 0</code></pre>
<p class="small">…wrapped in the top-level correctness predicate (real, TensorLean paper):

This is the top-level kernel correctness predicate: for every input and state, the kernel's output must match the mathematical specification and the mutated memory state must match the specification, under the requires-precondition. It composes the safety, progress, and functional-correctness obligations into one statement the prover discharges per kernel.

Code: Correctness predicate for PTX kernels (real, TensorLean paper)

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
<p class="small"><b>Semantic delta:</b> Python fixes one sequential order; Triton/tensor cores may reduce in a different (hardware-defined) order; the Lean spec states the mathematical sum and bounds the deviation (γ<sub>n</sub>, §3.6) — which is why a PTX-level proof must not assume accumulation order (§5.2).

### Softmax: y<sub>i</sub> = exp(x<sub>i</sub> − m) / Σ<sub>j</sub> exp(x<sub>j</sub> − m)
<b>Python reference</b> (canonical) — the max-subtraction is the numerical-stability contract:

This PyTorch reference computes a numerically stable softmax by subtracting the row maximum before exponentiation, preventing overflow; the stability contract (max-subtraction) is what the Triton and Lean versions must preserve.

Code: This PyTorch reference computes a numerically stable softmax by subtracting the row maximu

<code>import torch

def softmax_reference(x: torch.Tensor, dim: int = -1) -> torch.Tensor:
    x = x - x.max(dim=dim, keepdim=True).values   # prevent exp overflow
    e = torch.exp(x)
    return e / e.sum(dim=dim, keepdim=True)       # sums to 1 (± round-off)</code></pre>
<p class="small"><b>Triton kernel</b> (real, TensorLean paper) — the *online* (rescaled) form: a new row max rescales the running denominator, so no second pass is needed:

This Triton-style tiled loop performs a row-wise reduction (softmax numerator/denominator) over blocks of size B, rescaling the running maximum and sum as new blocks arrive — the online-softmax pattern that avoids a second pass over the row.

Code: Triton softmax kernel (real, TensorLean paper) — online rescaling form

<code>for (start = 0; start < n; start += ) {
  x = X[row, start : start+B];  m_new = max(m, );
  d = d *  + ;
  m = m_new; }</code></pre>
<p class="small"><b>Lean specification</b> (illustrative, written for this survey — the shape used by the surveyed systems):

This illustrative Lean specification lists the obligations a softmax kernel must satisfy: positivity, sum-to-one within tolerance, monotonicity in the input, and boundedness — the property set a verifier would discharge.

Code: Lean specification (illustrative) — obligations a softmax kernel must satisfy

<code>-- illustrative: the obligations a softmax kernel must satisfy
def softmax_correct (x : Row FP32) (y : Row FP32) : Prop :=
    (∀ i, 0 ≤ y i) ∧                          -- positivity
    (|Σ i, y i - 1| ≤ ε) ∧                      -- sums to 1 within tolerance
    (∀ i j, x i ≤ x j → y i ≤ y j) ∧           -- monotone in x
    (∀ i, y i ≤ 1)                               -- bounded</code></pre>
<p class="small"><b>Semantic delta:</b> the online rescaling changes the FP evaluation order versus the two-pass Python form; exp is transcendental, so each evaluation carries up to 1 ulp — the spec bounds the total deviation rather than fixing an order.

### Attention: softmax(QK<sup>⊤</sup>/√d)·V
<b>Python reference</b> (canonical):

This PyTorch reference computes a numerically stable softmax by subtracting the row maximum before exponentiation, preventing overflow; the stability contract (max-subtraction) is what the Triton and Lean versions must preserve.

Code: This PyTorch reference computes a numerically stable softmax by subtracting the row maximu

<code>import torch, torch.nn.functional as F

def attention_reference(q, k, v, scale=None):
    return F.scaled_dot_product_attention(q, k, v, scale=scale)</code></pre>
<p class="small"><b>Triton kernel</b> (canonical, condensed FlashAttention-style) — tiles over keys with a running max/sum and rescaling (the online softmax of the row above), plus the producer/consumer synchronization a warp-specialized kernel needs:

This Triton kernel is block-tiled and accumulates with tl.dot into an FP32 accumulator; the tensor-core reduction order inside tl.dot is hardware-defined, which is the accumulation-order gap discussed in §5.2.

Code: Triton attention kernel (canonical, condensed FlashAttention-style)

<code>@triton.jit
def attention_fwd(q_ptr, k_ptr, v_ptr, o_ptr, seqlen, d: tl.constexpr,
                  BM: tl.constexpr, BN: tl.constexpr):
    offs_m = tl.program_id(0) * BM + tl.arange(0, BM)
    m_i = tl.full((BM,), float("-inf"), tl.float32)   # running max
    l_i = tl.zeros((BM,), tl.float32)                 # running sum
    acc = tl.zeros((BM, d), tl.float32)
    for start in range(0, seqlen, BN):                 # online softmax over keys
        k = tl.load(k_ptr + (start + tl.arange(0, BN))[:, None]*d + tl.arange(0, d)[None, :])
        s = tl.dot(q_tile, tl.trans(k)) * scale
        m_new = tl.maximum(m_i, tl.max(s, 1))
        alpha = tl.exp(m_i - m_new)                    # rescale accumulator
        l_i = l_i * alpha + tl.sum(tl.exp(s - m_new[:, None]), 1)
        acc = acc * alpha[:, None] + tl.dot(tl.exp(s - m_new[:, None]), v_tile)
        m_i = m_new
    tl.store(o_ptr + offs_m[:, None]*d + tl.arange(0, d)[None, :], acc / l_i[:, None])</code></pre>
<p class="small"><b>Lean specification</b> (real, TensorLean paper) — the mbarrier synchronization predicates and the KV-cache append correctness property that a warp-specialized attention kernel must satisfy:

These mbarrier synchronization predicates (full/empty/bar-AppendKV) capture when a barrier phase is considered satisfied, tying the hardware mbarrier protocol to the happens-before order so that race-freedom follows from the protocol rather than from testing.

Code: These mbarrier synchronization predicates (full/empty/bar-AppendKV) capture when a barrier

<code>def mbar_full_sync : Prop :=                      --
 ∀ (cta : dim3) (tid np nc : ℕ), 128 ≤ tid ∧ np < N ∧ nc < N ∧
 np%2 = nc%2 ∧ np/2 = nc/2 →
 hb_sync (mbar_full[np%2]. @ ⟨cta,0,[np]⟩)
         (mbar_full[nc%2].wait @ ⟨cta,tid,[nc]⟩) ∧
 hb_sync (TMA_LOAD @ ⟨cta,0,[np]⟩)
         (mbar_full[nc%2].wait @ ⟨cta,tid,[nc]⟩)</code></pre>
<p class="code-expl" data-expl="1">This real TensorLean proposition states the KV-cache append correctness property: the appended key/value must land in the cache at the specified logical position, under the kernel's precondition.

Code: KV-cache append correctness proposition (real, TensorLean paper)

<code>def append_kv_correct : Prop :=
  ∀ (input: ... × Key × ...) (state: KCache),
  let state' := spec_mut(input, state)
  { requires ∧ mem[spec_layout(state)] = state ∧ ... }
  append_kv
  { mem'[spec_layout(state)]  state' ∧
    ∀ addr ∉ spec_layout(state), mem'[addr] = mem[addr] ∧ ... }</code></pre>
<p class="small"><b>Semantic delta:</b> attention composes all three problems — GEMM accumulation order (QK<sup>⊤</sup>), online-softmax rescaling, and producer/consumer synchronization (the mbarrier predicates above). This is why SentryWard targets exactly this kernel class, and why the happens-before model ([§3.6](#s3math)) is the load-bearing abstraction.

<a id="s39"></a>
## 3.9 Lean cheat sheet
A compact reference for readers meeting Lean 4 here for the first time; the six conceptual pillars below are summarized from the official *Functional Programming in Lean* book (see the [executive-summary “Lean in a nutshell” tab](#ov-lean)).

<div class="tablewrap scrollmax freeze-first">
| Area | Form | Meaning / notes |
|---|---|---|
| Language basics | def f (x : T) : U := e | definition (computational content; may be evaluated by #eval) |
| theorem t : P := proof / lemma | a proof of proposition P (theorem and lemma are the same kernel object) |
| structure Point where x y : Nat | product type (one constructor; accessors generated) |
| inductive Color &#124; red &#124; blue &#124; mix (a b : Color) | sum type with named constructors; recursion restricted to guarantee termination (§3.6) |
| class Add α where add : α → α → α / instance | overloading via type classes; resolution is automatic |
| namespace Foo … end, variable {α : Type}, example : … | scoping, implicit binders, anonymous goals |
| Functions | fun x => x + 1 | anonymous function (curried: every function takes exactly one argument) |
| (· - 1) | centered-dot shorthand for a one-argument anonymous function |
| def f &#124; 0 => … &#124; n+1 => … | pattern-matching equations; match/if branches evaluate only when needed |
| let x := e; body / do … | local definition; monadic (effectful) sequencing |
| Tactics (proof mode) | exact h, apply h, refine h ?_ | close the goal with a term / backward-reduce with a lemma / leave holes |
| rw [thm], simp, norm_num, ring, omega | rewriting; simplification; numeric normalization; ring identities; linear integer arithmetic |
| intro x, have h : P := …, show Q, calc | introduce binders; intermediate facts; change goal; chained equalities/inequalities |
| decide, native_decide | discharge decidable goals by computation (kernel-checked / native-checked — Meta's lean_kernel_verify uses native_decide) |
| aesop, omega, linarith, positivity | automation: general proof search; linear arithmetic; positivity side conditions |
| cases h, induction n, constructor, use w | case analysis; induction on datatypes; split ∧/∃ goals; witness introduction |
| exfalso, by_contra h | proof by contradiction |
| sorry ⚠ | admits the goal — the only way to “prove” something false; every surveyed system is fail-closed against it |
| Common type classes | Add Mul LE LT Ord BEq ToString | arithmetic, ordering, equality-testing, printing |
| Monad Applicative Functor | effectful sequencing (the book devotes chapters 4–6 to this) |
| DecidableEq Decidable | computable decision procedures (what decide needs) |
| Mathlib essentials | Nat Int Fin, List Array Option Sum | core data types; Fin n for bounded indices (kernel shapes, head dims) |
| Finset.sum + BigOperators | finite sums — the language of GEMM specs and tolerance bounds |
| Real NNReal, filters/topology | analysis for the numerical-semantics layer (round-off, limits) |
| GPU-verification patterns | inductive hb : Node → Node → Prop (po/sync/trans) | the happens-before relation as an inductive predicate (real TensorLean pattern; §3.6) |
| def race … : Prop, tolerance ≈ε, fail-closed scope | data-race predicate; floating-point approximation relation; reject undocumented instructions |
</div>
Further reading: *Functional Programming in Lean* (lean-lang.org) · *Theorem Proving in Lean 4* (leanprover.github.io) · *Mathematics in Lean* · Mathlib documentation · the Lean manual. Source code for the book: [github.com/leanprover/fp-lean](https://github.com/leanprover/fp-lean).

<div class="takeaways">
  ### Key takeaways — Section 3
  
    - Layering is what makes the methodology portable: the stable contract (L1) and the mathematical spec (L3) outlive any particular silicon; the concurrency model (L2) is the most transferable single idea.
    - Every system proves something *about a model* — the fidelity of the mechanized semantics, the lowering to native code, and the silicon itself remain trusted assumptions (Table 3.1).
    - The numerical layer (L4) is where hardware genuinely diverges: FP addition is non-associative, so GEMM accumulation order is a semantic choice that must be specified or bounded, not assumed (§3.6 worked examples).
  
</div>
