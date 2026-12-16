module

public import PtxSem.Spirv.Symbolic

@[expose] public section

/-! # A first-class symbolic-array theory for the SPIR-V subset

`SMem` (in `Symbolic.lean`) models memory as a newest-first list of writes with
*syntactic* symbolic addresses: a load matches a write when the address
expressions are syntactically equal. That is enough for the step-soundness
theorems, but it hides the array structure of memory and makes aliasing
reasoning ad hoc.

This module adds the array layer on top:

* `SArray` — a first-class symbolic array: per storage class, a map from
  concrete addresses to optional symbolic values, with `empty`/`write`/`read`
  and the usual select/store laws (`read_write_same`, `read_write_diff`,
  `write_comm`, frame lemmas).
* Two equivalence notions:
  * `SArray.Equiv` — pointwise equality of arrays;
  * `SArray.EqUnder` — equality under a path condition, for arrays that depend
    on the valuation (`(Nat → Int) → SArray`): two valuation-dependent arrays
    are equivalent under `p` when they agree for every valuation satisfying
    `p`.
* Aliasing rules: `SMem.concrete_store_alias` (writes at semantically equal
  addresses produce the same concrete memory) and its path-conditioned form
  `SMem.concrete_store_alias_under_path`; `SArray.EqUnder.write_alias`
  (writes at condition-equal addresses preserve equivalence).
* The bridge to `SMem`, in two views:
  * `SMem.toArray` — the concrete-address view: `toArray σ sm sc a` is the
    symbolic value of the newest write whose address *evaluates* to `a`.
    `SMem.toArray_concrete` proves this view is exactly `SMem.concrete σ sm`
    up to `SymVal.concrete`, and `MatchMem.toArray_eq` ties it to the concrete
    configuration's memory.
  * `SMem.symView` — the syntactic-address view: `symView sm sc e` is
    `SMem.load sc e sm`. `SMem.Equiv` equates write lists by their load
    functions.

The two views are deliberately *orthogonal*: `symView` distinguishes syntactic
address expressions, `toArray`/`SMem.concrete` identify addresses that evaluate
equal. The aliasing rules above are exactly the bridge between them.

Per-instruction soundness of symbolic execution through `Match`/`MatchWith`
already lives in `Symbolic.lean` (`step_*_sound`, `stepPaths_*_sound`); this
module supplies the array structure those theorems reason through. -/

namespace PtxSem.Spirv

/-! ### The array model -/

/-- A first-class symbolic array: per storage class, a map from concrete
addresses to optional symbolic values (`none`: nothing stored there). -/
abbrev SArray : Type := StorageClass → Nat → Option SymVal

namespace SArray

/-- The empty array. -/
def empty : SArray := fun _ _ => none

/-- Write a value at (`sc`, `a`). -/
def write (A : SArray) (sc : StorageClass) (a : Nat) (v : SymVal) : SArray :=
  fun sc' a' => if sc' = sc ∧ a' = a then some v else A sc' a'

/-- Read the value at (`sc`, `a`). -/
def read (A : SArray) (sc : StorageClass) (a : Nat) : Option SymVal := A sc a

theorem read_apply (A : SArray) (sc : StorageClass) (a : Nat) : read A sc a = A sc a := rfl

theorem read_empty (sc : StorageClass) (a : Nat) : read empty sc a = none := rfl

theorem read_write (A : SArray) (sc a sc' : StorageClass) (a' : Nat) (v : SymVal) :
    read (write A sc a v) sc' a' =
      if sc' = sc ∧ a' = a then some v else read A sc' a' := by
  simp [read, write]

theorem read_write_same (A : SArray) (sc : StorageClass) (a : Nat) (v : SymVal) :
    read (write A sc a v) sc a = some v := by
  simp [read_write]

theorem read_write_diff_sc (A : SArray) {sc sc' : StorageClass} (a a' : Nat) (v : SymVal)
    (h : sc' ≠ sc) : read (write A sc a v) sc' a' = read A sc' a' := by
  simp [read_write, h]

theorem read_write_diff_addr (A : SArray) (sc : StorageClass) {a a' : Nat} (v : SymVal)
    (h : a' ≠ a) : read (write A sc a v) sc a' = read A sc a' := by
  simp [read_write, h]

/-- Frame: a write leaves every other cell alone. -/
theorem read_frame (A : SArray) (sc : StorageClass) (a : Nat) (v : SymVal)
    {sc' : StorageClass} {a' : Nat} (h : ¬ (sc' = sc ∧ a' = a)) :
    read (write A sc a v) sc' a' = read A sc' a' := by
  simp [read_write, h]

theorem write_write_same (A : SArray) (sc : StorageClass) (a : Nat) (v1 v2 : SymVal) :
    write (write A sc a v1) sc a v2 = write A sc a v2 := by
  funext sc' a'
  by_cases h : sc' = sc ∧ a' = a
  · simp only [write, if_pos h]
  · simp only [write, if_neg h]

/-- Writes at distinct cells commute. -/
theorem write_comm (A : SArray) (sc a sc' : StorageClass) (a' : Nat)
    (v1 v2 : SymVal) (h : ¬ (sc' = sc ∧ a' = a)) :
    write (write A sc a v1) sc' a' v2 = write (write A sc' a' v2) sc a v1 := by
  funext s'' a''
  by_cases h1 : s'' = sc' ∧ a'' = a'
  · by_cases h2 : s'' = sc ∧ a'' = a
    · exact absurd (⟨h1.1.symm.trans h2.1, h1.2.symm.trans h2.2⟩) h
    · simp only [write, if_pos h1, if_neg h2]
  · by_cases h2 : s'' = sc' ∧ a'' = a'
    · simp only [write, if_neg h1, if_pos h2]
    · simp only [write, if_neg h1, if_neg h2]

end SArray

/-! ### Array equivalences -/

namespace SArray

/-- Pointwise equality of arrays. -/
def Equiv (A B : SArray) : Prop := ∀ sc a, A sc a = B sc a

theorem Equiv.refl (A : SArray) : Equiv A A := fun _ _ => rfl

theorem Equiv.symm {A B : SArray} (h : Equiv A B) : Equiv B A := fun sc a => (h sc a).symm

theorem Equiv.trans {A B C : SArray} (h1 : Equiv A B) (h2 : Equiv B C) : Equiv A C :=
  fun sc a => (h1 sc a).trans (h2 sc a)

theorem Equiv.write_congr {A B : SArray} (h : Equiv A B) (sc : StorageClass) (a : Nat)
    (v : SymVal) : Equiv (SArray.write A sc a v) (SArray.write B sc a v) :=
  fun sc' a' => by simp [SArray.write, h]

theorem Equiv.read_congr {A B : SArray} (h : Equiv A B) (sc : StorageClass) (a : Nat) :
    SArray.read A sc a = SArray.read B sc a := h sc a

theorem ext {A B : SArray} (h : ∀ sc a, A sc a = B sc a) : A = B :=
  funext fun _ => funext fun _ => h _ _

/-- Equivalence under a path condition, for arrays that depend on the valuation:
`f` and `g` agree for every valuation satisfying `p`. -/
def EqUnder (p : PathCond) (f g : (Nat → Int) → SArray) : Prop :=
  ∀ σ, Holds σ p → f σ = g σ

theorem EqUnder.refl (p : PathCond) (f : (Nat → Int) → SArray) : EqUnder p f f := fun _ _ => rfl

theorem EqUnder.symm {p : PathCond} {f g : (Nat → Int) → SArray} (h : EqUnder p f g) :
    EqUnder p g f := fun σ hp => (h σ hp).symm

theorem EqUnder.trans {p : PathCond} {f g h : (Nat → Int) → SArray}
    (h1 : EqUnder p f g) (h2 : EqUnder p g h) : EqUnder p f h :=
  fun σ hp => (h1 σ hp).trans (h2 σ hp)

theorem EqUnder.write_congr {p : PathCond} {f g : (Nat → Int) → SArray}
    (h : EqUnder p f g) (sc : StorageClass) (a : Nat) (v : SymVal) :
    EqUnder p (fun σ => SArray.write (f σ) sc a v) (fun σ => SArray.write (g σ) sc a v) :=
  fun σ hp => by rw [h σ hp]

/-- **Aliasing rule.** Writes at addresses the path condition forces equal
preserve equivalence under that condition. -/
theorem EqUnder.write_alias {p : PathCond} {f g : (Nat → Int) → SArray}
    (h : EqUnder p f g) {a1 a2 : (Nat → Int) → Nat}
    (ha : ∀ σ, Holds σ p → a1 σ = a2 σ) (sc : StorageClass) (v : SymVal) :
    EqUnder p (fun σ => SArray.write (f σ) sc (a1 σ) v)
      (fun σ => SArray.write (g σ) sc (a2 σ) v) := by
  intro σ hp
  have hf : f σ = g σ := h σ hp
  have ha' : a1 σ = a2 σ := ha σ hp
  funext sc' a'
  simp only [SArray.write]
  by_cases hc1 : sc' = sc ∧ a' = a1 σ
  · by_cases hc2 : sc' = sc ∧ a' = a2 σ
    · simp [hc1, hc2]
    · exact absurd (⟨hc1.1, hc1.2.trans ha'⟩ : sc' = sc ∧ a' = a2 σ) hc2
  · by_cases hc2 : sc' = sc ∧ a' = a2 σ
    · exact absurd (⟨hc2.1, hc2.2.trans ha'.symm⟩ : sc' = sc ∧ a' = a1 σ) hc1
    · simp [hc1, hc2]
      rw [hf]

/-- Writes at semantically equal addresses (under `σ`) produce pointwise-equal
arrays. -/
theorem write_alias_addr {σ : Nat → Int} {e1 e2 : SymExpr}
    (h : (e1.eval σ).toNat = (e2.eval σ).toNat) (A : SArray) (sc : StorageClass) (v : SymVal) :
    Equiv (SArray.write A sc (e1.eval σ).toNat v) (SArray.write A sc (e2.eval σ).toNat v) := by
  funext sc' a'
  simp [SArray.write, h]

end SArray

/-! ### The bridge to `SMem` -/

/-- The concrete-address view of a symbolic write list: the symbolic value of
the newest write whose address evaluates to the read's address. -/
def SMem.toArray (σ : Nat → Int) : SMem → SArray
  | [] => SArray.empty
  | (sc', e', v') :: rest => SArray.write (SMem.toArray σ rest) sc' (e'.eval σ).toNat v'

@[simp] theorem SMem.toArray_nil (σ : Nat → Int) : SMem.toArray σ [] = SArray.empty := rfl

theorem SMem.toArray_cons (σ : Nat → Int) (sc : StorageClass) (e : SymExpr) (v : SymVal)
    (rest : SMem) :
    SMem.toArray σ ((sc, e, v) :: rest) =
      SArray.write (SMem.toArray σ rest) sc (e.eval σ).toNat v := rfl

theorem SMem.toArray_store (σ : Nat → Int) (sm : SMem) (sc : StorageClass) (e : SymExpr)
    (v : SymVal) (sc' : StorageClass) (a : Nat) :
    SMem.toArray σ (SMem.store sm sc e v) sc' a =
      if sc' = sc ∧ a = (e.eval σ).toNat then some v else SMem.toArray σ sm sc' a := by
  simp [SMem.store, SMem.toArray, SArray.write]

/-- The concrete-address view of a write list is exactly the concrete memory the
write list stands for, up to `SymVal.concrete`. -/
theorem SMem.toArray_concrete (σ : Nat → Int) :
    ∀ sm : SMem, ∀ sc a,
      SMem.concrete σ sm sc a = Option.map (SymVal.concrete σ) (SMem.toArray σ sm sc a) := by
  intro sm
  induction sm with
  | nil => simp [SMem.concrete, SMem.toArray]
  | cons hd tl ih =>
    obtain ⟨sc', e', v'⟩ := hd
    have h1 : SMem.concrete σ ((sc', e', v') :: tl) sc a =
        if sc' = sc ∧ a = (e'.eval σ).toNat then some (v'.concrete σ)
          else SMem.concrete σ tl sc a := by
      simp [SMem.concrete, updMem]
    have h2 : SMem.toArray σ ((sc', e', v') :: tl) sc a =
        if sc' = sc ∧ a = (e'.eval σ).toNat then some v' else SMem.toArray σ tl sc a := by
      simp [SMem.toArray, SArray.write]
    rw [h1, h2]
    by_cases hc : sc' = sc ∧ a = (e'.eval σ).toNat
    · simp only [if_pos hc]
    · simp only [if_neg hc]
      exact ih

/-- A concrete configuration's memory is the concrete reading of the symbolic
write list's array view. -/
theorem MatchMem.toArray_eq {σ : Nat → Int} {sm : SMem} {c : Config}
    (h : MatchMem σ sm c) :
    c.mem = fun sc a => Option.map (SymVal.concrete σ) (SMem.toArray σ sm sc a) := by
  have h' : c.mem = SMem.concrete σ sm := h
  funext sc a
  rw [h']
  exact SMem.toArray_concrete σ sm sc a

/-- The syntactic-address view of a write list: its load function. -/
def SMem.symView (sm : SMem) : StorageClass → SymExpr → Option SymVal :=
  fun sc e => SMem.load sc e sm

theorem SMem.symView_empty (sc : StorageClass) (e : SymExpr) : SMem.symView [] sc e = none := rfl

theorem SMem.symView_store (sm : SMem) (sc e sc' : StorageClass) (e' : SymExpr) (v : SymVal) :
    SMem.symView (SMem.store sm sc e v) sc' e' =
      if sc' = sc ∧ e' = e then some v else SMem.symView sm sc' e' := by
  simp [SMem.symView, SMem.store, SMem.load]

theorem SMem.symView_store_diff_sc (sm : SMem) {sc sc' : StorageClass} (e e' : SymExpr)
    (v : SymVal) (h : sc' ≠ sc) :
    SMem.symView (SMem.store sm sc e v) sc' e' = SMem.symView sm sc' e' := by
  simp [SMem.symView_store, h]

theorem SMem.symView_store_diff_addr (sm : SMem) (sc sc' : StorageClass) {e e' : SymExpr}
    (v : SymVal) (h : e' ≠ e) :
    SMem.symView (SMem.store sm sc e v) sc' e' = SMem.symView sm sc' e' := by
  simp [SMem.symView_store, h]

/-- Two write lists are equivalent when their load functions agree. This is an
equivalence relation on `SMem`. -/
def SMem.Equiv (sm1 sm2 : SMem) : Prop :=
  ∀ sc e, SMem.symView sm1 sc e = SMem.symView sm2 sc e

theorem SMem.Equiv.refl (sm : SMem) : SMem.Equiv sm sm := fun _ _ => rfl

theorem SMem.Equiv.symm {sm1 sm2 : SMem} (h : SMem.Equiv sm1 sm2) : SMem.Equiv sm2 sm1 :=
  fun sc e => (h sc e).symm

theorem SMem.Equiv.trans {sm1 sm2 sm3 : SMem} (h1 : SMem.Equiv sm1 sm2)
    (h2 : SMem.Equiv sm2 sm3) : SMem.Equiv sm1 sm3 :=
  fun sc e => (h1 sc e).trans (h2 sc e)

theorem SMem.Equiv.symView_eq {sm1 sm2 : SMem} :
    SMem.Equiv sm1 sm2 ↔ ∀ sc e, SMem.symView sm1 sc e = SMem.symView sm2 sc e := Iff.rfl

/-! ### Aliasing rules -/

/-- **Aliasing rule.** Writes at semantically equal addresses produce the same
concrete memory: the concrete view identifies addresses that evaluate equal. -/
theorem SMem.concrete_store_alias (σ : Nat → Int) (sm : SMem) (sc : StorageClass)
    {e1 e2 : SymExpr} (v : SymVal) (h : (e1.eval σ).toNat = (e2.eval σ).toNat) :
    (SMem.store sm sc e1 v).concrete σ = (SMem.store sm sc e2 v).concrete σ := by
  funext sc' a'
  simp [SMem.store, SMem.concrete, updMem, h]

/-- Two write lists are concretely equal under `σ` when their concrete memories
are equal. -/
def SMem.EqUnder (p : PathCond) (sm1 sm2 : SMem) : Prop :=
  ∀ σ, Holds σ p → sm1.concrete σ = sm2.concrete σ

theorem SMem.EqUnder.refl (p : PathCond) (sm : SMem) : SMem.EqUnder p sm sm := fun _ _ => rfl

theorem SMem.EqUnder.symm {p : PathCond} {sm1 sm2 : SMem} (h : SMem.EqUnder p sm1 sm2) :
    SMem.EqUnder p sm2 sm1 := fun σ hp => (h σ hp).symm

theorem SMem.EqUnder.trans {p : PathCond} {sm1 sm2 sm3 : SMem}
    (h1 : SMem.EqUnder p sm1 sm2) (h2 : SMM.EqUnder p sm2 sm3) : SMem.EqUnder p sm1 sm3 :=
  fun σ hp => (h1 σ hp).trans (h2 σ hp)

/-- **Path-conditioned aliasing rule.** If a path condition forces two address
expressions to evaluate equal, then writing either one produces concretely
equivalent memories under that condition. -/
theorem SMem.concrete_store_alias_under_path (p : PathCond) {e1 e2 : SymExpr}
    (h : ∀ σ, Holds σ p → (e1.eval σ).toNat = (e2.eval σ).toNat)
    (sm : SMem) (sc : StorageClass) (v : SymVal) :
    SMem.EqUnder p (SMem.store sm sc e1 v) (SMem.store sm sc e2 v) :=
  fun σ hp => SMem.concrete_store_alias σ sm sc v (h σ hp)

/-- Array-level equivalence under a path condition implies concrete equivalence
under it. -/
theorem SMem.EqUnder.of_arrayEqUnder {p : PathCond} {sm1 sm2 : SMem}
    (h : SArray.EqUnder p (fun σ => SMem.toArray σ sm1) (fun σ => SMem.toArray σ sm2)) :
    SMem.EqUnder p sm1 sm2 := by
  intro σ hp
  funext sc a
  rw [← SMem.toArray_concrete σ, ← SMem.toArray_concrete σ]
  congr 1
  exact congrFun (congrFun (h σ hp) sc) a

end PtxSem.Spirv