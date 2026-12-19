module

public import PtxSem.Spirv.Semantics

@[expose] public section

/-! First theorems about the SPIR-V skeleton (`PtxSem.Spirv.Semantics`): the
step relation is deterministic, an integer add instruction computes the
modular sum of its operands, a store followed by a load returns the stored
value, and a concrete four-instruction module computes `7 + 9 = 16`.

These are small lemmas about the skeleton's own definitions. They do not say
anything yet about SPIR-V's workgroup or memory-model semantics. -/

namespace PtxSem.Spirv

/-- A one-step execution has at most one successor. -/
theorem step_deterministic {m : Module} {c c₁ c₂ : Config}
    (h₁ : step m c = .next c₁) (h₂ : step m c = .next c₂) : c₁ = c₂ := by
  rw [h₁] at h₂
  cases h₂
  rfl

/-- Two runs of the same fuel from the same state end in the same state. -/
theorem run_deterministic (m : Module) (n : Nat) :
    ∀ {c c₁ c₂ : Config}, run m n c = .next c₁ → run m n c = .next c₂ → c₁ = c₂ := by
  induction n with
  | zero => intro c c₁ c₂ h₁ _; cases h₁
  | succ n ih =>
    intro c c₁ c₂ h₁ h₂
    cases h : step m c with
    | next c' =>
      simp only [run, h] at h₁ h₂
      exact ih h₁ h₂
    | wrong why =>
      simp only [run, h] at h₁
      cases h₁
    | block =>
      simp only [run, h] at h₁
      cases h₁

/-- `OpIAdd` of two `w`-bit integers: the result is the modular sum. -/
theorem exec_ibin_add {c : Config} {ty r a b : Id} {w : Nat} {s : Bool} {x y : Int}
    (hty : c.types ty = some (.int w s))
    (ha : c.vals a = some (.int x w))
    (hb : c.vals b = some (.int y w)) :
    exec (.ibin .add ty r a b) c = .next (c.setVal r (.int ((x + y) % 2 ^ w) w)) := by
  simp [exec, intBin, hty, ha, hb]

/-- The modular sum does not depend on the representatives of its operands. -/
theorem add_emod_two_pow (w : Nat) (x y : Int) :
    (x + y) % (2 : Int) ^ w = (x % (2 : Int) ^ w + y % (2 : Int) ^ w) % (2 : Int) ^ w :=
  Int.add_emod x y ((2 : Int) ^ w)

/-- `OpStore` of a value into a pointer's cell. -/
theorem exec_store {c : Config} {p v : Id} {sc : StorageClass} {a : Nat} {x : Val}
    (hp : c.vals p = some (.ptr sc a)) (hv : c.vals v = some x) :
    exec (.store p v) c = .next (c.setMem sc a (some x)) := by
  simp [exec, hp, hv]

/-- `OpLoad` of a stored value of the result type. -/
theorem exec_load {c : Config} {ty r p : Id} {t : SpvTy} {sc : StorageClass} {a : Nat} {x : Val}
    (ht : c.types ty = some t) (hp : c.vals p = some (.ptr sc a))
    (hm : c.mem sc a = some x) (hf : t.fits x = true) :
    exec (.load ty r p) c = .next (c.setVal r x) := by
  simp [exec, ht, hp, hm, hf]

/-- A store followed by a load of the same pointer returns the stored value. -/
theorem exec_store_load {c : Config} {p v ty r : Id} {t : SpvTy} {sc : StorageClass} {a : Nat}
    {x : Val} (hp : c.vals p = some (.ptr sc a)) (hv : c.vals v = some x)
    (ht : c.types ty = some t) (hf : t.fits x = true) :
    exec (.store p v) c = .next (c.setMem sc a (some x)) ∧
      exec (.load ty r p) (c.setMem sc a (some x)) = .next ((c.setMem sc a (some x)).setVal r x) := by
  refine ⟨exec_store hp hv, ?_⟩
  exact exec_load ht hp (updMem_same c.mem sc a (some x)) hf

/-- A module computing `7 + 9` into id 3. -/
def prog : Module :=
  #[.typeInt 0 32 false, .constantInt 0 1 7, .constantInt 0 2 9, .ibin .add 0 3 1 2]

/-- The empty initial state. -/
def initial : Config := {}

/-- The four instructions compute `16` into id 3. -/
theorem prog_computes : (runTo prog 4 initial).vals 3 = some (.int 16 32) := by
  rfl


/-- `OpTypeVector` with a positive element count declares the vector
type. -/
theorem exec_typeVector {c : Config} {ty comp : Id} {n : Nat} (hn : n ≠ 0) :
    exec (.typeVector ty comp n) c = .next (c.setTy ty (.vector comp n)) := by
  simp [exec, hn]

/-- `OpTypeVector` with a zero element count is invalid. -/
theorem exec_typeVector_zero {c : Config} {ty comp : Id} :
    exec (.typeVector ty comp 0) c =
      .wrong "OpTypeVector: the element count must be positive" := by
  simp [exec]

/-- `OpTypeArray` with a positive length declares the array type. -/
theorem exec_typeArray {c : Config} {ty elem : Id} {len : Nat} (hl : len ≠ 0) :
    exec (.typeArray ty elem len) c = .next (c.setTy ty (.array elem len)) := by
  simp [exec, hl]

/-- `OpTypeArray` with a zero length is invalid. -/
theorem exec_typeArray_zero {c : Config} {ty elem : Id} :
    exec (.typeArray ty elem 0) c =
      .wrong "OpTypeArray: the element count must be positive" := by
  simp [exec]

/-- `OpTypeMatrix` with a positive column count declares the matrix
type. -/
theorem exec_typeMatrix {c : Config} {ty col : Id} {n : Nat} (hn : n ≠ 0) :
    exec (.typeMatrix ty col n) c = .next (c.setTy ty (.matrix col n)) := by
  simp [exec, hn]

/-- `OpTypeMatrix` with a zero column count is invalid. -/
theorem exec_typeMatrix_zero {c : Config} {ty col : Id} :
    exec (.typeMatrix ty col 0) c =
      .wrong "OpTypeMatrix: the column count must be positive" := by
  simp [exec]

/-- A componentwise integer operation whose operand does not have the
result vector's component count reports `wrong`. -/
theorem exec_ibin_vector_count {c : Config} {op : IOp} {ty r a b comp : Id}
    {n w : Nat} {sg : Bool} {xs ys : List Val}
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.int w sg))
    (ha : c.vals a = some (.vec xs)) (hb : c.vals b = some (.vec ys))
    (hlen : xs.length ≠ n) :
    exec (.ibin op ty r a b) c =
      .wrong "an integer operation's operands do not have the result type's component count" := by
  simp [exec, hty, htc, ha, hb, hlen]

/-- A componentwise logical operation whose operand does not have the
result vector's component count reports `wrong`. -/
theorem exec_logicalAnd_vector_count {c : Config} {ty r a b comp : Id}
    {n : Nat} {xs ys : List Val}
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : c.vals a = some (.vec xs)) (hb : c.vals b = some (.vec ys))
    (hlen : xs.length ≠ n) :
    exec (.logicalAnd ty r a b) c =
      .wrong "a logical operation's operands do not have the result type's component count" := by
  simp [exec, hty, htc, ha, hb, hlen]

/-- A componentwise logical operation whose operand does not have the
result vector's component count reports `wrong`. -/
theorem exec_logicalOr_vector_count {c : Config} {ty r a b comp : Id}
    {n : Nat} {xs ys : List Val}
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : c.vals a = some (.vec xs)) (hb : c.vals b = some (.vec ys))
    (hlen : xs.length ≠ n) :
    exec (.logicalOr ty r a b) c =
      .wrong "a logical operation's operands do not have the result type's component count" := by
  simp [exec, hty, htc, ha, hb, hlen]

/-- A componentwise logical negation whose operand does not have the
result vector's component count reports `wrong`. -/
theorem exec_logicalNot_vector_count {c : Config} {ty r x comp : Id}
    {n : Nat} {xs : List Val}
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (hx : c.vals x = some (.vec xs))
    (hlen : xs.length ≠ n) :
    exec (.logicalNot ty r x) c =
      .wrong "OpLogicalNot: the operand does not have the result type's component count" := by
  simp [exec, hty, htc, hx, hlen]

/-- A componentwise integer comparison whose operand does not have the
result vector's component count reports `wrong`. -/
theorem exec_icmp_vector_count {c : Config} {cmp : ICmp} {ty r a b comp : Id}
    {n : Nat} {xs ys : List Val}
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some .bool)
    (ha : c.vals a = some (.vec xs)) (hb : c.vals b = some (.vec ys))
    (hlen : xs.length ≠ n) :
    exec (.icmp cmp ty r a b) c =
      .wrong "an integer comparison's operands do not have the result type's component count" := by
  simp [exec, hty, htc, ha, hb, hlen]

/-- An `OpAll`/`OpAny` whose operand does not have the result vector's
component count reports `wrong`. -/
theorem exec_allAny_vector_count {c : Config} {isAll : Bool} {ty r a comp : Id}
    {n : Nat} {xs : List Val}
    (hty : c.types ty = some (.vector comp n))
    (ha : c.vals a = some (.vec xs))
    (hlen : xs.length ≠ n) :
    exec (.allAny isAll ty r a) c =
      .wrong "OpAll/OpAny: the operand does not have the result type's component count" := by
  simp [exec, hty, ha, hlen]

/-- An `OpAll`/`OpAny` whose result type is not a vector reports `wrong`. -/
theorem exec_allAny_no_type {c : Config} {isAll : Bool} {ty r a : Id}
    (h : c.types ty = none) :
    exec (.allAny isAll ty r a) c =
      .wrong "OpAll/OpAny: the operand is not a vector" := by
  simp [exec, h]

/-- An `OpAll`/`OpAny` whose vector's component type is not a bool reports
`wrong`. -/
theorem exec_allAny_no_bool_type {c : Config} {isAll : Bool} {ty r a comp : Id}
    {n : Nat} {xs : List Val}
    (hty : c.types ty = some (.vector comp n))
    (ha : c.vals a = some (.vec xs))
    (hlen : xs.length = n)
    (htc : c.types comp = none) :
    exec (.allAny isAll ty r a) c =
      .wrong "OpAll/OpAny: the result vector component type is not a bool" := by
  simp [exec, hty, ha, hlen, htc]

/-- An `OpAll`/`OpAny` whose operand has a non-integer component reports
`wrong`. -/
theorem exec_allAny_no_bools {c : Config} {isAll : Bool} {ty r a comp : Id}
    {n : Nat} {xs : List Val}
    (hty : c.types ty = some (.vector comp n))
    (ha : c.vals a = some (.vec xs))
    (hlen : xs.length = n)
    (htc : c.types comp = some .bool)
    (hval : Val.allAny isAll xs = none) :
    exec (.allAny isAll ty r a) c =
      .wrong "OpAll/OpAny: the operand is not a vector of booleans" := by
  simp [exec, hty, ha, hlen, htc, hval]

/-- A multi-index access chain reports `wrong` (the subset models
single-index chains; nested and struct descent are not modelled). -/
theorem exec_accessChain_multi_index {c : Config} {ty r base i j : Id}
    {sc : StorageClass} {pointee : Id} {a : Nat}
    (hty : c.types ty = some (.pointer sc pointee))
    (hb : c.vals base = some (.ptr sc a)) :
    exec (.accessChain ty r base [i, j]) c =
      .wrong "OpAccessChain: only single-index access chains are modelled" := by
  simp [exec, hty, hb]

/-- An access chain whose result type is not a pointer reports `wrong`. -/
theorem exec_accessChain_no_type {c : Config} {ty r base ix : Id}
    (hty : c.types ty = none) :
    exec (.accessChain ty r base [ix]) c =
      .wrong "OpAccessChain: the result type is not a pointer or the base is undefined" := by
  simp [exec, hty]

/-- A componentwise float operation whose operand does not have the
result vector's component count reports `wrong`. -/
theorem exec_fbin_vector_count {c : Config} {op : FOp} {ty r a b comp : Id}
    {n w : Nat} {xs ys : List Val}
    (hty : c.types ty = some (.vector comp n))
    (htc : c.types comp = some (.float w))
    (ha : c.vals a = some (.vec xs)) (hb : c.vals b = some (.vec ys))
    (hlen : xs.length ≠ n) :
    exec (.fbin op ty r a b) c =
      .wrong "a float operation's operands do not have the result type's component count" := by
  simp [exec, hty, htc, ha, hb, hlen]

/-- An extended instruction other than GLSL.std.450 `Exp` (27) or `Tanh` (21)
reports `wrong`. -/
theorem exec_extInst_unsupported {c : Config} {ty r set arg : Id} {inst : Nat}
    (h : inst ≠ 27) (h2 : inst ≠ 21) (h3 : inst ≠ 4) (h4 : inst ≠ 1) :
    exec (.extInst ty r set inst arg) c =
      .wrong "OpExtInst: only GLSL.std.450 Exp (27), Tanh (21), FAbs (4) and Round (1) are modelled" := by
  simp [exec, h, h2, h3, h4]

/-- An extended instruction whose result type is not a float reports `wrong`. -/
theorem exec_extInst_no_type {c : Config} {ty r set arg : Id}
    (h : c.types ty = none) :
    exec (.extInst ty r set 27 arg) c =
      .wrong "OpExtInst: the result type is not a float or the operand is not a float" := by
  simp [exec, h]

/-- A `Clamp` whose result type is not a float or an operand is not a float
reports `wrong`. -/
theorem exec_fclamp_no_type {c : Config} {ty r x lo hi : Id}
    (h : c.types ty = none) :
    exec (.fclamp ty r x lo hi) c =
      .wrong "OpExtInst Clamp: the result type is not a float or an operand is not a float" := by
  simp [exec, h]

/-- A `Clamp` at a width the float model does not cover reports `wrong`. -/
theorem exec_fclamp_bad_width {c : Config} {ty r x lo hi : Id} {w : Nat}
    {xv lv hv : Int} {wx wl wh : Nat}
    (hty : c.types ty = some (.float w))
    (hx : c.vals x = some (.float xv wx)) (hl : c.vals lo = some (.float lv wl))
    (hh : c.vals hi = some (.float hv wh))
    (hw : wx = w ∧ wl = w ∧ wh = w)
    (hfw : ftyOfWidth w = none) :
    exec (.fclamp ty r x lo hi) c =
      .wrong "OpExtInst Clamp: the result type's width is not a modelled float width" := by
  simp [exec, hty, hx, hl, hh, hw, hfw, glslClamp, glslClampCore]

/-- A float conversion whose result type is not a float reports `wrong`. -/
theorem exec_fconvert_no_type {c : Config} {ty r a : Id} {wd : Nat}
    (h : c.types ty = none) :
    exec (.fconvert ty r a wd) c =
      .wrong "OpFConvert: the result type is not a float or the operand is not a float" := by
  simp [exec, h]

/-- An unsigned-to-float conversion whose result type is not a float
reports `wrong`. -/
theorem exec_ufconvert_no_type {c : Config} {ty r a : Id} {wd : Nat}
    (h : c.types ty = none) :
    exec (.ufconvert ty r a wd) c =
      .wrong "OpConvertUToF: the result type is not a float or the operand is not an integer" := by
  simp [exec, h]

/-- A signed-to-float conversion whose result type is not a float
reports `wrong`. -/
theorem exec_sfconvert_no_type {c : Config} {ty r a : Id} {wd : Nat}
    (h : c.types ty = none) :
    exec (.sfconvert ty r a wd) c =
      .wrong "OpConvertSToF: the result type is not a float or the operand is not an integer" := by
  simp [exec, h]

/-- A float comparison whose result type is not a bool reports `wrong`. -/
theorem exec_fcmp_no_type {c : Config} {cmp : FCmp} {ty r a b : Id}
    (h : c.types ty = none) :
    exec (.fcmp cmp ty r a b) c =
      .wrong "a float comparison's result type is not a bool" := by
  simp [exec, h]

/-- A float negation whose result type is not a float reports `wrong`. -/
theorem exec_fneg_no_type {c : Config} {ty r a : Id}
    (h : c.types ty = none) :
    exec (.fneg ty r a) c =
      .wrong "OpFNegate: the result type is not a float or the operand is not a float" := by
  simp [exec, h]

/-- A binary GLSL.std.450 instruction outside `FMax`/`Pow` reports
`wrong`. -/
theorem exec_fext2_bad_inst {c : Config} {inst : Nat} {ty r a b : Id}
    (h : inst ≠ 40) (h2 : inst ≠ 26) :
    exec (.fext2 inst ty r a b) c =
      .wrong "OpExtInst: only FMax (40) and Pow (26) are modelled" := by
  simp only [exec]
  rw [if_neg (by
    intro hc
    rcases hc with hc | hc
    · exact h hc
    · exact h2 hc)]

/-- A binary GLSL.std.450 instruction whose result type is not a float
reports `wrong` (for the modelled instruction numbers). -/
theorem exec_fext2_no_type {c : Config} {inst : Nat} {ty r a b : Id}
    (h : c.types ty = none) (hi : inst = 40 ∨ inst = 26) :
    exec (.fext2 inst ty r a b) c =
      .wrong "OpExtInst: the result type is not a float or an operand is not a float" := by
  simp [exec, h, hi]

/-- A `Fma` whose result type is not a float reports `wrong`. -/
theorem exec_ffma_no_type {c : Config} {ty r x y z : Id}
    (h : c.types ty = none) :
    exec (.ffma ty r x y z) c =
      .wrong "OpExtInst Fma: the result type is not a float or an operand is not a float" := by
  simp [exec, h]

/-- A `UMin` whose result type is not an integer reports `wrong`. -/
theorem exec_iumin_no_type {c : Config} {ty r a b : Id}
    (h : c.types ty = none) :
    exec (.iumin ty r a b) c =
      .wrong "OpExtInst UMin: the result type is not an integer or an operand is not an integer" := by
  simp [exec, h]

/-- A dot product whose result type is not an integer or whose operand is
not a vector reports `wrong`. -/
theorem exec_dot_no_type {c : Config} {op : Op} {ty r a b : Id} {packed : Bool}
    (hop : op = .udot ty r a b packed ∨ op = .sdot ty r a b packed)
    (h : c.types ty = none) :
    exec op c =
      .wrong "a dot product's result type is not an integer or an operand is not a vector" := by
  rcases hop with h1 | h2
  · simp [exec, dotStep, h1, h]
  · simp [exec, dotStep, h2, h]

/-- A dot product whose operands do not have the same component count
reports `wrong`. -/
theorem exec_dot_len {c : Config} {op : Op} {ty r a b : Id} {packed : Bool}
    {w : Nat} {sg : Bool} {xs ys : List Val}
    (hop : op = .udot ty r a b packed ∨ op = .sdot ty r a b packed)
    (hty : c.types ty = some (.int w sg))
    (ha : c.vals a = some (.vec xs)) (hb : c.vals b = some (.vec ys))
    (hlen : xs.length ≠ ys.length) :
    exec op c =
      .wrong "a dot product's operands do not have the same component count" := by
  rcases hop with h1 | h2
  · simp [exec, dotStep, h1, hty, ha, hb, hlen]
  · simp [exec, dotStep, h2, hty, ha, hb, hlen]

end PtxSem.Spirv
