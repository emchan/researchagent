module

public import PtxSem.Spirv.Correspondence
public import PtxSem.MFAdecoded

@[expose] public section

set_option maxHeartbeats 40000000
set_option maxRecDepth 4000000

/-! # Generalized window theorem for the FA region of the real kernel

`Correspondence.faWindow_*` proves the FA computation for the *reference*
slice `faSlice` under exact window agreement `hagree`. `Concrete.lean`
proved that exact agreement with the real `fa_scalar_fp32.spv` is
impossible (`noExactWindow_fa_scalar_fp32`) — ggml's register allocation
and inlined address chains differ from the reference's.

This file discharges the *generalized* (renamed / shape-matched) window
obligation that leaves: the FA region of the real decoded module
(`mFA_ok[9005..9019]` — the softmax rescale `exp(x − y)` then `·v` then
store, the renamed counterpart of `faSlice`'s `sub → Exp → mul → store`
tail, with ggml's `accessChain` address computations interleaved)
executes correctly from any entry state that establishes the region's
inputs.

Proof method is the `faWindow_*` one: per-instruction agreement rewrites
`m[k+i]?` to the concrete literals, then `runTo/step/exec` unfold for the
15 steps under the entry-state and float-evaluation hypotheses. The entry
state is a hypothesis (summarizing the prefix); discharging *that* for the
full binary remains the window-agreement follow-up recorded in PROGRESS —
what is proved here is the window itself: agreement + entry state ⇒ the
FA region computes and stores `exp(x−y)·v`. -/

namespace PtxSem.Spirv

/-- The FA-region window of the real `fa_scalar_fp32.spv`: decoded
instructions `mFA_ok[9005..9019]` — load operands, `sub`, `Exp`,
store, reload, load `v`, `mul`, store. (Straight-line: the enclosing
block `8995..9019` contains no label/branch.) -/
def faRegionWindow : Array Op := #[
  .load 8 2982 2972,
  .load 6 2983 2866,
  .accessChain 21 2984 1511 [2983],
  .load 8 2985 2984,
  .fbin .sub 8 2986 2982 2985,
  .extInst 8 2987 1 27 2986,
  .store 2981 2987,
  .load 6 2988 2866,
  .load 8 2989 2981,
  .load 6 2990 2866,
  .accessChain 21 2991 1508 [2990],
  .load 8 2992 2991,
  .fbin .mul 8 2993 2989 2992,
  .accessChain 21 2994 1508 [2988],
  .store 2994 2993]

/-- **Window agreement for the real module (concrete):** `mFA_ok`'s
instructions `9005..9019` are exactly `faRegionWindow`. Discharged by
computation against the recorded decode of the real binary. -/
theorem faRegion_hagree : ∀ i ≤ 14, mFA_ok[9005 + i]? = faRegionWindow[i]? := by
  decide

/-- **Generalized window theorem.** From window agreement plus an entry
state that establishes the region's declarations, pointer registers and
operands, executing the15 instructions stores `exp(x − y) · v` (through
the model's `floatBin`/`glslApp` evaluation) into the output cell
`function (1508 + n)` — the FA softmax-rescale of the real kernel. -/
theorem faRegion_exec {m : Module}
    (hagree : ∀ i ≤ 14, m[9005 + i]? = faRegionWindow[i]?)
    (c : Config)
    (hpc : c.pc = 9005)
    (hst : c.status = Status.running)
    (hty8 : c.types 8 = some (.float 32))
    (hty6 : c.types 6 = some (.int 32 false))
    (hty21 : c.types 21 = some (.pointer .function 8))
    (hv2972 : c.vals 2972 = some (.ptr .function 2972))
    (hv2981 : c.vals 2981 = some (.ptr .function 2981))
    (hv2866 : c.vals 2866 = some (.ptr .function 2866))
    (hv1511 : c.vals 1511 = some (.ptr .function 1511))
    (hv1508 : c.vals 1508 = some (.ptr .function 1508))
    (n : Int) (w : Nat) (x y v : Int) (sv ev mv : Int)
    (hmx : c.mem .function 2972 = some (.float x 32))
    (hmn : c.mem .function 2866 = some (.int n w))
    (hmy : c.mem .function (1511 + n.toNat) = some (.float y 32))
    (hmv : c.mem .function (1508 + n.toNat) = some (.float v 32))
    (hsep : ¬(1508 + n.toNat = 2981))
    (hsub : floatBin FOp.sub 32 x y = some sv)
    (hexp : glslApp 27 32 (sv % 2 ^ 32) = some ev)
    (hmul : floatBin FOp.mul 32 (ev % 2 ^ 32) v = some mv)
    (hfit : ∀ b : Int, (SpvTy.float 32).fits (Val.float b 32) = true)
    (hfitI : (SpvTy.int 32 false).fits (Val.int n w) = true) :
    (runTo m 15 c).mem .function (1508 + n.toNat) = some (.float (mv % 2 ^ 32) 32) := by
  have hstN : ¬(Status.running = Status.exited) := by decide
  have hfl : ¬((false : Bool) = true) := by decide
  -- per-instruction agreement (the faWindow_* method, at the real offsets)
  have hw0 : m[9005]? = some (.load 8 2982 2972) := by
    have h := hagree 0 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw1 : m[9006]? = some (.load 6 2983 2866) := by
    have h := hagree 1 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw2 : m[9007]? = some (.accessChain 21 2984 1511 [2983]) := by
    have h := hagree 2 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw3 : m[9008]? = some (.load 8 2985 2984) := by
    have h := hagree 3 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw4 : m[9009]? = some (.fbin .sub 8 2986 2982 2985) := by
    have h := hagree 4 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw5 : m[9010]? = some (.extInst 8 2987 1 27 2986) := by
    have h := hagree 5 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw6 : m[9011]? = some (.store 2981 2987) := by
    have h := hagree 6 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw7 : m[9012]? = some (.load 6 2988 2866) := by
    have h := hagree 7 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw8 : m[9013]? = some (.load 8 2989 2981) := by
    have h := hagree 8 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw9 : m[9014]? = some (.load 6 2990 2866) := by
    have h := hagree 9 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw10 : m[9015]? = some (.accessChain 21 2991 1508 [2990]) := by
    have h := hagree 10 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw11 : m[9016]? = some (.load 8 2992 2991) := by
    have h := hagree 11 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw12 : m[9017]? = some (.fbin .mul 8 2993 2989 2992) := by
    have h := hagree 12 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw13 : m[9018]? = some (.accessChain 21 2994 1508 [2988]) := by
    have h := hagree 13 (by decide); norm_num at h; simp [h, faRegionWindow]
  have hw14 : m[9019]? = some (.store 2994 2993) := by
    have h := hagree 14 (by decide); norm_num at h; simp [h, faRegionWindow]
  -- numeral-normalized variants (simp normalizes the goal's `2 ^ 32` but
  -- would not unify the pattern form; both are defeq)
  have hexpN : glslApp 27 32 (sv % 4294967296) = some ev := hexp
  have hmulN : floatBin FOp.mul 32 (ev % 4294967296) v = some mv := hmul
  -- none of the window's instructions transfers control
  have hij0 : Op.isJump (.load 8 2982 2972) = false := rfl
  have hij1 : Op.isJump (.load 6 2983 2866) = false := rfl
  have hij2 : Op.isJump (.accessChain 21 2984 1511 [2983]) = false := rfl
  have hij3 : Op.isJump (.load 8 2985 2984) = false := rfl
  have hij4 : Op.isJump (.fbin .sub 8 2986 2982 2985) = false := rfl
  have hij5 : Op.isJump (.extInst 8 2987 1 27 2986) = false := rfl
  have hij6 : Op.isJump (.store 2981 2987) = false := rfl
  have hij7 : Op.isJump (.load 6 2988 2866) = false := rfl
  have hij8 : Op.isJump (.load 8 2989 2981) = false := rfl
  have hij9 : Op.isJump (.load 6 2990 2866) = false := rfl
  have hij10 : Op.isJump (.accessChain 21 2991 1508 [2990]) = false := rfl
  have hij11 : Op.isJump (.load 8 2992 2991) = false := rfl
  have hij12 : Op.isJump (.fbin .mul 8 2993 2989 2992) = false := rfl
  have hij13 : Op.isJump (.accessChain 21 2994 1508 [2988]) = false := rfl
  have hij14 : Op.isJump (.store 2994 2993) = false := rfl
  simp (config := { maxSteps := 100000000 }) [runTo, step, exec, Status, hpc, hst, hstN, hfl,
    dif_neg, dif_pos, if_true, if_false,
    hw0, hw1, hw2, hw3, hw4, hw5, hw6, hw7, hw8, hw9, hw10, hw11, hw12, hw13, hw14,
    hij0, hij1, hij2, hij3, hij4, hij5, hij6, hij7, hij8, hij9, hij10, hij11, hij12, hij13, hij14,
    hty8, hty6, hty21, hv2972, hv2981, hv2866, hv1511, hv1508,
    hmx, hmn, hmy, hmv, hsep, hsub, hexp, hexpN, hmul, hmulN, hfit, hfitI,
    Config.setVal, Config.setMem, upd, updMem, Val.width]

/-- **The generalized window theorem, instantiated on the real kernel:**
executing `mFA_ok`'s FA region from an entry state that establishes its
inputs stores `exp(x − y) · v` into the output cell. -/
theorem faRegion_exec_mFA_ok
    (c : Config)
    (hpc : c.pc = 9005)
    (hst : c.status = Status.running)
    (hty8 : c.types 8 = some (.float 32))
    (hty6 : c.types 6 = some (.int 32 false))
    (hty21 : c.types 21 = some (.pointer .function 8))
    (hv2972 : c.vals 2972 = some (.ptr .function 2972))
    (hv2981 : c.vals 2981 = some (.ptr .function 2981))
    (hv2866 : c.vals 2866 = some (.ptr .function 2866))
    (hv1511 : c.vals 1511 = some (.ptr .function 1511))
    (hv1508 : c.vals 1508 = some (.ptr .function 1508))
    (n : Int) (w : Nat) (x y v : Int) (sv ev mv : Int)
    (hmx : c.mem .function 2972 = some (.float x 32))
    (hmn : c.mem .function 2866 = some (.int n w))
    (hmy : c.mem .function (1511 + n.toNat) = some (.float y 32))
    (hmv : c.mem .function (1508 + n.toNat) = some (.float v 32))
    (hsep : ¬(1508 + n.toNat = 2981))
    (hsub : floatBin FOp.sub 32 x y = some sv)
    (hexp : glslApp 27 32 (sv % 2 ^ 32) = some ev)
    (hmul : floatBin FOp.mul 32 (ev % 2 ^ 32) v = some mv)
    (hfit : ∀ b : Int, (SpvTy.float 32).fits (Val.float b 32) = true)
    (hfitI : (SpvTy.int 32 false).fits (Val.int n w) = true) :
    (runTo mFA_ok 15 c).mem .function (1508 + n.toNat) =
      some (.float (mv % 2 ^ 32) 32) :=
  faRegion_exec faRegion_hagree c hpc hst hty8 hty6 hty21 hv2972 hv2981 hv2866
    hv1511 hv1508 n w x y v sv ev mv hmx hmn hmy hmv hsep hsub hexp hmul hfit hfitI

#print axioms PtxSem.Spirv.faRegion_hagree
#print axioms PtxSem.Spirv.faRegion_exec
#print axioms PtxSem.Spirv.faRegion_exec_mFA_ok

end PtxSem.Spirv
