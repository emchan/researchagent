module

public import PtxSem.Spirv.Theory
public import PtxSem.Spirv.Bridge

@[expose] public section

/-! # SPIR-V → PTX correspondence

The port's bridge (`PtxSem.Spirv.Bridge`) translates the modeled
SPIR-V subset into TensorLean's existing PTX symbolic language. This
module records the correspondence at program level for the concrete
example kernel `prog` of `Theory.lean`: a **translation-validation
witness** showing that the SPIR-V semantics and the translated PTX
term evaluate the kernel's result to the same value.

The general, per-expression statement of the correspondence is
`SymExpr.toTerm_eval` (in `Bridge.lean`): for every supported
expression under an unsigned integer type, the PTX term's
`SymTerm.eval` equals the SPIR-V `SymExpr.eval` modulo the width.
The per-instruction register-level correspondences are the
`*_matchTerms`/`*_matchTermsMap` theorems in `Bridge.lean`, and the
per-step simulation is the `step_*_sound` family. `SPIRV_PORT.md`
§3.1 tabulates the whole mapping, op by op, with the honest gaps
(floats and composites carry no PTX term; div/mod and comparisons
are outside the eval-correspondence fragment). -/

namespace PtxSem.Spirv

open PtxSem.Semantics (ITy)
open PtxSem.Symbolic (SymTerm)

/-- The unsigned 32-bit PTX instruction type the example kernel's
arithmetic translates at (`.u32`). -/
def tyU32 : ITy := ⟨.u, .w32⟩

/-- The SPIR-V expression whose value the example kernel `prog`
stores into id `3`: `7 + 9`. -/
def progResultExpr : SymExpr := .add (.const 7) (.const 9)

/-- The term side of the translation-validation witness: the PTX term
that `SymExpr.toTerm` assigns to the kernel's result expression
evaluates to the expression's value modulo the width — an instance of
the general bridge `SymExpr.toTerm_eval` (the environment is
irrelevant here: the expression is constant-only, but the bridge is
stated for a full parameter environment). -/
theorem prog_result_toTerm_eval :
    (progResultExpr.toTerm tyU32).eval (fun _ => some (0 : Int)) =
      some (progResultExpr.eval (fun _ => 0 : Nat → Int) % 2 ^ tyU32.width.bits) :=
  SymExpr.toTerm_eval (t := tyU32) (hbasic := rfl) (hσ := fun _ => rfl)
    progResultExpr (by simp [SymExpr.Supported, progResultExpr, tyU32])

/-- **Translation validation for the example kernel.** Both readings
of `prog` agree: the SPIR-V driver runs the module to
`16 = 7 + 9` in id `3` (`prog_computes`), and the PTX term of the
kernel's result expression evaluates to the same `16`. -/
theorem prog_translation_validates :
    (runTo prog 4 initial).vals 3 = some (.int 16 32) ∧
      (progResultExpr.toTerm tyU32).eval (fun _ => some (0 : Int)) = some (16 : Int) :=
  ⟨prog_computes, by rfl⟩

end PtxSem.Spirv
