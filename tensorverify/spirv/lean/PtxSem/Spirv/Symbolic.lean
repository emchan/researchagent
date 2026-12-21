module

public import PtxSem.Spirv.Vulkan

@[expose] public section

/-! Phase 3 of `SPIRV_PORT.md` §5: a symbolic layer for the SPIR-V subset.

`SymExpr` is the beginning of a SPIR-V symbolic term signature (constants,
variables, integer arithmetic and a conditional expression), `SymVal` is a
symbolic register value (an integer of a width, or a pointer with a concrete
address), `SymRegs` a symbolic register file and `SMem` a symbolic memory.
`Match σ s sm c` says that a concrete configuration `c` realizes the symbolic
one under the variable valuation `σ`.

Proved step-soundness lemmas: `symIBin_sound` (`OpIAdd`/`OpISub`/`OpIMul`),
`symLoad_sound` and `symStore_sound`.

This is a start, not the full engine: addresses are concrete, memory holds
integers only, there is no simplification, no branching/merging, and the
symbolic layer is not yet wired into TensorLean's existing `SymTerm`
metatheory. -/

namespace PtxSem.Spirv

/-- Symbolic expressions (integers, boolean bit-patterns and float
bit-pattern expressions). -/
inductive SymExpr where
  | const (z : Int)
  | var (name : Nat)
  | add (a b : SymExpr)
  | sub (a b : SymExpr)
  | mul (a b : SymExpr)
  | band (w : Nat) (a b : SymExpr)
  | bor (w : Nat) (a b : SymExpr)
  | bxor (w : Nat) (a b : SymExpr)
  | ite (c t f : SymExpr)
  | fadd (w : Nat) (a b : SymExpr)
  | fsub (w : Nat) (a b : SymExpr)
  | fmul (w : Nat) (a b : SymExpr)
  | fdiv (w : Nat) (a b : SymExpr)
  | fext (w inst : Nat) (a : SymExpr)
  /-- GLSL.std.450 `Clamp` at width `w`: `min(max(x, lo), hi)` through the
  model's `glslClamp` (mirrors `fext`'s record-the-function shape, with the
  three operands). -/
  | fclamp (w : Nat) (x lo hi : SymExpr)
  /-- A binary GLSL.std.450 application (`FMax` = 40, `Pow` = 26 through
  `glslBinApp`). -/
  | fext2 (w inst : Nat) (a b : SymExpr)
  /-- GLSL.std.450 `Fma` (50) through `glslFmaApp` (fused). -/
  | ffma (w : Nat) (a b c : SymExpr)
  /-- GLSL.std.450 `UMin` (38) through `iuminApp`. -/
  | iumin (w : Nat) (a b : SymExpr)
  /-- Float conversion at the front-end-resolved widths (`OpFConvert`,
  `OpConvertUToF`, `OpConvertSToF` through `fcvtApp`). -/
  | cvtF (kind : FCvt) (ws wd : Nat) (a : SymExpr)
  /-- Float comparison (`OpFOrd*`/`OpFUnordNotEqual` through `fcmpApp`),
  yielding the subset's integer 0/1 at the operands' width. -/
  | fcmp (c : FCmp) (w : Nat) (a b : SymExpr)
  /-- Float negation (`OpFNegate` through `fnegApp`). -/
  | fneg (w : Nat) (a : SymExpr)
  | shl (a b : SymExpr)
  | emod (a : SymExpr) (w : Nat)
  /-- Integer division at width `w`, mirroring `intBin`'s two conventions:
  truncated (`tdiv`, `OpSDiv`/`OpSRem`) when `trunc`, Euclidean (`/`,
  `OpUDiv`/`OpUMod`) otherwise. Operands are width-reduced; division by
  zero is totalized to 0 (`exec` reports `wrong` there, so soundness
  never observes it). -/
  | idiv (w : Nat) (trunc : Bool) (a b : SymExpr)
  /-- Integer remainder at width `w`, mirroring `intBin`'s two
  conventions: `tmod` (`OpSRem`) when `trunc`, `%` (`OpUMod`) otherwise;
  same operand reduction and zero totalization as `idiv`. -/
  | imod (w : Nat) (trunc : Bool) (a b : SymExpr)
  /-- Logical/arithmetic shift right at width `w`, mirroring `intBin`'s
  `shr`: the (width-reduced) shift amount must be below the width
  (exec reports `wrong` otherwise, totalized to 0 here), the dividend is
  width-reduced, and the division is Euclidean (`/`); on a non-negative
  dividend this equals the truncated form `intBin` uses for signed
  types. -/
  | shr (w : Nat) (a b : SymExpr)
  /-- Integer comparison at width `w` (`OpIEqual` and friends): the
  operands are width-reduced and compared per `intCmp` (the signed
  variants reinterpret them as two's-complement), yielding the integer
  0/1 — the subset's representation of booleans. -/
  | icmp (w : Nat) (c : ICmp) (a b : SymExpr)
  deriving Repr, DecidableEq

/-- Evaluate an expression under a valuation of its variables. `ite` takes the
false branch when the condition evaluates to zero. -/
def SymExpr.eval (σ : Nat → Int) : SymExpr → Int
  | .const z => z
  | .var x => σ x
  | .add a b => a.eval σ + b.eval σ
  | .sub a b => a.eval σ - b.eval σ
  | .mul a b => a.eval σ * b.eval σ
  | .band w a b => Int.ofNat (Nat.land ((a.eval σ % 2 ^ w).toNat) ((b.eval σ % 2 ^ w).toNat))
  | .bor w a b => Int.ofNat (Nat.lor ((a.eval σ % 2 ^ w).toNat) ((b.eval σ % 2 ^ w).toNat))
  | .bxor w a b => Int.ofNat (Nat.xor ((a.eval σ % 2 ^ w).toNat) ((b.eval σ % 2 ^ w).toNat))
  | .ite c t f => if c.eval σ = 0 then f.eval σ else t.eval σ
  | .fadd w a b => (floatBin .add w (a.eval σ) (b.eval σ)).getD 0
  | .fsub w a b => (floatBin .sub w (a.eval σ) (b.eval σ)).getD 0
  | .fmul w a b => (floatBin .mul w (a.eval σ) (b.eval σ)).getD 0
  | .fdiv w a b => (floatBin .div w (a.eval σ) (b.eval σ)).getD 0
  | .fext w inst a => (glslApp inst w (a.eval σ)).getD 0
  | .fclamp w x lo hi => (glslClamp w (x.eval σ) (lo.eval σ) (hi.eval σ)).getD 0
  | .fext2 w inst a b => (glslBinApp inst w (a.eval σ) (b.eval σ)).getD 0
  | .ffma w a b c => (glslFmaApp w (a.eval σ) (b.eval σ) (c.eval σ)).getD 0
  | .iumin w a b => iuminApp w (a.eval σ) (b.eval σ)
  | .cvtF kind ws wd a => (fcvtApp kind ws wd (a.eval σ)).getD 0
  | .fcmp c w a b => if fcmpApp c w (a.eval σ) (b.eval σ) then 1 else 0
  | .fneg w a => (fnegApp w (a.eval σ)).getD 0
  | .shl a b => a.eval σ * 2 ^ (b.eval σ).toNat
  | .emod a w => a.eval σ % 2 ^ w
  | .idiv w trunc a b =>
    if b.eval σ % 2 ^ w = 0 then 0
    else if trunc then (a.eval σ % 2 ^ w).tdiv (b.eval σ % 2 ^ w)
      else (a.eval σ % 2 ^ w) / (b.eval σ % 2 ^ w)
  | .imod w trunc a b =>
    if b.eval σ % 2 ^ w = 0 then 0
    else if trunc then (a.eval σ % 2 ^ w).tmod (b.eval σ % 2 ^ w)
      else (a.eval σ % 2 ^ w) % (b.eval σ % 2 ^ w)
  | .shr w a b =>
    if (b.eval σ % 2 ^ w).toNat < w then
      (a.eval σ % 2 ^ w) / (2 ^ (b.eval σ % 2 ^ w).toNat)
    else 0
  | .icmp w c a b =>
    if intCmp c w (a.eval σ % 2 ^ w) (b.eval σ % 2 ^ w) then 1 else 0

@[simp] theorem SymExpr.eval_add (σ : Nat → Int) (a b : SymExpr) :
    (SymExpr.add a b).eval σ = a.eval σ + b.eval σ := rfl

@[simp] theorem SymExpr.eval_sub (σ : Nat → Int) (a b : SymExpr) :
    (SymExpr.sub a b).eval σ = a.eval σ - b.eval σ := rfl

@[simp] theorem SymExpr.eval_mul (σ : Nat → Int) (a b : SymExpr) :
    (SymExpr.mul a b).eval σ = a.eval σ * b.eval σ := rfl

@[simp] theorem SymExpr.eval_ite (σ : Nat → Int) (c t f : SymExpr) :
    (SymExpr.ite c t f).eval σ = if c.eval σ = 0 then f.eval σ else t.eval σ := rfl

/-- A symbolic value: an integer of a width with an expression, a pointer with
a symbolic address, a float of a width with an expression, or a composite
(vector, array and matrix values are all recorded as a list of component
values). -/
inductive SymVal where
  | int (w : Nat) (e : SymExpr)
  | ptr (sc : StorageClass) (a : SymExpr)
  | float (w : Nat) (e : SymExpr)
  | vec (elems : List SymVal)
  deriving Repr

/-- The concrete value a symbolic value stands for under `σ`: a pointer address
is evaluated and truncated to `Nat`. -/
def SymVal.concrete (σ : Nat → Int) : SymVal → Val
  | .int w e => .int (e.eval σ % 2 ^ w) w
  | .ptr sc a => .ptr sc (a.eval σ).toNat
  | .float w e => .float (e.eval σ % 2 ^ w) w
  | .vec xs => .vec (xs.map (concrete σ))

/-- A concrete value realizes a symbolic value under `σ`. -/
def MatchVal (σ : Nat → Int) (v : SymVal) (x : Val) : Prop := x = v.concrete σ

/-- A symbolic register file: id → symbolic value. -/
abbrev SymRegs := Id → Option SymVal

/-- Symbolic memory: a list of writes, newest first, each a storage class, a
symbolic address and a symbolic value. -/
abbrev SMem := List (StorageClass × SymExpr × SymVal)

/-- The concrete memory a symbolic write list stands for: the newest write at an
address wins. -/
def SMem.concrete (σ : Nat → Int) : SMem → Mem
  | [] => fun _ _ => none
  | (sc, e, v) :: rest =>
    updMem (concrete σ rest) sc (e.eval σ).toNat (some (v.concrete σ))

/-- Add a write to symbolic memory (newest first). -/
def SMem.store (sm : SMem) (sc : StorageClass) (e : SymExpr) (v : SymVal) : SMem :=
  (sc, e, v) :: sm

/-- Read the newest write whose address is syntactically the read's. -/
def SMem.load (sc : StorageClass) (e : SymExpr) : SMem → Option SymVal
  | [] => none
  | (sc', e', v) :: rest => if sc' = sc ∧ e' = e then some v else load sc e rest

/-- A concrete register file realizes symbolic float values under `σ`. -/
def MatchFloat (σ : Nat → Int) (s : SymRegs) (c : Config) : Prop :=
  ∀ r w e, s r = some (.float w e) → c.vals r = some (.float (e.eval σ % 2 ^ w) w)

/-- A concrete register file realizes symbolic composite values under `σ`:
each component realizes its symbolic counterpart. -/
def MatchVec (σ : Nat → Int) (s : SymRegs) (c : Config) : Prop :=
  ∀ r xs, s r = some (.vec xs) → c.vals r = some (.vec (xs.map (SymVal.concrete σ)))

/-- A concrete register file realizes a symbolic one under `σ` (integer,
pointer, float and composite entries). -/
def MatchRegs (σ : Nat → Int) (s : SymRegs) (c : Config) : Prop :=
  (∀ r w e, s r = some (.int w e) → c.vals r = some (.int (e.eval σ % 2 ^ w) w)) ∧
    (∀ r sc a, s r = some (.ptr sc a) → c.vals r = some (.ptr sc (a.eval σ).toNat)) ∧
      (MatchFloat σ s c ∧ MatchVec σ s c)

/-- A concrete memory realizes a symbolic one under `σ`: it is the memory the
symbolic write list stands for. -/
def MatchMem (σ : Nat → Int) (sm : SMem) (c : Config) : Prop :=
  c.mem = sm.concrete σ

/-- A concrete configuration realizes a symbolic register file and memory. -/
def Match (σ : Nat → Int) (s : SymRegs) (sm : SMem) (c : Config) : Prop :=
  MatchRegs σ s c ∧ MatchMem σ sm c

/-- Every symbolic register value is realized by its concrete value. -/
theorem MatchRegs.concrete {σ : Nat → Int} {s : SymRegs} {c : Config} (h : MatchRegs σ s c)
    {r : Id} {v : SymVal} (hv : s r = some v) : c.vals r = some (v.concrete σ) := by
  cases v with
  | int w e => simpa [SymVal.concrete] using h.1 r w e hv
  | ptr sc a => simpa [SymVal.concrete] using h.2.1 r sc a hv
  | float w e => simpa [SymVal.concrete] using h.2.2.1 r w e hv
  | vec xs => simpa [SymVal.concrete] using h.2.2.2 r xs hv

/-- Reading a list of registers symbolically and concretely agrees:
the concrete reads realize the symbolic ones positionally. -/
theorem List.mapM_concrete {σ : Nat → Int} {xs : List Id} {s : SymRegs} {c : Config}
    {vs : List SymVal} (hM : MatchRegs σ s c)
    (h : xs.mapM (fun x => s x) = some vs) :
    xs.mapM (fun x => c.vals x) = some (vs.map (SymVal.concrete σ)) := by
  induction xs generalizing vs with
  | nil =>
    simp_all [List.mapM.loop]
  | cons x xs ih =>
    cases hx : s x with
    | none => simp [List.mapM_cons, hx] at h
    | some v =>
      cases hxs : xs.mapM (fun x => s x) with
      | none => simp [List.mapM_cons, hx, hxs] at h
      | some vs' =>
        simp [List.mapM_cons, hx, hxs] at h
        subst h
        simp [hM.concrete hx, @ih vs' hxs]

/-- A register write leaves every other register's id table entry alone. -/
theorem Config.setVal_vals_ne {c : Config} {r j : Id} (h : j ≠ r) (v : Val) :
    (c.setVal r v).vals j = c.vals j := by
  simp [Config.setVal, upd, h]

/-- A memory write leaves every other address alone. -/
theorem Config.setMem_mem_ne {c : Config} {sc sc' : StorageClass} {a a' : Nat} {v : Option Val}
    (h : ¬ (sc' = sc ∧ a' = a)) : (c.setMem sc a v).mem sc' a' = c.mem sc' a' := by
  simp [Config.setMem, updMem, h]

/-- The symbolic expression of an integer binary operation (the operations not
modelled keep the left operand). -/
def SymExpr.ofIBin (w : Nat) : IOp → SymExpr → SymExpr → SymExpr
  | .add, a, b => .add a b
  | .sub, a, b => .sub a b
  | .mul, a, b => .mul a b
  | .and, a, b => .band w a b
  | .or, a, b => .bor w a b
  | .xor, a, b => .bxor w a b
  | .sdiv, a, b => .idiv w true a b
  | .udiv, a, b => .idiv w false a b
  | .smod, a, b => .imod w false a b
  | .srem, a, b => .imod w true a b
  | .umod, a, b => .imod w false a b
  | .shl, a, b => .shl a (.emod b w)
  | .shr, a, b => .shr w a b

/-- ibin ops with a symbolic expression/soundness mapping. -/
def IOp.symSupported : IOp → Bool
  | .add | .sub | .mul | .and | .or | .xor
  | .sdiv | .udiv | .smod | .srem | .umod
  | .shl | .shr => true

theorem SymExpr.ofIBin_unsupported (w : Nat) (op : IOp) (a b : SymExpr)
    (h : op.symSupported = false) : SymExpr.ofIBin w op a b = a := by
  cases op <;> simp [IOp.symSupported] at h

/-- Fold an addition of two already-simplified expressions. -/
def SymExpr.foldAdd : SymExpr → SymExpr → SymExpr
  | .const x, .const y => .const (x + y)
  | a, b => .add a b

/-- Fold a subtraction of two already-simplified expressions. -/
def SymExpr.foldSub : SymExpr → SymExpr → SymExpr
  | .const x, .const y => .const (x - y)
  | a, b => .sub a b

/-- Fold a multiplication of two already-simplified expressions. -/
def SymExpr.foldMul : SymExpr → SymExpr → SymExpr
  | .const x, .const y => .const (x * y)
  | a, b => .mul a b

/-- Constant-folding simplification, bottom-up. -/
def SymExpr.simplify : SymExpr → SymExpr
  | .const z => .const z
  | .var x => .var x
  | .add a b => .foldAdd a.simplify b.simplify
  | .sub a b => .foldSub a.simplify b.simplify
  | .mul a b => .foldMul a.simplify b.simplify
  | .band w a b => .band w a.simplify b.simplify
  | .bor w a b => .bor w a.simplify b.simplify
  | .bxor w a b => .bxor w a.simplify b.simplify
  | .ite c t f => .ite c.simplify t.simplify f.simplify
  | .fadd w a b => .fadd w a.simplify b.simplify
  | .fsub w a b => .fsub w a.simplify b.simplify
  | .fmul w a b => .fmul w a.simplify b.simplify
  | .fdiv w a b => .fdiv w a.simplify b.simplify
  | .fext w inst a => .fext w inst a.simplify
  | .fclamp w x lo hi => .fclamp w x.simplify lo.simplify hi.simplify
  | .fext2 w inst a b => .fext2 w inst a.simplify b.simplify
  | .ffma w a b c => .ffma w a.simplify b.simplify c.simplify
  | .iumin w a b => .iumin w a.simplify b.simplify
  | .cvtF kind ws wd a => .cvtF kind ws wd a.simplify
  | .fcmp c w a b => .fcmp c w a.simplify b.simplify
  | .fneg w a => .fneg w a.simplify
  | .shl a b => .shl a.simplify b.simplify
  | .emod a w => .emod a.simplify w
  | .idiv w trunc a b => .idiv w trunc a.simplify b.simplify
  | .imod w trunc a b => .imod w trunc a.simplify b.simplify
  | .shr w a b => .shr w a.simplify b.simplify
  | .icmp w c a b => .icmp w c a.simplify b.simplify

/-- Simplify a register value's expression. -/
def SymVal.simplify : SymVal → SymVal
  | .int w e => .int w e.simplify
  | .ptr sc a => .ptr sc a
  | .float w e => .float w e.simplify
  | .vec xs => .vec xs

/-- Simplify every register value. -/
def SymRegs.simplify (s : SymRegs) : SymRegs :=
  fun r => (s r).map SymVal.simplify

/-- The componentwise symbolic counterpart of `Val.zipIBin`: pairs the
components, keeping only same-width integer pairs (the operation's
width is the pair's own, as in the scalar `symIBin`). -/
def SymVal.zipOfIBin (op : IOp) : List SymVal → List SymVal → Option (List SymVal)
  | [], [] => some []
  | .int w1 e1 :: xs, .int w2 e2 :: ys =>
    if w1 = w2 then
      (zipOfIBin op xs ys).map fun zs => .int w1 (SymExpr.ofIBin w1 op e1 e2) :: zs
    else none
  | _, _ => none

/-- Symbolic integer binary operation on registers (simplifies operand expressions). -/
def SymRegs.symIBin (s : SymRegs) (op : IOp) (r a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.int wa ea), some (.int _ eb) => upd s r (some (.int wa (SymExpr.ofIBin wa op ea eb)))
  | some (.vec xs), some (.vec ys) =>
    match SymVal.zipOfIBin op xs ys with
    | some vs => upd s r (some (.vec vs))
    | none => s
  | _, _ => s

theorem SymRegs.symIBin_eq {s : SymRegs} {op : IOp} {r a b : Id} {wa wb : Nat}
    {ea eb : SymExpr}
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb)) :
    s.symIBin op r a b = upd s r (some (.int wa (SymExpr.ofIBin wa op ea.simplify eb.simplify))) := by
  simp [SymRegs.symIBin, ha, hb, SymVal.simplify]

/-- The modular sum does not depend on the operands' representatives. -/
theorem emod_add (w : Nat) (x y : Int) :
    (x % (2 : Int) ^ w + y % (2 : Int) ^ w) % (2 : Int) ^ w = (x + y) % (2 : Int) ^ w :=
  (Int.add_emod x y ((2 : Int) ^ w)).symm

/-- The modular difference does not depend on the operands' representatives. -/
theorem emod_sub (w : Nat) (x y : Int) :
    (x % (2 : Int) ^ w - y % (2 : Int) ^ w) % (2 : Int) ^ w = (x - y) % (2 : Int) ^ w :=
  (Int.sub_emod x y ((2 : Int) ^ w)).symm

/-- The modular product does not depend on the operands' representatives. -/
theorem emod_mul (w : Nat) (x y : Int) :
    ((x % (2 : Int) ^ w) * (y % (2 : Int) ^ w)) % (2 : Int) ^ w = (x * y) % (2 : Int) ^ w :=
  (Int.mul_emod x y ((2 : Int) ^ w)).symm

private theorem toNat_emod_lt (x : Int) (w : Nat) : (x % (2 : Int) ^ w).toNat < 2 ^ w := by
  have hpos : (0 : Int) < (2 : Int) ^ w := by positivity
  have hnn : 0 ≤ x % (2 : Int) ^ w := Int.emod_nonneg _ (Int.ne_of_gt hpos)
  have hlt : x % (2 : Int) ^ w < (2 : Int) ^ w := Int.emod_lt_of_pos x hpos
  have h2 : ((2 ^ w : Nat) : Int) = (2 : Int) ^ w := by norm_cast
  have hlt' : x % (2 : Int) ^ w < ((2 ^ w : Nat) : Int) := by rw [h2]; exact hlt
  exact (Int.toNat_lt hnn).mpr hlt'

private theorem emod_nat_land (w : Nat) (x y : Int) :
    ((Int.ofNat (Nat.land ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat))) % (2 : Int) ^ w)
      = (Int.ofNat (Nat.land ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat))) := by
  have hlt : Nat.land ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat) < 2 ^ w :=
    Nat.and_lt_two_pow _ (toNat_emod_lt y w)
  have hnn : (0 : Int) ≤ ((Nat.land ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat) : Nat) : Int) := Int.natCast_nonneg _
  have hlt' : ((Nat.land ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat) : Nat) : Int) < (2 : Int) ^ w := by
    rw [show (2 : Int) ^ w = ((2 ^ w : Nat) : Int) by norm_cast]; exact Int.ofNat_lt.mpr hlt
  exact Int.emod_eq_of_lt hnn hlt'

@[simp] theorem SymExpr.eval_foldAdd (σ : Nat → Int) (a b : SymExpr) :
    (SymExpr.foldAdd a b).eval σ = a.eval σ + b.eval σ := by
  cases a <;> cases b <;> simp [SymExpr.foldAdd, SymExpr.eval]

@[simp] theorem SymExpr.eval_foldSub (σ : Nat → Int) (a b : SymExpr) :
    (SymExpr.foldSub a b).eval σ = a.eval σ - b.eval σ := by
  cases a <;> cases b <;> simp [SymExpr.foldSub, SymExpr.eval]

@[simp] theorem SymExpr.eval_foldMul (σ : Nat → Int) (a b : SymExpr) :
    (SymExpr.foldMul a b).eval σ = a.eval σ * b.eval σ := by
  cases a <;> cases b <;> simp [SymExpr.foldMul, SymExpr.eval]

/-- **Simplification is sound**: the folded expression evaluates to the same
value. -/
theorem SymExpr.eval_simplify (σ : Nat → Int) : ∀ e : SymExpr, e.simplify.eval σ = e.eval σ
  | .const z => rfl
  | .var x => rfl
  | .add a b => by
    simp only [SymExpr.simplify, SymExpr.eval_foldAdd,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
    rfl
  | .sub a b => by
    simp only [SymExpr.simplify, SymExpr.eval_foldSub,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
    rfl
  | .mul a b => by
    simp only [SymExpr.simplify, SymExpr.eval_foldMul,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
    rfl
  | .band w a b => by
    simp only [SymExpr.simplify, SymExpr.eval, SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .bor w a b => by
    simp only [SymExpr.simplify, SymExpr.eval, SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .bxor w a b => by
    simp only [SymExpr.simplify, SymExpr.eval, SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .ite c t f => by
    simp only [SymExpr.simplify, SymExpr.eval, SymExpr.eval_simplify σ c,
      SymExpr.eval_simplify σ t, SymExpr.eval_simplify σ f]
  | .fadd w a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .fsub w a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .fmul w a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .fext w inst a => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a]
  | .fclamp w x lo hi => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ x, SymExpr.eval_simplify σ lo,
      SymExpr.eval_simplify σ hi]
  | .fext2 w inst a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .ffma w a b c => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b,
      SymExpr.eval_simplify σ c]
  | .iumin w a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .cvtF kind ws wd a => by
    simp only [SymExpr.simplify, SymExpr.eval, SymExpr.eval_simplify σ a]
  | .fcmp c w a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .fneg w a => by
    simp only [SymExpr.simplify, SymExpr.eval, SymExpr.eval_simplify σ a]
  | .fdiv w a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .shl a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .emod a w => by
    simp only [SymExpr.simplify, SymExpr.eval, SymExpr.eval_simplify σ a]
  | .idiv _ _ a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .imod _ _ a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .shr _ a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]
  | .icmp _ _ a b => by
    simp only [SymExpr.simplify, SymExpr.eval,
      SymExpr.eval_simplify σ a, SymExpr.eval_simplify σ b]

theorem SymVal.concrete_simplify (σ : Nat → Int) (v : SymVal) :
    v.simplify.concrete σ = v.concrete σ := by
  cases v <;> simp [SymVal.simplify, SymVal.concrete, SymExpr.eval_simplify]

/-- Descend a symbolic value by literal indices to a sub-value. -/
def SymVal.extract : List Nat → SymVal → Option SymVal
  | [], v => some v
  | i :: is, .vec xs => (xs[i]?).bind (extract is)
  | _, _ => none

/-- Replace the sub-value at the literal indices inside a symbolic composite. -/
def SymVal.insert : List Nat → SymVal → SymVal → Option SymVal
  | [], _dst, src => some src
  | i :: is, .vec xs, src =>
    (xs[i]?).bind fun child =>
      (insert is child src).map fun v' => .vec (xs.set i v')
  | _, _, _ => none

/-- Extraction commutes with concretization: descending a symbolic value
realizes descending its concrete value. -/
theorem SymVal.extract_concrete (σ : Nat → Int) (idx : List Nat) (v : SymVal) :
    (SymVal.extract idx v).map (SymVal.concrete σ) =
      Val.extract idx (v.concrete σ) := by
  induction idx generalizing v with
  | nil => simp [SymVal.extract, Val.extract]
  | cons i is ih =>
    cases v with
    | int w e => simp [SymVal.extract, Val.extract, SymVal.concrete]
    | ptr sc a => simp [SymVal.extract, Val.extract, SymVal.concrete]
    | float w e => simp [SymVal.extract, Val.extract, SymVal.concrete]
    | vec xs =>
      simp only [SymVal.concrete, SymVal.extract, Val.extract]
      cases h : xs[i]? with
      | none => simp [h, List.getElem?_map]
      | some child =>
        simp [h, List.getElem?_map, Option.map_some, Option.bind_some, ih]

/-- Insertion commutes with concretization: replacing inside a symbolic
value realizes replacing inside its concrete value. -/
theorem SymVal.insert_concrete (σ : Nat → Int) (idx : List Nat) (dst src : SymVal) :
    (SymVal.insert idx dst src).map (SymVal.concrete σ) =
      Val.insert idx (dst.concrete σ) (src.concrete σ) := by
  induction idx generalizing dst src with
  | nil => simp [SymVal.insert, Val.insert]
  | cons i is ih =>
    cases dst with
    | int w e => simp [SymVal.insert, Val.insert, SymVal.concrete]
    | ptr sc a => simp [SymVal.insert, Val.insert, SymVal.concrete]
    | float w e => simp [SymVal.insert, Val.insert, SymVal.concrete]
    | vec xs =>
      simp only [SymVal.concrete, SymVal.insert, Val.insert]
      cases h : xs[i]? with
      | none => simp [h, List.getElem?_map]
      | some child =>
        simp only [h, Option.bind_some, Option.map_some, List.getElem?_map]
        have hcomp : (SymVal.concrete σ ∘ (fun v' => SymVal.vec (xs.set i v'))) =
            ((fun w : Val => Val.vec (((xs.map (SymVal.concrete σ)).set i w))) ∘
              SymVal.concrete σ) := by
          funext v'
          simp [Function.comp, SymVal.concrete, List.map_set]
        rw [Option.map_map, hcomp, ← Option.map_map, ih]

private theorem emod_nat_lor (w : Nat) (x y : Int) :
    ((Int.ofNat (Nat.lor ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat))) % (2 : Int) ^ w)
      = (Int.ofNat (Nat.lor ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat))) := by
  have hlt : Nat.lor ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat) < 2 ^ w :=
    Nat.or_lt_two_pow (toNat_emod_lt x w) (toNat_emod_lt y w)
  have hnn : (0 : Int) ≤ ((Nat.lor ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat) : Nat) : Int) := Int.natCast_nonneg _
  have hlt' : ((Nat.lor ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat) : Nat) : Int) < (2 : Int) ^ w := by
    rw [show (2 : Int) ^ w = ((2 ^ w : Nat) : Int) by norm_cast]; exact Int.ofNat_lt.mpr hlt
  exact Int.emod_eq_of_lt hnn hlt'

private theorem emod_nat_xor (w : Nat) (x y : Int) :
    ((Int.ofNat (Nat.xor ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat))) % (2 : Int) ^ w)
      = (Int.ofNat (Nat.xor ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat))) := by
  have hlt : Nat.xor ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat) < 2 ^ w :=
    Nat.xor_lt_two_pow (toNat_emod_lt x w) (toNat_emod_lt y w)
  have hnn : (0 : Int) ≤ ((Nat.xor ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat) : Nat) : Int) := Int.natCast_nonneg _
  have hlt' : ((Nat.xor ((x % 2 ^ w).toNat) ((y % 2 ^ w).toNat) : Nat) : Int) < (2 : Int) ^ w := by
    rw [show (2 : Int) ^ w = ((2 ^ w : Nat) : Int) by norm_cast]; exact Int.ofNat_lt.mpr hlt
  exact Int.emod_eq_of_lt hnn hlt'

/-- **Step soundness for `OpIAdd`/`OpISub`/`OpIMul`.** If the symbolic register
file and memory match the concrete configuration, the concrete integer binary
operation succeeds, and the operation is one of the three modelled ones, then
the symbolic successor matches the concrete successor. -/
theorem symIBin_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {sg : Bool} {op : IOp} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .add ∨ op = .sub ∨ op = .mul)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    Match σ (s.symIBin op r a b) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.1 a wa ea ha
  have hcb : c.vals b = some (.int (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.1 b wb eb hb
  rcases hop with rfl | rfl | rfl <;>
    simp only [exec, hty, hca, hcb, ite_true, true_and, intBin] at hexec
  · cases hexec
    refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
        rw [Config.setVal_vals, hwa]
        simp only [SymExpr.ofIBin, SymExpr.eval, SymExpr.eval_simplify]
        exact congrArg (fun z => some (Val.int z w)) (emod_add w (ea.eval σ) (eb.eval σ))
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.1 j w' e' hj
    · intro j sc a' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.1 j sc a' hj
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.1 j w' e' hj
    · intro j xs hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.2 j xs hj
  · cases hexec
    refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
        rw [Config.setVal_vals, hwa]
        simp only [SymExpr.ofIBin, SymExpr.eval, SymExpr.eval_simplify]
        exact congrArg (fun z => some (Val.int z w)) (emod_sub w (ea.eval σ) (eb.eval σ))
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.1 j w' e' hj
    · intro j sc a' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.1 j sc a' hj
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.1 j w' e' hj
    · intro j xs hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.2 j xs hj
  · cases hexec
    refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
        rw [Config.setVal_vals, hwa]
        simp only [SymExpr.ofIBin, SymExpr.eval, SymExpr.eval_simplify]
        exact congrArg (fun z => some (Val.int z w)) (emod_mul w (ea.eval σ) (eb.eval σ))
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.1 j w' e' hj
    · intro j sc a' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.1 j sc a' hj
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.1 j w' e' hj
    · intro j xs hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.2 j xs hj

/-- Step soundness for bitwise `OpIAnd`/`OpIOr`/`OpIXor`. -/
theorem symIBin_bitwise_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {sg : Bool} {op : IOp} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .and ∨ op = .or ∨ op = .xor)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    Match σ (s.symIBin op r a b) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.1 a wa ea ha
  have hcb : c.vals b = some (.int (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.1 b wb eb hb
  rcases hop with rfl | rfl | rfl <;>
    simp only [exec, hty, hca, hcb, ite_true, true_and, intBin] at hexec
  · cases hexec
    refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
        rw [Config.setVal_vals, hwa]
        simp only [SymExpr.eval, SymExpr.ofIBin, SymExpr.eval_simplify]
        congr 1
        have hem : ∀ z : Int, (z % (2 : Int) ^ w % (2 : Int) ^ w) = (z % (2 : Int) ^ w) := by
          intro z; exact Int.emod_emod_of_dvd z (dvd_refl _)
        simp only [hem]
        rfl
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.1 j w' e' hj
    · intro j sc a' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.1 j sc a' hj
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.1 j w' e' hj
    · intro j xs hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.2 j xs hj
  · cases hexec
    refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
        rw [Config.setVal_vals, hwa]
        simp only [SymExpr.eval, SymExpr.ofIBin, SymExpr.eval_simplify]
        congr 1
        have hem : ∀ z : Int, (z % (2 : Int) ^ w % (2 : Int) ^ w) = (z % (2 : Int) ^ w) := by
          intro z; exact Int.emod_emod_of_dvd z (dvd_refl _)
        simp only [hem]
        -- goal: ↑(Nat.lor ...) % 2^w = Int.ofNat (Nat.lor ...) % 2^w
        rfl
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.1 j w' e' hj
    · intro j sc a' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.1 j sc a' hj
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.1 j w' e' hj
    · intro j xs hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.2 j xs hj
  · cases hexec
    refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
        rw [Config.setVal_vals, hwa]
        simp only [SymExpr.eval, SymExpr.ofIBin, SymExpr.eval_simplify]
        congr 1
        have hem : ∀ z : Int, (z % (2 : Int) ^ w % (2 : Int) ^ w) = (z % (2 : Int) ^ w) := by
          intro z; exact Int.emod_emod_of_dvd z (dvd_refl _)
        simp only [hem]
        -- goal: ↑(Nat.xor ...) % 2^w = Int.ofNat (Nat.xor ...) % 2^w
        rfl
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.1 j w' e' hj
    · intro j sc a' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.1 j sc a' hj
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.1 j w' e' hj
    · intro j xs hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr; rw [upd_same] at hj; cases hj
      · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.2 j xs hj

/-- A memory write leaves every other address alone. -/
theorem updMem_ne {mem : Mem} {sc sc' : StorageClass} {a a' : Nat} {v : Option Val}
    (h : ¬ (sc' = sc ∧ a' = a)) : updMem mem sc a v sc' a' = mem sc' a' := by
  simp [updMem, h]

/-- Symbolic addresses are stable in a memory: they are nonnegative and
syntactically distinct whenever they are concretely distinct. -/
def SMem.Stable (σ : Nat → Int) (sm : SMem) (ae : SymExpr) : Prop :=
  (∀ q ∈ sm, 0 ≤ q.2.1.eval σ) ∧ 0 ≤ ae.eval σ ∧
    (∀ q ∈ sm, q.2.1.eval σ = ae.eval σ → q.2.1 = ae)

/-- A load from the symbolic write list reads the concrete value of the newest
write at the address (given stable addresses). -/
theorem SMem.load_concrete {σ : Nat → Int} :
    ∀ (sm : SMem) (sc : StorageClass) (ae : SymExpr) (v : SymVal),
      sm.load sc ae = some v → SMem.Stable σ sm ae →
      sm.concrete σ sc (ae.eval σ).toNat = some (v.concrete σ)
  | [], sc, ae, v, h, _ => by simp [SMem.load] at h
  | (sc', e', v') :: rest, sc, ae, v, h, hs => by
    obtain ⟨hnn, hae, hna⟩ := hs
    have hnnq : 0 ≤ e'.eval σ := hnn (sc', e', v') (List.mem_cons_self ..)
    have hnn' : ∀ q ∈ rest, 0 ≤ q.2.1.eval σ := fun q hq => hnn q (List.mem_cons_of_mem _ hq)
    have hna' : ∀ q ∈ rest, q.2.1.eval σ = ae.eval σ → q.2.1 = ae :=
      fun q hq => hna q (List.mem_cons_of_mem _ hq)
    simp only [SMem.load] at h
    by_cases hcase : sc' = sc ∧ e' = ae
    · obtain ⟨rfl, rfl⟩ := hcase
      simp only [if_true, Option.some.injEq] at h
      cases h
      rw [SMem.concrete]
      exact updMem_same _ _ _ _
    · have hrest : SMem.load sc ae rest = some v := by
        simpa [hcase] using h
      have ih := SMem.load_concrete rest sc ae v hrest ⟨hnn', hae, hna'⟩
      rw [SMem.concrete]
      rw [updMem_ne]
      · exact ih
      · rintro ⟨hsc, haddr⟩
        have h1 : ((ae.eval σ).toNat : Int) = ae.eval σ := Int.toNat_of_nonneg hae
        have h2 : ((e'.eval σ).toNat : Int) = e'.eval σ := Int.toNat_of_nonneg hnnq
        have hcast : ((ae.eval σ).toNat : Int) = ((e'.eval σ).toNat : Int) := by
          exact_mod_cast haddr
        rw [h1, h2] at hcast
        have hne : e' ≠ ae := fun he => hcase ⟨hsc.symm, he⟩
        exact hne (hna (sc', e', v') (List.mem_cons_self ..) hcast.symm)

/-- Symbolic `OpLoad`: if the pointer's symbolic address has a write in
symbolic memory, the loaded value becomes the result. -/
def SymRegs.symLoad (s : SymRegs) (sm : SMem) (r p : Id) : SymRegs :=
  match s p with
  | some (.ptr sc ae) =>
    match sm.load sc ae with
    | some v => upd s r (some v)
    | none => s
  | _ => s

theorem SymRegs.symLoad_eq {s : SymRegs} {sm : SMem} {r p : Id}
    {sc : StorageClass} {ae : SymExpr} {v : SymVal}
    (hp : s p = some (.ptr sc ae)) (hv : sm.load sc ae = some v) :
    s.symLoad sm r p = upd s r (some v) := by
  simp [SymRegs.symLoad, hp, hv]

/-- **Step soundness for `OpLoad`.** -/
theorem symLoad_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r p : Id} {sc : StorageClass} {ae : SymExpr} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : Match σ s sm c)
    (hp : s p = some (.ptr sc ae))
    (hv : sm.load sc ae = some (.int w e))
    (hty : c.types ty = some (.int w sg))
    (hs : SMem.Stable σ sm ae)
    (hexec : exec (.load ty r p) c = .next c') :
    Match σ (s.symLoad sm r p) sm c' := by
  have hcp : c.vals p = some (.ptr sc (ae.eval σ).toNat) := hM.1.2.1 p sc ae hp
  have hcm : c.mem sc (ae.eval σ).toNat = some (.int (e.eval σ % 2 ^ w) w) := by
    rw [hM.2]
    simpa [SymVal.concrete] using SMem.load_concrete sm sc ae (.int w e) hv hs
  simp only [exec, hty, hcp, hcm] at hexec
  rw [show (SpvTy.int w sg).fits (Val.int (e.eval σ % 2 ^ w) w) = true by
    simp [SpvTy.fits]] at hexec
  simp only [ite_true, true_and] at hexec
  cases hexec
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    rw [SymRegs.symLoad_eq hp hv] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc' a' hj
    rw [SymRegs.symLoad_eq hp hv] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc' a' hj
  · intro j w' e' hj
    rw [SymRegs.symLoad_eq hp hv] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j w' e' hj
  · intro j xs hj
    rw [SymRegs.symLoad_eq hp hv] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs hj

/-- **Step soundness for `OpLoad` of a pointer value.** -/
theorem symLoad_ptr_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r p : Id} {sc : StorageClass} {ae : SymExpr} {scv : StorageClass} {av : SymExpr}
    {pointee : Id}
    (hM : Match σ s sm c)
    (hp : s p = some (.ptr sc ae))
    (hv : sm.load sc ae = some (.ptr scv av))
    (hty : c.types ty = some (.pointer scv pointee))
    (hs : SMem.Stable σ sm ae)
    (hexec : exec (.load ty r p) c = .next c') :
    Match σ (s.symLoad sm r p) sm c' := by
  have hcp : c.vals p = some (.ptr sc (ae.eval σ).toNat) := hM.1.2.1 p sc ae hp
  have hcm : c.mem sc (ae.eval σ).toNat = some (.ptr scv (av.eval σ).toNat) := by
    rw [hM.2]
    simpa [SymVal.concrete] using SMem.load_concrete sm sc ae (.ptr scv av) hv hs
  simp only [exec, hty, hcp, hcm] at hexec
  rw [show (SpvTy.pointer scv pointee).fits (Val.ptr scv (av.eval σ).toNat) = true by
    simp [SpvTy.fits]] at hexec
  simp only [ite_true, true_and] at hexec
  cases hexec
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    rw [SymRegs.symLoad_eq hp hv] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc' a' hj
    rw [SymRegs.symLoad_eq hp hv] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc' a' hj
  · intro j w' e' hj
    rw [SymRegs.symLoad_eq hp hv] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j w' e' hj
  · intro j xs hj
    rw [SymRegs.symLoad_eq hp hv] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs hj

/-- Symbolic `OpStore`: writes the symbolic value into symbolic memory. -/
def SymRegs.symStore (s : SymRegs) (sm : SMem) (p v : Id) : SMem :=
  match s p, s v with
  | some (.ptr sc ae), some vv => sm.store sc ae vv
  | _, _ => sm

theorem SymRegs.symStore_eq {s : SymRegs} {sm : SMem} {p v : Id}
    {sc : StorageClass} {ae : SymExpr} {vv : SymVal}
    (hp : s p = some (.ptr sc ae)) (hv : s v = some vv) :
    s.symStore sm p v = sm.store sc ae vv := by
  simp [SymRegs.symStore, hp, hv]

/-- **Step soundness for `OpStore`.** -/
theorem symStore_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {p v : Id} {sc : StorageClass} {ae : SymExpr} {vv : SymVal}
    (hM : Match σ s sm c)
    (hp : s p = some (.ptr sc ae))
    (hv : s v = some vv)
    (hexec : exec (.store p v) c = .next c') :
    Match σ s (s.symStore sm p v) c' := by
  have hcp : c.vals p = some (.ptr sc (ae.eval σ).toNat) := hM.1.2.1 p sc ae hp
  have hcv : c.vals v = some (vv.concrete σ) := by simpa [SymVal.concrete] using hM.1.concrete hv
  simp only [exec, hcp, hcv] at hexec
  cases hexec
  refine ⟨hM.1, ?_⟩
  rw [SymRegs.symStore_eq hp hv]
  show updMem c.mem sc (ae.eval σ).toNat (some (vv.concrete σ)) =
    updMem (sm.concrete σ) sc (ae.eval σ).toNat (some (vv.concrete σ))
  rw [hM.2]

/-! ### Branch/merge

A merged expression is sound when both branches agree with the same concrete
value: `ite` evaluates to one of them. -/

/-- The merged (conditional) expression evaluates to the concrete value when
both branches do. -/
theorem ite_eval_correct {σ : Nat → Int} {cond t f : SymExpr} {z : Int} {w : Nat}
    (ht : z = t.eval σ % 2 ^ w) (hf : z = f.eval σ % 2 ^ w) :
    z = (SymExpr.ite cond t f).eval σ % 2 ^ w := by
  rw [SymExpr.eval_ite]
  split
  · exact hf
  · exact ht

/-- Merge two symbolic values under a condition: an `ite` expression when both
are integers of the same width. -/
def SymVal.merge (cond : SymExpr) : SymVal → SymVal → Option SymVal
  | .int w e1, .int w' e2 => if w = w' then some (.int w (.ite cond e1 e2)) else none
  | _, _ => none

/-- Merging two integers of the same width gives the conditional expression. -/
@[simp] theorem SymVal.merge_int_int (cond : SymExpr) (w : Nat) (e1 e2 : SymExpr) :
    SymVal.merge cond (.int w e1) (.int w e2) = some (.int w (.ite cond e1 e2)) := by
  simp [SymVal.merge]

/-- A merged value, if any, is an integer. -/
theorem SymVal.merge_int_or_none {cond : SymExpr} {v1 v2 v : SymVal}
    (h : SymVal.merge cond v1 v2 = some v) : ∃ w e, v = .int w e := by
  cases v1 with
  | int w1 e1 =>
    cases v2 with
    | int w2 e2 =>
      by_cases hw : w1 = w2
      · rw [hw] at h
        rw [SymVal.merge_int_int] at h
        cases h
        exact ⟨_, _, rfl⟩
      · simp only [SymVal.merge] at h
        rw [if_neg hw] at h
        cases h
    | ptr sc2 a2 => cases h
    | float w2 e2 => cases h
    | vec xs2 => cases h
  | ptr sc1 a1 => cases v2 <;> cases h
  | float w1 e1 => cases v2 <;> cases h
  | vec xs1 => cases v2 <;> cases h

/-- A merged integer value is sound: if both branches evaluate to the same
concrete `w`-bit value, the merged value does too. -/
theorem SymVal.merge_int_sound {σ : Nat → Int} {cond e1 e2 : SymExpr} {w : Nat}
    {v : SymVal} {z : Int}
    (h : SymVal.merge cond (.int w e1) (.int w e2) = some v)
    (h1 : z = e1.eval σ % 2 ^ w) (h2 : z = e2.eval σ % 2 ^ w) :
    ∃ e, v = .int w e ∧ z = e.eval σ % 2 ^ w := by
  rw [SymVal.merge_int_int] at h
  cases h
  exact ⟨_, rfl, ite_eval_correct h1 h2⟩

/-- Merge two symbolic register files under a path condition: a register keeps
a value only when both sides define it, and then only the merged value. -/
def SymRegs.merge (cond : SymExpr) (s1 s2 : SymRegs) : SymRegs :=
  fun r =>
    match s1 r, s2 r with
    | some v1, some v2 => SymVal.merge cond v1 v2
    | _, _ => none

/-- **Merge soundness.** If both symbolic register files match the same concrete
configuration, then their merge under any condition matches it too: the
conditional expression agrees with the concrete value on both branches. -/
theorem merge_matchRegs_sound {σ : Nat → Int} {cond : SymExpr} {s1 s2 : SymRegs}
    {c : Config} (h1 : MatchRegs σ s1 c) (h2 : MatchRegs σ s2 c) :
    MatchRegs σ (s1.merge cond s2) c := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro r w e h
    unfold SymRegs.merge at h
    cases h1r : s1 r with
    | none => simp [h1r] at h
    | some v1 =>
      cases h2r : s2 r with
      | none => simp [h1r, h2r] at h
      | some v2 =>
        simp only [h1r, h2r] at h
        cases v1 with
        | int w1 e1 =>
          cases v2 with
          | int w2 e2 =>
            by_cases hw : w1 = w2
            · rw [hw] at h
              rw [SymVal.merge_int_int] at h
              injection h with h'
              injection h' with hw' he'
              rw [← hw', ← he']
              have hc1 := h1.1 r w1 e1 h1r
              rw [hw] at hc1
              have hc2 := h2.1 r w2 e2 h2r
              rw [hc1] at hc2
              have hz : e1.eval σ % 2 ^ w2 = e2.eval σ % 2 ^ w2 := by
                injection hc2 with h'
                injection h' with h'' _
              rw [hc1]
              exact congrArg (fun z => some (Val.int z w2)) (ite_eval_correct rfl hz)
            · simp only [SymVal.merge] at h
              rw [if_neg hw] at h
              cases h
          | ptr sc2 a2 => cases h
          | float w2 e2 => cases h
          | vec xs2 => cases h
        | ptr sc1 a1 => cases v2 <;> cases h
        | float w1 e1 => cases v2 <;> cases h
        | vec xs1 => cases v2 <;> cases h
  · intro r sc a h
    unfold SymRegs.merge at h
    cases h1r : s1 r with
    | none => simp [h1r] at h
    | some v1 =>
      cases h2r : s2 r with
      | none => simp [h1r, h2r] at h
      | some v2 =>
        simp only [h1r, h2r] at h
        obtain ⟨w, e, he⟩ := SymVal.merge_int_or_none h
        cases he
  · intro r w e h
    unfold SymRegs.merge at h
    cases h1r : s1 r with
    | none => simp [h1r] at h
    | some v1 =>
      cases h2r : s2 r with
      | none => simp [h1r, h2r] at h
      | some v2 =>
        simp only [h1r, h2r] at h
        obtain ⟨w', e', he⟩ := SymVal.merge_int_or_none h
        cases he

  · intro r xs h
    unfold SymRegs.merge at h
    cases h1r : s1 r with
    | none => simp [h1r] at h
    | some v1 =>
      cases h2r : s2 r with
      | none => simp [h1r, h2r] at h
      | some v2 =>
        simp only [h1r, h2r] at h
        obtain ⟨w, e, he⟩ := SymVal.merge_int_or_none h
        cases he

/-! ### Symbolic floats

`SymVal.float` carries a bit-pattern expression; `symFAdd`, `symFSub`,
`symFMul` and `symFDiv` are the symbolic `OpFAdd`/`OpFSub`/`OpFMul`/
`OpFDiv`, and their `_sound` theorems prove a successful concrete step
is matched, using `floatBin_emod_x`, `floatBin_emod_y` and
`floatBin_range`. -/


/-- The float operations as symbolic expressions: each `FOp` maps to
its own symbolic constructor (`fadd`/`fsub`/`fmul`/`fdiv`), so the
symbolic mirror of `exec`'s `floatBin` is faithful for all four
operations. -/
def SymExpr.ofFOp (w : Nat) : FOp → SymExpr → SymExpr → SymExpr
  | .add, a, b => .fadd w a b
  | .sub, a, b => .fsub w a b
  | .mul, a, b => .fmul w a b
  | .div, a, b => .fdiv w a b

/-- The symbolic dot expression: pairwise products summed (the unpacked
reading; a length mismatch truncates to the sum built so far, which the
guards rule out). -/
def SymExpr.dotSum : List SymExpr → List SymExpr → SymExpr
  | a :: as, b :: bs => .add (.mul a b) (dotSum as bs)
  | _, _ => .const 0

/-- Byte `k` (little-endian) of a 32-bit word, mirroring `packedBytes`:
the word reduced mod 2^32, divided by `256 ^ k`, reduced mod 256. The
divisor is a closed `const`, so each byte is a closed term once the word
is. -/
def SymExpr.packedByte (k : Nat) (e : SymExpr) : SymExpr :=
  .emod (.idiv 32 false e (.const (256 ^ k))) 8

/-- A packed-dot byte, sign-extended for the signed reading (mirroring
`sbyte`): the unsigned reading takes the byte as-is. The comparison is
unsigned at width 32 on a value already in `[0, 256)`, so it decides the
same proposition as `sbyte`'s `b < 128`. -/
def SymExpr.sgbyte (sg : Bool) (b : SymExpr) : SymExpr :=
  if sg then .ite (.icmp 32 .ult b (.const 128)) b (.sub b (.const 256))
  else b

/-- The byte-wise product sum of one component pair (the packed 4×8
reading): four little-endian bytes of each operand, optionally
sign-extended, pairwise products summed — mirroring `sumZipProd` over
`packedBytes` (including the trailing `+ 0` of the empty tail). -/
def SymExpr.packedPair (sg : Bool) (a b : SymExpr) : SymExpr :=
  let f : Nat → SymExpr := fun k =>
    .mul (SymExpr.sgbyte sg (SymExpr.packedByte k a))
      (SymExpr.sgbyte sg (SymExpr.packedByte k b))
  .add (f 0) (.add (f 1) (.add (f 2) (.add (f 3) (.const 0))))

/-- The packed symbolic dot over component lists, mirroring
`dotProdPacked`: per component pair the byte-wise product sum, then over
all pairs (a length mismatch truncates to the sum built so far, which the
guards rule out). -/
def SymExpr.dotSumPacked (sg : Bool) : List SymExpr → List SymExpr → SymExpr
  | a :: as, b :: bs => .add (SymExpr.packedPair sg a b) (SymExpr.dotSumPacked sg as bs)
  | _, _ => .const 0

/-- The componentwise symbolic float operation: pairs equal-width
float components (the result type's width is checked concretely). -/
def SymVal.zipFbinS (op : FOp) : List SymVal → List SymVal → Option (List SymVal)
  | [], [] => some []
  | .float w1 e1 :: xs, .float w2 e2 :: ys =>
    if w1 = w2 then
      (zipFbinS op xs ys).map fun zs =>
        .float w1 (SymExpr.ofFOp w1 op e1 e2) :: zs
    else none
  | _, _ => none

/-- All components are integers of width `w` (symbolic side). -/
def SymVal.allIntsW (w : Nat) : List SymVal → Bool
  | [] => true
  | .int w1 _ :: vs => if w1 = w then SymVal.allIntsW w vs else false
  | _ => false

/-- The component expressions of an all-integer list (the width check
happens first; a non-integer tail contributes nothing, which the check
rules out). -/
def SymVal.intExprs : List SymVal → List SymExpr
  | [] => []
  | .int _ e :: vs => e :: SymVal.intExprs vs
  | _ => []

/-- The componentwise symbolic dot: integer components of equal width pair
into the additive dot expression (nonempty — a head is required — equal
lengths, every component at the head's width). The packed reading mirrors
`dotResult`'s packed branch: the components must be 32-bit, and each pair
contributes the byte-wise product sum (`sg` selects the sign-extension of
the packed signed dot). -/
def SymVal.zipIDotS (sg packed : Bool) : List SymVal → List SymVal → Option SymVal
  | .int w1 e1 :: xs, .int w2 e2 :: ys =>
    if packed then
      if w1 = 32 && xs.length = ys.length &&
          SymVal.allIntsW 32 (.int w1 e1 :: xs) &&
          SymVal.allIntsW 32 (.int w2 e2 :: ys) then
        some (.int 32 (SymExpr.dotSumPacked sg
          (e1 :: SymVal.intExprs xs) (e2 :: SymVal.intExprs ys)))
      else none
    else
      if w1 = w2 && xs.length = ys.length &&
          SymVal.allIntsW w1 (.int w1 e1 :: xs) &&
          SymVal.allIntsW w1 (.int w2 e2 :: ys) then
        some (.int w1 (SymExpr.dotSum (e1 :: SymVal.intExprs xs)
          (e2 :: SymVal.intExprs ys)))
      else none
  | _, _ => none

/-- Symbolic `OpUDot`/`OpSDot` (`sg` selects the signed/unsigned byte
reading of the packed form; simplifies the operands). -/
def SymRegs.symIDot (s : SymRegs) (sg packed : Bool) (r a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.vec xs), some (.vec ys) =>
    match SymVal.zipIDotS sg packed xs ys with
    | some v => upd s r (some v)
    | none => s
  | _, _ => s

theorem SymRegs.symIDot_eq {s : SymRegs} {sg packed : Bool} {r a b : Id}
    {xs ys : List SymVal} {v : SymVal}
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hz : SymVal.zipIDotS sg packed xs ys = some v) :
    s.symIDot sg packed r a b = upd s r (some v) := by
  simp [SymRegs.symIDot, ha, hb, SymVal.simplify, hz]

/-- Symbolic `OpFAdd` (simplifies operand expressions). -/
def SymRegs.symFAdd (s : SymRegs) (r a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.float wa ea), some (.float _ eb) => upd s r (some (.float wa (.fadd wa ea eb)))
  | some (.vec xs), some (.vec ys) =>
    match SymVal.zipFbinS .add xs ys with
    | some vs => upd s r (some (.vec vs))
    | none => s
  | _, _ => s

theorem SymRegs.symFAdd_eq {s : SymRegs} {r a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb)) :
    s.symFAdd r a b = upd s r (some (.float wa (.fadd wa ea.simplify eb.simplify))) := by
  simp [SymRegs.symFAdd, ha, hb, SymVal.simplify]

theorem SymRegs.symFAdd_eq_vec {s : SymRegs} {r a b : Id} {xs ys vs : List SymVal}
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hz : SymVal.zipFbinS .add xs ys = some vs) :
    s.symFAdd r a b = upd s r (some (.vec vs)) := by
  simp [SymRegs.symFAdd, ha, hb, SymVal.simplify, hz]

/-- Symbolic `OpFSub` (simplifies operand expressions). -/
def SymRegs.symFSub (s : SymRegs) (r a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.float wa ea), some (.float _ eb) => upd s r (some (.float wa (.fsub wa ea eb)))
  | some (.vec xs), some (.vec ys) =>
    match SymVal.zipFbinS .sub xs ys with
    | some vs => upd s r (some (.vec vs))
    | none => s
  | _, _ => s

theorem SymRegs.symFSub_eq {s : SymRegs} {r a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb)) :
    s.symFSub r a b = upd s r (some (.float wa (.fsub wa ea.simplify eb.simplify))) := by
  simp [SymRegs.symFSub, ha, hb, SymVal.simplify]

theorem SymRegs.symFSub_eq_vec {s : SymRegs} {r a b : Id} {xs ys vs : List SymVal}
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hz : SymVal.zipFbinS .sub xs ys = some vs) :
    s.symFSub r a b = upd s r (some (.vec vs)) := by
  simp [SymRegs.symFSub, ha, hb, SymVal.simplify, hz]

/-- Symbolic `OpFMul` (simplifies operand expressions). -/
def SymRegs.symFMul (s : SymRegs) (r a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.float wa ea), some (.float _ eb) => upd s r (some (.float wa (.fmul wa ea eb)))
  | some (.vec xs), some (.vec ys) =>
    match SymVal.zipFbinS .mul xs ys with
    | some vs => upd s r (some (.vec vs))
    | none => s
  | _, _ => s

theorem SymRegs.symFMul_eq {s : SymRegs} {r a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb)) :
    s.symFMul r a b = upd s r (some (.float wa (.fmul wa ea.simplify eb.simplify))) := by
  simp [SymRegs.symFMul, ha, hb, SymVal.simplify]

theorem SymRegs.symFMul_eq_vec {s : SymRegs} {r a b : Id} {xs ys vs : List SymVal}
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hz : SymVal.zipFbinS .mul xs ys = some vs) :
    s.symFMul r a b = upd s r (some (.vec vs)) := by
  simp [SymRegs.symFMul, ha, hb, SymVal.simplify, hz]

/-- Symbolic `OpFDiv` (simplifies operand expressions). -/
def SymRegs.symFDiv (s : SymRegs) (r a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.float wa ea), some (.float _ eb) => upd s r (some (.float wa (.fdiv wa ea eb)))
  | some (.vec xs), some (.vec ys) =>
    match SymVal.zipFbinS .div xs ys with
    | some vs => upd s r (some (.vec vs))
    | none => s
  | _, _ => s

theorem SymRegs.symFDiv_eq {s : SymRegs} {r a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb)) :
    s.symFDiv r a b = upd s r (some (.float wa (.fdiv wa ea.simplify eb.simplify))) := by
  simp [SymRegs.symFDiv, ha, hb, SymVal.simplify]

theorem SymRegs.symFDiv_eq_vec {s : SymRegs} {r a b : Id} {xs ys vs : List SymVal}
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hz : SymVal.zipFbinS .div xs ys = some vs) :
    s.symFDiv r a b = upd s r (some (.vec vs)) := by
  simp [SymRegs.symFDiv, ha, hb, SymVal.simplify, hz]

/-- The componentwise symbolic unary GLSL application (the vector reading
of `OpExtInst`): each float component through `SymExpr.fext` at its own
width (the concrete side's strict width check aligns them). -/
def SymVal.mapFextS (inst : Nat) : List SymVal → Option (List SymVal)
  | [] => some []
  | .float w e :: vs =>
    (SymVal.mapFextS inst vs).map fun zs => .float w (SymExpr.fext w inst e) :: zs
  | _ => none

/-- The symbolic `OpAll`/`OpAny` reading of a boolean component list:
the nonzero test of each component (`icmp ne0` at its own width) folded
with an `ite` chain — `ite hd tail (const 0)` for `All` (conjunction),
`ite hd (const 1) tail` for `Any` (disjunction) — mirroring the concrete
`&&`/`||` fold of `Val.allAny`. Returns the head component's width and
the fold; `none` where a component is not an integer. -/
def SymVal.allAnyS (isAll : Bool) : List SymVal → Option (Nat × SymExpr)
  | [] => none
  | .int w e :: xs =>
    let hd := SymExpr.icmp w .ne e (.const 0)
    match xs with
    | [] => some (w, hd)
    | _ =>
      match SymVal.allAnyS isAll xs with
      | none => none
      | some (_, e') =>
        some (w, if isAll then SymExpr.ite hd e' (.const 0)
                 else SymExpr.ite hd (.const 1) e')
  | _ => none

/-- The componentwise symbolic three-operand clamp (the vector reading of
`Op.fclamp`). -/
def SymVal.mapFclampS : List SymVal → List SymVal → List SymVal → Option (List SymVal)
  | [], [], [] => some []
  | .float w e :: xs, .float _ e2 :: ys, .float _ e3 :: zs =>
    (SymVal.mapFclampS xs ys zs).map fun rs =>
      .float w (SymExpr.fclamp w e e2 e3) :: rs
  | _, _, _ => none

/-- Symbolic `OpExtInst` for the modelled GLSL.std.450 instructions
(`Exp` = 27, `Tanh` = 21): the operand's simplified float expression with the
instruction recorded (simplifies the operand, mirroring `symFAdd`). -/


def SymRegs.symFExt (s : SymRegs) (r inst a : Id) : SymRegs :=
  match (s a).map SymVal.simplify with
  | some (.float wa ea) => upd s r (some (.float wa (.fext wa inst ea)))
  | some (.vec xs) =>
    match SymVal.mapFextS inst xs with
    | some zs => upd s r (some (.vec zs))
    | none => s
  | _ => s

theorem SymRegs.symFExt_eq {s : SymRegs} {r inst a : Id} {wa : Nat} {ea : SymExpr}
    (ha : s a = some (.float wa ea)) :
    s.symFExt r inst a = upd s r (some (.float wa (.fext wa inst ea.simplify))) := by
  simp [SymRegs.symFExt, ha, SymVal.simplify]

theorem SymRegs.symFExt_eq_vec {s : SymRegs} {r inst a : Id} {xs zs : List SymVal}
    (ha : s a = some (.vec xs)) (hz : SymVal.mapFextS inst xs = some zs) :
    s.symFExt r inst a = upd s r (some (.vec zs)) := by
  simp [SymRegs.symFExt, ha, SymVal.simplify, hz]

/-- Symbolic `OpExtInst` `Clamp`: the operands' simplified float expressions
with the modelled clamp recorded (simplifies the operands, mirroring
`symFExt`; the result width is the first operand's). -/
def SymRegs.symFClamp (s : SymRegs) (r x lo hi : Id) : SymRegs :=
  match (s x).map SymVal.simplify, (s lo).map SymVal.simplify, (s hi).map SymVal.simplify with
  | some (.float w ex), some (.float _ elo), some (.float _ ehi) =>
    upd s r (some (.float w (SymExpr.fclamp w ex elo ehi)))
  | some (.vec xs), some (.vec ys), some (.vec zs) =>
    match SymVal.mapFclampS xs ys zs with
    | some qs => upd s r (some (.vec qs))
    | none => s
  | _, _, _ => s

theorem SymRegs.symFClamp_eq {s : SymRegs} {r x lo hi : Id} {w : Nat}
    {ex elo ehi : SymExpr}
    (hx : s x = some (.float w ex)) (hlo : s lo = some (.float w elo))
    (hhi : s hi = some (.float w ehi)) :
    s.symFClamp r x lo hi =
      upd s r (some (.float w (.fclamp w ex.simplify elo.simplify ehi.simplify))) := by
  simp [SymRegs.symFClamp, hx, hlo, hhi, SymVal.simplify]

theorem SymRegs.symFClamp_eq_vec {s : SymRegs} {r x lo hi : Id}
    {xs ys zs qs : List SymVal}
    (hx : s x = some (.vec xs)) (hlo : s lo = some (.vec ys))
    (hhi : s hi = some (.vec zs))
    (hm : SymVal.mapFclampS xs ys zs = some qs) :
    s.symFClamp r x lo hi = upd s r (some (.vec qs)) := by
  simp [SymRegs.symFClamp, hx, hlo, hhi, SymVal.simplify, hm]

/-- The componentwise symbolic counterpart of `Val.mapFcvt`: the numeric
components converted to the result width `wd`. -/
def SymVal.mapFCvtS (kind : FCvt) (wd : Nat) : List SymVal → Option (List SymVal)
  | [] => some []
  | .float w e :: vs | .int w e :: vs =>
    (SymVal.mapFCvtS kind wd vs).map fun zs =>
      .float wd (SymExpr.cvtF kind w wd e) :: zs
  | _ => none

/-- Symbolic float conversion (`OpFConvert`/`OpConvertUToF`/
`OpConvertSToF`): the operand's simplified expression converted to the
front-end-resolved result width `wd` — scalar or componentwise
(mirrors `symUConvert`'s shape dispatch). -/
def SymRegs.symFCvt (s : SymRegs) (r a : Id) (kind : FCvt) (wd : Nat) : SymRegs :=
  match (s a).map SymVal.simplify with
  | some (.float w e) | some (.int w e) =>
    upd s r (some (.float wd (SymExpr.cvtF kind w wd e)))
  | some (.vec xs) =>
    match SymVal.mapFCvtS kind wd xs with
    | some zs => upd s r (some (.vec zs))
    | none => s
  | _ => s

theorem SymRegs.symFCvt_eq_float {s : SymRegs} {r a : Id} {kind : FCvt}
    {wd w : Nat} {e : SymExpr}
    (ha : s a = some (.float w e)) :
    s.symFCvt r a kind wd =
      upd s r (some (.float wd (SymExpr.cvtF kind w wd e.simplify))) := by
  simp [SymRegs.symFCvt, ha, SymVal.simplify]

theorem SymRegs.symFCvt_eq_int {s : SymRegs} {r a : Id} {kind : FCvt}
    {wd w : Nat} {e : SymExpr}
    (ha : s a = some (.int w e)) :
    s.symFCvt r a kind wd =
      upd s r (some (.float wd (SymExpr.cvtF kind w wd e.simplify))) := by
  simp [SymRegs.symFCvt, ha, SymVal.simplify]

theorem SymRegs.symFCvt_eq_vec {s : SymRegs} {r a : Id} {kind : FCvt}
    {wd : Nat} {xs ys : List SymVal}
    (ha : s a = some (.vec xs)) (hz : SymVal.mapFCvtS kind wd xs = some ys) :
    s.symFCvt r a kind wd = upd s r (some (.vec ys)) := by
  simp [SymRegs.symFCvt, ha, SymVal.simplify, hz]

/-- Symbolic `OpFNegate`: the operand's simplified float expression with
its sign flipped through `fnegApp` (mirrors `symFExt`). -/
def SymRegs.symFNeg (s : SymRegs) (r a : Id) : SymRegs :=
  match (s a).map SymVal.simplify with
  | some (.float wa e) => upd s r (some (.float wa (SymExpr.fneg wa e)))
  | _ => s

theorem SymRegs.symFNeg_eq {s : SymRegs} {r a : Id} {wa : Nat} {e : SymExpr}
    (ha : s a = some (.float wa e)) :
    s.symFNeg r a = upd s r (some (.float wa (SymExpr.fneg wa e.simplify))) := by
  simp [SymRegs.symFNeg, ha, SymVal.simplify]

/-- Symbolic `OpFOrd*`/`OpFUnordNotEqual`: the operands' simplified float
expressions compared per `fcmpApp`, yielding the integer 0/1 at the
operands' width (mirrors `symIcmp`). -/
def SymRegs.symFCmp (s : SymRegs) (c : FCmp) (r a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.float wa ea), some (.float _ eb) =>
    upd s r (some (.int wa (SymExpr.fcmp c wa ea eb)))
  | _, _ => s

theorem SymRegs.symFCmp_eq {s : SymRegs} {c : FCmp} {r a b : Id}
    {wa wb : Nat} {ea eb : SymExpr}
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb)) :
    s.symFCmp c r a b =
      upd s r (some (.int wa (SymExpr.fcmp c wa ea.simplify eb.simplify))) := by
  simp [SymRegs.symFCmp, ha, hb, SymVal.simplify]

/-- Symbolic binary GLSL.std.450 (`FMax`/`Pow`): the operands' simplified
float expressions through `glslBinApp` (mirrors `symFExt`). -/
def SymRegs.symFext2 (s : SymRegs) (r : Id) (inst : Nat) (a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.float wa ea), some (.float _ eb) =>
    upd s r (some (.float wa (.fext2 wa inst ea eb)))
  | _, _ => s

theorem SymRegs.symFext2_eq {s : SymRegs} {r a b : Id} {inst : Nat}
    {wa wb : Nat} {ea eb : SymExpr}
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb)) :
    s.symFext2 r inst a b =
      upd s r (some (.float wa (.fext2 wa inst ea.simplify eb.simplify))) := by
  simp [SymRegs.symFext2, ha, hb, SymVal.simplify]

/-- Symbolic `Fma`: the operands' simplified float expressions fused
through `glslFmaApp` (mirrors `symFClamp`'s three-operand shape). -/
def SymRegs.symFFma (s : SymRegs) (r x y z : Id) : SymRegs :=
  match (s x).map SymVal.simplify, (s y).map SymVal.simplify, (s z).map SymVal.simplify with
  | some (.float w ex), some (.float _ ey), some (.float _ ez) =>
    upd s r (some (.float w (.ffma w ex ey ez)))
  | _, _, _ => s

theorem SymRegs.symFFma_eq {s : SymRegs} {r x y z : Id}
    {w wx wz : Nat} {ex ey ez : SymExpr}
    (hx : s x = some (.float w ex)) (hy : s y = some (.float wx ey))
    (hz : s z = some (.float wz ez)) :
    s.symFFma r x y z =
      upd s r (some (.float w (.ffma w ex.simplify ey.simplify ez.simplify))) := by
  simp [SymRegs.symFFma, hx, hy, hz, SymVal.simplify]

/-- Symbolic `UMin`: the operands' simplified integer expressions
compared per `iuminApp` (mirrors `symIcmp`'s scalar shape). -/
def SymRegs.symIUmin (s : SymRegs) (r a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.int wa ea), some (.int _ eb) =>
    upd s r (some (.int wa (.iumin wa ea eb)))
  | _, _ => s

theorem SymRegs.symIUmin_eq {s : SymRegs} {r a b : Id}
    {wa wb : Nat} {ea eb : SymExpr}
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb)) :
    s.symIUmin r a b =
      upd s r (some (.int wa (SymExpr.iumin wa ea.simplify eb.simplify))) := by
  simp [SymRegs.symIUmin, ha, hb, SymVal.simplify]



/-- A register file updated with a float value still matches a concrete
configuration updated at the same register: the integer/pointer lookups at that
register are impossible and the others are unchanged. -/
theorem MatchRegs.setFloat {σ : Nat → Int} {s : SymRegs} {c : Config} {r wa w : Nat}
    {e : SymExpr} {z : Int} (h : MatchRegs σ s c) (hzw : wa = w)
    (hz : z = e.eval σ % 2 ^ w) :
    MatchRegs σ (upd s r (some (.float wa e))) (c.setVal r (.float z w)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro j w' e' hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact h.1 j w' e' hj
  · intro j sc a hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact h.2.1 j sc a hj
  · intro j w' e' hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hzw]
      exact congrArg (fun q => some (Val.float q w)) hz
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact h.2.2.1 j w' e' hj
  · intro j xs hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact h.2.2.2 j xs hj

/-- A register updated with a value the concrete configuration realizes at the
same register keeps matching. -/
theorem MatchRegs.upd {σ : Nat → Int} {s : SymRegs} {c : Config} {r : Id} {v : SymVal}
    {x : Val} (h : MatchRegs σ s c) (hv : x = v.concrete σ) :
    MatchRegs σ (upd s r (some v)) (c.setVal r x) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro j w' e' hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hv]
      simp [SymVal.concrete]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact h.1 j w' e' hj
  · intro j sc a hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hv]
      simp [SymVal.concrete]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact h.2.1 j sc a hj
  · intro j w' e' hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hv]
      simp [SymVal.concrete]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact h.2.2.1 j w' e' hj
  · intro j xs hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hv]
      simp [SymVal.concrete]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact h.2.2.2 j xs hj

/-- Updating a register with a non-composite symbolic value satisfies the
composite component of the matching relation at every register. -/
theorem MatchRegs.upd_not_vec {σ : Nat → Int} {s : SymRegs} {c : Config} {r : Id}
    {v : SymVal} {x : Val} (h : MatchRegs σ s c) (hne : ∀ xs, v ≠ .vec xs) :
    ∀ j xs, (_root_.PtxSem.Spirv.upd s r (some v)) j = some (.vec xs) →
      (c.setVal r x).vals j = some (.vec (xs.map (SymVal.concrete σ))) := by
  intro j xs hj
  by_cases hjr : j = r
  · subst hjr
    rw [upd_same] at hj
    have hvc : v = .vec xs := Option.some.inj hj
    exact (hne xs hvc).elim
  · rw [upd_ne _ _ _ hjr] at hj
    rw [Config.setVal_vals_ne hjr]
    exact h.2.2.2 j xs hj

/-- Symbolic `OpSelect`: when the condition and both operands are known
integers of one width, the result is the merged conditional expression. -/
def SymRegs.symSelect (s : SymRegs) (r cond obj1 obj2 : Id) : SymRegs :=
  match (s cond).map SymVal.simplify, (s obj1).map SymVal.simplify, (s obj2).map SymVal.simplify with
  | some (.int w ec), some v1, some v2 =>
    match SymVal.merge (SymExpr.emod ec w) v1 v2 with
    | some v => upd s r (some v)
    | none => s
  | _, _, _ => s

/-- **Step soundness for `OpSelect`.** The concrete condition is the symbolic
condition modulo its width; the merged expression follows the branch the
concrete execution takes. -/
theorem symSelect_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r cond obj1 obj2 : Id} {w : Nat} {ec e1 e2 : SymExpr}
    (hM : Match σ s sm c)
    (hcond : s cond = some (.int w ec))
    (h1 : s obj1 = some (.int w e1)) (h2 : s obj2 = some (.int w e2))
    (hexec : exec (.select ty r cond obj1 obj2) c = .next c') :
    Match σ (s.symSelect r cond obj1 obj2) sm c' := by
  have hcc : c.vals cond = some (.int (ec.eval σ % 2 ^ w) w) := by simpa [SymVal.concrete] using hM.1.concrete hcond
  have hc1 : c.vals obj1 = some (.int (e1.eval σ % 2 ^ w) w) := by simpa [SymVal.concrete] using hM.1.concrete h1
  have hc2 : c.vals obj2 = some (.int (e2.eval σ % 2 ^ w) w) := by simpa [SymVal.concrete] using hM.1.concrete h2
  have hsel : s.symSelect r cond obj1 obj2 =
      upd s r (some (.int w (.ite (SymExpr.emod ec.simplify w) e1.simplify e2.simplify))) := by
    simp [SymRegs.symSelect, hcond, h1, h2, SymVal.merge_int_int, SymVal.simplify]
  simp only [exec, hcc, hc1, hc2] at hexec
  by_cases hz : ec.eval σ % 2 ^ w = 0
  · simp [hz] at hexec
    cases hexec
    rw [hsel]
    refine ⟨MatchRegs.upd hM.1 ?_, hM.2⟩
    simp [SymVal.concrete, SymExpr.eval, SymExpr.eval_simplify, hz]
  · simp [hz] at hexec
    cases hexec
    rw [hsel]
    refine ⟨MatchRegs.upd hM.1 ?_, hM.2⟩
    simp [SymVal.concrete, SymExpr.eval, SymExpr.eval_simplify, hz]

/-- **Step soundness for `OpFAdd`.** -/
theorem symFAdd_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float w))
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .add ty r a b) c = .next c') :
    Match σ (s.symFAdd r a b) sm c' := by
  have hca : c.vals a = some (.float (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.2.2.1 a wa ea ha
  have hcb : c.vals b = some (.float (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.2.2.1 b wb eb hb
  simp only [exec, hty, hca, hcb, ite_true, true_and] at hexec
  cases hf : floatBin .add w (ea.eval σ % 2 ^ w) (eb.eval σ % 2 ^ w) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    have hsame : floatBin .add w (ea.eval σ) (eb.eval σ) = some z := by
      rw [← floatBin_emod_x, ← floatBin_emod_y]
      exact hf
    have hz : z % 2 ^ w = (SymExpr.fadd wa ea.simplify eb.simplify).eval σ % 2 ^ w := by
      rw [hwa]
      simp only [SymExpr.eval, SymExpr.eval_simplify, hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFAdd_eq ha hb]
    exact MatchRegs.setFloat hM.1 hwa hz

/-- **Step soundness for `OpFSub`.** -/
theorem symFSub_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float w))
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .sub ty r a b) c = .next c') :
    Match σ (s.symFSub r a b) sm c' := by
  have hca : c.vals a = some (.float (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.2.2.1 a wa ea ha
  have hcb : c.vals b = some (.float (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.2.2.1 b wb eb hb
  simp only [exec, hty, hca, hcb, ite_true, true_and] at hexec
  cases hf : floatBin .sub w (ea.eval σ % 2 ^ w) (eb.eval σ % 2 ^ w) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    have hsame : floatBin .sub w (ea.eval σ) (eb.eval σ) = some z := by
      rw [← floatBin_emod_x, ← floatBin_emod_y]
      exact hf
    have hz : z % 2 ^ w = (SymExpr.fsub wa ea.simplify eb.simplify).eval σ % 2 ^ w := by
      rw [hwa]
      simp only [SymExpr.eval, SymExpr.eval_simplify, hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFSub_eq ha hb]
    exact MatchRegs.setFloat hM.1 hwa hz

/-- **Step soundness for `OpFMul`.** -/
theorem symFMul_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float w))
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .mul ty r a b) c = .next c') :
    Match σ (s.symFMul r a b) sm c' := by
  have hca : c.vals a = some (.float (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.2.2.1 a wa ea ha
  have hcb : c.vals b = some (.float (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.2.2.1 b wb eb hb
  simp only [exec, hty, hca, hcb, ite_true, true_and] at hexec
  cases hf : floatBin .mul w (ea.eval σ % 2 ^ w) (eb.eval σ % 2 ^ w) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    have hsame : floatBin .mul w (ea.eval σ) (eb.eval σ) = some z := by
      rw [← floatBin_emod_x, ← floatBin_emod_y]
      exact hf
    have hz : z % 2 ^ w = (SymExpr.fmul wa ea.simplify eb.simplify).eval σ % 2 ^ w := by
      rw [hwa]
      simp only [SymExpr.eval, SymExpr.eval_simplify, hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFMul_eq ha hb]
    exact MatchRegs.setFloat hM.1 hwa hz

/-- **Step soundness for `OpFDiv`.** -/
theorem symFDiv_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float w))
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .div ty r a b) c = .next c') :
    Match σ (s.symFDiv r a b) sm c' := by
  have hca : c.vals a = some (.float (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.2.2.1 a wa ea ha
  have hcb : c.vals b = some (.float (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.2.2.1 b wb eb hb
  simp only [exec, hty, hca, hcb, ite_true, true_and] at hexec
  cases hf : floatBin .div w (ea.eval σ % 2 ^ w) (eb.eval σ % 2 ^ w) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    have hsame : floatBin .div w (ea.eval σ) (eb.eval σ) = some z := by
      rw [← floatBin_emod_x, ← floatBin_emod_y]
      exact hf
    have hz : z % 2 ^ w = (SymExpr.fdiv wa ea.simplify eb.simplify).eval σ % 2 ^ w := by
      rw [hwa]
      simp only [SymExpr.eval, SymExpr.eval_simplify, hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFDiv_eq ha hb]
    exact MatchRegs.setFloat hM.1 hwa hz

/-- **Step soundness for `OpExtInst`** (GLSL.std.450 `Exp`/`Tanh`/`FAbs`/`Round`). The
concrete side computes `glslApp inst w` on the operand's residue; the symbolic
side records the same function in `SymExpr.fext`, so the bridge is the same
`hsame`/`hz` shape as `symFAdd_sound`. -/
theorem symFExt_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r set arg : Id} {inst w wa : Nat} {ea : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float w))
    (ha : s arg = some (.float wa ea))
    (hwa : wa = w)
    (hinst : inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1)
    (hexec : exec (.extInst ty r set inst arg) c = .next c') :
    Match σ (s.symFExt r inst arg) sm c' := by
  have hca : c.vals arg = some (.float (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.2.2.1 arg wa ea ha
  simp only [exec, hty, hca, hinst, ite_true, true_and] at hexec
  cases hf : glslApp inst w (ea.eval σ % 2 ^ w) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    have hsame : glslApp inst w (ea.eval σ) = some z := by
      rw [← glslApp_emod inst w (ea.eval σ)]
      exact hf
    have hz : z % 2 ^ w = (SymExpr.fext wa inst ea.simplify).eval σ % 2 ^ w := by
      rw [hwa]
      simp only [SymExpr.eval, SymExpr.eval_simplify, hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFExt_eq ha]
    exact MatchRegs.setFloat hM.1 hwa hz

/-- **Step soundness for `OpExtInst` `Clamp`** (GLSL.std.450 43). The
concrete side computes `glslClamp w` on the operands' residues; the symbolic
side records the same function in `SymExpr.fclamp`, so the bridge is the same
`hsame`/`hz` shape as `symFExt_sound`. -/
theorem symFClamp_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r x lo hi : Id} {w w1 w2 w3 : Nat} {e1 e2 e3 : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float w))
    (hx : s x = some (.float w1 e1)) (hw1 : w1 = w)
    (hlo : s lo = some (.float w2 e2)) (hw2 : w2 = w)
    (hhi : s hi = some (.float w3 e3)) (hw3 : w3 = w)
    (hexec : exec (.fclamp ty r x lo hi) c = .next c') :
    Match σ (s.symFClamp r x lo hi) sm c' := by
  have hcax : c.vals x = some (.float (e1.eval σ % 2 ^ w) w) := by
    simpa [hw1] using hM.1.2.2.1 x w1 e1 hx
  have hcal : c.vals lo = some (.float (e2.eval σ % 2 ^ w) w) := by
    simpa [hw2] using hM.1.2.2.1 lo w2 e2 hlo
  have hcah : c.vals hi = some (.float (e3.eval σ % 2 ^ w) w) := by
    simpa [hw3] using hM.1.2.2.1 hi w3 e3 hhi
  simp only [exec, hty, hcax, hcal, hcah, ite_true, true_and] at hexec
  cases hf : glslClamp w (e1.eval σ % 2 ^ w) (e2.eval σ % 2 ^ w) (e3.eval σ % 2 ^ w) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    rw [hw1] at hx
    rw [hw2] at hlo
    rw [hw3] at hhi
    have hsame : glslClamp w (e1.eval σ) (e2.eval σ) (e3.eval σ) = some z := by
      rw [← glslClamp_emod w (e1.eval σ) (e2.eval σ) (e3.eval σ)]
      exact hf
    have hz : z % 2 ^ w =
        (SymExpr.fclamp w e1.simplify e2.simplify e3.simplify).eval σ % 2 ^ w := by
      simp only [SymExpr.eval, SymExpr.eval_simplify σ e1,
        SymExpr.eval_simplify σ e2, SymExpr.eval_simplify σ e3,
        hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFClamp_eq hx hlo hhi]
    exact MatchRegs.setFloat hM.1 rfl hz

/-- The concrete componentwise conversion realizes the symbolic one:
when `Val.mapFcvt` succeeds on the concretized components, `mapFCvtS`
produces the matching symbolic list (the `mapNotS_concrete` shape — the
per-component bridge is `fcvtApp_emod`). -/
theorem SymVal.mapFcvtS_concrete {σ : Nat → Int} {kind : FCvt} {wd : Nat}
    {xs : List SymVal} {zs : List Val}
    (hcon : Val.mapFcvt kind wd (xs.map (SymVal.concrete σ)) = some zs) :
    ∃ zs', SymVal.mapFCvtS kind wd xs = some zs' ∧
      zs = zs'.map (SymVal.concrete σ) := by
  induction xs generalizing zs with
  | nil =>
    simp [Val.mapFcvt] at hcon
    subst hcon
    exact ⟨[], rfl, rfl⟩
  | cons x xs ih =>
    cases x with
    | float w1 e1 =>
      simp only [Val.mapFcvt, SymVal.concrete, List.map_cons] at hcon
      cases hz : fcvtApp kind w1 wd (SymExpr.eval σ e1 % 2 ^ w1) with
      | none => simp [hz] at hcon
      | some z =>
        cases hzt : Val.mapFcvt kind wd (xs.map (SymVal.concrete σ)) with
        | none => simp [hz, hzt] at hcon
        | some zst =>
          simp only [hz, hzt, Option.map_some, Option.some.injEq] at hcon
          subst hcon
          rw [fcvtApp_emod kind w1 wd (SymExpr.eval σ e1)] at hz
          obtain ⟨zs', hmap, heq⟩ := @ih zst hzt
          refine ⟨.float wd (SymExpr.cvtF kind w1 wd e1) :: zs', ?_, ?_⟩
          · simp [SymVal.mapFCvtS, hmap]
          · simp only [List.map_cons, SymVal.concrete, SymExpr.eval, hz,
              Option.getD_some, heq]
    | int w1 e1 =>
      simp only [Val.mapFcvt, SymVal.concrete, List.map_cons] at hcon
      cases hz : fcvtApp kind w1 wd (SymExpr.eval σ e1 % 2 ^ w1) with
      | none => simp [hz] at hcon
      | some z =>
        cases hzt : Val.mapFcvt kind wd (xs.map (SymVal.concrete σ)) with
        | none => simp [hz, hzt] at hcon
        | some zst =>
          simp only [hz, hzt, Option.map_some, Option.some.injEq] at hcon
          subst hcon
          rw [fcvtApp_emod kind w1 wd (SymExpr.eval σ e1)] at hz
          obtain ⟨zs', hmap, heq⟩ := @ih zst hzt
          refine ⟨.float wd (SymExpr.cvtF kind w1 wd e1) :: zs', ?_, ?_⟩
          · simp [SymVal.mapFCvtS, hmap]
          · simp only [List.map_cons, SymVal.concrete, SymExpr.eval, hz,
              Option.getD_some, heq]
    | ptr sc a1 => simp [Val.mapFcvt, SymVal.concrete] at hcon
    | vec xs2 => simp [Val.mapFcvt, SymVal.concrete] at hcon

/-- The concrete componentwise unary GLSL application realizes the
symbolic one (the `mapFcvtS_concrete` shape — the per-component bridge
is `glslApp_emod`, and the strict width check of `Val.mapFext` aligns
the result widths). -/
theorem SymVal.mapFextS_concrete {σ : Nat → Int} {inst wd : Nat}
    {xs : List SymVal} {zs : List Val}
    (hcon : Val.mapFext inst wd (xs.map (SymVal.concrete σ)) = some zs) :
    ∃ zs', SymVal.mapFextS inst xs = some zs' ∧
      zs = zs'.map (SymVal.concrete σ) := by
  induction xs generalizing zs with
  | nil =>
    simp [Val.mapFext] at hcon
    subst hcon
    exact ⟨[], rfl, rfl⟩
  | cons x xs ih =>
    cases x with
    | int w1 e1 => simp [Val.mapFext, SymVal.concrete] at hcon
    | float w1 e1 =>
      simp only [Val.mapFext, SymVal.concrete, List.map_cons] at hcon
      split at hcon
      · next hw =>
        rw [hw] at hcon
        rw [hw]
        cases hz : glslApp inst wd (SymExpr.eval σ e1 % 2 ^ wd) with
        | none => simp [hz] at hcon
        | some z =>
          cases hzt : Val.mapFext inst wd (xs.map (SymVal.concrete σ)) with
          | none => simp [hz, hzt] at hcon
          | some zst =>
            simp only [hz, hzt, Option.map_some, Option.some.injEq] at hcon
            subst hcon
            rw [glslApp_emod inst wd (SymExpr.eval σ e1)] at hz
            obtain ⟨zs', hmap, heq⟩ := @ih zst hzt
            refine ⟨.float wd (SymExpr.fext wd inst e1) :: zs', ?_, ?_⟩
            · simp [SymVal.mapFextS, hmap]
            · simp only [List.map_cons, SymVal.concrete, SymExpr.eval, hz,
                Option.getD_some, heq]
      · next hw => cases hcon
    | ptr sc a1 => simp [Val.mapFext, SymVal.concrete] at hcon
    | vec xs2 => simp [Val.mapFext, SymVal.concrete] at hcon

/-- The concrete componentwise three-operand clamp realizes the symbolic
one (the `mapFclampS_concrete` shape — the per-component bridge is
`glslClamp_emod`, and the strict width checks align the result
widths). -/
theorem SymVal.mapFclampS_concrete {σ : Nat → Int} {wd : Nat}
    {xs ys zs : List SymVal} {qs : List Val}
    (hcon : Val.mapFclamp wd (xs.map (SymVal.concrete σ))
      (ys.map (SymVal.concrete σ)) (zs.map (SymVal.concrete σ)) = some qs) :
    ∃ rs, SymVal.mapFclampS xs ys zs = some rs ∧
      qs = rs.map (SymVal.concrete σ) := by
  induction xs generalizing ys zs qs with
  | nil =>
    cases ys with
    | nil =>
      cases zs with
      | nil =>
        simp [Val.mapFclamp] at hcon
        subst hcon
        exact ⟨[], rfl, rfl⟩
      | cons z zs' => simp [Val.mapFclamp, SymVal.concrete] at hcon
    | cons y ys' => simp [Val.mapFclamp, SymVal.concrete] at hcon
  | cons x xs ih =>
    cases x with
    | int w1 e1 => simp [Val.mapFclamp, SymVal.concrete] at hcon
    | ptr sc a1 => simp [Val.mapFclamp, SymVal.concrete] at hcon
    | vec vs => simp [Val.mapFclamp, SymVal.concrete] at hcon
    | float w1 e1 =>
      cases ys with
      | nil => simp [Val.mapFclamp, SymVal.concrete] at hcon
      | cons y ys' =>
        cases zs with
        | nil => simp [Val.mapFclamp, SymVal.concrete] at hcon
        | cons z zs' =>
          cases y with
          | int w2 e2 => simp [Val.mapFclamp, SymVal.concrete] at hcon
          | ptr sc a1 => simp [Val.mapFclamp, SymVal.concrete] at hcon
          | vec vs => simp [Val.mapFclamp, SymVal.concrete] at hcon
          | float w2 e2 =>
            cases z with
            | int w3 e3 => simp [Val.mapFclamp, SymVal.concrete] at hcon
            | ptr sc a1 => simp [Val.mapFclamp, SymVal.concrete] at hcon
            | vec vs => simp [Val.mapFclamp, SymVal.concrete] at hcon
            | float w3 e3 =>
              simp only [Val.mapFclamp, SymVal.concrete, List.map_cons] at hcon
              split at hcon
              · next hw =>
                rcases hw with ⟨hw1, hw2, hw3⟩
                rw [hw1, hw2, hw3] at hcon
                rw [hw1, hw2, hw3]
                cases hz : glslClamp wd (SymExpr.eval σ e1 % 2 ^ wd)
                    (SymExpr.eval σ e2 % 2 ^ wd) (SymExpr.eval σ e3 % 2 ^ wd) with
                | none => simp [hz] at hcon
                | some q =>
                  cases hzt : Val.mapFclamp wd (xs.map (SymVal.concrete σ))
                      (ys'.map (SymVal.concrete σ)) (zs'.map (SymVal.concrete σ)) with
                  | none => simp [hz, hzt] at hcon
                  | some qt =>
                    simp only [hz, hzt, Option.map_some, Option.some.injEq] at hcon
                    subst hcon
                    rw [glslClamp_emod wd (SymExpr.eval σ e1)
                        (SymExpr.eval σ e2) (SymExpr.eval σ e3)] at hz
                    obtain ⟨rs, hmap, heq⟩ := @ih ys' zs' qt hzt
                    refine ⟨.float wd (SymExpr.fclamp wd e1 e2 e3) :: rs, ?_, ?_⟩
                    · simp [SymVal.mapFclampS, hmap]
                    · simp only [List.map_cons, SymVal.concrete, SymExpr.eval, hz,
                        Option.getD_some, heq]
              · next hw => cases hcon

/-- **Step soundness for `OpFConvert`** (scalar float operand): the
concrete side re-encodes at the resolved width through `fcvtApp`; the
symbolic side records the same function in `SymExpr.cvtF` — the
`hsame`/`hz` bridge of `symFExt_sound`. -/
theorem symFConvert_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float wd))
    (ha : s a = some (.float ws e))
    (hexec : exec (.fconvert ty r a wd) c = .next c') :
    Match σ (s.symFCvt r a .f2f wd) sm c' := by
  have hca : c.vals a = some (.float (e.eval σ % 2 ^ ws) ws) :=
    hM.1.2.2.1 a ws e ha
  simp only [exec, hty, hca, ite_true] at hexec
  cases hf : fcvtApp .f2f ws wd (e.eval σ % 2 ^ ws) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    have hsame : fcvtApp .f2f ws wd (e.eval σ) = some z := by
      rw [← fcvtApp_emod .f2f ws wd (e.eval σ)]
      exact hf
    have hz : z % 2 ^ wd =
        (SymExpr.cvtF .f2f ws wd e.simplify).eval σ % 2 ^ wd := by
      simp only [SymExpr.eval, SymExpr.eval_simplify σ e, hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFCvt_eq_float ha]
    exact MatchRegs.setFloat hM.1 rfl hz

/-- **Step soundness for `OpFConvert` on vectors**: the componentwise
bridge is `mapFcvtS_concrete`, and the `Match` update is positionally
`MatchVec`. -/
theorem symFConvert_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : s a = some (.vec xs))
    (hexec : exec (.fconvert ty r a wd) c = .next c') :
    Match σ (s.symFCvt r a .f2f wd) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) :=
    hM.1.2.2.2 a xs ha
  simp only [exec, hty, hca, htc, true_and] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.mapFcvt .f2f wd (xs.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zsC =>
      intro hexec
      cases hexec
      obtain ⟨zsS, hsym, heq⟩ := SymVal.mapFcvtS_concrete hz
      rw [SymRegs.symFCvt_eq_vec ha hsym]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j f' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for `OpConvertUToF`** (scalar unsigned operand). -/
theorem symUFConvert_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float wd))
    (ha : s a = some (.int ws e))
    (hexec : exec (.ufconvert ty r a wd) c = .next c') :
    Match σ (s.symFCvt r a .u2f wd) sm c' := by
  have hca : c.vals a = some (.int (e.eval σ % 2 ^ ws) ws) :=
    hM.1.1 a ws e ha
  simp only [exec, hty, hca, ite_true] at hexec
  cases hf : fcvtApp .u2f ws wd (e.eval σ % 2 ^ ws) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    have hsame : fcvtApp .u2f ws wd (e.eval σ) = some z := by
      rw [← fcvtApp_emod .u2f ws wd (e.eval σ)]
      exact hf
    have hz : z % 2 ^ wd =
        (SymExpr.cvtF .u2f ws wd e.simplify).eval σ % 2 ^ wd := by
      simp only [SymExpr.eval, SymExpr.eval_simplify σ e, hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFCvt_eq_int ha]
    exact MatchRegs.setFloat hM.1 rfl hz

/-- **Step soundness for `OpConvertUToF` on vectors. -/
theorem symUFConvert_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : s a = some (.vec xs))
    (hexec : exec (.ufconvert ty r a wd) c = .next c') :
    Match σ (s.symFCvt r a .u2f wd) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) :=
    hM.1.2.2.2 a xs ha
  simp only [exec, hty, hca, htc, true_and] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.mapFcvt .u2f wd (xs.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zsC =>
      intro hexec
      cases hexec
      obtain ⟨zsS, hsym, heq⟩ := SymVal.mapFcvtS_concrete hz
      rw [SymRegs.symFCvt_eq_vec ha hsym]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j f' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for `OpConvertSToF`** (scalar signed operand). -/
theorem symSFConvert_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float wd))
    (ha : s a = some (.int ws e))
    (hexec : exec (.sfconvert ty r a wd) c = .next c') :
    Match σ (s.symFCvt r a .s2f wd) sm c' := by
  have hca : c.vals a = some (.int (e.eval σ % 2 ^ ws) ws) :=
    hM.1.1 a ws e ha
  simp only [exec, hty, hca, ite_true] at hexec
  cases hf : fcvtApp .s2f ws wd (e.eval σ % 2 ^ ws) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    have hsame : fcvtApp .s2f ws wd (e.eval σ) = some z := by
      rw [← fcvtApp_emod .s2f ws wd (e.eval σ)]
      exact hf
    have hz : z % 2 ^ wd =
        (SymExpr.cvtF .s2f ws wd e.simplify).eval σ % 2 ^ wd := by
      simp only [SymExpr.eval, SymExpr.eval_simplify σ e, hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFCvt_eq_int ha]
    exact MatchRegs.setFloat hM.1 rfl hz

/-- **Step soundness for `OpConvertSToF` on vectors. -/
theorem symSFConvert_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : s a = some (.vec xs))
    (hexec : exec (.sfconvert ty r a wd) c = .next c') :
    Match σ (s.symFCvt r a .s2f wd) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) :=
    hM.1.2.2.2 a xs ha
  simp only [exec, hty, hca, htc, true_and] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.mapFcvt .s2f wd (xs.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zsC =>
      intro hexec
      cases hexec
      obtain ⟨zsS, hsym, heq⟩ := SymVal.mapFcvtS_concrete hz
      rw [SymRegs.symFCvt_eq_vec ha hsym]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j f' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for `OpFNegate`**: `fnegApp` flips the sign bit on
both sides. -/
theorem symFNeg_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {e : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float w))
    (ha : s a = some (.float w e))
    (hexec : exec (.fneg ty r a) c = .next c') :
    Match σ (s.symFNeg r a) sm c' := by
  have hca : c.vals a = some (.float (e.eval σ % 2 ^ w) w) :=
    hM.1.2.2.1 a w e ha
  simp only [exec, hty, hca, ite_true] at hexec
  cases hf : fnegApp w (e.eval σ % 2 ^ w) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    have hsame : fnegApp w (e.eval σ) = some z := by
      rw [← fnegApp_emod w (e.eval σ)]
      exact hf
    have hz : z % 2 ^ w =
        (SymExpr.fneg w e.simplify).eval σ % 2 ^ w := by
      simp only [SymExpr.eval, SymExpr.eval_simplify σ e, hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFNeg_eq ha]
    exact MatchRegs.setFloat hM.1 rfl hz

/-- **Step soundness for `OpFOrd*`/`OpFUnordNotEqual`**: the boolean
result is the integer 0/1 at the operands' width, bridged by
`fcmpApp_emod` (the `symIcmp_sound` shape). -/
theorem symFCmp_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {cmp : FCmp} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some .bool)
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fcmp cmp ty r a b) c = .next c') :
    Match σ (s.symFCmp cmp r a b) sm c' := by
  have hca : c.vals a = some (.float (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.2.2.1 a wa ea ha
  have hcb : c.vals b = some (.float (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.2.2.1 b wb eb hb
  simp only [exec, hty, hca, hcb, ite_true] at hexec
  cases hexec
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    rw [SymRegs.symFCmp_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hwa]
      rw [fcmpApp_emod cmp w (ea.eval σ) (eb.eval σ)]
      simp only [SymExpr.eval, SymExpr.eval_simplify σ ea,
        SymExpr.eval_simplify σ eb]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc a' hj
    rw [SymRegs.symFCmp_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc a' hj
  · intro j f' e' hj
    rw [SymRegs.symFCmp_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j f' e' hj
  · intro j xs hj
    rw [SymRegs.symFCmp_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs hj

/-- **Step soundness for the binary GLSL.std.450 instructions**
(`FMax`/`Pow` through `Op.fext2`): the same `hsame`/`hz` bridge as
`symFExt_sound`, on two operands. -/
theorem symFext2_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {inst : Nat} {w wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float w))
    (ha : s a = some (.float wa ea)) (hb : s b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hinst : inst = 40 ∨ inst = 26)
    (hexec : exec (.fext2 inst ty r a b) c = .next c') :
    Match σ (s.symFext2 r inst a b) sm c' := by
  have hca : c.vals a = some (.float (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.2.2.1 a wa ea ha
  have hcb : c.vals b = some (.float (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.2.2.1 b wb eb hb
  simp only [exec, hty, hca, hcb, hinst, ite_true, true_and] at hexec
  cases hf : glslBinApp inst w (ea.eval σ % 2 ^ w) (eb.eval σ % 2 ^ w) with
  | none => simp [hf] at hexec
  | some z =>
    simp [hf] at hexec
    cases hexec
    have hsame : glslBinApp inst w (ea.eval σ) (eb.eval σ) = some z := by
      rw [← glslBinApp_emod inst w (ea.eval σ) (eb.eval σ)]
      exact hf
    have hz : z % 2 ^ w =
        (SymExpr.fext2 wa inst ea.simplify eb.simplify).eval σ % 2 ^ w := by
      rw [hwa]
      simp only [SymExpr.eval, SymExpr.eval_simplify σ ea,
        SymExpr.eval_simplify σ eb, hsame, Option.getD_some]
    refine ⟨?_, hM.2⟩
    rw [SymRegs.symFext2_eq ha hb]
    exact MatchRegs.setFloat hM.1 hwa hz

/-- **Step soundness for `OpExtInst` `Fma`** (fused on three operands,
the `symFClamp_sound` shape). -/
theorem symFFma_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r x y z : Id} {w w1 w2 w3 : Nat} {e1 e2 e3 : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.float w))
    (hx : s x = some (.float w1 e1)) (hw1 : w1 = w)
    (hy : s y = some (.float w2 e2)) (hw2 : w2 = w)
    (hz2 : s z = some (.float w3 e3)) (hw3 : w3 = w)
    (hexec : exec (.ffma ty r x y z) c = .next c') :
    Match σ (s.symFFma r x y z) sm c' := by
  have hcx : c.vals x = some (.float (e1.eval σ % 2 ^ w) w) := by
    simpa [hw1] using hM.1.2.2.1 x w1 e1 hx
  have hcy : c.vals y = some (.float (e2.eval σ % 2 ^ w) w) := by
    simpa [hw2] using hM.1.2.2.1 y w2 e2 hy
  have hcz : c.vals z = some (.float (e3.eval σ % 2 ^ w) w) := by
    simpa [hw3] using hM.1.2.2.1 z w3 e3 hz2
  simp only [exec, hty, hcx, hcy, hcz, ite_true, true_and] at hexec
  cases hf : glslFmaApp w (e1.eval σ % 2 ^ w) (e2.eval σ % 2 ^ w) (e3.eval σ % 2 ^ w) with
  | none => simp [hf] at hexec
  | some z0 =>
    simp [hf] at hexec
    cases hexec
    have hsame : glslFmaApp w (e1.eval σ) (e2.eval σ) (e3.eval σ) = some z0 := by
      rw [← glslFmaApp_emod w (e1.eval σ) (e2.eval σ) (e3.eval σ)]
      exact hf
    refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
    · intro j w' e' hj
      rw [@SymRegs.symFFma_eq s r x y z w1 w2 w3 e1 e2 e3 hx hy hz2] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.1 j w' e' hj
    · intro j sc a' hj
      rw [@SymRegs.symFFma_eq s r x y z w1 w2 w3 e1 e2 e3 hx hy hz2] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.1 j sc a' hj
    · intro j f' e' hj
      rw [@SymRegs.symFFma_eq s r x y z w1 w2 w3 e1 e2 e3 hx hy hz2] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
        rw [Config.setVal_vals, hw1]
        simp only [SymExpr.eval, SymExpr.eval_simplify σ e1,
          SymExpr.eval_simplify σ e2, SymExpr.eval_simplify σ e3,
          hsame, Option.getD_some]
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.1 j f' e' hj
    · intro j xs hj
      rw [@SymRegs.symFFma_eq s r x y z w1 w2 w3 e1 e2 e3 hx hy hz2] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.2 j xs hj

/-- **Step soundness for `OpExtInst` `UMin`** (the `symIcmp_sound`
shape: integer operands, integer 0/min result at the operand width). -/
theorem symIUmin_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {w : Nat} {sgn : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sgn))
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.iumin ty r a b) c = .next c') :
    Match σ (s.symIUmin r a b) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.1 a wa ea ha
  have hcb : c.vals b = some (.int (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.1 b wb eb hb
  simp only [exec, hty, hca, hcb, ite_true, true_and] at hexec
  cases hexec
  have hz : iuminApp w (ea.eval σ % 2 ^ w) (eb.eval σ % 2 ^ w) % 2 ^ w =
      (SymExpr.iumin wa ea.simplify eb.simplify).eval σ % 2 ^ w := by
    rw [hwa]
    simp only [SymExpr.eval, SymExpr.eval_simplify σ ea,
      SymExpr.eval_simplify σ eb]
    rw [← iuminApp_emod w (ea.eval σ) (eb.eval σ)]
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    rw [SymRegs.symIUmin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hz, hwa]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc a' hj
    rw [SymRegs.symIUmin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc a' hj
  · intro j f' e' hj
    rw [SymRegs.symIUmin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j f' e' hj
  · intro j xs hj
    rw [SymRegs.symIUmin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs hj

/-- **Step soundness for the vector reading of `OpExtInst`**: the
componentwise bridge is `mapFextS_concrete`, and the `Match` update is
positionally `MatchVec` (the `symFConvert_vector_sound` shape). -/
theorem symFExt_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r set arg comp : Id} {inst n wd : Nat} {xs : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (hinst : inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1)
    (ha : s arg = some (.vec xs))
    (hexec : exec (.extInst ty r set inst arg) c = .next c') :
    Match σ (s.symFExt r inst arg) sm c' := by
  have hca : c.vals arg = some (.vec (xs.map (SymVal.concrete σ))) :=
    hM.1.2.2.2 arg xs ha
  simp only [exec, hty, hca, htc, hinst, ite_true, true_and] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.mapFext inst wd (xs.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zsC =>
      intro hexec
      cases hexec
      obtain ⟨zsS, hsym, heq⟩ := SymVal.mapFextS_concrete hz
      rw [SymRegs.symFExt_eq_vec ha hsym]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j f' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for the vector reading of `Op.fclamp`** (the
`symFConvert_vector_sound` shape on three operands). -/
theorem symFClamp_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r x lo hi comp : Id} {n wd : Nat} {xs ys zs : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (hx : s x = some (.vec xs)) (hlo : s lo = some (.vec ys))
    (hhi : s hi = some (.vec zs))
    (hexec : exec (.fclamp ty r x lo hi) c = .next c') :
    Match σ (s.symFClamp r x lo hi) sm c' := by
  have hcx : c.vals x = some (.vec (xs.map (SymVal.concrete σ))) :=
    hM.1.2.2.2 x xs hx
  have hcl : c.vals lo = some (.vec (ys.map (SymVal.concrete σ))) :=
    hM.1.2.2.2 lo ys hlo
  have hch : c.vals hi = some (.vec (zs.map (SymVal.concrete σ))) :=
    hM.1.2.2.2 hi zs hhi
  simp only [exec, hty, hcx, hcl, hch, htc, ite_true, true_and] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.mapFclamp wd (xs.map (SymVal.concrete σ))
        (ys.map (SymVal.concrete σ)) (zs.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some qsC =>
      intro hexec
      cases hexec
      obtain ⟨qsS, hsym, heq⟩ := SymVal.mapFclampS_concrete hz
      rw [SymRegs.symFClamp_eq_vec hx hlo hhi hsym]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j f' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- Equal-length lists dot to `some`. -/
theorem dotProd_some {xs ys : List Int} (h : xs.length = ys.length) :
    ∃ z, dotProd xs ys = some z := by
  induction xs generalizing ys with
  | nil =>
    cases ys with
    | nil => exact ⟨0, rfl⟩
    | cons y ys => simp at h
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys =>
      have h2 : xs.length = ys.length := by simpa [List.length_cons] using h
      obtain ⟨z, hz⟩ := ih h2
      exact ⟨x * y + z, by simp [dotProd, hz]⟩

/-- The symbolic dot expression evaluates to the concrete dot of the
component evaluations (equal lengths). -/
theorem dotSum_eval (σ : Nat → Int) :
    ∀ (as bs : List SymExpr), as.length = bs.length →
      dotProd (as.map (fun e => e.eval σ)) (bs.map (fun e => e.eval σ)) =
        some ((SymExpr.dotSum as bs).eval σ)
  | [], [] => fun _ => rfl
  | _ :: _, [] => fun h => absurd h (by simp)
  | [], _ :: _ => fun h => absurd h (by simp)
  | a :: as, b :: bs => fun h => by
    have h2 : as.length = bs.length := by simpa [List.length_cons] using h
    simp [SymExpr.dotSum, SymExpr.eval, dotProd, List.map_cons,
      dotSum_eval σ as bs h2]

/-- The symbolic packed bytes evaluate to the concrete `packedBytes` of the
32-bit-reduced component word (the concretized operand). -/
theorem packedBytes_eval (σ : Nat → Int) (e : SymExpr) :
    [(SymExpr.packedByte 0 e).eval σ, (SymExpr.packedByte 1 e).eval σ,
      (SymExpr.packedByte 2 e).eval σ, (SymExpr.packedByte 3 e).eval σ]
      = packedBytes (e.eval σ % 2 ^ 32) := by
  simp [SymExpr.packedByte, SymExpr.eval, packedBytes, Int.emod_emod]

/-- Each symbolic packed byte is a value in `[0, 256)` (the four divisors
`256 ^ k` for `k < 4` are below `2 ^ 32`, so the `idiv` guard fires on a
nonzero divisor). -/
theorem packedByte_eval_bounds (σ : Nat → Int) {k : Nat} (hk : k < 4)
    (a : SymExpr) :
    0 ≤ (SymExpr.packedByte k a).eval σ ∧
      (SymExpr.packedByte k a).eval σ < 256 := by
  rcases (by omega : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3) with rfl | rfl | rfl | rfl
  all_goals simp [SymExpr.packedByte, SymExpr.eval] <;> omega

/-- The symbolic sign-extension wrapper evaluates to the concrete `sbyte`
reading of a byte (a value in `[0, 256)` — where `byte % 2 ^ 32 = byte`,
so the unsigned width-32 comparison decides the same proposition). -/
theorem sgbyte_eval (σ : Nat → Int) (sg : Bool) (b : SymExpr)
    (hb : 0 ≤ b.eval σ ∧ b.eval σ < 256) :
    (SymExpr.sgbyte sg b).eval σ = if sg then sbyte (b.eval σ) else b.eval σ := by
  have h32 : b.eval σ % 4294967296 = b.eval σ := by omega
  cases sg with
  | false => simp [SymExpr.sgbyte]
  | true =>
    by_cases hb : b.eval σ < 128 <;>
      simp [SymExpr.sgbyte, SymExpr.eval, sbyte, intCmp, h32, hb]

/-- The byte-wise product sum of one component pair evaluates to the
concrete packed sum over `packedBytes` of the concretized operands (the
`sumZipProd` of the `sbyte`-mapped bytes — including the trailing `+ 0`). -/
theorem packedPair_eval (σ : Nat → Int) (sg : Bool) (a b : SymExpr) :
    sumZipProd
      ((packedBytes (a.eval σ % 2 ^ 32)).map fun x => if sg then sbyte x else x)
      ((packedBytes (b.eval σ % 2 ^ 32)).map fun x => if sg then sbyte x else x)
    = (SymExpr.packedPair sg a b).eval σ := by
  rw [← packedBytes_eval σ a, ← packedBytes_eval σ b]
  simp only [List.map_cons, List.map_nil, sumZipProd, SymExpr.packedPair,
    SymExpr.eval_add, SymExpr.eval_mul, SymExpr.eval]
  simp only [sgbyte_eval σ sg (SymExpr.packedByte 0 a)
      (packedByte_eval_bounds σ (by omega) a),
    sgbyte_eval σ sg (SymExpr.packedByte 1 a)
      (packedByte_eval_bounds σ (by omega) a),
    sgbyte_eval σ sg (SymExpr.packedByte 2 a)
      (packedByte_eval_bounds σ (by omega) a),
    sgbyte_eval σ sg (SymExpr.packedByte 3 a)
      (packedByte_eval_bounds σ (by omega) a),
    sgbyte_eval σ sg (SymExpr.packedByte 0 b)
      (packedByte_eval_bounds σ (by omega) b),
    sgbyte_eval σ sg (SymExpr.packedByte 1 b)
      (packedByte_eval_bounds σ (by omega) b),
    sgbyte_eval σ sg (SymExpr.packedByte 2 b)
      (packedByte_eval_bounds σ (by omega) b),
    sgbyte_eval σ sg (SymExpr.packedByte 3 b)
      (packedByte_eval_bounds σ (by omega) b)]

/-- The packed symbolic dot evaluates to the concrete `dotProdPacked` of the
concretized (32-bit-reduced) component words — the mirror of `dotSum_eval`
for the packed reading (equal lengths; a length mismatch returns `none`,
which the guards rule out). -/
theorem dotSumPacked_eval (σ : Nat → Int) (sg : Bool) :
    ∀ (as bs : List SymExpr), as.length = bs.length →
      dotProdPacked sg (as.map (fun e => e.eval σ % 2 ^ 32))
        (bs.map (fun e => e.eval σ % 2 ^ 32)) =
        some ((SymExpr.dotSumPacked sg as bs).eval σ)
  | [], [] => fun _ => rfl
  | _ :: _, [] => fun h => absurd h (by simp)
  | [], _ :: _ => fun h => absurd h (by simp)
  | a :: as, b :: bs => fun h => by
    have h2 : as.length = bs.length := by simpa [List.length_cons] using h
    simp only [dotProdPacked, List.map_cons]
    rw [dotSumPacked_eval σ sg as bs h2]
    simp only [Option.map_some]
    rw [packedPair_eval σ sg a b]
    simp only [SymExpr.dotSumPacked, SymExpr.eval_add]

/-- Concretizing an all-integer component list extracts exactly its
expressions' residues at the component width. -/
theorem intsW_map_concrete {σ : Nat → Int} {w : Nat} :
    ∀ (vs : List SymVal), SymVal.allIntsW w vs = true →
      Val.intsW w (vs.map (SymVal.concrete σ)) =
        some ((SymVal.intExprs vs).map fun e => SymExpr.eval σ e % 2 ^ w)
  | [], _ => rfl
  | head :: tail, h => by
    cases head with
    | int w1 e =>
      simp only [SymVal.allIntsW] at h
      split at h
      · next hw =>
        simp [Val.intsW, SymVal.concrete, SymVal.intExprs, List.map_cons, hw,
          intsW_map_concrete tail h]
      · next hw => simp at h
    | float b w' => simp [SymVal.allIntsW] at h
    | ptr sc a => simp [SymVal.allIntsW] at h
    | vec xs => simp [SymVal.allIntsW] at h

/-- A successful concrete extraction of a cons list yields the head's
residue consed onto the tail's extraction. -/
theorem intsW_map_concrete_cons {σ : Nat → Int} {w w1 : Nat} {e1 : SymExpr}
    {xs' : List SymVal} {us : List Int}
    (hw : w1 = w)
    (htails : SymVal.allIntsW w xs' = true)
    (h : Val.intsW w (List.map (SymVal.concrete σ)
      (SymVal.int w1 e1 :: xs')) = some us) :
    us = (SymExpr.eval σ e1 % 2 ^ w) ::
      ((SymVal.intExprs xs').map fun e => SymExpr.eval σ e % 2 ^ w) := by
  have hall : SymVal.allIntsW w (.int w1 e1 :: xs') = true := by
    simp only [SymVal.allIntsW]
    rw [hw]
    simp [htails]
  have hfull := intsW_map_concrete (σ := σ) (.int w1 e1 :: xs') hall
  rw [hfull] at h
  simp only [SymVal.intExprs, List.map_cons] at h
  injection h with heq
  exact heq.symm

/-- The converse: a successful concrete extraction means every component
is an integer of that width. -/
theorem allIntsW_of_intsW {σ : Nat → Int} {w : Nat} :
    ∀ (vs : List SymVal) {us : List Int},
      Val.intsW w (vs.map (SymVal.concrete σ)) = some us →
      SymVal.allIntsW w vs = true
  | [], _, _ => rfl
  | head :: tail, us, h => by
    cases head with
    | int w1 e =>
      simp only [SymVal.concrete, Val.intsW, List.map_cons] at h
      split at h
      · next hw =>
        cases htail : Val.intsW w (tail.map (SymVal.concrete σ)) with
        | none => simp [htail] at h
        | some us' =>
          simp [htail] at h
          simp [SymVal.allIntsW, hw, allIntsW_of_intsW tail htail]
      · next hw => simp at h
    | float b w' => simp [SymVal.concrete, Val.intsW, List.map_cons] at h
    | ptr sc a => simp [SymVal.concrete, Val.intsW, List.map_cons] at h
    | vec xs => simp [SymVal.concrete, Val.intsW, List.map_cons] at h

/-- `intExprs` preserves length on all-integer lists. -/
theorem SymVal.intExprs_length {w : Nat} :
    ∀ (vs : List SymVal), SymVal.allIntsW w vs = true →
      (SymVal.intExprs vs).length = vs.length
  | [], _ => rfl
  | .int w1 e :: vs, h => by
    by_cases hw : w1 = w
    · have hvs : SymVal.allIntsW w vs = true := by
        simpa [SymVal.allIntsW, hw] using h
      have ih := SymVal.intExprs_length vs hvs
      simp only [SymVal.intExprs, List.length_cons]
      omega
    · simp [hw, SymVal.allIntsW] at h
  | head :: tail, h => by
    cases head with
    | int w1 e =>
      by_cases hw : w1 = w
      · have hvs : SymVal.allIntsW w tail = true := by
          simpa [SymVal.allIntsW, hw] using h
        have ih := SymVal.intExprs_length tail hvs
        simp only [SymVal.intExprs, List.length_cons]
        omega
      · simp [hw, SymVal.allIntsW] at h
    | float b w' => simp [SymVal.allIntsW] at h
    | ptr sc a => simp [SymVal.allIntsW] at h
    | vec xs => simp [SymVal.allIntsW] at h

/-- Fusing a map of evaluations with a map of residues. -/
theorem map_eval_mod {σ : Nat → Int} {w : Nat} (l : List SymExpr) :
    ((l.map fun e => SymExpr.eval σ e).map fun x => x % 2 ^ w) =
      l.map fun e => SymExpr.eval σ e % 2 ^ w := by
  induction l with
  | nil => rfl
  | cons e l ih => simp [List.map, ih]

/-- The dot product commutes with taking residues modulo the width: if the
residue-dot succeeds, the raw dot succeeds and the results agree mod
`2 ^ w` (each pairwise product agrees, and so does the sum). -/
theorem dotProd_emod_some (w : Nat) :
    ∀ (xs ys : List Int) (a : Int),
      xs.length = ys.length →
      dotProd (xs.map fun x => x % 2 ^ w) (ys.map fun y => y % 2 ^ w) = some a →
      ∃ b, dotProd xs ys = some b ∧ a % 2 ^ w = b % 2 ^ w := by
  intro xs ys a hlen h
  induction xs generalizing ys a with
  | nil =>
    cases ys with
    | nil =>
      simp only [dotProd] at h
      injection h with ha
      subst ha
      exact ⟨0, rfl, rfl⟩
    | cons y ys => simp at hlen
  | cons x xs ih =>
    cases ys with
    | nil => simp at hlen
    | cons y ys =>
      have h2 : xs.length = ys.length := by simpa [List.length_cons] using hlen
      simp only [dotProd, List.map_cons] at h
      cases hz : dotProd (xs.map fun t => t % 2 ^ w) (ys.map fun t => t % 2 ^ w) with
      | none => simp [hz] at h
      | some s =>
        simp only [hz, Option.map_some, Option.some.injEq] at h
        obtain ⟨b, hzb, hb⟩ := ih ys s h2 hz
        subst h
        refine ⟨x * y + b, by simp [dotProd, hzb], ?_⟩
        simp [Int.add_emod, Int.mul_emod, hb]

/-- The dot-result/zip correspondence: when the concrete dot succeeds on
concretized components, the symbolic zip produces the matching symbolic
integer whose evaluation agrees modulo the width (the unpacked reading —
`zipIDotS` mirrors `packed = false`). -/
theorem zipIDotS_concrete {σ : Nat → Int} {sg : Bool} {w : Nat}
    {xs ys : List SymVal} {z : Int}
    (hcon : dotResult sg false w (xs.map (SymVal.concrete σ))
      (ys.map (SymVal.concrete σ)) = some z) :
    ∃ e, SymVal.zipIDotS sg false xs ys = some (.int w e) ∧
      SymExpr.eval σ e % 2 ^ w = z % 2 ^ w := by
  simp only [dotResult] at hcon
  split at hcon
  · next hlen =>
    have hlen2 : xs.length = ys.length := by
      simpa [List.length_map] using hlen.1
    have hne : xs.length ≠ 0 := by
      simpa [List.length_map] using hlen.2
    obtain ⟨x, xs', rfl⟩ : ∃ x xs', xs = x :: xs' := by
      cases xs with
      | nil => simp at hne
      | cons x xs' => exact ⟨x, xs', rfl⟩
    obtain ⟨y, ys', rfl⟩ : ∃ y ys', ys = y :: ys' := by
      cases ys with
      | nil => simp at hlen2
      | cons y ys' => exact ⟨y, ys', rfl⟩
    have hlen3 : xs'.length = ys'.length := by
      simpa [List.length_cons] using hlen2
    cases hx : x with
    | int w1 e1 =>
      cases hix : Val.intsW w
          (SymVal.concrete σ (.int w1 e1) :: List.map (SymVal.concrete σ) xs') with
      | none => simp [hx, hix] at hcon
      | some us =>
        cases hy : y with
        | int w2 e2 =>
          cases hiy : Val.intsW w
              (SymVal.concrete σ (.int w2 e2) :: List.map (SymVal.concrete σ) ys') with
          | none => simp [hx, hy, hix, hiy] at hcon
          | some vs =>
            simp [hx, hy, hix, hiy] at hcon
            have hallx := allIntsW_of_intsW (.int w1 e1 :: xs') hix
            have hally := allIntsW_of_intsW (.int w2 e2 :: ys') hiy
            simp only [SymVal.allIntsW] at hallx
            split at hallx
            · next hw1 =>
              simp only [SymVal.allIntsW] at hally
              split at hally
              · next hw2 =>
                have hlenI : (SymVal.intExprs (x :: xs')).length =
                    (SymVal.intExprs (y :: ys')).length := by
                  simp [hx, hy, SymVal.intExprs,
                    SymVal.intExprs_length xs' hallx,
                    SymVal.intExprs_length ys' hally,
                    List.length_cons, hlen3, Nat.add_right_cancel]
                have hus' := intsW_map_concrete_cons hw1 hallx hix
                have hvs' := intsW_map_concrete_cons hw2 hally hiy
                subst hus'
                subst hvs'
                have hpre : dotProd
                    (((SymVal.intExprs (x :: xs')).map
                      fun e => SymExpr.eval σ e).map fun x => x % 2 ^ w)
                    (((SymVal.intExprs (y :: ys')).map
                      fun e => SymExpr.eval σ e).map fun x => x % 2 ^ w) = some z := by
                  rw [map_eval_mod, map_eval_mod]
                  simpa [hx, hy, SymVal.intExprs, hw1] using hcon
                have hlenIJ :
                    ((SymVal.intExprs (x :: xs')).map
                      fun e => SymExpr.eval σ e).length =
                    ((SymVal.intExprs (y :: ys')).map
                      fun e => SymExpr.eval σ e).length := by
                  simp [hx, hy, List.map, SymVal.intExprs,
                    SymVal.intExprs_length xs' hallx,
                    SymVal.intExprs_length ys' hally,
                    List.length_cons, hlen3, Nat.add_right_cancel]
                obtain ⟨b, hzb, hb⟩ := dotProd_emod_some w
                  ((SymVal.intExprs (x :: xs')).map
                    fun e => SymExpr.eval σ e)
                  ((SymVal.intExprs (y :: ys')).map
                    fun e => SymExpr.eval σ e)
                  z hlenIJ hpre
                rw [dotSum_eval σ _ _ hlenI] at hzb
                simp only [hx, hy, SymVal.intExprs] at hzb
                injection hzb with heqb
                refine
                  ⟨SymExpr.dotSum (e1 :: SymVal.intExprs xs')
                    (e2 :: SymVal.intExprs ys'), ?_, ?_⟩
                · simp [hx, hy, SymVal.zipIDotS, SymVal.allIntsW,
                    SymVal.intExprs, hlen3, hallx, hally, hw1, hw2]
                · rw [heqb, hb]
              · next hw2 => simp at hally
            · next hw1 => simp at hallx
        | float b w' =>
          simp [hx, hy, hix, SymVal.concrete, Val.intsW, List.map_cons] at hcon
        | ptr sc a =>
          simp [hx, hy, hix, SymVal.concrete, Val.intsW, List.map_cons] at hcon
        | vec xs2 =>
          simp [hx, hy, hix, SymVal.concrete, Val.intsW, List.map_cons] at hcon
    | float b w' =>
      simp [hx, SymVal.concrete, Val.intsW, List.map_cons] at hcon
    | ptr sc a =>
      simp [hx, SymVal.concrete, Val.intsW, List.map_cons] at hcon
    | vec xs2 =>
      simp [hx, SymVal.concrete, Val.intsW, List.map_cons] at hcon
  · next hlen => cases hcon

/-- The packed dot-result/zip correspondence: when the concrete packed dot
succeeds on concretized components (which forces the 32-bit reading), the
symbolic packed zip produces the matching symbolic 32-bit integer whose
evaluation agrees modulo `2 ^ 32` — the mirror of `zipIDotS_concrete` for
the packed reading. -/
theorem zipIDotS_packed_concrete {σ : Nat → Int} {sg : Bool} {w : Nat}
    {xs ys : List SymVal} {z : Int}
    (hcon : dotResult sg true w (xs.map (SymVal.concrete σ))
      (ys.map (SymVal.concrete σ)) = some z) :
    w = 32 ∧ ∃ e, SymVal.zipIDotS sg true xs ys = some (.int 32 e) ∧
      SymExpr.eval σ e % 2 ^ 32 = z % 2 ^ 32 := by
  simp only [dotResult] at hcon
  split at hcon
  · next hlen =>
    have hlen2 : xs.length = ys.length := by
      simpa [List.length_map] using hlen.1
    have hne : xs.length ≠ 0 := by
      simpa [List.length_map] using hlen.2
    simp only [if_true] at hcon
    split at hcon
    · next hw =>
      obtain ⟨x, xs', rfl⟩ : ∃ x xs', xs = x :: xs' := by
        cases xs with
        | nil => simp at hne
        | cons x xs' => exact ⟨x, xs', rfl⟩
      obtain ⟨y, ys', rfl⟩ : ∃ y ys', ys = y :: ys' := by
        cases ys with
        | nil => simp at hlen2
        | cons y ys' => exact ⟨y, ys', rfl⟩
      have hlen3 : xs'.length = ys'.length := by
        simpa [List.length_cons] using hlen2
      cases hx : x with
      | int w1 e1 =>
        cases hix : Val.intsW 32
            (SymVal.concrete σ (.int w1 e1) :: List.map (SymVal.concrete σ) xs') with
        | none => simp [hx, hix] at hcon
        | some us =>
          cases hy : y with
          | int w2 e2 =>
            cases hiy : Val.intsW 32
                (SymVal.concrete σ (.int w2 e2) :: List.map (SymVal.concrete σ) ys') with
            | none => simp [hx, hy, hix, hiy] at hcon
            | some vs =>
              simp [hx, hy, hix, hiy] at hcon
              have hallx := allIntsW_of_intsW (.int w1 e1 :: xs') hix
              have hally := allIntsW_of_intsW (.int w2 e2 :: ys') hiy
              simp only [SymVal.allIntsW] at hallx
              split at hallx
              · next hw1 =>
                simp only [SymVal.allIntsW] at hally
                split at hally
                · next hw2 =>
                  have hlenI : (SymVal.intExprs (x :: xs')).length =
                      (SymVal.intExprs (y :: ys')).length := by
                    simp [hx, hy, SymVal.intExprs,
                      SymVal.intExprs_length xs' hallx,
                      SymVal.intExprs_length ys' hally,
                      List.length_cons, hlen3, Nat.add_right_cancel]
                  have hus' := intsW_map_concrete_cons hw1 hallx hix
                  have hvs' := intsW_map_concrete_cons hw2 hally hiy
                  subst hus'
                  subst hvs'
                  have hpre : dotProdPacked sg
                      ((SymVal.intExprs (x :: xs')).map
                        fun e => SymExpr.eval σ e % 2 ^ 32)
                      ((SymVal.intExprs (y :: ys')).map
                        fun e => SymExpr.eval σ e % 2 ^ 32) = some z := by
                    simp only [hx, hy, SymVal.intExprs, List.map_cons]
                    exact hcon
                  rw [dotSumPacked_eval σ sg
                    (SymVal.intExprs (x :: xs')) (SymVal.intExprs (y :: ys'))
                    hlenI] at hpre
                  injection hpre with heqb
                  simp only [hx, hy, SymVal.intExprs] at heqb
                  refine
                    ⟨hw, SymExpr.dotSumPacked sg
                      (e1 :: SymVal.intExprs xs')
                      (e2 :: SymVal.intExprs ys'), ?_, ?_⟩
                  · simp [hx, hy, SymVal.zipIDotS, SymVal.allIntsW,
                      SymVal.intExprs, hlen3, hallx, hally, hw1, hw2]
                  · rw [heqb]
                · next hw2 => simp at hally
              · next hw1 => simp at hallx
          | float b w' =>
            simp [hx, hy, hix, SymVal.concrete, Val.intsW, List.map_cons] at hcon
          | ptr sc a =>
            simp [hx, hy, hix, SymVal.concrete, Val.intsW, List.map_cons] at hcon
          | vec xs2 =>
            simp [hx, hy, hix, SymVal.concrete, Val.intsW, List.map_cons] at hcon
      | float b w' =>
        simp [hx, SymVal.concrete, Val.intsW, List.map_cons] at hcon
      | ptr sc a =>
        simp [hx, SymVal.concrete, Val.intsW, List.map_cons] at hcon
      | vec xs2 =>
        simp [hx, SymVal.concrete, Val.intsW, List.map_cons] at hcon
    · next hw' => cases hcon
  · next hlen => cases hcon

/-- Updating one register to a concrete 32-bit-style integer: the four
register-file components of `Match` survive the update (the written entry
matches by the evaluation hypothesis; the others are untouched). -/
theorem Match_setVal_int {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c : Config}
    {r : Id} {w : Nat} {e : SymExpr} {z : Int}
    (hM : Match σ s sm c)
    (he : SymExpr.eval σ e % 2 ^ w = z % 2 ^ w) :
    Match σ (upd s r (some (.int w e))) sm (c.setVal r (.int (z % 2 ^ w) w)) := by
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    by_cases hjr : j = r
    · subst hjr; rw [upd_same] at hj
      injection hj with hie
      injection hie with hw' he'
      subst hw'; subst he'
      rw [Config.setVal_vals]
      simp [he]
    · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc a' hj
    by_cases hjr : j = r
    · subst hjr; rw [upd_same] at hj; cases hj
    · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc a' hj
  · intro j f' e' hj
    by_cases hjr : j = r
    · subst hjr; rw [upd_same] at hj; cases hj
    · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j f' e' hj
  · intro j xs' hj
    by_cases hjr : j = r
    · subst hjr; rw [upd_same] at hj; cases hj
    · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs' hj

/-- **Step soundness for `OpUDot`** (both readings — the unpacked reading
via `zipIDotS_concrete`, the packed 32-bit reading via
`zipIDotS_packed_concrete`). -/
theorem symUDot_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {packed : Bool} {w : Nat} {sgr : Bool} {xs ys : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sgr))
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hexec : exec (.udot ty r a b packed) c = .next c') :
    Match σ (s.symIDot false packed r a b) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 a xs ha
  have hcb : c.vals b = some (.vec (ys.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 b ys hb
  simp only [exec, dotStep, hty, hca, hcb] at hexec
  split at hexec
  · next hlen => cases hexec
  · next hlen =>
    revert hexec
    generalize hz : dotResult false packed w (xs.map (SymVal.concrete σ))
      (ys.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some z =>
      intro hexec
      cases hexec
      cases packed with
      | false =>
        obtain ⟨e, hzip, he⟩ := zipIDotS_concrete hz
        rw [SymRegs.symIDot_eq ha hb hzip]
        exact Match_setVal_int hM he
      | true =>
        obtain ⟨hw, e, hzip, he⟩ := zipIDotS_packed_concrete hz
        subst hw
        rw [SymRegs.symIDot_eq ha hb hzip]
        exact Match_setVal_int hM he

/-- **Step soundness for `OpSDot`** (both readings — the unpacked reading
via `zipIDotS_concrete`, the packed 32-bit reading via
`zipIDotS_packed_concrete`). -/
theorem symSDot_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {packed : Bool} {w : Nat} {sgr : Bool} {xs ys : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sgr))
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hexec : exec (.sdot ty r a b packed) c = .next c') :
    Match σ (s.symIDot true packed r a b) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 a xs ha
  have hcb : c.vals b = some (.vec (ys.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 b ys hb
  simp only [exec, dotStep, hty, hca, hcb] at hexec
  split at hexec
  · next hlen => cases hexec
  · next hlen =>
    revert hexec
    generalize hz : dotResult true packed w (xs.map (SymVal.concrete σ))
      (ys.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some z =>
      intro hexec
      cases hexec
      cases packed with
      | false =>
        obtain ⟨e, hzip, he⟩ := zipIDotS_concrete hz
        rw [SymRegs.symIDot_eq ha hb hzip]
        exact Match_setVal_int hM he
      | true =>
        obtain ⟨hw, e, hzip, he⟩ := zipIDotS_packed_concrete hz
        subst hw
        rw [SymRegs.symIDot_eq ha hb hzip]
        exact Match_setVal_int hM he

/-- Symbolic `OpSNegate`: the two's-complement negation as `0 - e` (simplifies operand). -/
def SymRegs.symNeg (s : SymRegs) (r a : Id) : SymRegs :=
  match (s a).map SymVal.simplify with
  | some (.int w e) => upd s r (some (.int w (.sub (.const 0) e)))
  | _ => s

theorem SymRegs.symNeg_eq {s : SymRegs} {r a : Id} {w : Nat} {e : SymExpr}
    (ha : s a = some (.int w e)) :
    s.symNeg r a = upd s r (some (.int w (.sub (.const 0) e.simplify))) := by
  simp [SymRegs.symNeg, ha, SymVal.simplify]

/-- **Step soundness for `OpSNegate`.** -/
theorem symNeg_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : s a = some (.int w e))
    (hexec : exec (.ineg ty r a) c = .next c') :
    Match σ (s.symNeg r a) sm c' := by
  have hca : c.vals a = some (.int (e.eval σ % 2 ^ w) w) := by simpa [SymVal.concrete] using hM.1.concrete ha
  simp only [exec, hty, hca, ite_true, true_and] at hexec
  cases hexec
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    rw [SymRegs.symNeg_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals]
      have hneg : (0 - e.eval σ % 2 ^ w) % 2 ^ w = (0 - e.eval σ) % 2 ^ w := by
        have h := emod_sub w 0 (e.eval σ)
        rwa [Int.zero_emod] at h
      simp only [SymExpr.eval, SymExpr.eval_simplify]
      exact congrArg (fun z => some (Val.int z w)) hneg
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc a' hj
    rw [SymRegs.symNeg_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc a' hj
  · intro j w' e' hj
    rw [SymRegs.symNeg_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j w' e' hj
  · intro j xs hj
    rw [SymRegs.symNeg_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs hj

/-- Symbolic `OpCopyObject` (simplifies operand value). -/
def SymRegs.symCopy (s : SymRegs) (r a : Id) : SymRegs :=
  match (s a).map SymVal.simplify with
  | some v => upd s r (some v)
  | none => s

theorem SymRegs.symCopy_eq {s : SymRegs} {r a : Id} {v : SymVal} (ha : s a = some v) :
    s.symCopy r a = upd s r (some v.simplify) := by
  simp [SymRegs.symCopy, ha]

/-- **Step soundness for `OpCopyObject`.** -/
theorem symCopy_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a : Id} {v : SymVal}
    (hM : Match σ s sm c) (ha : s a = some v)
    (hexec : exec (.copy ty r a) c = .next c') :
    Match σ (s.symCopy r a) sm c' := by
  have hcv : c.vals a = some (v.concrete σ) := by simpa [SymVal.concrete] using hM.1.concrete ha
  simp only [exec, hcv] at hexec
  cases hexec
  refine ⟨?_, hM.2⟩
  rw [SymRegs.symCopy_eq ha]
  exact MatchRegs.upd hM.1 (SymVal.concrete_simplify σ v).symm

/-- Symbolic `OpBitcast`: the value-level tag swap between integer and
float at the same width (the expression is kept). -/
def SymRegs.symBitcast (s : SymRegs) (r a : Id) : SymRegs :=
  match (s a).map SymVal.simplify with
  | some (.int w e) => upd s r (some (.float w e))
  | some (.float w e) => upd s r (some (.int w e))
  | _ => s

theorem SymRegs.symBitcast_eq_int {s : SymRegs} {r a : Id} {w : Nat} {e : SymExpr}
    (ha : s a = some (.int w e)) :
    s.symBitcast r a = upd s r (some (.float w e.simplify)) := by
  simp [SymRegs.symBitcast, SymVal.simplify, ha]

theorem SymRegs.symBitcast_eq_float {s : SymRegs} {r a : Id} {w : Nat} {e : SymExpr}
    (ha : s a = some (.float w e)) :
    s.symBitcast r a = upd s r (some (.int w e.simplify)) := by
  simp [SymRegs.symBitcast, SymVal.simplify, ha]

/-- **Step soundness for `OpBitcast`.** The bits are kept: the stored
concrete value is the operand's, and the flipped symbolic tag's concrete
value is the same by `eval_simplify`. -/
theorem symBitcast_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a : Id} {v : SymVal}
    (hM : Match σ s sm c) (ha : s a = some v)
    (hexec : exec (.bitcast ty r a) c = .next c') :
    Match σ (s.symBitcast r a) sm c' := by
  have hcv : c.vals a = some (v.concrete σ) := by simpa [SymVal.concrete] using hM.1.concrete ha
  cases v with
  | int w e =>
    cases hc : c.types ty with
    | none => simp [exec, hcv, hc, SymVal.concrete] at hexec
    | some sT =>
      cases sT with
      | float w0 =>
        simp only [exec, hcv, hc, SymVal.concrete] at hexec
        split at hexec
        · cases hexec
          rw [SymRegs.symBitcast_eq_int ha]
          refine ⟨MatchRegs.upd hM.1 ?_, hM.2⟩
          simp [SymVal.concrete, SymExpr.eval_simplify]
        · simp at hexec
      | int w0 sg => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | void => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | bool => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | pointer sc p => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | vector comp n => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | array elem len => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | matrix col n => simp [exec, hcv, hc, SymVal.concrete] at hexec
  | float w e =>
    cases hc : c.types ty with
    | none => simp [exec, hcv, hc, SymVal.concrete] at hexec
    | some sT =>
      cases sT with
      | int w0 sg =>
        simp only [exec, hcv, hc, SymVal.concrete] at hexec
        split at hexec
        · cases hexec
          rw [SymRegs.symBitcast_eq_float ha]
          refine ⟨MatchRegs.upd hM.1 ?_, hM.2⟩
          simp [SymVal.concrete, SymExpr.eval_simplify]
        · simp at hexec
      | float w0 => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | void => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | bool => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | pointer sc p => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | vector comp n => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | array elem len => simp [exec, hcv, hc, SymVal.concrete] at hexec
      | matrix col n => simp [exec, hcv, hc, SymVal.concrete] at hexec
  | ptr sc a0 => simp [exec, hcv, SymVal.concrete] at hexec
  | vec xs => simp [exec, hcv, SymVal.concrete] at hexec

/-- The componentwise symbolic logical negation. -/
def SymVal.mapNotS : List SymVal → Option (List SymVal)
  | [] => some []
  | .int w e :: xs => (mapNotS xs).map fun zs => .int w (.bxor w e (.const 1)) :: zs
  | _ => none

/-- Symbolic `OpLogicalNot`: the negation of the 0/1 boolean
representation (`xor` with 1 on the simplified operand). -/
def SymRegs.symLogicalNot (s : SymRegs) (r a : Id) : SymRegs :=
  match (s a).map SymVal.simplify with
  | some (.int w e) => upd s r (some (.int w (.bxor w e (.const 1))))
  | some (.vec xs) =>
    match SymVal.mapNotS xs with
    | some vs => upd s r (some (.vec vs))
    | none => s
  | _ => s

theorem SymRegs.symLogicalNot_eq {s : SymRegs} {r a : Id} {w : Nat} {e : SymExpr}
    (ha : s a = some (.int w e)) :
    s.symLogicalNot r a =
      upd s r (some (.int w (.bxor w e.simplify (.const 1)))) := by
  simp [SymRegs.symLogicalNot, SymVal.simplify, ha]

theorem SymRegs.symLogicalNot_eq_vec {s : SymRegs} {r a : Id} {xs vs : List SymVal}
    (ha : s a = some (.vec xs)) (hz : SymVal.mapNotS xs = some vs) :
    s.symLogicalNot r a = upd s r (some (.vec vs)) := by
  simp [SymRegs.symLogicalNot, SymVal.simplify, ha, hz]

/-- Symbolic `OpAll`/`OpAny`: the boolean vector's components folded to
their conjunction/disjunction (the subset stores booleans as 0/1
integers; the result carries the head component's width). -/
def SymRegs.symAllAny (s : SymRegs) (isAll : Bool) (r a : Id) : SymRegs :=
  match (s a).map SymVal.simplify with
  | some (.vec xs) =>
    match SymVal.allAnyS isAll xs with
    | some (wd, e) => upd s r (some (.int wd e))
    | none => s
  | _ => s

theorem SymRegs.symAllAny_eq {s : SymRegs} {isAll : Bool} {r a : Id}
    {xs : List SymVal} {wd : Nat} {e : SymExpr}
    (ha : s a = some (.vec xs))
    (hz : SymVal.allAnyS isAll xs = some (wd, e)) :
    s.symAllAny isAll r a = upd s r (some (.int wd e)) := by
  simp [SymRegs.symAllAny, SymVal.simplify, ha, hz]

/-- **Step soundness for `OpLogicalAnd`.** The exec formula is the
symbolic `band` evaluation on the width-reduced operands, so the Match
closes by `rfl` after unfolding. -/
theorem symLogicalAnd_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some .bool)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.logicalAnd ty r a b) c = .next c') :
    Match σ (s.symIBin IOp.and r a b) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.1 a wa ea ha
  have hcb : c.vals b = some (.int (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.1 b wb eb hb
  simp only [exec, hty, hca, hcb, true_and] at hexec
  cases hexec
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    rw [SymRegs.symIBin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hwa]
      simp only [SymExpr.eval, SymExpr.ofIBin, SymExpr.eval_simplify]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc a' hj
    rw [SymRegs.symIBin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc a' hj
  · intro j w' e' hj
    rw [SymRegs.symIBin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j w' e' hj
  · intro j xs hj
    rw [SymRegs.symIBin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs hj

/-- **Step soundness for `OpLogicalOr`.** -/
theorem symLogicalOr_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some .bool)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.logicalOr ty r a b) c = .next c') :
    Match σ (s.symIBin IOp.or r a b) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.1 a wa ea ha
  have hcb : c.vals b = some (.int (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.1 b wb eb hb
  simp only [exec, hty, hca, hcb, true_and] at hexec
  cases hexec
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    rw [SymRegs.symIBin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hwa]
      simp only [SymExpr.eval, SymExpr.ofIBin, SymExpr.eval_simplify]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc a' hj
    rw [SymRegs.symIBin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc a' hj
  · intro j w' e' hj
    rw [SymRegs.symIBin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j w' e' hj
  · intro j xs hj
    rw [SymRegs.symIBin_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs hj

/-- **Step soundness for `OpLogicalNot`.** The exec formula is the
symbolic `bxor`-with-1 evaluation on the width-reduced operand. -/
theorem symLogicalNot_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a w : Nat} {wa : Nat} {ea : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some .bool)
    (ha : s a = some (.int wa ea))
    (hwa : wa = w)
    (hexec : exec (.logicalNot ty r a) c = .next c') :
    Match σ (s.symLogicalNot r a) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.1 a wa ea ha
  simp only [exec, hty, hca] at hexec
  cases hexec
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    rw [SymRegs.symLogicalNot_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hwa]
      simp only [SymExpr.eval, SymExpr.eval_simplify, hwa]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc a' hj
    rw [SymRegs.symLogicalNot_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc a' hj
  · intro j w' e' hj
    rw [SymRegs.symLogicalNot_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j w' e' hj
  · intro j xs hj
    rw [SymRegs.symLogicalNot_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs hj

/-- The symbolic `OpAll`/`OpAny` fold reads the concrete components'
nonzero-ness exactly: each component's `icmp ne0` test evaluates to the
same 0/1 as `Val.allAny`'s `decide (z ≠ 0)`, and the `ite` chain folds
them as the concrete `&&`/`||` do. -/
theorem SymVal.allAnyS_concrete {σ : Nat → Int} {isAll : Bool}
    (xs : List SymVal) :
    ∀ (wd : Nat) (b : Bool),
      Val.allAny isAll (xs.map (SymVal.concrete σ)) = some (wd, b) →
      ∃ e, SymVal.allAnyS isAll xs = some (wd, e) ∧ e.eval σ = if b then 1 else 0 := by
  induction xs with
  | nil =>
    intro wd b h
    simp [Val.allAny] at h
  | cons x xs ih =>
    intro wd b h
    cases hx : x with
    | int w e =>
      subst hx
      revert h
      revert ih
      cases xs with
      | nil =>
        intro ih h
        simp only [SymVal.concrete, Val.allAny, List.map_cons, List.map_nil,
          Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨hwd, hb⟩ := h
        rw [← hwd]
        subst hb
        simp only [SymVal.allAnyS]
        refine ⟨SymExpr.icmp w .ne e (.const 0), rfl, ?_⟩
        simp [SymExpr.eval, intCmp]
      | cons y ys =>
        intro ih h
        simp only [SymVal.concrete, List.map_cons] at h
        simp only [Val.allAny_int_cons] at h
        cases hp : Val.allAny isAll (SymVal.concrete σ y :: ys.map (SymVal.concrete σ)) with
        | none => simp [hp] at h
        | some p =>
          obtain ⟨wd', b'⟩ := p
          simp only [hp, Option.some.injEq, Prod.mk.injEq] at h
          obtain ⟨hwd, hb⟩ := h
          rw [← hwd]
          subst hb
          obtain ⟨e', he's, hev⟩ := ih wd' b' hp
          simp only [SymVal.allAnyS, he's]
          by_cases hia : isAll = true <;> simp [hia]
          · try refine ⟨SymExpr.ite (SymExpr.icmp w .ne e (.const 0)) e' (.const 0), rfl, ?_⟩
            simp [SymExpr.eval, intCmp, hev]
            rcases Classical.em (2 ^ w ∣ SymExpr.eval σ e) with hD | hD <;> simp [hD]
          · try refine ⟨SymExpr.ite (SymExpr.icmp w .ne e (.const 0)) (.const 1) e', rfl, ?_⟩
            simp [SymExpr.eval, intCmp, hev]
            rcases Classical.em (2 ^ w ∣ SymExpr.eval σ e) with hD | hD <;> simp [hD]
    | float w e =>
      subst hx
      simp [SymVal.concrete, Val.allAny] at h
    | ptr sc a =>
      subst hx
      simp [SymVal.concrete, Val.allAny] at h
    | vec ys =>
      subst hx
      simp [SymVal.concrete, Val.allAny] at h

/-- **Step soundness for `OpAll`/`OpAny`.** The exec formula folds the
components' nonzero-ness (`Val.allAny`); the symbolic side records the
same fold as an `ite` chain over each component's `icmp ne0` test, so
the bridge is the `allAnyS_concrete` equality. -/
theorem symAllAny_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {isAll : Bool} {n : Nat} {xs : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : s a = some (.vec xs))
    (hexec : exec (.allAny isAll ty r a) c = .next c') :
    Match σ (s.symAllAny isAll r a) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) :=
    hM.1.2.2.2 a xs ha
  simp only [exec, hty, hca, htc] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    cases hp : Val.allAny isAll (xs.map (SymVal.concrete σ)) with
    | none => intro hexec; simp at hexec
    | some q =>
      obtain ⟨wd, b⟩ := q
      intro hexec
      simp at hexec
      cases hexec
      obtain ⟨e, he's, hev⟩ := SymVal.allAnyS_concrete xs wd b hp
      rw [SymRegs.symAllAny_eq ha he's]
      refine ⟨MatchRegs.upd hM.1 ?_, hM.2⟩
      simp only [SymVal.concrete]
      rw [← hev]
  · next hlen =>
    simp at hexec

/-- Symbolic `OpCompositeConstruct`: the composite of the operands'
symbolic values (composites are not further simplified in this
skeleton). -/
def SymRegs.symCompositeConstruct (s : SymRegs) (r : Id) (xs : List Id) : SymRegs :=
  match xs.mapM (fun x => s x) with
  | some vs => upd s r (some (.vec vs))
  | none => s

theorem SymRegs.symCompositeConstruct_eq {s : SymRegs} {r : Id} {xs : List Id}
    {vs : List SymVal} (h : xs.mapM (fun x => s x) = some vs) :
    s.symCompositeConstruct r xs = upd s r (some (.vec vs)) := by
  simp [SymRegs.symCompositeConstruct, h]

/-- Symbolic `OpCompositeExtract`. -/
def SymRegs.symCompositeExtract (s : SymRegs) (r x : Id) (idx : List Nat) : SymRegs :=
  match s x with
  | some v =>
    match SymVal.extract idx v with
    | some v' => upd s r (some v'.simplify)
    | none => s
  | none => s

theorem SymRegs.symCompositeExtract_eq {s : SymRegs} {r x : Id} {idx : List Nat}
    {v v' : SymVal} (hx : s x = some v)
    (he : SymVal.extract idx v = some v') :
    s.symCompositeExtract r x idx = upd s r (some v'.simplify) := by
  simp [SymRegs.symCompositeExtract, hx, he]

/-- Symbolic `OpCompositeInsert`. -/
def SymRegs.symCompositeInsert (s : SymRegs) (r obj src : Id) (idx : List Nat) : SymRegs :=
  match s obj, s src with
  | some dst, some v =>
    match SymVal.insert idx dst v with
    | some v' => upd s r (some v'.simplify)
    | none => s
  | _, _ => s

theorem SymRegs.symCompositeInsert_eq {s : SymRegs} {r obj src : Id} {idx : List Nat}
    {dst v v' : SymVal} (hobj : s obj = some dst) (hsrc : s src = some v)
    (hi : SymVal.insert idx dst v = some v') :
    s.symCompositeInsert r obj src idx = upd s r (some v'.simplify) := by
  simp [SymRegs.symCompositeInsert, hobj, hsrc, hi]

/-- **Step soundness for `OpCompositeConstruct`.** Every constituent's
symbolic value realizes the concrete one read by `exec`, so the
composite of them realizes the composite `exec` stores. -/
theorem symCompositeConstruct_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r : Id} {xs : List Id} {vs : List SymVal}
    (hM : Match σ s sm c) (hsm : xs.mapM (fun x => s x) = some vs)
    (hexec : exec (.compositeConstruct ty r xs) c = .next c') :
    Match σ (s.symCompositeConstruct r xs) sm c' := by
  have hcv : xs.mapM (fun x => c.vals x) = some (vs.map (SymVal.concrete σ)) :=
    List.mapM_concrete hM.1 hsm
  cases hc : (c.types ty).bind SpvTy.compositeLen with
  | none => simp [exec, hc] at hexec
  | some n =>
    simp only [exec, hc, hcv] at hexec
    split at hexec
    · next hlen =>
      cases hexec
      rw [SymRegs.symCompositeConstruct_eq hsm]
      exact ⟨MatchRegs.upd hM.1 (by simp [SymVal.concrete]), hM.2⟩
    · next hlen => simp at hexec

/-- **Step soundness for `OpCompositeExtract`.** -/
theorem symCompositeExtract_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r x : Id} {idx : List Nat} {v : SymVal}
    (hM : Match σ s sm c) (hx : s x = some v)
    (hexec : exec (.compositeExtract ty r x idx) c = .next c') :
    Match σ (s.symCompositeExtract r x idx) sm c' := by
  have hcv : c.vals x = some (v.concrete σ) := by simpa [SymVal.concrete] using hM.1.concrete hx
  simp only [exec, hcv] at hexec
  cases he : Val.extract idx (v.concrete σ) with
  | none => simp [he] at hexec
  | some v' =>
    simp only [he] at hexec
    cases hc : c.types ty with
    | none => simp [hc] at hexec
    | some t =>
      simp only [hc] at hexec
      split at hexec
      · next hfits =>
        cases hexec
        have hcom : (SymVal.extract idx v).map (SymVal.concrete σ) = some v' := by
          rw [SymVal.extract_concrete σ idx v, he]
        cases hse : SymVal.extract idx v with
        | none => simp [hse] at hcom
        | some vs' =>
          simp only [hse, Option.map_some, Option.some.injEq] at hcom
          rw [SymRegs.symCompositeExtract_eq hx hse]
          exact ⟨MatchRegs.upd hM.1 (hcom.symm.trans (SymVal.concrete_simplify σ vs').symm), hM.2⟩
      · next hfits => simp at hexec

/-- **Step soundness for `OpCompositeInsert`.** -/
theorem symCompositeInsert_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r obj src : Id} {idx : List Nat} {dst v : SymVal}
    (hM : Match σ s sm c) (hobj : s obj = some dst) (hsrc : s src = some v)
    (hexec : exec (.compositeInsert ty r obj src idx) c = .next c') :
    Match σ (s.symCompositeInsert r obj src idx) sm c' := by
  have hcobj : c.vals obj = some (dst.concrete σ) := by simpa [SymVal.concrete] using hM.1.concrete hobj
  have hcsrc : c.vals src = some (v.concrete σ) := by simpa [SymVal.concrete] using hM.1.concrete hsrc
  simp only [exec, hcobj, hcsrc] at hexec
  cases he : Val.insert idx (dst.concrete σ) (v.concrete σ) with
  | none => simp [he] at hexec
  | some v' =>
    simp only [he] at hexec
    cases hc : c.types ty with
    | none => simp [hc] at hexec
    | some t =>
      simp only [hc] at hexec
      split at hexec
      · next hfits =>
        cases hexec
        have hcom : (SymVal.insert idx dst v).map (SymVal.concrete σ) = some v' := by
          rw [SymVal.insert_concrete σ idx dst v, he]
        cases hse : SymVal.insert idx dst v with
        | none => simp [hse] at hcom
        | some vs' =>
          simp only [hse, Option.map_some, Option.some.injEq] at hcom
          rw [SymRegs.symCompositeInsert_eq hobj hsrc hse]
          exact ⟨MatchRegs.upd hM.1 (hcom.symm.trans (SymVal.concrete_simplify σ vs').symm), hM.2⟩
      · next hfits => simp at hexec

/-- Symbolic `OpUConvert` (simplifies operand expression). -/
def SymRegs.symUConvert (s : SymRegs) (r a : Id) : SymRegs :=
  match (s a).map SymVal.simplify with
  | some (.int wa e) => upd s r (some (.int wa (.emod e wa)))
  | _ => s

theorem SymRegs.symUConvert_eq {s : SymRegs} {r a : Id} {wa : Nat} {e : SymExpr}
    (ha : s a = some (.int wa e)) :
    s.symUConvert r a = upd s r (some (.int wa (.emod e.simplify wa))) := by
  simp [SymRegs.symUConvert, ha, SymVal.simplify]

/-- **Step soundness for `OpUConvert`.** -/
theorem symUConvert_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : s a = some (.int w e))
    (hexec : exec (.uconvert ty r a) c = .next c') :
    Match σ (s.symUConvert r a) sm c' := by
  have hca : c.vals a = some (.int (e.eval σ % 2 ^ w) w) := by simpa [SymVal.concrete] using hM.1.concrete ha
  simp only [exec, hty, hca] at hexec
  cases hexec
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    rw [SymRegs.symUConvert_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals]
      simp [SymExpr.eval, SymExpr.eval_simplify]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc a' hj
    rw [SymRegs.symUConvert_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc a' hj
  · intro j w' e' hj
    rw [SymRegs.symUConvert_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j w' e' hj
  · intro j xs hj
    rw [SymRegs.symUConvert_eq ha] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs hj

/-- Powers of two below `2 ^ w` are their own residue. -/
theorem pow_two_emod {k w : Nat} (hk : k < w) : (2 : Int) ^ k % 2 ^ w = 2 ^ k := by
  apply Int.emod_eq_of_lt (by positivity)
  have h : 2 ^ k < 2 ^ w := Nat.pow_lt_pow_right (by decide) hk
  exact_mod_cast h

/-- Shifting out the residue's high bits commutes with the width reduction. -/
theorem mul_pow_two_emod (x : Int) {k w : Nat} (hk : k < w) :
    (x * 2 ^ k) % 2 ^ w = (x % 2 ^ w * 2 ^ k) % 2 ^ w := by
  rw [Int.mul_emod, pow_two_emod hk]

/-- Symbolic `OpShiftLeftLogical`: the exponent is reduced modulo the second
operand's width, so its `toNat` is the concrete shift amount. -/
def SymRegs.symShl (s : SymRegs) (r a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.int wa ea), some (.int wb eb) => upd s r (some (.int wa (.shl ea (.emod eb wb))))
  | _, _ => s

theorem SymRegs.symShl_eq {s : SymRegs} {r a b : Id} {wa wb : Nat} {ea eb : SymExpr}
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb)) :
    s.symShl r a b = upd s r (some (.int wa (.shl ea.simplify (.emod eb.simplify wb)))) := by
  simp [SymRegs.symShl, ha, hb, SymVal.simplify]

/-- **Step soundness for `OpShiftLeftLogical`.** -/
theorem symShl_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.shl ty r a b) c = .next c') :
    Match σ (s.symShl r a b) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa, SymVal.concrete] using hM.1.concrete ha
  have hcb : c.vals b = some (.int (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb, SymVal.concrete] using hM.1.concrete hb
  simp only [exec, hty, hca, hcb, ite_true, true_and] at hexec
  by_cases hk : (eb.eval σ % 2 ^ w).toNat < w
  · rw [if_pos hk] at hexec
    cases hexec
    have hmain : (ea.eval σ * 2 ^ (eb.eval σ % 2 ^ w).toNat) % 2 ^ w =
        ((ea.eval σ % 2 ^ w) * 2 ^ (eb.eval σ % 2 ^ w).toNat) % 2 ^ w :=
      mul_pow_two_emod (ea.eval σ) hk
    refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
    · intro j w' e' hj
      rw [SymRegs.symShl_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
        rw [Config.setVal_vals, hwa]
        rw [show (SymExpr.shl ea.simplify (.emod eb.simplify wb)).eval σ =
            ea.eval σ * 2 ^ (eb.eval σ % 2 ^ w).toNat by
          simp [SymExpr.eval, SymExpr.eval_simplify, hwb]]
        exact congrArg (fun z => some (Val.int z w)) hmain.symm
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.1 j w' e' hj
    · intro j sc a' hj
      rw [SymRegs.symShl_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.1 j sc a' hj
    · intro j w' e' hj
      rw [SymRegs.symShl_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.1 j w' e' hj
    · intro j xs hj
      rw [SymRegs.symShl_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.2 j xs hj
  · rw [if_neg hk] at hexec
    simp at hexec

/-! ### Path conditions

The symbolic state carries a path condition: a list of constraints on the
valuation, each of the form `e ≠ 0` (the true branch of a conditional) or
`e = 0` (the false branch). `Holds σ p` says all constraints hold under `σ`;
`branch` extends the path, and `merge_branches_sound` proves that merging the
two branch states is sound under the parent path condition. -/

/-- A path constraint: the expression is nonzero (true branch) or zero (false
branch), matching `SymExpr.ite`'s convention. -/
inductive SymCond where
  | nz (e : SymExpr)
  | eq (e : SymExpr)
  deriving Repr

/-- A constraint holds under a valuation. -/
def SymCond.holds (σ : Nat → Int) : SymCond → Prop
  | .nz e => e.eval σ ≠ 0
  | .eq e => e.eval σ = 0

/-- A path condition: all constraints hold. -/
abbrev PathCond := List SymCond

/-- Every constraint of the path holds under `σ`. -/
def Holds (σ : Nat → Int) (p : PathCond) : Prop := ∀ c ∈ p, c.holds σ

/-- A symbolic state: register file plus path condition. -/
structure SymState where
  regs : SymRegs := fun _ => none
  path : PathCond := []

/-- Take a branch: the true branch records `cond ≠ 0`, the false branch
`cond = 0`. -/
def SymState.branch (st : SymState) (cond : SymExpr) : Bool → SymState
  | true => { st with path := .nz cond :: st.path }
  | false => { st with path := .eq cond :: st.path }

/-- A concrete configuration realizes a symbolic state (registers and path). -/
def MatchWith (σ : Nat → Int) (st : SymState) (sm : SMem) (c : Config) : Prop :=
  Match σ st.regs sm c ∧ Holds σ st.path

/-- Dropping the head of a path condition. -/
theorem Holds.tail {σ : Nat → Int} {p : PathCond} {c : SymCond} (h : Holds σ (c :: p)) :
    Holds σ p := fun d hd => h d (List.mem_cons_of_mem _ hd)

/-- A path condition for a concatenation splits into its parts. -/
theorem Holds.append {σ : Nat → Int} {p q : PathCond} (h : Holds σ (p ++ q)) :
    Holds σ p ∧ Holds σ q :=
  ⟨fun d hd => h d (List.mem_append_left _ hd), fun d hd => h d (List.mem_append_right _ hd)⟩

/-- The true branch extends the path soundly. -/
theorem holds_branch_true {σ : Nat → Int} {st : SymState} {cond : SymExpr}
    (hst : Holds σ st.path) (hnz : cond.eval σ ≠ 0) :
    Holds σ (st.branch cond true).path := by
  intro d hd
  simp only [SymState.branch, List.mem_cons] at hd
  rcases hd with rfl | hd
  · exact hnz
  · exact hst d hd

/-- The false branch extends the path soundly. -/
theorem holds_branch_false {σ : Nat → Int} {st : SymState} {cond : SymExpr}
    (hst : Holds σ st.path) (heq : cond.eval σ = 0) :
    Holds σ (st.branch cond false).path := by
  intro d hd
  simp only [SymState.branch, List.mem_cons] at hd
  rcases hd with rfl | hd
  · exact heq
  · exact hst d hd

/-- **Merge soundness under path conditions.** If both branch states match the
same concrete configuration, then the merged state matches it under any path
condition that holds. -/
theorem merge_state_sound {σ : Nat → Int} {st1 st2 : SymState} {sm : SMem}
    {c : Config} {cond : SymExpr} {p : PathCond}
    (h1 : MatchWith σ st1 sm c) (h2 : MatchWith σ st2 sm c) (hp : Holds σ p) :
    MatchWith σ { regs := SymRegs.merge cond st1.regs st2.regs, path := p } sm c :=
  ⟨⟨merge_matchRegs_sound h1.1.1 h2.1.1, h1.1.2⟩, hp⟩

/-- **Branch/merge soundness.** If the two states are the two branches of the
same conditional and both match a concrete configuration, the merge is sound
under the parent's path condition: one of the two branch paths must hold. -/
theorem merge_branches_sound {σ : Nat → Int} {st st1 st2 : SymState} {sm : SMem}
    {c : Config} {cond : SymExpr}
    (h1 : MatchWith σ st1 sm c) (h2 : MatchWith σ st2 sm c)
    (hb1 : st1 = st.branch cond true) (hb2 : st2 = st.branch cond false) :
    MatchWith σ { regs := SymRegs.merge cond st1.regs st2.regs, path := st.path } sm c := by
  subst hb1 hb2
  by_cases hc : cond.eval σ = 0
  · exact merge_state_sound h1 h2 (Holds.tail (c := .eq cond) h2.2)
  · exact merge_state_sound h1 h2 (Holds.tail (c := .nz cond) h1.2)

/-- `OpSelect`'s true branch is exactly the `nz` path condition on its
width-truncated condition. -/
theorem holds_select_true {σ : Nat → Int} {cond : SymExpr} {w : Nat}
    (h : (SymExpr.emod cond w).eval σ ≠ 0) :
    Holds σ [.nz (SymExpr.emod cond w)] := by
  intro c hc
  simp only [List.mem_singleton] at hc
  subst hc
  exact h

/-- `OpSelect`'s false branch is exactly the `eq` path condition on its
width-truncated condition. -/
theorem holds_select_false {σ : Nat → Int} {cond : SymExpr} {w : Nat}
    (h : (SymExpr.emod cond w).eval σ = 0) :
    Holds σ [.eq (SymExpr.emod cond w)] := by
  intro c hc
  simp only [List.mem_singleton] at hc
  subst hc
  exact h

/-- Path-sensitive read of symbolic memory: each outcome is a value with the
path condition under which it is the value read. The scan first skips writes to
other storage classes, then branches on whether a newer write aliases the read's
address: on `e' = ae` it returns that write's value, on `e' ≠ ae` it continues
with the older writes. -/
def SMem.loadPaths (sc : StorageClass) (ae : SymExpr) : SMem → List (SymVal × PathCond)
  | [] => []
  | (sc', e', v') :: rest =>
    if sc' = sc then
      if e' = ae then [(v', [])]
      else
        (v', [.eq (.sub e' ae)]) ::
          (SMem.loadPaths sc ae rest).map fun (v, p) => (v, .nz (.sub e' ae) :: p)
    else
      SMem.loadPaths sc ae rest

theorem SMem.loadPaths_nil (sc : StorageClass) (ae : SymExpr) : SMem.loadPaths sc ae [] = [] := rfl

/-- Store-then-load (same symbolic address) yields the stored value on the empty path. -/
theorem SMem.loadPaths_store_same (sm : SMem) (sc : StorageClass) (ae : SymExpr) (v : SymVal) :
    (SMem.store sm sc ae v).loadPaths sc ae = [(v, [])] := by
  simp [SMem.store, SMem.loadPaths]

/-- Store-then-load on a different symbolic address: the newest write is the
aliasing case (eq path) and older outcomes remain under the disequality guard. -/
theorem SMem.loadPaths_store_diff_addr (sm : SMem) (sc : StorageClass) (ae e1 : SymExpr) (v1 : SymVal)
    (hne : e1 ≠ ae) :
    (SMem.store sm sc e1 v1).loadPaths sc ae =
      (v1, [.eq (.sub e1 ae)]) :: (sm.loadPaths sc ae).map (fun (v,p) => (v, .nz (.sub e1 ae) :: p)) := by
  simp [SMem.store, SMem.loadPaths, hne]

/-- A store to a different storage class does not affect load paths. -/
theorem SMem.loadPaths_store_diff_sc (sm : SMem) {sc sc' : StorageClass} (ae e : SymExpr) (v : SymVal)
    (hsc : sc' ≠ sc) :
    (SMem.store sm sc' e v).loadPaths sc ae = sm.loadPaths sc ae := by
  simp [SMem.store, SMem.loadPaths, hsc]

/-- Concrete memory after a symbolic store reads back the stored value. -/
theorem SMem.concrete_store_same (σ : Nat → Int) (sm : SMem) (sc : StorageClass) (ae : SymExpr) (v : SymVal) :
    (SMem.store sm sc ae v).concrete σ sc (ae.eval σ).toNat = some (v.concrete σ) := by
  simp [SMem.store, SMem.concrete, updMem]

/-- A concrete store to a different storage class does not affect reads. -/
theorem SMem.concrete_store_diff_sc (σ : Nat → Int) (sm : SMem) {sc sc' : StorageClass}
    (ae e : SymExpr) (v : SymVal) (a : Nat) (hsc : sc' ≠ sc) :
    (SMem.store sm sc' e v).concrete σ sc a = sm.concrete σ sc a := by
  simpa [SMem.store, SMem.concrete] using
    (updMem_ne_sc (mem := sm.concrete σ) (sc := sc') (sc' := sc) (a := (e.eval σ).toNat) (a' := a)
      (v := some (v.concrete σ)) (Ne.symm hsc))

/-- A concrete store to a different address does not affect reads. -/
theorem SMem.concrete_store_diff_addr (σ : Nat → Int) (sm : SMem) (sc : StorageClass)
    (ae e : SymExpr) (v : SymVal) (hne : (e.eval σ).toNat ≠ (ae.eval σ).toNat) :
    (SMem.store sm sc e v).concrete σ sc (ae.eval σ).toNat = sm.concrete σ sc (ae.eval σ).toNat := by
  simpa [SMem.store, SMem.concrete] using
    (updMem_ne_addr (mem := sm.concrete σ) (sc := sc) (a := (e.eval σ).toNat) (a' := (ae.eval σ).toNat)
      (v := some (v.concrete σ)) (Ne.symm hne))

/-- `loadPaths` has no outcome exactly when no write targets the read's storage
class: then the read gets initial memory. -/
theorem SMem.loadPaths_nil_iff (sm : SMem) (sc : StorageClass) (ae : SymExpr) :
    sm.loadPaths sc ae = [] ↔ ∀ q ∈ sm, q.1 ≠ sc := by
  induction sm with
  | nil => simp [SMem.loadPaths]
  | cons q rest ih =>
    obtain ⟨sc', e', v'⟩ := q
    by_cases hsc : sc' = sc
    · have hnonempty : SMem.loadPaths sc ae ((sc', e', v') :: rest) ≠ [] := by
        by_cases he : e' = ae
        · rw [SMem.loadPaths, if_pos hsc, if_pos he]
          simp
        · rw [SMem.loadPaths, if_pos hsc, if_neg he]
          simp
      constructor
      · intro h
        exact absurd h hnonempty
      · intro h
        exact absurd hsc (h (sc', e', v') (List.mem_cons_self ..))
    · rw [SMem.loadPaths, if_neg hsc]
      rw [ih]
      constructor
      · intro h q hq
        rcases List.mem_cons.mp hq with rfl | hq
        · exact hsc
        · exact h q hq
      · intro h q hq
        exact h q (List.mem_cons_of_mem _ hq)

/-- **Path-sensitive load soundness.** Every outcome of `loadPaths` is the value
the concrete memory holds at the read's address whenever its path condition
holds (addresses are nonnegative). This replaces the `SMem.Stable` no-alias
side condition by explicit path constraints `e' = ae` / `e' ≠ ae` per write. -/
theorem SMem.loadPaths_concrete {σ : Nat → Int} :
    ∀ (sm : SMem) (sc : StorageClass) (ae : SymExpr) (v : SymVal) (p : PathCond),
      (v, p) ∈ sm.loadPaths sc ae → Holds σ p →
      (∀ q ∈ sm, 0 ≤ q.2.1.eval σ) → 0 ≤ ae.eval σ →
      sm.concrete σ sc (ae.eval σ).toNat = some (v.concrete σ)
  | [], sc, ae, v, p, hm, _, _, _ => by simp [SMem.loadPaths] at hm
  | (sc', e', v') :: rest, sc, ae, v, p, hm, hp, hnn, hae => by
    have hnnq : 0 ≤ e'.eval σ := hnn (sc', e', v') (List.mem_cons_self ..)
    have hnn' : ∀ q ∈ rest, 0 ≤ q.2.1.eval σ := fun q hq => hnn q (List.mem_cons_of_mem _ hq)
    simp only [SMem.loadPaths] at hm
    split at hm
    · rename_i hsc
      split at hm
      · rename_i he'
        simp only [List.mem_singleton] at hm
        cases hm
        rw [SMem.concrete, hsc, he', updMem_same]
      · rename_i he'
        simp only [List.mem_cons, List.mem_map] at hm
        rcases hm with h | ⟨⟨v2, p2⟩, hmem, hpair⟩
        · cases h
          rw [SMem.concrete]
          have heq : e'.eval σ = ae.eval σ := by
            have h := hp (.eq (.sub e' ae)) (by simp)
            have h' : e'.eval σ - ae.eval σ = 0 := by
              simpa [SymCond.holds, SymExpr.eval] using h
            omega
          rw [hsc, heq, updMem_same]
        · rw [SMem.concrete]
          injection hpair with hv hp'
          rw [← hv]
          have hpath : Holds σ (SymCond.nz (.sub e' ae) :: p2) := by
            rw [hp']
            exact hp
          rw [updMem_ne]
          · exact SMem.loadPaths_concrete rest sc ae v2 p2 hmem (Holds.tail hpath) hnn' hae
          · rintro ⟨-, haddr⟩
            have hnz : e'.eval σ ≠ ae.eval σ := by
              have h : e'.eval σ - ae.eval σ ≠ 0 := by
                have h' := hpath (.nz (.sub e' ae)) (by simp)
                simpa [SymCond.holds, SymExpr.eval] using h'
              omega
            have hcast : ((ae.eval σ).toNat : Int) = ((e'.eval σ).toNat : Int) := by
              exact_mod_cast haddr
            rw [Int.toNat_of_nonneg hae, Int.toNat_of_nonneg hnnq] at hcast
            exact hnz hcast.symm
    · rename_i hsc
      rw [SMem.concrete]
      rw [updMem_ne]
      · exact SMem.loadPaths_concrete rest sc ae v p hm hp hnn' hae
      · rintro ⟨h, -⟩
        exact hsc h.symm

/-- Path-sensitive symbolic load: one outcome per possible value from
`SMem.loadPaths`, each with the constraints of that path prepended to the
state's path condition. -/
def SymState.loadPaths (st : SymState) (sm : SMem) (r p : Id) : List (SymState × SMem) :=
  match st.regs p with
  | some (.ptr sc ae) =>
    (sm.loadPaths sc ae).map fun (v, pc) =>
      ({ st with regs := upd st.regs r (some v), path := pc ++ st.path }, sm)
  | _ => []

/-- Path-carrying load does not change symbolic memory. -/
theorem SymState.loadPaths_mem (st : SymState) (sm : SMem) (r p : Id) :
    ∀ x ∈ st.loadPaths sm r p, x.2 = sm := by
  intro x hx
  simp only [SymState.loadPaths] at hx
  cases hp : st.regs p with
  | none => simp [hp] at hx
  | some v =>
    cases v with
    | ptr sc ae =>
      simp only [hp, List.mem_map] at hx
      rcases hx with ⟨⟨v, pc⟩, _, rfl⟩
      rfl
    | int w e => simp [hp] at hx
    | float w e => simp [hp] at hx
    | vec xs => simp [hp] at hx

theorem SymState.loadPaths_none (st : SymState) (sm : SMem) (r p : Id)
    (hp : st.regs p = none) : st.loadPaths sm r p = [] := by
  simp [SymState.loadPaths, hp]

theorem SymState.loadPaths_not_ptr (st : SymState) (sm : SMem) (r p : Id)
    {v : SymVal} (hp : st.regs p = some v)
    (hnp : ∀ sc ae, v ≠ .ptr sc ae) : st.loadPaths sm r p = [] := by
  cases v with
  | ptr sc ae => exact (hnp sc ae rfl).elim
  | int w e => simp [SymState.loadPaths, hp]
  | float w e => simp [SymState.loadPaths, hp]
  | vec xs => simp [SymState.loadPaths, hp]

/-- With no symbolic writes, a load has no path-sensitive outcomes. -/
theorem SymState.loadPaths_empty_mem (st : SymState) (r p : Id) (sc : StorageClass) (ae : SymExpr)
    (hp : st.regs p = some (.ptr sc ae)) :
    st.loadPaths [] r p = [] := by
  simp [SymState.loadPaths, hp, SMem.loadPaths]

/-- **Per-path step soundness for `OpLoad`.** Every path-sensitive outcome is
sound: if its path condition holds, the loaded register value matches the
concrete `OpLoad` result. -/
theorem symLoadPaths_step_sound {σ : Nat → Int} {st : SymState} {sm : SMem}
    {c c' : Config} {ty r p : Id} {sc : StorageClass} {ae : SymExpr} {w : Nat} {sg : Bool}
    (hM : MatchWith σ st sm c)
    (hp : st.regs p = some (.ptr sc ae))
    (hty : c.types ty = some (.int w sg))
    (hnn : ∀ q ∈ sm, 0 ≤ q.2.1.eval σ)
    (hae : 0 ≤ ae.eval σ)
    (hexec : exec (.load ty r p) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.loadPaths sm r p → Holds σ st'.path →
      MatchWith σ st' sm' c' := by
  intro st' sm' hmem hpath
  simp only [SymState.loadPaths, hp] at hmem
  obtain ⟨⟨v, pc⟩, hpc, hpair⟩ := List.mem_map.mp hmem
  cases hpair
  have hpaths := Holds.append hpath
  have hcp : c.vals p = some (.ptr sc (ae.eval σ).toNat) := hM.1.1.2.1 p sc ae hp
  have hmemval : c.mem sc (ae.eval σ).toNat = some (v.concrete σ) := by
    rw [congrFun hM.1.2 sc]
    exact SMem.loadPaths_concrete sm sc ae v pc hpc hpaths.1 hnn hae
  simp only [exec, hty, hcp] at hexec
  cases hmx : c.mem sc (ae.eval σ).toNat with
  | none =>
    rw [hmx] at hexec
    simp at hexec
  | some x =>
    simp only [hmx] at hexec
    have hx : x = v.concrete σ := by
      rw [hmx] at hmemval
      injection hmemval
    cases hfb : (SpvTy.int w sg).fits x with
    | true =>
      rw [hfb, if_pos rfl] at hexec
      cases hexec
      exact ⟨⟨MatchRegs.upd hM.1.1 hx, hM.1.2⟩, hpath⟩
    | false =>
      rw [hfb, if_neg (by simp)] at hexec
      cases hexec

/-- **Relationship of the two load models.** Under the `SMem.Stable` side
condition, every result of the syntactic load is a path-sensitive outcome whose
path condition holds: the `SMem.Stable`-based load is one branch of
`SMem.loadPaths`. -/
theorem SMem.load_mem_loadPaths {σ : Nat → Int} :
    ∀ (sm : SMem) (sc : StorageClass) (ae : SymExpr) (v : SymVal),
      SMem.Stable σ sm ae → SMem.load sc ae sm = some v →
      ∃ p, (v, p) ∈ SMem.loadPaths sc ae sm ∧ Holds σ p
  | [], sc, ae, v, _, h => by simp [SMem.load] at h
  | (sc', e', v') :: rest, sc, ae, v, hs, h => by
    obtain ⟨hnn, hae, hna⟩ := hs
    have hs' : SMem.Stable σ rest ae :=
      ⟨fun q hq => hnn q (List.mem_cons_of_mem _ hq),
        hae, fun q hq => hna q (List.mem_cons_of_mem _ hq)⟩
    simp only [SMem.load] at h
    by_cases hcase : sc' = sc ∧ e' = ae
    · rw [if_pos hcase] at h
      cases h
      exact ⟨[], by simp [SMem.loadPaths, hcase.1, hcase.2],
        fun d hd => by simp at hd⟩
    · rw [if_neg hcase] at h
      by_cases hsc : sc' = sc
      · have he' : e' ≠ ae := fun he => hcase ⟨hsc, he⟩
        obtain ⟨p, hmem, hp⟩ := SMem.load_mem_loadPaths rest sc ae v hs' h
        refine ⟨.nz (.sub e' ae) :: p, ?_, ?_⟩
        · simp only [SMem.loadPaths, hsc, if_true, he', if_false]
          exact List.mem_cons_of_mem _ (List.mem_map.mpr ⟨(v, p), hmem, rfl⟩)
        · intro d hd
          simp only [List.mem_cons] at hd
          rcases hd with rfl | hd
          · simp only [SymCond.holds, SymExpr.eval]
            intro hev
            have h1 : e'.eval σ = ae.eval σ := by omega
            exact he' (show e' = ae from hna (sc', e', v') (List.mem_cons_self ..) h1)
          · exact hp d hd
      · obtain ⟨p, hmem, hp⟩ := SMem.load_mem_loadPaths rest sc ae v hs' h
        exact ⟨p, by simp [SMem.loadPaths, hsc, hmem], hp⟩

/-! ### Steps on the path-carrying state

`SymState.step` runs one instruction on the symbolic state and memory. The path
condition is unchanged by these straight-line instructions (`step_path`), and
each supported instruction's step is sound against the concrete `exec`
(`step_ibin_sound`, `step_load_sound`, `step_store_sound`, `step_fadd_sound`),
reusing the instruction soundness lemmas above. -/

/-- The componentwise symbolic integer comparison (each boolean result
component carries the pair's width, as in the scalar comparison). -/
def SymVal.zipIcmpS (cmp : ICmp) : List SymVal → List SymVal → Option (List SymVal)
  | [], [] => some []
  | .int w1 e1 :: xs, .int w2 e2 :: ys =>
    if w1 = w2 then
      (zipIcmpS cmp xs ys).map fun zs => .int w1 (SymExpr.icmp w1 cmp e1 e2) :: zs
    else none
  | _, _ => none

/-- Symbolic `OpIEqual` and friends: the operands are simplified and the
comparison yields the integer 0/1 at the first operand's width. -/
def SymRegs.symIcmp (s : SymRegs) (cmp : ICmp) (r a b : Id) : SymRegs :=
  match (s a).map SymVal.simplify, (s b).map SymVal.simplify with
  | some (.int wa ea), some (.int _ eb) => upd s r (some (.int wa (SymExpr.icmp wa cmp ea eb)))
  | some (.vec xs), some (.vec ys) =>
    match SymVal.zipIcmpS cmp xs ys with
    | some vs => upd s r (some (.vec vs))
    | none => s
  | _, _ => s

theorem SymRegs.symIcmp_eq {s : SymRegs} {cmp : ICmp} {r a b : Id} {wa wb : Nat}
    {ea eb : SymExpr}
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb)) :
    s.symIcmp cmp r a b =
      upd s r (some (.int wa (SymExpr.icmp wa cmp ea.simplify eb.simplify))) := by
  simp [SymRegs.symIcmp, ha, hb, SymVal.simplify]

theorem SymRegs.symIcmp_eq_vec {s : SymRegs} {cmp : ICmp} {r a b : Id}
    {xs ys vs : List SymVal}
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hz : SymVal.zipIcmpS cmp xs ys = some vs) :
    s.symIcmp cmp r a b = upd s r (some (.vec vs)) := by
  simp [SymRegs.symIcmp, ha, hb, SymVal.simplify, hz]

/-- Symbolic `OpAccessChain`: the base pointer plus the width-reduced
index as a symbolic address. The concrete side is `base + index`, so the
address expression is `ae + (e mod 2^w)`; soundness needs the base
address nonnegative (the same side condition the load bridges use). -/
def SymRegs.symAccessChain (s : SymRegs) (_ty r base : Id) (idxs : List Id) : SymRegs :=
  match idxs, s base with
  | [ix], some (.ptr sc ae) =>
    match s ix with
    | some (.int w e) => upd s r (some (.ptr sc (SymExpr.add ae (SymExpr.emod e w))))
    | _ => s
  | _, _ => s

theorem SymRegs.symAccessChain_eq {s : SymRegs} {ty r base ix : Id}
    {sc : StorageClass} {ae : SymExpr} {w : Nat} {e : SymExpr}
    (hb : s base = some (.ptr sc ae)) (hi : s ix = some (.int w e)) :
    s.symAccessChain ty r base [ix] =
      upd s r (some (.ptr sc (SymExpr.add ae (SymExpr.emod e w)))) := by
  simp [SymRegs.symAccessChain, hb, hi]

/-- The register effect of one instruction (unchanged for unsupported ones). -/
def SymRegs.stepRegs (s : SymRegs) (sm : SMem) : Op → SymRegs
  | .ibin op _ r a b => s.symIBin op r a b
  | .fbin .add _ r a b => s.symFAdd r a b
  | .fbin .sub _ r a b => s.symFSub r a b
  | .fbin .mul _ r a b => s.symFMul r a b
  | .fbin .div _ r a b => s.symFDiv r a b
  | .extInst _ r _ inst arg => s.symFExt r inst arg
  | .fclamp _ r x lo hi => s.symFClamp r x lo hi
  | .fext2 inst _ r a b => s.symFext2 r inst a b
  | .ffma _ r x y z => s.symFFma r x y z
  | .iumin _ r a b => s.symIUmin r a b
  | .fconvert _ r a wd => s.symFCvt r a .f2f wd
  | .ufconvert _ r a wd => s.symFCvt r a .u2f wd
  | .sfconvert _ r a wd => s.symFCvt r a .s2f wd
  | .fcmp c _ r a b => s.symFCmp c r a b
  | .fneg _ r a => s.symFNeg r a
  | .udot _ r a b packed => s.symIDot false packed r a b
  | .sdot _ r a b packed => s.symIDot true packed r a b
  | .select _ r cond obj1 obj2 => s.symSelect r cond obj1 obj2
  | .ineg _ r a => s.symNeg r a
  | .copy _ r a => s.symCopy r a
  | .uconvert _ r a => s.symUConvert r a
  | .sconvert _ r a => s.symUConvert r a
  | .shl _ r a b => s.symShl r a b
  | .icmp c _ r a b => s.symIcmp c r a b
  | .bitcast _ r a => s.symBitcast r a
  | .logicalAnd _ r a b => s.symIBin IOp.and r a b
  | .logicalOr _ r a b => s.symIBin IOp.or r a b
  | .logicalNot _ r a => s.symLogicalNot r a
  | .allAny isAll _ r a => s.symAllAny isAll r a
  | .compositeConstruct _ r xs => s.symCompositeConstruct r xs
  | .compositeExtract _ r x idx => s.symCompositeExtract r x idx
  | .compositeInsert _ r obj src idx => s.symCompositeInsert r obj src idx
  | .accessChain ty r base idxs => s.symAccessChain ty r base idxs
  | _ => s


/-- The memory effect of one instruction. -/
def SymRegs.stepMem (s : SymRegs) (sm : SMem) : Op → SMem
  | .store p v => s.symStore sm p v
  | _ => sm

theorem SymRegs.stepMem_eq_of_not_store (s : SymRegs) (sm : SMem) (i : Op)
    (h : ∀ p v, i ≠ .store p v) : s.stepMem sm i = sm := by
  cases i <;> simp [SymRegs.stepMem]
  case store p v => exact (h p v rfl).elim

/-- One symbolic instruction step: a load takes the first path-sensitive
outcome (its path condition may be extended), every other instruction the
deterministic register/memory effect. -/
def SymState.step (st : SymState) (sm : SMem) (i : Op) : SymState × SMem :=
  match i with
  | .load _ r p =>
    match st.loadPaths sm r p with
    | out :: _ => out
    | [] => (st, sm)
  | _ => ({ st with regs := st.regs.stepRegs sm i }, st.regs.stepMem sm i)

/-- A non-load instruction does not change the path condition. -/
theorem SymState.step_path (st : SymState) (sm : SMem) (i : Op)
    (h : ∀ ty r p, i ≠ .load ty r p) : (st.step sm i).1.path = st.path := by
  cases i <;> simp_all [SymState.step]

/-- Path-sensitive step: a load yields its path-sensitive outcomes; every
other instruction yields the ordinary single step. -/
def SymState.stepPaths (st : SymState) (sm : SMem) (i : Op) : List (SymState × SMem) :=
  match i with
  | .load _ r p => st.loadPaths sm r p
  | _ => [st.step sm i]

/-- Non-load instructions produce a singleton path-carrying outcome. -/
theorem stepPaths_non_load (st : SymState) (sm : SMem) (i : Op)
    (h : ∀ ty r p, i ≠ .load ty r p) :
    st.stepPaths sm i = [st.step sm i] := by
  cases i <;> simp [SymState.stepPaths]
  case load ty r p => exact (h ty r p rfl).elim


/-- Store then load at the same symbolic address: the path-carrying step model
returns the stored value on the (empty) path condition. -/
theorem step_store_then_loadPaths_same (st : SymState) (sm : SMem)
    (p v r : Id) {sc : StorageClass} {ae : SymExpr} {vv : SymVal}
    (hp : st.regs p = some (.ptr sc ae)) (hv : st.regs v = some vv) :
    let (st1, sm1) := st.step sm (.store p v)
    st1.loadPaths sm1 r p = [({ st1 with regs := upd st1.regs r (some vv), path := st1.path }, sm1)] := by
  simp [SymState.step, SymRegs.stepRegs, SymRegs.stepMem, SymRegs.symStore, hp, hv,
    SymState.loadPaths, SMem.loadPaths_store_same]

/-- Store then load (same symbolic address) through the default step: returns
the stored value. -/
theorem step_store_then_step_load_same (st : SymState) (sm : SMem)
    (p v r ty : Id) {sc : StorageClass} {ae : SymExpr} {vv : SymVal}
    (hp : st.regs p = some (.ptr sc ae)) (hv : st.regs v = some vv) :
    let (st1, sm1) := st.step sm (.store p v)
    st1.step sm1 (.load ty r p) = ({ st1 with regs := upd st1.regs r (some vv), path := st1.path }, sm1) := by
  dsimp
  have hpaths := step_store_then_loadPaths_same (st := st) (sm := sm) (p := p) (v := v) (r := r) hp hv
  simp only [SymState.step] at hpaths ⊢
  simp [hpaths]

/-- A store to a different storage class leaves concrete memory at `sc` unchanged. -/
theorem step_store_diff_sc_concrete (st : SymState) (sm : SMem) (pStore v : Id)
    {sc sc' : StorageClass} {e : SymExpr} {vv : SymVal} (a : Nat) (σ : Nat → Int)
    (hpStore : st.regs pStore = some (.ptr sc' e)) (hv : st.regs v = some vv) (hsc : sc' ≠ sc) :
    (st.step sm (.store pStore v)).2.concrete σ sc a = sm.concrete σ sc a := by
  have hmem : (st.step sm (.store pStore v)).2 = SMem.store sm sc' e vv := by
    simp [SymState.step, SymRegs.stepMem, SymRegs.symStore, hpStore, hv, SMem.store]
  rw [hmem]
  exact SMem.concrete_store_diff_sc σ sm e e vv a hsc

/-- A store writes the stored value to concrete memory at the same symbolic address. -/
theorem step_store_same_concrete (st : SymState) (sm : SMem) (pStore v : Id)
    {sc : StorageClass} {ae : SymExpr} {vv : SymVal} (σ : Nat → Int)
    (hpStore : st.regs pStore = some (.ptr sc ae)) (hv : st.regs v = some vv) :
    (st.step sm (.store pStore v)).2.concrete σ sc (ae.eval σ).toNat = some (vv.concrete σ) := by
  have hmem : (st.step sm (.store pStore v)).2 = SMem.store sm sc ae vv := by
    simp [SymState.step, SymRegs.stepMem, SymRegs.symStore, hpStore, hv, SMem.store]
  rw [hmem]
  exact SMem.concrete_store_same σ sm sc ae vv

/-- A store to a different storage class leaves concrete memory at the loaded address unchanged. -/
theorem step_store_diff_sc_load_concrete (st : SymState) (sm : SMem)
    (pStore v pLoad : Id) {sc sc' : StorageClass} {ae e : SymExpr} {vv : SymVal}
    (σ : Nat → Int) (hpStore : st.regs pStore = some (.ptr sc' e)) (hv : st.regs v = some vv)
    (hsc : sc' ≠ sc) :
    (st.step sm (.store pStore v)).2.concrete σ sc (ae.eval σ).toNat = sm.concrete σ sc (ae.eval σ).toNat := by
  have hmem : (st.step sm (.store pStore v)).2 = SMem.store sm sc' e vv := by
    simp [SymState.step, SymRegs.stepMem, SymRegs.symStore, hpStore, hv, SMem.store]
  rw [hmem]
  exact SMem.concrete_store_diff_sc σ sm ae e vv (ae.eval σ).toNat hsc

/-- A store step produces the expected symbolic memory. -/
theorem step_store_mem (st : SymState) (sm : SMem) (p v : Id)
    {sc : StorageClass} {ae : SymExpr} {vv : SymVal}
    (hp : st.regs p = some (.ptr sc ae)) (hv : st.regs v = some vv) :
    (st.step sm (.store p v)).2 = SMem.store sm sc ae vv := by
  simp [SymState.step, SymRegs.stepMem, SymRegs.symStore, hp, hv, SMem.store]

/-- Load does not change symbolic memory. -/
theorem step_load_mem (st : SymState) (sm : SMem) (ty r p : Id) :
    (st.step sm (.load ty r p)).2 = sm := by
  simp only [SymState.step]
  cases h : st.loadPaths sm r p with
  | nil => rfl
  | cons out rest =>
    have := SymState.loadPaths_mem st sm r p out (by simp [h])
    simpa [h] using this

/-- Store then load preserves the stored symbolic memory. -/
theorem step_store_then_load_mem (st : SymState) (sm : SMem) (p v ty r : Id)
    {sc : StorageClass} {ae : SymExpr} {vv : SymVal}
    (hp : st.regs p = some (.ptr sc ae)) (hv : st.regs v = some vv) :
    ((st.step sm (.store p v)).1.step ((st.step sm (.store p v)).2) (.load ty r p)).2 =
      SMem.store sm sc ae vv := by
  rw [step_load_mem]
  exact step_store_mem st sm p v hp hv

/-- Default load step picks the first path-sensitive outcome when one exists. -/
theorem step_load_eq_first_loadPath (st : SymState) (sm : SMem) (ty r p : Id)
    {x : SymState × SMem} {xs : List (SymState × SMem)}
    (h : st.loadPaths sm r p = x :: xs) :
    st.step sm (.load ty r p) = x := by
  simp [SymState.step, h]

/-- Path-carrying load does not change symbolic memory. -/
theorem stepPaths_load_mem (st : SymState) (sm : SMem) (ty r p : Id) :
    ∀ x ∈ st.stepPaths sm (.load ty r p), x.2 = sm := by
  intro x hx
  simp only [SymState.stepPaths] at hx
  exact SymState.loadPaths_mem st sm r p x hx

/-- Any non-store step preserves symbolic memory. -/
theorem step_mem_of_not_store (st : SymState) (sm : SMem) (i : Op)
    (hns : ∀ p v, i ≠ .store p v) :
    (st.step sm i).2 = sm := by
  cases i with
  | store p v => exact (hns p v rfl).elim
  | load ty r p => exact step_load_mem st sm ty r p
  | _ => simp [SymState.step, SymRegs.stepMem_eq_of_not_store _ _ _ hns]

/-- Any non-store stepPaths outcome preserves symbolic memory. -/
theorem stepPaths_mem_of_not_store (st : SymState) (sm : SMem) (i : Op)
    (hns : ∀ p v, i ≠ .store p v) :
    ∀ x ∈ st.stepPaths sm i, x.2 = sm := by
  intro x hx
  cases i with
  | load ty r p =>
    simp only [SymState.stepPaths] at hx
    exact SymState.loadPaths_mem st sm r p x hx
  | store p v => exact (hns p v rfl).elim
  | _ =>
    simp only [SymState.stepPaths, List.mem_singleton] at hx
    subst hx
    simp [SymState.step, SymRegs.stepMem_eq_of_not_store _ _ _ hns]

/-- A store stepPaths outcome carries the stepped memory. -/
theorem stepPaths_store_mem (st : SymState) (sm : SMem) (p v : Id) :
    ∀ x ∈ st.stepPaths sm (.store p v), x.2 = (st.step sm (.store p v)).2 := by
  intro x hx
  have hnl : st.stepPaths sm (.store p v) = [st.step sm (.store p v)] :=
    stepPaths_non_load st sm (.store p v) (by intro ty r p' h; cases h)
  simp [hnl] at hx
  simp [hx]

/-- A store to a different storage class does not affect the state outcomes of a path-carrying load. -/
theorem step_store_diff_sc_then_loadPaths_fst (st : SymState) (sm : SMem)
    (pStore v pLoad r : Id) {sc sc' : StorageClass} {ae e : SymExpr} {vv : SymVal}
    (hpStore : st.regs pStore = some (.ptr sc' e)) (hv : st.regs v = some vv)
    (hpLoad : st.regs pLoad = some (.ptr sc ae)) (hsc : sc' ≠ sc) :
    ((st.step sm (.store pStore v)).1.loadPaths (st.step sm (.store pStore v)).2 r pLoad).map Prod.fst =
      (st.loadPaths sm r pLoad).map Prod.fst := by
  have hmem : (st.step sm (.store pStore v)).2 = SMem.store sm sc' e vv := by
    simp [SymState.step, SymRegs.stepMem, SymRegs.symStore, hpStore, hv, SMem.store]
  have hregs : (st.step sm (.store pStore v)).1.regs = st.regs := by
    simp [SymState.step, SymRegs.stepRegs]
  have hpath : (st.step sm (.store pStore v)).1.path = st.path := by
    simp [SymState.step]
  simp only [SymState.loadPaths, hregs, hpath, hpLoad, hmem, List.map_map]
  congr 1
  rw [SMem.loadPaths_store_diff_sc (sm := sm) (sc := sc) (sc' := sc') (ae := ae) (e := e) (v := vv) hsc]

/-- **Path-sensitive load step soundness** in the general step engine: every
outcome of `stepPaths` for a load is sound if its path condition holds. -/
theorem stepPaths_load_sound {σ : Nat → Int} {st : SymState} {sm : SMem}
    {c c' : Config} {ty r p : Id} {sc : StorageClass} {ae : SymExpr} {w : Nat} {sg : Bool}
    (hM : MatchWith σ st sm c)
    (hp : st.regs p = some (.ptr sc ae))
    (hty : c.types ty = some (.int w sg))
    (hnn : ∀ q ∈ sm, 0 ≤ q.2.1.eval σ)
    (hae : 0 ≤ ae.eval σ)
    (hexec : exec (.load ty r p) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.load ty r p) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  symLoadPaths_step_sound hM hp hty hnn hae hexec

/-- For a non-load instruction the path-sensitive step is the ordinary one. -/
theorem SymState.stepPaths_not_load (st : SymState) (sm : SMem) (i : Op)
    (h : ∀ ty r p, i ≠ .load ty r p) : st.stepPaths sm i = [st.step sm i] := by
  cases i <;> simp_all [SymState.stepPaths]

/-- For a non-load instruction, path-sensitive step soundness reduces to ordinary
step soundness. -/
theorem stepPaths_sound_of_step {σ : Nat → Int} {st : SymState} {sm : SMem}
    {c' : Config} {i : Op} (hnl : ∀ ty r p, i ≠ .load ty r p)
    (hstep : MatchWith σ (st.step sm i).1 (st.step sm i).2 c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm i → Holds σ st'.path → MatchWith σ st' sm' c' := by
  rw [SymState.stepPaths_not_load st sm i hnl]
  cases i <;>
    first
    | exact absurd rfl (hnl _ _ _)
    | (intro st' sm' hmem _
       simp only [List.mem_singleton] at hmem
       cases hmem
       exact hstep)

/-- **Step soundness for the division/remainder family**
`OpSDiv`/`OpUDiv`/`OpSRem`/`OpUMod`. The symbolic evaluation mirrors
`intBin` exactly: width-reduced operands, `intBin`'s truncation
convention selected by the `trunc` flag, and division by zero totalized
to 0 where `exec` reports `wrong`. -/
theorem SymRegs.symIBin_eq_vec {s : SymRegs} {op : IOp} {r a b : Id}
    {xs ys zs' : List SymVal} (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hz : SymVal.zipOfIBin op xs ys = some zs') :
    s.symIBin op r a b = upd s r (some (.vec zs')) := by
  simp [SymRegs.symIBin, ha, hb, SymVal.simplify, hz]

/-- On every integer operation the symbolic expression the componentwise
bridge builds evaluates to the concrete formula modulo the width (the
div/mod and shift families under their success conditions). -/
theorem eval_ofIBin_intBin {σ : Nat → Int} {op : IOp} {w : Nat} {sg : Bool}
    {x y z : Int} {e1 e2 : SymExpr}
    (hop : op = .add ∨ op = .sub ∨ op = .mul ∨ op = .sdiv ∨ op = .udiv ∨ op = .smod ∨
      op = .umod ∨ op = .and ∨ op = .or ∨ op = .xor ∨ op = .shl ∨ op = .shr)
    (h : intBin op w sg x y = some z)
    (hx : x = SymExpr.eval σ e1 % 2 ^ w) (hy : y = SymExpr.eval σ e2 % 2 ^ w) :
    SymExpr.eval σ (SymExpr.ofIBin w op e1 e2) % 2 ^ w = z % 2 ^ w := by
  rcases hop with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · simp only [intBin] at h
    injection h with hz
    subst hz
    simp only [SymExpr.ofIBin, SymExpr.eval, hx, hy]
    exact (emod_add w _ _).symm
  · simp only [intBin] at h
    injection h with hz
    subst hz
    simp only [SymExpr.ofIBin, SymExpr.eval, hx, hy]
    exact (emod_sub w _ _).symm
  · simp only [intBin] at h
    injection h with hz
    subst hz
    simp only [SymExpr.ofIBin, SymExpr.eval, hx, hy]
    exact (emod_mul w _ _).symm
  · simp only [intBin] at h
    split at h
    · next hy0 => simp at h
    · next hy0 =>
      injection h with hz
      subst hz
      subst hx
      subst hy
      simp [SymExpr.ofIBin, SymExpr.eval, hy0]
  · simp only [intBin] at h
    split at h
    · next hy0 => simp at h
    · next hy0 =>
      injection h with hz
      subst hz
      subst hx
      subst hy
      simp [SymExpr.ofIBin, SymExpr.eval, hy0]
  · simp only [intBin] at h
    split at h
    · next hy0 => simp at h
    · next hy0 =>
      injection h with hz
      subst hz
      subst hx
      subst hy
      simp [SymExpr.ofIBin, SymExpr.eval, hy0]
  · simp only [intBin] at h
    split at h
    · next hy0 => simp at h
    · next hy0 =>
      injection h with hz
      subst hz
      subst hx
      subst hy
      simp [SymExpr.ofIBin, SymExpr.eval, hy0]
  · simp only [intBin] at h
    injection h with hz
    subst hz
    simp only [SymExpr.ofIBin, SymExpr.eval, hx, hy]
    congr 1
    have hem : ∀ z : Int, (z % (2 : Int) ^ w % (2 : Int) ^ w) = (z % (2 : Int) ^ w) := by
      intro z; exact Int.emod_emod_of_dvd z (dvd_refl _)
    simp only [hem]
    rfl
  · simp only [intBin] at h
    injection h with hz
    subst hz
    simp only [SymExpr.ofIBin, SymExpr.eval, hx, hy]
    congr 1
    have hem : ∀ z : Int, (z % (2 : Int) ^ w % (2 : Int) ^ w) = (z % (2 : Int) ^ w) := by
      intro z; exact Int.emod_emod_of_dvd z (dvd_refl _)
    simp only [hem]
    rfl
  · simp only [intBin] at h
    injection h with hz
    subst hz
    simp only [SymExpr.ofIBin, SymExpr.eval, hx, hy]
    congr 1
    have hem : ∀ z : Int, (z % (2 : Int) ^ w % (2 : Int) ^ w) = (z % (2 : Int) ^ w) := by
      intro z; exact Int.emod_emod_of_dvd z (dvd_refl _)
    simp only [hem]
    rfl
  · simp only [intBin] at h
    split at h
    · next hk =>
      injection h with hz
      subst hz
      subst hx
      subst hy
      simp only [SymExpr.ofIBin, SymExpr.eval]
      exact mul_pow_two_emod _ hk
    · next hk => simp at h
  · simp only [intBin] at h
    split at h
    · next hk =>
      split at h
      · next hsg =>
        injection h with hz
        subst hz
        subst hx
        subst hy
        have hxnn : 0 ≤ SymExpr.eval σ e1 % 2 ^ w :=
          Int.emod_nonneg _ (by positivity)
        simp only [SymExpr.ofIBin, SymExpr.eval, hk]
        simp [Int.tdiv_eq_ediv, hxnn]
      · next hsg =>
        injection h with hz
        subst hz
        subst hx
        subst hy
        simp [SymExpr.ofIBin, SymExpr.eval, hk]
    · next hk => simp at h

/-- The componentwise symbolic integer operation commutes with
concretization: on component lists standing for each other, a successful
concrete zip is the concretization of the symbolic one. -/
theorem SymVal.zipOfIBin_concrete {σ : Nat → Int} {op : IOp} {w : Nat} {sg : Bool}
    {xs ys : List SymVal} {zs : List Val}
    (hop : op = .add ∨ op = .sub ∨ op = .mul ∨ op = .sdiv ∨ op = .udiv ∨ op = .smod ∨
      op = .umod ∨ op = .and ∨ op = .or ∨ op = .xor ∨ op = .shl ∨ op = .shr)
    (hcon : Val.zipIBin op w sg (xs.map (SymVal.concrete σ))
      (ys.map (SymVal.concrete σ)) = some zs) :
    ∃ zs', SymVal.zipOfIBin op xs ys = some zs' ∧ zs = zs'.map (SymVal.concrete σ) := by
  induction xs generalizing ys zs with
  | nil =>
    cases ys with
    | nil =>
      simp [Val.zipIBin] at hcon
      subst hcon
      exact ⟨[], rfl, rfl⟩
    | cons y ys' => simp [Val.zipIBin] at hcon
  | cons x xs ih =>
    cases x with
    | int w1 e1 =>
      cases ys with
      | nil => simp [Val.zipIBin, SymVal.concrete] at hcon
      | cons y ys' =>
        cases y with
        | int w2 e2 =>
          simp only [Val.zipIBin, SymVal.concrete, List.map_cons] at hcon
          split at hcon
          · next hw =>
            simp only [hw] at hcon
            cases hib : intBin op w sg (SymExpr.eval σ e1 % 2 ^ w)
                (SymExpr.eval σ e2 % 2 ^ w) with
            | none => simp [hib] at hcon
            | some z =>
              cases hz : Val.zipIBin op w sg (xs.map (SymVal.concrete σ))
                  (ys'.map (SymVal.concrete σ)) with
              | none => simp [hib, hz] at hcon
              | some zst =>
                simp only [hib, hz, Option.bind_some, Option.map_some,
                  Option.some.injEq] at hcon
                subst hcon
                obtain ⟨zs', hzip, heq⟩ := @ih ys' zst hz
                refine ⟨.int w1 (SymExpr.ofIBin w1 op e1 e2) :: zs', ?_, ?_⟩
                · simp [SymVal.zipOfIBin, hw, hzip]
                · simp only [List.map_cons, SymVal.concrete, hw.1, heq]
                  rw [(eval_ofIBin_intBin hop hib rfl rfl).symm]
          · next hw => simp at hcon
        | ptr sc a2 => simp [Val.zipIBin, SymVal.concrete] at hcon
        | float w2 e2 => simp [Val.zipIBin, SymVal.concrete] at hcon
        | vec vs => simp [Val.zipIBin, SymVal.concrete] at hcon
    | ptr sc a1 => simp [Val.zipIBin, SymVal.concrete] at hcon
    | float w1 e1 => simp [Val.zipIBin, SymVal.concrete] at hcon
    | vec vs => simp [Val.zipIBin, SymVal.concrete] at hcon

/-- The componentwise symbolic logical operation commutes with
concretization: on component lists standing for each other, a successful
concrete width-free zip is the concretization of the symbolic one. -/
theorem SymVal.zipLogical_concrete {σ : Nat → Int} {op : IOp}
    {xs ys : List SymVal} {zs : List Val}
    (hop : op = .add ∨ op = .sub ∨ op = .mul ∨ op = .sdiv ∨ op = .udiv ∨ op = .smod ∨
      op = .umod ∨ op = .and ∨ op = .or ∨ op = .xor ∨ op = .shl ∨ op = .shr)
    (hcon : Val.zipLogical op (xs.map (SymVal.concrete σ))
      (ys.map (SymVal.concrete σ)) = some zs) :
    ∃ zs', SymVal.zipOfIBin op xs ys = some zs' ∧ zs = zs'.map (SymVal.concrete σ) := by
  induction xs generalizing ys zs with
  | nil =>
    cases ys with
    | nil =>
      simp [Val.zipLogical] at hcon
      subst hcon
      exact ⟨[], rfl, rfl⟩
    | cons y ys' => simp [Val.zipLogical] at hcon
  | cons x xs ih =>
    cases x with
    | int w1 e1 =>
      cases ys with
      | nil => simp [Val.zipLogical, SymVal.concrete] at hcon
      | cons y ys' =>
        cases y with
        | int w2 e2 =>
          simp only [Val.zipLogical, SymVal.concrete, List.map_cons] at hcon
          split at hcon
          · next hw =>
            simp only [hw] at hcon
            cases hib : intBin op w2 false (SymExpr.eval σ e1 % 2 ^ w2)
                (SymExpr.eval σ e2 % 2 ^ w2) with
            | none => simp [hib] at hcon
            | some z =>
              cases hz : Val.zipLogical op (xs.map (SymVal.concrete σ))
                  (ys'.map (SymVal.concrete σ)) with
              | none => simp [hib, hz] at hcon
              | some zst =>
                simp only [hib, hz, Option.bind_some, Option.map_some,
                  Option.some.injEq] at hcon
                subst hcon
                obtain ⟨zs', hzip, heq⟩ := @ih ys' zst hz
                refine ⟨.int w1 (SymExpr.ofIBin w1 op e1 e2) :: zs', ?_, ?_⟩
                · simp [SymVal.zipOfIBin, hw, hzip]
                · simp only [List.map_cons, SymVal.concrete, hw, heq]
                  rw [(eval_ofIBin_intBin hop hib rfl rfl).symm]
          · next hw => simp at hcon
        | ptr sc a2 => simp [Val.zipLogical, SymVal.concrete] at hcon
        | float w2 e2 => simp [Val.zipLogical, SymVal.concrete] at hcon
        | vec vs => simp [Val.zipLogical, SymVal.concrete] at hcon
    | ptr sc a1 => simp [Val.zipLogical, SymVal.concrete] at hcon
    | float w1 e1 => simp [Val.zipLogical, SymVal.concrete] at hcon
    | vec vs => simp [Val.zipLogical, SymVal.concrete] at hcon

/-- The symbolic xor-with-one formula evaluates to the concrete one
modulo the width. -/
theorem eval_bxor_one (σ : Nat → Int) (w : Nat) (e : SymExpr) :
    SymExpr.eval σ (SymExpr.bxor w e (.const 1)) % 2 ^ w =
      Int.ofNat (Nat.xor ((SymExpr.eval σ e % 2 ^ w).toNat)
        (((1 : Int) % 2 ^ w).toNat)) % 2 ^ w := by
  simp [SymExpr.eval]

/-- The componentwise symbolic logical negation commutes with
concretization. -/
theorem SymVal.mapNotS_concrete {σ : Nat → Int} {xs : List SymVal} {zs : List Val}
    (hcon : Val.mapNot (xs.map (SymVal.concrete σ)) = some zs) :
    ∃ zs', SymVal.mapNotS xs = some zs' ∧ zs = zs'.map (SymVal.concrete σ) := by
  induction xs generalizing zs with
  | nil =>
    simp [Val.mapNot] at hcon
    subst hcon
    exact ⟨[], rfl, rfl⟩
  | cons x xs ih =>
    cases x with
    | int w1 e1 =>
      simp only [Val.mapNot, SymVal.concrete, List.map_cons] at hcon
      cases hz : Val.mapNot (xs.map (SymVal.concrete σ)) with
      | none => simp [hz] at hcon
      | some zst =>
        simp only [hz, Option.map_some, Option.some.injEq] at hcon
        subst hcon
        obtain ⟨zs', hmap, heq⟩ := @ih zst hz
        refine ⟨.int w1 (.bxor w1 e1 (.const 1)) :: zs', ?_, ?_⟩
        · simp [SymVal.mapNotS, hmap]
        · simp only [List.map_cons, SymVal.concrete, heq]
          rw [(eval_bxor_one σ w1 e1).symm]
    | ptr sc a1 => simp [Val.mapNot, SymVal.concrete] at hcon
    | float w1 e1 => simp [Val.mapNot, SymVal.concrete] at hcon
    | vec vs => simp [Val.mapNot, SymVal.concrete] at hcon

/-- The symbolic comparison formula evaluates to the concrete one
modulo the width. -/
theorem eval_icmp (σ : Nat → Int) (cmp : ICmp) (w : Nat) (e1 e2 : SymExpr) :
    SymExpr.eval σ (SymExpr.icmp w cmp e1 e2) % 2 ^ w =
      ((if intCmp cmp w (SymExpr.eval σ e1 % 2 ^ w) (SymExpr.eval σ e2 % 2 ^ w)
        then 1 else 0) : Int) % 2 ^ w := by
  simp [SymExpr.eval]

/-- The componentwise symbolic integer comparison commutes with
concretization. -/
theorem SymVal.zipIcmpS_concrete {σ : Nat → Int} {cmp : ICmp}
    {xs ys : List SymVal} {zs : List Val}
    (hcon : Val.zipIcmp cmp (xs.map (SymVal.concrete σ))
      (ys.map (SymVal.concrete σ)) = some zs) :
    ∃ zs', SymVal.zipIcmpS cmp xs ys = some zs' ∧ zs = zs'.map (SymVal.concrete σ) := by
  induction xs generalizing ys zs with
  | nil =>
    cases ys with
    | nil =>
      simp [Val.zipIcmp] at hcon
      subst hcon
      exact ⟨[], rfl, rfl⟩
    | cons y ys' => simp [Val.zipIcmp] at hcon
  | cons x xs ih =>
    cases x with
    | int w1 e1 =>
      cases ys with
      | nil => simp [Val.zipIcmp, SymVal.concrete] at hcon
      | cons y ys' =>
        cases y with
        | int w2 e2 =>
          simp only [Val.zipIcmp, SymVal.concrete, List.map_cons] at hcon
          split at hcon
          · next hw =>
            simp only [hw] at hcon
            cases hz : Val.zipIcmp cmp (xs.map (SymVal.concrete σ))
                (ys'.map (SymVal.concrete σ)) with
            | none => simp [hz] at hcon
            | some zst =>
              simp only [hz, Option.map_some, Option.some.injEq] at hcon
              subst hcon
              obtain ⟨zs', hzip, heq⟩ := @ih ys' zst hz
              refine ⟨.int w1 (SymExpr.icmp w1 cmp e1 e2) :: zs', ?_, ?_⟩
              · simp [SymVal.zipIcmpS, hw, hzip]
              · simp only [List.map_cons, SymVal.concrete, hw, heq]
                rw [(eval_icmp σ cmp w2 e1 e2).symm]
          · next hw => simp at hcon
        | ptr sc a2 => simp [Val.zipIcmp, SymVal.concrete] at hcon
        | float w2 e2 => simp [Val.zipIcmp, SymVal.concrete] at hcon
        | vec vs => simp [Val.zipIcmp, SymVal.concrete] at hcon
    | ptr sc a1 => simp [Val.zipIcmp, SymVal.concrete] at hcon
    | float w1 e1 => simp [Val.zipIcmp, SymVal.concrete] at hcon
    | vec vs => simp [Val.zipIcmp, SymVal.concrete] at hcon

/-- The componentwise symbolic float operation commutes with
concretization: on component lists standing for each other, a
successful concrete zip at the result type's width is the
concretization of the symbolic one. -/
theorem SymVal.zipFbinS_concrete {σ : Nat → Int} {op : FOp} {w : Nat}
    {xs ys : List SymVal} {zs : List Val}
    (hop : op = .add ∨ op = .sub ∨ op = .mul ∨ op = .div)
    (hcon : Val.zipFbin op w (xs.map (SymVal.concrete σ))
      (ys.map (SymVal.concrete σ)) = some zs) :
    ∃ zs', SymVal.zipFbinS op xs ys = some zs' ∧ zs = zs'.map (SymVal.concrete σ) := by
  induction xs generalizing ys zs with
  | nil =>
    cases ys with
    | nil =>
      simp [Val.zipFbin] at hcon
      subst hcon
      exact ⟨[], rfl, rfl⟩
    | cons y ys' => simp [Val.zipFbin] at hcon
  | cons x xs ih =>
    cases x with
    | float w1 e1 =>
      cases ys with
      | nil => simp [Val.zipFbin, SymVal.concrete] at hcon
      | cons y ys' =>
        cases y with
        | float w2 e2 =>
          simp only [Val.zipFbin, SymVal.concrete, List.map_cons] at hcon
          split at hcon
          · next hw =>
            simp only [hw] at hcon
            cases hf : floatBin op w (SymExpr.eval σ e1 % 2 ^ w)
                (SymExpr.eval σ e2 % 2 ^ w) with
            | none => simp [hf] at hcon
            | some z =>
              cases hz : Val.zipFbin op w (xs.map (SymVal.concrete σ))
                  (ys'.map (SymVal.concrete σ)) with
              | none => simp [hf, hz] at hcon
              | some zst =>
                simp only [hf, hz, Option.bind_some, Option.map_some,
                  Option.some.injEq] at hcon
                subst hcon
                obtain ⟨zs', hzip, heq⟩ := @ih ys' zst hz
                refine ⟨.float w1 (SymExpr.ofFOp w1 op e1 e2) :: zs', ?_, ?_⟩
                · simp [SymVal.zipFbinS, hw, hzip]
                · simp only [List.map_cons, SymVal.concrete, hw.1, heq]
                  rcases hop with rfl | rfl | rfl | rfl
                  · have hsame : floatBin .add w (SymExpr.eval σ e1)
                        (SymExpr.eval σ e2) = some z := by
                      rw [← floatBin_emod_x, ← floatBin_emod_y]
                      exact hf
                    simp only [SymExpr.eval, SymExpr.ofFOp, hsame, Option.getD_some]
                  · have hsame : floatBin .sub w (SymExpr.eval σ e1)
                        (SymExpr.eval σ e2) = some z := by
                      rw [← floatBin_emod_x, ← floatBin_emod_y]
                      exact hf
                    simp only [SymExpr.eval, SymExpr.ofFOp, hsame, Option.getD_some]
                  · have hsame : floatBin .mul w (SymExpr.eval σ e1)
                        (SymExpr.eval σ e2) = some z := by
                      rw [← floatBin_emod_x, ← floatBin_emod_y]
                      exact hf
                    simp only [SymExpr.eval, SymExpr.ofFOp, hsame, Option.getD_some]
                  · have hsame : floatBin .div w (SymExpr.eval σ e1)
                        (SymExpr.eval σ e2) = some z := by
                      rw [← floatBin_emod_x, ← floatBin_emod_y]
                      exact hf
                    simp only [SymExpr.eval, SymExpr.ofFOp, hsame, Option.getD_some]
          · next hw => simp at hcon
        | ptr sc a2 => simp [Val.zipFbin, SymVal.concrete] at hcon
        | int w2 e2 => simp [Val.zipFbin, SymVal.concrete] at hcon
        | vec vs => simp [Val.zipFbin, SymVal.concrete] at hcon
    | ptr sc a1 => simp [Val.zipFbin, SymVal.concrete] at hcon
    | int w1 e1 => simp [Val.zipFbin, SymVal.concrete] at hcon
    | vec vs => simp [Val.zipFbin, SymVal.concrete] at hcon

/-- **Step soundness for the componentwise integer operation on
vectors.** The component type supplies the width; `MatchVec` realizes
the components positionally, and the elementwise zip commutes with
concretization. -/
theorem symIBin_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {sg : Bool} {op : IOp}
    {xs ys : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.int w sg))
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hop : op = .add ∨ op = .sub ∨ op = .mul ∨ op = .sdiv ∨ op = .udiv ∨ op = .smod ∨
      op = .umod ∨ op = .and ∨ op = .or ∨ op = .xor ∨ op = .shl ∨ op = .shr)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    Match σ (s.symIBin op r a b) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 a xs ha
  have hcb : c.vals b = some (.vec (ys.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 b ys hb
  simp only [exec, hty, htc, hca, hcb] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.zipIBin op w sg (xs.map (SymVal.concrete σ))
        (ys.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zs =>
      intro hexec
      cases hexec
      obtain ⟨zs', hzip, heq⟩ := SymVal.zipOfIBin_concrete hop hz
      rw [SymRegs.symIBin_eq_vec ha hb hzip]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for the componentwise logical operation on
vectors** (`.logicalAnd`): the component type is a bool, the width comes
from each component pair, and `MatchVec` realizes the components
positionally. -/
theorem symLogicalAnd_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {xs ys : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hexec : exec (.logicalAnd ty r a b) c = .next c') :
    Match σ (s.symIBin IOp.and r a b) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 a xs ha
  have hcb : c.vals b = some (.vec (ys.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 b ys hb
  simp only [exec, hty, htc, hca, hcb] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.zipLogical IOp.and (xs.map (SymVal.concrete σ))
        (ys.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zs =>
      intro hexec
      cases hexec
      obtain ⟨zs', hzip, heq⟩ := SymVal.zipLogical_concrete (by simp) hz
      rw [SymRegs.symIBin_eq_vec ha hb hzip]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for the componentwise logical operation on
vectors** (`.logicalOr`): the component type is a bool, the width comes
from each component pair, and `MatchVec` realizes the components
positionally. -/
theorem symLogicalOr_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {xs ys : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hexec : exec (.logicalOr ty r a b) c = .next c') :
    Match σ (s.symIBin IOp.or r a b) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 a xs ha
  have hcb : c.vals b = some (.vec (ys.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 b ys hb
  simp only [exec, hty, htc, hca, hcb] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.zipLogical IOp.or (xs.map (SymVal.concrete σ))
        (ys.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zs =>
      intro hexec
      cases hexec
      obtain ⟨zs', hzip, heq⟩ := SymVal.zipLogical_concrete (by simp) hz
      rw [SymRegs.symIBin_eq_vec ha hb hzip]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for the componentwise logical negation on
vectors**: each component carries its own width, `MatchVec` realizes
the components positionally. -/
theorem symLogicalNot_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r x comp : Id} {n : Nat} {xs : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (hx : s x = some (.vec xs))
    (hexec : exec (.logicalNot ty r x) c = .next c') :
    Match σ (s.symLogicalNot r x) sm c' := by
  have hcx : c.vals x = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 x xs hx
  simp only [exec, hty, htc, hcx] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.mapNot (xs.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zs =>
      intro hexec
      cases hexec
      obtain ⟨zs', hmap, heq⟩ := SymVal.mapNotS_concrete hz
      rw [SymRegs.symLogicalNot_eq_vec hx hmap]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for the componentwise integer comparison on
vectors**: the component type is a bool, the width comes from each
component pair, and `MatchVec` realizes the components positionally. -/
theorem symIcmp_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {cmp : ICmp} {xs ys : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hexec : exec (.icmp cmp ty r a b) c = .next c') :
    Match σ (s.symIcmp cmp r a b) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 a xs ha
  have hcb : c.vals b = some (.vec (ys.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 b ys hb
  simp only [exec, hty, htc, hca, hcb] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.zipIcmp cmp (xs.map (SymVal.concrete σ))
        (ys.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zs =>
      intro hexec
      cases hexec
      obtain ⟨zs', hzip, heq⟩ := SymVal.zipIcmpS_concrete hz
      rw [SymRegs.symIcmp_eq_vec ha hb hzip]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for the componentwise float operation on
vectors** (`add`): the component type supplies the width,
`MatchVec` realizes the components positionally. -/
theorem symFAdd_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hexec : exec (.fbin .add ty r a b) c = .next c') :
    Match σ (s.symFAdd r a b) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 a xs ha
  have hcb : c.vals b = some (.vec (ys.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 b ys hb
  simp only [exec, hty, htc, hca, hcb] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.zipFbin .add w (xs.map (SymVal.concrete σ))
        (ys.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zs =>
      intro hexec
      cases hexec
      obtain ⟨zs', hzip, heq⟩ :=
        SymVal.zipFbinS_concrete (by simp) hz
      rw [SymRegs.symFAdd_eq_vec ha hb hzip]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j f' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j f' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for the componentwise float operation on
vectors** (`sub`): the component type supplies the width,
`MatchVec` realizes the components positionally. -/
theorem symFSub_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hexec : exec (.fbin .sub ty r a b) c = .next c') :
    Match σ (s.symFSub r a b) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 a xs ha
  have hcb : c.vals b = some (.vec (ys.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 b ys hb
  simp only [exec, hty, htc, hca, hcb] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.zipFbin .sub w (xs.map (SymVal.concrete σ))
        (ys.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zs =>
      intro hexec
      cases hexec
      obtain ⟨zs', hzip, heq⟩ :=
        SymVal.zipFbinS_concrete (by simp) hz
      rw [SymRegs.symFSub_eq_vec ha hb hzip]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j f' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j f' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for the componentwise float operation on
vectors** (`mul`): the component type supplies the width,
`MatchVec` realizes the components positionally. -/
theorem symFMul_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hexec : exec (.fbin .mul ty r a b) c = .next c') :
    Match σ (s.symFMul r a b) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 a xs ha
  have hcb : c.vals b = some (.vec (ys.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 b ys hb
  simp only [exec, hty, htc, hca, hcb] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.zipFbin .mul w (xs.map (SymVal.concrete σ))
        (ys.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zs =>
      intro hexec
      cases hexec
      obtain ⟨zs', hzip, heq⟩ :=
        SymVal.zipFbinS_concrete (by simp) hz
      rw [SymRegs.symFMul_eq_vec ha hb hzip]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j f' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j f' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for the componentwise float operation on
vectors** (`div`): the component type supplies the width,
`MatchVec` realizes the components positionally. -/
theorem symFDiv_vector_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : s a = some (.vec xs)) (hb : s b = some (.vec ys))
    (hexec : exec (.fbin .div ty r a b) c = .next c') :
    Match σ (s.symFDiv r a b) sm c' := by
  have hca : c.vals a = some (.vec (xs.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 a xs ha
  have hcb : c.vals b = some (.vec (ys.map (SymVal.concrete σ))) := by
    simpa [SymVal.concrete] using hM.1.2.2.2 b ys hb
  simp only [exec, hty, htc, hca, hcb] at hexec
  split at hexec
  · next hlen =>
    revert hexec
    generalize hz : Val.zipFbin .div w (xs.map (SymVal.concrete σ))
        (ys.map (SymVal.concrete σ)) = e
    cases e with
    | none => intro hexec; simp at hexec
    | some zs =>
      intro hexec
      cases hexec
      obtain ⟨zs', hzip, heq⟩ :=
        SymVal.zipFbinS_concrete (by simp) hz
      rw [SymRegs.symFDiv_eq_vec ha hb hzip]
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j f' e' hj
      · intro j sc a' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j f' e' hj
        by_cases hjr : j = r
        · subst hjr; rw [upd_same] at hj; cases hj
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j f' e' hj
      · intro j xs' hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, heq]
        · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs' hj
  · next hlen => simp at hexec

/-- **Step soundness for `OpAccessChain`.** The result pointer is the
base plus the width-reduced index; the address expression's
concretization agrees with the concrete sum under a nonnegative base
address (the same side condition the load bridges use). -/
theorem symAccessChain_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r base ix : Id} {sc : StorageClass} {pointee : Id} {w : Nat} {ae e : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.pointer sc pointee))
    (hb : s base = some (.ptr sc ae))
    (hi : s ix = some (.int w e))
    (hae : 0 ≤ SymExpr.eval σ ae)
    (hexec : exec (.accessChain ty r base [ix]) c = .next c') :
    Match σ (s.symAccessChain ty r base [ix]) sm c' := by
  have hcb : c.vals base = some (.ptr sc (SymExpr.eval σ ae).toNat) :=
    hM.1.2.1 base sc ae hb
  have hci : c.vals ix = some (.int (SymExpr.eval σ e % 2 ^ w) w) :=
    hM.1.1 ix w e hi
  simp only [exec, hty, hcb, hci] at hexec
  cases hexec
  rw [SymRegs.symAccessChain_eq hb hi]
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    by_cases hjr : j = r
    · subst hjr; rw [upd_same] at hj; cases hj
    · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc' a' hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals]
      have hnn : 0 ≤ SymExpr.eval σ e % 2 ^ w :=
        Int.emod_nonneg (SymExpr.eval σ e) (by positivity)
      simp only [SymExpr.eval]
      exact congrArg (fun q => some (Val.ptr sc q)) (Int.toNat_add hae hnn).symm
    · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc' a' hj
  · intro j w' e' hj
    by_cases hjr : j = r
    · subst hjr; rw [upd_same] at hj; cases hj
    · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j w' e' hj
  · intro j xs' hj
    by_cases hjr : j = r
    · subst hjr; rw [upd_same] at hj; cases hj
    · rw [upd_ne _ _ _ hjr] at hj; rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs' hj

theorem symIBin_divmod_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {sg : Bool} {op : IOp} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    Match σ (s.symIBin op r a b) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.1 a wa ea ha
  have hcb : c.vals b = some (.int (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.1 b wb eb hb
  rcases hop with rfl | rfl | rfl | rfl <;>
    simp only [exec, hty, hca, hcb, ite_true, true_and, intBin] at hexec
  · -- sdiv
    by_cases hy : eb.eval σ % 2 ^ w = 0
    · simp [hy] at hexec
    · simp [hy] at hexec
      cases hexec
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, hwa]
          simp only [SymExpr.ofIBin, SymExpr.eval, SymExpr.eval_simplify]
          simp [hy]
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs hj
  · -- udiv
    by_cases hy : eb.eval σ % 2 ^ w = 0
    · simp [hy] at hexec
    · simp [hy] at hexec
      cases hexec
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, hwa]
          simp only [SymExpr.ofIBin, SymExpr.eval, SymExpr.eval_simplify]
          simp [hy]
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs hj
  · -- smod
    by_cases hy : eb.eval σ % 2 ^ w = 0
    · simp [hy] at hexec
    · simp [hy] at hexec
      cases hexec
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, hwa]
          simp only [SymExpr.ofIBin, SymExpr.eval, SymExpr.eval_simplify]
          simp [hy]
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs hj
  · -- umod
    by_cases hy : eb.eval σ % 2 ^ w = 0
    · simp [hy] at hexec
    · simp [hy] at hexec
      cases hexec
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, hwa]
          simp only [SymExpr.ofIBin, SymExpr.eval, SymExpr.eval_simplify]
          simp [hy]
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs hj
theorem step_ibin_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .add ∨ op = .sub ∨ op = .mul)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.ibin op ty r a b)).1 (st.step sm (.ibin op ty r a b)).2 c' :=
  ⟨symIBin_sound hM.1 hty ha hb hwa hwb hop hexec, hM.2⟩

/-- Step soundness for bitwise `OpIAnd`/`OpIOr`/`OpIXor`. -/
theorem step_ibin_bitwise_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .and ∨ op = .or ∨ op = .xor)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.ibin op ty r a b)).1 (st.step sm (.ibin op ty r a b)).2 c' :=
  ⟨symIBin_bitwise_sound hM.1 hty ha hb hwa hwb hop hexec, hM.2⟩

/-- Step soundness for the division/remainder family via `SymState`. -/
theorem step_ibin_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {sg : Bool} {op : IOp} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.int w sg))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hop : op = .add ∨ op = .sub ∨ op = .mul ∨ op = .sdiv ∨ op = .udiv ∨ op = .smod ∨
      op = .umod ∨ op = .and ∨ op = .or ∨ op = .xor ∨ op = .shl ∨ op = .shr)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.ibin op ty r a b)).1 (st.step sm (.ibin op ty r a b)).2 c' :=
  ⟨symIBin_vector_sound hM.1 hty htc ha hb hop hexec, hM.2⟩

theorem step_ibin_divmod_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.ibin op ty r a b)).1 (st.step sm (.ibin op ty r a b)).2 c' :=
  ⟨symIBin_divmod_sound hM.1 hty ha hb hwa hwb hop hexec, hM.2⟩

/-- **Step soundness for `OpShiftLeftLogical` via `.ibin .shl`.** The
symbolic result matches `symShl`'s shape (the shift amount reduced
modulo the operand width), so the same `mul_pow_two_emod` argument
applies. -/
theorem symIBin_shl_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {sg : Bool} {op : IOp} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .shl)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    Match σ (s.symIBin op r a b) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.1 a wa ea ha
  have hcb : c.vals b = some (.int (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.1 b wb eb hb
  rcases hop with rfl
  simp only [exec, hty, hca, hcb, ite_true, true_and, intBin] at hexec
  by_cases hk : (eb.eval σ % 2 ^ w).toNat < w
  · simp [hk] at hexec
    cases hexec
    have hmain : (ea.eval σ * 2 ^ (eb.eval σ % 2 ^ w).toNat) % 2 ^ w =
        ((ea.eval σ % 2 ^ w) * 2 ^ (eb.eval σ % 2 ^ w).toNat) % 2 ^ w :=
      mul_pow_two_emod (ea.eval σ) hk
    refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
        rw [Config.setVal_vals, hwa]
        rw [show (SymExpr.eval σ (SymExpr.ofIBin w IOp.shl ea.simplify eb.simplify)) =
            ea.eval σ * 2 ^ (eb.eval σ % 2 ^ w).toNat by
          simp [SymExpr.ofIBin, SymExpr.eval, SymExpr.eval_simplify]]
        exact congrArg (fun z => some (Val.int z w)) hmain.symm
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.1 j w' e' hj
    · intro j sc a' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.1 j sc a' hj
    · intro j w' e' hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.1 j w' e' hj
    · intro j xs hj
      rw [SymRegs.symIBin_eq ha hb] at hj
      by_cases hjr : j = r
      · subst hjr
        rw [upd_same] at hj
        cases hj
      · rw [upd_ne _ _ _ hjr] at hj
        rw [Config.setVal_vals_ne hjr]
        exact hM.1.2.2.2 j xs hj
  · simp [hk] at hexec

/-- **Step soundness for shift-right via `.ibin .shr`.** The symbolic
evaluation uses Euclidean division on the width-reduced dividend, which
`intBin` matches exactly for unsigned types and, on a non-negative
dividend, for signed types via `Int.tdiv_eq_ediv`. -/
theorem symIBin_shr_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {sg : Bool} {op : IOp} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .shr)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    Match σ (s.symIBin op r a b) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.1 a wa ea ha
  have hcb : c.vals b = some (.int (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.1 b wb eb hb
  have hx : 0 ≤ ea.eval σ % 2 ^ w := Int.emod_nonneg (ea.eval σ) (by positivity)
  rcases hop with rfl
  simp only [exec, hty, hca, hcb, ite_true, true_and, intBin] at hexec
  by_cases hk : (eb.eval σ % 2 ^ w).toNat < w
  · simp [hk] at hexec
    by_cases hsg : sg = true
    · simp [hsg] at hexec
      cases hexec
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, hwa]
          simp [SymExpr.ofIBin, SymExpr.eval, SymExpr.eval_simplify, hk,
            Int.tdiv_eq_ediv, hx]
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs hj
    · simp [hsg] at hexec
      cases hexec
      refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
          rw [Config.setVal_vals, hwa]
          simp [SymExpr.ofIBin, SymExpr.eval, SymExpr.eval_simplify, hk]
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.1 j w' e' hj
      · intro j sc a' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.1 j sc a' hj
      · intro j w' e' hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.1 j w' e' hj
      · intro j xs hj
        rw [SymRegs.symIBin_eq ha hb] at hj
        by_cases hjr : j = r
        · subst hjr
          rw [upd_same] at hj
          cases hj
        · rw [upd_ne _ _ _ hjr] at hj
          rw [Config.setVal_vals_ne hjr]
          exact hM.1.2.2.2 j xs hj
  · simp [hk] at hexec

/-- Step soundness for `OpShiftLeftLogical` via `SymState`. -/
theorem step_ibin_shl_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .shl)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.ibin op ty r a b)).1 (st.step sm (.ibin op ty r a b)).2 c' :=
  ⟨symIBin_shl_sound hM.1 hty ha hb hwa hwb hop hexec, hM.2⟩

/-- Step soundness for shift-right via `SymState`. -/
theorem step_ibin_shr_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .shr)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.ibin op ty r a b)).1 (st.step sm (.ibin op ty r a b)).2 c' :=
  ⟨symIBin_shr_sound hM.1 hty ha hb hwa hwb hop hexec, hM.2⟩

/-- **Step soundness for the integer comparisons** (`OpIEqual` and
friends): the boolean result is the integer 0/1, so the symbolic
evaluation (per `intCmp` on the width-reduced operands) matches `exec`
directly. -/
theorem symIcmp_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {cmp : ICmp} {wa wb : Nat} {ea eb : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some .bool)
    (ha : s a = some (.int wa ea)) (hb : s b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.icmp cmp ty r a b) c = .next c') :
    Match σ (s.symIcmp cmp r a b) sm c' := by
  have hca : c.vals a = some (.int (ea.eval σ % 2 ^ w) w) := by
    simpa [hwa] using hM.1.1 a wa ea ha
  have hcb : c.vals b = some (.int (eb.eval σ % 2 ^ w) w) := by
    simpa [hwb] using hM.1.1 b wb eb hb
  simp only [exec, hty, hca, hcb, ite_true, true_and] at hexec
  cases hexec
  refine ⟨⟨?_, ?_, ?_, ?_⟩, hM.2⟩
  · intro j w' e' hj
    rw [SymRegs.symIcmp_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
      rw [Config.setVal_vals, hwa]
      simp only [SymExpr.eval, SymExpr.eval_simplify, hwa]
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.1 j w' e' hj
  · intro j sc a' hj
    rw [SymRegs.symIcmp_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.1 j sc a' hj
  · intro j w' e' hj
    rw [SymRegs.symIcmp_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.1 j w' e' hj
  · intro j xs hj
    rw [SymRegs.symIcmp_eq ha hb] at hj
    by_cases hjr : j = r
    · subst hjr
      rw [upd_same] at hj
      cases hj
    · rw [upd_ne _ _ _ hjr] at hj
      rw [Config.setVal_vals_ne hjr]
      exact hM.1.2.2.2 j xs hj

/-- Step soundness for an integer comparison via `SymState`. -/
theorem step_icmp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cmp : ICmp} {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.icmp cmp ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.icmp cmp ty r a b)).1 (st.step sm (.icmp cmp ty r a b)).2 c' :=
  ⟨symIcmp_sound hM.1 hty ha hb hwa hwb hexec, hM.2⟩

/-- Step soundness for a load through `SymState`. -/
theorem step_load_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r p : Id} {sc : StorageClass} {ae : SymExpr} {w : Nat} {sg : Bool}
    (hM : MatchWith σ st sm c)
    (hp : st.regs p = some (.ptr sc ae))
    (hty : c.types ty = some (.int w sg))
    (hnn : ∀ q ∈ sm, 0 ≤ q.2.1.eval σ)
    (hae : 0 ≤ ae.eval σ)
    (hne : st.loadPaths sm r p ≠ [])
    (hpath : Holds σ (st.step sm (.load ty r p)).1.path)
    (hexec : exec (.load ty r p) c = .next c') :
    MatchWith σ (st.step sm (.load ty r p)).1 (st.step sm (.load ty r p)).2 c' := by
  cases h : st.loadPaths sm r p with
  | nil => exact absurd h hne
  | cons head rest =>
    have hstep : st.step sm (.load ty r p) = head := by
      simp [SymState.step, h]
    rw [hstep] at hpath ⊢
    exact symLoadPaths_step_sound hM hp hty hnn hae hexec head.1 head.2
      (by rw [h]; exact List.mem_cons_self ..) hpath

/-- Step soundness for a store through `SymState`. -/
theorem step_store_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {p v : Id} {sc : StorageClass} {ae : SymExpr} {vv : SymVal}
    (hM : MatchWith σ st sm c)
    (hp : st.regs p = some (.ptr sc ae))
    (hv : st.regs v = some vv)
    (hexec : exec (.store p v) c = .next c') :
    MatchWith σ (st.step sm (.store p v)).1 (st.step sm (.store p v)).2 c' :=
  ⟨symStore_sound hM.1 hp hv hexec, hM.2⟩





/-- Step soundness for `OpSelect` through `SymState`. -/
theorem step_select_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r cond obj1 obj2 : Id} {w : Nat} {ec e1 e2 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hcond : st.regs cond = some (.int w ec))
    (h1 : st.regs obj1 = some (.int w e1)) (h2 : st.regs obj2 = some (.int w e2))
    (hexec : exec (.select ty r cond obj1 obj2) c = .next c') :
    MatchWith σ (st.step sm (.select ty r cond obj1 obj2)).1 (st.step sm (.select ty r cond obj1 obj2)).2 c' :=
  ⟨symSelect_sound hM.1 hcond h1 h2 hexec, hM.2⟩
/-- Step soundness for `OpSNegate` through `SymState`. -/
theorem step_neg_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int w e))
    (hexec : exec (.ineg ty r a) c = .next c') :
    MatchWith σ (st.step sm (.ineg ty r a)).1 (st.step sm (.ineg ty r a)).2 c' :=
  ⟨symNeg_sound hM.1 hty ha hexec, hM.2⟩

/-- Step soundness for `OpBitcast` through `SymState`. -/
theorem step_bitcast_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (ha : st.regs a = some v)
    (hexec : exec (.bitcast ty r a) c = .next c') :
    MatchWith σ (st.step sm (.bitcast ty r a)).1 (st.step sm (.bitcast ty r a)).2 c' :=
  ⟨symBitcast_sound hM.1 ha hexec, hM.2⟩

/-- Step soundness for `OpLogicalAnd` through `SymState`. -/
theorem step_logicalAnd_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.logicalAnd ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.logicalAnd ty r a b)).1 (st.step sm (.logicalAnd ty r a b)).2 c' :=
  ⟨symLogicalAnd_sound hM.1 hty ha hb hwa hwb hexec, hM.2⟩

/-- Step soundness for `OpLogicalOr` through `SymState`. -/
theorem step_logicalOr_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.logicalOr ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.logicalOr ty r a b)).1 (st.step sm (.logicalOr ty r a b)).2 c' :=
  ⟨symLogicalOr_sound hM.1 hty ha hb hwa hwb hexec, hM.2⟩

/-- Step soundness for `OpLogicalNot` through `SymState`. -/
theorem step_logicalNot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a w : Nat} {wa : Nat} {ea : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea))
    (hwa : wa = w)
    (hexec : exec (.logicalNot ty r a) c = .next c') :
    MatchWith σ (st.step sm (.logicalNot ty r a)).1 (st.step sm (.logicalNot ty r a)).2 c' :=
  ⟨symLogicalNot_sound hM.1 hty ha hwa hexec, hM.2⟩

/-- Step soundness for `OpCompositeConstruct` through `SymState`. -/
theorem step_compositeConstruct_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r : Id} {xs : List Id} {vs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hsm : xs.mapM (fun x => st.regs x) = some vs)
    (hexec : exec (.compositeConstruct ty r xs) c = .next c') :
    MatchWith σ (st.step sm (.compositeConstruct ty r xs)).1
      (st.step sm (.compositeConstruct ty r xs)).2 c' :=
  ⟨symCompositeConstruct_sound hM.1 hsm hexec, hM.2⟩

/-- Step soundness for `OpCompositeExtract` through `SymState`. -/
theorem step_compositeExtract_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x : Id} {idx : List Nat} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (hx : st.regs x = some v)
    (hexec : exec (.compositeExtract ty r x idx) c = .next c') :
    MatchWith σ (st.step sm (.compositeExtract ty r x idx)).1
      (st.step sm (.compositeExtract ty r x idx)).2 c' :=
  ⟨symCompositeExtract_sound hM.1 hx hexec, hM.2⟩

/-- Step soundness for `OpCompositeInsert` through `SymState`. -/
theorem step_compositeInsert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r obj src : Id} {idx : List Nat} {dst v : SymVal}
    (hM : MatchWith σ st sm c)
    (hobj : st.regs obj = some dst) (hsrc : st.regs src = some v)
    (hexec : exec (.compositeInsert ty r obj src idx) c = .next c') :
    MatchWith σ (st.step sm (.compositeInsert ty r obj src idx)).1
      (st.step sm (.compositeInsert ty r obj src idx)).2 c' :=
  ⟨symCompositeInsert_sound hM.1 hobj hsrc hexec, hM.2⟩

/-- Step soundness for `OpCopyObject` through `SymState`. -/
theorem step_copy_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (ha : st.regs a = some v)
    (hexec : exec (.copy ty r a) c = .next c') :
    MatchWith σ (st.step sm (.copy ty r a)).1 (st.step sm (.copy ty r a)).2 c' :=
  ⟨symCopy_sound hM.1 ha hexec, hM.2⟩

/-- Step soundness for `OpUConvert` through `SymState`. -/
theorem step_uconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int w e))
    (hexec : exec (.uconvert ty r a) c = .next c') :
    MatchWith σ (st.step sm (.uconvert ty r a)).1 (st.step sm (.uconvert ty r a)).2 c' :=
  ⟨symUConvert_sound hM.1 hty ha hexec, hM.2⟩

/-- **Step soundness for `OpSConvert`.** (Same width-reduction semantics as UConvert in this skeleton.) -/
theorem symSConvert_sound {σ : Nat → Int} {s : SymRegs} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : Match σ s sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : s a = some (.int w e))
    (hexec : exec (.sconvert ty r a) c = .next c') :
    Match σ (s.symUConvert r a) sm c' := by
  have hca : c.vals a = some (.int (e.eval σ % 2 ^ w) w) := by simpa [SymVal.concrete] using hM.1.concrete ha
  have hexec' : exec (.uconvert ty r a) c = .next c' := by
    simpa [exec, hty, hca] using hexec
  exact symUConvert_sound hM hty ha hexec'

theorem step_sconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int w e))
    (hexec : exec (.sconvert ty r a) c = .next c') :
    MatchWith σ (st.step sm (.sconvert ty r a)).1 (st.step sm (.sconvert ty r a)).2 c' :=
  ⟨symSConvert_sound hM.1 hty ha hexec, hM.2⟩

/-- Step soundness for `OpShiftLeftLogical` through `SymState`. -/
theorem step_shl_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.shl ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.shl ty r a b)).1 (st.step sm (.shl ty r a b)).2 c' :=
  ⟨symShl_sound hM.1 hty ha hb hwa hwb hexec, hM.2⟩

/-- Step soundness for `OpBarrier` (a no-op in the single-invocation semantics). -/
theorem step_barrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    (hM : MatchWith σ st sm c) (hexec : exec .barrier c = .next c') :
    MatchWith σ (st.step sm .barrier).1 (st.step sm .barrier).2 c' := by
  simp only [exec] at hexec; cases hexec
  simpa [SymState.step, SymRegs.stepRegs, SymRegs.stepMem] using hM

/-- Step soundness for `OpControlBarrier` (no-op in the single-invocation semantics). -/
theorem step_controlBarrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {scope mem sem : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.controlBarrier scope mem sem) c = .next c') :
    MatchWith σ (st.step sm (.controlBarrier scope mem sem)).1 (st.step sm (.controlBarrier scope mem sem)).2 c' := by
  simp only [exec] at hexec; cases hexec
  simpa [SymState.step, SymRegs.stepRegs, SymRegs.stepMem] using hM

/-- Step soundness for `OpMemoryBarrier` (no-op in the single-invocation semantics). -/
theorem step_memoryBarrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {mem sem : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.memoryBarrier mem sem) c = .next c') :
    MatchWith σ (st.step sm (.memoryBarrier mem sem)).1 (st.step sm (.memoryBarrier mem sem)).2 c' := by
  simp only [exec] at hexec; cases hexec
  simpa [SymState.step, SymRegs.stepRegs, SymRegs.stepMem] using hM

/-- Step soundness for `OpReturn` (only status changes; regs/mem/path unchanged). -/
theorem step_return_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    (hM : MatchWith σ st sm c) (hexec : exec .return c = .next c') :
    MatchWith σ (st.step sm .return).1 (st.step sm .return).2 c' := by
  simp only [exec] at hexec; cases hexec
  refine ⟨⟨hM.1.1, hM.1.2⟩, hM.2⟩


/-- Step soundness for `OpFAdd` through `SymState`. -/
theorem step_fadd_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .add ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.fbin .add ty r a b)).1 (st.step sm (.fbin .add ty r a b)).2 c' :=
  ⟨symFAdd_sound hM.1 hty ha hb hwa hwb hexec, hM.2⟩

/-- Step soundness for `OpFSub` through `SymState`. -/
theorem step_fsub_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .sub ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.fbin .sub ty r a b)).1 (st.step sm (.fbin .sub ty r a b)).2 c' :=
  ⟨symFSub_sound hM.1 hty ha hb hwa hwb hexec, hM.2⟩

/-- Step soundness for `OpFMul` through `SymState`. -/
theorem step_fmul_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .mul ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.fbin .mul ty r a b)).1 (st.step sm (.fbin .mul ty r a b)).2 c' :=
  ⟨symFMul_sound hM.1 hty ha hb hwa hwb hexec, hM.2⟩

/-- Step soundness for `OpFDiv` through `SymState`. -/
theorem step_fdiv_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .div ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.fbin .div ty r a b)).1 (st.step sm (.fbin .div ty r a b)).2 c' :=
  ⟨symFDiv_sound hM.1 hty ha hb hwa hwb hexec, hM.2⟩

/-- Step soundness for `OpExtInst` through `SymState`. -/
theorem step_fext_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r set arg : Id} {inst w wa : Nat} {ea : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs arg = some (.float wa ea))
    (hwa : wa = w)
    (hinst : inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1)
    (hexec : exec (.extInst ty r set inst arg) c = .next c') :
    MatchWith σ (st.step sm (.extInst ty r set inst arg)).1
      (st.step sm (.extInst ty r set inst arg)).2 c' :=
  ⟨symFExt_sound hM.1 hty ha hwa hinst hexec, hM.2⟩

/-- Step soundness for `OpExtInst` `Clamp` through `SymState`. -/
theorem step_fclamp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x lo hi : Id} {w w1 w2 w3 : Nat} {e1 e2 e3 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (hx : st.regs x = some (.float w1 e1)) (hw1 : w1 = w)
    (hlo : st.regs lo = some (.float w2 e2)) (hw2 : w2 = w)
    (hhi : st.regs hi = some (.float w3 e3)) (hw3 : w3 = w)
    (hexec : exec (.fclamp ty r x lo hi) c = .next c') :
    MatchWith σ (st.step sm (.fclamp ty r x lo hi)).1
      (st.step sm (.fclamp ty r x lo hi)).2 c' :=
  ⟨symFClamp_sound hM.1 hty hx hw1 hlo hw2 hhi hw3 hexec, hM.2⟩

/-! ### Simplification

A constant-folding pass for expressions and its soundness: `eval` is preserved. -/



/-! ### Simplified steps

`SymState.simplify` folds every register expression; `simplify_matchWith_sound`
proves it preserves `MatchWith`. `SymState.stepSimp` runs a step and simplifies
its result, so each instruction's simplified step satisfies `MatchWith` too. -/


/-- StepRegs with operand simplification integrated: simplify the register file
before evaluating operands. -/
def SymRegs.stepRegsSimp (s : SymRegs) (sm : SMem) (i : Op) : SymRegs :=
  s.simplify.stepRegs sm i

theorem SymRegs.stepRegsSimp_eq (s : SymRegs) (sm : SMem) (i : Op) :
    s.stepRegsSimp sm i = s.simplify.stepRegs sm i := rfl

/-- Simplify every register value. -/
def SymState.simplify (st : SymState) : SymState :=
  { st with regs := fun r => (st.regs r).map SymVal.simplify }

/-- Simplifying all register expressions preserves matching. -/
theorem MatchRegs.simplify {σ : Nat → Int} {s : SymRegs} {c : Config}
    (h : MatchRegs σ s c) :
    MatchRegs σ (fun r => (s r).map SymVal.simplify) c := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro j w e hj
    cases hv : s j with
    | none => simp [hv] at hj
    | some v =>
      simp only [hv] at hj
      cases v with
      | int w' e' =>
        simp only [SymVal.simplify, Option.map_some, Option.some.injEq] at hj
        injection hj with h1 h2
        rw [← h1, ← h2, SymExpr.eval_simplify]
        exact h.1 j w' e' hv
      | ptr sc a => simp [SymVal.simplify] at hj
      | float w' e' => simp [SymVal.simplify] at hj
      | vec xs => simp [SymVal.simplify] at hj
  · intro j sc a hj
    cases hv : s j with
    | none => simp [hv] at hj
    | some v =>
      simp only [hv] at hj
      cases v with
      | int w' e' => simp [SymVal.simplify] at hj
      | ptr sc' a' =>
        simp only [SymVal.simplify, Option.map_some, Option.some.injEq] at hj
        injection hj with h1 h2
        rw [← h1, ← h2]
        exact h.2.1 j sc' a' hv
      | float w' e' => simp [SymVal.simplify] at hj
      | vec xs => simp [SymVal.simplify] at hj
  · intro j w e hj
    cases hv : s j with
    | none => simp [hv] at hj
    | some v =>
      simp only [hv] at hj
      cases v with
      | int w' e' => simp [SymVal.simplify] at hj
      | ptr sc a => simp [SymVal.simplify] at hj
      | float w' e' =>
        simp only [SymVal.simplify, Option.map_some, Option.some.injEq] at hj
        injection hj with h1 h2
        rw [← h1, ← h2, SymExpr.eval_simplify]
        exact h.2.2.1 j w' e' hv
      | vec xs => simp [SymVal.simplify] at hj

  · intro j xs hj
    cases hv : s j with
    | none => simp [hv] at hj
    | some v =>
      simp only [hv] at hj
      cases v with
      | int w' e' => simp [SymVal.simplify] at hj
      | ptr sc a => simp [SymVal.simplify] at hj
      | float w' e' => simp [SymVal.simplify] at hj
      | vec xs' =>
        simp only [SymVal.simplify, Option.map_some, Option.some.injEq] at hj
        injection hj with h1
        subst h1
        exact h.2.2.2 j xs' hv

/-- Simplifying the registers of a matching state preserves `MatchWith`. -/
theorem simplify_matchWith_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c : Config}
    (h : MatchWith σ st sm c) : MatchWith σ st.simplify sm c :=
  ⟨⟨MatchRegs.simplify h.1.1, h.1.2⟩, h.2⟩

/-- A step whose result is simplified. -/
def SymState.stepSimp (st : SymState) (sm : SMem) (i : Op) : SymState × SMem :=
  let p := st.step sm i
  (p.1.simplify, p.2)

/-- The simplified integer-binary step is sound. -/
theorem stepSimp_ibin_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .add ∨ op = .sub ∨ op = .mul)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.ibin op ty r a b)).1 (st.stepSimp sm (.ibin op ty r a b)).2 c' :=
  simplify_matchWith_sound (step_ibin_sound hM hty ha hb hwa hwb hop hexec)

theorem stepSimp_ibin_bitwise_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .and ∨ op = .or ∨ op = .xor)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.ibin op ty r a b)).1 (st.stepSimp sm (.ibin op ty r a b)).2 c' :=
  simplify_matchWith_sound (step_ibin_bitwise_sound hM hty ha hb hwa hwb hop hexec)

/-- The simplified division/remainder step is sound. -/
theorem stepSimp_ibin_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {sg : Bool} {op : IOp} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.int w sg))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hop : op = .add ∨ op = .sub ∨ op = .mul ∨ op = .sdiv ∨ op = .udiv ∨ op = .smod ∨
      op = .umod ∨ op = .and ∨ op = .or ∨ op = .xor ∨ op = .shl ∨ op = .shr)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.ibin op ty r a b)).1 (st.stepSimp sm (.ibin op ty r a b)).2 c' :=
  simplify_matchWith_sound (step_ibin_vector_sound hM hty htc ha hb hop hexec)

theorem stepSimp_ibin_divmod_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.ibin op ty r a b)).1 (st.stepSimp sm (.ibin op ty r a b)).2 c' :=
  simplify_matchWith_sound (step_ibin_divmod_sound hM hty ha hb hwa hwb hop hexec)

/-- The simplified shift-left step is sound. -/
theorem stepSimp_ibin_shl_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .shl)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.ibin op ty r a b)).1 (st.stepSimp sm (.ibin op ty r a b)).2 c' :=
  simplify_matchWith_sound (step_ibin_shl_sound hM hty ha hb hwa hwb hop hexec)

/-- The simplified shift-right step is sound. -/
theorem stepSimp_ibin_shr_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .shr)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.ibin op ty r a b)).1 (st.stepSimp sm (.ibin op ty r a b)).2 c' :=
  simplify_matchWith_sound (step_ibin_shr_sound hM hty ha hb hwa hwb hop hexec)

/-- The simplified integer-comparison step is sound. -/
theorem stepSimp_icmp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cmp : ICmp} {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.icmp cmp ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.icmp cmp ty r a b)).1 (st.stepSimp sm (.icmp cmp ty r a b)).2 c' :=
  simplify_matchWith_sound (step_icmp_sound hM hty ha hb hwa hwb hexec)

/-- The simplified load step is sound. -/
theorem stepSimp_load_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r p : Id} {sc : StorageClass} {ae : SymExpr} {w : Nat} {sg : Bool}
    (hM : MatchWith σ st sm c)
    (hp : st.regs p = some (.ptr sc ae))
    (hty : c.types ty = some (.int w sg))
    (hnn : ∀ q ∈ sm, 0 ≤ q.2.1.eval σ)
    (hae : 0 ≤ ae.eval σ)
    (hne : st.loadPaths sm r p ≠ [])
    (hpath : Holds σ (st.step sm (.load ty r p)).1.path)
    (hexec : exec (.load ty r p) c = .next c') :
    MatchWith σ (st.stepSimp sm (.load ty r p)).1 (st.stepSimp sm (.load ty r p)).2 c' :=
  simplify_matchWith_sound (step_load_sound hM hp hty hnn hae hne hpath hexec)

/-- The simplified store step is sound. -/
theorem stepSimp_store_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {p v : Id} {sc : StorageClass} {ae : SymExpr} {vv : SymVal}
    (hM : MatchWith σ st sm c)
    (hp : st.regs p = some (.ptr sc ae))
    (hv : st.regs v = some vv)
    (hexec : exec (.store p v) c = .next c') :
    MatchWith σ (st.stepSimp sm (.store p v)).1 (st.stepSimp sm (.store p v)).2 c' :=
  simplify_matchWith_sound (step_store_sound hM hp hv hexec)

/-- The simplified `OpFAdd` step is sound. -/
theorem stepSimp_fadd_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .add ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fbin .add ty r a b)).1 (st.stepSimp sm (.fbin .add ty r a b)).2 c' :=
  simplify_matchWith_sound (step_fadd_sound hM hty ha hb hwa hwb hexec)

/-- The simplified `OpFSub` step is sound. -/
theorem stepSimp_fsub_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .sub ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fbin .sub ty r a b)).1 (st.stepSimp sm (.fbin .sub ty r a b)).2 c' :=
  simplify_matchWith_sound (step_fsub_sound hM hty ha hb hwa hwb hexec)

/-- The simplified `OpFMul` step is sound. -/
theorem stepSimp_fmul_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .mul ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fbin .mul ty r a b)).1 (st.stepSimp sm (.fbin .mul ty r a b)).2 c' :=
  simplify_matchWith_sound (step_fmul_sound hM hty ha hb hwa hwb hexec)

/-- The simplified division step is sound. -/
theorem stepSimp_fdiv_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .div ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fbin .div ty r a b)).1 (st.stepSimp sm (.fbin .div ty r a b)).2 c' :=
  simplify_matchWith_sound (step_fdiv_sound hM hty ha hb hwa hwb hexec)

/-- The simplified `OpExtInst` step is sound. -/
theorem stepSimp_fext_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r set arg : Id} {inst w wa : Nat} {ea : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs arg = some (.float wa ea))
    (hwa : wa = w)
    (hinst : inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1)
    (hexec : exec (.extInst ty r set inst arg) c = .next c') :
    MatchWith σ (st.stepSimp sm (.extInst ty r set inst arg)).1
      (st.stepSimp sm (.extInst ty r set inst arg)).2 c' :=
  simplify_matchWith_sound (step_fext_sound hM hty ha hwa hinst hexec)

/-- The simplified `OpExtInst` `Clamp` step is sound. -/
theorem stepSimp_fclamp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x lo hi : Id} {w w1 w2 w3 : Nat} {e1 e2 e3 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (hx : st.regs x = some (.float w1 e1)) (hw1 : w1 = w)
    (hlo : st.regs lo = some (.float w2 e2)) (hw2 : w2 = w)
    (hhi : st.regs hi = some (.float w3 e3)) (hw3 : w3 = w)
    (hexec : exec (.fclamp ty r x lo hi) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fclamp ty r x lo hi)).1
      (st.stepSimp sm (.fclamp ty r x lo hi)).2 c' :=
  simplify_matchWith_sound (step_fclamp_sound hM hty hx hw1 hlo hw2 hhi hw3 hexec)

/-- The simplified select step is sound. -/
theorem stepSimp_select_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r cond obj1 obj2 : Id} {w : Nat} {ec e1 e2 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hcond : st.regs cond = some (.int w ec))
    (h1 : st.regs obj1 = some (.int w e1)) (h2 : st.regs obj2 = some (.int w e2))
    (hexec : exec (.select ty r cond obj1 obj2) c = .next c') :
    MatchWith σ (st.stepSimp sm (.select ty r cond obj1 obj2)).1 (st.stepSimp sm (.select ty r cond obj1 obj2)).2 c' :=
  simplify_matchWith_sound (step_select_sound hM hcond h1 h2 hexec)
/-- The simplified negation step is sound. -/
theorem stepSimp_neg_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int w e))
    (hexec : exec (.ineg ty r a) c = .next c') :
    MatchWith σ (st.stepSimp sm (.ineg ty r a)).1 (st.stepSimp sm (.ineg ty r a)).2 c' :=
  simplify_matchWith_sound (step_neg_sound hM hty ha hexec)

/-- The simplified bitcast step is sound. -/
theorem stepSimp_bitcast_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (ha : st.regs a = some v)
    (hexec : exec (.bitcast ty r a) c = .next c') :
    MatchWith σ (st.stepSimp sm (.bitcast ty r a)).1 (st.stepSimp sm (.bitcast ty r a)).2 c' :=
  simplify_matchWith_sound (step_bitcast_sound hM ha hexec)

/-- Path-sensitive bitcast step soundness. -/
theorem stepPaths_bitcast_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (ha : st.regs a = some v)
    (hexec : exec (.bitcast ty r a) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.bitcast ty r a) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_bitcast_sound hM ha hexec)

/-- The simplified logical-and step is sound. -/
theorem stepSimp_logicalAnd_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.logicalAnd ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.logicalAnd ty r a b)).1 (st.stepSimp sm (.logicalAnd ty r a b)).2 c' :=
  simplify_matchWith_sound (step_logicalAnd_sound hM hty ha hb hwa hwb hexec)

/-- The simplified logical-or step is sound. -/
theorem stepSimp_logicalOr_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.logicalOr ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.logicalOr ty r a b)).1 (st.stepSimp sm (.logicalOr ty r a b)).2 c' :=
  simplify_matchWith_sound (step_logicalOr_sound hM hty ha hb hwa hwb hexec)

/-- The simplified logical-not step is sound. -/
theorem stepSimp_logicalNot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a w : Nat} {wa : Nat} {ea : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea))
    (hwa : wa = w)
    (hexec : exec (.logicalNot ty r a) c = .next c') :
    MatchWith σ (st.stepSimp sm (.logicalNot ty r a)).1 (st.stepSimp sm (.logicalNot ty r a)).2 c' :=
  simplify_matchWith_sound (step_logicalNot_sound hM hty ha hwa hexec)

/-- The simplified composite-construct step is sound. -/
theorem stepSimp_compositeConstruct_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r : Id} {xs : List Id} {vs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hsm : xs.mapM (fun x => st.regs x) = some vs)
    (hexec : exec (.compositeConstruct ty r xs) c = .next c') :
    MatchWith σ (st.stepSimp sm (.compositeConstruct ty r xs)).1
      (st.stepSimp sm (.compositeConstruct ty r xs)).2 c' :=
  simplify_matchWith_sound (step_compositeConstruct_sound hM hsm hexec)

/-- The simplified composite-extract step is sound. -/
theorem stepSimp_compositeExtract_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x : Id} {idx : List Nat} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (hx : st.regs x = some v)
    (hexec : exec (.compositeExtract ty r x idx) c = .next c') :
    MatchWith σ (st.stepSimp sm (.compositeExtract ty r x idx)).1
      (st.stepSimp sm (.compositeExtract ty r x idx)).2 c' :=
  simplify_matchWith_sound (step_compositeExtract_sound hM hx hexec)

/-- The simplified composite-insert step is sound. -/
theorem stepSimp_compositeInsert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r obj src : Id} {idx : List Nat} {dst v : SymVal}
    (hM : MatchWith σ st sm c)
    (hobj : st.regs obj = some dst) (hsrc : st.regs src = some v)
    (hexec : exec (.compositeInsert ty r obj src idx) c = .next c') :
    MatchWith σ (st.stepSimp sm (.compositeInsert ty r obj src idx)).1
      (st.stepSimp sm (.compositeInsert ty r obj src idx)).2 c' :=
  simplify_matchWith_sound (step_compositeInsert_sound hM hobj hsrc hexec)

/-- Path-sensitive logical-and step soundness. -/
theorem stepPaths_logicalAnd_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.logicalAnd ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.logicalAnd ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_logicalAnd_sound hM hty ha hb hwa hwb hexec)

/-- Path-sensitive logical-or step soundness. -/
theorem stepPaths_logicalOr_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.logicalOr ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.logicalOr ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_logicalOr_sound hM hty ha hb hwa hwb hexec)

/-- Path-sensitive logical-not step soundness. -/
theorem stepPaths_logicalNot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a w : Nat} {wa : Nat} {ea : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea))
    (hwa : wa = w)
    (hexec : exec (.logicalNot ty r a) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.logicalNot ty r a) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_logicalNot_sound hM hty ha hwa hexec)

/-- Path-sensitive composite-construct step soundness. -/
theorem stepPaths_compositeConstruct_sound {σ : Nat → Int} {st : SymState} {sm : SMem}
    {c c' : Config} {ty r : Id} {xs : List Id} {vs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hsm : xs.mapM (fun x => st.regs x) = some vs)
    (hexec : exec (.compositeConstruct ty r xs) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.compositeConstruct ty r xs) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_compositeConstruct_sound hM hsm hexec)

/-- Path-sensitive composite-extract step soundness. -/
theorem stepPaths_compositeExtract_sound {σ : Nat → Int} {st : SymState} {sm : SMem}
    {c c' : Config} {ty r x : Id} {idx : List Nat} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (hx : st.regs x = some v)
    (hexec : exec (.compositeExtract ty r x idx) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.compositeExtract ty r x idx) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_compositeExtract_sound hM hx hexec)

/-- Path-sensitive composite-insert step soundness. -/
theorem stepPaths_compositeInsert_sound {σ : Nat → Int} {st : SymState} {sm : SMem}
    {c c' : Config} {ty r obj src : Id} {idx : List Nat} {dst v : SymVal}
    (hM : MatchWith σ st sm c)
    (hobj : st.regs obj = some dst) (hsrc : st.regs src = some v)
    (hexec : exec (.compositeInsert ty r obj src idx) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.compositeInsert ty r obj src idx) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_compositeInsert_sound hM hobj hsrc hexec)

/-- The simplified copy step is sound. -/
theorem stepSimp_copy_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (ha : st.regs a = some v)
    (hexec : exec (.copy ty r a) c = .next c') :
    MatchWith σ (st.stepSimp sm (.copy ty r a)).1 (st.stepSimp sm (.copy ty r a)).2 c' :=
  simplify_matchWith_sound (step_copy_sound hM ha hexec)

/-- The simplified unsigned-convert step is sound. -/
theorem stepSimp_uconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int w e))
    (hexec : exec (.uconvert ty r a) c = .next c') :
    MatchWith σ (st.stepSimp sm (.uconvert ty r a)).1 (st.stepSimp sm (.uconvert ty r a)).2 c' :=
  simplify_matchWith_sound (step_uconvert_sound hM hty ha hexec)

theorem stepSimp_sconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int w e))
    (hexec : exec (.sconvert ty r a) c = .next c') :
    MatchWith σ (st.stepSimp sm (.sconvert ty r a)).1 (st.stepSimp sm (.sconvert ty r a)).2 c' :=
  simplify_matchWith_sound (step_sconvert_sound hM hty ha hexec)

/-- The simplified shift step is sound. -/
theorem stepSimp_shl_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.shl ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.shl ty r a b)).1 (st.stepSimp sm (.shl ty r a b)).2 c' :=
  simplify_matchWith_sound (step_shl_sound hM hty ha hb hwa hwb hexec)

/-- Step soundness for `OpLabel` (a no-op at the instruction level). -/
theorem step_label_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {id : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.label id) c = .next c') :
    MatchWith σ (st.step sm (.label id)).1 (st.step sm (.label id)).2 c' := by
  simp only [exec] at hexec
  cases hexec
  simpa [SymState.step, SymRegs.stepRegs, SymRegs.stepMem,
        MatchWith, Match, MatchRegs, MatchMem, MatchFloat, MatchVec] using hM

/-- Step soundness for `OpBranch`: it only changes the program counter,
which `Match` does not relate, so the register/memory correspondence is
preserved. -/
theorem step_branch_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {target : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.branch target) c = .next c') :
    MatchWith σ (st.step sm (.branch target)).1 (st.step sm (.branch target)).2 c' := by
  simp only [exec] at hexec
  cases hexec
  simpa [SymState.step, SymRegs.stepRegs, SymRegs.stepMem,
        MatchWith, Match, MatchRegs, MatchMem, MatchFloat, MatchVec] using hM

/-- Step soundness for `OpBranchConditional`: like the unconditional
branch, it only changes the program counter (after reading the
condition, which it does not write). -/
theorem step_branchConditional_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cond : Id} {t f : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.branchConditional cond t f) c = .next c') :
    MatchWith σ (st.step sm (.branchConditional cond t f)).1 (st.step sm (.branchConditional cond t f)).2 c' := by
  simp only [exec] at hexec
  cases hc : c.vals cond with
  | none => simp [hc] at hexec
  | some v =>
    cases v with
    | int z w =>
      simp [hc] at hexec
      cases hexec
      simpa [SymState.step, SymRegs.stepRegs, SymRegs.stepMem,
        MatchWith, Match, MatchRegs, MatchMem, MatchFloat, MatchVec] using hM
    | float b w => simp [hc] at hexec
    | ptr sc a => simp [hc] at hexec
    | vec xs => simp [hc] at hexec

/-- The simplified label step is sound. -/
theorem stepSimp_label_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {id : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.label id) c = .next c') :
    MatchWith σ (st.stepSimp sm (.label id)).1 (st.stepSimp sm (.label id)).2 c' :=
  simplify_matchWith_sound (step_label_sound hM hexec)

/-- The simplified branch step is sound. -/
theorem stepSimp_branch_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {target : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.branch target) c = .next c') :
    MatchWith σ (st.stepSimp sm (.branch target)).1 (st.stepSimp sm (.branch target)).2 c' :=
  simplify_matchWith_sound (step_branch_sound hM hexec)

/-- The simplified conditional-branch step is sound. -/
theorem stepSimp_branchConditional_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cond : Id} {t f : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.branchConditional cond t f) c = .next c') :
    MatchWith σ (st.stepSimp sm (.branchConditional cond t f)).1 (st.stepSimp sm (.branchConditional cond t f)).2 c' :=
  simplify_matchWith_sound (step_branchConditional_sound hM hexec)

/-- Path-sensitive label step soundness. -/
theorem stepPaths_label_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {id : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.label id) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.label id) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_label_sound hM hexec)

/-- Path-sensitive branch step soundness. -/
theorem stepPaths_branch_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {target : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.branch target) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.branch target) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_branch_sound hM hexec)

/-- Path-sensitive conditional-branch step soundness. -/
theorem stepPaths_branchConditional_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cond : Id} {t f : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.branchConditional cond t f) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.branchConditional cond t f) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_branchConditional_sound hM hexec)

theorem step_loopMerge_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {merge loopControl : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.loopMerge merge loopControl) c = .next c') :
    MatchWith σ (st.step sm (.loopMerge merge loopControl)).1 (st.step sm (.loopMerge merge loopControl)).2 c' := by
  simp only [exec] at hexec
  cases hexec
  simpa [SymState.step, SymRegs.stepRegs, SymRegs.stepMem,
        MatchWith, Match, MatchRegs, MatchMem, MatchFloat, MatchVec] using hM

theorem step_selectionMerge_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {merge selControl : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.selectionMerge merge selControl) c = .next c') :
    MatchWith σ (st.step sm (.selectionMerge merge selControl)).1 (st.step sm (.selectionMerge merge selControl)).2 c' := by
  simp only [exec] at hexec
  cases hexec
  simpa [SymState.step, SymRegs.stepRegs, SymRegs.stepMem,
        MatchWith, Match, MatchRegs, MatchMem, MatchFloat, MatchVec] using hM

theorem stepSimp_loopMerge_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {merge loopControl : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.loopMerge merge loopControl) c = .next c') :
    MatchWith σ (st.stepSimp sm (.loopMerge merge loopControl)).1 (st.stepSimp sm (.loopMerge merge loopControl)).2 c' :=
  simplify_matchWith_sound (step_loopMerge_sound hM hexec)

theorem stepSimp_selectionMerge_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {merge selControl : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.selectionMerge merge selControl) c = .next c') :
    MatchWith σ (st.stepSimp sm (.selectionMerge merge selControl)).1 (st.stepSimp sm (.selectionMerge merge selControl)).2 c' :=
  simplify_matchWith_sound (step_selectionMerge_sound hM hexec)

theorem stepPaths_loopMerge_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {merge loopControl : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.loopMerge merge loopControl) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.loopMerge merge loopControl) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_loopMerge_sound hM hexec)

theorem stepPaths_selectionMerge_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {merge selControl : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.selectionMerge merge selControl) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.selectionMerge merge selControl) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_selectionMerge_sound hM hexec)

theorem stepSimp_barrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    (hM : MatchWith σ st sm c) (hexec : exec .barrier c = .next c') :
    MatchWith σ (st.stepSimp sm .barrier).1 (st.stepSimp sm .barrier).2 c' :=
  simplify_matchWith_sound (step_barrier_sound hM hexec)

theorem stepSimp_controlBarrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {scope mem sem : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.controlBarrier scope mem sem) c = .next c') :
    MatchWith σ (st.stepSimp sm (.controlBarrier scope mem sem)).1 (st.stepSimp sm (.controlBarrier scope mem sem)).2 c' :=
  simplify_matchWith_sound (step_controlBarrier_sound hM hexec)

theorem stepSimp_memoryBarrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {mem sem : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.memoryBarrier mem sem) c = .next c') :
    MatchWith σ (st.stepSimp sm (.memoryBarrier mem sem)).1 (st.stepSimp sm (.memoryBarrier mem sem)).2 c' :=
  simplify_matchWith_sound (step_memoryBarrier_sound hM hexec)

theorem stepSimp_return_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    (hM : MatchWith σ st sm c) (hexec : exec .return c = .next c') :
    MatchWith σ (st.stepSimp sm .return).1 (st.stepSimp sm .return).2 c' :=
  simplify_matchWith_sound (step_return_sound hM hexec)

/-- A step that simplifies its operands first and then executes. -/
def SymState.stepPre (st : SymState) (sm : SMem) (i : Op) : SymState × SMem :=
  st.simplify.step sm i

/-- `stepPre` integrates simplification into operand evaluation: for non-loads
its register effect is `stepRegsSimp` on the original registers. -/
theorem SymState.stepPre_regs_eq_stepRegsSimp (st : SymState) (sm : SMem) (i : Op)
    (h : ∀ ty r p, i ≠ .load ty r p) :
    (st.stepPre sm i).1.regs = st.regs.stepRegsSimp sm i := by
  cases i with
  | load ty r p => exact (h ty r p rfl).elim
  | _ => rfl

/-- The pre-simplified integer-binary step is sound. -/
theorem stepPre_ibin_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.simplify.regs a = some (.int wa ea)) (hb : st.simplify.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .add ∨ op = .sub ∨ op = .mul)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.ibin op ty r a b)).1 (st.stepPre sm (.ibin op ty r a b)).2 c' :=
  step_ibin_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hop hexec

theorem stepPre_ibin_bitwise_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.simplify.regs a = some (.int wa ea)) (hb : st.simplify.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .and ∨ op = .or ∨ op = .xor)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.ibin op ty r a b)).1 (st.stepPre sm (.ibin op ty r a b)).2 c' :=
  step_ibin_bitwise_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hop hexec

/-- The pre-simplified division/remainder step is sound. -/
theorem stepPre_ibin_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {sg : Bool} {op : IOp} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.int w sg))
    (ha : st.simplify.regs a = some (.vec xs)) (hb : st.simplify.regs b = some (.vec ys))
    (hop : op = .add ∨ op = .sub ∨ op = .mul ∨ op = .sdiv ∨ op = .udiv ∨ op = .smod ∨
      op = .umod ∨ op = .and ∨ op = .or ∨ op = .xor ∨ op = .shl ∨ op = .shr)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.ibin op ty r a b)).1 (st.stepPre sm (.ibin op ty r a b)).2 c' :=
  step_ibin_vector_sound (simplify_matchWith_sound hM) hty htc ha hb hop hexec

theorem stepPre_ibin_divmod_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.simplify.regs a = some (.int wa ea)) (hb : st.simplify.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.ibin op ty r a b)).1 (st.stepPre sm (.ibin op ty r a b)).2 c' :=
  step_ibin_divmod_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hop hexec

/-- The pre-simplified shift-left step is sound. -/
theorem stepPre_ibin_shl_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.simplify.regs a = some (.int wa ea)) (hb : st.simplify.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .shl)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.ibin op ty r a b)).1 (st.stepPre sm (.ibin op ty r a b)).2 c' :=
  step_ibin_shl_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hop hexec

/-- The pre-simplified shift-right step is sound. -/
theorem stepPre_ibin_shr_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.simplify.regs a = some (.int wa ea)) (hb : st.simplify.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .shr)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.ibin op ty r a b)).1 (st.stepPre sm (.ibin op ty r a b)).2 c' :=
  step_ibin_shr_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hop hexec

/-- The pre-simplified integer-comparison step is sound. -/
theorem stepPre_icmp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cmp : ICmp} {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.simplify.regs a = some (.int wa ea)) (hb : st.simplify.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.icmp cmp ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.icmp cmp ty r a b)).1 (st.stepPre sm (.icmp cmp ty r a b)).2 c' :=
  step_icmp_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hexec

/-- The pre-simplified bitcast step is sound. -/
theorem stepPre_bitcast_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (ha : st.simplify.regs a = some v)
    (hexec : exec (.bitcast ty r a) c = .next c') :
    MatchWith σ (st.stepPre sm (.bitcast ty r a)).1 (st.stepPre sm (.bitcast ty r a)).2 c' :=
  step_bitcast_sound (simplify_matchWith_sound hM) ha hexec

/-- The pre-simplified logical-and step is sound. -/
theorem stepPre_logicalAnd_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.simplify.regs a = some (.int wa ea)) (hb : st.simplify.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.logicalAnd ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.logicalAnd ty r a b)).1 (st.stepPre sm (.logicalAnd ty r a b)).2 c' :=
  step_logicalAnd_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hexec

/-- The pre-simplified logical-or step is sound. -/
theorem stepPre_logicalOr_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.simplify.regs a = some (.int wa ea)) (hb : st.simplify.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.logicalOr ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.logicalOr ty r a b)).1 (st.stepPre sm (.logicalOr ty r a b)).2 c' :=
  step_logicalOr_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hexec

/-- The pre-simplified logical-not step is sound. -/
theorem stepPre_logicalNot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a w : Nat} {wa : Nat} {ea : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.simplify.regs a = some (.int wa ea))
    (hwa : wa = w)
    (hexec : exec (.logicalNot ty r a) c = .next c') :
    MatchWith σ (st.stepPre sm (.logicalNot ty r a)).1 (st.stepPre sm (.logicalNot ty r a)).2 c' :=
  step_logicalNot_sound (simplify_matchWith_sound hM) hty ha hwa hexec

/-- The pre-simplified composite-construct step is sound. -/
theorem stepPre_compositeConstruct_sound {σ : Nat → Int} {st : SymState} {sm : SMem}
    {c c' : Config} {ty r : Id} {xs : List Id} {vs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hsm : xs.mapM (fun x => st.simplify.regs x) = some vs)
    (hexec : exec (.compositeConstruct ty r xs) c = .next c') :
    MatchWith σ (st.stepPre sm (.compositeConstruct ty r xs)).1
      (st.stepPre sm (.compositeConstruct ty r xs)).2 c' :=
  step_compositeConstruct_sound (simplify_matchWith_sound hM) hsm hexec

/-- The pre-simplified composite-extract step is sound. -/
theorem stepPre_compositeExtract_sound {σ : Nat → Int} {st : SymState} {sm : SMem}
    {c c' : Config} {ty r x : Id} {idx : List Nat} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (hx : st.simplify.regs x = some v)
    (hexec : exec (.compositeExtract ty r x idx) c = .next c') :
    MatchWith σ (st.stepPre sm (.compositeExtract ty r x idx)).1
      (st.stepPre sm (.compositeExtract ty r x idx)).2 c' :=
  step_compositeExtract_sound (simplify_matchWith_sound hM) hx hexec

/-- The pre-simplified composite-insert step is sound. -/
theorem stepPre_compositeInsert_sound {σ : Nat → Int} {st : SymState} {sm : SMem}
    {c c' : Config} {ty r obj src : Id} {idx : List Nat} {dst v : SymVal}
    (hM : MatchWith σ st sm c)
    (hobj : st.simplify.regs obj = some dst) (hsrc : st.simplify.regs src = some v)
    (hexec : exec (.compositeInsert ty r obj src idx) c = .next c') :
    MatchWith σ (st.stepPre sm (.compositeInsert ty r obj src idx)).1
      (st.stepPre sm (.compositeInsert ty r obj src idx)).2 c' :=
  step_compositeInsert_sound (simplify_matchWith_sound hM) hobj hsrc hexec

/-- The pre-simplified load step is sound. -/
theorem stepPre_load_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r p : Id} {sc : StorageClass} {ae : SymExpr} {w : Nat} {sg : Bool}
    (hM : MatchWith σ st sm c)
    (hp : st.simplify.regs p = some (.ptr sc ae))
    (hty : c.types ty = some (.int w sg))
    (hnn : ∀ q ∈ sm, 0 ≤ q.2.1.eval σ)
    (hae : 0 ≤ ae.eval σ)
    (hne : st.simplify.loadPaths sm r p ≠ [])
    (hpath : Holds σ (st.stepPre sm (.load ty r p)).1.path)
    (hexec : exec (.load ty r p) c = .next c') :
    MatchWith σ (st.stepPre sm (.load ty r p)).1 (st.stepPre sm (.load ty r p)).2 c' :=
  step_load_sound (simplify_matchWith_sound hM) hp hty hnn hae hne hpath hexec

/-- The pre-simplified store step is sound. -/
theorem stepPre_store_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {p v : Id} {sc : StorageClass} {ae : SymExpr} {vv : SymVal}
    (hM : MatchWith σ st sm c)
    (hp : st.simplify.regs p = some (.ptr sc ae))
    (hv : st.simplify.regs v = some vv)
    (hexec : exec (.store p v) c = .next c') :
    MatchWith σ (st.stepPre sm (.store p v)).1 (st.stepPre sm (.store p v)).2 c' :=
  step_store_sound (simplify_matchWith_sound hM) hp hv hexec

/-- The pre-simplified `OpFAdd` step is sound. -/
theorem stepPre_fadd_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.simplify.regs a = some (.float wa ea))
    (hb : st.simplify.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .add ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.fbin .add ty r a b)).1 (st.stepPre sm (.fbin .add ty r a b)).2 c' :=
  step_fadd_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hexec

/-- The pre-simplified `OpFSub` step is sound. -/
theorem stepPre_fsub_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.simplify.regs a = some (.float wa ea))
    (hb : st.simplify.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .sub ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.fbin .sub ty r a b)).1 (st.stepPre sm (.fbin .sub ty r a b)).2 c' :=
  step_fsub_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hexec

/-- The pre-simplified `OpFMul` step is sound. -/
theorem stepPre_fmul_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.simplify.regs a = some (.float wa ea))
    (hb : st.simplify.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .mul ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.fbin .mul ty r a b)).1 (st.stepPre sm (.fbin .mul ty r a b)).2 c' :=
  step_fmul_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hexec

/-- The pre-simplified `OpFDiv` step is sound. -/
theorem stepPre_fdiv_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.simplify.regs a = some (.float wa ea))
    (hb : st.simplify.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .div ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.fbin .div ty r a b)).1 (st.stepPre sm (.fbin .div ty r a b)).2 c' :=
  step_fdiv_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hexec

/-- The pre-simplified `OpExtInst` step is sound. -/
theorem stepPre_fext_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r set arg : Id} {inst w wa : Nat} {ea : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.simplify.regs arg = some (.float wa ea))
    (hwa : wa = w)
    (hinst : inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1)
    (hexec : exec (.extInst ty r set inst arg) c = .next c') :
    MatchWith σ (st.stepPre sm (.extInst ty r set inst arg)).1
      (st.stepPre sm (.extInst ty r set inst arg)).2 c' :=
  step_fext_sound (simplify_matchWith_sound hM) hty ha hwa hinst hexec

/-- The pre-simplified `OpExtInst` `Clamp` step is sound. -/
theorem stepPre_fclamp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x lo hi : Id} {w w1 w2 w3 : Nat} {e1 e2 e3 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (hx : st.simplify.regs x = some (.float w1 e1)) (hw1 : w1 = w)
    (hlo : st.simplify.regs lo = some (.float w2 e2)) (hw2 : w2 = w)
    (hhi : st.simplify.regs hi = some (.float w3 e3)) (hw3 : w3 = w)
    (hexec : exec (.fclamp ty r x lo hi) c = .next c') :
    MatchWith σ (st.stepPre sm (.fclamp ty r x lo hi)).1
      (st.stepPre sm (.fclamp ty r x lo hi)).2 c' :=
  step_fclamp_sound (simplify_matchWith_sound hM) hty hx hw1 hlo hw2 hhi hw3 hexec

/-- The pre-simplified select step is sound. -/
theorem stepPre_select_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r cond obj1 obj2 : Id} {w : Nat} {ec e1 e2 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hcond : st.simplify.regs cond = some (.int w ec))
    (h1 : st.simplify.regs obj1 = some (.int w e1))
    (h2 : st.simplify.regs obj2 = some (.int w e2))
    (hexec : exec (.select ty r cond obj1 obj2) c = .next c') :
    MatchWith σ (st.stepPre sm (.select ty r cond obj1 obj2)).1 (st.stepPre sm (.select ty r cond obj1 obj2)).2 c' :=
  step_select_sound (simplify_matchWith_sound hM) hcond h1 h2 hexec


/-- The pre-simplified negation step is sound. -/
theorem stepPre_neg_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.simplify.regs a = some (.int w e))
    (hexec : exec (.ineg ty r a) c = .next c') :
    MatchWith σ (st.stepPre sm (.ineg ty r a)).1 (st.stepPre sm (.ineg ty r a)).2 c' :=
  step_neg_sound (simplify_matchWith_sound hM) hty ha hexec
/-- The pre-simplified copy step is sound. -/
theorem stepPre_copy_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {v : SymVal}
    (hM : MatchWith σ st sm c)
    (ha : st.simplify.regs a = some v)
    (hexec : exec (.copy ty r a) c = .next c') :
    MatchWith σ (st.stepPre sm (.copy ty r a)).1 (st.stepPre sm (.copy ty r a)).2 c' :=
  step_copy_sound (simplify_matchWith_sound hM) ha hexec

/-- The pre-simplified unsigned-convert step is sound. -/
theorem stepPre_uconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.simplify.regs a = some (.int w e))
    (hexec : exec (.uconvert ty r a) c = .next c') :
    MatchWith σ (st.stepPre sm (.uconvert ty r a)).1 (st.stepPre sm (.uconvert ty r a)).2 c' :=
  step_uconvert_sound (simplify_matchWith_sound hM) hty ha hexec

theorem stepPre_sconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {sg : Bool} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.simplify.regs a = some (.int w e))
    (hexec : exec (.sconvert ty r a) c = .next c') :
    MatchWith σ (st.stepPre sm (.sconvert ty r a)).1 (st.stepPre sm (.sconvert ty r a)).2 c' :=
  step_sconvert_sound (simplify_matchWith_sound hM) hty ha hexec

/-- The pre-simplified shift step is sound. -/
theorem stepPre_shl_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.simplify.regs a = some (.int wa ea))
    (hb : st.simplify.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.shl ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.shl ty r a b)).1 (st.stepPre sm (.shl ty r a b)).2 c' :=
  step_shl_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hexec

/-- The pre-simplified label step is sound. -/
theorem stepPre_label_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {id : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.label id) c = .next c') :
    MatchWith σ (st.stepPre sm (.label id)).1 (st.stepPre sm (.label id)).2 c' :=
  step_label_sound (simplify_matchWith_sound hM) hexec

/-- The pre-simplified branch step is sound. -/
theorem stepPre_branch_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {target : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.branch target) c = .next c') :
    MatchWith σ (st.stepPre sm (.branch target)).1 (st.stepPre sm (.branch target)).2 c' :=
  step_branch_sound (simplify_matchWith_sound hM) hexec

/-- The pre-simplified conditional-branch step is sound. -/
theorem stepPre_branchConditional_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cond : Id} {t f : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.branchConditional cond t f) c = .next c') :
    MatchWith σ (st.stepPre sm (.branchConditional cond t f)).1 (st.stepPre sm (.branchConditional cond t f)).2 c' :=
  step_branchConditional_sound (simplify_matchWith_sound hM) hexec

theorem stepPre_loopMerge_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {merge loopControl : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.loopMerge merge loopControl) c = .next c') :
    MatchWith σ (st.stepPre sm (.loopMerge merge loopControl)).1 (st.stepPre sm (.loopMerge merge loopControl)).2 c' :=
  step_loopMerge_sound (simplify_matchWith_sound hM) hexec

theorem stepPre_selectionMerge_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {merge selControl : Nat}
    (hM : MatchWith σ st sm c) (hexec : exec (.selectionMerge merge selControl) c = .next c') :
    MatchWith σ (st.stepPre sm (.selectionMerge merge selControl)).1 (st.stepPre sm (.selectionMerge merge selControl)).2 c' :=
  step_selectionMerge_sound (simplify_matchWith_sound hM) hexec

theorem stepPre_barrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    (hM : MatchWith σ st sm c) (hexec : exec .barrier c = .next c') :
    MatchWith σ (st.stepPre sm .barrier).1 (st.stepPre sm .barrier).2 c' :=
  step_barrier_sound (simplify_matchWith_sound hM) hexec

theorem stepPre_controlBarrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {scope mem sem : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.controlBarrier scope mem sem) c = .next c') :
    MatchWith σ (st.stepPre sm (.controlBarrier scope mem sem)).1 (st.stepPre sm (.controlBarrier scope mem sem)).2 c' :=
  step_controlBarrier_sound (simplify_matchWith_sound hM) hexec

theorem stepPre_memoryBarrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {mem sem : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.memoryBarrier mem sem) c = .next c') :
    MatchWith σ (st.stepPre sm (.memoryBarrier mem sem)).1 (st.stepPre sm (.memoryBarrier mem sem)).2 c' :=
  step_memoryBarrier_sound (simplify_matchWith_sound hM) hexec

theorem stepPre_return_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    (hM : MatchWith σ st sm c) (hexec : exec .return c = .next c') :
    MatchWith σ (st.stepPre sm .return).1 (st.stepPre sm .return).2 c' :=
  step_return_sound (simplify_matchWith_sound hM) hexec

/-- Path-sensitive step soundness for `OpIAdd`/`OpISub`/`OpIMul`. -/
theorem stepPaths_ibin_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .add ∨ op = .sub ∨ op = .mul)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_ibin_sound hM hty ha hb hwa hwb hop hexec)

theorem stepPaths_ibin_bitwise_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .and ∨ op = .or ∨ op = .xor)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_ibin_bitwise_sound hM hty ha hb hwa hwb hop hexec)

/-- Path-sensitive step soundness for `OpStore`. -/
theorem stepPaths_ibin_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {sg : Bool} {op : IOp} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.int w sg))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hop : op = .add ∨ op = .sub ∨ op = .mul ∨ op = .sdiv ∨ op = .udiv ∨ op = .smod ∨
      op = .umod ∨ op = .and ∨ op = .or ∨ op = .xor ∨ op = .shl ∨ op = .shr)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_ibin_vector_sound hM hty htc ha hb hop hexec)
/-- Step soundness for the componentwise logical operation on vectors
(`.logicalAnd`) through `SymState`. -/
theorem step_logicalAnd_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.logicalAnd ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.logicalAnd ty r a b)).1 (st.step sm (.logicalAnd ty r a b)).2 c' :=
  ⟨symLogicalAnd_vector_sound hM.1 hty htc ha hb hexec, hM.2⟩

/-- The simplified componentwise logical vector step is sound. -/
theorem stepSimp_logicalAnd_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.logicalAnd ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.logicalAnd ty r a b)).1 (st.stepSimp sm (.logicalAnd ty r a b)).2 c' :=
  simplify_matchWith_sound (step_logicalAnd_vector_sound hM hty htc ha hb hexec)

/-- The pre-simplified componentwise logical vector step is sound. -/
theorem stepPre_logicalAnd_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.simplify.regs a = some (.vec xs)) (hb : st.simplify.regs b = some (.vec ys))
    (hexec : exec (.logicalAnd ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.logicalAnd ty r a b)).1 (st.stepPre sm (.logicalAnd ty r a b)).2 c' :=
  step_logicalAnd_vector_sound (simplify_matchWith_sound hM) hty htc ha hb hexec

/-- Path-sensitive componentwise logical vector step soundness. -/
theorem stepPaths_logicalAnd_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.logicalAnd ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.logicalAnd ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_logicalAnd_vector_sound hM hty htc ha hb hexec)

/-- Step soundness for the componentwise logical operation on vectors
(`.logicalOr`) through `SymState`. -/
theorem step_logicalOr_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.logicalOr ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.logicalOr ty r a b)).1 (st.step sm (.logicalOr ty r a b)).2 c' :=
  ⟨symLogicalOr_vector_sound hM.1 hty htc ha hb hexec, hM.2⟩

/-- The simplified componentwise logical vector step is sound. -/
theorem stepSimp_logicalOr_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.logicalOr ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.logicalOr ty r a b)).1 (st.stepSimp sm (.logicalOr ty r a b)).2 c' :=
  simplify_matchWith_sound (step_logicalOr_vector_sound hM hty htc ha hb hexec)

/-- The pre-simplified componentwise logical vector step is sound. -/
theorem stepPre_logicalOr_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.simplify.regs a = some (.vec xs)) (hb : st.simplify.regs b = some (.vec ys))
    (hexec : exec (.logicalOr ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.logicalOr ty r a b)).1 (st.stepPre sm (.logicalOr ty r a b)).2 c' :=
  step_logicalOr_vector_sound (simplify_matchWith_sound hM) hty htc ha hb hexec

/-- Path-sensitive componentwise logical vector step soundness. -/
theorem stepPaths_logicalOr_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.logicalOr ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.logicalOr ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_logicalOr_vector_sound hM hty htc ha hb hexec)

/-- Step soundness for the componentwise logical negation on vectors
through `SymState`. -/
theorem step_logicalNot_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x comp : Id} {n : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (hx : st.regs x = some (.vec xs))
    (hexec : exec (.logicalNot ty r x) c = .next c') :
    MatchWith σ (st.step sm (.logicalNot ty r x)).1 (st.step sm (.logicalNot ty r x)).2 c' :=
  ⟨symLogicalNot_vector_sound hM.1 hty htc hx hexec, hM.2⟩

/-- The simplified componentwise logical vector negation step is sound. -/
theorem stepSimp_logicalNot_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x comp : Id} {n : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (hx : st.regs x = some (.vec xs))
    (hexec : exec (.logicalNot ty r x) c = .next c') :
    MatchWith σ (st.stepSimp sm (.logicalNot ty r x)).1 (st.stepSimp sm (.logicalNot ty r x)).2 c' :=
  simplify_matchWith_sound (step_logicalNot_vector_sound hM hty htc hx hexec)

/-- The pre-simplified componentwise logical vector negation step is sound. -/
theorem stepPre_logicalNot_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x comp : Id} {n : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (hx : st.simplify.regs x = some (.vec xs))
    (hexec : exec (.logicalNot ty r x) c = .next c') :
    MatchWith σ (st.stepPre sm (.logicalNot ty r x)).1 (st.stepPre sm (.logicalNot ty r x)).2 c' :=
  step_logicalNot_vector_sound (simplify_matchWith_sound hM) hty htc hx hexec

/-- Path-sensitive componentwise logical vector negation step soundness. -/
theorem stepPaths_logicalNot_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x comp : Id} {n : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (hx : st.regs x = some (.vec xs))
    (hexec : exec (.logicalNot ty r x) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.logicalNot ty r x) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_logicalNot_vector_sound hM hty htc hx hexec)

/-- Step soundness for `OpAccessChain` through `SymState`. -/
theorem step_accessChain_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r base ix : Id} {sc : StorageClass} {pointee : Id} {w : Nat} {ae e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.pointer sc pointee))
    (hb : st.regs base = some (.ptr sc ae))
    (hi : st.regs ix = some (.int w e))
    (hae : 0 ≤ SymExpr.eval σ ae)
    (hexec : exec (.accessChain ty r base [ix]) c = .next c') :
    MatchWith σ (st.step sm (.accessChain ty r base [ix])).1
      (st.step sm (.accessChain ty r base [ix])).2 c' :=
  ⟨symAccessChain_sound hM.1 hty hb hi hae hexec, hM.2⟩

/-- The simplified `OpAccessChain` step is sound. -/
theorem stepSimp_accessChain_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r base ix : Id} {sc : StorageClass} {pointee : Id} {w : Nat} {ae e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.pointer sc pointee))
    (hb : st.regs base = some (.ptr sc ae))
    (hi : st.regs ix = some (.int w e))
    (hae : 0 ≤ SymExpr.eval σ ae)
    (hexec : exec (.accessChain ty r base [ix]) c = .next c') :
    MatchWith σ (st.stepSimp sm (.accessChain ty r base [ix])).1
      (st.stepSimp sm (.accessChain ty r base [ix])).2 c' :=
  simplify_matchWith_sound (step_accessChain_sound hM hty hb hi hae hexec)

/-- The pre-simplified `OpAccessChain` step is sound. -/
theorem stepPre_accessChain_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r base ix : Id} {sc : StorageClass} {pointee : Id} {w : Nat} {ae e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.pointer sc pointee))
    (hb : st.simplify.regs base = some (.ptr sc ae))
    (hi : st.simplify.regs ix = some (.int w e))
    (hae : 0 ≤ SymExpr.eval σ ae)
    (hexec : exec (.accessChain ty r base [ix]) c = .next c') :
    MatchWith σ (st.stepPre sm (.accessChain ty r base [ix])).1
      (st.stepPre sm (.accessChain ty r base [ix])).2 c' :=
  step_accessChain_sound (simplify_matchWith_sound hM) hty hb hi hae hexec

/-- Path-sensitive `OpAccessChain` step soundness. -/
theorem stepPaths_accessChain_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r base ix : Id} {sc : StorageClass} {pointee : Id} {w : Nat} {ae e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.pointer sc pointee))
    (hb : st.regs base = some (.ptr sc ae))
    (hi : st.regs ix = some (.int w e))
    (hae : 0 ≤ SymExpr.eval σ ae)
    (hexec : exec (.accessChain ty r base [ix]) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.accessChain ty r base [ix]) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_accessChain_sound hM hty hb hi hae hexec)

/-- Step soundness for the componentwise integer comparison on
vectors through `SymState`. -/
theorem step_icmp_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {cmp : ICmp} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.icmp cmp ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.icmp cmp ty r a b)).1 (st.step sm (.icmp cmp ty r a b)).2 c' :=
  ⟨symIcmp_vector_sound hM.1 hty htc ha hb hexec, hM.2⟩

/-- The simplified componentwise integer comparison vector step is sound. -/
theorem stepSimp_icmp_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {cmp : ICmp} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.icmp cmp ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.icmp cmp ty r a b)).1
      (st.stepSimp sm (.icmp cmp ty r a b)).2 c' :=
  simplify_matchWith_sound (step_icmp_vector_sound hM hty htc ha hb hexec)

/-- The pre-simplified componentwise integer comparison vector step is sound. -/
theorem stepPre_icmp_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {cmp : ICmp} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.simplify.regs a = some (.vec xs)) (hb : st.simplify.regs b = some (.vec ys))
    (hexec : exec (.icmp cmp ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.icmp cmp ty r a b)).1
      (st.stepPre sm (.icmp cmp ty r a b)).2 c' :=
  step_icmp_vector_sound (simplify_matchWith_sound hM) hty htc ha hb hexec

/-- Path-sensitive componentwise integer comparison vector step soundness. -/
theorem stepPaths_icmp_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n : Nat} {cmp : ICmp} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.icmp cmp ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.icmp cmp ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_icmp_vector_sound hM hty htc ha hb hexec)
/-- Step soundness for the componentwise float operation on vectors
(`add`) through `SymState`. -/
theorem step_fadd_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .add ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.fbin .add ty r a b)).1 (st.step sm (.fbin .add ty r a b)).2 c' :=
  ⟨symFAdd_vector_sound hM.1 hty htc ha hb hexec, hM.2⟩

/-- The simplified componentwise float vector step is sound. -/
theorem stepSimp_fadd_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .add ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fbin .add ty r a b)).1
      (st.stepSimp sm (.fbin .add ty r a b)).2 c' :=
  simplify_matchWith_sound (step_fadd_vector_sound hM hty htc ha hb hexec)

/-- The pre-simplified componentwise float vector step is sound. -/
theorem stepPre_fadd_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.simplify.regs a = some (.vec xs)) (hb : st.simplify.regs b = some (.vec ys))
    (hexec : exec (.fbin .add ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.fbin .add ty r a b)).1
      (st.stepPre sm (.fbin .add ty r a b)).2 c' :=
  step_fadd_vector_sound (simplify_matchWith_sound hM) hty htc ha hb hexec

/-- Path-sensitive componentwise float vector step soundness. -/
theorem stepPaths_fadd_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .add ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .add ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fadd_vector_sound hM hty htc ha hb hexec)

/-- Step soundness for the componentwise float operation on vectors
(`sub`) through `SymState`. -/
theorem step_fsub_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .sub ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.fbin .sub ty r a b)).1 (st.step sm (.fbin .sub ty r a b)).2 c' :=
  ⟨symFSub_vector_sound hM.1 hty htc ha hb hexec, hM.2⟩

/-- The simplified componentwise float vector step is sound. -/
theorem stepSimp_fsub_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .sub ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fbin .sub ty r a b)).1
      (st.stepSimp sm (.fbin .sub ty r a b)).2 c' :=
  simplify_matchWith_sound (step_fsub_vector_sound hM hty htc ha hb hexec)

/-- The pre-simplified componentwise float vector step is sound. -/
theorem stepPre_fsub_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.simplify.regs a = some (.vec xs)) (hb : st.simplify.regs b = some (.vec ys))
    (hexec : exec (.fbin .sub ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.fbin .sub ty r a b)).1
      (st.stepPre sm (.fbin .sub ty r a b)).2 c' :=
  step_fsub_vector_sound (simplify_matchWith_sound hM) hty htc ha hb hexec

/-- Path-sensitive componentwise float vector step soundness. -/
theorem stepPaths_fsub_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .sub ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .sub ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fsub_vector_sound hM hty htc ha hb hexec)

/-- Step soundness for the componentwise float operation on vectors
(`mul`) through `SymState`. -/
theorem step_fmul_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .mul ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.fbin .mul ty r a b)).1 (st.step sm (.fbin .mul ty r a b)).2 c' :=
  ⟨symFMul_vector_sound hM.1 hty htc ha hb hexec, hM.2⟩

/-- The simplified componentwise float vector step is sound. -/
theorem stepSimp_fmul_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .mul ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fbin .mul ty r a b)).1
      (st.stepSimp sm (.fbin .mul ty r a b)).2 c' :=
  simplify_matchWith_sound (step_fmul_vector_sound hM hty htc ha hb hexec)

/-- The pre-simplified componentwise float vector step is sound. -/
theorem stepPre_fmul_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.simplify.regs a = some (.vec xs)) (hb : st.simplify.regs b = some (.vec ys))
    (hexec : exec (.fbin .mul ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.fbin .mul ty r a b)).1
      (st.stepPre sm (.fbin .mul ty r a b)).2 c' :=
  step_fmul_vector_sound (simplify_matchWith_sound hM) hty htc ha hb hexec

/-- Path-sensitive componentwise float vector step soundness. -/
theorem stepPaths_fmul_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .mul ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .mul ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fmul_vector_sound hM hty htc ha hb hexec)

/-- Step soundness for the componentwise float operation on vectors
(`div`) through `SymState`. -/
theorem step_fdiv_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .div ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.fbin .div ty r a b)).1 (st.step sm (.fbin .div ty r a b)).2 c' :=
  ⟨symFDiv_vector_sound hM.1 hty htc ha hb hexec, hM.2⟩

/-- The simplified componentwise float vector step is sound. -/
theorem stepSimp_fdiv_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .div ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fbin .div ty r a b)).1
      (st.stepSimp sm (.fbin .div ty r a b)).2 c' :=
  simplify_matchWith_sound (step_fdiv_vector_sound hM hty htc ha hb hexec)

/-- The pre-simplified componentwise float vector step is sound. -/
theorem stepPre_fdiv_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.simplify.regs a = some (.vec xs)) (hb : st.simplify.regs b = some (.vec ys))
    (hexec : exec (.fbin .div ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.fbin .div ty r a b)).1
      (st.stepPre sm (.fbin .div ty r a b)).2 c' :=
  step_fdiv_vector_sound (simplify_matchWith_sound hM) hty htc ha hb hexec

/-- Path-sensitive componentwise float vector step soundness. -/
theorem stepPaths_fdiv_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b comp : Id} {n w : Nat} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.fbin .div ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .div ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fdiv_vector_sound hM hty htc ha hb hexec)



theorem stepPaths_ibin_divmod_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .sdiv ∨ op = .udiv ∨ op = .smod ∨ op = .umod)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_ibin_divmod_sound hM hty ha hb hwa hwb hop hexec)

theorem stepPaths_ibin_shl_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .shl)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_ibin_shl_sound hM hty ha hb hwa hwb hop hexec)

theorem stepPaths_ibin_shr_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {op : IOp} {ty r a b w : Nat} {sg : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sg))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hop : op = .shr)
    (hexec : exec (.ibin op ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ibin op ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_ibin_shr_sound hM hty ha hb hwa hwb hop hexec)

theorem stepPaths_icmp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cmp : ICmp} {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.icmp cmp ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.icmp cmp ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_icmp_sound hM hty ha hb hwa hwb hexec)

theorem stepPaths_store_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {p v : Id} {sc : StorageClass} {ae : SymExpr} {vv : SymVal}
    (hM : MatchWith σ st sm c)
    (hp : st.regs p = some (.ptr sc ae))
    (hv : st.regs v = some vv)
    (hexec : exec (.store p v) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.store p v) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_store_sound hM hp hv hexec)

/-- Path-sensitive step soundness for `OpBarrier`. -/
theorem stepPaths_barrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    (hM : MatchWith σ st sm c) (hexec : exec .barrier c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm .barrier → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_barrier_sound hM hexec)

/-- Path-sensitive step soundness for `OpControlBarrier`. -/
theorem stepPaths_controlBarrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {scope mem sem : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.controlBarrier scope mem sem) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.controlBarrier scope mem sem) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_controlBarrier_sound hM hexec)

/-- Path-sensitive step soundness for `OpMemoryBarrier`. -/
theorem stepPaths_memoryBarrier_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {mem sem : Id}
    (hM : MatchWith σ st sm c) (hexec : exec (.memoryBarrier mem sem) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.memoryBarrier mem sem) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_memoryBarrier_sound hM hexec)

/-- Path-sensitive step soundness for `OpReturn`. -/
theorem stepPaths_return_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    (hM : MatchWith σ st sm c) (hexec : exec .return c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm .return → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_return_sound hM hexec)

/-- Path-sensitive step soundness for `OpFAdd`. -/
theorem stepPaths_fadd_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .add ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .add ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fadd_sound hM hty ha hb hwa hwb hexec)

/-- Path-sensitive step soundness for `OpFSub`. -/
theorem stepPaths_fsub_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .sub ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .sub ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fsub_sound hM hty ha hb hwa hwb hexec)

/-- Path-sensitive step soundness for `OpFMul`. -/
theorem stepPaths_fmul_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .mul ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .mul ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fmul_sound hM hty ha hb hwa hwb hexec)

/-- Path-sensitive step soundness for `OpFDiv`. -/
theorem stepPaths_fdiv_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fbin .div ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fbin .div ty r a b) → Holds σ st'.path →
      MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fdiv_sound hM hty ha hb hwa hwb hexec)

/-- Step soundness for `OpUDot` through `SymState`. -/
theorem step_udot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {packed : Bool} {w : Nat} {sgr : Bool} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgr))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.udot ty r a b packed) c = .next c') :
    MatchWith σ (st.step sm (.udot ty r a b packed)).1 (st.step sm (.udot ty r a b packed)).2 c' :=
  ⟨symUDot_sound hM.1 hty ha hb hexec, hM.2⟩

/-- The simplified `OpUDot` step is sound. -/
theorem stepSimp_udot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {packed : Bool} {w : Nat} {sgr : Bool} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgr))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.udot ty r a b packed) c = .next c') :
    MatchWith σ (st.stepSimp sm (.udot ty r a b packed)).1 (st.stepSimp sm (.udot ty r a b packed)).2 c' :=
  simplify_matchWith_sound (step_udot_sound hM hty ha hb hexec)

/-- The pre-simplified `OpUDot` step is sound. -/
theorem stepPre_udot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {packed : Bool} {w : Nat} {sgr : Bool} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgr))
    (ha : st.simplify.regs a = some (.vec xs)) (hb : st.simplify.regs b = some (.vec ys))
    (hexec : exec (.udot ty r a b packed) c = .next c') :
    MatchWith σ (st.stepPre sm (.udot ty r a b packed)).1 (st.stepPre sm (.udot ty r a b packed)).2 c' :=
  step_udot_sound (simplify_matchWith_sound hM) hty ha hb hexec

/-- Path-sensitive `OpUDot` step soundness. -/
theorem stepPaths_udot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {packed : Bool} {w : Nat} {sgr : Bool} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgr))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.udot ty r a b packed) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.udot ty r a b packed) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_udot_sound hM hty ha hb hexec)

/-- Step soundness for `OpSDot` through `SymState`. -/
theorem step_sdot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {packed : Bool} {w : Nat} {sgr : Bool} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgr))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.sdot ty r a b packed) c = .next c') :
    MatchWith σ (st.step sm (.sdot ty r a b packed)).1 (st.step sm (.sdot ty r a b packed)).2 c' :=
  ⟨symSDot_sound hM.1 hty ha hb hexec, hM.2⟩

/-- The simplified `OpSDot` step is sound. -/
theorem stepSimp_sdot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {packed : Bool} {w : Nat} {sgr : Bool} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgr))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.sdot ty r a b packed) c = .next c') :
    MatchWith σ (st.stepSimp sm (.sdot ty r a b packed)).1 (st.stepSimp sm (.sdot ty r a b packed)).2 c' :=
  simplify_matchWith_sound (step_sdot_sound hM hty ha hb hexec)

/-- The pre-simplified `OpSDot` step is sound. -/
theorem stepPre_sdot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {packed : Bool} {w : Nat} {sgr : Bool} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgr))
    (ha : st.simplify.regs a = some (.vec xs)) (hb : st.simplify.regs b = some (.vec ys))
    (hexec : exec (.sdot ty r a b packed) c = .next c') :
    MatchWith σ (st.stepPre sm (.sdot ty r a b packed)).1 (st.stepPre sm (.sdot ty r a b packed)).2 c' :=
  step_sdot_sound (simplify_matchWith_sound hM) hty ha hb hexec

/-- Path-sensitive `OpSDot` step soundness. -/
theorem stepPaths_sdot_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {packed : Bool} {w : Nat} {sgr : Bool} {xs ys : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgr))
    (ha : st.regs a = some (.vec xs)) (hb : st.regs b = some (.vec ys))
    (hexec : exec (.sdot ty r a b packed) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.sdot ty r a b packed) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_sdot_sound hM hty ha hb hexec)


/-- Path-sensitive `OpExtInst` step soundness. -/
theorem stepPaths_fext_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r set arg : Id} {inst w wa : Nat} {ea : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs arg = some (.float wa ea))
    (hwa : wa = w)
    (hinst : inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1)
    (hexec : exec (.extInst ty r set inst arg) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.extInst ty r set inst arg) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fext_sound hM hty ha hwa hinst hexec)

/-- Path-sensitive `OpExtInst` `Clamp` step soundness. -/
theorem stepPaths_fclamp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x lo hi : Id} {w w1 w2 w3 : Nat} {e1 e2 e3 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (hx : st.regs x = some (.float w1 e1)) (hw1 : w1 = w)
    (hlo : st.regs lo = some (.float w2 e2)) (hw2 : w2 = w)
    (hhi : st.regs hi = some (.float w3 e3)) (hw3 : w3 = w)
    (hexec : exec (.fclamp ty r x lo hi) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fclamp ty r x lo hi) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fclamp_sound hM hty hx hw1 hlo hw2 hhi hw3 hexec)

/-- Step soundness for `.fconvert ty r a wd` through `SymState`. -/
theorem step_fconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.regs a = some (.float ws e))
    (hexec : exec (.fconvert ty r a wd) c = .next c') :
    MatchWith σ (st.step sm (.fconvert ty r a wd)).1 (st.step sm (.fconvert ty r a wd)).2 c' :=
  ⟨symFConvert_sound hM.1 hty ha hexec, hM.2⟩

/-- The simplified `.fconvert ty r a wd` step is sound. -/
theorem stepSimp_fconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.regs a = some (.float ws e))
    (hexec : exec (.fconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fconvert ty r a wd)).1 (st.stepSimp sm (.fconvert ty r a wd)).2 c' :=
  simplify_matchWith_sound (step_fconvert_sound hM hty ha hexec)

/-- The pre-simplified `.fconvert ty r a wd` step is sound. -/
theorem stepPre_fconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.simplify.regs a = some (.float ws e))
    (hexec : exec (.fconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepPre sm (.fconvert ty r a wd)).1 (st.stepPre sm (.fconvert ty r a wd)).2 c' :=
  step_fconvert_sound (simplify_matchWith_sound hM) hty ha hexec

/-- Path-sensitive `.fconvert ty r a wd` step soundness. -/
theorem stepPaths_fconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.regs a = some (.float ws e))
    (hexec : exec (.fconvert ty r a wd) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fconvert ty r a wd) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fconvert_sound hM hty ha hexec)

/-- Step soundness for `.fconvert ty r a wd` on vectors through `SymState`. -/
theorem step_fconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.fconvert ty r a wd) c = .next c') :
    MatchWith σ (st.step sm (.fconvert ty r a wd)).1 (st.step sm (.fconvert ty r a wd)).2 c' :=
  ⟨symFConvert_vector_sound hM.1 hty htc ha hexec, hM.2⟩

/-- The simplified `.fconvert ty r a wd` vector step is sound. -/
theorem stepSimp_fconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.fconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fconvert ty r a wd)).1 (st.stepSimp sm (.fconvert ty r a wd)).2 c' :=
  simplify_matchWith_sound (step_fconvert_vector_sound hM hty htc ha hexec)

/-- The pre-simplified `.fconvert ty r a wd` vector step is sound. -/
theorem stepPre_fconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.simplify.regs a = some (.vec xs))
    (hexec : exec (.fconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepPre sm (.fconvert ty r a wd)).1 (st.stepPre sm (.fconvert ty r a wd)).2 c' :=
  step_fconvert_vector_sound (simplify_matchWith_sound hM) hty htc ha hexec

/-- Path-sensitive `.fconvert ty r a wd` vector step soundness. -/
theorem stepPaths_fconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.fconvert ty r a wd) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fconvert ty r a wd) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fconvert_vector_sound hM hty htc ha hexec)

/-- Step soundness for `.ufconvert ty r a wd` through `SymState`. -/
theorem step_ufconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.regs a = some (.int ws e))
    (hexec : exec (.ufconvert ty r a wd) c = .next c') :
    MatchWith σ (st.step sm (.ufconvert ty r a wd)).1 (st.step sm (.ufconvert ty r a wd)).2 c' :=
  ⟨symUFConvert_sound hM.1 hty ha hexec, hM.2⟩

/-- The simplified `.ufconvert ty r a wd` step is sound. -/
theorem stepSimp_ufconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.regs a = some (.int ws e))
    (hexec : exec (.ufconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepSimp sm (.ufconvert ty r a wd)).1 (st.stepSimp sm (.ufconvert ty r a wd)).2 c' :=
  simplify_matchWith_sound (step_ufconvert_sound hM hty ha hexec)

/-- The pre-simplified `.ufconvert ty r a wd` step is sound. -/
theorem stepPre_ufconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.simplify.regs a = some (.int ws e))
    (hexec : exec (.ufconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepPre sm (.ufconvert ty r a wd)).1 (st.stepPre sm (.ufconvert ty r a wd)).2 c' :=
  step_ufconvert_sound (simplify_matchWith_sound hM) hty ha hexec

/-- Path-sensitive `.ufconvert ty r a wd` step soundness. -/
theorem stepPaths_ufconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.regs a = some (.int ws e))
    (hexec : exec (.ufconvert ty r a wd) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ufconvert ty r a wd) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_ufconvert_sound hM hty ha hexec)

/-- Step soundness for `.ufconvert ty r a wd` on vectors through `SymState`. -/
theorem step_ufconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.ufconvert ty r a wd) c = .next c') :
    MatchWith σ (st.step sm (.ufconvert ty r a wd)).1 (st.step sm (.ufconvert ty r a wd)).2 c' :=
  ⟨symUFConvert_vector_sound hM.1 hty htc ha hexec, hM.2⟩

/-- The simplified `.ufconvert ty r a wd` vector step is sound. -/
theorem stepSimp_ufconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.ufconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepSimp sm (.ufconvert ty r a wd)).1 (st.stepSimp sm (.ufconvert ty r a wd)).2 c' :=
  simplify_matchWith_sound (step_ufconvert_vector_sound hM hty htc ha hexec)

/-- The pre-simplified `.ufconvert ty r a wd` vector step is sound. -/
theorem stepPre_ufconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.simplify.regs a = some (.vec xs))
    (hexec : exec (.ufconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepPre sm (.ufconvert ty r a wd)).1 (st.stepPre sm (.ufconvert ty r a wd)).2 c' :=
  step_ufconvert_vector_sound (simplify_matchWith_sound hM) hty htc ha hexec

/-- Path-sensitive `.ufconvert ty r a wd` vector step soundness. -/
theorem stepPaths_ufconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.ufconvert ty r a wd) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ufconvert ty r a wd) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_ufconvert_vector_sound hM hty htc ha hexec)

/-- Step soundness for `.sfconvert ty r a wd` through `SymState`. -/
theorem step_sfconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.regs a = some (.int ws e))
    (hexec : exec (.sfconvert ty r a wd) c = .next c') :
    MatchWith σ (st.step sm (.sfconvert ty r a wd)).1 (st.step sm (.sfconvert ty r a wd)).2 c' :=
  ⟨symSFConvert_sound hM.1 hty ha hexec, hM.2⟩

/-- The simplified `.sfconvert ty r a wd` step is sound. -/
theorem stepSimp_sfconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.regs a = some (.int ws e))
    (hexec : exec (.sfconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepSimp sm (.sfconvert ty r a wd)).1 (st.stepSimp sm (.sfconvert ty r a wd)).2 c' :=
  simplify_matchWith_sound (step_sfconvert_sound hM hty ha hexec)

/-- The pre-simplified `.sfconvert ty r a wd` step is sound. -/
theorem stepPre_sfconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.simplify.regs a = some (.int ws e))
    (hexec : exec (.sfconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepPre sm (.sfconvert ty r a wd)).1 (st.stepPre sm (.sfconvert ty r a wd)).2 c' :=
  step_sfconvert_sound (simplify_matchWith_sound hM) hty ha hexec

/-- Path-sensitive `.sfconvert ty r a wd` step soundness. -/
theorem stepPaths_sfconvert_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {wd ws : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float wd))
    (ha : st.regs a = some (.int ws e))
    (hexec : exec (.sfconvert ty r a wd) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.sfconvert ty r a wd) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_sfconvert_sound hM hty ha hexec)

/-- Step soundness for `.sfconvert ty r a wd` on vectors through `SymState`. -/
theorem step_sfconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.sfconvert ty r a wd) c = .next c') :
    MatchWith σ (st.step sm (.sfconvert ty r a wd)).1 (st.step sm (.sfconvert ty r a wd)).2 c' :=
  ⟨symSFConvert_vector_sound hM.1 hty htc ha hexec, hM.2⟩

/-- The simplified `.sfconvert ty r a wd` vector step is sound. -/
theorem stepSimp_sfconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.sfconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepSimp sm (.sfconvert ty r a wd)).1 (st.stepSimp sm (.sfconvert ty r a wd)).2 c' :=
  simplify_matchWith_sound (step_sfconvert_vector_sound hM hty htc ha hexec)

/-- The pre-simplified `.sfconvert ty r a wd` vector step is sound. -/
theorem stepPre_sfconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.simplify.regs a = some (.vec xs))
    (hexec : exec (.sfconvert ty r a wd) c = .next c') :
    MatchWith σ (st.stepPre sm (.sfconvert ty r a wd)).1 (st.stepPre sm (.sfconvert ty r a wd)).2 c' :=
  step_sfconvert_vector_sound (simplify_matchWith_sound hM) hty htc ha hexec

/-- Path-sensitive `.sfconvert ty r a wd` vector step soundness. -/
theorem stepPaths_sfconvert_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.sfconvert ty r a wd) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.sfconvert ty r a wd) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_sfconvert_vector_sound hM hty htc ha hexec)

/-- Step soundness for `.fcmp cmp ty r a b` through `SymState`. -/
theorem step_fcmp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cmp : FCmp} {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fcmp cmp ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.fcmp cmp ty r a b)).1 (st.step sm (.fcmp cmp ty r a b)).2 c' :=
  ⟨symFCmp_sound hM.1 hty ha hb hwa hwb hexec, hM.2⟩

/-- The simplified `.fcmp cmp ty r a b` step is sound. -/
theorem stepSimp_fcmp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cmp : FCmp} {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fcmp cmp ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fcmp cmp ty r a b)).1 (st.stepSimp sm (.fcmp cmp ty r a b)).2 c' :=
  simplify_matchWith_sound (step_fcmp_sound hM hty ha hb hwa hwb hexec)

/-- The pre-simplified `.fcmp cmp ty r a b` step is sound. -/
theorem stepPre_fcmp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cmp : FCmp} {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.simplify.regs a = some (.float wa ea))
    (hb : st.simplify.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fcmp cmp ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.fcmp cmp ty r a b)).1 (st.stepPre sm (.fcmp cmp ty r a b)).2 c' :=
  step_fcmp_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hexec

/-- Path-sensitive `.fcmp cmp ty r a b` step soundness. -/
theorem stepPaths_fcmp_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {cmp : FCmp} {ty r a b w : Nat} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some .bool)
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.fcmp cmp ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fcmp cmp ty r a b) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fcmp_sound hM hty ha hb hwa hwb hexec)

/-- Step soundness for `.fneg ty r a` through `SymState`. -/
theorem step_fneg_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float w e))
    (hexec : exec (.fneg ty r a) c = .next c') :
    MatchWith σ (st.step sm (.fneg ty r a)).1 (st.step sm (.fneg ty r a)).2 c' :=
  ⟨symFNeg_sound hM.1 hty ha hexec, hM.2⟩

/-- The simplified `.fneg ty r a` step is sound. -/
theorem stepSimp_fneg_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float w e))
    (hexec : exec (.fneg ty r a) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fneg ty r a)).1 (st.stepSimp sm (.fneg ty r a)).2 c' :=
  simplify_matchWith_sound (step_fneg_sound hM hty ha hexec)

/-- The pre-simplified `.fneg ty r a` step is sound. -/
theorem stepPre_fneg_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.simplify.regs a = some (.float w e))
    (hexec : exec (.fneg ty r a) c = .next c') :
    MatchWith σ (st.stepPre sm (.fneg ty r a)).1 (st.stepPre sm (.fneg ty r a)).2 c' :=
  step_fneg_sound (simplify_matchWith_sound hM) hty ha hexec

/-- Path-sensitive `.fneg ty r a` step soundness. -/
theorem stepPaths_fneg_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a : Id} {w : Nat} {e : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float w e))
    (hexec : exec (.fneg ty r a) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fneg ty r a) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fneg_sound hM hty ha hexec)

/-- Step soundness for `.fext2 inst ty r a b` through `SymState`. -/
theorem step_fext2_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {inst : Nat} {w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hinst : inst = 40 ∨ inst = 26)
    (hexec : exec (.fext2 inst ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.fext2 inst ty r a b)).1 (st.step sm (.fext2 inst ty r a b)).2 c' :=
  ⟨symFext2_sound hM.1 hty ha hb hwa hwb hinst hexec, hM.2⟩

/-- The simplified `.fext2 inst ty r a b` step is sound. -/
theorem stepSimp_fext2_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {inst : Nat} {w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hinst : inst = 40 ∨ inst = 26)
    (hexec : exec (.fext2 inst ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fext2 inst ty r a b)).1 (st.stepSimp sm (.fext2 inst ty r a b)).2 c' :=
  simplify_matchWith_sound (step_fext2_sound hM hty ha hb hwa hwb hinst hexec)

/-- The pre-simplified `.fext2 inst ty r a b` step is sound. -/
theorem stepPre_fext2_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {inst : Nat} {w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.simplify.regs a = some (.float wa ea)) (hb : st.simplify.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hinst : inst = 40 ∨ inst = 26)
    (hexec : exec (.fext2 inst ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.fext2 inst ty r a b)).1 (st.stepPre sm (.fext2 inst ty r a b)).2 c' :=
  step_fext2_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hinst hexec

/-- Path-sensitive `.fext2 inst ty r a b` step soundness. -/
theorem stepPaths_fext2_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {inst : Nat} {w wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (ha : st.regs a = some (.float wa ea)) (hb : st.regs b = some (.float wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hinst : inst = 40 ∨ inst = 26)
    (hexec : exec (.fext2 inst ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fext2 inst ty r a b) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fext2_sound hM hty ha hb hwa hwb hinst hexec)

/-- Step soundness for `.allAny isAll ty r a` through `SymState`. -/
theorem step_allAny_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {isAll : Bool} {n : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.allAny isAll ty r a) c = .next c') :
    MatchWith σ (st.step sm (.allAny isAll ty r a)).1 (st.step sm (.allAny isAll ty r a)).2 c' :=
  ⟨symAllAny_sound hM.1 hty htc ha hexec, hM.2⟩

/-- The simplified `.allAny isAll ty r a` step is sound. -/
theorem stepSimp_allAny_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {isAll : Bool} {n : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.allAny isAll ty r a) c = .next c') :
    MatchWith σ (st.stepSimp sm (.allAny isAll ty r a)).1 (st.stepSimp sm (.allAny isAll ty r a)).2 c' :=
  simplify_matchWith_sound (step_allAny_sound hM hty htc ha hexec)

/-- The pre-simplified `.allAny isAll ty r a` step is sound. -/
theorem stepPre_allAny_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {isAll : Bool} {n : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.simplify.regs a = some (.vec xs))
    (hexec : exec (.allAny isAll ty r a) c = .next c') :
    MatchWith σ (st.stepPre sm (.allAny isAll ty r a)).1 (st.stepPre sm (.allAny isAll ty r a)).2 c' :=
  step_allAny_sound (simplify_matchWith_sound hM) hty htc ha hexec

/-- Path-sensitive `.allAny isAll ty r a` step soundness. -/
theorem stepPaths_allAny_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a comp : Id} {isAll : Bool} {n : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : st.regs a = some (.vec xs))
    (hexec : exec (.allAny isAll ty r a) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.allAny isAll ty r a) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_allAny_sound hM hty htc ha hexec)

/-- Step soundness for `.ffma ty r x y z` through `SymState`. -/
theorem step_ffma_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x y z : Id} {w w1 w2 w3 : Nat} {e1 e2 e3 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (hx : st.regs x = some (.float w1 e1)) (hw1 : w1 = w)
    (hy : st.regs y = some (.float w2 e2)) (hw2 : w2 = w)
    (hz2 : st.regs z = some (.float w3 e3)) (hw3 : w3 = w)
    (hexec : exec (.ffma ty r x y z) c = .next c') :
    MatchWith σ (st.step sm (.ffma ty r x y z)).1 (st.step sm (.ffma ty r x y z)).2 c' :=
  ⟨symFFma_sound hM.1 hty hx hw1 hy hw2 hz2 hw3 hexec, hM.2⟩

/-- The simplified `.ffma ty r x y z` step is sound. -/
theorem stepSimp_ffma_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x y z : Id} {w w1 w2 w3 : Nat} {e1 e2 e3 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (hx : st.regs x = some (.float w1 e1)) (hw1 : w1 = w)
    (hy : st.regs y = some (.float w2 e2)) (hw2 : w2 = w)
    (hz2 : st.regs z = some (.float w3 e3)) (hw3 : w3 = w)
    (hexec : exec (.ffma ty r x y z) c = .next c') :
    MatchWith σ (st.stepSimp sm (.ffma ty r x y z)).1 (st.stepSimp sm (.ffma ty r x y z)).2 c' :=
  simplify_matchWith_sound (step_ffma_sound hM hty hx hw1 hy hw2 hz2 hw3 hexec)

/-- The pre-simplified `.ffma ty r x y z` step is sound. -/
theorem stepPre_ffma_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x y z : Id} {w w1 w2 w3 : Nat} {e1 e2 e3 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (hx : st.simplify.regs x = some (.float w1 e1)) (hw1 : w1 = w)
    (hy : st.simplify.regs y = some (.float w2 e2)) (hw2 : w2 = w)
    (hz2 : st.simplify.regs z = some (.float w3 e3)) (hw3 : w3 = w)
    (hexec : exec (.ffma ty r x y z) c = .next c') :
    MatchWith σ (st.stepPre sm (.ffma ty r x y z)).1 (st.stepPre sm (.ffma ty r x y z)).2 c' :=
  step_ffma_sound (simplify_matchWith_sound hM) hty hx hw1 hy hw2 hz2 hw3 hexec

/-- Path-sensitive `.ffma ty r x y z` step soundness. -/
theorem stepPaths_ffma_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x y z : Id} {w w1 w2 w3 : Nat} {e1 e2 e3 : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.float w))
    (hx : st.regs x = some (.float w1 e1)) (hw1 : w1 = w)
    (hy : st.regs y = some (.float w2 e2)) (hw2 : w2 = w)
    (hz2 : st.regs z = some (.float w3 e3)) (hw3 : w3 = w)
    (hexec : exec (.ffma ty r x y z) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.ffma ty r x y z) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_ffma_sound hM hty hx hw1 hy hw2 hz2 hw3 hexec)

/-- Step soundness for `.iumin ty r a b` through `SymState`. -/
theorem step_iumin_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {w : Nat} {sgn : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgn))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.iumin ty r a b) c = .next c') :
    MatchWith σ (st.step sm (.iumin ty r a b)).1 (st.step sm (.iumin ty r a b)).2 c' :=
  ⟨symIUmin_sound hM.1 hty ha hb hwa hwb hexec, hM.2⟩

/-- The simplified `.iumin ty r a b` step is sound. -/
theorem stepSimp_iumin_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {w : Nat} {sgn : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgn))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.iumin ty r a b) c = .next c') :
    MatchWith σ (st.stepSimp sm (.iumin ty r a b)).1 (st.stepSimp sm (.iumin ty r a b)).2 c' :=
  simplify_matchWith_sound (step_iumin_sound hM hty ha hb hwa hwb hexec)

/-- The pre-simplified `.iumin ty r a b` step is sound. -/
theorem stepPre_iumin_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {w : Nat} {sgn : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgn))
    (ha : st.simplify.regs a = some (.int wa ea)) (hb : st.simplify.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.iumin ty r a b) c = .next c') :
    MatchWith σ (st.stepPre sm (.iumin ty r a b)).1 (st.stepPre sm (.iumin ty r a b)).2 c' :=
  step_iumin_sound (simplify_matchWith_sound hM) hty ha hb hwa hwb hexec

/-- Path-sensitive `.iumin ty r a b` step soundness. -/
theorem stepPaths_iumin_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r a b : Id} {w : Nat} {sgn : Bool} {wa wb : Nat} {ea eb : SymExpr}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.int w sgn))
    (ha : st.regs a = some (.int wa ea)) (hb : st.regs b = some (.int wb eb))
    (hwa : wa = w) (hwb : wb = w)
    (hexec : exec (.iumin ty r a b) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.iumin ty r a b) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_iumin_sound hM hty ha hb hwa hwb hexec)

/-- Step soundness for `.extInst ty r set inst arg` vector through `SymState`. -/
theorem step_fext_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r set arg comp : Id} {inst n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (hinst : inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1)
    (ha : st.regs arg = some (.vec xs))
    (hexec : exec (.extInst ty r set inst arg) c = .next c') :
    MatchWith σ (st.step sm (.extInst ty r set inst arg)).1 (st.step sm (.extInst ty r set inst arg)).2 c' :=
  ⟨symFExt_vector_sound hM.1 hty htc hinst ha hexec, hM.2⟩

/-- The simplified `.extInst ty r set inst arg` vector step is sound. -/
theorem stepSimp_fext_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r set arg comp : Id} {inst n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (hinst : inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1)
    (ha : st.regs arg = some (.vec xs))
    (hexec : exec (.extInst ty r set inst arg) c = .next c') :
    MatchWith σ (st.stepSimp sm (.extInst ty r set inst arg)).1 (st.stepSimp sm (.extInst ty r set inst arg)).2 c' :=
  simplify_matchWith_sound (step_fext_vector_sound hM hty htc hinst ha hexec)

/-- The pre-simplified `.extInst ty r set inst arg` vector step is sound. -/
theorem stepPre_fext_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r set arg comp : Id} {inst n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (hinst : inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1)
    (ha : st.simplify.regs arg = some (.vec xs))
    (hexec : exec (.extInst ty r set inst arg) c = .next c') :
    MatchWith σ (st.stepPre sm (.extInst ty r set inst arg)).1 (st.stepPre sm (.extInst ty r set inst arg)).2 c' :=
  step_fext_vector_sound (simplify_matchWith_sound hM) hty htc hinst ha hexec

/-- Path-sensitive `.extInst ty r set inst arg` vector step soundness. -/
theorem stepPaths_fext_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r set arg comp : Id} {inst n wd : Nat} {xs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (hinst : inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1)
    (ha : st.regs arg = some (.vec xs))
    (hexec : exec (.extInst ty r set inst arg) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.extInst ty r set inst arg) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fext_vector_sound hM hty htc hinst ha hexec)

/-- Step soundness for `.fclamp ty r x lo hi` vector through `SymState`. -/
theorem step_fclamp_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x lo hi comp : Id} {n wd : Nat} {xs ys zs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (hx : st.regs x = some (.vec xs)) (hlo : st.regs lo = some (.vec ys))
    (hhi : st.regs hi = some (.vec zs))
    (hexec : exec (.fclamp ty r x lo hi) c = .next c') :
    MatchWith σ (st.step sm (.fclamp ty r x lo hi)).1 (st.step sm (.fclamp ty r x lo hi)).2 c' :=
  ⟨symFClamp_vector_sound hM.1 hty htc hx hlo hhi hexec, hM.2⟩

/-- The simplified `.fclamp ty r x lo hi` vector step is sound. -/
theorem stepSimp_fclamp_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x lo hi comp : Id} {n wd : Nat} {xs ys zs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (hx : st.regs x = some (.vec xs)) (hlo : st.regs lo = some (.vec ys))
    (hhi : st.regs hi = some (.vec zs))
    (hexec : exec (.fclamp ty r x lo hi) c = .next c') :
    MatchWith σ (st.stepSimp sm (.fclamp ty r x lo hi)).1 (st.stepSimp sm (.fclamp ty r x lo hi)).2 c' :=
  simplify_matchWith_sound (step_fclamp_vector_sound hM hty htc hx hlo hhi hexec)

/-- The pre-simplified `.fclamp ty r x lo hi` vector step is sound. -/
theorem stepPre_fclamp_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x lo hi comp : Id} {n wd : Nat} {xs ys zs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (hx : st.simplify.regs x = some (.vec xs)) (hlo : st.simplify.regs lo = some (.vec ys))
    (hhi : st.simplify.regs hi = some (.vec zs))
    (hexec : exec (.fclamp ty r x lo hi) c = .next c') :
    MatchWith σ (st.stepPre sm (.fclamp ty r x lo hi)).1 (st.stepPre sm (.fclamp ty r x lo hi)).2 c' :=
  step_fclamp_vector_sound (simplify_matchWith_sound hM) hty htc hx hlo hhi hexec

/-- Path-sensitive `.fclamp ty r x lo hi` vector step soundness. -/
theorem stepPaths_fclamp_vector_sound {σ : Nat → Int} {st : SymState} {sm : SMem} {c c' : Config}
    {ty r x lo hi comp : Id} {n wd : Nat} {xs ys zs : List SymVal}
    (hM : MatchWith σ st sm c)
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float wd))
    (hx : st.regs x = some (.vec xs)) (hlo : st.regs lo = some (.vec ys))
    (hhi : st.regs hi = some (.vec zs))
    (hexec : exec (.fclamp ty r x lo hi) c = .next c') :
    ∀ st' sm', (st', sm') ∈ st.stepPaths sm (.fclamp ty r x lo hi) →
      Holds σ st'.path → MatchWith σ st' sm' c' :=
  stepPaths_sound_of_step (by intro ty r p h; cases h)
    (step_fclamp_vector_sound hM hty htc hx hlo hhi hexec)











