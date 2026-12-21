module

public import PtxSem.Spirv.Theory
public import PtxSem.Spirv.Bridge
public import PtxSem.Spirv.Decode
public import PtxSem.Spirv.FASlice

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

/-! ## Decoded module ↔ flash-attention reference

The second correspondence recorded here ties the SPIR-V *decoder* to the
flash-attention *reference slice* (`FASlice.lean`) through the `exec`
semantics: a module produced by `decodeLinked` whose instruction window
`0..37` agrees with `faSlice` (the FA computation reads exactly that
window — instructions `0..24` initialise the tile, `25..37` compute it)
executes to the reference FA state — output cell and read-back register
both `2.0`, with the output projection equal to the reference run's — and
every branch *and merge* target of the decoded module resolves to a label
position (`decodeLinked_cfResolved`, the `exec` driver's `pc := target`
precondition and the bounded merge discipline).

Two recorded limitations carry over from `FASlice.lean`: the float
evaluation facts (`floatBin`/`glslApp`) are hypotheses because reducing
the model's float encoding chain exceeds Lean's recursion limits, and the
window-agreement hypothesis `hagree` is the correspondence obligation —
discharging it for a concrete binary means exhibiting that binary's
decoded instructions at `0..37`, which for the full ggml
`fa_scalar_fp32.spv` additionally requires locating its FA region (its
preamble occupies the early instructions; relating ggml's own register
allocation to `faSlice`'s is a separate, recorded gap). What is proved
unconditionally here is the pipeline: decode ⇒ resolved control flow,
and window agreement ⇒ `exec` reaches exactly the reference slice's
state. The tie to the symbolic chain is inherited through `FASlice`:
every instruction of the window carries the per-op `sym*_sound`
step-soundness theorem in `Theory.lean` (`symAccessChain_sound`,
`symFMul`/`symFAdd`/`symFSub`, `symFExt_sound`, load/store), so the
`exec`-level correspondence above sits on the same instruction layer the
`sym`/`Theory` development validates. -/

set_option maxHeartbeats 40000000
set_option maxRecDepth 4000000

/-- The FA window's prefix state (instructions `0..24`: declarations,
constants, variables, access chains, stores, barrier) for *any* module
agreeing with `faSlice` on `0..37`. Unlike `faSlice_prefix25` (all `rfl`
over the literal), this needs an explicit `simp` reduction: the module is
abstract, so the kernel cannot run the steps outright — but `hagree`
rewrites each fetched instruction to the reference's, and the rest of the
reduction is identical. -/
theorem faWindow_prefix25 {m : Module}
    (hagree : ∀ i ≤ 37, m[i]? = faSlice[i]?) :
    (runTo m 25 initial).pc = 25 ∧
    (runTo m 25 initial).status = Status.running ∧
    (runTo m 25 initial).types 1 = some (.float 32) ∧
    (runTo m 25 initial).vals 30 = some (.ptr .workgroup 30) ∧
    (runTo m 25 initial).vals 40 = some (.float (0x40000000 % 2 ^ 32 : Int) 32) ∧
    (runTo m 25 initial).vals 41 = some (.float (0x40400000 % 2 ^ 32 : Int) 32) ∧
    (runTo m 25 initial).vals 42 = some (.float (0x40800000 % 2 ^ 32 : Int) 32) ∧
    (runTo m 25 initial).vals 43 = some (.float (0x40A00000 % 2 ^ 32 : Int) 32) ∧
    (runTo m 25 initial).vals 44 = some (.float (0x41B80000 % 2 ^ 32 : Int) 32) ∧
    (runTo m 25 initial).vals 45 = some (.float (0x40000000 % 2 ^ 32 : Int) 32) ∧
    (runTo m 25 initial).vals 46 = some (.int 0 32) ∧
    (runTo m 25 initial).vals 47 = some (.int 1 32) ∧
    (runTo m 25 initial).vals 48 = some (.ptr .workgroup 10) ∧
    (runTo m 25 initial).vals 49 = some (.ptr .workgroup 11) ∧
    (runTo m 25 initial).vals 50 = some (.ptr .workgroup 20) ∧
    (runTo m 25 initial).vals 51 = some (.ptr .workgroup 21) ∧
    (runTo m 25 initial).mem .workgroup 10 = some (.float (0x40000000 % 2 ^ 32 : Int) 32) ∧
    (runTo m 25 initial).mem .workgroup 11 = some (.float (0x40400000 % 2 ^ 32 : Int) 32) ∧
    (runTo m 25 initial).mem .workgroup 20 = some (.float (0x40800000 % 2 ^ 32 : Int) 32) ∧
    (runTo m 25 initial).mem .workgroup 21 = some (.float (0x40A00000 % 2 ^ 32 : Int) 32) := by
  have hstN : ¬(Status.running = Status.exited) := by decide
  simp [runTo, step, exec, hagree, faSlice, initial, Op.isJump, upd, updMem,
    Config.setTy, Config.setVal, Config.setMem, hstN]

/-- **End-to-end FA computation on an agreeing module.** The compute
phase (instructions `25..37`: the Q·K dot, softmax rescale, store and
read-back) stores `2.0` into the output cell — the same statement as
`faSlice_computes`, proved for an abstract module from window agreement
plus the model's float-evaluation facts. -/
theorem faWindow_exec {m : Module}
    (hagree : ∀ i ≤ 37, m[i]? = faSlice[i]?)
    (hf : floatBin FOp.mul 32 (0x40000000 : Int) (0x40800000 : Int) = some (0x41000000 : Int))
    (hf2 : floatBin FOp.mul 32 (0x40400000 : Int) (0x40A00000 : Int) = some (0x41700000 : Int))
    (hf3 : floatBin FOp.add 32 (0x41000000 : Int) (0x41700000 : Int) = some (0x41B80000 : Int))
    (hsub : floatBin FOp.sub 32 (0x41B80000 : Int) (0x41B80000 : Int) = some (0 : Int))
    (hexp : glslApp 27 32 0 = some (0x3F800000 : Int))
    (hmul : floatBin FOp.mul 32 (0x3F800000 : Int) (0x40000000 : Int) = some (0x40000000 : Int)) :
    (runTo m 13 (runTo m 25 initial)).mem .workgroup 30 = some (.float (0x40000000 : Int) 32) := by
  rcases faWindow_prefix25 hagree with ⟨hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45,
    hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21⟩
  have h25 : m[25]? = some ((.load 1 52 48)) := by simp [hagree, faSlice]
  have h26 : m[26]? = some ((.load 1 53 49)) := by simp [hagree, faSlice]
  have h27 : m[27]? = some ((.load 1 54 50)) := by simp [hagree, faSlice]
  have h28 : m[28]? = some ((.load 1 55 51)) := by simp [hagree, faSlice]
  have h29 : m[29]? = some ((.fbin FOp.mul 1 56 52 54)) := by simp [hagree, faSlice]
  have h30 : m[30]? = some ((.fbin FOp.mul 1 57 53 55)) := by simp [hagree, faSlice]
  have h31 : m[31]? = some ((.fbin FOp.add 1 58 56 57)) := by simp [hagree, faSlice]
  have h32 : m[32]? = some ((.fbin FOp.sub 1 59 58 44)) := by simp [hagree, faSlice]
  have h33 : m[33]? = some ((.extInst 1 60 0 27 59)) := by simp [hagree, faSlice]
  have h34 : m[34]? = some ((.fbin FOp.mul 1 61 60 45)) := by simp [hagree, faSlice]
  have h35 : m[35]? = some ((.store 30 61)) := by simp [hagree, faSlice]
  have h36 : m[36]? = some (.barrier) := by simp [hagree, faSlice]
  have h37 : m[37]? = some ((.load 1 62 30)) := by simp [hagree, faSlice]
  have hij25 : Op.isJump (.load 1 52 48) = false := rfl
  have hij26 : Op.isJump (.load 1 53 49) = false := rfl
  have hij27 : Op.isJump (.load 1 54 50) = false := rfl
  have hij28 : Op.isJump (.load 1 55 51) = false := rfl
  have hij29 : Op.isJump (.fbin FOp.mul 1 56 52 54) = false := rfl
  have hij30 : Op.isJump (.fbin FOp.mul 1 57 53 55) = false := rfl
  have hij31 : Op.isJump (.fbin FOp.add 1 58 56 57) = false := rfl
  have hij32 : Op.isJump (.fbin FOp.sub 1 59 58 44) = false := rfl
  have hij33 : Op.isJump (.extInst 1 60 0 27 59) = false := rfl
  have hij34 : Op.isJump (.fbin FOp.mul 1 61 60 45) = false := rfl
  have hij35 : Op.isJump (.store 30 61) = false := rfl
  have hij36 : Op.isJump .barrier = false := rfl
  have hij37 : Op.isJump (.load 1 62 30) = false := rfl
  generalize hP : (runTo m 25 initial) = S
  have hstN : ¬(Status.running = Status.exited) := by decide
  have hfl : ¬((false : Bool) = true) := by decide
  have hfit : ∀ b : Int, (SpvTy.float 32).fits (Val.float b 32) = true := fun _ => rfl
  rw [hP] at hpc hst hty hv30 hv40 hv41 hv42 hv43 hv44 hv45 hv46 hv47 hv48 hv49 hv50 hv51 hm10 hm11 hm20 hm21
  simp [runTo, hpc, hst, hstN, hfl, dif_neg, dif_pos, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hf, hf2, hf3, hsub, hexp, hmul, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, hij32, hij33, hij34, hij35, hij36, hij37,
    dif_neg, dif_pos, Status, Config.setVal, Config.setTy,
    Config.setMem, if_true, if_false, ite_true, hfit, Val.width,
    decide_eq_true_iff, decide_eq_true, beq_iff_eq, Bool.false_ne_true, Option.getD, Option.map, faSlice_pc_false]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hfit, Val.width,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, hij32, hij33, hij34, hij35, hij36, hij37, faSlice_pc_false, upd, hf, hf2, hf3, hsub, hexp, hmul, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21,
    Config.setVal, Config.setTy, Config.setMem, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37]

/-- The agreeing module's FA-window run reaches exactly the reference
slice's run (at the output projection): *matching the flash-attention
reference*. -/
theorem faWindow_matches_ref {m : Module}
    (hagree : ∀ i ≤ 37, m[i]? = faSlice[i]?)
    (hf : floatBin FOp.mul 32 (0x40000000 : Int) (0x40800000 : Int) = some (0x41000000 : Int))
    (hf2 : floatBin FOp.mul 32 (0x40400000 : Int) (0x40A00000 : Int) = some (0x41700000 : Int))
    (hf3 : floatBin FOp.add 32 (0x41000000 : Int) (0x41700000 : Int) = some (0x41B80000 : Int))
    (hsub : floatBin FOp.sub 32 (0x41B80000 : Int) (0x41B80000 : Int) = some (0 : Int))
    (hexp : glslApp 27 32 0 = some (0x3F800000 : Int))
    (hmul : floatBin FOp.mul 32 (0x3F800000 : Int) (0x40000000 : Int) = some (0x40000000 : Int)) :
    (runTo m 13 (runTo m 25 initial)).mem .workgroup 30 =
      (runTo faSlice 13 (runTo faSlice 25 initial)).mem .workgroup 30 := by
  simp [faWindow_exec hagree hf hf2 hf3 hsub hexp hmul,
    faSlice_computes hf hf2 hf3 hsub hexp hmul]

/-- The read-back load returns the stored result (the mirror of
`faSlice_readback` for an agreeing module): register62 holds `2.0` after
the compute phase. -/
theorem faWindow_readback {m : Module}
    (hagree : ∀ i ≤ 37, m[i]? = faSlice[i]?)
    (hf : floatBin FOp.mul 32 (0x40000000 : Int) (0x40800000 : Int) = some (0x41000000 : Int))
    (hf2 : floatBin FOp.mul 32 (0x40400000 : Int) (0x40A00000 : Int) = some (0x41700000 : Int))
    (hf3 : floatBin FOp.add 32 (0x41000000 : Int) (0x41700000 : Int) = some (0x41B80000 : Int))
    (hsub : floatBin FOp.sub 32 (0x41B80000 : Int) (0x41B80000 : Int) = some (0 : Int))
    (hexp : glslApp 27 32 0 = some (0x3F800000 : Int))
    (hmul : floatBin FOp.mul 32 (0x3F800000 : Int) (0x40000000 : Int) = some (0x40000000 : Int)) :
    (runTo m 13 (runTo m 25 initial)).vals 62 = some (.float (0x40000000 : Int) 32) := by
  rcases faWindow_prefix25 hagree with ⟨hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45,
    hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21⟩
  have h25 : m[25]? = some ((.load 1 52 48)) := by simp [hagree, faSlice]
  have h26 : m[26]? = some ((.load 1 53 49)) := by simp [hagree, faSlice]
  have h27 : m[27]? = some ((.load 1 54 50)) := by simp [hagree, faSlice]
  have h28 : m[28]? = some ((.load 1 55 51)) := by simp [hagree, faSlice]
  have h29 : m[29]? = some ((.fbin FOp.mul 1 56 52 54)) := by simp [hagree, faSlice]
  have h30 : m[30]? = some ((.fbin FOp.mul 1 57 53 55)) := by simp [hagree, faSlice]
  have h31 : m[31]? = some ((.fbin FOp.add 1 58 56 57)) := by simp [hagree, faSlice]
  have h32 : m[32]? = some ((.fbin FOp.sub 1 59 58 44)) := by simp [hagree, faSlice]
  have h33 : m[33]? = some ((.extInst 1 60 0 27 59)) := by simp [hagree, faSlice]
  have h34 : m[34]? = some ((.fbin FOp.mul 1 61 60 45)) := by simp [hagree, faSlice]
  have h35 : m[35]? = some ((.store 30 61)) := by simp [hagree, faSlice]
  have h36 : m[36]? = some (.barrier) := by simp [hagree, faSlice]
  have h37 : m[37]? = some ((.load 1 62 30)) := by simp [hagree, faSlice]
  have hij25 : Op.isJump (.load 1 52 48) = false := rfl
  have hij26 : Op.isJump (.load 1 53 49) = false := rfl
  have hij27 : Op.isJump (.load 1 54 50) = false := rfl
  have hij28 : Op.isJump (.load 1 55 51) = false := rfl
  have hij29 : Op.isJump (.fbin FOp.mul 1 56 52 54) = false := rfl
  have hij30 : Op.isJump (.fbin FOp.mul 1 57 53 55) = false := rfl
  have hij31 : Op.isJump (.fbin FOp.add 1 58 56 57) = false := rfl
  have hij32 : Op.isJump (.fbin FOp.sub 1 59 58 44) = false := rfl
  have hij33 : Op.isJump (.extInst 1 60 0 27 59) = false := rfl
  have hij34 : Op.isJump (.fbin FOp.mul 1 61 60 45) = false := rfl
  have hij35 : Op.isJump (.store 30 61) = false := rfl
  have hij36 : Op.isJump .barrier = false := rfl
  have hij37 : Op.isJump (.load 1 62 30) = false := rfl
  generalize hP : (runTo m 25 initial) = S
  have hstN : ¬(Status.running = Status.exited) := by decide
  have hfl : ¬((false : Bool) = true) := by decide
  have hfit : ∀ b : Int, (SpvTy.float 32).fits (Val.float b 32) = true := fun _ => rfl
  rw [hP] at hpc hst hty hv30 hv40 hv41 hv42 hv43 hv44 hv45 hv46 hv47 hv48 hv49 hv50 hv51 hm10 hm11 hm20 hm21
  simp [runTo, hpc, hst, hstN, hfl, dif_neg, dif_pos, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hf, hf2, hf3, hsub, hexp, hmul, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, hij32, hij33, hij34, hij35, hij36, hij37,
    dif_neg, dif_pos, Status, Config.setVal, Config.setTy,
    Config.setMem, if_true, if_false, ite_true, hfit, Val.width,
    decide_eq_true_iff, decide_eq_true, beq_iff_eq, Bool.false_ne_true, Option.getD, Option.map, faSlice_pc_false]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hfit, Val.width,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, hij32, hij33, hij34, hij35, hij36, hij37, faSlice_pc_false, upd, hf, hf2, hf3, hsub, hexp, hmul, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21,
    Config.setVal, Config.setTy, Config.setMem, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37]

/-- **Correspondence theorem.** A decoded ggml SPIR-V module whose
instruction window agrees with the flash-attention reference slice
(i) satisfies bounded control-flow well-formedness — `Module.cfResolved`:
every branch *and merge* target resolves to a label position, from
`decodeLinked` alone (the `exec` driver's `pc := target` precondition);
and (ii) its `exec` reaches the reference FA state: the output cell holds
`2.0`, the read-back register holds `2.0` — exactly the values
`faSlice_computes`/`faSlice_readback` prove for the reference — and the
run's output projection equals the reference run's. -/
theorem decodeLinked_fa_correspondence {ws : List Nat} {m : Module}
    (hdec : decodeLinked ws = .ok m)
    (hagree : ∀ i ≤ 37, m[i]? = faSlice[i]?)
    (hf : floatBin FOp.mul 32 (0x40000000 : Int) (0x40800000 : Int) = some (0x41000000 : Int))
    (hf2 : floatBin FOp.mul 32 (0x40400000 : Int) (0x40A00000 : Int) = some (0x41700000 : Int))
    (hf3 : floatBin FOp.add 32 (0x41000000 : Int) (0x41700000 : Int) = some (0x41B80000 : Int))
    (hsub : floatBin FOp.sub 32 (0x41B80000 : Int) (0x41B80000 : Int) = some (0 : Int))
    (hexp : glslApp 27 32 0 = some (0x3F800000 : Int))
    (hmul : floatBin FOp.mul 32 (0x3F800000 : Int) (0x40000000 : Int) = some (0x40000000 : Int)) :
    Module.cfResolved m ∧
    (runTo m 13 (runTo m 25 initial)).mem .workgroup 30 = some (.float (0x40000000 : Int) 32) ∧
    (runTo m 13 (runTo m 25 initial)).mem .workgroup 30 =
      (runTo faSlice 13 (runTo faSlice 25 initial)).mem .workgroup 30 ∧
    (runTo m 13 (runTo m 25 initial)).vals 62 = some (.float (0x40000000 : Int) 32) :=
  ⟨decodeLinked_cfResolved hdec, faWindow_exec hagree hf hf2 hf3 hsub hexp hmul,
    faWindow_matches_ref hagree hf hf2 hf3 hsub hexp hmul,
    faWindow_readback hagree hf hf2 hf3 hsub hexp hmul⟩

end PtxSem.Spirv
