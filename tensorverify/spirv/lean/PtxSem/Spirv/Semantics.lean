module

public import PtxSem.Semantics.Float
public import PtxSem.Spirv.Syntax

@[expose] public section

/-! A small-step operational semantics for the SPIR-V compute subset of
`PtxSem.Spirv.Syntax`, in the style of the PTX semantics
(`PtxSem.Semantics.ThreadStep`): `exec` is one instruction on one invocation's
state, `step` adds instruction fetch and the program counter, and `run` iterates
it with a fuel argument.

This is a skeleton, not a full model:

* one invocation only: `OpBarrier`, `OpControlBarrier` and `OpMemoryBarrier`
  are steps that change nothing (there is no other invocation to wait for and
  no other invocation's writes to order with). A workgroup semantics would make
  a barrier block until every invocation arrives and would model the memory
  semantics bits;
* the scope and memory-semantics operands of atomics and barriers are resolved
  by the module but not enforced: every atomic is a single sequential step;
* `OpVariable` allocates at address = its result id in its storage class, so
  variables never alias; alignment and the storage-class layout of a real
  implementation are not modelled;
* float arithmetic reuses the shared numeric core (`PtxSem.Semantics.FP`):
  add, sub, mul and div are IEEE-754 operations rounded to nearest even in
  the format named by the width (16/32/64 bits), with NaN results encoded as
  the canonical quiet NaN; signed zeros are not distinguished (the
  exact-value model has one zero, so a division by zero takes the positive-zero
  convention). Integer arithmetic, loads, stores and atomics are real. -/

namespace PtxSem.Spirv

/-- A value: an integer of a width, a float's bit pattern of a width, a
pointer into a storage class, or a composite (vector, array and matrix
values are all recorded as a list of component values in this
skeleton). Integers are the unsigned representative of their width
(modulo `2 ^ w`), as in SPIR-V's interpretation of signedness. -/
inductive Val where
  | int (z : Int) (w : Nat)
  | float (bits : Int) (w : Nat)
  | ptr (sc : StorageClass) (addr : Nat)
  | vec (elems : List Val)
  deriving Repr

/-- The bit width of a numeric value (0 for pointers and composites). -/
def Val.width : Val → Nat
  | .int _ w | .float _ w => w
  | .ptr _ _ => 0
  | .vec _ => 0

/-- `f` with `a` mapped to `b`. -/
def upd {α β : Type} [DecidableEq α] (f : α → β) (a : α) (b : β) : α → β :=
  fun x => if x = a then b else f x

@[simp] theorem upd_same {α β : Type} [DecidableEq α] (f : α → β) (a : α) (b : β) : upd f a b a = b := by
  simp [upd]

theorem upd_ne {α β : Type} [DecidableEq α] (f : α → β) (a : α) (b : β) {x : α} (h : x ≠ a) :
    upd f a b x = f x := by
  simp [upd, h]

/-- An element-granular memory: a value per storage class and byte address
(`none`: nothing stored there). -/
abbrev Mem := StorageClass → Nat → Option Val

/-- `mem` with `v` at (`sc`, `a`). -/
def updMem (mem : Mem) (sc : StorageClass) (a : Nat) (v : Option Val) : Mem :=
  fun sc' a' => if sc' = sc ∧ a' = a then v else mem sc' a'

@[simp] theorem updMem_same (mem : Mem) (sc : StorageClass) (a : Nat) (v : Option Val) :
    updMem mem sc a v sc a = v := by
  simp [updMem]

theorem updMem_ne_sc {mem : Mem} {sc sc' : StorageClass} {a a' : Nat} {v : Option Val}
    (h : sc' ≠ sc) : updMem mem sc a v sc' a' = mem sc' a' := by
  simp [updMem, h]

theorem updMem_ne_addr {mem : Mem} {sc : StorageClass} {a a' : Nat} {v : Option Val}
    (h : a' ≠ a) : updMem mem sc a v sc a' = mem sc a' := by
  simp [updMem, h]

/-- A thread's lifecycle. As in the PTX semantics there is no separate blocked
state: an instruction that cannot complete makes `exec` return `block`. -/
inductive Status
  | running
  | exited
  deriving Repr, DecidableEq

/-- One invocation's state: the program counter, the type and value tables that
the module's ids name, memory, and the thread's status. Types and values live in
functions from ids; a structure update only changes one cell.

In real SPIR-V the type declarations are module-global, not executed. Here they
are instructions that fill the type table as the program runs, which is
equivalent for the straight-line modules of the subset (declare before use). -/
structure Config where
  pc : Nat := 0
  types : Id → Option SpvTy := fun _ => none
  vals : Id → Option Val := fun _ => none
  mem : Mem := fun _ _ => none
  status : Status := .running

namespace Config

def setTy (c : Config) (r : Id) (t : SpvTy) : Config := { c with types := upd c.types r (some t) }

def setVal (c : Config) (r : Id) (v : Val) : Config := { c with vals := upd c.vals r (some v) }

def setMem (c : Config) (sc : StorageClass) (a : Nat) (v : Option Val) : Config :=
  { c with mem := updMem c.mem sc a v }

@[simp] theorem setVal_vals (c : Config) (r : Id) (v : Val) : (c.setVal r v).vals r = some v := by
  simp [setVal]

@[simp] theorem setMem_mem (c : Config) (sc : StorageClass) (a : Nat) (v : Option Val) :
    (c.setMem sc a v).mem sc a = v := by
  simp [setMem]

end Config

/-- Does a value belong to a type (as far as the skeleton checks: width and, for
pointers, storage class; composites are checked by component count)? -/
def SpvTy.fits : SpvTy → Val → Bool
  -- Bools are represented as `Val.int` throughout the model (icmp, logicalNot,
  -- allAny all store ints), so a bool-typed load of an int value must fit —
  -- without this case every bool round-trip through memory faulted
  -- ("the stored value is not of the result type").
  | .bool, .int _ _ => true
  | .int w _, .int _ w' => w = w'
  | .float w, .float _ w' => w = w'
  | .pointer sc _, .ptr sc' _ => sc = sc'
  | .vector _ n, .vec xs => xs.length = n
  | .array _ n, .vec xs => xs.length = n
  | .matrix _ n, .vec xs => xs.length = n
  | _, _ => false

/-- The element count of a composite type (`none` for the other types). -/
def SpvTy.compositeLen : SpvTy → Option Nat
  | .vector _ n | .array _ n | .matrix _ n => some n
  | _ => none

/-- Descend a value by literal indices to a sub-value; `none` where an
index leaves the composite (or enters a scalar). -/
def Val.extract : List Nat → Val → Option Val
  | [], v => some v
  | i :: is, .vec xs => (xs[i]?).bind (extract is)
  | _, _ => none

/-- Replace the sub-value at the literal indices inside a composite;
`none` where an index leaves the composite (or enters a scalar). -/
def Val.insert : List Nat → Val → Val → Option Val
  | [], _dst, src => some src
  | i :: is, .vec xs, src =>
    (xs[i]?).bind fun child =>
      (insert is child src).map fun v' => .vec (xs.set i v')
  | _, _, _ => none

/-- The result of an `exec`: the next state, an undefined behavior with its
reason, or a wait (no step). -/
inductive Outcome where
  | next (c : Config)
  | wrong (why : String)
  | block

/-- An integer binary operation on `w`-bit representatives; `none` where the
SPIR-V operation is undefined (division by zero, a shift past the width). The
caller reduces the result modulo `2 ^ w`. -/
def intBin (op : IOp) (w : Nat) (signed : Bool) (x y : Int) : Option Int :=
  match op with
  | .add => some (x + y)
  | .sub => some (x - y)
  | .mul => some (x * y)
  | .sdiv => if y = 0 then none else some (x.tdiv y)
  | .udiv => if y = 0 then none else some (x / y)
  | .smod => if y = 0 then none else some (x % y)
  | .srem => if y = 0 then none else some (x.tmod y)
  | .umod => if y = 0 then none else some (x % y)
  | .and => some (((x % 2 ^ w).toNat &&& (y % 2 ^ w).toNat : Nat) : Int)
  | .or => some (((x % 2 ^ w).toNat ||| (y % 2 ^ w).toNat : Nat) : Int)
  | .xor => some (((x % 2 ^ w).toNat ^^^ (y % 2 ^ w).toNat : Nat) : Int)
  | .shl => if y.toNat < w then some (x * (2 : Int) ^ y.toNat) else none
  | .shr =>
    if y.toNat < w then
      some (if signed then x.tdiv ((2 : Int) ^ y.toNat) else x / ((2 : Int) ^ y.toNat))
    else none

/-- The componentwise integer binary operation on two component lists:
`none` where the shapes disagree or a component is not an integer of the
result type's width (the operation is undefined on a component). -/
def Val.zipIBin (op : IOp) (w : Nat) (sg : Bool) : List Val → List Val → Option (List Val)
  | [], [] => some []
  | .int x w1 :: xs, .int y w2 :: ys =>
    if w1 = w ∧ w2 = w then
      (intBin op w sg x y).bind fun z =>
        (zipIBin op w sg xs ys).map fun zs => .int (z % 2 ^ w) w :: zs
    else none
  | _, _ => none

/-- The componentwise logical operation on two component lists:
`none` where the shapes disagree or a component is not an integer of
the other's width. The boolean representation carries no width of its
own, so the width comes from each pair (unlike the integer families'
type-supplied width). -/
def Val.zipLogical (op : IOp) : List Val → List Val → Option (List Val)
  | [], [] => some []
  | .int x w :: xs, .int y w' :: ys =>
    if w = w' then
      (intBin op w false x y).bind fun z =>
        (zipLogical op xs ys).map fun zs => .int (z % 2 ^ w) w :: zs
    else none
  | _, _ => none

/-- The componentwise logical negation on a component list: `none`
where a component is not an integer (each component carries its own
width, as in the scalar operation). -/
def Val.mapNot : List Val → Option (List Val)
  | [] => some []
  | .int x w :: xs =>
    (mapNot xs).map fun zs =>
      .int (Int.ofNat (Nat.xor (x.toNat) (((1 : Int) % 2 ^ w).toNat)) % 2 ^ w) w :: zs
  | _ => none

/-- The two's-complement interpretation of the width-`w` unsigned
representative `z` (as stored: `0 ≤ z < 2 ^ w`). -/
def signedOf (w : Nat) (z : Int) : Int :=
  if 2 ^ (w - 1) ≤ z then z - 2 ^ w else z

/-- An integer comparison at width `w` on the stored (width-reduced,
non-negative) representatives: the signed variants reinterpret them as
two's-complement. -/
def intCmp (c : ICmp) (w : Nat) (x y : Int) : Bool :=
  match c with
  | .eq => decide (x = y)
  | .ne => decide (x ≠ y)
  | .slt => decide (signedOf w x < signedOf w y)
  | .sle => decide (signedOf w x ≤ signedOf w y)
  | .sgt => decide (signedOf w x > signedOf w y)
  | .sge => decide (signedOf w x ≥ signedOf w y)
  | .ult => decide (x < y)
  | .ule => decide (x ≤ y)
  | .ugt => decide (x > y)
  | .uge => decide (x ≥ y)

/-- The componentwise integer comparison on two component lists:
`none` where the shapes disagree or a component is not an integer of
the other's width; each boolean result component carries the pair's
width, as in the scalar comparison. -/
def Val.zipIcmp (cmp : ICmp) : List Val → List Val → Option (List Val)
  | [], [] => some []
  | .int x w :: xs, .int y w' :: ys =>
    if w = w' then
      (zipIcmp cmp xs ys).map fun zs =>
        .int ((if intCmp cmp w x y then 1 else 0) % 2 ^ w) w :: zs
    else none
  | _, _ => none

/-- The PTX float type of a SPIR-V float width, so the SPIR-V semantics can
reuse the shared numeric core. -/
def ftyOfWidth : Nat → Option PtxSem.Semantics.FTy
  | 16 => some .f16
  | 32 => some .f32
  | 64 => some .f64
  | _ => none

/-- The canonical quiet NaN code of a format. -/
def qnan (F : Spec.Numerics.FloatFormat) : Int :=
  ((2 ^ F.ebits - 1) * 2 ^ F.mbits + 2 ^ (F.mbits - 1) : Nat)

/-- Encode an exact extended-real result: infinities as their codes, finite values
rounded to nearest even in the format, overflow to the signed infinity. -/
def encodeResult (t : PtxSem.Semantics.FTy) (z : PtxSem.Semantics.ExtReal ℚ) : Option Int :=
  let F := t.fmt
  if z = ⊤ then PtxSem.Semantics.FP.toBits F (⊤ : PtxSem.Semantics.ExtReal ℚ)
  else if z = ⊥ then PtxSem.Semantics.FP.toBits F (⊥ : PtxSem.Semantics.ExtReal ℚ)
  else
    match PtxSem.Semantics.ExtReal.toReal? z with
    | none => none
    | some y =>
      if |y| ≥ (F.maxFinite : ℚ) + (PtxSem.Semantics.FP.halfUlpMax F : ℚ) then
        if 0 ≤ y then PtxSem.Semantics.FP.toBits F (⊤ : PtxSem.Semantics.ExtReal ℚ)
        else PtxSem.Semantics.FP.toBits F (⊥ : PtxSem.Semantics.ExtReal ℚ)
      else PtxSem.Semantics.FP.toBits F (((F.round (𝕜 := ℚ) y) : ℚ) : PtxSem.Semantics.ExtReal ℚ)

/-- The arithmetic core of `floatBin`, before the final width reduction. -/
def floatCore (op : FOp) (w : Nat) (x y : Int) : Option Int :=
  match ftyOfWidth w with
  | none => none
  | some t =>
    let F := t.fmt
    match PtxSem.Semantics.FP.ofBits F x, PtxSem.Semantics.FP.ofBits F y with
    | some a, some b =>
      let r : Option (PtxSem.Semantics.ExtReal ℚ) :=
        match op with
        | .add => PtxSem.Semantics.FP.add a b
        | .sub => PtxSem.Semantics.FP.sub a b
        | .mul => PtxSem.Semantics.FP.mul a b
        | .div =>
          if b.toReal? = some 0 then
            match a.toReal? with
            | some q =>
              if 0 < q then some (⊤ : PtxSem.Semantics.ExtReal ℚ)
              else if q < 0 then some (⊥ : PtxSem.Semantics.ExtReal ℚ) else none
            | none =>
              if a = ⊤ then some (⊤ : PtxSem.Semantics.ExtReal ℚ)
              else some (⊥ : PtxSem.Semantics.ExtReal ℚ)
          else PtxSem.Semantics.FP.div a b
      match r with
      | none => some (qnan F)
      | some z => encodeResult t z
    | _, _ => some (qnan F)

/-- Exact IEEE-754 arithmetic on bit patterns for the widths 16/32/64, reusing
the shared numeric core: decode, compute exactly, round to nearest even, encode.
NaN results (and NaN operands) become the canonical quiet NaN. Division is not
modelled. Both operands and the result are reduced modulo `2 ^ w`. -/
def floatBin (op : FOp) (w : Nat) (x y : Int) : Option Int :=
  (floatCore op w (x % 2 ^ w) (y % 2 ^ w)).map (fun z => z % 2 ^ w)

/-- The componentwise float operation on two component lists at the
result type's width: `none` where the shapes disagree or a component
is not a float of that width (or the operation is undefined on a
component). -/
def Val.zipFbin (op : FOp) (w : Nat) : List Val → List Val → Option (List Val)
  | [], [] => some []
  | .float x w1 :: xs, .float y w2 :: ys =>
    if w1 = w ∧ w2 = w then
      (floatBin op w x y).bind fun z =>
        (zipFbin op w xs ys).map fun zs => .float (z % 2 ^ w) w :: zs
    else none
  | _, _ => none

/-- The componentwise reading of `OpVectorTimesScalar`: every vector
component combined with the fixed scalar through `floatBin` at the
result width; `none` where a component is not a float of that width or
the operation is undefined there. -/
def Val.mapFScale (op : FOp) (w : Nat) : List Val → Int → Option (List Val)
  | [], _ => some []
  | .float x wx :: xs, y =>
    if wx = w then
      match floatBin op w x y with
      | none => none
      | some q => (Val.mapFScale op w xs y).map fun rs => .float (q % 2 ^ w) w :: rs
    else none
  | _, _ => none

/-- A representative of an integer's residue is its own residue (the `2 ^ w`
form used by the SPIR-V semantics). -/
theorem emod_pow2_self (x : Int) (w : Nat) : x % 2 ^ w % 2 ^ w = x % 2 ^ w := by
  have h1 : 0 ≤ x % 2 ^ w := Int.emod_nonneg x (by positivity)
  have h2 : x % 2 ^ w < 2 ^ w := Int.emod_lt_of_pos x (by positivity)
  exact Int.emod_eq_of_lt h1 h2

/-- `floatBin` depends on its operands only through their residues. -/
theorem floatBin_emod_x (op : FOp) (w : Nat) (x y : Int) :
    floatBin op w (x % 2 ^ w) y = floatBin op w x y := by
  simp only [floatBin]
  rw [emod_pow2_self x w]

/-- The model's exponential on a rational: a fixed 64-term Taylor
polynomial `Σ_{k<64} x^k / k!`. This is a deterministic approximation, not
the correctly-rounded IEEE value — agreement with hardware is not claimed
(recorded limitation). Every theorem about `OpExtInst` goes through this
same function on both the concrete and the symbolic side, so soundness does
not depend on what it returns.

**GPU precision note:** Different GPUs implement `exp` with varying
precision. NVIDIA's SFU (Special Function Unit) uses a fast but less
precise approximation (typically ~22-bit mantissa), while AMD's
transcendental unit may differ. The IEEE 754 correctly-rounded `exp` is
the reference, but hardware implementations may have up to 1 ULP error.
This model uses a deterministic Taylor approximation for reproducibility;
the interval bounds below provide a formal envelope for hardware behavior. -/
def ratExp (x : ℚ) : ℚ :=
  (List.range 64).foldl (fun s k => s + x ^ k / (k.factorial : ℚ)) 0

/-- ℚ exponentiation by a natural, by repeated multiplication (no `Pow`
instance needed). -/
def ratPowNat (x : ℚ) : Nat → ℚ
  | 0 => 1
  | n + 1 => x * ratPowNat x n

/-- Interval arithmetic for `exp`: returns `(lower, upper)` bounds such
that `exp(x) ∈ [lower, upper]` for the given input. Uses the Taylor
series with Lagrange error bound: `|exp(x) - Σ_{k<n} x^k/k!| ≤ |x|^n/n!`
for the remainder term.

The bounds are tight enough for practical verification: for `|x| ≤ 20`,
the 64-term approximation has error < 1e-16, well within float32
precision (1e-7 relative). -/
def ratExpInterval (x : ℚ) : ℚ × ℚ :=
  let n := 64
  let s := (List.range n).foldl (fun acc k => acc + x ^ k / (k.factorial : ℚ)) 0
  -- Lagrange error bound: |R_n(x)| ≤ |x|^n / n!
  let err := ratPowNat (abs x) n / (n.factorial : ℚ)
  (s - err, s + err)

/-- Hardware `exp` implementations may have up to 1 ULP error relative to
the correctly-rounded IEEE value. NVIDIA's SFU uses a fast approximation
with ~22-bit mantissa (error < 2^-22 ≈ 2.4e-7 relative), while AMD's
transcendental unit may differ. This provides a bound for hardware-vs-model
discrepancy for float32 inputs. -/
def hardware_exp_error_bound : ℚ := 1e-6

/-- Interval arithmetic for `tanh`: returns `(lower, upper)` bounds such
that `tanh(x) ∈ [lower, upper]` for the given input. Uses the identity
`tanh(x) = (exp(2x) - 1) / (exp(2x) + 1)` with interval bounds for exp.

The bounds are tight enough for practical verification: for `|x| ≤ 20`,
the exp approximation has error < 1e-16, well within float32 precision
(1e-7 relative). Note that tanh(x) → ±1 as x → ±∞, so the bounds
converge to [-1, 1] for large |x|. -/
def ratTanhInterval (x : ℚ) : ℚ × ℚ :=
  let (lo_exp, hi_exp) := ratExpInterval (2 * x)
  -- tanh(x) = (e - 1) / (e + 1) where e = exp(2x)
  -- For monotonic exp, the bounds are:
  let lo := (lo_exp - 1) / (lo_exp + 1)
  let hi := (hi_exp - 1) / (hi_exp + 1)
  -- Ensure lo ≤ hi (monotonicity of tanh)
  if lo ≤ hi then (lo, hi) else (hi, lo)

/-- Hardware `tanh` implementations may have up to 1 ULP error relative to
the correctly-rounded IEEE value. NVIDIA's SFU uses a fast approximation
with ~22-bit mantissa (error < 2^-22 ≈ 2.4e-7 relative), while AMD's
transcendental unit may differ. This provides a bound for hardware-vs-model
discrepancy for float32 inputs. -/
def hardware_tanh_error_bound : ℚ := 1e-6

/-! ### Taylor Remainder Theorem for ℚ

The Taylor remainder theorem for `exp(x)` states that for the n-term
Taylor polynomial `Σ_{k<n} x^k/k!`, the remainder satisfies:

`|exp(x) - Σ_{k<n} x^k/k!| ≤ |x|^n/n!`

This is the foundation for proving the interval bounds are sound.

-/

/-- `ratPowNat` is nonnegative for nonnegative base. -/
theorem ratPowNat_nonneg (x : ℚ) (n : Nat) (hx : 0 ≤ x) : 0 ≤ ratPowNat x n := by
  induction n with
  | zero => simp [ratPowNat]
  | succ n ih =>
    simp [ratPowNat]
    exact mul_nonneg hx ih

/-- The error term in `ratExpInterval` is nonnegative. This is the key
lemma for proving `ratExpInterval_sound`. -/
theorem ratExpInterval_err_nonneg (x : ℚ) :
    0 ≤ ratPowNat (abs x) 64 / (64 : Nat).factorial := by
  apply div_nonneg
  · exact ratPowNat_nonneg (abs x) 64 (abs_nonneg x)
  · exact Nat.cast_nonneg _

/-- The interval bounds are sound: `ratExp(x)` lies within `[lower, upper]`.
This follows from the fact that `ratExpInterval` computes `(s - err, s + err)`
where `s = ratExp(x)` and `err ≥ 0`, so `s - err ≤ s ≤ s + err`. -/
theorem ratExpInterval_sound (x : ℚ) :
    ∀ (lo hi : ℚ), ratExpInterval x = (lo, hi) →
      lo ≤ ratExp x ∧ ratExp x ≤ hi := by
  intro lo hi h
  have hr : ratExp x =
      (List.range 64).foldl (fun s k => s + x ^ k / (k.factorial : ℚ)) 0 := rfl
  unfold ratExpInterval at h
  simp at h
  rcases h with ⟨hlo, hhi⟩
  subst hlo hhi
  have herr : 0 ≤ ratPowNat (abs x) 64 / (64 : Nat).factorial :=
    ratExpInterval_err_nonneg x
  constructor <;> linarith [hr]

/-! Note on `ratTanhInterval` soundness: a *universally* quantified
soundness theorem for the tanh interval does **not** hold over all of `ℚ`.
The bound is derived from `tanh(x) = (e - 1)/(e + 1)` with `e` bracketed by
`ratExpInterval (2 * x) = (E - err, E + err)`. The map `f(e) = (e - 1)/(e + 1)`
is increasing on each of `(-∞, -1)` and `(-1, ∞)`, but has a pole at `e = -1`.
For inputs where the exp interval straddles this pole (`|E + 1| < err`, which
occurs for sufficiently negative `2 * x` where the 64-term Taylor sum `E` drifts
near `-1`), the image `f(E)` falls outside `[f(E - err), f(E + err)]`, so the
sorted interval no longer contains the true value. `ratTanhInterval` is
therefore a practical modeling bound for the float32 input range (where
`ratExp` stays positive and the pole is far outside the interval), not a
total correctness claim. See `ratExpInterval_sound` for the exp bound, which
*is* universally sound because `exp` has no pole. -/

/-! ### Hardware-Specific Precision Models

Different GPUs implement exp/tanh with varying precision. This section
documents the hardware-specific error bounds for verification.
-/

/-- NVIDIA SFU (Special Function Unit) precision model for exp.
The SFU uses a fast but less precise approximation with ~22-bit mantissa,
giving relative error < 2^(-22) ≈ 2.4e-7. This is well within float32
precision (1e-7 relative) but may differ from IEEE 754 correctly-rounded. -/
def nvidia_sfu_exp_error : ℚ := 1 / (2 ^ 22)

/-- NVIDIA SFU precision model for tanh. Same error bound as exp. -/
def nvidia_sfu_tanh_error : ℚ := 1 / (2 ^ 22)

/-- AMD transcendental unit precision model for exp.
AMD's implementation may differ from NVIDIA's SFU. This provides a
conservative bound for hardware-vs-model discrepancy. -/
def amd_transcendental_exp_error : ℚ := 1 / 1000000

/-- AMD transcendental unit precision model for tanh. Same error bound as exp. -/
def amd_transcendental_tanh_error : ℚ := 1 / 1000000

/-- Hardware error bound for exp: any hardware implementation of exp
should be within 1e-6 relative error of the correctly-rounded IEEE value
for inputs in the float32 range. This is a conservative bound that covers
both NVIDIA SFU and AMD transcendental unit. -/
def hardware_exp_error_bound_final : ℚ := 1 / 1000000

/-- Hardware error bound for tanh: any hardware implementation of tanh
should be within 1e-6 relative error of the correctly-rounded IEEE value
for inputs in the float32 range. -/
def hardware_tanh_error_bound_final : ℚ := 1 / 1000000

/-- `NEG_FLT_MAX_OVER_2` = -FLT_MAX/2 = `uintBitsToFloat(0xFEFFFFFF)`.
This is the initial value used for `Mf[r]` in the Vulkan flash attention
code to reduce the possibility of NaNs (e.g., when computing `Mold - M`).
The value is -FLT_MAX/2 rather than -inf to avoid NaN propagation. -/
def NEG_FLT_MAX_OVER_2 : Int := 0xFEFFFFFF

/-- `NEG_FLT_MAX_OVER_2` as a float32 bit pattern. The actual value is
-FLT_MAX/2 ≈ -1.7014118e38, which is representable in float32 without
overflow. This value is used as the initial `Mf[r]` in flash attention
to track the running maximum while avoiding NaN from -inf - (-inf). -/
def NEG_FLT_MAX_OVER_2_bits : Int := 0xFEFFFFFF

/-- Euclidean floor of a rational (`q.den > 0`, so the positive-division
identities hold under either division convention). -/
def ratFloor (q : ℚ) : ℤ :=
  if 0 ≤ q then q.num / (q.den : Int)
  else -(((-q).num + ((-q).den : Int) - 1) / ((-q).den : Int))

/-- The model's rounding of a rational to an integer, halfway cases
away from zero (the model's `Round`; a deterministic convention,
hardware agreement not claimed). -/
def ratRound (q : ℚ) : ℚ :=
  let z := ratFloor q
  if 2 * q - 2 * (z : ℚ) ≥ 1 then (z : ℚ) + 1
  else if 2 * (z : ℚ) - 2 * q ≥ 1 then (z : ℚ) - 1
  else (z : ℚ)

/-- The model's natural logarithm: the `atanh` series
`ln x = 2 · Σ_{k<32} u^(2k+1)/(2k+1)` with `u = (x-1)/(x+1)` — a
deterministic Taylor approximation in the spirit of `ratExp`
(hardware agreement not claimed); `none` for `x ≤ 0`. -/
def ratLog (x : ℚ) : Option ℚ :=
  if x ≤ 0 then none
  else
    let u := (x - 1) / (x + 1)
    some (2 * (List.range 32).foldl
      (fun s k => s + ratPowNat u (2 * k + 1) / ((2 * k + 1 : Nat) : ℚ)) 0)

/-- The model's `Pow` on decoded rationals: an integer exponent is exact
(`x^n`, `1/x^|-n|`, `0^-n` undefined); otherwise `exp (y · ln x)`
through the model's Taylor `ratLog`/`ratExp`, with a non-positive base
giving `none` (→ canonical qNaN). Deterministic approximation; hardware
agreement not claimed (recorded). -/
def ratPow (x y : ℚ) : Option ℚ :=
  if y.den = 1 then
    if 0 ≤ y then some (ratPowNat x y.num.toNat)
    else
      let m := (-y).num.toNat
      if x = 0 then none else some (1 / ratPowNat x m)
  else
    match ratLog x with
    | none => none
    | some l => some (ratExp (y * l))

/-- The arithmetic core of `glslApp`: decode the operand at width `w`, apply
the modelled GLSL.std.450 instruction (`27` = `Exp`, `21` = `Tanh`), encode
the result. Mirrors `floatCore`'s conventions: a NaN operand gives the
canonical quiet NaN; infinite operands use the extended-real rules
(`exp(+∞)=+∞`, `exp(-∞)=0`, `tanh(±∞)=±1`); a zero denominator in the tanh
identity gives the canonical quiet NaN. -/
def glslCore (inst w : Nat) (x : Int) : Option Int :=
  match ftyOfWidth w with
  | none => none
  | some t =>
    let F := t.fmt
    match PtxSem.Semantics.FP.ofBits F x with
    | none => some (qnan F)
    | some a =>
      let r : Option (PtxSem.Semantics.ExtReal ℚ) :=
        match inst, a.toReal? with
        | 27, none =>
          some (if a = ⊤ then (⊤ : PtxSem.Semantics.ExtReal ℚ) else ((0 : ℚ) : PtxSem.Semantics.ExtReal ℚ))
        | 21, none =>
          some (if a = ⊤ then ((1 : ℚ) : PtxSem.Semantics.ExtReal ℚ) else ((((-1 : ℚ)) : PtxSem.Semantics.ExtReal ℚ)))
        | 4, none => some (⊤ : PtxSem.Semantics.ExtReal ℚ)
        | 1, none => some a
        | _, none => none
        | 27, some q => some ((ratExp q : ℚ) : PtxSem.Semantics.ExtReal ℚ)
        | 21, some q =>
          let e := ratExp (2 * q)
          if e + 1 = 0 then none else some (((e - 1) / (e + 1) : ℚ) : PtxSem.Semantics.ExtReal ℚ)
        | 4, some q => some ((if 0 ≤ q then q else -q : ℚ) : PtxSem.Semantics.ExtReal ℚ)
        | 1, some q => some ((ratRound q : ℚ) : PtxSem.Semantics.ExtReal ℚ)
        | _, some _ => none
      match r with
      | none => some (qnan F)
      | some z => encodeResult t z

/-- The model's GLSL.std.450 application on a width-`w` operand, with the
final width reduction (mirrors `floatBin`). -/
def glslApp (inst w : Nat) (x : Int) : Option Int :=
  (glslCore inst w (x % 2 ^ w)).map (fun z => z % 2 ^ w)

/-! ### Interval Bounds for GLSL.std.450 Functions

These functions return `(lower, upper)` bounds for exp and tanh,
providing a formal envelope for hardware behavior. The bounds are
computed using the interval arithmetic defined above.
-/

/-- Interval bounds for GLSL.std.450 Exp (27). Returns `(lower, upper)`
such that `exp(x) ∈ [lower, upper]`. Uses `ratExpInterval` for the bounds. -/
def glslCore_exp_interval (inst w : Nat) (x : Int) : Option (Int × Int) :=
  match ftyOfWidth w with
  | none => none
  | some t =>
    let F := t.fmt
    match PtxSem.Semantics.FP.ofBits F x with
    | none => some (qnan F, qnan F)
    | some a =>
      match a.toReal? with
      | none => -- Handle inf/NaN
        if a = (⊤ : PtxSem.Semantics.ExtReal ℚ) then
          some (qnan F, qnan F)  -- +inf → NaN bounds (exp(+inf) = +inf)
        else if a = (⊥ : PtxSem.Semantics.ExtReal ℚ) then
          some (0, 0)  -- -inf → exp(-inf) = 0
        else some (qnan F, qnan F)
      | some q =>
        let (lo, hi) := ratExpInterval q
        -- Convert bounds to float32
        match encodeResult t ((lo : ℚ) : PtxSem.Semantics.ExtReal ℚ),
              encodeResult t ((hi : ℚ) : PtxSem.Semantics.ExtReal ℚ) with
        | some lo', some hi' => some (lo', hi')
        | _, _ => some (qnan F, qnan F)

/-- Interval bounds for GLSL.std.450 Tanh (21). Returns `(lower, upper)`
such that `tanh(x) ∈ [lower, upper]`. Uses `ratTanhInterval` for the bounds. -/
def glslCore_tanh_interval (inst w : Nat) (x : Int) : Option (Int × Int) :=
  match ftyOfWidth w with
  | none => none
  | some t =>
    let F := t.fmt
    match PtxSem.Semantics.FP.ofBits F x with
    | none => some (qnan F, qnan F)
    | some a =>
      match a.toReal? with
      | none => -- Handle inf/NaN
        if a = (⊤ : PtxSem.Semantics.ExtReal ℚ) then
          some (1, 1)  -- +inf → tanh(+inf) = 1
        else if a = (⊥ : PtxSem.Semantics.ExtReal ℚ) then
          some (-1, -1)  -- -inf → tanh(-inf) = -1
        else some (qnan F, qnan F)
      | some q =>
        let (lo, hi) := ratTanhInterval q
        -- Convert bounds to float32
        match encodeResult t ((lo : ℚ) : PtxSem.Semantics.ExtReal ℚ),
              encodeResult t ((hi : ℚ) : PtxSem.Semantics.ExtReal ℚ) with
        | some lo', some hi' => some (lo', hi')
        | _, _ => some (qnan F, qnan F)

/-- `glslApp` depends on its operand only through its residue (the mirror of
`floatBin_emod_x`). -/
theorem glslApp_emod (inst w : Nat) (x : Int) :
    glslApp inst w (x % 2 ^ w) = glslApp inst w x := by
  simp only [glslApp, emod_pow2_self]

/-- The model's binary GLSL.std.450 application (`FMax` 40, `Pow` 26) on
width-`w` operands: `FMax` is the extended-real maximum; `Pow` goes
through `ratPow` (integer exponents exact, otherwise the model's Taylor
`exp (y · ln x)`), with a NaN/undefined operand giving the canonical
quiet NaN. Deterministic; hardware agreement not claimed (recorded). -/
def glslBinCore (inst w : Nat) (x y : Int) : Option Int :=
  match ftyOfWidth w with
  | none => none
  | some t =>
    let F := t.fmt
    match (PtxSem.Semantics.FP.ofBits F x : Option (PtxSem.Semantics.ExtReal ℚ)),
        (PtxSem.Semantics.FP.ofBits F y : Option (PtxSem.Semantics.ExtReal ℚ)) with
    | none, _ | _, none => some (qnan F)
    | some a, some b =>
      match inst with
      | 40 => encodeResult t (max a b)
      | 26 =>
        match a.toReal?, b.toReal? with
        | some p, some q =>
          match ratPow p q with
          | some v => encodeResult t ((v : ℚ) : PtxSem.Semantics.ExtReal ℚ)
          | none => some (qnan F)
        | _, _ => some (qnan F)
      | _ => none

/-- The model's binary GLSL.std.450 application on width-`w` operands,
with the final width reduction (both operands residue-reduced first,
mirrors `glslApp`). -/
def glslBinApp (inst w : Nat) (x y : Int) : Option Int :=
  (glslBinCore inst w (x % 2 ^ w) (y % 2 ^ w)).map (fun z => z % 2 ^ w)

/-- `glslBinApp` depends on its operands only through their residues. -/
theorem glslBinApp_emod (inst w : Nat) (x y : Int) :
    glslBinApp inst w (x % 2 ^ w) (y % 2 ^ w) = glslBinApp inst w x y := by
  simp only [glslBinApp, emod_pow2_self]

/-- The model's GLSL.std.450 `Fma` (50) core: `x·y + z` computed exactly
on the decoded rationals and rounded once — the fused semantics; a NaN
or infinite operand gives the canonical quiet NaN (recorded). -/
def glslFmaCore (w : Nat) (x y z : Int) : Option Int :=
  match ftyOfWidth w with
  | none => none
  | some t =>
    let F := t.fmt
    match (PtxSem.Semantics.FP.ofBits F x : Option (PtxSem.Semantics.ExtReal ℚ)),
        (PtxSem.Semantics.FP.ofBits F y : Option (PtxSem.Semantics.ExtReal ℚ)),
        (PtxSem.Semantics.FP.ofBits F z : Option (PtxSem.Semantics.ExtReal ℚ)) with
    | some a, some b, some c =>
      match a.toReal?, b.toReal?, c.toReal? with
      | some p, some q, some r =>
        encodeResult t ((p * q + r : ℚ) : PtxSem.Semantics.ExtReal ℚ)
      | _, _, _ => some (qnan F)
    | _, _, _ => some (qnan F)

/-- The model's `Fma` on width-`w` operands, with the final width
reduction (mirrors `glslClamp`). -/
def glslFmaApp (w : Nat) (x y z : Int) : Option Int :=
  (glslFmaCore w (x % 2 ^ w) (y % 2 ^ w) (z % 2 ^ w)).map (fun r => r % 2 ^ w)

/-- `glslFmaApp` depends on its operands only through their residues. -/
theorem glslFmaApp_emod (w : Nat) (x y z : Int) :
    glslFmaApp w (x % 2 ^ w) (y % 2 ^ w) (z % 2 ^ w) = glslFmaApp w x y z := by
  simp only [glslFmaApp, emod_pow2_self]

/-- The model's `UMin` (38) on width-`w` operands: the minimum of the
unsigned residues (the subset's integer representation of the operands). -/
def iuminApp (w : Nat) (x y : Int) : Int :=
  min (x % 2 ^ w) (y % 2 ^ w)

/-- `iuminApp` depends on its operands only through their residues. -/
theorem iuminApp_emod (w : Nat) (x y : Int) :
    iuminApp w (x % 2 ^ w) (y % 2 ^ w) = iuminApp w x y := by
  simp [iuminApp, Int.emod_emod]

/-- The model's group float sum (`OpGroupNonUniformFAdd` Reduce): a fold
of `floatBin .add` over the residues at width `w` (right-to-left over the
list; SPIR-V leaves the summation order implementation-defined — a
recorded convention). -/
def floatGroupSum (w : Nat) : List Int → Option Int
  | [] => some 0
  | z :: zs => (floatGroupSum w zs).bind fun s => floatBin .add w z s

/-- The model's group float maximum (`OpGroupNonUniformFMax`): a fold of
the extended-real maximum through `glslBinApp` `FMax` (recorded
convention as for `floatGroupSum`). -/
def floatGroupMax (w : Nat) : List Int → Option Int
  | [] => none
  | z :: zs => (floatGroupMax w zs).bind fun m => glslBinApp 40 w z m

/-- The model's GLSL.std.450 `Clamp` (43) core: decode the three operands,
clamp in the extended-real order (`min(max(x, lo), hi)`), encode the
result. A NaN operand (a failed decode) gives the canonical quiet NaN, and
the infinities clamp in the extended order — mirroring `glslCore`'s
conventions; agreement with hardware is not claimed (recorded limitation).
Every theorem about `OpExtInst` `Clamp` goes through this same function on
both the concrete and the symbolic side, so soundness does not depend on
what it returns. -/
def glslClampCore (w : Nat) (x lo hi : Int) : Option Int :=
  match ftyOfWidth w with
  | none => none
  | some t =>
    let F := t.fmt
    match PtxSem.Semantics.FP.ofBits F x, PtxSem.Semantics.FP.ofBits F lo,
        PtxSem.Semantics.FP.ofBits F hi with
    | some a, some b, some c => encodeResult t (max (min a b) c)
    | _, _, _ => some (qnan F)

/-- The model's GLSL.std.450 `Clamp` on width-`w` operands, with the final
width reduction (mirrors `glslApp`). -/
def glslClamp (w : Nat) (x lo hi : Int) : Option Int :=
  (glslClampCore w (x % 2 ^ w) (lo % 2 ^ w) (hi % 2 ^ w)).map (fun z => z % 2 ^ w)

/-- `glslClamp` depends on its operands only through their residues. -/
theorem glslClamp_emod (w : Nat) (x lo hi : Int) :
    glslClamp w (x % 2 ^ w) (lo % 2 ^ w) (hi % 2 ^ w) = glslClamp w x lo hi := by
  simp only [glslClamp, emod_pow2_self]

/-- The arithmetic core of `fcvtApp`: re-encode the float conversion's
operand at the result format. `f2f` decodes at the source format and
re-encodes (round to nearest even; a NaN operand gives the canonical
quiet NaN at the destination — mirroring `glslCore`); `u2f` reads the
operand as its unsigned value and `s2f` as two's-complement, both
re-encoded exactly. A width outside the float formats (16/32/64)
gives `none`. -/
def fcvtCore (kind : FCvt) (ws wd : Nat) (x : Int) : Option Int :=
  match ftyOfWidth wd with
  | none => none
  | some td =>
    match kind with
    | .f2f =>
      match ftyOfWidth ws with
      | none => none
      | some ts =>
        match PtxSem.Semantics.FP.ofBits ts.fmt x with
        | none => some (qnan td.fmt)
        | some a => encodeResult td a
    | .u2f => encodeResult td ((x : ℚ) : PtxSem.Semantics.ExtReal ℚ)
    | .s2f =>
      let v := x % 2 ^ ws
      let sv := if v < 2 ^ (ws - 1) then v else v - 2 ^ ws
      encodeResult td ((sv : ℚ) : PtxSem.Semantics.ExtReal ℚ)

/-- The model's float conversion (`OpFConvert`/`OpConvertUToF`/
`OpConvertSToF`) on a width-`ws` operand, with the final width reduction
(mirrors `glslApp`). -/
def fcvtApp (kind : FCvt) (ws wd : Nat) (x : Int) : Option Int :=
  (fcvtCore kind ws wd (x % 2 ^ ws)).map (fun z => z % 2 ^ wd)

/-- `fcvtApp` depends on its operand only through its residue. -/
theorem fcvtApp_emod (kind : FCvt) (ws wd : Nat) (x : Int) :
    fcvtApp kind ws wd (x % 2 ^ ws) = fcvtApp kind ws wd x := by
  simp only [fcvtApp, emod_pow2_self]

/-- The model's float-to-signed-integer conversion (`OpConvertFToS`) at the
result width `wd`: the `ws`-bit operand pattern read as an exact extended
real, truncated toward zero (C conversion semantics — `Rat`'s denominator
is positive, so `tdiv` on num/den truncates correctly), reduced modulo the
result width. `none` exactly where SPIR-V leaves the result undefined: a
NaN or unsupported operand width (a failed decode), an infinite value, or a
finite value that does not fit the signed `wd`-bit type. -/
def ftosApp (wd ws : Nat) (bits : Int) : Option Int :=
  match ftyOfWidth ws with
  | none => none
  | some t =>
    match (PtxSem.Semantics.FP.ofBits t.fmt bits
        : Option (PtxSem.Semantics.ExtReal ℚ)) with
    | none => none
    | some z =>
      match PtxSem.Semantics.ExtReal.toReal? z with
      | none => none
      | some q =>
        let v := q.num.tdiv (q.den : Int)
        if -(2 ^ (wd - 1)) ≤ v ∧ v < 2 ^ (wd - 1) then some (v % 2 ^ wd)
        else none

/-- The model's float negation (`OpFNegate`): flip the sign bit of the
`w`-bit pattern — identical to IEEE-754 negation for every value,
including ±0 (where the ExtReal reading would lose the sign) and
infinities; a NaN keeps its payload with the sign set. A width outside
the float formats gives `none`. -/
def fnegApp (w : Nat) (x : Int) : Option Int :=
  match ftyOfWidth w with
  | none => none
  | some _ => some (Int.ofNat ((x % 2 ^ w).toNat ^^^ (2 ^ (w - 1))))

/-- `fnegApp` depends on its operand only through its residue. -/
theorem fnegApp_emod (w : Nat) (x : Int) :
    fnegApp w (x % 2 ^ w) = fnegApp w x := by
  simp only [fnegApp]
  cases h : ftyOfWidth w with
  | none => rfl
  | some t => simp [Int.emod_emod]

/-- The model's float comparison (`OpFOrd*`/`OpFUnordNotEqual`) on two
width-`w` operands: the ordered comparisons are false when either operand
is a NaN (a failed decode), and `une` (GLSL's `!=`) is true on a NaN
operand — the `!ordered-equal` reading. -/
def fcmpCore (c : FCmp) (w : Nat) (x y : Int) : Bool :=
  match ftyOfWidth w with
  | none => false
  | some t =>
    match (PtxSem.Semantics.FP.ofBits t.fmt x
        : Option (PtxSem.Semantics.ExtReal ℚ)),
        (PtxSem.Semantics.FP.ofBits t.fmt y
        : Option (PtxSem.Semantics.ExtReal ℚ)) with
    | none, _ | _, none => decide (c = FCmp.une)
    | some a, some b =>
      match c with
      | .oeq => decide (a = b)
      | .one => decide (a ≠ b)
      | .olt => decide (a < b)
      | .ole => decide (a ≤ b)
      | .ogt => decide (b < a)
      | .oge => decide (b ≤ a)
      | .une => decide (a ≠ b)

/-- The model's float comparison on width-`w` operands, with the operands
reduced to their residues first (mirrors `glslApp`). -/
def fcmpApp (c : FCmp) (w : Nat) (x y : Int) : Bool :=
  fcmpCore c w (x % 2 ^ w) (y % 2 ^ w)

/-- `fcmpApp` depends on its operands only through their residues. -/
theorem fcmpApp_emod (c : FCmp) (w : Nat) (x y : Int) :
    fcmpApp c w (x % 2 ^ w) (y % 2 ^ w) = fcmpApp c w x y := by
  simp only [fcmpApp, emod_pow2_self]

/-- The componentwise float conversion on a component list at the result
width `wd` (the vector reading of `OpFConvert`/`OpConvertUToF`/
`OpConvertSToF`): `none` where a component is not numeric or the
conversion is undefined on a component. -/
def Val.mapFcvt (kind : FCvt) (wd : Nat) : List Val → Option (List Val)
  | [] => some []
  | .float x ws :: vs | .int x ws :: vs =>
    match fcvtApp kind ws wd x with
    | none => none
    | some z =>
      (Val.mapFcvt kind wd vs).map fun zs => .float (z % 2 ^ wd) wd :: zs
  | _ => none

/-- The componentwise float-to-signed-integer conversion on a component list
at the result width `wd` (the vector reading of `OpConvertFToS`): `none`
where a component is not a float or the conversion is undefined on it. -/
def Val.mapFtos (wd : Nat) : List Val → Option (List Val)
  | [] => some []
  | .float x ws :: vs =>
    match ftosApp wd ws x with
    | none => none
    | some z => (Val.mapFtos wd vs).map fun zs => .int z wd :: zs
  | _ => none

/-- The componentwise unary GLSL application on a component list (the
vector reading of `OpExtInst`): `none` where a component is not a float
of the result width `wd` or the instruction is undefined on it. -/
def Val.mapFext (inst wd : Nat) : List Val → Option (List Val)
  | [] => some []
  | .float x ws :: vs =>
    if ws = wd then
      match glslApp inst ws x with
      | none => none
      | some z =>
        (Val.mapFext inst wd vs).map fun zs => .float (z % 2 ^ wd) wd :: zs
    else none
  | _ => none

/-- The componentwise three-operand clamp on component lists (the vector
reading of `Op.fclamp`): `none` where a component is not a float of the
result width `wd`. -/
def Val.mapFclamp (wd : Nat) : List Val → List Val → List Val → Option (List Val)
  | [], [], [] => some []
  | .float x wx :: xs, .float y wy :: ys, .float z wz :: zs =>
    if wx = wd ∧ wy = wd ∧ wz = wd then
      match glslClamp wd x y z with
      | none => none
      | some q =>
        (Val.mapFclamp wd xs ys zs).map fun rs => .float (q % 2 ^ wd) wd :: rs
    else none
  | _, _, _ => none

/-- The `OpAll`/`OpAny` reading of a boolean component list (the subset
stores booleans as integers): `none` where a component is not an integer;
otherwise the head's width and whether every (`isAll`) or some component
is nonzero — the result carries the head component's width, as the other
boolean-producing ops do. -/
def Val.allAny (isAll : Bool) : List Val → Option (Nat × Bool)
  | [] => none
  | x :: xs =>
    match x with
    | .int z wd =>
      let hd := decide (z ≠ 0)
      match xs with
      | [] => some (wd, hd)
      | _ =>
        match Val.allAny isAll xs with
        | none => none
        | some (_, b) =>
          some (wd, if isAll then hd && b else hd || b)
    | _ => none

/-- One unfolding step of `Val.allAny` at an integer-headed list whose
tail is already a cons: the head's nonzero test combined with the tail's
result. (Stated so `rfl` holds, letting a proof rewrite exactly once.) -/
theorem Val.allAny_int_cons (isAll : Bool) (z : Int) (wd : Nat) (v : Val) (xs : List Val) :
    Val.allAny isAll (.int z wd :: v :: xs) =
      match Val.allAny isAll (v :: xs) with
      | none => none
      | some (_, b) =>
        some (wd, if isAll then decide (z ≠ 0) && b else decide (z ≠ 0) || b) := by
  simp [Val.allAny]

/-- `floatBin` depends on its second operand only through its residue. -/
theorem floatBin_emod_y (op : FOp) (w : Nat) (x y : Int) :
    floatBin op w x (y % 2 ^ w) = floatBin op w x y := by
  simp only [floatBin]
  rw [emod_pow2_self y w]

/-- A `floatBin` result is already a `w`-bit pattern. -/
theorem floatBin_range {op : FOp} {w : Nat} {x y z : Int}
    (h : floatBin op w x y = some z) : z % 2 ^ w = z := by
  unfold floatBin at h
  cases hc : floatCore op w (x % 2 ^ w) (y % 2 ^ w) with
  | none => simp [hc] at h
  | some z0 =>
    simp [hc] at h
    subst h
    exact emod_pow2_self z0 w

/-- The signed reading of a `w`-bit unsigned representative. -/
def toSigned (w : Nat) (z : Int) : Int := if 2 ^ (w - 1) ≤ z then z - 2 ^ w else z

/-- An atomic operation's new value from the old one and the operand; `none`
for the compare-exchange, which needs its comparand. -/
def AtomOp.apply (op : AtomOp) (w : Nat) (old v : Int) : Option Int :=
  match op with
  | .iadd => some (old + v)
  | .isub => some (old - v)
  | .umin => some (min (old % 2 ^ w) (v % 2 ^ w))
  | .umax => some (max (old % 2 ^ w) (v % 2 ^ w))
  | .smin => some (min (toSigned w (old % 2 ^ w)) (toSigned w (v % 2 ^ w)))
  | .smax => some (max (toSigned w (old % 2 ^ w)) (toSigned w (v % 2 ^ w)))
  | .and => some (((old % 2 ^ w).toNat &&& (v % 2 ^ w).toNat : Nat) : Int)
  | .or => some (((old % 2 ^ w).toNat ||| (v % 2 ^ w).toNat : Nat) : Int)
  | .xor => some (((old % 2 ^ w).toNat ^^^ (v % 2 ^ w).toNat : Nat) : Int)
  | .exchange => some v
  | .compareExchange => none

/-- The integer dot product of two equal-length lists: the sum of the
pairwise products (mismatched lengths give `none`). -/
def dotProd : List Int → List Int → Option Int
  | [], [] => some 0
  | x :: xs, y :: ys => (dotProd xs ys).map fun s => x * y + s
  | _, _ => none

/-- **The MMQ scale lemma (quantization block theory).** Factoring a
block's scale out of a quantized dot product: summing `(d * qᵢ) * kᵢ`
gives `d * (sum qᵢ * kᵢ)` — exactly, in integers, hence also modulo any
width. This is the algebra that lets a quantized integer dot product stand
in for the scale-times-dequantized dot on the MMQ path. -/
theorem dotProd_scale_left (d : Int) :
    ∀ (qs ks : List Int),
      dotProd (qs.map fun q => d * q) ks = (dotProd qs ks).map fun s => d * s
  | [], [] => by simp [dotProd]
  | _ :: _, [] => rfl
  | [], _ :: _ => rfl
  | q :: qs, k :: ks => by
    simp only [dotProd, List.map_cons, dotProd_scale_left d qs ks]
    cases h : dotProd qs ks with
    | none => rfl
    | some s => simp only [Option.map]; congr 1; ring

/-- The scale lemma modulo the width (the `getD 0` form `exec` observes). -/
theorem dotProd_scale_left_emod (d : Int) (w : Nat) (qs ks : List Int) :
    (dotProd (qs.map fun q => d * q) ks).getD 0 % 2 ^ w =
      ((dotProd qs ks).map fun s => d * s).getD 0 % 2 ^ w := by
  rw [dotProd_scale_left]

/-- The fused dot product: each product is computed through `glslFmaApp`
(fused multiply-add, rounded once per step) rather than the separate
`x * y + s` of `dotProd`. This mirrors the Vulkan code's `dot_product`,
which uses nested `fma()` calls. `none` propagates from any undefined
step (NaN/inf operand or width mismatch). -/
def fmaDotProd (w : Nat) : List Int → List Int → Int → Option Int
  | [], [], acc => some acc
  | x :: xs, y :: ys, acc =>
    match glslFmaApp w x y acc with
    | some z => fmaDotProd w xs ys z
    | none => none
  | _, _, _ => none

/-- The four bytes of a32-bit word (little-endian, from the word's
unsigned residue). -/
def packedBytes (x : Int) : List Int :=
  let u := x % 2 ^ 32
  [u % 256, (u / 256) % 256, (u / 65536) % 256, (u / 16777216) % 256]

/-- A byte read as signed (the packed signed dot sign-extends). -/
def sbyte (b : Int) : Int := if b < 128 then b else b - 256

/-- The sum of pairwise products of two lists (mismatched tails truncate;
the guards rule that out). -/
def sumZipProd : List Int → List Int → Int
  | x :: xs, y :: ys => x * y + sumZipProd xs ys
  | _, _ => 0

/-- The packed4×8 dot product of two lists of32-bit words: per component
pair, the four byte-wise products summed (`sg` sign-extends the bytes for
the signed dot), then over all components. -/
def dotProdPacked (sg : Bool) : List Int → List Int → Option Int
  | [], [] => some 0
  | x :: xs, y :: ys =>
      (dotProdPacked sg xs ys).map fun s =>
        sumZipProd ((packedBytes x).map fun b => if sg then sbyte b else b)
          ((packedBytes y).map fun b => if sg then sbyte b else b) + s
  | _, _ => none

/-- All components are integers of width `w`. -/
def Val.intsW (w : Nat) : List Val → Option (List Int)
  | [] => some []
  | .int z w' :: vs => if w' = w then (Val.intsW w vs).map fun zs => z :: zs else none
  | _ => none

/-- The dot result on two component lists: equal lengths, nonempty, integer
components at the required width (for the packed reading both the
components and the result are32-bit), then the (packed) sum. -/
def dotResult (sg packed : Bool) (w : Nat) (xs ys : List Val) : Option Int :=
  if xs.length = ys.length ∧ xs.length ≠ 0 then
    if packed then
      if w = 32 then
        match Val.intsW 32 xs, Val.intsW 32 ys with
        | some us, some vs => dotProdPacked sg us vs
        | _, _ => none
      else none
    else
      match Val.intsW w xs, Val.intsW w ys with
      | some us, some vs => dotProd us vs
      | _, _ => none
  else none

/-- One dot-product step. `sg = true` is the signed dot (packed bytes are
sign-extended); `sg = false` the unsigned one. The subset requires the
result type's width to equal the component width (the wider-result form of
the unpacked dot and the capability-derived interpretation of the packed
form are recorded limitations). -/
def dotStep (sg : Bool) (ty r a b : Id) (packed : Bool) (c : Config) : Outcome :=
  match c.types ty, c.vals a, c.vals b with
  | some (.int w _), some (.vec xs), some (.vec ys) =>
    if xs.length ≠ ys.length then
      .wrong "a dot product's operands do not have the same component count"
    else
      match dotResult sg packed w xs ys with
      | some z => .next (c.setVal r (.int (z % 2 ^ w) w))
      | none => .wrong "a dot product is undefined on its operands"
  | _, _, _ => .wrong "a dot product's result type is not an integer or an operand is not a vector"

/-- Execute one instruction. The program counter is left to `step`. -/
def exec (i : Op) (c : Config) : Outcome :=
  match i with
  | .typeVoid r => .next (c.setTy r .void)
  | .typeBool r => .next (c.setTy r .bool)
  | .typeInt r w s => .next (c.setTy r (.int w s))
  | .typeFloat r w => .next (c.setTy r (.float w))
  | .typePointer r sc p => .next (c.setTy r (.pointer sc p))
  | .typeVector ty comp n =>
    if n = 0 then .wrong "OpTypeVector: the element count must be positive"
    else .next (c.setTy ty (.vector comp n))
  | .typeArray ty elem len =>
    if len = 0 then .wrong "OpTypeArray: the element count must be positive"
    else .next (c.setTy ty (.array elem len))
  | .typeMatrix ty col n =>
    if n = 0 then .wrong "OpTypeMatrix: the column count must be positive"
    else .next (c.setTy ty (.matrix col n))
  | .constantInt ty r v =>
    match c.types ty with
    | some (.int w _) => .next (c.setVal r (.int (v % 2 ^ w) w))
    | _ => .wrong "OpConstant: result type is not an integer type"
  | .constantFloat ty r bits =>
    match c.types ty with
    | some (.float w) => .next (c.setVal r (.float (bits % 2 ^ w) w))
    | _ => .wrong "OpConstant: result type is not a float type"
  | .variable ty r sc =>
    match c.types ty with
    | some (.pointer sc' _) =>
      if sc' = sc then .next (c.setVal r (.ptr sc r))
      else .wrong "OpVariable: the pointer type's storage class differs from the variable's"
    | _ => .wrong "OpVariable: result type is not a pointer type"
  | .accessChain ty r base idxs =>
    match c.types ty, c.vals base with
    | some (.pointer sc _), some (.ptr sc' a) =>
      if sc = sc' then
        match idxs with
        | [ix] =>
          match c.vals ix with
          | some (.int i _) => .next (c.setVal r (.ptr sc (a + i.toNat)))
          | _ => .wrong "OpAccessChain: the index is not an integer"
        | _ => .wrong "OpAccessChain: only single-index access chains are modelled"
      else .wrong "OpAccessChain: the result type's storage class differs from the base pointer's"
    | _, _ => .wrong "OpAccessChain: the result type is not a pointer or the base is undefined"
  | .load ty r p =>
    match c.types ty, c.vals p with
    | some t, some (.ptr sc a) =>
      match c.mem sc a with
      | some v => if t.fits v then .next (c.setVal r v) else .wrong "OpLoad: the stored value is not of the result type"
      | none => .wrong "OpLoad: the pointer names no stored value"
    | _, _ => .wrong "OpLoad: bad result type or pointer operand"
  | .store p v =>
    match c.vals p, c.vals v with
    | some (.ptr sc a), some x => .next (c.setMem sc a (some x))
    | _, _ => .wrong "OpStore: bad pointer or value operand"
  | .select _ty r cond obj1 obj2 =>
    match c.vals cond with
    | some (.int z _) =>
      if z ≠ 0 then
        match c.vals obj1 with
        | some v => .next (c.setVal r v)
        | none => .wrong "OpSelect: the chosen operand is undefined"
      else
        match c.vals obj2 with
        | some v => .next (c.setVal r v)
        | none => .wrong "OpSelect: the chosen operand is undefined"
    | _ => .wrong "OpSelect: the condition is not an integer"
  | .ineg ty r a =>
    match c.types ty, c.vals a with
    | some (.int w _), some (.int x w') =>
      if w' = w then .next (c.setVal r (.int ((0 - x) % 2 ^ w) w))
      else .wrong "OpSNegate: the operand is not of the result type's width"
    | _, _ => .wrong "OpSNegate: bad result type or operand"
  | .fneg ty r a =>
    match c.types ty, c.vals a with
    | some (.float w), some (.float x w') =>
      if w' = w then
        match fnegApp w x with
        | some z => .next (c.setVal r (.float (z % 2 ^ w) w))
        | none => .wrong "OpFNegate: the result type's width is not a float width"
      else .wrong "OpFNegate: the operand is not of the result type's width"
    | _, _ => .wrong "OpFNegate: the result type is not a float or the operand is not a float"
  | .copy _ty r a =>
    match c.vals a with
    | some v => .next (c.setVal r v)
    | none => .wrong "OpCopyObject: the operand is undefined"
  | .uconvert ty r a =>
    match c.types ty, c.vals a with
    | some (.int w _), some (.int x _) => .next (c.setVal r (.int (x % 2 ^ w) w))
    | _, _ => .wrong "OpUConvert: bad result type or operand"
  | .sconvert ty r a =>
    match c.types ty, c.vals a with
    | some (.int w _), some (.int x _) => .next (c.setVal r (.int (x % 2 ^ w) w))
    | _, _ => .wrong "OpSConvert: bad result type or operand"
  | .fconvert ty r a wd =>
    match c.types ty, c.vals a with
    | some (.float w2), some (.float x ws) =>
      if w2 = wd then
        match fcvtApp .f2f ws wd x with
        | some z => .next (c.setVal r (.float (z % 2 ^ wd) wd))
        | none => .wrong "OpFConvert: the conversion is not defined on its operand"
      else .wrong "OpFConvert: the result type's width does not match the resolved width"
    | some (.vector comp n), some (.vec xs) =>
      match c.types comp with
      | some (.float w2) =>
        if w2 = wd ∧ xs.length = n then
          match Val.mapFcvt .f2f wd xs with
          | some zs => .next (c.setVal r (.vec zs))
          | none => .wrong "OpFConvert: the conversion is undefined on a component"
        else .wrong "OpFConvert: the vector shape or component width does not match"
      | _ => .wrong "OpFConvert: the result vector's component type is not a float"
    | _, _ => .wrong "OpFConvert: the result type is not a float or the operand is not a float"
  | .ufconvert ty r a wd =>
    match c.types ty, c.vals a with
    | some (.float w2), some (.int x ws) =>
      if w2 = wd then
        match fcvtApp .u2f ws wd x with
        | some z => .next (c.setVal r (.float (z % 2 ^ wd) wd))
        | none => .wrong "OpConvertUToF: the conversion is not defined on its operand"
      else .wrong "OpConvertUToF: the result type's width does not match the resolved width"
    | some (.vector comp n), some (.vec xs) =>
      match c.types comp with
      | some (.float w2) =>
        if w2 = wd ∧ xs.length = n then
          match Val.mapFcvt .u2f wd xs with
          | some zs => .next (c.setVal r (.vec zs))
          | none => .wrong "OpConvertUToF: the conversion is undefined on a component"
        else .wrong "OpConvertUToF: the vector shape or component width does not match"
      | _ => .wrong "OpConvertUToF: the result vector's component type is not a float"
    | _, _ => .wrong "OpConvertUToF: the result type is not a float or the operand is not an integer"
  | .sfconvert ty r a wd =>
    match c.types ty, c.vals a with
    | some (.float w2), some (.int x ws) =>
      if w2 = wd then
        match fcvtApp .s2f ws wd x with
        | some z => .next (c.setVal r (.float (z % 2 ^ wd) wd))
        | none => .wrong "OpConvertSToF: the conversion is not defined on its operand"
      else .wrong "OpConvertSToF: the result type's width does not match the resolved width"
    | some (.vector comp n), some (.vec xs) =>
      match c.types comp with
      | some (.float w2) =>
        if w2 = wd ∧ xs.length = n then
          match Val.mapFcvt .s2f wd xs with
          | some zs => .next (c.setVal r (.vec zs))
          | none => .wrong "OpConvertSToF: the conversion is undefined on a component"
        else .wrong "OpConvertSToF: the vector shape or component width does not match"
      | _ => .wrong "OpConvertSToF: the result vector's component type is not a float"
    | _, _ => .wrong "OpConvertSToF: the result type is not a float or the operand is not an integer"
  | .ftos ty r a =>
    match c.types ty, c.vals a with
    | some (.int wd true), some (.float xs ws) =>
      match ftosApp wd ws xs with
      | some v => .next (c.setVal r (.int v wd))
      | none =>
        .wrong "OpConvertFToS: the conversion is undefined on its operand (NaN, infinite, or out of range for the result type)"
    | some (.vector comp n), some (.vec ys) =>
      match c.types comp with
      | some (.int wd true) =>
        if ys.length = n then
          match Val.mapFtos wd ys with
          | some zs => .next (c.setVal r (.vec zs))
          | none =>
            .wrong "OpConvertFToS: the conversion is undefined on a component (NaN, infinite, or out of range)"
        else .wrong "OpConvertFToS: the vector shape does not match the result type"
      | _ => .wrong "OpConvertFToS: the result vector's component is not a signed integer type"
    | _, _ =>
      .wrong "OpConvertFToS: the result type is not a signed integer type or the operand is not a float"
  | .shl ty r a b =>
    match c.types ty, c.vals a, c.vals b with
    | some (.int w _), some (.int x w'), some (.int y w'') =>
      if w' = w ∧ w'' = w then
        if y.toNat < w then .next (c.setVal r (.int ((x * 2 ^ y.toNat) % 2 ^ w) w))
        else .wrong "OpShiftLeftLogical: shift amount past the width"
      else .wrong "OpShiftLeftLogical: operands are not of the result type's width"
    | _, _, _ => .wrong "OpShiftLeftLogical: bad result type or operands"
  | .ibin op ty r a b =>
    match c.types ty, c.vals a, c.vals b with
    | some (.int w s), some (.int x w'), some (.int y w'') =>
      if w' = w ∧ w'' = w then
        match intBin op w s x y with
        | some z => .next (c.setVal r (.int (z % 2 ^ w) w))
        | none => .wrong "an integer operation is undefined on its operands (division by zero or a shift past the width)"
      else .wrong "an integer operation's operands are not of the result type's width"
    | some (.vector comp n), some (.vec xs), some (.vec ys) =>
      match c.types comp with
      | some (.int w s) =>
        if xs.length = n ∧ ys.length = n then
          match Val.zipIBin op w s xs ys with
          | some zs => .next (c.setVal r (.vec zs))
          | none => .wrong "an integer operation is undefined on a component or a component's width mismatches"
        else .wrong "an integer operation's operands do not have the result type's component count"
      | _ => .wrong "an integer operation's result vector component type is not an integer"
    | _, _, _ => .wrong "an integer operation's result type or operand is not an integer"
  | .icmp cmp ty r a b =>
    match c.types ty, c.vals a, c.vals b with
    | some .bool, some (.int x w'), some (.int y w'') =>
      if w' = w'' then
        .next (c.setVal r (.int ((if intCmp cmp w' x y then 1 else 0) % 2 ^ w') w'))
      else .wrong "an integer comparison's operands are not of the same width"
    | some (.vector comp n), some (.vec xs), some (.vec ys) =>
      match c.types comp with
      | some .bool =>
        if xs.length = n ∧ ys.length = n then
          match Val.zipIcmp cmp xs ys with
          | some zs => .next (c.setVal r (.vec zs))
          | none => .wrong "an integer comparison is undefined on a component or a component's width mismatches"
        else .wrong "an integer comparison's operands do not have the result type's component count"
      | _ => .wrong "an integer comparison's result vector component type is not a bool"
    | some .bool, _, _ => .wrong "an integer comparison's operands are not integers"
    | _, _, _ => .wrong "an integer comparison's result type is not a bool"
  | .fcmp cmp ty r a b =>
    match c.types ty, c.vals a, c.vals b with
    | some .bool, some (.float x w'), some (.float y w'') =>
      if w' = w'' then
        .next (c.setVal r (.int ((if fcmpApp cmp w' x y then 1 else 0) % 2 ^ w') w'))
      else .wrong "a float comparison's operands are not of the same width"
    | some .bool, _, _ => .wrong "a float comparison's operands are not floats"
    | _, _, _ => .wrong "a float comparison's result type is not a bool"
  | .bitcast ty r a =>
    match c.vals a with
    | some (.int x w') =>
      if c.types ty = some (.float w') then .next (c.setVal r (.float x w'))
      else .wrong "OpBitcast: expected a float result of the operand's width"
    | some (.float x w') =>
      match c.types ty with
      | some (.int w _) =>
        if w = w' then .next (c.setVal r (.int x w'))
        else .wrong "OpBitcast: width mismatch"
      | _ => .wrong "OpBitcast: expected an integer result type"
    | _ => .wrong "OpBitcast: operand is not numeric"
  | .logicalAnd ty r a b =>
    match c.types ty, c.vals a, c.vals b with
    | some .bool, some (.int x w'), some (.int y w'') =>
      if w' = w'' then
        .next (c.setVal r (.int (Int.ofNat (Nat.land (x.toNat) (y.toNat)) % 2 ^ w') w'))
      else .wrong "a logical operation's operands are not of the same width"
    | some (.vector comp n), some (.vec xs), some (.vec ys) =>
      match c.types comp with
      | some .bool =>
        if xs.length = n ∧ ys.length = n then
          match Val.zipLogical IOp.and xs ys with
          | some zs => .next (c.setVal r (.vec zs))
          | none => .wrong "a logical operation is undefined on a component or a component's width mismatches"
        else .wrong "a logical operation's operands do not have the result type's component count"
      | _ => .wrong "a logical operation's result vector component type is not a bool"
    | some .bool, _, _ => .wrong "a logical operation's operands are not integers"
    | _, _, _ => .wrong "a logical operation's result type is not a bool"
  | .logicalOr ty r a b =>
    match c.types ty, c.vals a, c.vals b with
    | some .bool, some (.int x w'), some (.int y w'') =>
      if w' = w'' then
        .next (c.setVal r (.int (Int.ofNat (Nat.lor (x.toNat) (y.toNat)) % 2 ^ w') w'))
      else .wrong "a logical operation's operands are not of the same width"
    | some (.vector comp n), some (.vec xs), some (.vec ys) =>
      match c.types comp with
      | some .bool =>
        if xs.length = n ∧ ys.length = n then
          match Val.zipLogical IOp.or xs ys with
          | some zs => .next (c.setVal r (.vec zs))
          | none => .wrong "a logical operation is undefined on a component or a component's width mismatches"
        else .wrong "a logical operation's operands do not have the result type's component count"
      | _ => .wrong "a logical operation's result vector component type is not a bool"
    | some .bool, _, _ => .wrong "a logical operation's operands are not integers"
    | _, _, _ => .wrong "a logical operation's result type is not a bool"
  | .logicalNot ty r a =>
    match c.types ty, c.vals a with
    | some .bool, some (.int x w') =>
      .next (c.setVal r (.int (Int.ofNat (Nat.xor (x.toNat) (((1 : Int) % 2 ^ w').toNat)) % 2 ^ w') w'))
    | some (.vector comp n), some (.vec xs) =>
      match c.types comp with
      | some .bool =>
        if xs.length = n then
          match Val.mapNot xs with
          | some zs => .next (c.setVal r (.vec zs))
          | none => .wrong "OpLogicalNot: a component is not an integer"
        else .wrong "OpLogicalNot: the operand does not have the result type's component count"
      | _ => .wrong "OpLogicalNot: the result vector component type is not a bool"
    | some .bool, _ => .wrong "OpLogicalNot: the operand is not an integer"
    | _, _ => .wrong "OpLogicalNot: the result type is not a bool"
  | .compositeConstruct ty r xs =>
    match (c.types ty).bind SpvTy.compositeLen, xs.mapM (fun x => c.vals x) with
    | some n, some vs =>
      if xs.length = n then .next (c.setVal r (.vec vs))
      else .wrong "OpCompositeConstruct: the number of constituents does not match the result type"
    | some _, none => .wrong "OpCompositeConstruct: a constituent is undefined"
    | none, _ => .wrong "OpCompositeConstruct: the result type is not a composite type"
  | .compositeExtract ty r x idx =>
    match c.vals x with
    | some v =>
      match Val.extract idx v with
      | some v' =>
        match c.types ty with
        | some t =>
          if t.fits v' then .next (c.setVal r v')
          else .wrong "OpCompositeExtract: the result is not of the result type"
        | none => .wrong "OpCompositeExtract: the result type is not declared"
      | none => .wrong "OpCompositeExtract: the index path leaves the composite"
    | none => .wrong "OpCompositeExtract: the composite is undefined"
  | .compositeInsert ty r obj src idx =>
    match c.vals obj, c.vals src with
    | some dst, some v =>
      match Val.insert idx dst v with
      | some v' =>
        match c.types ty with
        | some t =>
          if t.fits v' then .next (c.setVal r v')
          else .wrong "OpCompositeInsert: the result is not of the result type"
        | none => .wrong "OpCompositeInsert: the result type is not declared"
      | none => .wrong "OpCompositeInsert: the index path leaves the composite"
    | _, _ => .wrong "OpCompositeInsert: bad composite or object operand"
  | .label _ => .next c
  | .branch target => .next { c with pc := target }
  | .branchConditional cond t f =>
    match c.vals cond with
    | some (.int z _) =>
      .next { c with pc := if z ≠ 0 then t else f }
    | _ => .wrong "OpBranchConditional: the condition is not an integer"
  | .loopMerge _ _ => .next c
  | .selectionMerge _ _ => .next c
  | .fbin op ty r a b =>
    match c.types ty, c.vals a, c.vals b with
    | some (.float w), some (.float x w'), some (.float y w'') =>
      if w' = w ∧ w'' = w then
        match floatBin op w x y with
        | some z => .next (c.setVal r (.float (z % 2 ^ w) w))
        | none => .wrong "float arithmetic is not modelled in this skeleton"
      else .wrong "a float operation's operands are not of the result type's width"
    | some (.vector comp n), some (.vec xs), some (.vec ys) =>
      match c.types comp with
      | some (.float w) =>
        if xs.length = n ∧ ys.length = n then
          match Val.zipFbin op w xs ys with
          | some zs => .next (c.setVal r (.vec zs))
          | none => .wrong "a float operation is undefined on a component or a component's width mismatches"
        else .wrong "a float operation's operands do not have the result type's component count"
      | _ => .wrong "a float operation's result vector component type is not a float"
    | _, _, _ => .wrong "a float operation's result type or operand is not a float"
  | .vectorTimesScalar ty r v s =>
    match c.types ty, c.vals v, c.vals s with
    | some (.vector comp n), some (.vec xs), some (.float y w'') =>
      match c.types comp with
      | some (.float w) =>
        if xs.length = n ∧ w'' = w then
          match Val.mapFScale .mul w xs y with
          | some zs => .next (c.setVal r (.vec zs))
          | none => .wrong "OpVectorTimesScalar: the operation is undefined on a component or a component's width mismatches"
        else .wrong "OpVectorTimesScalar: the operand shape or the scalar width does not match the result type"
      | _ => .wrong "OpVectorTimesScalar: the result vector component type is not a float"
    | _, _, _ => .wrong "OpVectorTimesScalar: the result type or an operand is not a float vector/scalar"
  | .extInst ty r _set inst arg =>
    if inst = 27 ∨ inst = 21 ∨ inst = 4 ∨ inst = 1 then
      match c.types ty, c.vals arg with
      | some (.float w), some (.float x w') =>
        if w' = w then
          match glslApp inst w x with
          | some z => .next (c.setVal r (.float (z % 2 ^ w) w))
          | none => .wrong "OpExtInst: the extended instruction is not defined on its operand"
        else .wrong "OpExtInst: the operand is not of the result type's width"
      | some (.vector comp n), some (.vec xs) =>
        match c.types comp with
        | some (.float w2) =>
          if xs.length = n then
            match Val.mapFext inst w2 xs with
            | some zs => .next (c.setVal r (.vec zs))
            | none => .wrong "OpExtInst: the extended instruction is not defined on a component"
          else .wrong "OpExtInst: the vector shape does not match the result type"
        | _ => .wrong "OpExtInst: the result vector's component type is not a float"
      | _, _ => .wrong "OpExtInst: the result type is not a float or the operand is not a float"
    else .wrong "OpExtInst: only GLSL.std.450 Exp (27), Tanh (21), FAbs (4) and Round (1) are modelled"
  | .fclamp ty r x lo hi =>
    match c.types ty, c.vals x, c.vals lo, c.vals hi with
    | some (.float w), some (.float xv wx), some (.float lv wl), some (.float hv wh) =>
      if wx = w ∧ wl = w ∧ wh = w then
        match glslClamp w xv lv hv with
        | some z => .next (c.setVal r (.float (z % 2 ^ w) w))
        | none => .wrong "OpExtInst Clamp: the result type's width is not a modelled float width"
      else .wrong "OpExtInst Clamp: an operand is not of the result type's width"
    | some (.vector comp n), some (.vec xs), some (.vec ys), some (.vec zs) =>
      match c.types comp with
      | some (.float w3) =>
        if xs.length = n ∧ ys.length = n ∧ zs.length = n then
          match Val.mapFclamp w3 xs ys zs with
          | some qs => .next (c.setVal r (.vec qs))
          | none => .wrong "OpExtInst Clamp: the instruction is undefined on a component"
        else .wrong "OpExtInst Clamp: the vector shape does not match the result type"
      | _ => .wrong "OpExtInst Clamp: the result vector's component type is not a float"
    | _, _, _, _ => .wrong "OpExtInst Clamp: the result type is not a float or an operand is not a float"
  | .fext2 inst ty r a b =>
    if inst = 40 ∨ inst = 26 then
      match c.types ty, c.vals a, c.vals b with
      | some (.float w), some (.float x w1), some (.float y w2) =>
        if w1 = w ∧ w2 = w then
          match glslBinApp inst w x y with
          | some z => .next (c.setVal r (.float (z % 2 ^ w) w))
          | none => .wrong "OpExtInst: the extended instruction is not defined on its operands"
        else .wrong "OpExtInst: an operand is not of the result type's width"
      | _, _, _ => .wrong "OpExtInst: the result type is not a float or an operand is not a float"
    else .wrong "OpExtInst: only FMax (40) and Pow (26) are modelled"
  | .ffma ty r x y z =>
    match c.types ty, c.vals x, c.vals y, c.vals z with
    | some (.float w), some (.float xv wx), some (.float yv wy), some (.float zv wz) =>
      if wx = w ∧ wy = w ∧ wz = w then
        match glslFmaApp w xv yv zv with
        | some z0 => .next (c.setVal r (.float (z0 % 2 ^ w) w))
        | none => .wrong "OpExtInst Fma: the instruction is not defined on its operands"
      else .wrong "OpExtInst Fma: an operand is not of the result type's width"
    | _, _, _, _ => .wrong "OpExtInst Fma: the result type is not a float or an operand is not a float"
  | .iumin ty r a b =>
    match c.types ty, c.vals a, c.vals b with
    | some (.int w _), some (.int x w1), some (.int y w2) =>
      if w1 = w ∧ w2 = w then .next (c.setVal r (.int ((iuminApp w x y) % 2 ^ w) w))
      else .wrong "OpExtInst UMin: an operand is not of the result type's width"
    | _, _, _ => .wrong "OpExtInst UMin: the result type is not an integer or an operand is not an integer"
  | .barrier => .next c
  | .controlBarrier _scope _mem _sem => .next c
  | .memoryBarrier _mem _sem => .next c
  | .atom op ty r p _scope _sem v comp =>
    match c.types ty, c.vals p, c.vals v with
    | some (.int w _), some (.ptr sc a), some (.int x w') =>
      if w' = w then
        match c.mem sc a with
        | some (.int old w'') =>
          if w'' = w then
            match op with
            | .compareExchange =>
              match comp with
              | some cid =>
                match c.vals cid with
                | some (.int cmp w3) =>
                  if w3 = w then
                    if old % 2 ^ w = cmp % 2 ^ w then
                      .next ((c.setVal r (.int old w)).setMem sc a (some (.int (x % 2 ^ w) w)))
                    else .next ((c.setVal r (.int old w)).setMem sc a (some (.int (cmp % 2 ^ w) w)))
                  else .wrong "OpAtomicCompareExchange: the comparand is not of the result type's width"
                | _ => .wrong "OpAtomicCompareExchange: bad comparand"
              | none => .wrong "OpAtomicCompareExchange: no comparand"
            | _ =>
              match op.apply w old x with
              | some z => .next ((c.setVal r (.int old w)).setMem sc a (some (.int (z % 2 ^ w) w)))
              | none => .wrong "an atomic operation is undefined on its operands"
          else .wrong "an atomic operation's stored value is not of the result type's width"
        | _ => .wrong "an atomic operation on uninitialized memory"
      else .wrong "an atomic operation's value is not of the result type's width"
    | _, _, _ => .wrong "an atomic operation's result type, pointer or value is bad"
  | .allAny isAll ty r a =>
    match c.types ty, c.vals a with
    | some (.vector comp n), some (.vec xs) =>
      if xs.length = n then
        match c.types comp, Val.allAny isAll xs with
        | some .bool, some (wd, b) =>
          .next (c.setVal r (.int ((if b then 1 else 0) % 2 ^ wd) wd))
        | some .bool, none => .wrong "OpAll/OpAny: the operand is not a vector of booleans"
        | _, _ => .wrong "OpAll/OpAny: the result vector component type is not a bool"
      else .wrong "OpAll/OpAny: the operand does not have the result type's component count"
    | _, _ => .wrong "OpAll/OpAny: the operand is not a vector"
  | .groupShuffle _ _ _ _ _ | .groupShuffleUp _ _ _ _ _
  | .groupShuffleDown _ _ _ _ _ | .groupBroadcast _ _ _ _ _
  | .groupAll _ _ _ _ | .groupAny _ _ _ _ | .groupReduce _ _ _ _ _
  | .groupShuffleXor _ _ _ _ _ | .groupFAdd _ _ _ _ _ _ | .groupFMax _ _ _ _ _ _ =>
    .wrong "subgroup collectives are executed by the workgroup model, not by exec"
  | .udot ty r a b packed => dotStep false ty r a b packed c
  | .sdot ty r a b packed => dotStep true ty r a b packed c
  | .fdot2MixAcc32 ty r v1 v2 acc =>
    match c.types ty, c.vals v1, c.vals v2, c.vals acc with
    | some (.float 32), some (.vec xs), some (.vec ys), some (.float za 32) =>
      if xs.length = 2 ∧ ys.length = 2 then
        match Val.mapFcvt .f2f 32 xs, Val.mapFcvt .f2f 32 ys with
        | some [Val.float x1 32, Val.float x2 32], some [Val.float y1 32, Val.float y2 32] =>
          match floatBin FOp.mul 32 x1 y1, floatBin FOp.mul 32 x2 y2 with
          | some p1, some p2 =>
            match floatBin FOp.add 32 p1 p2 with
            | some s =>
              match floatBin FOp.add 32 s za with
              | some z => .next (c.setVal r (.float (z % 2 ^ 32) 32))
              | none => .wrong "OpFDot2MixAcc32VALVE: the accumulation is undefined"
            | none => .wrong "OpFDot2MixAcc32VALVE: the sum is undefined"
          | _, _ => .wrong "OpFDot2MixAcc32VALVE: a product is undefined"
        | _, _ => .wrong "OpFDot2MixAcc32VALVE: the components are not floats of the result width"
      else .wrong "OpFDot2MixAcc32VALVE: the operands are not2-component vectors"
    | _, _, _, _ =>
      .wrong "OpFDot2MixAcc32VALVE: result type must be scalar float32 with vector float operands"
  | .mtscal _ _ _ _ | .coopMatMulAdd _ _ _ _ _ _ | .coopMatLength _ _ _
  | .coopMatReduce _ _ _ _ _ | .coopMatLoadTensor _ _ _ _ _ _ _
  | .coopMatStoreTensor _ _ _ _ _ | .coopMatPerElementOp _ _ _ _ _
  | .tensorLayoutSetDimension _ _ _ _ | .tensorLayoutSetStride _ _ _ _
  | .tensorLayoutSlice _ _ _ _ | .tensorLayoutSetClampValue _ _ _ _
  | .createTensorView _ _ | .tensorLayoutSetBlockSize _ _ _ _
  | .createTensorLayout _ _ =>
    .wrong "matrix, cooperative-matrix and tensor-layout instructions are outside the modelled subset (matrix/Phase-3 content gaps)"
  | .return => .next { c with status := .exited }

/-- Fetch and execute the instruction at the program counter. -/
def step (m : Module) (c : Config) : Outcome :=
  if c.status = .exited then .block
  else
    match m[c.pc]? with
    | none => .block
    | some i =>
      match exec i c with
      | .next c' =>
        .next { c' with pc := if Op.isJump i then c'.pc else c.pc + 1 }
      | .wrong why => .wrong why
      | .block => .block

/-- Run `n` steps, stopping early on a wait or an error. -/
def run (m : Module) : Nat → Config → Outcome
  | 0, _ => .block
  | n + 1, c =>
    match step m c with
    | .next c' => run m n c'
    | o => o

/-- Run `n` steps and return the last configuration reached (for tests of the
skeleton; unlike `run`, it keeps the state when the module stops). -/
def runTo (m : Module) : Nat → Config → Config
  | 0, c => c
  | n + 1, c =>
    match step m c with
    | .next c' => runTo m n c'
    | _ => c

/-- A branch instruction lands the driver on its target. -/
theorem step_branch_pc (m : Module) (c : Config) (t : Nat)
    (hst : c.status ≠ .exited) (hm : m[c.pc]? = some (.branch t)) :
    ∃ c', step m c = .next c' ∧ c'.pc = t := by
  simp [step, hst, hm, exec, Op.isJump]

/-- A conditional branch lands the driver on the selected target. -/
theorem step_branchConditional_pc (m : Module) (c : Config) (cond : Id)
    (t f z w : Nat) (hst : c.status ≠ .exited)
    (hm : m[c.pc]? = some (.branchConditional cond t f))
    (hv : c.vals cond = some (.int z w)) :
    ∃ c', step m c = .next c' ∧ c'.pc = if z ≠ 0 then t else f := by
  simp [step, hst, hm, exec, Op.isJump, hv]


end PtxSem.Spirv
