module

public import Mathlib.Data.Int.Basic

@[expose] public section

/-! SPIR-V instruction syntax for a small compute subset.

This is the syntax half of a first, bounded port of TensorLean's ISA layer to
SPIR-V (see `SPIRV_PORT.md` at the repository root). It follows the shape of
`PtxSem.Semantics.Syntax`: an instruction is an inductive datatype, types and
result ids are numbered (`Id`), and a module is a flat array of instructions.

The subset is the scalar core of a compute shader: type declarations, constants,
variables, loads and stores, integer and float arithmetic, workgroup barriers,
and a few atomics. It is deliberately small; vectors, control flow, cooperative
matrix operations and the Vulkan memory model are not modelled yet. -/

namespace PtxSem.Spirv

/-- A SPIR-V result id or type id: ids are numbered within a module. -/
abbrev Id := Nat

/-- Storage classes of the subset (SPIR-V `Storage Class`). -/
inductive StorageClass
  | function
  | private_
  | workgroup
  | uniform
  | storageBuffer
  | pushConstant
  | input
  | output
  | crossWorkgroup
  | image
  | physicalStorageBuffer
  deriving Repr, DecidableEq

/-- Execution and memory scopes (SPIR-V `Scope`), as Vulkan uses them. -/
inductive Scope
  | crossDevice
  | device
  | workgroup
  | subgroup
  | invocation
  | queueFamily
  deriving Repr, DecidableEq

/-- The scope of a `Scope` operand's value, `none` if it is not one. -/
def Scope.fromNat? : Nat → Option Scope
  | 0 => some .crossDevice
  | 1 => some .device
  | 2 => some .workgroup
  | 3 => some .subgroup
  | 4 => some .invocation
  | 5 => some .queueFamily
  | _ => none

/-- The `StorageClass` of a storage-class operand's value, `none` if the subset
does not model it (`UniformConstant`, `Generic`, `AtomicCounter`). SPIR-V's
numeric encoding: `Input`=1, `Uniform`=2, `Output`=3, `Workgroup`=4,
`CrossWorkgroup`=5, `Private`=6, `Function`=7, `PushConstant`=9, `Image`=11,
`StorageBuffer`=12, `PhysicalStorageBuffer`=5349. -/
def StorageClass.fromNat? : Nat → Option StorageClass
  | 1 => some .input
  | 2 => some .uniform
  | 3 => some .output
  | 4 => some .workgroup
  | 5 => some .crossWorkgroup
  | 6 => some .private_
  | 7 => some .function
  | 9 => some .pushConstant
  | 11 => some .image
  | 12 => some .storageBuffer
  | 5349 => some .physicalStorageBuffer
  | _ => none

/-- Memory semantics are a bit mask (SPIR-V `Memory Semantics`). -/
abbrev MemorySemantics := Nat

namespace MemorySemantics

def acquire : MemorySemantics := 0x2
def release : MemorySemantics := 0x4
def acquireRelease : MemorySemantics := 0x8
def sequentiallyConsistent : MemorySemantics := 0x10
def uniformMemory : MemorySemantics := 0x40
def subgroupMemory : MemorySemantics := 0x80
def workgroupMemory : MemorySemantics := 0x100
def crossWorkgroupMemory : MemorySemantics := 0x200
def imageMemory : MemorySemantics := 0x800
def outputMemory : MemorySemantics := 0x1000
def makeAvailable : MemorySemantics := 0x2000
def makeVisible : MemorySemantics := 0x4000
def volatile : MemorySemantics := 0x8000

/-- Whether bit `bit` is set in `m`. -/
def has (m bit : MemorySemantics) : Bool := m &&& bit ≠ 0

end MemorySemantics

/-- A SPIR-V type of the subset, as a type declaration gives it. -/
inductive SpvTy
  | void
  | bool
  | int (width : Nat) (signed : Bool)
  | float (width : Nat)
  | pointer (sc : StorageClass) (pointee : Id)
  /-- A vector of `n` elements of the component type `comp` (the
  component type id is stored unresolved, like `pointer`'s pointee). -/
  | vector (comp : Id) (n : Nat)
  /-- An array of `len` elements of the element type `elem` (the
  length is the resolved natural, like the subset's branch targets). -/
  | array (elem : Id) (len : Nat)
  /-- A matrix of `n` columns of the column type `col`. -/
  | matrix (col : Id) (n : Nat)
  deriving Repr, DecidableEq

/-- Integer binary operations of the subset (`OpIAdd` and friends). -/
inductive IOp
  | add
  | sub
  | mul
  | sdiv
  | udiv
  | smod
  | srem
  | umod
  | and
  | or
  | xor
  | shl
  | shr
  deriving Repr, DecidableEq

/-- Integer comparisons of the subset (`OpIEqual` and friends); the signed
variants interpret the (width-reduced) operands as two's-complement. -/
inductive ICmp
  | eq | ne
  | slt | sle | sgt | sge
  | ult | ule | ugt | uge
  deriving Repr, DecidableEq

/-- Float conversions of the subset: float→float (`OpFConvert`),
uint→float (`OpConvertUToF`) and sint→float (`OpConvertSToF`), the tag
each `SymExpr.cvtF` node records. -/
inductive FCvt
  | f2f | u2f | s2f
  deriving Repr, DecidableEq

/-- Float comparisons of the subset: the ordered `OpFOrd*` family plus
`une` for `OpFUnordNotEqual` (GLSL's `!=`, true on a NaN operand). -/
inductive FCmp
  | oeq | one | olt | ole | ogt | oge | une
  deriving Repr, DecidableEq

/-- Float binary operations of the subset (`OpFAdd` and friends). -/
inductive FOp
  | add
  | sub
  | mul
  | div
  deriving Repr, DecidableEq

/-- Atomic operations of the subset (`OpAtomicIAdd` and friends). -/
inductive AtomOp
  | iadd
  | isub
  | umin
  | umax
  | smin
  | smax
  | and
  | or
  | xor
  | exchange
  | compareExchange
  deriving Repr, DecidableEq

/-- A SPIR-V instruction of the subset.

The id conventions are SPIR-V's: `ty` is a result-type id, `id` the result id
(none for instructions without a result), and the operands are ids of earlier
results. `barrier` is `OpBarrier` (execution and memory scope workgroup,
acquire-release on workgroup memory, implied); `controlBarrier` and
`memoryBarrier` carry their scope and semantics operands. -/
inductive Op where
  | typeVoid (id : Id)
  | typeBool (id : Id)
  | typeInt (id : Id) (width : Nat) (signed : Bool)
  | typeFloat (id : Id) (width : Nat)
  | typePointer (id : Id) (sc : StorageClass) (pointee : Id)
  /-- `OpTypeVector`: declares a vector type of `n` (positive) elements
  of the component type. -/
  | typeVector (ty comp : Id) (n : Nat)
  /-- `OpTypeArray`: declares an array type of `len` (positive) elements
  of the element type. -/
  | typeArray (ty elem : Id) (len : Nat)
  /-- `OpTypeMatrix`: declares a matrix type of `n` (positive) columns of
  the column type. -/
  | typeMatrix (ty col : Id) (n : Nat)
  | constantInt (ty id : Id) (value : Int)
  | constantFloat (ty id : Id) (bits : Int)
  | variable (ty id : Id) (sc : StorageClass)
  | load (ty id ptr : Id)
  | store (ptr value : Id)
  /-- `OpSelect`: result is `obj1` if the condition is nonzero, else `obj2`. -/
  | select (ty r cond obj1 obj2 : Id)
  /-- `OpSNegate`: the two's-complement negation of an integer. -/
  | ineg (ty r a : Id)
  /-- `OpFNegate`: the float negation (the sign bit of the operand's
  pattern flipped; result type equals the operand type). -/
  | fneg (ty r a : Id)
  /-- `OpCopyObject`: the result is the operand. -/
  | copy (ty r a : Id)
  /-- `OpUConvert`: the operand reduced to the result's unsigned width. -/
  | uconvert (ty r a : Id)
  /-- `OpSConvert`: the operand reduced to the result's width (signedness-agnostic in this skeleton). -/
  | sconvert (ty r a : Id)
  /-- `OpFConvert`: the float operand re-encoded at the front-end-resolved
  result width `wd` (type resolution is a front-end concern, as for branch
  targets; `exec` checks `wd` against the result type). -/
  | fconvert (ty r a : Id) (wd : Nat)
  /-- `OpConvertUToF`: the unsigned operand value re-encoded as a float at
  the front-end-resolved result width `wd`. -/
  | ufconvert (ty r a : Id) (wd : Nat)
  /-- `OpConvertSToF`: the operand read as two's-complement and re-encoded
  as a float at the front-end-resolved result width `wd`. -/
  | sfconvert (ty r a : Id) (wd : Nat)
  /-- `OpConvertFToS`: the float operand converted to a signed integer,
  truncating toward zero. SPIR-V leaves the result undefined when the value
  is too large for the result type (and on NaN); the subset reports `wrong`
  on those inputs instead of choosing a value. The operand's float width is
  read from its stored pattern at `exec` (no front-end resolution needed). -/
  | ftos (ty r a : Id)
  /-- `OpShiftLeftLogical`: the first operand shifted left by the second. -/
  | shl (ty r a b : Id)
  | ibin (op : IOp) (ty id a b : Id)
  /-- `OpIEqual` and friends: the boolean result is represented as the
  integer 0/1 at the operands' width (the subset's representation of
  booleans; `OpSelect` reads its condition as a nonzero integer). -/
  | icmp (c : ICmp) (ty r a b : Id)
  /-- `OpFOrd*`/`OpFUnordNotEqual`: the boolean result is represented as
  the integer 0/1 at the operands' width (as for `icmp`; the result type
  is `Bool`). -/
  | fcmp (c : FCmp) (ty r a b : Id)
  /-- `OpBitcast`: the subset supports the tag-changing bitcasts between
  integers and floats at equal width (the bits are reinterpreted);
  identity and pointer bitcasts report `wrong`. -/
  | bitcast (ty r a : Id)
  /-- `OpLogicalAnd`/`OpLogicalOr`: logical operations on the subset's
  boolean representation (the integer 0/1); on those operands the
  bitwise `land`/`lor` formulas that the symbolic layer uses agree with
  the logical ones. -/
  | logicalAnd (ty r a b : Id)
  | logicalOr (ty r a b : Id)
  /-- `OpLogicalNot`: the logical negation of the 0/1 boolean
  representation (`xor` with 1). -/
  | logicalNot (ty r a : Id)
  /-- `OpAll`/`OpAny`: whether every (`isAll = true`) or some component of
  a boolean vector is nonzero; the result is the subset's integer 0/1 at
  the condition's component width. -/
  | allAny (isAll : Bool) (ty r a : Id)
  /-- `OpCompositeConstruct`: build a composite value (vector, array or
  matrix — all recorded as `Val.vec` in this skeleton) from its
  constituents; the result type must be a composite type whose length
  matches the number of constituents. -/
  | compositeConstruct (ty r : Id) (xs : List Id)
  /-- `OpCompositeExtract`: descend a composite by literal indices to a
  sub-value (any depth; the result must fit the result type). -/
  | compositeExtract (ty r x : Id) (idx : List Nat)
  /-- `OpCompositeInsert`: replace the sub-value at the literal indices
  inside a composite (any depth; the result must fit the result
  type). -/
  | compositeInsert (ty r obj src : Id) (idx : List Nat)
  /-- `OpAccessChain`: a pointer to an element of what the base pointer
  addresses. The subset models **single-index** chains with the model's
  element-granular addressing (each cell holds one element of the
  pointee type, so the result is `base + index`); multi-index chains
  are rejected by `exec` (recorded limitation — nested and struct
  descent are not modelled). -/
  | accessChain (ty r base : Id) (idxs : List Id)
  /-- `OpGroupNonUniformShuffle`: the value held by the invocation with the
  given id. A subgroup collective: the subset executes it in the workgroup
  model (which sees every invocation) and rejects it in the single-invocation
  `exec`. The id is read as a natural (a negative literal would read
  invocation 0; invalid modules are out of scope). -/
  | groupShuffle (ty r val scope id : Id)
  /-- `OpGroupNonUniformShuffleUp`: the value from `delta` invocations  earlier; when that would leave the group the invoking invocation's own
  value is used (SPIR-V leaves the out-of-range case undefined, so any
  refinement is sound). -/
  | groupShuffleUp (ty r val scope delta : Id)
  /-- `OpGroupNonUniformShuffleDown`: the value from `delta` invocations  later, with the same out-of-range convention as `groupShuffleUp`. -/
  | groupShuffleDown (ty r val scope delta : Id)
  /-- `OpGroupNonUniformBroadcast`: the value of the invocation with the
  given id — semantically the id-directed read of `groupShuffle`, kept as
  its own instruction because the SPIR-V opcode differs. -/
  | groupBroadcast (ty r val scope id : Id)
  /-- `OpGroupNonUniformAll`: `1` when every invocation in the group holds a
  nonzero integer at `value`, `0` otherwise. SPIR-V allows a bool or 32-bit
  int result; the subset stores the 32-bit int reading (the result type is
  not checked, as for the other collectives). -/
  | groupAll (ty r val scope : Id)
  /-- `OpGroupNonUniformAny`: `1` when some invocation in the group holds a
  nonzero integer at `value`, `0` otherwise (same result convention as
  `groupAll`). -/
  | groupAny (ty r val scope : Id)
  /-- `OpGroupNonUniformReduce`: the group operation is recorded as an
  encoded natural (`0` = Reduce, `1` = InclusiveScan, `2` = ExclusiveScan);
  the subset models the plain sum (`0`) at the 32-bit width and rejects the
  scans (recorded limitation). -/
  | groupReduce (ty r val scope : Id) (gop : Nat)
  /-- `OpGroupNonUniformShuffleXor`: the value of the invocation with id
  `i xor id` (the FA reduction tree; the model reads the mask from a
  register as for `groupShuffle`).

  **Hardware caveat (Bug #1, `flash_attn.comp:621-624`)**: a `f16vec4`
  `subgroupShuffleXor` is broken on AMD Windows RDNA2 and below — the packed
  4×f16 lane shuffle returns incorrect results. The GGML Vulkan backend works
  around it by shuffling the **full `vec4`** (widening to 32-bit lanes, doing
  the xor-shuffle, then repacking) instead of shuffling the `f16vec4` directly.
  The model here is width-agnostic: it reads the source invocation's value at
  `val` for the `i xor id` partner regardless of component type, so it matches
  the *workaround's* semantics (a correct xor-shuffle of the vector's value).
  On unaffected hardware the direct `f16vec4` shuffle and the widened workaround
  agree; on affected hardware only the workaround is correct, and the model
  describes that intended result. This is a hardware-specific defect in the
  AMD driver/ISA, not a SPIR-V semantic — the SPIR-V spec leaves
  `OpGroupNonUniformShuffleXor` well-defined for any vector type. -/
  | groupShuffleXor (ty r val scope id : Id)
  /-- `OpGroupNonUniformFAdd`/`OpGroupNonUniformFMax` with a
  `GroupOperation` (`0` = Reduce over the group, `3` = ClusteredReduce
  over the invoking invocation's cluster of the size in `cluster`; the
  scans report `wrong`, as for `groupReduce`). -/
  | groupFAdd (ty r val scope : Id) (gop : Nat) (cluster : Id)
  | groupFMax (ty r val scope : Id) (gop : Nat) (cluster : Id)
  /-- `OpExtInst`: an extended instruction from an imported instruction set.
  The subset models the single-operand GLSL.std.450 instructions `Exp` (27)
  and `Tanh` (21); the set operand is not checked (the subset assumes
  GLSL.std.450) and other instruction numbers are rejected by `exec`. -/
  | extInst (ty r set arg : Id) (inst : Nat)
  /-- A binary GLSL.std.450 instruction (`FMax` = 40, `Pow` = 26): two
  float operands, the instruction number recorded (as for `extInst`;
  the subset validates it in `exec`). -/
  | fext2 (inst : Nat) (ty r a b : Id)
  /-- `OpExtInst` GLSL.std.450 `Fma` (50): `x·y + z` computed exactly on
  the decoded values and rounded once — the fused multiply-add.
  Modelled as its own instruction (as `OpBarrier` and `fclamp`); the
  result type's width is taken from `exec`'s type lookup (scalar shape). -/
  | ffma (ty r x y z : Id)
  /-- `OpExtInst` GLSL.std.450 `UMin` (38): the unsigned minimum of two
  integer operands (its own instruction, as for `fclamp`). -/
  | iumin (ty r a b : Id)
  /-- `OpExtInst` GLSL.std.450 `Clamp` (43): `min(max(x, lo), hi)` on three
  float operands. Modelled as its own instruction — following `OpBarrier`,
  which SPIR-V defines as sugar for `OpControlBarrier` and the subset keeps
  as its own constructor — because the three operands do not fit
  `extInst`'s single-operand shape (scalar and vector component shapes;
  the result width comes from `exec`'s type lookup). -/
  | fclamp (ty r x lo hi : Id)
  /-- `OpUDot`: the unsigned integer dot product of two equal-length
  vectors (componentwise products summed, modulo the result width). The
  subset records the packed interpretation explicitly as a flag (SPIR-V
  derives it from the `DotProductInput*` capabilities, which the model does
  not track): `packed = false` sums the components directly and requires
  the result width to equal the component width; `packed = true` treats
  each component as a32-bit word of four bytes (the `dotPacked4x8EXT`
  4×8 packed form) with unsigned bytes. -/
  | udot (ty r a b : Id) (packed : Bool)
  /-- `OpSDot`: the signed integer dot product; as `udot`, with sign-extended
  bytes in the packed reading (unpacked, the stored values already reflect
  their type's signedness, so both readings sum the same products). -/
  | sdot (ty r a b : Id) (packed : Bool)
  /-- `OpFDot2MixAcc32VALVE` (SPV_VALVE_mixed_float_dot_product): the two
  2-component `f16`/`bf16` vectors converted component-wise to the scalar
  `f32` result type, multiplied component-wise, summed, and added to the
  `f32` accumulator. The extension leaves the exact order and precision
  implementation-defined (its Issues section says so explicitly); the subset
  fixes one order — convert, two `floatBin` multiplies, then two `floatBin`
  adds — and records it here. `bf16` components read as `f16` patterns (the
  subset's type system does not distinguish the encodings; a recorded
  limitation of the `bf16` path). -/
  | fdot2MixAcc32 (ty r v1 v2 acc : Id)
  /-- `OpLabel`: a branch target; a no-op at the instruction level. -/
  | label (id : Id)
  /-- `OpBranch`: an unconditional jump; the target is the resolved
  program counter (label resolution is a front-end concern of the
  subset). -/
  | branch (target : Nat)
  /-- `OpBranchConditional`: a conditional jump on the nonzero test of
  the condition (the same nonzero convention as `OpSelect`); targets are
  resolved program counters. -/
  | branchConditional (cond : Id) (t f : Nat)
  /-- `OpLoopMerge`/`OpSelectionMerge`: structured-control-flow
  declarations naming their merge target (a resolved program counter)
  and control hint (encoded as a natural); the subset records them as
  no-ops and does not validate that branches respect the merges. -/
  | loopMerge (merge loopControl : Nat)
  | selectionMerge (merge selControl : Nat)
  | fbin (op : FOp) (ty id a b : Id)
  /-- `OpVectorTimesScalar`: each component of the float vector combined
  with the scalar float at the result width (SPIR-V defines this for
  multiplication). -/
  | vectorTimesScalar (ty r v s : Id)
  | barrier
  | controlBarrier (exec : Id) (mem : Id) (sem : Id)
  | memoryBarrier (mem : Id) (sem : Id)
  /-- `OpAtomic*`: result type and id, pointer, scope, memory semantics, value;
  the comparand is `OpAtomicCompareExchange`'s. -/
  | atom (op : AtomOp) (ty id ptr scope sem value : Id) (comparand : Option Id := none)
  /-- `OpMatrixTimesScalar` (143): the matrix scaled by a scalar. The subset
  records the operands; matrix *values* are not modelled (`Val` has scalars,
  pointers and vectors only), so `exec` reports the modelled-subset boundary
  (matrix content gap). -/
  | mtscal (ty r m s : Id)
  /-- `OpCooperativeMatrixMulAddKHR` (4459): `A·B + C` on cooperative
  matrices, with the optional `CooperativeMatrixOperands` mask recorded as a
  natural (absent = `0`). Cooperative-matrix values are the Phase-3 content
  gap: `decode` accepts the instruction, `exec` reports the subset boundary. -/
  | coopMatMulAdd (ty r a b c : Id) (operands : Nat)
  /-- `OpCooperativeMatrixLengthKHR` (4460): the number of elements of a
  cooperative matrix (decode-level, as for `coopMatMulAdd`). -/
  | coopMatLength (ty r x : Id)
  /-- `OpCooperativeMatrixReduceEXT` (5366): the reduction kind recorded as
  a natural (per the grammar's `CooperativeMatrixReduce` value enum) and the
  value operand; decode-level (Phase-3). -/
  | coopMatReduce (ty r x : Id) (reduce : Nat) (value : Id)
  /-- `OpCooperativeMatrixLoadTensorNV` (5367): three object references
  (layout/tensor operands, recorded positionally per the SPIR-V grammar), a
  `MemoryAccess` mask and the `TensorAddressingOperands` word; decode-level
  (cooperative-matrix Phase-3). -/
  | coopMatLoadTensor (ty r a b c : Id) (memAccess tensorOps : Nat)
  /-- `OpCooperativeMatrixStoreTensorNV` (5368): pointer, matrix, layout
  references plus `MemoryAccess` and `TensorAddressingOperands` (no result
  type, per the grammar); decode-level (Phase-3). -/
  | coopMatStoreTensor (ptr matrix layout : Id) (memAccess tensorOps : Nat)
  /-- `OpCooperativeMatrixPerElementOpEXT` (5369): the per-element function
  reference and its (variable-length) arguments; decode-level (Phase-3). -/
  | coopMatPerElementOp (ty r x f : Id) (args : List Id)
  /-- `OpTensorLayoutSetDimensionNV` (5373): copy the layout with the
  dimension operands set (SPV_NV_tensor_addressing); the operands are the
  dimension ids. Decode-level: tensor-layout values are unmodelled. -/
  | tensorLayoutSetDimension (ty r layout : Id) (dims : List Id)
  /-- `OpTensorLayoutSetStrideNV` (5374): as `tensorLayoutSetDimension`, with
  stride operands (SPV_NV_tensor_addressing); decode-level. -/
  | tensorLayoutSetStride (ty r layout : Id) (strides : List Id)
  /-- `OpTensorLayoutSliceNV` (5375): the interleaved offset/span operand
  ids (SPV_NV_tensor_addressing); decode-level. -/
  | tensorLayoutSlice (ty r layout : Id) (operands : List Id)
  /-- `OpTensorLayoutSetClampValueNV` (5376): the clamp-value operand id
  (SPV_NV_tensor_addressing); decode-level. -/
  | tensorLayoutSetClampValue (ty r layout value : Id)
  /-- `OpCreateTensorViewNV` (5377): create an opaque tensor-view object
  with default state (SPV_NV_tensor_addressing), as
  `createTensorLayout`; decode-level. -/
  | createTensorView (ty r : Id)
  /-- `OpTensorLayoutSetBlockSizeNV` (5384): the block-size operand ids
  (SPV_NV_tensor_addressing); decode-level. -/
  | tensorLayoutSetBlockSize (ty r layout : Id) (sizes : List Id)
  /-- `OpCreateTensorLayoutNV` (SPV_NV_tensor_addressing): creates an opaque
  tensor-layout object with default state (dimensions/strides/spans zeroed,
  block sizes one). The subset does not model tensor-layout *values* (the
  `OpTypeTensorLayoutNV` type is skipped as a declaration), so `exec`
  reports `wrong` — the modelled-subset boundary, as for the subgroup
  collectives — while `decode` accepts the instruction, which is what the
  decoder milestone needs. Full tensor-layout semantics belong to the
  cooperative-matrix (Phase-3) modelling. -/
  | createTensorLayout (ty r : Id)
  | return
  deriving Repr, DecidableEq

/-- Whether an instruction transfers control: the driver preserves the
program counter such an instruction computes instead of incrementing it. -/
def Op.isJump : Op → Bool
  | .branch _ | .branchConditional _ _ _ => true
  | _ => false

/-- A SPIR-V module: its instructions in order. -/
abbrev Module := Array Op

/-- Label resolution (well-formedness): every branch target of the
module is the position of a label instruction. -/
def Module.targetsResolved (m : Module) : Prop :=
  ∀ (p : Fin m.size), match m[p] with
    | .branch t => ∃ id, m[t]? = some (.label id)
    | .branchConditional _ t f =>
      ∃ id₁ id₂, m[t]? = some (.label id₁) ∧ m[f]? = some (.label id₂)
    | _ => True

/-- Merge-target resolution (bounded merge validation): every
`OpLoopMerge`/`OpSelectionMerge` target of the module is the position of
a label instruction. -/
def Module.mergesResolved (m : Module) : Prop :=
  ∀ (p : Fin m.size), match m[p] with
    | .loopMerge t _ => ∃ id, m[t]? = some (.label id)
    | .selectionMerge t _ => ∃ id, m[t]? = some (.label id)
    | _ => True

/-- Bounded control-flow well-formedness: branch and merge targets all
resolve to labels (the full structured-control-flow discipline —
nesting and dominance — remains unmodeled). -/
def Module.cfResolved (m : Module) : Prop :=
  Module.targetsResolved m ∧ Module.mergesResolved m

/-- Bounded forward-merge discipline: every merge declaration's target
is a strictly later instruction position, so a merge block never names
its own instruction or an earlier one. -/
def Module.mergesForward (m : Module) : Prop :=
  ∀ (p : Fin m.size), match m[p] with
    | .loopMerge t _ => p.val < t
    | .selectionMerge t _ => p.val < t
    | _ => True

/-- Bounded back-edge discipline: every branch target is a strictly
later instruction position, so the module's jumps are forward-only. -/
def Module.branchesForward (m : Module) : Prop :=
  ∀ (p : Fin m.size), match m[p] with
    | .branch t => p.val < t
    | .branchConditional _ t f => p.val < t ∧ p.val < f
    | _ => True

/-- Bounded nesting discipline: a branch originating inside a
structured block lands inside the block or at its merge target, so a
block's branches do not escape it (entries from outside are not
constrained here). -/
def Module.blocksNest (m : Module) : Prop :=
  ∀ (p : Fin m.size), match m[p] with
    | .loopMerge t _ | .selectionMerge t _ =>
      ∀ q, p.val < q → q < t →
        match m[q]? with
        | some (.branch u) => u ≤ t
        | some (.branchConditional _ u v) => u ≤ t ∧ v ≤ t
        | _ => True
    | _ => True

/-- The successor positions of `a`: the fallthrough of a non-jump
instruction, and the targets of a jump (the driver's rule). -/
def Module.Next (m : Module) (a b : Nat) : Prop :=
  match m[a]? with
  | none => False
  | some i =>
    (¬ Op.isJump i ∧ b = a + 1) ∨
      match i with
      | .branch t => b = t
      | .branchConditional _ t f => b = t ∨ b = f
      | _ => False

namespace Module

/-- Reachability from `a` to `b` that never lands on `avoid`: a path
of driver successors avoiding one position. -/
inductive AvReaches (m : Module) (avoid : Nat) : Nat → Nat → Prop where
  | done (a : Nat) : a ≠ avoid → AvReaches m avoid a a
  | step (a b c : Nat) (ha : a ≠ avoid) (hn : Next m a b)
      (ht : AvReaches m avoid b c) : AvReaches m avoid a c

/-- A derivation that starts on the avoided position does not exist. -/
theorem AvReaches_start_avoid {m : Module} {d c : Nat}
    (h : AvReaches m d d c) : False := by
  cases h <;> simp_all

end Module

/-- `d` dominates `p`: no path from the entry reaches `p` while
avoiding `d` (unreachable positions are vacuously dominated). -/
def Module.dominates (m : Module) (d p : Nat) : Prop :=
  ¬ Module.AvReaches m d 0 p

/-- The entry dominates every position: both `AvReaches`
constructors carry the avoidance side condition, so a derivation
that starts on the avoided entry is impossible (in this forward-jump
subset every path starts at the entry, so no further dominance
obligation is imposed on it). -/
theorem Module.dominates_entry (m : Module) (p : Nat) :
    Module.dominates m 0 p := by
  intro h
  cases h <;> simp_all

/-- Bounded dominance discipline: the merge instruction dominates
every position from itself through its merge target — no path from
the entry reaches the merge block or any position up to its merge
label without landing on the merge instruction (the
header-dominates-merge-block obligation of structured control flow;
general pairwise dominance beyond these obligations is covered by
`dominates_entry` for the entry and needs no further check). -/
def Module.mergesDominate (m : Module) : Prop :=
  ∀ (p : Fin m.size), match m[p] with
    | .loopMerge t _ | .selectionMerge t _ =>
      ∀ q, p.val ≤ q → q ≤ t → Module.dominates m p.val q
    | _ => True

/-- A loop-shaped back-edge: `m[h]` is an `OpLoopMerge merge continue` and
the branch at position `q` — inside the loop body, at or after the continue
block — targets the loop header `h + 1`. This is the SPIR-V shape (the
back-edge runs from the continue block to the header) that the forward-only
`branchesForward` discipline rejects. -/
def Module.loopBackEdgeAt (m : Module) (h q : Nat) : Prop :=
  ∃ merge cont : Nat, m[h]? = some (.loopMerge merge cont) ∧
    h < cont ∧ cont ≤ q ∧ q < merge

/-- Bounded loop-aware back-edge discipline: every branch target is either
strictly forward or a SPIR-V-shaped loop back-edge — the target is the
header of a loop (an `OpLoopMerge` immediately before it) whose body
encloses the branch and whose continue block precedes it. This **relaxes**
`branchesForward`, which rejects every backward jump; see
`branchesForward_branchesLoopShaped` for the containment. -/
def Module.branchesLoopShaped (m : Module) : Prop :=
  ∀ (p : Fin m.size), match m[p] with
    | .branch t => p.val < t ∨ (0 < t ∧ Module.loopBackEdgeAt m (t - 1) p.val)
    | .branchConditional _ t f =>
        (p.val < t ∨ (0 < t ∧ Module.loopBackEdgeAt m (t - 1) p.val)) ∧
        (p.val < f ∨ (0 < f ∧ Module.loopBackEdgeAt m (f - 1) p.val))
    | _ => True

/-- The relaxation is conservative: every forward-only module satisfies the
loop-aware discipline. -/
theorem Module.branchesForward_branchesLoopShaped {m : Module}
    (h : Module.branchesForward m) : Module.branchesLoopShaped m := by
  intro p
  cases he : m[p] with
  | branch t =>
    left
    have hp := h p
    simp [he] at hp
    exact hp
  | branchConditional c t f =>
    have hp := h p
    simp [he] at hp
    exact ⟨Or.inl hp.1, Or.inl hp.2⟩
  | _ => trivial

/-- The bounded structured-control-flow discipline the subset checks:
targets resolve to labels, merges point forward, branches are
forward-only, blocks do not let their branches escape, and the merge
instruction dominates its block (pairwise dominance: the entry
dominates every position by `dominates_entry`, the construct
obligations by `mergesDominate`). -/
def Module.cfDiscipline (m : Module) : Prop :=
  Module.cfResolved m ∧ Module.mergesForward m ∧ Module.branchesForward m ∧
    Module.blocksNest m ∧ Module.mergesDominate m

/-- The loop-aware variant of the bounded structured-control-flow
discipline: identical to `cfDiscipline` except that branches may be
SPIR-V-shaped loop back-edges instead of being forward-only. -/
def Module.cfDisciplineLoops (m : Module) : Prop :=
  Module.cfResolved m ∧ Module.mergesForward m ∧ Module.branchesLoopShaped m ∧
    Module.blocksNest m ∧ Module.mergesDominate m

/-- Every forward-only module satisfies the loop-aware discipline. -/
theorem Module.cfDiscipline_cfDisciplineLoops {m : Module}
    (h : Module.cfDiscipline m) : Module.cfDisciplineLoops m :=
  ⟨h.1, h.2.1, Module.branchesForward_branchesLoopShaped h.2.2.1,
    h.2.2.2.1, h.2.2.2.2⟩

end PtxSem.Spirv
