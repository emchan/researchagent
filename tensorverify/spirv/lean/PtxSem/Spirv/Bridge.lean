module

public import PtxSem.Spirv.Symbolic
public import PtxSem.Symbolic.SymTerm
public import PtxSem.Symbolic.SymRegs

@[expose] public section

/-! A bridge from the SPIR-V symbolic expressions to TensorLean's existing
`SymTerm` symbolic language: a translation of the supported subset and a first
soundness lemma connecting `SymExpr.eval` with `SymTerm.eval`.

The translation is deliberately partial. `SymTerm`'s function signature is
PTX's (`Fn1`/`Fn2`/`Fn3`), so only the SPIR-V operations with a direct PTX
counterpart are translated (constants, variables, integer add/sub/mul); the
rest map to `unknown`. Constants are width-reduced because the PTX integer
semantics is width-parameterized while the SPIR-V `SymExpr.eval` is exact
integer arithmetic; the lemma states the agreement modulo the width. -/

namespace PtxSem.Spirv

open PtxSem.Symbolic (SymTerm Var Fn2 tyCode)
open PtxSem.Semantics (ITy IBin Cmp)

/-- Expressions the bridge translates: constants, variables and integer
add/sub/mul. -/
def SymExpr.Supported (tw : Nat) : SymExpr → Bool
  | .const _ => true
  | .var _ => true
  | .add a b | .sub a b | .mul a b => a.Supported tw && b.Supported tw
  | .band w a b | .bor w a b | .bxor w a b => (w == tw) && a.Supported tw && b.Supported tw
  | _ => false

/-- The SPIR-V integer comparison as its PTX `setp` comparison. -/
def ICmp.toCmp : ICmp → Cmp
  | .eq => .eq
  | .ne => .ne
  | .slt | .ult => .lt
  | .sle | .ule => .le
  | .sgt | .ugt => .gt
  | .sge | .uge => .ge

/-- The PTX integer type at which the `setp` term evaluates this
comparison: signed for the signed variants, unsigned otherwise (the
equality comparisons are insensitive to the interpretation). -/
def ICmp.setpTy (t : ITy) (c : ICmp) : ITy :=
  match c with
  | .slt | .sle | .sgt | .sge => ⟨.s, t.width⟩
  | _ => ⟨.u, t.width⟩

/-- The two-instruction module `label 0; branch 0` resolves its
target. -/
theorem targetsResolved_branch_to_label :
    Module.targetsResolved #[.label 0, .branch 0] := by
  intro p
  fin_cases p <;> simp

/-- A three-instruction construct — label, branch to it, merge to it —
is control-flow well-formed: all branch and merge targets resolve to
labels. -/
theorem cfResolved_label_branch_merge :
    Module.cfResolved #[.label 0, .branch 0, .selectionMerge 0 0] := by
  have h1 : Module.targetsResolved #[.label 0, .branch 0, .selectionMerge 0 0] := by
    intro p
    fin_cases p <;> simp
  have h2 : Module.mergesResolved #[.label 0, .branch 0, .selectionMerge 0 0] := by
    intro p
    fin_cases p <;> simp
  exact ⟨h1, h2⟩

/-- A branch past the end of a one-instruction module has no label to
resolve to. -/
theorem not_targetsResolved_branch_out_of_range :
    ¬ Module.targetsResolved #[.branch 5] := by
  intro h
  have h0 := h 0
  simp at h0

/-- A six-instruction construct exercising the double-witness case: a
conditional branch whose two targets both resolve to labels (with an
intervening merge declaration). -/
theorem targetsResolved_branchConditional :
    Module.targetsResolved
      #[.label 0, .selectionMerge 5 0, .branchConditional 0 3 4,
        .label 3, .label 4, .label 5] := by
  intro p
  fin_cases p <;> simp

/-- The same construct's merge declaration names a strictly later
instruction, so it satisfies the bounded forward-merge discipline. -/
theorem mergesForward_selectionMerge :
    Module.mergesForward
      #[.label 0, .selectionMerge 5 0, .branchConditional 0 3 4,
        .label 3, .label 4, .label 5] := by
  intro p
  fin_cases p <;> simp

/-- A merge that names its own instruction position is not forward. -/
theorem not_mergesForward_merge_in_place :
    ¬ Module.mergesForward #[.label 0, .selectionMerge 1 0] := by
  intro h
  have h1 := h 1
  simp at h1

/-- An unconditional branch jumping forward over an instruction. -/
theorem branchesForward_branch :
    Module.branchesForward #[.label 0, .branch 2, .label 1, .label 2] := by
  intro p
  fin_cases p <;> simp

/-- A branch jumping backwards does not satisfy the discipline. -/
theorem not_branchesForward_branch_back :
    ¬ Module.branchesForward #[.label 0, .branch 0] := by
  intro h
  have h1 := h 1
  simp at h1

/-- A conditional branch with one backward target fails the discipline
(the second conjunct of the conditional case). -/
theorem not_branchesForward_cond_back :
    ¬ Module.branchesForward #[.label 0, .branchConditional 0 1 0] := by
  intro h
  have h1 := h 1
  simp at h1

/-- The six-instruction construct satisfies the whole bounded
structured-control-flow discipline: targets resolve, the merge points
forward, the conditional branch jumps forward to its labels, no
branch escapes the block, and the merge instruction dominates every
position up to its target. -/
theorem cfDiscipline_branchConditional :
    Module.cfDiscipline
      #[.label 0, .selectionMerge 5 0, .branchConditional 0 3 4,
        .label 3, .label 4, .label 5] := by
  refine ⟨⟨?_, ?_⟩, ?_, ?_, ?_, ?_⟩
  · intro p; fin_cases p <;> simp
  · intro p; fin_cases p <;> simp
  · intro p; fin_cases p <;> simp
  · intro p; fin_cases p <;> simp
  · intro p
    fin_cases p <;> try simp <;> try (intro q hql hqh; interval_cases q <;> simp)
  · intro p
    fin_cases p <;> try simp <;> try (intro q hql hqh; interval_cases q <;>
      (intro h; cases h with
        | step a b c ha hn ht =>
          simp [Module.Next, Op.isJump] at hn
          subst hn
          exact Module.AvReaches_start_avoid ht))

/-- A branch inside a structured block that jumps past the block's
merge target does not satisfy the nesting discipline. -/
theorem not_blocksNest_branch_escapes :
    ¬ Module.blocksNest
      #[.label 0, .selectionMerge 3 0, .branch 4, .label 1, .label 2, .label 3] := by
  intro h
  have h1 := h ⟨1, by simp⟩
  simp at h1
  have h2 := h1 2 (by simp) (by simp)
  simp at h2

/-- A loop block's forward branch satisfies the nesting discipline. -/
theorem blocksNest_loopMerge :
    Module.blocksNest #[.loopMerge 3 0, .branch 2, .label 1, .label 2] := by
  intro p
  fin_cases p <;> try simp <;> try (intro q hql hqh; interval_cases q <;> simp)

/-- In the six-instruction construct the merge instruction dominates
every position from itself through its merge target: no path from the
entry reaches the merge block without landing on the merge
instruction. -/
theorem mergesDominate_branchConditional :
    Module.mergesDominate
      #[.label 0, .selectionMerge 5 0, .branchConditional 0 3 4,
        .label 3, .label 4, .label 5] := by
  intro p
  fin_cases p <;> try simp <;> try (intro q hql hqh; interval_cases q <;>
    (intro h; cases h with
      | step a b c ha hn ht =>
        simp [Module.Next, Op.isJump] at hn
        subst hn
        exact Module.AvReaches_start_avoid ht))

/-- A non-entry position does not dominate the entry (the empty
path at the entry avoids it), showing the predicate discriminates
non-entry pairs. -/
theorem not_dominates_late_entry :
    ¬ Module.dominates
      #[.label 0, .selectionMerge 5 0, .branchConditional 0 3 4,
        .label 3, .label 4, .label 5] 5 0 := by
  intro h
  exact h (Module.AvReaches.done 0 (by simp))

/-- A branch before the merge jumps straight to the merge target, so
the merge instruction does not dominate its block (the path
entry → branch → merge target avoids the merge instruction). -/
theorem not_mergesDominate_branch_skips_merge :
    ¬ Module.mergesDominate
      #[.label 0, .branch 5, .selectionMerge 5 0, .label 1, .label 2, .label 3] := by
  intro h
  have h2 := h ⟨2, by simp⟩
  have hd := h2 5 (by simp) (by simp)
  have h' : ¬ Module.AvReaches
      #[.label 0, .branch 5, .selectionMerge 5 0, .label 1, .label 2, .label 3]
      2 0 5 := hd
  exact h' (Module.AvReaches.step 0 1 5 (by simp) (by simp [Module.Next, Op.isJump])
    (Module.AvReaches.step 1 5 5 (by simp) (by simp [Module.Next, Op.isJump])
      (Module.AvReaches.done 5 (by simp))))

/-- A structured-loop example: `label; loopMerge(merge=6, continue=4);
header(2); conditional exit-or-continue; continue block(4); back-edge to
the header(2); merge(6); return`. The branch at position5 is the
SPIR-V-shaped back-edge the forward-only discipline rejects. -/
def loopEx : Module :=
  #[.label 10, .loopMerge 6 4, .label 20, .branchConditional 7 6 4,
    .label 30, .branch 2, .label 40, .return]

/-- The loop example's branch and merge targets all resolve to labels. -/
theorem targetsResolved_loop : Module.targetsResolved loopEx := by
  intro p
  fin_cases p <;> simp [loopEx]

/-- The loop example's merge declaration points forward. -/
theorem mergesForward_loop : Module.mergesForward loopEx := by
  intro p
  fin_cases p <;> simp [loopEx]

/-- The loop example's merge declarations name label positions. -/
theorem mergesResolved_loop : Module.mergesResolved loopEx := by
  intro p
  fin_cases p <;> simp [loopEx]

/-- The loop example satisfies the loop-aware back-edge discipline: the
conditional exits/continues forward, and the latch's branch to the header
is a shaped back-edge (`loopMerge` at1, continue block at4, latch at5,
merge at6). -/
theorem branchesLoopShaped_loop : Module.branchesLoopShaped loopEx := by
  intro p
  fin_cases p <;> simp [loopEx, Module.loopBackEdgeAt]

/-- The loop example's branches stay inside the loop block (the back-edge
targets the header, which is inside the block). -/
theorem blocksNest_loop : Module.blocksNest loopEx := by
  intro p
  fin_cases p <;> try simp [loopEx] <;>
    try (intro q hql hqh; interval_cases q <;> simp [loopEx])

/-- In the loop example the loop merge instruction dominates every position
from itself through its merge target: every path from the entry falls
through onto the merge instruction, so no path avoids it. -/
theorem mergesDominate_loop : Module.mergesDominate loopEx := by
  intro p
  fin_cases p <;> try simp [loopEx] <;>
    try (intro q hql hqh; interval_cases q <;>
      (intro h; cases h with
        | step a b c ha hn ht =>
          simp [loopEx, Module.Next, Op.isJump] at hn
          subst hn
          exact Module.AvReaches_start_avoid ht))

/-- The loop example satisfies the whole loop-aware structured-control-flow
discipline. -/
theorem cfDisciplineLoops_loop : Module.cfDisciplineLoops loopEx :=
  ⟨⟨targetsResolved_loop, mergesResolved_loop⟩, mergesForward_loop,
    branchesLoopShaped_loop, blocksNest_loop, mergesDominate_loop⟩

/-- A backward branch with no enclosing loop declaration is not a shaped
back-edge, so the loop-aware discipline still rejects it. -/
theorem not_branchesLoopShaped_free_back :
    ¬ Module.branchesLoopShaped #[.label 0, .label 1, .branch 0] := by
  intro h
  have h1 := h ⟨2, by simp⟩
  simp [Module.loopBackEdgeAt] at h1

/-- Translate a supported expression into the existing `SymTerm` language at
integer type `t`: constants are reduced to the width, variables are parameters,
and the arithmetic uses PTX `ibin` operations (the product is the low half). -/
def SymExpr.toTerm (t : ITy) : SymExpr → SymTerm
  | .const z => .const (z % 2 ^ t.width.bits)
  | .var x => .var (.param x t.width)
  | .add a b => .app2 (.ibin .add t) (a.toTerm t) (b.toTerm t)
  | .sub a b => .app2 (.ibin .sub t) (a.toTerm t) (b.toTerm t)
  | .mul a b => .app2 (.ibin .mulLo t) (a.toTerm t) (b.toTerm t)
  | .band _ a b => .app2 (.ibin .and t) (a.toTerm t) (b.toTerm t)
  | .bor _ a b => .app2 (.ibin .or t) (a.toTerm t) (b.toTerm t)
  | .bxor _ a b => .app2 (.ibin .xor t) (a.toTerm t) (b.toTerm t)
  | .idiv _ _ a b => .app2 (.ibin .div t) (a.toTerm t) (b.toTerm t)
  | .imod _ _ a b => .app2 (.ibin .rem t) (a.toTerm t) (b.toTerm t)
  | .shl a b => .app2 (.shl t) (a.toTerm t) (b.toTerm t)
  | .shr _ a b => .app2 (.shr t) (a.toTerm t) (b.toTerm t)
  | .icmp _ c a b =>
    .app2 (.setp (ICmp.toCmp c) (ICmp.setpTy t c)) (a.toTerm t) (b.toTerm t)
  | _ => .unknown

/-- On unsigned integers the existing `Fn2` arithmetic is the modular operation. -/
theorem fn2_eval_ibin_unsigned {t : ITy} (hbasic : t.basic = .u) (op : IBin) (x y : Int) :
    (Fn2.ibin op t).eval x y = (IBin.eval op t x y).map (· % 2 ^ t.width.bits) := by
  simp [PtxSem.Symbolic.Fn2.eval, ITy.read, hbasic]

theorem SymExpr.foldAdd_supported {tw : Nat} {a b : SymExpr}
    (ha : a.Supported tw = true) (hb : b.Supported tw = true) :
    (SymExpr.foldAdd a b).Supported tw = true := by
  cases a <;> cases b <;> simp_all [SymExpr.foldAdd, SymExpr.Supported]

theorem SymExpr.foldSub_supported {tw : Nat} {a b : SymExpr}
    (ha : a.Supported tw = true) (hb : b.Supported tw = true) :
    (SymExpr.foldSub a b).Supported tw = true := by
  cases a <;> cases b <;> simp_all [SymExpr.foldSub, SymExpr.Supported]

theorem SymExpr.foldMul_supported {tw : Nat} {a b : SymExpr}
    (ha : a.Supported tw = true) (hb : b.Supported tw = true) :
    (SymExpr.foldMul a b).Supported tw = true := by
  cases a <;> cases b <;> simp_all [SymExpr.foldMul, SymExpr.Supported]

/-- Simplification preserves the supported-toTerm fragment. -/
theorem SymExpr.simplify_supported {tw : Nat} : ∀ e : SymExpr,
    e.Supported tw = true → e.simplify.Supported tw = true
  | .const _, _ => by simp [SymExpr.simplify, SymExpr.Supported]
  | .var _, _ => by simp [SymExpr.simplify, SymExpr.Supported]
  | .add a b, h => by
      simp only [SymExpr.Supported, Bool.and_eq_true] at h
      exact SymExpr.foldAdd_supported (simplify_supported a h.1) (simplify_supported b h.2)
  | .sub a b, h => by
      simp only [SymExpr.Supported, Bool.and_eq_true] at h
      exact SymExpr.foldSub_supported (simplify_supported a h.1) (simplify_supported b h.2)
  | .mul a b, h => by
      simp only [SymExpr.Supported, Bool.and_eq_true] at h
      exact SymExpr.foldMul_supported (simplify_supported a h.1) (simplify_supported b h.2)
  | .band w a b, h => by
      simp only [SymExpr.Supported, Bool.and_eq_true] at h
      have hw : (w == tw) = true := h.1.1
      simp [SymExpr.simplify, SymExpr.Supported, simplify_supported a h.1.2, simplify_supported b h.2, hw]
  | .bor w a b, h => by
      simp only [SymExpr.Supported, Bool.and_eq_true] at h
      have hw : (w == tw) = true := h.1.1
      simp [SymExpr.simplify, SymExpr.Supported, simplify_supported a h.1.2, simplify_supported b h.2, hw]
  | .bxor w a b, h => by
      simp only [SymExpr.Supported, Bool.and_eq_true] at h
      have hw : (w == tw) = true := h.1.1
      simp [SymExpr.simplify, SymExpr.Supported, simplify_supported a h.1.2, simplify_supported b h.2, hw]
  | .ite _ _ _, h => by simp [SymExpr.Supported] at h
  | .fadd _ _ _, h => by simp [SymExpr.Supported] at h
  | .fdiv _ _ _, h => by simp [SymExpr.Supported] at h
  | .fsub _ _ _, h => by simp [SymExpr.Supported] at h
  | .fmul _ _ _, h => by simp [SymExpr.Supported] at h
  | .fext _ _ _, h => by simp [SymExpr.Supported] at h
  | .fclamp _ _ _ _, h => by simp [SymExpr.Supported] at h
  | .cvtF _ _ _ _, h => by simp [SymExpr.Supported] at h
  | .fcmp _ _ _ _, h => by simp [SymExpr.Supported] at h
  | .fneg _ _, h => by simp [SymExpr.Supported] at h
  | .shl _ _, h => by simp [SymExpr.Supported] at h
  | .emod _ _, h => by simp [SymExpr.Supported] at h
  | .idiv _ _ _ _, h => by simp [SymExpr.Supported] at h
  | .imod _ _ _ _, h => by simp [SymExpr.Supported] at h
  | .shr _ _ _, h => by simp [SymExpr.Supported] at h
  | .icmp _ _ _ _, h => by simp [SymExpr.Supported] at h


/-- **First bridge soundness.** For supported expressions the existing symbolic
semantics `SymTerm.eval` agrees with `SymExpr.eval` modulo the integer width,
under an unsigned integer type `t` and an environment assigning each parameter
the corresponding variable's value. -/
theorem SymExpr.toTerm_eval {σ : Nat → Int} {env : Var → Option Int}
    {t : ITy} (hbasic : t.basic = .u)
    (hσ : ∀ x, env (.param x t.width) = some (σ x % 2 ^ t.width.bits)) :
    ∀ e : SymExpr, e.Supported t.width.bits = true →
      (e.toTerm t).eval env = some (e.eval σ % 2 ^ t.width.bits)
  | .const z, _ => by
    show some (z % 2 ^ t.width.bits) = some ((SymExpr.const z).eval σ % 2 ^ t.width.bits)
    rfl
  | .var x, _ => by
    show env (.param x t.width) = some (σ x % 2 ^ t.width.bits)
    exact hσ x
  | .add a b, h => by
    rw [SymExpr.Supported, Bool.and_eq_true] at h
    have ihA := SymExpr.toTerm_eval hbasic hσ a h.1
    have ihB := SymExpr.toTerm_eval hbasic hσ b h.2
    show (do Fn2.eval (.ibin .add t) (← (a.toTerm t).eval env) (← (b.toTerm t).eval env)) =
      some ((a.eval σ + b.eval σ) % 2 ^ t.width.bits)
    rw [ihA, ihB]
    change Fn2.eval (.ibin .add t) (a.eval σ % 2 ^ t.width.bits) (b.eval σ % 2 ^ t.width.bits) = _
    rw [fn2_eval_ibin_unsigned hbasic]
    show some ((a.eval σ % 2 ^ t.width.bits + (b.eval σ % 2 ^ t.width.bits)) % 2 ^ t.width.bits) = _
    rw [emod_add]
  | .sub a b, h => by
    rw [SymExpr.Supported, Bool.and_eq_true] at h
    have ihA := SymExpr.toTerm_eval hbasic hσ a h.1
    have ihB := SymExpr.toTerm_eval hbasic hσ b h.2
    show (do Fn2.eval (.ibin .sub t) (← (a.toTerm t).eval env) (← (b.toTerm t).eval env)) =
      some ((a.eval σ - b.eval σ) % 2 ^ t.width.bits)
    rw [ihA, ihB]
    change Fn2.eval (.ibin .sub t) (a.eval σ % 2 ^ t.width.bits) (b.eval σ % 2 ^ t.width.bits) = _
    rw [fn2_eval_ibin_unsigned hbasic]
    show some ((a.eval σ % 2 ^ t.width.bits - (b.eval σ % 2 ^ t.width.bits)) % 2 ^ t.width.bits) = _
    rw [emod_sub]
  | .mul a b, h => by
    rw [SymExpr.Supported, Bool.and_eq_true] at h
    have ihA := SymExpr.toTerm_eval hbasic hσ a h.1
    have ihB := SymExpr.toTerm_eval hbasic hσ b h.2
    show (do Fn2.eval (.ibin .mulLo t) (← (a.toTerm t).eval env) (← (b.toTerm t).eval env)) =
      some ((a.eval σ * b.eval σ) % 2 ^ t.width.bits)
    rw [ihA, ihB]
    change Fn2.eval (.ibin .mulLo t) (a.eval σ % 2 ^ t.width.bits) (b.eval σ % 2 ^ t.width.bits) = _
    rw [fn2_eval_ibin_unsigned hbasic]
    show some ((a.eval σ % 2 ^ t.width.bits * (b.eval σ % 2 ^ t.width.bits)) % 2 ^ t.width.bits) = _
    rw [emod_mul]
  | .ite c t f, h => by simp [SymExpr.Supported] at h
  | .fadd w a b, h => by simp [SymExpr.Supported] at h
  | .fdiv w a b, h => by simp [SymExpr.Supported] at h
  | .fsub w a b, h => by simp [SymExpr.Supported] at h
  | .fmul w a b, h => by simp [SymExpr.Supported] at h
  | .fext w inst a, h => by simp [SymExpr.Supported] at h
  | .fclamp w x lo hi, h => by simp [SymExpr.Supported] at h
  | .cvtF kind ws wd a, h => by simp [SymExpr.Supported] at h
  | .fcmp c w a b, h => by simp [SymExpr.Supported] at h
  | .fneg w a, h => by simp [SymExpr.Supported] at h
  | .emod a w, h => by simp [SymExpr.Supported] at h
  | .band w a b, h => by
    simp only [SymExpr.Supported, Bool.and_eq_true, beq_iff_eq] at h
    rcases h with ⟨⟨hw, ha⟩, hb⟩
    subst hw
    have ihA := SymExpr.toTerm_eval hbasic hσ a ha
    have ihB := SymExpr.toTerm_eval hbasic hσ b hb
    show (do Fn2.eval (.ibin .and t) (← (a.toTerm t).eval env) (← (b.toTerm t).eval env)) =
      some ((Int.ofNat (Nat.land ((a.eval σ % 2 ^ t.width.bits).toNat) ((b.eval σ % 2 ^ t.width.bits).toNat))) % 2 ^ t.width.bits)
    rw [ihA, ihB]
    change Fn2.eval (.ibin .and t) (a.eval σ % 2 ^ t.width.bits) (b.eval σ % 2 ^ t.width.bits) = _
    rw [fn2_eval_ibin_unsigned hbasic]
    simp only [PtxSem.Semantics.IBin.eval, PtxSem.Semantics.bitsOf]
    congr 1
    have hem : ∀ z : Int, (z % (2 : Int) ^ t.width.bits % (2 : Int) ^ t.width.bits) = (z % (2 : Int) ^ t.width.bits) := by
      intro z; exact Int.emod_emod_of_dvd z (dvd_refl _)
    simp only [hem]
    rfl
  | .bor w a b, h => by
    simp only [SymExpr.Supported, Bool.and_eq_true, beq_iff_eq] at h
    rcases h with ⟨⟨hw, ha⟩, hb⟩
    subst hw
    have ihA := SymExpr.toTerm_eval hbasic hσ a ha
    have ihB := SymExpr.toTerm_eval hbasic hσ b hb
    show (do Fn2.eval (.ibin .or t) (← (a.toTerm t).eval env) (← (b.toTerm t).eval env)) =
      some ((Int.ofNat (Nat.lor ((a.eval σ % 2 ^ t.width.bits).toNat) ((b.eval σ % 2 ^ t.width.bits).toNat))) % 2 ^ t.width.bits)
    rw [ihA, ihB]
    change Fn2.eval (.ibin .or t) (a.eval σ % 2 ^ t.width.bits) (b.eval σ % 2 ^ t.width.bits) = _
    rw [fn2_eval_ibin_unsigned hbasic]
    simp only [PtxSem.Semantics.IBin.eval, PtxSem.Semantics.bitsOf]
    congr 1
    have hem : ∀ z : Int, (z % (2 : Int) ^ t.width.bits % (2 : Int) ^ t.width.bits) = (z % (2 : Int) ^ t.width.bits) := by
      intro z; exact Int.emod_emod_of_dvd z (dvd_refl _)
    simp only [hem]
    rfl
  | .bxor w a b, h => by
    simp only [SymExpr.Supported, Bool.and_eq_true, beq_iff_eq] at h
    rcases h with ⟨⟨hw, ha⟩, hb⟩
    subst hw
    have ihA := SymExpr.toTerm_eval hbasic hσ a ha
    have ihB := SymExpr.toTerm_eval hbasic hσ b hb
    show (do Fn2.eval (.ibin .xor t) (← (a.toTerm t).eval env) (← (b.toTerm t).eval env)) =
      some ((Int.ofNat (Nat.xor ((a.eval σ % 2 ^ t.width.bits).toNat) ((b.eval σ % 2 ^ t.width.bits).toNat))) % 2 ^ t.width.bits)
    rw [ihA, ihB]
    change Fn2.eval (.ibin .xor t) (a.eval σ % 2 ^ t.width.bits) (b.eval σ % 2 ^ t.width.bits) = _
    rw [fn2_eval_ibin_unsigned hbasic]
    simp only [PtxSem.Semantics.IBin.eval, PtxSem.Semantics.bitsOf]
    congr 1
    have hem : ∀ z : Int, (z % (2 : Int) ^ t.width.bits % (2 : Int) ^ t.width.bits) = (z % (2 : Int) ^ t.width.bits) := by
      intro z; exact Int.emod_emod_of_dvd z (dvd_refl _)
    simp only [hem]
    rfl

/-! ### Beyond expressions: register files

The PTX side is modelled as a function `Id → SymTerm` (an abstraction of
`_root_.PtxSem.Symbolic.SymRegs`, whose hash map is keyed by typed register). -/

/-- The `SymTerm` of an integer symbolic value at integer type `t`; pointers and
floats are not bridged. -/
def SymVal.toTerm (t : ITy) : SymVal → Option SymTerm
  | .int _ e => some (e.toTerm t)
  | .ptr _ _ => none
  | .float _ _ => none
  | .vec _ => none

/-- The SPIR-V integer operation as its PTX counterpart. -/
def IOp.toIBin : IOp → IBin
  | .add => .add
  | .sub => .sub
  | .mul => .mulLo
  | .and => .and
  | .or => .or
  | .xor => .xor
  | .sdiv | .udiv => .div
  | .srem => .rem
  | .smod | .umod => .rem
  | _ => .add


/-- A term register file realizes the SPIR-V register file at integer type `t`:
every SPIR-V register's translated expression is the term held there. -/
def MatchTerms (t : ITy) (s : SymRegs) (r : Id → SymTerm) : Prop :=
  ∀ (i : Id) (v : SymVal) (tm : SymTerm), s i = some v → v.toTerm t = some tm → r i = tm

/-- **Register-level bridge preservation.** A symbolic integer-binary step on
the SPIR-V file is matched by the translated `ibin` application on the term
file: the correspondence `MatchTerms` is preserved. -/
theorem symIBin_matchTerms {t : ITy} {s : SymRegs} {r : Id → SymTerm}
    {op : IOp} {r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t s r)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .add ∨ op = .sub ∨ op = .mul) :
    MatchTerms t (s.symIBin op r' a b)
      (upd r r' (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro i v tm hi ht
  rw [SymRegs.symIBin_eq ha hb] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [upd_same, ← ht]
    rcases hop with rfl | rfl | rfl <;> rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [upd_ne _ _ _ hir]
    exact h i v tm hi ht

/-- Bitwise `and/or/xor` variant of `symIBin_matchTerms`. -/
theorem symIBin_bitwise_matchTerms {t : ITy} {s : SymRegs} {r : Id → SymTerm}
    {op : IOp} {r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t s r)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .and ∨ op = .or ∨ op = .xor) :
    MatchTerms t (s.symIBin op r' a b)
      (upd r r' (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro i v tm hi ht
  rw [SymRegs.symIBin_eq ha hb] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [upd_same, ← ht]
    rcases hop with rfl | rfl | rfl <;> rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [upd_ne _ _ _ hir]
    exact h i v tm hi ht

/-! ### The real `SymRegs` hash map

The correspondence above is restated against TensorLean's actual
`_root_.PtxSem.Symbolic.SymRegs` (a hash map from typed register keys to terms). -/

theorem symRegs_get_set {r : _root_.PtxSem.Symbolic.SymRegs}
    {τ : Semantics.Ty} {i : Nat} {v : SymTerm} :
    (r.set τ i v).get τ i = v := by
  simp [_root_.PtxSem.Symbolic.SymRegs.get, _root_.PtxSem.Symbolic.SymRegs.set]

theorem symRegs_get_set_ne {r : _root_.PtxSem.Symbolic.SymRegs}
    {τ : Semantics.Ty} {i j : Nat} {v : SymTerm} (h : j ≠ i) :
    (r.set τ i v).get τ j = r.get τ j := by
  simp only [_root_.PtxSem.Symbolic.SymRegs.get, _root_.PtxSem.Symbolic.SymRegs.set,
    Std.HashMap.getD_insert]
  have hne : ((tyCode τ, i) == (tyCode τ, j)) = false := by
    rw [beq_eq_false_iff_ne]
    intro heq
    exact h (congrArg Prod.snd heq).symm
  rw [hne]
  simp

/-- The real `SymRegs` realizes the SPIR-V register file at integer type `t`. -/
def MatchTermsMap (t : ITy) (s : SymRegs) (r : _root_.PtxSem.Symbolic.SymRegs) : Prop :=
  ∀ (i : Id) (v : SymVal) (tm : SymTerm), s i = some v → v.toTerm t = some tm →
    r.get (.bits t.width) i = tm

/-- **Register-level bridge preservation against the real `SymRegs`.** -/
theorem symIBin_matchTermsMap {t : ITy} {s : SymRegs} {r : _root_.PtxSem.Symbolic.SymRegs}
    {op : IOp} {r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t s r)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .add ∨ op = .sub ∨ op = .mul) :
    MatchTermsMap t (s.symIBin op r' a b)
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin (IOp.toIBin op) t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro i v tm hi ht
  rw [SymRegs.symIBin_eq ha hb] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [symRegs_get_set, ← ht]
    rcases hop with rfl | rfl | rfl <;> rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [symRegs_get_set_ne hir]
    exact h i v tm hi ht

/-- Bitwise `and/or/xor` variant of `symIBin_matchTermsMap`. -/
theorem symIBin_bitwise_matchTermsMap {t : ITy} {s : SymRegs} {r : _root_.PtxSem.Symbolic.SymRegs}
    {op : IOp} {r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t s r)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .and ∨ op = .or ∨ op = .xor) :
    MatchTermsMap t (s.symIBin op r' a b)
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin (IOp.toIBin op) t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro i v tm hi ht
  rw [SymRegs.symIBin_eq ha hb] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [symRegs_get_set, ← ht]
    rcases hop with rfl | rfl | rfl <;> rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [symRegs_get_set_ne hir]
    exact h i v tm hi ht

/-! ### Path-carrying step bridge

The register correspondence lifts to the actual path-carrying symbolic step
engine: an ibin step updates the `SymState` register file exactly as `symIBin`,
so the `SymTerm` correspondence is preserved by `SymState.step`. -/

theorem stepRegs_ibin_matchTerms {t : ITy} {s : SymRegs} {r : Id → SymTerm}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t s r) (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .add ∨ op = .sub ∨ op = .mul) :
    MatchTerms t (s.stepRegs sm (.ibin op ty r' a b))
      (upd r r' (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymRegs.stepRegs] using symIBin_matchTerms h ha hb hop

theorem step_ibin_matchTerms {t : ITy} {st : SymState} {r : Id → SymTerm}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t st.regs r) (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hop : op = .add ∨ op = .sub ∨ op = .mul) :
    MatchTerms t (st.step sm (.ibin op ty r' a b)).1.regs
      (upd r r' (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step] using stepRegs_ibin_matchTerms (sm := sm) (ty := ty) h ha hb hop

theorem stepRegs_ibin_matchTermsMap {t : ITy} {s : SymRegs} {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t s r) (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .add ∨ op = .sub ∨ op = .mul) :
    MatchTermsMap t (s.stepRegs sm (.ibin op ty r' a b))
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin (IOp.toIBin op) t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymRegs.stepRegs] using symIBin_matchTermsMap h ha hb hop

theorem step_ibin_matchTermsMap {t : ITy} {st : SymState} {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hop : op = .add ∨ op = .sub ∨ op = .mul) :
    MatchTermsMap t (st.step sm (.ibin op ty r' a b)).1.regs
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin (IOp.toIBin op) t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step] using stepRegs_ibin_matchTermsMap (sm := sm) (ty := ty) h ha hb hop

theorem stepRegs_ibin_bitwise_matchTerms {t : ITy} {s : SymRegs} {r : Id → SymTerm}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t s r) (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .and ∨ op = .or ∨ op = .xor) :
    MatchTerms t (s.stepRegs sm (.ibin op ty r' a b))
      (upd r r' (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymRegs.stepRegs] using symIBin_bitwise_matchTerms h ha hb hop

theorem step_ibin_bitwise_matchTerms {t : ITy} {st : SymState} {r : Id → SymTerm}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t st.regs r) (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hop : op = .and ∨ op = .or ∨ op = .xor) :
    MatchTerms t (st.step sm (.ibin op ty r' a b)).1.regs
      (upd r r' (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step] using stepRegs_ibin_bitwise_matchTerms (sm := sm) (ty := ty) h ha hb hop

theorem stepRegs_ibin_bitwise_matchTermsMap {t : ITy} {s : SymRegs} {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t s r) (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .and ∨ op = .or ∨ op = .xor) :
    MatchTermsMap t (s.stepRegs sm (.ibin op ty r' a b))
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin (IOp.toIBin op) t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymRegs.stepRegs] using symIBin_bitwise_matchTermsMap h ha hb hop

theorem step_ibin_bitwise_matchTermsMap {t : ITy} {st : SymState} {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hop : op = .and ∨ op = .or ∨ op = .xor) :
    MatchTermsMap t (st.step sm (.ibin op ty r' a b)).1.regs
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin (IOp.toIBin op) t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step] using stepRegs_ibin_bitwise_matchTermsMap (sm := sm) (ty := ty) h ha hb hop

/-- Division/remainder variant of `symIBin_matchTerms`. -/
theorem symIBin_divmod_matchTerms {t : ITy} {s : SymRegs} {r : Id → SymTerm}
    {op : IOp} {r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t s r)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod) :
    MatchTerms t (s.symIBin op r' a b)
      (upd r r' (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro i v tm hi ht
  rw [SymRegs.symIBin_eq ha hb] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [upd_same, ← ht]
    rcases hop with rfl | rfl | rfl | rfl <;> rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [upd_ne _ _ _ hir]
    exact h i v tm hi ht

/-- Division/remainder variant of `symIBin_matchTermsMap`. -/
theorem symIBin_divmod_matchTermsMap {t : ITy} {s : SymRegs} {r : _root_.PtxSem.Symbolic.SymRegs}
    {op : IOp} {r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t s r)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod) :
    MatchTermsMap t (s.symIBin op r' a b)
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin (IOp.toIBin op) t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro i v tm hi ht
  rw [SymRegs.symIBin_eq ha hb] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [symRegs_get_set, ← ht]
    rcases hop with rfl | rfl | rfl | rfl <;> rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [symRegs_get_set_ne hir]
    exact h i v tm hi ht

theorem stepRegs_ibin_divmod_matchTerms {t : ITy} {s : SymRegs} {r : Id → SymTerm}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t s r) (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod) :
    MatchTerms t (s.stepRegs sm (.ibin op ty r' a b))
      (upd r r' (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymRegs.stepRegs] using symIBin_divmod_matchTerms h ha hb hop

theorem step_ibin_divmod_matchTerms {t : ITy} {st : SymState} {r : Id → SymTerm}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t st.regs r) (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod) :
    MatchTerms t (st.step sm (.ibin op ty r' a b)).1.regs
      (upd r r' (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step] using stepRegs_ibin_divmod_matchTerms (sm := sm) (ty := ty) h ha hb hop

theorem stepRegs_ibin_divmod_matchTermsMap {t : ITy} {s : SymRegs} {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t s r) (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod) :
    MatchTermsMap t (s.stepRegs sm (.ibin op ty r' a b))
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin (IOp.toIBin op) t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymRegs.stepRegs] using symIBin_divmod_matchTermsMap h ha hb hop

theorem step_ibin_divmod_matchTermsMap {t : ITy} {st : SymState} {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod) :
    MatchTermsMap t (st.step sm (.ibin op ty r' a b)).1.regs
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin (IOp.toIBin op) t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step] using stepRegs_ibin_divmod_matchTermsMap (sm := sm) (ty := ty) h ha hb hop

/-- Path-carrying bridge: division/remainder ibin preserves term correspondence
on every path outcome. -/
theorem stepPaths_ibin_divmod_matchTermsMap {t : ITy} {st : SymState} {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r' a b) →
      MatchTermsMap t st'.regs
        (r.set (.bits t.width) r'
          (SymTerm.app2 (.ibin (IOp.toIBin op) t)
            (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_ibin_divmod_matchTermsMap h ha hb hop

/-- `.ibin IOp.shl` preserves term correspondence on non-destination
registers (frame): the shift's destination term is not claimed, matching
the dedicated `OpShl` frame bridges. -/
theorem step_ibin_shl_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {op : IOp} {ty r a b : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.ibin op ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.ibin op ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symIBin]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | vec els1 =>
          cases vb with
          | vec els2 =>
            cases hz : SymVal.zipOfIBin op els1 els2 <;> simp only [hz] <;>
              simp [upd_ne _ _ _ hne]
          | int w e => simp
          | ptr sc e => simp
          | float w e => simp
        | int w e =>
          cases vb with
          | int w2 e2 => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | float w e => simp
          | vec els => simp
        | ptr sc e =>
          cases vb with
          | int w2 e2 => simp
          | ptr sc e2 => simp
          | float w e2 => simp
          | vec els => simp
        | float w e =>
          cases vb with
          | int w2 e2 => simp
          | ptr sc e2 => simp
          | float w e2 => simp
          | vec els => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_ibin_shl_matchTerms_frame`. -/
theorem step_ibin_shl_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.ibin op ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.ibin op ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symIBin]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | vec els1 =>
          cases vb with
          | vec els2 =>
            cases hz : SymVal.zipOfIBin op els1 els2 <;> simp only [hz] <;>
              simp [upd_ne _ _ _ hne]
          | int w e => simp
          | ptr sc e => simp
          | float w e => simp
        | int w e =>
          cases vb with
          | int w2 e2 => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | float w e => simp
          | vec els => simp
        | ptr sc e =>
          cases vb with
          | int w2 e2 => simp
          | ptr sc e2 => simp
          | float w e2 => simp
          | vec els => simp
        | float w e =>
          cases vb with
          | int w2 e2 => simp
          | ptr sc e2 => simp
          | float w e2 => simp
          | vec els => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `.ibin IOp.shl`. -/
theorem stepPaths_ibin_shl_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r a b) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_ibin_shl_matchTermsMap_frame h

/-- Shift-right variant of `symIBin_matchTerms`: the result term is the
`Fn2.shr` application on the operands' simplified terms. -/
theorem symIBin_shr_matchTerms {t : ITy} {s : SymRegs} {r : Id → SymTerm}
    {op : IOp} {r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t s r)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .shr) :
    MatchTerms t (s.symIBin op r' a b)
      (upd r r' (SymTerm.app2 (.shr t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro i v tm hi ht
  rw [SymRegs.symIBin_eq ha hb] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [upd_same, ← ht]
    rcases hop with rfl
    rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [upd_ne _ _ _ hir]
    exact h i v tm hi ht

/-- Map variant of `symIBin_shr_matchTerms`. -/
theorem symIBin_shr_matchTermsMap {t : ITy} {s : SymRegs}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {op : IOp} {r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t s r)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .shr) :
    MatchTermsMap t (s.symIBin op r' a b)
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.shr t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro i v tm hi ht
  rw [SymRegs.symIBin_eq ha hb] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [symRegs_get_set, ← ht]
    rcases hop with rfl
    rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [symRegs_get_set_ne hir]
    exact h i v tm hi ht

theorem stepRegs_ibin_shr_matchTerms {t : ITy} {s : SymRegs} {r : Id → SymTerm}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t s r) (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .shr) :
    MatchTerms t (s.stepRegs sm (.ibin op ty r' a b))
      (upd r r' (SymTerm.app2 (.shr t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymRegs.stepRegs] using symIBin_shr_matchTerms h ha hb hop

theorem step_ibin_shr_matchTerms {t : ITy} {st : SymState} {r : Id → SymTerm}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) (hop : op = .shr) :
    MatchTerms t (st.step sm (.ibin op ty r' a b)).1.regs
      (upd r r' (SymTerm.app2 (.shr t) (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step] using stepRegs_ibin_shr_matchTerms (sm := sm) (ty := ty) h ha hb hop

theorem stepRegs_ibin_shr_matchTermsMap {t : ITy} {s : SymRegs}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t s r) (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hop : op = .shr) :
    MatchTermsMap t (s.stepRegs sm (.ibin op ty r' a b))
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.shr t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymRegs.stepRegs] using symIBin_shr_matchTermsMap h ha hb hop

theorem step_ibin_shr_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) (hop : op = .shr) :
    MatchTermsMap t (st.step sm (.ibin op ty r' a b)).1.regs
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.shr t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step] using stepRegs_ibin_shr_matchTermsMap (sm := sm) (ty := ty) h ha hb hop

/-- Path-carrying bridge: shift-right ibin preserves term correspondence
on every path outcome. -/
theorem stepPaths_ibin_shr_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) (hop : op = .shr) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r' a b) →
      MatchTermsMap t st'.regs
        (r.set (.bits t.width) r'
          (SymTerm.app2 (.shr t)
            (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_ibin_shr_matchTermsMap h ha hb hop

/-- Integer-comparison variant of `symIBin_matchTerms`: the result term is
the `Fn2.setp` application on the operands' simplified terms. -/
theorem symIcmp_matchTerms {t : ITy} {s : SymRegs} {r : Id → SymTerm}
    {cmp : ICmp} {r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t s r)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb)) :
    MatchTerms t (s.symIcmp cmp r' a b)
      (upd r r' (SymTerm.app2 (.setp (ICmp.toCmp cmp) (ICmp.setpTy t cmp))
        (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro i v tm hi ht
  rw [SymRegs.symIcmp_eq ha hb] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [upd_same, ← ht]
    rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [upd_ne _ _ _ hir]
    exact h i v tm hi ht

/-- Map variant of `symIcmp_matchTerms`. -/
theorem symIcmp_matchTermsMap {t : ITy} {s : SymRegs}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {cmp : ICmp} {r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t s r)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb)) :
    MatchTermsMap t (s.symIcmp cmp r' a b)
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.setp (ICmp.toCmp cmp) (ICmp.setpTy t cmp))
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro i v tm hi ht
  rw [SymRegs.symIcmp_eq ha hb] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [symRegs_get_set, ← ht]
    rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [symRegs_get_set_ne hir]
    exact h i v tm hi ht

theorem stepRegs_icmp_matchTerms {t : ITy} {s : SymRegs} {r : Id → SymTerm}
    {sm : SMem} {cmp : ICmp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t s r) (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb)) :
    MatchTerms t (s.stepRegs sm (.icmp cmp ty r' a b))
      (upd r r' (SymTerm.app2 (.setp (ICmp.toCmp cmp) (ICmp.setpTy t cmp))
        (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymRegs.stepRegs] using symIcmp_matchTerms h ha hb

theorem step_icmp_matchTerms {t : ITy} {st : SymState} {r : Id → SymTerm}
    {sm : SMem} {cmp : ICmp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) :
    MatchTerms t (st.step sm (.icmp cmp ty r' a b)).1.regs
      (upd r r' (SymTerm.app2 (.setp (ICmp.toCmp cmp) (ICmp.setpTy t cmp))
        (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step] using stepRegs_icmp_matchTerms (sm := sm) (ty := ty) h ha hb

theorem stepRegs_icmp_matchTermsMap {t : ITy} {s : SymRegs}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {cmp : ICmp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t s r) (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb)) :
    MatchTermsMap t (s.stepRegs sm (.icmp cmp ty r' a b))
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.setp (ICmp.toCmp cmp) (ICmp.setpTy t cmp))
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymRegs.stepRegs] using symIcmp_matchTermsMap h ha hb

theorem step_icmp_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {cmp : ICmp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) :
    MatchTermsMap t (st.step sm (.icmp cmp ty r' a b)).1.regs
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.setp (ICmp.toCmp cmp) (ICmp.setpTy t cmp))
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step] using stepRegs_icmp_matchTermsMap (sm := sm) (ty := ty) h ha hb

/-- Path-carrying bridge: an integer comparison preserves term
correspondence on every path outcome. -/
theorem stepPaths_icmp_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {cmp : ICmp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.icmp cmp ty r' a b) →
      MatchTermsMap t st'.regs
        (r.set (.bits t.width) r'
          (SymTerm.app2 (.setp (ICmp.toCmp cmp) (ICmp.setpTy t cmp))
            (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_icmp_matchTermsMap h ha hb

/-- `OpBitcast` preserves term correspondence on non-destination
registers (frame): the destination's tag flips (an integer result may
carry a term, a float result none), so only the frame is claimed, like
the other value-shape-changing instructions. -/
theorem step_bitcast_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.bitcast ty r a)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.bitcast ty r a)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symBitcast]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases va with
      | int w e => simp [upd_ne _ _ _ hne]
      | float w e => simp [upd_ne _ _ _ hne]
      | ptr sc a0 => simp
      | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_bitcast_matchTerms_frame`. -/
theorem step_bitcast_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.bitcast ty r a)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.bitcast ty r a)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symBitcast]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases va with
      | int w e => simp [upd_ne _ _ _ hne]
      | float w e => simp [upd_ne _ _ _ hne]
      | ptr sc a0 => simp
      | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `OpBitcast`. -/
theorem stepPaths_bitcast_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.bitcast ty r a) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_bitcast_matchTermsMap_frame h

/-- `OpAccessChain` preserves term correspondence on non-destination
registers: the destination becomes a pointer, which carries no PTX
term, so only the frame claim is made. -/
theorem step_accessChain_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r base : Id} {idxs : List Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.accessChain ty r base idxs)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.accessChain ty r base idxs)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symAccessChain]
    cases idxs with
    | nil => simp
    | cons ix rest =>
      cases rest with
      | nil =>
        cases ha : st.regs base with
        | none => simp
        | some va =>
          cases va with
          | int w e => simp
          | float w e => simp
          | ptr sc ae =>
            cases hb : st.regs ix with
            | none => simp [hb]
            | some vb =>
              cases vb with
              | int w e => simp [hb, upd_ne _ _ _ hne]
              | float w e => simp [hb]
              | ptr sc0 a0 => simp [hb]
              | vec xs => simp [hb]
          | vec xs => simp
      | cons ix2 rest2 => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_accessChain_matchTerms_frame`. -/
theorem step_accessChain_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r base : Id} {idxs : List Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.accessChain ty r base idxs)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.accessChain ty r base idxs)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symAccessChain]
    cases idxs with
    | nil => simp
    | cons ix rest =>
      cases rest with
      | nil =>
        cases ha : st.regs base with
        | none => simp
        | some va =>
          cases va with
          | int w e => simp
          | float w e => simp
          | ptr sc ae =>
            cases hb : st.regs ix with
            | none => simp [hb]
            | some vb =>
              cases vb with
              | int w e => simp [hb, upd_ne _ _ _ hne]
              | float w e => simp [hb]
              | ptr sc0 a0 => simp [hb]
              | vec xs => simp [hb]
          | vec xs => simp
      | cons ix2 rest2 => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `OpAccessChain`. -/
theorem stepPaths_accessChain_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r base : Id} {idxs : List Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.accessChain ty r base idxs) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_accessChain_matchTermsMap_frame h

/-- `OpLogicalAnd` preserves term correspondence: the dispatch reuses
`symIBin` with `IOp.and`, so the bitwise bridge applies directly. -/
theorem step_logicalAnd_matchTerms {t : ITy} {st : SymState} {r : Id → SymTerm}
    {sm : SMem} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) :
    MatchTerms t (st.step sm (.logicalAnd ty r' a b)).1.regs
      (upd r r' (SymTerm.app2 (.ibin .and t)
        (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step, SymRegs.stepRegs, IOp.toIBin] using
    symIBin_bitwise_matchTerms h ha hb (Or.inl rfl)

/-- Map variant of `step_logicalAnd_matchTerms`. -/
theorem step_logicalAnd_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) :
    MatchTermsMap t (st.step sm (.logicalAnd ty r' a b)).1.regs
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin .and t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step, SymRegs.stepRegs, IOp.toIBin] using
    symIBin_bitwise_matchTermsMap h ha hb (Or.inl rfl)

/-- `OpLogicalOr` preserves term correspondence (dispatch reuses
`symIBin` with `IOp.or`). -/
theorem step_logicalOr_matchTerms {t : ITy} {st : SymState} {r : Id → SymTerm}
    {sm : SMem} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTerms t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) :
    MatchTerms t (st.step sm (.logicalOr ty r' a b)).1.regs
      (upd r r' (SymTerm.app2 (.ibin .or t)
        (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step, SymRegs.stepRegs, IOp.toIBin] using
    symIBin_bitwise_matchTerms h ha hb (Or.inr (Or.inl rfl))

/-- Map variant of `step_logicalOr_matchTerms`. -/
theorem step_logicalOr_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) :
    MatchTermsMap t (st.step sm (.logicalOr ty r' a b)).1.regs
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin .or t)
          (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  simpa [SymState.step, SymRegs.stepRegs, IOp.toIBin] using
    symIBin_bitwise_matchTermsMap h ha hb (Or.inr (Or.inl rfl))

/-- `OpLogicalNot` preserves term correspondence: the result term is the
`xor` with the constant 1. -/
theorem step_logicalNot_matchTerms {t : ITy} {st : SymState} {r : Id → SymTerm}
    {sm : SMem} {ty r' a : Id} {wa : Nat} {ea : SymExpr}
    (h : MatchTerms t st.regs r) (ha : st.regs a = some (.int wa ea)) :
    MatchTerms t (st.step sm (.logicalNot ty r' a)).1.regs
      (upd r r' (SymTerm.app2 (.ibin .xor t) (ea.simplify.toTerm t)
        (.const (1 % 2 ^ t.width.bits)))) := by
  intro i v tm hi ht
  simp only [SymState.step, SymRegs.stepRegs] at hi
  rw [SymRegs.symLogicalNot_eq ha] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [upd_same, ← ht]
    rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [upd_ne _ _ _ hir]
    exact h i v tm hi ht

/-- Map variant of `step_logicalNot_matchTerms`. -/
theorem step_logicalNot_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r' a : Id} {wa : Nat} {ea : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea)) :
    MatchTermsMap t (st.step sm (.logicalNot ty r' a)).1.regs
      (r.set (.bits t.width) r'
        (SymTerm.app2 (.ibin .xor t) (ea.simplify.toTerm t)
          (.const (1 % 2 ^ t.width.bits)))) := by
  intro i v tm hi ht
  simp only [SymState.step, SymRegs.stepRegs] at hi
  rw [SymRegs.symLogicalNot_eq ha] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [symRegs_get_set, ← ht]
    rfl
  · rw [upd_ne _ _ _ hir] at hi
    rw [symRegs_get_set_ne hir]
    exact h i v tm hi ht

/-- Path-carrying bridge: logical-and preserves term correspondence on
every path outcome. -/
theorem stepPaths_logicalAnd_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.logicalAnd ty r' a b) →
      MatchTermsMap t st'.regs
        (r.set (.bits t.width) r'
          (SymTerm.app2 (.ibin .and t)
            (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_logicalAnd_matchTermsMap h ha hb

/-- Path-carrying bridge: logical-or preserves term correspondence on
every path outcome. -/
theorem stepPaths_logicalOr_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea))
    (hb : st.regs b = some (.int wb eb)) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.logicalOr ty r' a b) →
      MatchTermsMap t st'.regs
        (r.set (.bits t.width) r'
          (SymTerm.app2 (.ibin .or t)
            (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_logicalOr_matchTermsMap h ha hb

/-- Path-carrying bridge: logical-not preserves term correspondence on
every path outcome. -/
theorem stepPaths_logicalNot_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r' a : Id} {wa : Nat} {ea : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea)) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.logicalNot ty r' a) →
      MatchTermsMap t st'.regs
        (r.set (.bits t.width) r'
          (SymTerm.app2 (.ibin .xor t) (ea.simplify.toTerm t)
            (.const (1 % 2 ^ t.width.bits)))) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_logicalNot_matchTermsMap h ha

/-- `OpAll`/`OpAny` preserves term correspondence: the result term is
the boolean fold's term. -/
theorem step_allAny_matchTerms {t : ITy} {st : SymState} {r : Id → SymTerm}
    {sm : SMem} {ty r' a : Id} {isAll : Bool} {xs : List SymVal}
    {wd : Nat} {e : SymExpr}
    (h : MatchTerms t st.regs r) (ha : st.regs a = some (.vec xs))
    (hz : SymVal.allAnyS isAll xs = some (wd, e)) :
    MatchTerms t (st.step sm (.allAny isAll ty r' a)).1.regs
      (upd r r' (e.toTerm t)) := by
  intro i v tm hi ht
  simp only [SymState.step, SymRegs.stepRegs] at hi
  rw [SymRegs.symAllAny_eq ha hz] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [upd_same, ← ht]
  · rw [upd_ne _ _ _ hir] at hi
    rw [upd_ne _ _ _ hir]
    exact h i v tm hi ht

/-- Map variant of `step_allAny_matchTerms`. -/
theorem step_allAny_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r' a : Id} {isAll : Bool} {xs : List SymVal}
    {wd : Nat} {e : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.vec xs))
    (hz : SymVal.allAnyS isAll xs = some (wd, e)) :
    MatchTermsMap t (st.step sm (.allAny isAll ty r' a)).1.regs
      (r.set (.bits t.width) r' (e.toTerm t)) := by
  intro i v tm hi ht
  simp only [SymState.step, SymRegs.stepRegs] at hi
  rw [SymRegs.symAllAny_eq ha hz] at hi
  by_cases hir : i = r'
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [symRegs_get_set, ← ht]
  · rw [upd_ne _ _ _ hir] at hi
    rw [symRegs_get_set_ne hir]
    exact h i v tm hi ht

/-- Path-carrying bridge: `OpAll`/`OpAny` preserves term correspondence
on every path outcome. -/
theorem stepPaths_allAny_matchTermsMap {t : ITy} {st : SymState}
    {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r' a : Id} {isAll : Bool} {xs : List SymVal}
    {wd : Nat} {e : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.vec xs))
    (hz : SymVal.allAnyS isAll xs = some (wd, e)) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.allAny isAll ty r' a) →
      MatchTermsMap t st'.regs
        (r.set (.bits t.width) r' (e.toTerm t)) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_allAny_matchTermsMap h ha hz

/-- `OpLabel` preserves term correspondence (a no-op). -/
theorem step_label_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {id : Id} (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm (.label id)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

/-- Map variant of `step_label_matchTerms`. -/
theorem step_label_matchTermsMap {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {id : Id} (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm (.label id)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

/-- `OpBranch` preserves term correspondence (it only changes the
program counter, which the term correspondence does not relate). -/
theorem step_branch_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {target : Nat} (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm (.branch target)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

/-- Map variant of `step_branch_matchTerms`. -/
theorem step_branch_matchTermsMap {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {target : Nat} (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm (.branch target)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

/-- `OpBranchConditional` preserves term correspondence (it reads but
does not write registers). -/
theorem step_branchConditional_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {cond : Id} {t' f : Nat} (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm (.branchConditional cond t' f)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

/-- Map variant of `step_branchConditional_matchTerms`. -/
theorem step_branchConditional_matchTermsMap {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {cond : Id} {t' f : Nat} (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm (.branchConditional cond t' f)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_loopMerge_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {merge loopControl : Nat}
    (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm (.loopMerge merge loopControl)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_loopMerge_matchTermsMap {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {merge loopControl : Nat}
    (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm (.loopMerge merge loopControl)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_selectionMerge_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {merge selControl : Nat}
    (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm (.selectionMerge merge selControl)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_selectionMerge_matchTermsMap {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {merge selControl : Nat}
    (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm (.selectionMerge merge selControl)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

/-! ### Copy bridge -/

/-- Copy preserves the term-register correspondence. -/
theorem symCopy_matchTerms {t : ITy} {s : SymRegs} {rf : Id → SymTerm}
    {r a : Id} {v : SymVal} {tm : SymTerm} (h : MatchTerms t s rf) (ha : s a = some v)
    (htm : v.simplify.toTerm t = some tm) :
    MatchTerms t (s.symCopy r a) (upd rf r tm) := by
  intro i vi tm' hi ht
  rw [SymRegs.symCopy_eq ha] at hi
  by_cases hir : i = r
  · subst hir
    rw [upd_same] at hi
    cases hi
    rw [upd_same]
    simp only [htm, Option.some.injEq] at ht
    exact ht
  · rw [upd_ne _ _ _ hir] at hi
    rw [upd_ne _ _ _ hir]
    exact h i vi tm' hi ht

theorem step_copy_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a : Id} {v : SymVal} {tm : SymTerm}
    (h : MatchTerms t st.regs rf) (ha : st.regs a = some v)
    (htm : v.simplify.toTerm t = some tm) :
    MatchTerms t (st.step sm (.copy ty r a)).1.regs (upd rf r tm) := by
  simpa [SymState.step, SymRegs.stepRegs] using symCopy_matchTerms h ha htm

theorem symCopy_matchTermsMap {t : ITy} {s : SymRegs} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {r a : Id} {v : SymVal} {tm : SymTerm} (h : MatchTermsMap t s rf) (ha : s a = some v)
    (htm : v.simplify.toTerm t = some tm) :
    MatchTermsMap t (s.symCopy r a) (rf.set (.bits t.width) r tm) := by
  intro i vi tm' hi ht
  rw [SymRegs.symCopy_eq ha] at hi
  by_cases hir : i = r
  · subst hir
    rw [upd_same] at hi
    cases hi
    rw [symRegs_get_set]
    simp only [htm, Option.some.injEq] at ht
    exact ht
  · rw [upd_ne _ _ _ hir] at hi
    rw [symRegs_get_set_ne hir]
    exact h i vi tm' hi ht

theorem step_copy_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id} {v : SymVal} {tm : SymTerm}
    (h : MatchTermsMap t st.regs rf) (ha : st.regs a = some v)
    (htm : v.simplify.toTerm t = some tm) :
    MatchTermsMap t (st.step sm (.copy ty r a)).1.regs
      (rf.set (.bits t.width) r tm) := by
  simpa [SymState.step, SymRegs.stepRegs] using symCopy_matchTermsMap h ha htm

theorem symNeg_matchTermsMap {t : ITy} {s : SymRegs} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {r a : Id} {wa : Nat} {ea : SymExpr}
    (h : MatchTermsMap t s rf) (ha : s a = some (.int wa ea)) :
    MatchTermsMap t (s.symNeg r a)
      (rf.set (.bits t.width) r
        (SymTerm.app2 (.ibin .sub t) (.const 0) (ea.simplify.toTerm t))) := by
  intro i vi tm hi ht
  rw [SymRegs.symNeg_eq ha] at hi
  by_cases hir : i = r
  · subst hir
    rw [upd_same] at hi
    cases hi
    simp only [SymVal.toTerm, Option.some.injEq] at ht
    rw [symRegs_get_set, ← ht]
    simp [SymExpr.toTerm]
  · rw [upd_ne _ _ _ hir] at hi
    rw [symRegs_get_set_ne hir]
    exact h i vi tm hi ht

theorem step_neg_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id} {wa : Nat} {ea : SymExpr}
    (h : MatchTermsMap t st.regs rf) (ha : st.regs a = some (.int wa ea)) :
    MatchTermsMap t (st.step sm (.ineg ty r a)).1.regs
      (rf.set (.bits t.width) r
        (SymTerm.app2 (.ibin .sub t) (.const 0) (ea.simplify.toTerm t))) := by
  simpa [SymState.step, SymRegs.stepRegs] using symNeg_matchTermsMap h ha

/-! ### Frame preservation for other step forms -/

/-- `OpUConvert` preserves term correspondence on registers other than the destination. -/
theorem step_uconvert_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.uconvert ty r a)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.uconvert ty r a)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symUConvert]
    cases hsa : (st.regs a).map SymVal.simplify with
    | none => simp
    | some val =>
      cases val <;> simp [upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- `OpSConvert` preserves term correspondence on registers other than the destination. -/
theorem step_sconvert_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.sconvert ty r a)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.sconvert ty r a)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symUConvert]
    cases hsa : (st.regs a).map SymVal.simplify with
    | none => simp
    | some val =>
      cases val <;> simp [upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- `OpSNegate` preserves term correspondence on registers other than the destination. -/
theorem step_neg_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.ineg ty r a)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.ineg ty r a)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symNeg]
    cases hsa : (st.regs a).map SymVal.simplify with
    | none => simp
    | some val =>
      cases val <;> simp [upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- `OpShiftLeftLogical` preserves term correspondence on non-destination registers. -/
theorem step_select_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r cond obj1 obj2 : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.select ty r cond obj1 obj2)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.select ty r cond obj1 obj2)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symSelect]
    cases hc : (st.regs cond).map SymVal.simplify <;> cases h1 : (st.regs obj1).map SymVal.simplify <;> cases h2 : (st.regs obj2).map SymVal.simplify <;>
      simp_all
    · rename_i vc v1 v2
      cases vc <;> cases v1 <;> cases v2 <;> simp_all [SymVal.merge]
      all_goals
        first
        | simp [upd_ne _ _ _ hne]
        | (split <;> simp [upd_ne _ _ _ hne])
  exact h i v tm (hsame ▸ hi) ht

theorem step_shl_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.shl ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.shl ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symShl]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb => cases va <;> cases vb <;> simp [upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

theorem step_select_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r cond obj1 obj2 : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.select ty r cond obj1 obj2)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.select ty r cond obj1 obj2)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symSelect]
    cases hc : (st.regs cond).map SymVal.simplify <;> cases h1 : (st.regs obj1).map SymVal.simplify <;> cases h2 : (st.regs obj2).map SymVal.simplify <;>
      simp_all
    · rename_i vc v1 v2
      cases vc <;> cases v1 <;> cases v2 <;> simp_all [SymVal.merge]
      all_goals
        first
        | simp [upd_ne _ _ _ hne]
        | (split <;> simp [upd_ne _ _ _ hne])
  exact h i v tm (hsame ▸ hi) ht

/-- `OpFAdd` preserves term correspondence on non-destination registers. -/
theorem step_fadd_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fbin .add ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fbin .add ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFAdd]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | vec els1 =>
          cases vb with
          | vec els2 =>
            cases hz : SymVal.zipFbinS .add els1 els2 <;> simp only [hz] <;>
              simp [upd_ne _ _ _ hne]
          | float w e => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | float w e =>
          cases vb with
          | vec els2 => simp
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | ptr sc e => cases vb <;> simp
        | int w e => cases vb <;> simp
  exact h i v tm (hsame ▸ hi) ht

/-- `OpFSub` preserves term correspondence on non-destination registers. -/
theorem step_fsub_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fbin .sub ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fbin .sub ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFSub]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | vec els1 =>
          cases vb with
          | vec els2 =>
            cases hz : SymVal.zipFbinS .sub els1 els2 <;> simp only [hz] <;>
              simp [upd_ne _ _ _ hne]
          | float w e => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | float w e =>
          cases vb with
          | vec els2 => simp
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | ptr sc e => cases vb <;> simp
        | int w e => cases vb <;> simp
  exact h i v tm (hsame ▸ hi) ht

/-- `OpFMul` preserves term correspondence on non-destination registers. -/
theorem step_fmul_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fbin .mul ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fbin .mul ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFMul]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | vec els1 =>
          cases vb with
          | vec els2 =>
            cases hz : SymVal.zipFbinS .mul els1 els2 <;> simp only [hz] <;>
              simp [upd_ne _ _ _ hne]
          | float w e => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | float w e =>
          cases vb with
          | vec els2 => simp
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | ptr sc e => cases vb <;> simp
        | int w e => cases vb <;> simp
  exact h i v tm (hsame ▸ hi) ht

/-- `OpFDiv` preserves term correspondence on non-destination registers. -/
theorem step_fdiv_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fbin .div ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fbin .div ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFDiv]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | vec els1 =>
          cases vb with
          | vec els2 =>
            cases hz : SymVal.zipFbinS .div els1 els2 <;> simp only [hz] <;>
              simp [upd_ne _ _ _ hne]
          | float w e => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | float w e =>
          cases vb with
          | vec els2 => simp
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | ptr sc e => cases vb <;> simp
        | int w e => cases vb <;> simp
  exact h i v tm (hsame ▸ hi) ht

/-- `OpFAdd` preserves real-SymRegs correspondence on non-destination registers. -/
theorem step_fadd_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fbin .add ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fbin .add ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFAdd]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | vec els1 =>
          cases vb with
          | vec els2 =>
            cases hz : SymVal.zipFbinS .add els1 els2 <;> simp only [hz] <;>
              simp [upd_ne _ _ _ hne]
          | float w e => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | float w e =>
          cases vb with
          | vec els2 => simp
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | ptr sc e => cases vb <;> simp
        | int w e => cases vb <;> simp
  exact h i v tm (hsame ▸ hi) ht

/-- `OpFSub` preserves real-SymRegs correspondence on non-destination registers. -/
theorem step_fsub_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fbin .sub ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fbin .sub ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFSub]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | vec els1 =>
          cases vb with
          | vec els2 =>
            cases hz : SymVal.zipFbinS .sub els1 els2 <;> simp only [hz] <;>
              simp [upd_ne _ _ _ hne]
          | float w e => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | float w e =>
          cases vb with
          | vec els2 => simp
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | ptr sc e => cases vb <;> simp
        | int w e => cases vb <;> simp
  exact h i v tm (hsame ▸ hi) ht

/-- `OpFMul` preserves real-SymRegs correspondence on non-destination registers. -/
theorem step_fmul_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fbin .mul ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fbin .mul ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFMul]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | vec els1 =>
          cases vb with
          | vec els2 =>
            cases hz : SymVal.zipFbinS .mul els1 els2 <;> simp only [hz] <;>
              simp [upd_ne _ _ _ hne]
          | float w e => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | float w e =>
          cases vb with
          | vec els2 => simp
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | ptr sc e => cases vb <;> simp
        | int w e => cases vb <;> simp
  exact h i v tm (hsame ▸ hi) ht

/-- `OpFDiv` preserves real-SymRegs correspondence on non-destination registers. -/
theorem step_fdiv_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fbin .div ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fbin .div ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFDiv]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | vec els1 =>
          cases vb with
          | vec els2 =>
            cases hz : SymVal.zipFbinS .div els1 els2 <;> simp only [hz] <;>
              simp [upd_ne _ _ _ hne]
          | float w e => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | float w e =>
          cases vb with
          | vec els2 => simp
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | ptr sc e => simp
          | int w e => simp
        | ptr sc e => cases vb <;> simp
        | int w e => cases vb <;> simp
  exact h i v tm (hsame ▸ hi) ht

/-- `OpShiftLeftLogical` preserves real-SymRegs correspondence on non-destination registers. -/
theorem step_shl_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.shl ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.shl ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symShl]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases hb : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb => cases va <;> cases vb <;> simp [upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- `OpUConvert` preserves real-SymRegs correspondence on non-destination registers. -/
theorem step_uconvert_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.uconvert ty r a)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.uconvert ty r a)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symUConvert]
    cases hsa : (st.regs a).map SymVal.simplify with
    | none => simp
    | some val => cases val <;> simp [upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- `OpSConvert` preserves real-SymRegs correspondence on non-destination registers. -/
theorem step_sconvert_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.sconvert ty r a)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.sconvert ty r a)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symUConvert]
    cases hsa : (st.regs a).map SymVal.simplify with
    | none => simp
    | some val => cases val <;> simp [upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- `OpSNegate` preserves real-SymRegs correspondence on non-destination registers. -/
theorem step_neg_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.ineg ty r a)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.ineg ty r a)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symNeg]
    cases hsa : (st.regs a).map SymVal.simplify with
    | none => simp
    | some val => cases val <;> simp [upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- `OpStore` does not change the register file, so term correspondence is preserved. -/
theorem step_store_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {p v : Id}
    (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm (.store p v)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_store_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {p v : Id}
    (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm (.store p v)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

/-- Barriers do not touch registers, so term correspondence is preserved. -/
theorem step_barrier_regs_eq (st : SymState) (sm : SMem) :
    (st.step sm .barrier).1.regs = st.regs := by
  simp [SymState.step, SymRegs.stepRegs]

theorem step_barrier_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm .barrier).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_controlBarrier_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {scope mem sem : Id} (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm (.controlBarrier scope mem sem)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_memoryBarrier_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {mem sem : Id} (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm (.memoryBarrier mem sem)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

/-- `OpAtom` does not change the symbolic register file in this model, so
term correspondence is preserved. -/
theorem step_atom_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {op : AtomOp} {ty r p scope sem v comp : Id}
    (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm (.atom op ty r p scope sem v comp)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_atom_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : AtomOp} {ty r p scope sem v comp : Id}
    (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm (.atom op ty r p scope sem v comp)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

/-- Path-carrying bridge: atom steps preserve term correspondence on every path outcome. -/
theorem stepPaths_atom_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : AtomOp} {ty r p scope sem v comp : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.atom op ty r p scope sem v comp) →
      MatchTermsMap t st'.regs rf := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  simpa [SymRegs.stepRegs] using h

/-- Path-carrying bridge: barrier preserves term correspondence on every path outcome. -/
theorem stepPaths_barrier_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm .barrier → MatchTermsMap t st'.regs rf := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  simpa [SymRegs.stepRegs] using h

/-- Path-carrying bridge: control barrier preserves term correspondence on every path outcome. -/
theorem stepPaths_controlBarrier_matchTermsMap {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs} {sm : SMem} {scope mem sem : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.controlBarrier scope mem sem) →
      MatchTermsMap t st'.regs rf := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  simpa [SymRegs.stepRegs] using h

/-- Path-carrying bridge: memory barrier preserves term correspondence on every path outcome. -/
theorem stepPaths_memoryBarrier_matchTermsMap {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs} {sm : SMem} {mem sem : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.memoryBarrier mem sem) →
      MatchTermsMap t st'.regs rf := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  simpa [SymRegs.stepRegs] using h

/-- Path-carrying bridge: return preserves term correspondence on every path outcome. -/
theorem stepPaths_return_matchTermsMap {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs} {sm : SMem}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm .return → MatchTermsMap t st'.regs rf := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  simpa [SymRegs.stepRegs] using h

/-- Path-carrying bridge: store preserves term correspondence on every path outcome
(store does not modify registers). -/
theorem stepPaths_store_matchTermsMap {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs} {sm : SMem} {p v : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.store p v) → MatchTermsMap t st'.regs rf := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  simpa [SymRegs.stepRegs] using h

/-- Path-carrying bridge: integer ibin preserves term correspondence on every path outcome. -/
theorem stepPaths_ibin_matchTermsMap {t : ITy} {st : SymState} {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hop : op = .add ∨ op = .sub ∨ op = .mul) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r' a b) →
      MatchTermsMap t st'.regs
        (r.set (.bits t.width) r'
          (SymTerm.app2 (.ibin (IOp.toIBin op) t)
            (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_ibin_matchTermsMap h ha hb hop

/-- Path-carrying bridge: bitwise ibin preserves term correspondence on every path outcome. -/
theorem stepPaths_ibin_bitwise_matchTermsMap {t : ITy} {st : SymState} {r : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {op : IOp} {ty r' a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (h : MatchTermsMap t st.regs r) (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hop : op = .and ∨ op = .or ∨ op = .xor) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r' a b) →
      MatchTermsMap t st'.regs
        (r.set (.bits t.width) r'
          (SymTerm.app2 (.ibin (IOp.toIBin op) t)
            (ea.simplify.toTerm t) (eb.simplify.toTerm t))) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_ibin_bitwise_matchTermsMap h ha hb hop

/-- Path-carrying bridge: copy preserves term correspondence on every path outcome. -/
theorem stepPaths_copy_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id} {v : SymVal} {tm : SymTerm}
    (h : MatchTermsMap t st.regs rf) (ha : st.regs a = some v)
    (htm : v.simplify.toTerm t = some tm) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.copy ty r a) →
      MatchTermsMap t st'.regs
        (rf.set (.bits t.width) r tm) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_copy_matchTermsMap h ha htm

/-- `OpReturn` does not change registers, so term correspondence is preserved. -/
theorem step_return_matchTerms {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} (h : MatchTerms t st.regs rf) :
    MatchTerms t (st.step sm .return).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_barrier_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm .barrier).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_controlBarrier_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {scope mem sem : Id} (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm (.controlBarrier scope mem sem)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_memoryBarrier_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {mem sem : Id} (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm (.memoryBarrier mem sem)).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h

theorem step_return_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} (h : MatchTermsMap t st.regs rf) :
    MatchTermsMap t (st.step sm .return).1.regs rf := by
  simpa [SymState.step, SymRegs.stepRegs] using h


/-- Path-carrying frame bridge for fadd (non-destination registers preserved). -/
theorem stepPaths_fadd_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .add ty r a b) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_fadd_matchTermsMap_frame h

/-- Path-carrying frame bridge for fsub (non-destination registers preserved). -/
theorem stepPaths_fsub_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .sub ty r a b) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_fsub_matchTermsMap_frame h

/-- Path-carrying frame bridge for fmul (non-destination registers preserved). -/
theorem stepPaths_fmul_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .mul ty r a b) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_fmul_matchTermsMap_frame h

/-- Path-carrying frame bridge for fdiv (non-destination registers preserved). -/
theorem stepPaths_fdiv_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .div ty r a b) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_fdiv_matchTermsMap_frame h

/-- `OpUDot`/`OpSDot` preserve term correspondence on non-destination
registers: the destination becomes an integer whose dot expression is not
claimed at the term level, so only the frame claim is made. -/
theorem step_idot_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a b : Id} {packed : Bool}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.udot ty r a b packed)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.udot ty r a b packed)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symIDot]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases ha2 : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | int w1 e1 => simp
        | float w1 e1 => simp
        | ptr sc a0 => simp
        | vec xs =>
          cases vb with
          | int w2 e2 => simp [upd_ne _ _ _ hne]
          | float w2 e2 => simp
          | ptr sc a0 => simp
          | vec ys =>
            cases hz : SymVal.zipIDotS false packed xs ys with
            | some v => simp [hz, upd_ne _ _ _ hne]
            | none => simp [hz]
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_idot_matchTerms_frame`. -/
theorem step_idot_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id} {packed : Bool}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.udot ty r a b packed)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.udot ty r a b packed)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symIDot]
    cases ha : (st.regs a).map SymVal.simplify with
    | none => simp
    | some va =>
      cases ha2 : (st.regs b).map SymVal.simplify with
      | none => simp
      | some vb =>
        cases va with
        | int w1 e1 => simp
        | float w1 e1 => simp
        | ptr sc a0 => simp
        | vec xs =>
          cases vb with
          | int w2 e2 => simp
          | float w2 e2 => simp
          | ptr sc a0 => simp
          | vec ys =>
            cases hz : SymVal.zipIDotS false packed xs ys with
            | some v => simp [hz, upd_ne _ _ _ hne]
            | none => simp [hz]
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `OpUDot`/`OpSDot`. -/
theorem stepPaths_idot_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id} {packed : Bool}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.udot ty r a b packed) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_idot_matchTermsMap_frame h


/-- `OpExtInst` preserves term correspondence on non-destination registers:
the destination becomes a float, which carries no PTX term, so only the
frame claim is made. -/
theorem step_fext_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r set arg : Id} {inst : Nat}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.extInst ty r set inst arg)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.extInst ty r set inst arg)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFExt]
    cases ha : (st.regs arg).map SymVal.simplify with
    | none => simp
    | some va =>
      cases va with
      | int w e => simp [upd_ne _ _ _ hne]
      | float w e => simp [upd_ne _ _ _ hne]
      | ptr sc a0 => simp
      | vec xs =>
        cases h2 : SymVal.mapFextS inst xs with
        | none => simp [h2]
        | some zs => simp [h2, upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_fext_matchTerms_frame`. -/
theorem step_fext_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r set arg : Id} {inst : Nat}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.extInst ty r set inst arg)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.extInst ty r set inst arg)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFExt]
    cases ha : (st.regs arg).map SymVal.simplify with
    | none => simp
    | some va =>
      cases va with
      | int w e => simp [upd_ne _ _ _ hne]
      | float w e => simp [upd_ne _ _ _ hne]
      | ptr sc a0 => simp
      | vec xs =>
        cases h2 : SymVal.mapFextS inst xs with
        | none => simp [h2]
        | some zs => simp [h2, upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `OpExtInst`. -/
theorem stepPaths_fext_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r set arg : Id} {inst : Nat}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.extInst ty r set inst arg) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_fext_matchTermsMap_frame h

/-- Frame bridge for `OpExtInst` `Clamp` (the destination becomes a float,
which carries no PTX term, so only the frame claim is made). -/
theorem step_fclamp_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r x lo hi : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fclamp ty r x lo hi)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hget ht
  have hsame : (st.step sm (.fclamp ty r x lo hi)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFClamp]
    cases h1 : (st.regs x).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases h2 : (st.regs lo).map SymVal.simplify with
      | none => simp
      | some v2 =>
        cases h3 : (st.regs hi).map SymVal.simplify with
        | none => simp
        | some v3 =>
          cases v1 with
          | int w e => simp
          | ptr sc a => simp
          | float w e =>
            cases v2 with
            | int w2 e2 => simp
            | ptr sc a1 => simp
            | vec ys => simp
            | float w2 e2 =>
              cases v3 with
              | int w3 e3 => simp
              | ptr sc a1 => simp
              | vec zs => simp
              | float w3 e3 => simp [upd_ne _ _ _ hne]
          | vec xs =>
            cases v2 with
            | int w2 e2 => simp
            | ptr sc a1 => simp
            | float w2 e2 => simp
            | vec ys =>
              cases v3 with
              | int w3 e3 => simp
              | ptr sc a1 => simp
              | float w3 e3 => simp
              | vec zs =>
                cases h4 : SymVal.mapFclampS xs ys zs with
                | none => simp [h4]
                | some qs => simp [h4, upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hget) ht

/-- Map variant of `step_fclamp_matchTerms_frame`. -/
theorem step_fclamp_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r x lo hi : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fclamp ty r x lo hi)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hget ht
  have hsame : (st.step sm (.fclamp ty r x lo hi)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFClamp]
    cases h1 : (st.regs x).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases h2 : (st.regs lo).map SymVal.simplify with
      | none => simp
      | some v2 =>
        cases h3 : (st.regs hi).map SymVal.simplify with
        | none => simp
        | some v3 =>
          cases v1 with
          | int w e => simp
          | ptr sc a => simp
          | float w e =>
            cases v2 with
            | int w2 e2 => simp
            | ptr sc a1 => simp
            | vec ys => simp
            | float w2 e2 =>
              cases v3 with
              | int w3 e3 => simp
              | ptr sc a1 => simp
              | vec zs => simp
              | float w3 e3 => simp [upd_ne _ _ _ hne]
          | vec xs =>
            cases v2 with
            | int w2 e2 => simp
            | ptr sc a1 => simp
            | float w2 e2 => simp
            | vec ys =>
              cases v3 with
              | int w3 e3 => simp
              | ptr sc a1 => simp
              | float w3 e3 => simp
              | vec zs =>
                cases h4 : SymVal.mapFclampS xs ys zs with
                | none => simp [h4]
                | some qs => simp [h4, upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hget) ht


/-- Frame bridge for `.fext2 inst ty r a b` (the destination carries no PTX term, so only
the frame claim is made). -/
theorem step_fext2_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {inst : Nat} {ty r a b : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fext2 inst ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fext2 inst ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFext2]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases h2 : (st.regs b).map SymVal.simplify with
      | none => simp
      | some v2 =>
        cases v1 with
        | float w e =>
          cases v2 with
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | int w2 e2 => simp
          | ptr sc a0 => simp
          | vec xs => simp
        | int w e => simp
        | ptr sc a0 => simp
        | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_fext2_matchTerms_frame`. -/
theorem step_fext2_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {inst : Nat} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fext2 inst ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fext2 inst ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFext2]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases h2 : (st.regs b).map SymVal.simplify with
      | none => simp
      | some v2 =>
        cases v1 with
        | float w e =>
          cases v2 with
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | int w2 e2 => simp
          | ptr sc a0 => simp
          | vec xs => simp
        | int w e => simp
        | ptr sc a0 => simp
        | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `.fext2 inst ty r a b`. -/
theorem stepPaths_fext2_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {inst : Nat} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fext2 inst ty r a b) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_fext2_matchTermsMap_frame h

/-- Frame bridge for `.ffma ty r x y z` (the destination carries no PTX term, so only
the frame claim is made). -/
theorem step_ffma_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r x y z : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.ffma ty r x y z)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.ffma ty r x y z)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFFma]
    cases h1 : (st.regs x).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases h2 : (st.regs y).map SymVal.simplify with
      | none => simp
      | some v2 =>
        cases h3 : (st.regs z).map SymVal.simplify with
        | none => simp
        | some v3 =>
          cases v1 with
          | float w e =>
            cases v2 with
            | int w2 e2 => simp
            | ptr sc a0 => simp
            | vec xs => simp
            | float w2 e2 =>
              cases v3 with
              | int w3 e3 => simp
              | ptr sc a0 => simp
              | vec xs3 => simp
              | float w3 e3 => simp [upd_ne _ _ _ hne]
          | int w e => simp
          | ptr sc a0 => simp
          | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_ffma_matchTerms_frame`. -/
theorem step_ffma_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r x y z : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.ffma ty r x y z)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.ffma ty r x y z)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFFma]
    cases h1 : (st.regs x).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases h2 : (st.regs y).map SymVal.simplify with
      | none => simp
      | some v2 =>
        cases h3 : (st.regs z).map SymVal.simplify with
        | none => simp
        | some v3 =>
          cases v1 with
          | float w e =>
            cases v2 with
            | int w2 e2 => simp
            | ptr sc a0 => simp
            | vec xs => simp
            | float w2 e2 =>
              cases v3 with
              | int w3 e3 => simp
              | ptr sc a0 => simp
              | vec xs3 => simp
              | float w3 e3 => simp [upd_ne _ _ _ hne]
          | int w e => simp
          | ptr sc a0 => simp
          | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `.ffma ty r x y z`. -/
theorem stepPaths_ffma_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r x y z : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ffma ty r x y z) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_ffma_matchTermsMap_frame h

/-- Frame bridge for `.iumin ty r a b` (the destination carries no PTX term, so only
the frame claim is made). -/
theorem step_iumin_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.iumin ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.iumin ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symIUmin]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases h2 : (st.regs b).map SymVal.simplify with
      | none => simp
      | some v2 =>
        cases v1 with
        | int w e =>
          cases v2 with
          | int w2 e2 => simp [upd_ne _ _ _ hne]
          | float w2 e2 => simp
          | ptr sc a0 => simp
          | vec xs => simp
        | float w e => simp
        | ptr sc a0 => simp
        | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_iumin_matchTerms_frame`. -/
theorem step_iumin_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.iumin ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.iumin ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symIUmin]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases h2 : (st.regs b).map SymVal.simplify with
      | none => simp
      | some v2 =>
        cases v1 with
        | int w e =>
          cases v2 with
          | int w2 e2 => simp [upd_ne _ _ _ hne]
          | float w2 e2 => simp
          | ptr sc a0 => simp
          | vec xs => simp
        | float w e => simp
        | ptr sc a0 => simp
        | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `.iumin ty r a b`. -/
theorem stepPaths_iumin_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.iumin ty r a b) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_iumin_matchTermsMap_frame h
/-- Path-carrying frame bridge for `OpExtInst` `Clamp`. -/
theorem stepPaths_fclamp_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r x lo hi : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fclamp ty r x lo hi) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_fclamp_matchTermsMap_frame h
/-- Frame bridge for `.fconvert ty r a wd` (the destination becomes a value with no PTX
term, so only the frame claim is made). -/
theorem step_fconvert_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a : Id} {wd : Nat}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fconvert ty r a wd)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fconvert ty r a wd)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFCvt]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases v1 with
      | int w e => simp [upd_ne _ _ _ hne]
      | float w e => simp [upd_ne _ _ _ hne]
      | ptr sc a0 => simp
      | vec xs =>
        cases h2 : SymVal.mapFCvtS .f2f wd xs with
        | none => simp [h2]
        | some zs => simp [h2, upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_fconvert_matchTerms_frame`. -/
theorem step_fconvert_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id} {wd : Nat}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fconvert ty r a wd)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fconvert ty r a wd)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFCvt]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases v1 with
      | int w e => simp [upd_ne _ _ _ hne]
      | float w e => simp [upd_ne _ _ _ hne]
      | ptr sc a0 => simp
      | vec xs =>
        cases h2 : SymVal.mapFCvtS .f2f wd xs with
        | none => simp [h2]
        | some zs => simp [h2, upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `.fconvert ty r a wd`. -/
theorem stepPaths_fconvert_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id} {wd : Nat}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fconvert ty r a wd) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_fconvert_matchTermsMap_frame h

/-- Frame bridge for `.ufconvert ty r a wd` (the destination becomes a value with no PTX
term, so only the frame claim is made). -/
theorem step_ufconvert_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a : Id} {wd : Nat}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.ufconvert ty r a wd)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.ufconvert ty r a wd)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFCvt]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases v1 with
      | int w e => simp [upd_ne _ _ _ hne]
      | float w e => simp [upd_ne _ _ _ hne]
      | ptr sc a0 => simp
      | vec xs =>
        cases h2 : SymVal.mapFCvtS .u2f wd xs with
        | none => simp [h2]
        | some zs => simp [h2, upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_ufconvert_matchTerms_frame`. -/
theorem step_ufconvert_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id} {wd : Nat}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.ufconvert ty r a wd)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.ufconvert ty r a wd)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFCvt]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases v1 with
      | int w e => simp [upd_ne _ _ _ hne]
      | float w e => simp [upd_ne _ _ _ hne]
      | ptr sc a0 => simp
      | vec xs =>
        cases h2 : SymVal.mapFCvtS .u2f wd xs with
        | none => simp [h2]
        | some zs => simp [h2, upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `.ufconvert ty r a wd`. -/
theorem stepPaths_ufconvert_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id} {wd : Nat}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ufconvert ty r a wd) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_ufconvert_matchTermsMap_frame h

/-- Frame bridge for `.sfconvert ty r a wd` (the destination becomes a value with no PTX
term, so only the frame claim is made). -/
theorem step_sfconvert_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a : Id} {wd : Nat}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.sfconvert ty r a wd)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.sfconvert ty r a wd)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFCvt]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases v1 with
      | int w e => simp [upd_ne _ _ _ hne]
      | float w e => simp [upd_ne _ _ _ hne]
      | ptr sc a0 => simp
      | vec xs =>
        cases h2 : SymVal.mapFCvtS .s2f wd xs with
        | none => simp [h2]
        | some zs => simp [h2, upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_sfconvert_matchTerms_frame`. -/
theorem step_sfconvert_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id} {wd : Nat}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.sfconvert ty r a wd)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.sfconvert ty r a wd)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFCvt]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases v1 with
      | int w e => simp [upd_ne _ _ _ hne]
      | float w e => simp [upd_ne _ _ _ hne]
      | ptr sc a0 => simp
      | vec xs =>
        cases h2 : SymVal.mapFCvtS .s2f wd xs with
        | none => simp [h2]
        | some zs => simp [h2, upd_ne _ _ _ hne]
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `.sfconvert ty r a wd`. -/
theorem stepPaths_sfconvert_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id} {wd : Nat}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.sfconvert ty r a wd) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_sfconvert_matchTermsMap_frame h

/-- Frame bridge for `.fcmp cmp ty r a b` (the destination becomes a value with no PTX
term, so only the frame claim is made). -/
theorem step_fcmp_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {cmp : FCmp} {ty r a b : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fcmp cmp ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fcmp cmp ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFCmp]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases h2 : (st.regs b).map SymVal.simplify with
      | none => simp
      | some v2 =>
        cases v1 with
        | float w e =>
          cases v2 with
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | int w2 e2 => simp
          | ptr sc a0 => simp
          | vec xs => simp
        | int w e => simp
        | ptr sc a0 => simp
        | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_fcmp_matchTerms_frame`. -/
theorem step_fcmp_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {cmp : FCmp} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fcmp cmp ty r a b)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fcmp cmp ty r a b)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFCmp]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases h2 : (st.regs b).map SymVal.simplify with
      | none => simp
      | some v2 =>
        cases v1 with
        | float w e =>
          cases v2 with
          | float w2 e2 => simp [upd_ne _ _ _ hne]
          | int w2 e2 => simp
          | ptr sc a0 => simp
          | vec xs => simp
        | int w e => simp
        | ptr sc a0 => simp
        | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `.fcmp cmp ty r a b`. -/
theorem stepPaths_fcmp_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {cmp : FCmp} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fcmp cmp ty r a b) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_fcmp_matchTermsMap_frame h

/-- Frame bridge for `.fneg ty r a` (the destination becomes a value with no PTX
term, so only the frame claim is made). -/
theorem step_fneg_matchTerms_frame {t : ITy} {st : SymState} {rf : Id → SymTerm}
    {sm : SMem} {ty r a : Id}
    (h : MatchTerms t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fneg ty r a)).1.regs i = some v →
      v.toTerm t = some tm → rf i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fneg ty r a)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFNeg]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases v1 with
      | float w e => simp [upd_ne _ _ _ hne]
      | int w e => simp
      | ptr sc a0 => simp
      | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Map variant of `step_fneg_matchTerms_frame`. -/
theorem step_fneg_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ i v tm, i ≠ r → (st.step sm (.fneg ty r a)).1.regs i = some v →
      v.toTerm t = some tm → rf.get (.bits t.width) i = tm := by
  intro i v tm hne hi ht
  have hsame : (st.step sm (.fneg ty r a)).1.regs i = st.regs i := by
    simp only [SymState.step, SymRegs.stepRegs, SymRegs.symFNeg]
    cases h1 : (st.regs a).map SymVal.simplify with
    | none => simp
    | some v1 =>
      cases v1 with
      | float w e => simp [upd_ne _ _ _ hne]
      | int w e => simp
      | ptr sc a0 => simp
      | vec xs => simp
  exact h i v tm (hsame ▸ hi) ht

/-- Path-carrying frame bridge for `.fneg ty r a`. -/
theorem stepPaths_fneg_matchTermsMap_frame {t : ITy} {st : SymState}
    {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fneg ty r a) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_fneg_matchTermsMap_frame h



/-- Path-carrying frame bridge for uconvert (non-destination registers preserved). -/
theorem stepPaths_uconvert_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.uconvert ty r a) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_uconvert_matchTermsMap_frame h

/-- Path-carrying frame bridge for sconvert (non-destination registers preserved). -/
theorem stepPaths_sconvert_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.sconvert ty r a) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_sconvert_matchTermsMap_frame h

/-- Path-carrying frame bridge for ineg (non-destination registers preserved). -/
theorem stepPaths_neg_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ineg ty r a) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_neg_matchTermsMap_frame h

/-- Path-carrying frame bridge for shl (non-destination registers preserved). -/
theorem stepPaths_shl_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a b : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.shl ty r a b) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_shl_matchTermsMap_frame h

/-- Path-carrying frame bridge for select (non-destination registers preserved). -/
theorem stepPaths_select_matchTermsMap_frame {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r cond obj1 obj2 : Id}
    (h : MatchTermsMap t st.regs rf) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.select ty r cond obj1 obj2) →
      ∀ i v tm, i ≠ r → st'.regs i = some v → v.toTerm t = some tm →
        rf.get (.bits t.width) i = tm := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_select_matchTermsMap_frame h

/-- Path-carrying bridge: integer neg preserves term correspondence on every path outcome. -/
theorem stepPaths_neg_matchTermsMap {t : ITy} {st : SymState} {rf : _root_.PtxSem.Symbolic.SymRegs}
    {sm : SMem} {ty r a : Id} {wa : Nat} {ea : SymExpr}
    (h : MatchTermsMap t st.regs rf) (ha : st.regs a = some (.int wa ea)) :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ineg ty r a) →
      MatchTermsMap t st'.regs
        (rf.set (.bits t.width) r
          (SymTerm.app2 (.ibin .sub t) (.const 0) (ea.simplify.toTerm t))) := by
  intro st' sm' hmem
  simp [SymState.stepPaths, SymState.step] at hmem
  rcases hmem with ⟨rfl, rfl⟩
  exact step_neg_matchTermsMap h ha
/-- Semantic commuting bridge (eval-level): for supported expressions,
`simplify` preserves the meaning of the bridged `SymTerm` (same evaluation
under the same environment). This is the semantic counterpart to the
structural bridge, which targets simplified terms. -/
theorem SymExpr.toTerm_simplify_eval {σ : Nat → Int} {env : Var → Option Int}
    {t : ITy} (hbasic : t.basic = .u)
    (hσ : ∀ x, env (.param x t.width) = some (σ x % 2 ^ t.width.bits))
    {e : SymExpr} (hs : e.Supported t.width.bits = true) :
    (e.simplify.toTerm t).eval env = (e.toTerm t).eval env := by
  rw [SymExpr.toTerm_eval hbasic hσ (e := e.simplify) (SymExpr.simplify_supported e hs)]
  rw [SymExpr.toTerm_eval hbasic hσ (e := e) hs]
  rw [SymExpr.eval_simplify]


/-- Original-rf-shaped semantic recovery for simplified ibin bridge terms:
the simplified-operand term evaluates the same as the original-rf-shaped term. -/
theorem ibin_simplified_term_sem_eq_original {σ : Nat → Int} {env : Var → Option Int}
    {t : ITy} (hbasic : t.basic = .u)
    (hσ : ∀ x, env (.param x t.width) = some (σ x % 2 ^ t.width.bits))
    {op : IOp} {ea eb : SymExpr}
    (hsa : ea.Supported t.width.bits = true) (hsb : eb.Supported t.width.bits = true) :
    (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t) (eb.simplify.toTerm t)).eval env =
    (SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.toTerm t) (eb.toTerm t)).eval env := by
  simp only [SymTerm.eval]
  rw [SymExpr.toTerm_simplify_eval hbasic hσ hsa, SymExpr.toTerm_simplify_eval hbasic hσ hsb]

/-- Original-rf-shaped semantic recovery for simplified neg bridge terms. -/
theorem neg_simplified_term_sem_eq_original {σ : Nat → Int} {env : Var → Option Int}
    {t : ITy} (hbasic : t.basic = .u)
    (hσ : ∀ x, env (.param x t.width) = some (σ x % 2 ^ t.width.bits))
    {ea : SymExpr} (hsa : ea.Supported t.width.bits = true) :
    (SymTerm.app2 (.ibin .sub t) (.const 0) (ea.simplify.toTerm t)).eval env =
    (SymTerm.app2 (.ibin .sub t) (.const 0) (ea.toTerm t)).eval env := by
  simp only [SymTerm.eval]
  rw [SymExpr.toTerm_simplify_eval hbasic hσ hsa]

/-- Original-rf-shaped structural recovery for simplified copy bridge term (int). -/
theorem copy_simplified_term_sem_eq_original {σ : Nat → Int} {env : Var → Option Int}
    {t : ITy} (hbasic : t.basic = .u)
    (hσ : ∀ x, env (.param x t.width) = some (σ x % 2 ^ t.width.bits))
    {w : Nat} {e : SymExpr} (hs : e.Supported t.width.bits = true) :
    ((SymVal.int w e.simplify).toTerm t).map (·.eval env) =
    ((SymVal.int w e).toTerm t).map (·.eval env) := by
  simp [SymVal.toTerm, SymExpr.toTerm_simplify_eval hbasic hσ hs]

/-- Bottom-up constant folding of `ibin add/sub/mulLo` frames with constant
operands — the term-level mirror of `SymExpr.simplify`'s
foldAdd/foldSub/foldMul (which fold exactly when both operands are
constants). Every other application passes through with folded operands,
mirroring the structure-preserving cases of `SymExpr.simplify`; leaves
pass through unchanged. -/
def SymTerm.simplifyFold : SymTerm → SymTerm
  | .app2 (.ibin .add t) a b =>
    match simplifyFold a, simplifyFold b with
    | .const x, .const y => .const ((x + y) % 2 ^ t.width.bits)
    | a', b' => .app2 (.ibin .add t) a' b'
  | .app2 (.ibin .sub t) a b =>
    match simplifyFold a, simplifyFold b with
    | .const x, .const y => .const ((x - y) % 2 ^ t.width.bits)
    | a', b' => .app2 (.ibin .sub t) a' b'
  | .app2 (.ibin .mulLo t) a b =>
    match simplifyFold a, simplifyFold b with
    | .const x, .const y => .const ((x * y) % 2 ^ t.width.bits)
    | a', b' => .app2 (.ibin .mulLo t) a' b'
  | .app1 f a => .app1 f (simplifyFold a)
  | .app2 f a b => .app2 f (simplifyFold a) (simplifyFold b)
  | .app3 f a b c => .app3 f (simplifyFold a) (simplifyFold b) (simplifyFold c)
  | a => a

/-- **Commuting structure equality**: `toTerm` commutes with `simplify` and
`simplifyFold` — for every expression (supported or not), the term of the
simplified expression is the `simplifyFold` of the term of the expression.
This is the structural counterpart of the eval-level
`SymExpr.toTerm_simplify_eval` and the missing commuting
`toTerm`-structure equality of the simplification bridge. -/
theorem SymExpr.toTerm_simplifyFold (t : ITy) : ∀ e : SymExpr,
    e.simplify.toTerm t = SymTerm.simplifyFold (e.toTerm t)
  | .const z => rfl
  | .var x => rfl
  | .add a b => by
    have ihA : a.simplify.toTerm t = SymTerm.simplifyFold (a.toTerm t) :=
      toTerm_simplifyFold t a
    have ihB : b.simplify.toTerm t = SymTerm.simplifyFold (b.toTerm t) :=
      toTerm_simplifyFold t b
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [← ihA, ← ihB]
    clear ihA ihB
    cases ha : a.simplify <;> cases hb : b.simplify <;>
      simp only [SymExpr.foldAdd, SymExpr.toTerm, emod_add]
  | .sub a b => by
    have ihA : a.simplify.toTerm t = SymTerm.simplifyFold (a.toTerm t) :=
      toTerm_simplifyFold t a
    have ihB : b.simplify.toTerm t = SymTerm.simplifyFold (b.toTerm t) :=
      toTerm_simplifyFold t b
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [← ihA, ← ihB]
    clear ihA ihB
    cases ha : a.simplify <;> cases hb : b.simplify <;>
      simp only [SymExpr.foldSub, SymExpr.toTerm, emod_sub]
  | .mul a b => by
    have ihA : a.simplify.toTerm t = SymTerm.simplifyFold (a.toTerm t) :=
      toTerm_simplifyFold t a
    have ihB : b.simplify.toTerm t = SymTerm.simplifyFold (b.toTerm t) :=
      toTerm_simplifyFold t b
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [← ihA, ← ihB]
    clear ihA ihB
    cases ha : a.simplify <;> cases hb : b.simplify <;>
      simp only [SymExpr.foldMul, SymExpr.toTerm, emod_mul]
  | .band w a b => by
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [toTerm_simplifyFold t a, toTerm_simplifyFold t b]
  | .bor w a b => by
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [toTerm_simplifyFold t a, toTerm_simplifyFold t b]
  | .bxor w a b => by
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [toTerm_simplifyFold t a, toTerm_simplifyFold t b]
  | .ite c d e => rfl
  | .fadd w a b => rfl
  | .fdiv w a b => rfl
  | .fsub w a b => rfl
  | .fmul w a b => rfl
  | .fext w inst a => rfl
  | .fclamp w x lo hi => rfl
  | .fext2 w inst a b => rfl
  | .ffma w a b c => rfl
  | .iumin w a b => rfl
  | .cvtF kind ws wd a => rfl
  | .fcmp c w a b => rfl
  | .fneg w a => rfl
  | .shl a b => by
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [toTerm_simplifyFold t a, toTerm_simplifyFold t b]
  | .emod a w => rfl
  | .shr _ a b => by
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [toTerm_simplifyFold t a, toTerm_simplifyFold t b]
  | .icmp _ _ a b => by
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [toTerm_simplifyFold t a, toTerm_simplifyFold t b]
  | .idiv _ _ a b => by
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [toTerm_simplifyFold t a, toTerm_simplifyFold t b]
  | .imod _ _ a b => by
    simp only [SymExpr.simplify, SymExpr.toTerm, SymTerm.simplifyFold]
    rw [toTerm_simplifyFold t a, toTerm_simplifyFold t b]

/-- Original-rf-shaped structural recovery for simplified ibin bridge
terms: the refactored bridge term is the original-rf-shaped bridge frame
(`app2` of the PTX ibin operation) with `simplifyFold` applied to its
operand leaves — the structural counterpart of
`ibin_simplified_term_sem_eq_original`. -/
theorem ibin_simplified_term_struct_original {t : ITy} {op : IOp}
    {ea eb : SymExpr} :
    SymTerm.app2 (.ibin (IOp.toIBin op) t) (ea.simplify.toTerm t)
        (eb.simplify.toTerm t)
      = SymTerm.app2 (.ibin (IOp.toIBin op) t)
          (SymTerm.simplifyFold (ea.toTerm t))
          (SymTerm.simplifyFold (eb.toTerm t)) := by
  rw [← SymExpr.toTerm_simplifyFold, ← SymExpr.toTerm_simplifyFold]

/-- Original-rf-shaped structural recovery for simplified neg bridge
terms. -/
theorem neg_simplified_term_struct_original {t : ITy} {ea : SymExpr} :
    SymTerm.app2 (.ibin .sub t) (.const 0) (ea.simplify.toTerm t)
      = SymTerm.app2 (.ibin .sub t) (.const 0)
          (SymTerm.simplifyFold (ea.toTerm t)) := by
  rw [← SymExpr.toTerm_simplifyFold]

/-- Original-rf-shaped structural recovery for simplified copy bridge
term (int). -/
theorem copy_simplified_term_struct_original {t : ITy} {w : Nat}
    {e : SymExpr} :
    ((SymVal.int w e.simplify).toTerm t)
      = ((SymVal.int w e).toTerm t).map SymTerm.simplifyFold := by
  simp only [SymVal.toTerm, Option.map_some]
  rw [← SymExpr.toTerm_simplifyFold]

end PtxSem.Spirv

