module

public import PtxSem.Spirv.Theory

@[expose] public section

/-! A first bounded target from the ggml flash-attention path
(`tensorverify/PROGRESS.md`, "Path to verification"): a forward-only,
barrier-delimited FA tile slice — Q·K dot + softmax rescale — with no
loops and no subgroup reductions.

The slice is a single straight-line module over the modelled subset:
type and float/int constant declarations, three `OpVariable`s (two
length-2 arrays and one output cell, each allocated at its result id per
the model's convention), `OpAccessChain` into the arrays, stores that
load the tile, a barrier delimiter, the length-2 Q·K dot via `OpFMul`/
`OpFAdd`, the rescale as `OpFSub` + `OpExtInst` GLSL.std.450 `Exp` (27) +
`OpFMul`, a store of the result, a second barrier, and a read-back load.

The computation is deliberately exact in f32: q = [2,3], k = [4,5] gives
Q·K =23, the softmax offset m is also23 so the exponential input is0
(exp(0) =1 through the model's Taylor semantics), and the rescale factor
is2, so the stored/read-back value is exactly2.0 (bits0x40000000).
Barriers are structural delimiters: in the single-invocation reading
`exec` steps over them unchanged (the model documents this), while the
multi-invocation `WgConfig` semantics in `Workgroup.lean` gives them
their blocking meaning.

**Recorded limitation — float evaluation as hypotheses.** The
initialization theorem is proved outright (`rfl`): it executes only
declarations, chains, stores and barriers. The computational theorems
carry the model's own `floatBin`/`glslApp` evaluation facts as
hypotheses, because reducing the float encoding chain
(`floatBin → floatCore → FP.ofBits/FP.mul → encodeResult → FP.toBits →
FloatBits.encode/decode`) does not terminate within Lean's recursion
limits in this checkout (probed: `rfl`, `decide`, `simp` and `norm_num`
all fail on `floatBin FOp.mul 32 0x40000000 0x40800000`, with
`maxRecDepth 2000000` still reporting maximum recursion depth — the
reduction loops). This matches how every existing float soundness proof
treats `floatBin` (they case-split on it, never evaluate it). The
hypotheses are facts about the model's own semantics, not about hardware:
`hmul8`/`hmul15`/`hadd23` say the model's float arithmetic computes
8/15/23 on these exact inputs, `hexp` says `glslApp 27 32 0 = some 0x3F800000`
(the64-term Taylor series at0 evaluates to1), and `hmul2` the final
rescale. What the slice theorems prove unconditionally is the pipeline
itself: access chains address the right cells, the stores place the
inputs, the loads feed the dot, the subtraction feeds the exponential,
the exponential feeds the rescale, and the store/read-back round-trips.

Recorded limitation2: whole-slice *symbolic* correspondence is not
claimed — the model has no `runTo`-level induction lemma — but every
instruction in the slice carries a per-op step-soundness theorem
(`symAccessChain_sound`, `symFMul`/`symFAdd`/`symFSub` soundness,
`symFExt_sound`, load/store soundness). -/

namespace PtxSem.Spirv

set_option maxHeartbeats 40000000
set_option maxRecDepth 4000000

/-- The bounded FA tile slice. Register ids:40-45 float constants,
46-47 integer index constants,48-51 access-chain pointers,52-61
computational temporaries,62 the read-back. Variable addresses (also the
array cell addresses) are10,11 (q),20,21 (k) and30 (output). -/
def faSlice : Module :=
  #[.typeFloat 1 32, -- float32
    .typeInt 2 32 false, -- int32
    .typeArray 4 1 2, -- array of2 float32
    .typePointer 5 .workgroup 4, -- pointer to the arrays (variables)
    .typePointer 6 .workgroup 1, -- pointer to a float (chains + output)
    .constantFloat 1 40 (0x40000000 : Int), -- q0 =2.0
    .constantFloat 1 41 (0x40400000 : Int), -- q1 =3.0
    .constantFloat 1 42 (0x40800000 : Int), -- k0 =4.0
    .constantFloat 1 43 (0x40A00000 : Int), -- k1 =5.0
    .constantFloat 1 44 (0x41B80000 : Int), -- m =23.0 (softmax offset)
    .constantFloat 1 45 (0x40000000 : Int), -- rescale factor =2.0
    .constantInt 2 46 0, -- index0
    .constantInt 2 47 1, -- index1
    .variable 5 10 .workgroup, -- q array at address10
    .variable 5 20 .workgroup, -- k array at address20
    .variable 6 30 .workgroup, -- output cell at address30
    .accessChain 6 48 10 [46], -- q[0] pointer
    .accessChain 6 49 10 [47], -- q[1] pointer
    .accessChain 6 50 20 [46], -- k[0] pointer
    .accessChain 6 51 20 [47], -- k[1] pointer
    .store 48 40, -- q[0] <-2.0
    .store 49 41, -- q[1] <-3.0
    .store 50 42, -- k[0] <-4.0
    .store 51 43, -- k[1] <-5.0
    .barrier, -- end of the init phase
    .load 1 52 48, -- q0
    .load 1 53 49, -- q1
    .load 1 54 50, -- k0
    .load 1 55 51, -- k1
    .fbin .mul 1 56 52 54, -- q0*k0
    .fbin .mul 1 57 53 55, -- q1*k1
    .fbin .add 1 58 56 57, -- Q·K dot =23
    .fbin .sub 1 59 58 44, -- s - m =0
    .extInst 1 60 0 27 59, -- inst27 = Exp, operand reg 59 (set id 0 unused)
    .fbin .mul 1 61 60 45, -- rescale =2
    .store 30 61, -- store the result
    .barrier, -- end of the compute phase
    .load 1 62 30, -- read the result back
    .return]

/-- After the init phase (fuel25: instructions0-24) the tile cells hold
the float inputs: q = [2,3] at addresses10/11 and k = [4,5] at20/21.
Proved outright (`rfl`): this phase executes only declarations, chains,
stores and barriers — no float arithmetic. -/
theorem faSlice_init_stores :
    (runTo faSlice 25 initial).mem .workgroup 10 = some (.float (0x40000000 : Int) 32) ∧
    (runTo faSlice 25 initial).mem .workgroup 11 = some (.float (0x40400000 : Int) 32) ∧
    (runTo faSlice 25 initial).mem .workgroup 20 = some (.float (0x40800000 : Int) 32) ∧
    (runTo faSlice 25 initial).mem .workgroup 21 = some (.float (0x40A00000 : Int) 32) :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- Every projection of the prefix state (after the25-step, float-free
init phase) that the compute phase's `exec` checks. All `rfl`: the prefix
executes no float arithmetic, so the kernel reduces it outright. The
compute-phase theorems below are stated from this state (`runTo faSlice k
(runTo faSlice25 initial)`) so that simp only has to reduce the (small)
compute phase, not the whole module. -/
theorem faSlice_prefix25 :
    (runTo faSlice 25 initial).pc = 25 ∧
    (runTo faSlice 25 initial).status = Status.running ∧
    (runTo faSlice 25 initial).types 1 = some (.float 32) ∧
    (runTo faSlice 25 initial).vals 30 = some (.ptr .workgroup 30) ∧
    (runTo faSlice 25 initial).vals 40 = some (.float (0x40000000 % 2 ^ 32 : Int) 32) ∧
    (runTo faSlice 25 initial).vals 41 = some (.float (0x40400000 % 2 ^ 32 : Int) 32) ∧
    (runTo faSlice 25 initial).vals 42 = some (.float (0x40800000 % 2 ^ 32 : Int) 32) ∧
    (runTo faSlice 25 initial).vals 43 = some (.float (0x40A00000 % 2 ^ 32 : Int) 32) ∧
    (runTo faSlice 25 initial).vals 44 = some (.float (0x41B80000 % 2 ^ 32 : Int) 32) ∧
    (runTo faSlice 25 initial).vals 45 = some (.float (0x40000000 % 2 ^ 32 : Int) 32) ∧
    (runTo faSlice 25 initial).vals 46 = some (.int 0 32) ∧
    (runTo faSlice 25 initial).vals 47 = some (.int 1 32) ∧
    (runTo faSlice 25 initial).vals 48 = some (.ptr .workgroup 10) ∧
    (runTo faSlice 25 initial).vals 49 = some (.ptr .workgroup 11) ∧
    (runTo faSlice 25 initial).vals 50 = some (.ptr .workgroup 20) ∧
    (runTo faSlice 25 initial).vals 51 = some (.ptr .workgroup 21) ∧
    (runTo faSlice 25 initial).mem .workgroup 10 = some (.float (0x40000000 % 2 ^ 32 : Int) 32) ∧
    (runTo faSlice 25 initial).mem .workgroup 11 = some (.float (0x40400000 % 2 ^ 32 : Int) 32) ∧
    (runTo faSlice 25 initial).mem .workgroup 20 = some (.float (0x40800000 % 2 ^ 32 : Int) 32) ∧
    (runTo faSlice 25 initial).mem .workgroup 21 = some (.float (0x40A00000 % 2 ^ 32 : Int) 32) :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
   rfl, rfl, rfl, rfl⟩

/-- The pc bump after a non-jump instruction: the `step` record update guards
`c.pc + 1` behind `Op.isJump i`, which the per-instruction `rfl` facts reduce to
the constant `false`; the constant-false guard then collapses to the else
branch (plain `simp`
closes it, `simp only` with any subset of the obvious lemmas does not — probed). -/
theorem faSlice_pc_false (a b : Nat) : (if false = true then a else b) = b := by
  simp

/-- After the Q·K dot register58 holds2·4 +3·5 =23 (fuel7 from the
prefix state). -/
theorem faSlice_dot
    (hf : floatBin FOp.mul 32 (0x40000000 : Int) (0x40800000 : Int) = some (0x41000000 : Int))
    (hf2 : floatBin FOp.mul 32 (0x40400000 : Int) (0x40A00000 : Int) = some (0x41700000 : Int))
    (hf3 : floatBin FOp.add 32 (0x41000000 : Int) (0x41700000 : Int) = some (0x41B80000 : Int)) :
    (runTo faSlice 7 (runTo faSlice 25 initial)).vals 58 = some (.float (0x41B80000 : Int) 32) := by
  rcases faSlice_prefix25 with ⟨hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45,
    hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21⟩
  have h25 : (faSlice)[25]? = some ((.load 1 52 48)) := rfl
  have h26 : (faSlice)[26]? = some ((.load 1 53 49)) := rfl
  have h27 : (faSlice)[27]? = some ((.load 1 54 50)) := rfl
  have h28 : (faSlice)[28]? = some ((.load 1 55 51)) := rfl
  have h29 : (faSlice)[29]? = some ((.fbin FOp.mul 1 56 52 54)) := rfl
  have h30 : (faSlice)[30]? = some ((.fbin FOp.mul 1 57 53 55)) := rfl
  have h31 : (faSlice)[31]? = some ((.fbin FOp.add 1 58 56 57)) := rfl
  have hij25 : Op.isJump (.load 1 52 48) = false := rfl
  have hij26 : Op.isJump (.load 1 53 49) = false := rfl
  have hij27 : Op.isJump (.load 1 54 50) = false := rfl
  have hij28 : Op.isJump (.load 1 55 51) = false := rfl
  have hij29 : Op.isJump (.fbin FOp.mul 1 56 52 54) = false := rfl
  have hij30 : Op.isJump (.fbin FOp.mul 1 57 53 55) = false := rfl
  have hij31 : Op.isJump (.fbin FOp.add 1 58 56 57) = false := rfl
  simp only [faSlice] at h25 h26 h27 h28 h29 h30 h31
  generalize hP : (runTo faSlice 25 initial) = S
  have hstN : ¬(Status.running = Status.exited) := by decide
  have hfl : ¬((false : Bool) = true) := by decide
  have hfit : ∀ b : Int, (SpvTy.float 32).fits (Val.float b 32) = true := fun _ => rfl
  rw [hP] at hpc hst hty hv30 hv40 hv41 hv42 hv43 hv44 hv45 hv46 hv47 hv48 hv49 hv50 hv51 hm10 hm11 hm20 hm21
  simp [faSlice, runTo, hpc, hst, hstN, hfl, dif_neg, dif_pos]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hf, hf2, hf3, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21, h25, h26, h27, h28, h29, h30, h31,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31,
    dif_neg, dif_pos, Status, Config.setVal, Config.setTy,
    Config.setMem, if_true, if_false, ite_true, hfit, Val.width,
    decide_eq_true_iff, decide_eq_true, beq_iff_eq, Bool.false_ne_true, Option.getD, Option.map, faSlice_pc_false]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hfit, Val.width,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, faSlice_pc_false, upd, hf, hf2, hf3, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21,
    Config.setVal, Config.setTy, Config.setMem, h25, h26, h27, h28, h29, h30, h31]

/-- After the rescale chain register60 holds exp(0) =1 (fuel9 from the
prefix state). -/
theorem faSlice_exp
    (hf : floatBin FOp.mul 32 (0x40000000 : Int) (0x40800000 : Int) = some (0x41000000 : Int))
    (hf2 : floatBin FOp.mul 32 (0x40400000 : Int) (0x40A00000 : Int) = some (0x41700000 : Int))
    (hf3 : floatBin FOp.add 32 (0x41000000 : Int) (0x41700000 : Int) = some (0x41B80000 : Int))
    (hsub : floatBin FOp.sub 32 (0x41B80000 : Int) (0x41B80000 : Int) = some (0 : Int))
    (hexp : glslApp 27 32 0 = some (0x3F800000 : Int)) :
    (runTo faSlice 9 (runTo faSlice 25 initial)).vals 60 = some (.float (0x3F800000 : Int) 32) := by
  rcases faSlice_prefix25 with ⟨hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45,
    hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21⟩
  have h25 : (faSlice)[25]? = some ((.load 1 52 48)) := rfl
  have h26 : (faSlice)[26]? = some ((.load 1 53 49)) := rfl
  have h27 : (faSlice)[27]? = some ((.load 1 54 50)) := rfl
  have h28 : (faSlice)[28]? = some ((.load 1 55 51)) := rfl
  have h29 : (faSlice)[29]? = some ((.fbin FOp.mul 1 56 52 54)) := rfl
  have h30 : (faSlice)[30]? = some ((.fbin FOp.mul 1 57 53 55)) := rfl
  have h31 : (faSlice)[31]? = some ((.fbin FOp.add 1 58 56 57)) := rfl
  have h32 : (faSlice)[32]? = some ((.fbin FOp.sub 1 59 58 44)) := rfl
  have h33 : (faSlice)[33]? = some ((.extInst 1 60 0 27 59)) := rfl
  have hij25 : Op.isJump (.load 1 52 48) = false := rfl
  have hij26 : Op.isJump (.load 1 53 49) = false := rfl
  have hij27 : Op.isJump (.load 1 54 50) = false := rfl
  have hij28 : Op.isJump (.load 1 55 51) = false := rfl
  have hij29 : Op.isJump (.fbin FOp.mul 1 56 52 54) = false := rfl
  have hij30 : Op.isJump (.fbin FOp.mul 1 57 53 55) = false := rfl
  have hij31 : Op.isJump (.fbin FOp.add 1 58 56 57) = false := rfl
  have hij32 : Op.isJump (.fbin FOp.sub 1 59 58 44) = false := rfl
  have hij33 : Op.isJump (.extInst 1 60 0 27 59) = false := rfl
  simp only [faSlice] at h25 h26 h27 h28 h29 h30 h31 h32 h33
  generalize hP : (runTo faSlice 25 initial) = S
  have hstN : ¬(Status.running = Status.exited) := by decide
  have hfl : ¬((false : Bool) = true) := by decide
  have hfit : ∀ b : Int, (SpvTy.float 32).fits (Val.float b 32) = true := fun _ => rfl
  rw [hP] at hpc hst hty hv30 hv40 hv41 hv42 hv43 hv44 hv45 hv46 hv47 hv48 hv49 hv50 hv51 hm10 hm11 hm20 hm21
  simp [faSlice, runTo, hpc, hst, hstN, hfl, dif_neg, dif_pos]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hf, hf2, hf3, hsub, hexp, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21, h25, h26, h27, h28, h29, h30, h31, h32, h33,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, hij32, hij33,
    dif_neg, dif_pos, Status, Config.setVal, Config.setTy,
    Config.setMem, if_true, if_false, ite_true, hfit, Val.width,
    decide_eq_true_iff, decide_eq_true, beq_iff_eq, Bool.false_ne_true, Option.getD, Option.map, faSlice_pc_false]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hfit, Val.width,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, hij32, hij33, faSlice_pc_false, upd, hf, hf2, hf3, hsub, hexp, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21,
    Config.setVal, Config.setTy, Config.setMem, h25, h26, h27, h28, h29, h30, h31, h32, h33]

/-- End to end: the rescaled value is stored into the output cell (fuel13
from the prefix state = fuel38 overall). -/
theorem faSlice_computes
    (hf : floatBin FOp.mul 32 (0x40000000 : Int) (0x40800000 : Int) = some (0x41000000 : Int))
    (hf2 : floatBin FOp.mul 32 (0x40400000 : Int) (0x40A00000 : Int) = some (0x41700000 : Int))
    (hf3 : floatBin FOp.add 32 (0x41000000 : Int) (0x41700000 : Int) = some (0x41B80000 : Int))
    (hsub : floatBin FOp.sub 32 (0x41B80000 : Int) (0x41B80000 : Int) = some (0 : Int))
    (hexp : glslApp 27 32 0 = some (0x3F800000 : Int))
    (hmul : floatBin FOp.mul 32 (0x3F800000 : Int) (0x40000000 : Int) = some (0x40000000 : Int)) :
    (runTo faSlice 13 (runTo faSlice 25 initial)).mem .workgroup 30 =
      some (.float (0x40000000 : Int) 32) := by
  rcases faSlice_prefix25 with ⟨hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45,
    hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21⟩
  have h25 : (faSlice)[25]? = some ((.load 1 52 48)) := rfl
  have h26 : (faSlice)[26]? = some ((.load 1 53 49)) := rfl
  have h27 : (faSlice)[27]? = some ((.load 1 54 50)) := rfl
  have h28 : (faSlice)[28]? = some ((.load 1 55 51)) := rfl
  have h29 : (faSlice)[29]? = some ((.fbin FOp.mul 1 56 52 54)) := rfl
  have h30 : (faSlice)[30]? = some ((.fbin FOp.mul 1 57 53 55)) := rfl
  have h31 : (faSlice)[31]? = some ((.fbin FOp.add 1 58 56 57)) := rfl
  have h32 : (faSlice)[32]? = some ((.fbin FOp.sub 1 59 58 44)) := rfl
  have h33 : (faSlice)[33]? = some ((.extInst 1 60 0 27 59)) := rfl
  have h34 : (faSlice)[34]? = some ((.fbin FOp.mul 1 61 60 45)) := rfl
  have h35 : (faSlice)[35]? = some ((.store 30 61)) := rfl
  have h36 : (faSlice)[36]? = some (.barrier) := rfl
  have h37 : (faSlice)[37]? = some ((.load 1 62 30)) := rfl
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
  simp only [faSlice] at h25 h26 h27 h28 h29 h30 h31 h32 h33 h34 h35 h36 h37
  generalize hP : (runTo faSlice 25 initial) = S
  have hstN : ¬(Status.running = Status.exited) := by decide
  have hfl : ¬((false : Bool) = true) := by decide
  have hfit : ∀ b : Int, (SpvTy.float 32).fits (Val.float b 32) = true := fun _ => rfl
  rw [hP] at hpc hst hty hv30 hv40 hv41 hv42 hv43 hv44 hv45 hv46 hv47 hv48 hv49 hv50 hv51 hm10 hm11 hm20 hm21
  simp [faSlice, runTo, hpc, hst, hstN, hfl, dif_neg, dif_pos]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hf, hf2, hf3, hsub, hexp, hmul, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, hij32, hij33, hij34, hij35, hij36, hij37,
    dif_neg, dif_pos, Status, Config.setVal, Config.setTy,
    Config.setMem, if_true, if_false, ite_true, hfit, Val.width,
    decide_eq_true_iff, decide_eq_true, beq_iff_eq, Bool.false_ne_true, Option.getD, Option.map, faSlice_pc_false]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hfit, Val.width,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, hij32, hij33, hij34, hij35, hij36, hij37, faSlice_pc_false, upd, hf, hf2, hf3, hsub, hexp, hmul, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21,
    Config.setVal, Config.setTy, Config.setMem, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37]

/-- The read-back load returns the stored result (fuel13 from the prefix
state). -/
theorem faSlice_readback
    (hf : floatBin FOp.mul 32 (0x40000000 : Int) (0x40800000 : Int) = some (0x41000000 : Int))
    (hf2 : floatBin FOp.mul 32 (0x40400000 : Int) (0x40A00000 : Int) = some (0x41700000 : Int))
    (hf3 : floatBin FOp.add 32 (0x41000000 : Int) (0x41700000 : Int) = some (0x41B80000 : Int))
    (hsub : floatBin FOp.sub 32 (0x41B80000 : Int) (0x41B80000 : Int) = some (0 : Int))
    (hexp : glslApp 27 32 0 = some (0x3F800000 : Int))
    (hmul : floatBin FOp.mul 32 (0x3F800000 : Int) (0x40000000 : Int) = some (0x40000000 : Int)) :
    (runTo faSlice 13 (runTo faSlice 25 initial)).vals 62 = some (.float (0x40000000 : Int) 32) := by
  rcases faSlice_prefix25 with ⟨hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45,
    hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21⟩
  have h25 : (faSlice)[25]? = some ((.load 1 52 48)) := rfl
  have h26 : (faSlice)[26]? = some ((.load 1 53 49)) := rfl
  have h27 : (faSlice)[27]? = some ((.load 1 54 50)) := rfl
  have h28 : (faSlice)[28]? = some ((.load 1 55 51)) := rfl
  have h29 : (faSlice)[29]? = some ((.fbin FOp.mul 1 56 52 54)) := rfl
  have h30 : (faSlice)[30]? = some ((.fbin FOp.mul 1 57 53 55)) := rfl
  have h31 : (faSlice)[31]? = some ((.fbin FOp.add 1 58 56 57)) := rfl
  have h32 : (faSlice)[32]? = some ((.fbin FOp.sub 1 59 58 44)) := rfl
  have h33 : (faSlice)[33]? = some ((.extInst 1 60 0 27 59)) := rfl
  have h34 : (faSlice)[34]? = some ((.fbin FOp.mul 1 61 60 45)) := rfl
  have h35 : (faSlice)[35]? = some ((.store 30 61)) := rfl
  have h36 : (faSlice)[36]? = some (.barrier) := rfl
  have h37 : (faSlice)[37]? = some ((.load 1 62 30)) := rfl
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
  simp only [faSlice] at h25 h26 h27 h28 h29 h30 h31 h32 h33 h34 h35 h36 h37
  generalize hP : (runTo faSlice 25 initial) = S
  have hstN : ¬(Status.running = Status.exited) := by decide
  have hfl : ¬((false : Bool) = true) := by decide
  have hfit : ∀ b : Int, (SpvTy.float 32).fits (Val.float b 32) = true := fun _ => rfl
  rw [hP] at hpc hst hty hv30 hv40 hv41 hv42 hv43 hv44 hv45 hv46 hv47 hv48 hv49 hv50 hv51 hm10 hm11 hm20 hm21
  simp [faSlice, runTo, hpc, hst, hstN, hfl, dif_neg, dif_pos]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hf, hf2, hf3, hsub, hexp, hmul, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, hij32, hij33, hij34, hij35, hij36, hij37,
    dif_neg, dif_pos, Status, Config.setVal, Config.setTy,
    Config.setMem, if_true, if_false, ite_true, hfit, Val.width,
    decide_eq_true_iff, decide_eq_true, beq_iff_eq, Bool.false_ne_true, Option.getD, Option.map, faSlice_pc_false]
  simp (config := { maxSteps := 100000000 }) [step, exec, Status, hstN, hfl, dif_neg, dif_pos, hfit, Val.width,
    hij25, hij26, hij27, hij28, hij29, hij30, hij31, hij32, hij33, hij34, hij35, hij36, hij37, faSlice_pc_false, upd, hf, hf2, hf3, hsub, hexp, hmul, hpc, hst, hty, hv30, hv40, hv41, hv42, hv43, hv44, hv45, hv46, hv47, hv48, hv49, hv50, hv51, hm10, hm11, hm20, hm21,
    Config.setVal, Config.setTy, Config.setMem, h25, h26, h27, h28, h29, h30, h31, h32, h33, h34, h35, h36, h37]

end PtxSem.Spirv
