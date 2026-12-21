module

public import PtxSem.Spirv.Syntax

@[expose] public section

/-! SPIR-V binary decoder — the front half of the decoder milestone
(`SPIRV_PORT.md` §3: "A SPIR-V port needs a SPIR-V binary decoder instead"
of the PTX text lexer/parser in `lean/Frontend/`).

A SPIR-V binary module is a flat `List Nat` of 32-bit little-endian words:
a fixed 5-word header (magic, version, generator, bound, schema) followed by
an instruction stream. Each instruction's first word packs the **opcode** in
its low 16 bits and the instruction's **total word count** in its high 16
bits; the remaining `wordCount - 1` words are the operands.

This file decodes that *word stream* into a `RawInst` list — opcode, word
count and operand words — without yet interpreting operands into the `Op`
instruction type. Mapping raw opcodes onto `Op` (and the structural
normalisation that inlines calls, lowers `OpPhi` and expands `OpSwitch`) is
the decoder milestone's next increment; this is the foundation it stands on.

The decoder is total: malformed input (bad magic, a zero word count, or a
truncated final instruction) reports `Except.error` rather than looping. -/

namespace PtxSem.Spirv

/-- The SPIR-V binary magic number `0x07230203`. -/
def spirvMagic : Nat := 0x07230203

/-- The fixed 5-word SPIR-V module header. -/
structure SpirvHeader where
  /-- SPIR-V version number word (e.g. `0x00010500` for 1.5). -/
  version : Nat
  /-- Tool that produced the module. -/
  generator : Nat
  /-- Upper bound for `Id` + 1 (ids are `< bound`). -/
  bound : Nat
  /-- Reserved schema (always 0 today). -/
  schema : Nat
deriving Repr, DecidableEq

/-- A decoded raw instruction: opcode, total word count, operand words.
`operands` has exactly `wordCount - 1` entries on success. -/
structure RawInst where
  /-- The 16-bit opcode. -/
  opcode : Nat
  /-- The instruction's total word count (≥ 1). -/
  wordCount : Nat
  /-- The `wordCount - 1` operand words. -/
  operands : List Nat
deriving Repr, DecidableEq

/-- Decode the 5-word header, returning it and the remaining words. -/
def decodeHeader (ws : List Nat) : Except String (SpirvHeader × List Nat) :=
  match ws with
  | m :: v :: g :: b :: s :: rest =>
    if m = spirvMagic then
      .ok ({ version := v, generator := g, bound := b, schema := s }, rest)
    else
      .error "bad SPIR-V magic number"
  | _ => .error "SPIR-V header truncated"

/-- Decode the instruction stream, given a fuel bound. The first word of each
instruction holds the opcode (low 16 bits) and the total word count (high 16
bits); the next `wordCount - 1` words are its operands. Every step consumes
at least the opcode word, so `fuel = <input length>` always suffices; the fuel
bound makes the recursion structural (and hence fast to elaborate) while
keeping the function total on malformed input. -/
def decodeInstsFuel : Nat → (ws : List Nat) → Except String (List RawInst)
  | 0, [] => .ok []
  | 0, _ :: _ => .error "instruction stream ran out of fuel"
  | _ + 1, [] => .ok []
  | fuel + 1, w :: rest =>
    let wordCount := w >>> 16
    let opcode := w &&& 0xFFFF
    if wordCount = 0 then
      .error "instruction word count is zero"
    else if wordCount - 1 > rest.length then
      .error "instruction truncated"
    else
      let n := wordCount - 1
      let operands := rest.take n
      let next := rest.drop n
      match decodeInstsFuel fuel next with
      | .error e => .error e
      | .ok is => .ok ({ opcode, wordCount, operands } :: is)

/-- Decode the instruction stream (fuel = input length, which always
suffices). See `decodeInstsFuel`. -/
def decodeInsts (ws : List Nat) : Except String (List RawInst) :=
  decodeInstsFuel ws.length ws

/-- A decoded SPIR-V module: header plus instruction stream. -/
structure SpirvModule where
  /-- The module header. -/
  header : SpirvHeader
  /-- The instruction stream. -/
  insts : List RawInst
deriving Repr, DecidableEq

/-- Decode a full SPIR-V binary (a list of 32-bit words): header, then the
instruction stream. -/
def decodeModule (ws : List Nat) : Except String SpirvModule :=
  match decodeHeader ws with
  | .error e => .error e
  | .ok (h, rest) =>
    match decodeInsts rest with
    | .error e => .error e
    | .ok is => .ok { header := h, insts := is }

/-- The total number of words an instruction stream occupies: the sum of the
per-instruction word counts. -/
def instsWords (is : List RawInst) : Nat :=
  (is.map (·.wordCount)).sum

@[simp] theorem instsWords_cons (i : RawInst) (is : List RawInst) :
    instsWords (i :: is) = i.wordCount + instsWords is := by
  simp [instsWords]

/-- **Decoder soundness (partition).** A successfully decoded instruction
stream exactly partitions the input words: the summed per-instruction word
counts equal the input length. No word is lost or invented. -/
theorem decodeInstsFuel_partition :
    ∀ (fuel : Nat) (ws : List Nat) (insts : List RawInst),
      decodeInstsFuel fuel ws = .ok insts →
      instsWords insts = ws.length := by
  intro fuel
  induction fuel with
  | zero =>
    intro ws insts h
    cases ws with
    | nil => simp [decodeInstsFuel] at h; subst h; simp [instsWords]
    | cons w rest => simp [decodeInstsFuel] at h
  | succ fuel ih =>
    intro ws insts h
    cases ws with
    | nil => simp [decodeInstsFuel] at h; subst h; simp [instsWords]
    | cons w rest =>
      simp only [decodeInstsFuel] at h
      by_cases hw : w >>> 16 = 0
      · simp [hw] at h
      · by_cases ht : w >>> 16 - 1 > rest.length
        · simp [hw, ht] at h
        · simp [hw, ht] at h
          generalize hd : decodeInstsFuel fuel (rest.drop (w >>> 16 - 1)) = d at h
          cases d with
          | error e => simp at h
          | ok is =>
            simp only at h
            injection h with hinsts
            subst hinsts
            have hpart := ih (rest.drop (w >>> 16 - 1)) is hd
            simp only [instsWords_cons, hpart, List.length_cons, List.length_drop]
            omega

/-- A successful header decode consumed exactly the 5 header words. -/
theorem decodeHeader_len {ws rest : List Nat} {hdr : SpirvHeader}
    (h : decodeHeader ws = .ok (hdr, rest)) :
    ws.length = 5 + rest.length := by
  revert h
  cases ws with
  | nil => intro h; simp [decodeHeader] at h
  | cons m t1 =>
    cases t1 with
    | nil => intro h; simp [decodeHeader] at h
    | cons v t2 =>
      cases t2 with
      | nil => intro h; simp [decodeHeader] at h
      | cons g t3 =>
        cases t3 with
        | nil => intro h; simp [decodeHeader] at h
        | cons b t4 =>
          cases t4 with
          | nil => intro h; simp [decodeHeader] at h
          | cons s rest' =>
            intro h
            simp [decodeHeader] at h
            by_cases hm : m = spirvMagic
            · simp [hm] at h
              rcases h with ⟨_, hrest⟩
              subst hrest
              simp only [List.length_cons]
              omega
            · simp [hm] at h

/-- **Module soundness (partition).** A successfully decoded module's header
(5 words) plus its instruction stream account for every input word:
`5 + instsWords insts = ws.length`. -/
theorem decodeModule_partition {ws : List Nat} {m : SpirvModule}
    (h : decodeModule ws = .ok m) :
    5 + instsWords m.insts = ws.length := by
  unfold decodeModule at h
  cases hh : decodeHeader ws with
  | error e => simp [hh] at h
  | ok hp =>
    rcases hp with ⟨hdr, rest⟩
    simp [hh] at h
    cases hi : decodeInsts rest with
    | error e => simp [hi] at h
    | ok is =>
      simp [hi] at h
      have hm : m.insts = is := by simp [← h]
      rw [hm]
      have hlen : ws.length = 5 + rest.length := decodeHeader_len hh
      have hpart : instsWords is = rest.length :=
        decodeInstsFuel_partition rest.length rest is (by exact hi)
      omega

/-- Map a decoded raw instruction's opcode and operands onto the `Op` subset.

Operand layouts follow SPIR-V: most instructions with a result begin
`[resultType, resultId, ...]`; the ones without a result (`OpStore`,
`OpBranch`, merges, `OpReturn`, barriers' scopes are ids) begin directly with
their operands. Trailing optional operands (memory access, branch weights) are
ignored by taking a prefix.

Returns `.error` for opcodes not yet mapped — the declarative instructions, the
normalisation-requiring control flow (`OpPhi`/`OpSwitch`/`OpFunctionCall`/
`OpReturnValue`/`OpUnreachable`), `OpVectorShuffle`, the width- and
constant-resolved forms (`OpFConvert` &c., `OpConstant`, `OpTypeArray`), and
`OpExtInst`'s per-instruction dispatch — each the subject of a later increment.
-/
def decodeOp (ri : RawInst) : Except String Op :=
  let os := ri.operands
  match ri.opcode with
  -- types
  | 19 => match os with | id :: _ => .ok (.typeVoid id) | _ => .error "OpTypeVoid"
  | 20 => match os with | id :: _ => .ok (.typeBool id) | _ => .error "OpTypeBool"
  | 21 => match os with
    | id :: w :: s :: _ => .ok (.typeInt id w (s != 0))
    | _ => .error "OpTypeInt"
  | 22 => match os with | id :: w :: _ => .ok (.typeFloat id w) | _ => .error "OpTypeFloat"
  | 23 => match os with
    | id :: c :: n :: _ => .ok (.typeVector id c n)
    | _ => .error "OpTypeVector"
  | 24 => match os with
    | ty :: c :: n :: _ => .ok (.typeMatrix ty c n)
    | _ => .error "OpTypeMatrix"
  | 32 => match os with
    | id :: sc :: p :: _ =>
      match StorageClass.fromNat? sc with
      | some s => .ok (.typePointer id s p)
      | none => .error "OpTypePointer: unsupported storage class"
    | _ => .error "OpTypePointer"
  -- memory
  | 59 => match os with
    | ty :: id :: sc :: _ =>
      match StorageClass.fromNat? sc with
      | some s => .ok (.variable ty id s)
      | none => .error "OpVariable: unsupported storage class"
    | _ => .error "OpVariable"
  | 61 => match os with
    | ty :: id :: ptr :: _ => .ok (.load ty id ptr)
    | _ => .error "OpLoad"
  | 62 => match os with
    | ptr :: v :: _ => .ok (.store ptr v)
    | _ => .error "OpStore"
  | 65 => match os with
    | ty :: id :: base :: idxs => .ok (.accessChain ty id base idxs)
    | _ => .error "OpAccessChain"
  -- integer arithmetic (incl. the decoder-mapping decisions: bitwise -> ibin)
  | 128 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .add ty id a b) | _ => .error "OpIAdd"
  | 130 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .sub ty id a b) | _ => .error "OpISub"
  | 132 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .mul ty id a b) | _ => .error "OpIMul"
  | 134 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .udiv ty id a b) | _ => .error "OpUDiv"
  | 135 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .sdiv ty id a b) | _ => .error "OpSDiv"
  | 137 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .umod ty id a b) | _ => .error "OpUMod"
  | 138 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .srem ty id a b) | _ => .error "OpSRem"
  | 139 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .smod ty id a b) | _ => .error "OpSMod"
  | 199 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .and ty id a b) | _ => .error "OpBitwiseAnd"
  | 197 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .or ty id a b) | _ => .error "OpBitwiseOr"
  | 198 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .xor ty id a b) | _ => .error "OpBitwiseXor"
  | 196 => match os with | ty :: id :: a :: b :: _ => .ok (.shl ty id a b) | _ => .error "OpShiftLeftLogical"
  | 194 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .shr ty id a b) | _ => .error "OpShiftRightLogical"
  | 195 => match os with | ty :: id :: a :: b :: _ => .ok (.ibin .shr ty id a b) | _ => .error "OpShiftRightArithmetic"
  -- float arithmetic
  | 129 => match os with | ty :: id :: a :: b :: _ => .ok (.fbin .add ty id a b) | _ => .error "OpFAdd"
  | 131 => match os with | ty :: id :: a :: b :: _ => .ok (.fbin .sub ty id a b) | _ => .error "OpFSub"
  | 133 => match os with | ty :: id :: a :: b :: _ => .ok (.fbin .mul ty id a b) | _ => .error "OpFMul"
  | 136 => match os with | ty :: id :: a :: b :: _ => .ok (.fbin .div ty id a b) | _ => .error "OpFDiv"
  -- vector * scalar (increment #10 decision)
  | 142 => match os with
    | ty :: id :: v :: s :: _ => .ok (.vectorTimesScalar ty id v s)
    | _ => .error "OpVectorTimesScalar"
  -- integer comparisons
  | 170 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .eq ty id a b) | _ => .error "OpIEqual"
  | 171 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .ne ty id a b) | _ => .error "OpINotEqual"
  | 164 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .eq ty id a b) | _ => .error "OpLogicalEqual"
  | 165 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .ne ty id a b) | _ => .error "OpLogicalNotEqual"
  | 172 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .ugt ty id a b) | _ => .error "OpUGreaterThan"
  | 173 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .sgt ty id a b) | _ => .error "OpSGreaterThan"
  | 174 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .uge ty id a b) | _ => .error "OpUGreaterThanEqual"
  | 175 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .sge ty id a b) | _ => .error "OpSGreaterThanEqual"
  | 176 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .ult ty id a b) | _ => .error "OpULessThan"
  | 177 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .slt ty id a b) | _ => .error "OpSLessThan"
  | 178 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .ule ty id a b) | _ => .error "OpULessThanEqual"
  | 179 => match os with | ty :: id :: a :: b :: _ => .ok (.icmp .sle ty id a b) | _ => .error "OpSLessThanEqual"
  -- float comparisons
  | 180 => match os with | ty :: id :: a :: b :: _ => .ok (.fcmp .oeq ty id a b) | _ => .error "OpFOrdEqual"
  | 182 => match os with | ty :: id :: a :: b :: _ => .ok (.fcmp .one ty id a b) | _ => .error "OpFOrdNotEqual"
  | 183 => match os with | ty :: id :: a :: b :: _ => .ok (.fcmp .une ty id a b) | _ => .error "OpFUnordNotEqual"
  | 184 => match os with | ty :: id :: a :: b :: _ => .ok (.fcmp .olt ty id a b) | _ => .error "OpFOrdLessThan"
  | 186 => match os with | ty :: id :: a :: b :: _ => .ok (.fcmp .ogt ty id a b) | _ => .error "OpFOrdGreaterThan"
  | 188 => match os with | ty :: id :: a :: b :: _ => .ok (.fcmp .ole ty id a b) | _ => .error "OpFOrdLessThanEqual"
  | 190 => match os with | ty :: id :: a :: b :: _ => .ok (.fcmp .oge ty id a b) | _ => .error "OpFOrdGreaterThanEqual"
  -- unary / logic
  | 126 => match os with | ty :: id :: a :: _ => .ok (.ineg ty id a) | _ => .error "OpSNegate"
  | 127 => match os with | ty :: id :: a :: _ => .ok (.fneg ty id a) | _ => .error "OpFNegate"
  | 168 => match os with | ty :: id :: a :: _ => .ok (.logicalNot ty id a) | _ => .error "OpLogicalNot"
  | 83  => match os with | ty :: id :: a :: _ => .ok (.copy ty id a) | _ => .error "OpCopyObject"
  | 400 => match os with | ty :: id :: a :: _ => .ok (.copy ty id a) | _ => .error "OpCopyLogical"
  | 167 => match os with | ty :: id :: a :: b :: _ => .ok (.logicalAnd ty id a b) | _ => .error "OpLogicalAnd"
  | 166 => match os with | ty :: id :: a :: b :: _ => .ok (.logicalOr ty id a b) | _ => .error "OpLogicalOr"
  | 169 => match os with
    | ty :: id :: c :: a :: b :: _ => .ok (.select ty id c a b)
    | _ => .error "OpSelect"
  | 155 => match os with | ty :: id :: v :: _ => .ok (.allAny true ty id v) | _ => .error "OpAll"
  | 154 => match os with | ty :: id :: v :: _ => .ok (.allAny false ty id v) | _ => .error "OpAny"
  -- conversions without a front-end-resolved width
  | 113 => match os with | ty :: id :: a :: _ => .ok (.uconvert ty id a) | _ => .error "OpUConvert"
  | 114 => match os with | ty :: id :: a :: _ => .ok (.sconvert ty id a) | _ => .error "OpSConvert"
  | 124 => match os with | ty :: id :: a :: _ => .ok (.bitcast ty id a) | _ => .error "OpBitcast"
  -- composites
  | 80 => match os with
    | ty :: id :: rest => .ok (.compositeConstruct ty id rest)
    | _ => .error "OpCompositeConstruct"
  | 81 => match os with
    | ty :: id :: x :: idxs => .ok (.compositeExtract ty id x idxs)
    | _ => .error "OpCompositeExtract"
  | 82 => match os with
    | ty :: id :: obj :: src :: idxs => .ok (.compositeInsert ty id obj src idxs)
    | _ => .error "OpCompositeInsert"
  -- control flow
  | 248 => match os with | id :: _ => .ok (.label id) | _ => .error "OpLabel"
  | 249 => match os with | t :: _ => .ok (.branch t) | _ => .error "OpBranch"
  | 250 => match os with
    | c :: t :: f :: _ => .ok (.branchConditional c t f)
    | _ => .error "OpBranchConditional"
  | 246 => match os with | m :: ctl :: _ => .ok (.loopMerge m ctl) | _ => .error "OpLoopMerge"
  | 247 => match os with | m :: ctl :: _ => .ok (.selectionMerge m ctl) | _ => .error "OpSelectionMerge"
  | 253 => .ok .return
  -- barriers
  | 224 => match os with
    | e :: m :: s :: _ => .ok (.controlBarrier e m s)
    | _ => .error "OpControlBarrier"
  | 225 => match os with | m :: s :: _ => .ok (.memoryBarrier m s) | _ => .error "OpMemoryBarrier"
  -- OpSDot/OpUDot (SPV_KHR_integer_dot_product): the optional
  -- PackedVectorFormat operand is present exactly when the packed4x8 form
  -- is used (its only enumerant is0)
  | 4450 =>
    match os with
    | ty :: r :: a :: b :: rest =>
      .ok (.sdot ty r a b (match rest with | fmt :: _ => fmt == 0 | [] => false))
    | _ => .error "OpSDot"
  | 4451 =>
    match os with
    | ty :: r :: a :: b :: rest =>
      .ok (.udot ty r a b (match rest with | fmt :: _ => fmt == 0 | [] => false))
    | _ => .error "OpUDot"
  -- OpMatrixTimesScalar
  | 143 => match os with | ty :: r :: m :: s :: _ => .ok (.mtscal ty r m s) | _ => .error "OpMatrixTimesScalar"
  -- SPV_KHR_cooperative_matrix
  | 4459 =>
    match os with
    | ty :: r :: a :: b :: c :: rest => .ok (.coopMatMulAdd ty r a b c (rest.head?.getD 0))
    | _ => .error "OpCooperativeMatrixMulAddKHR"
  | 4460 => match os with | ty :: r :: x :: _ => .ok (.coopMatLength ty r x) | _ => .error "OpCooperativeMatrixLengthKHR"
  -- cooperative-matrix EXT/NV
  | 5366 => match os with | ty :: r :: x :: red :: v :: _ => .ok (.coopMatReduce ty r x red v) | _ => .error "OpCooperativeMatrixReduceEXT"
  | 5367 =>
    match os with
    | ty :: r :: a :: b :: c :: mem :: tens :: _ => .ok (.coopMatLoadTensor ty r a b c mem tens)
    | _ => .error "OpCooperativeMatrixLoadTensorNV"
  | 5368 =>
    match os with
    | p :: mat :: l :: mem :: tens :: _ => .ok (.coopMatStoreTensor p mat l mem tens)
    | _ => .error "OpCooperativeMatrixStoreTensorNV"
  | 5369 => match os with | ty :: r :: x :: f :: args => .ok (.coopMatPerElementOp ty r x f args) | _ => .error "OpCooperativeMatrixPerElementOpEXT"
  -- SPV_NV_tensor_addressing
  | 5373 => match os with | ty :: r :: l :: dims => .ok (.tensorLayoutSetDimension ty r l dims) | _ => .error "OpTensorLayoutSetDimensionNV"
  | 5374 => match os with | ty :: r :: l :: dims => .ok (.tensorLayoutSetStride ty r l dims) | _ => .error "OpTensorLayoutSetStrideNV"
  | 5375 => match os with | ty :: r :: l :: ops => .ok (.tensorLayoutSlice ty r l ops) | _ => .error "OpTensorLayoutSliceNV"
  | 5376 => match os with | ty :: r :: l :: v :: _ => .ok (.tensorLayoutSetClampValue ty r l v) | _ => .error "OpTensorLayoutSetClampValueNV"
  | 5377 => match os with | ty :: r :: _ => .ok (.createTensorView ty r) | _ => .error "OpCreateTensorViewNV"
  | 5384 => match os with | ty :: r :: l :: dims => .ok (.tensorLayoutSetBlockSize ty r l dims) | _ => .error "OpTensorLayoutSetBlockSizeNV"
  -- SPV_NV_tensor_addressing: opaque tensor-layout creation (no type
  -- resolution needed; the tensor type is skipped as a declaration)
  | 5372 => match os with | ty :: r :: _ => .ok (.createTensorLayout ty r) | _ => .error "OpCreateTensorLayoutNV"
  -- subgroup collectives
  | 345 => match os with
    | ty :: id :: v :: sc :: g :: _ => .ok (.groupShuffle ty id v sc g)
    | _ => .error "OpGroupNonUniformShuffle"
  | 346 => match os with
    | ty :: id :: v :: sc :: g :: _ => .ok (.groupShuffleXor ty id v sc g)
    | _ => .error "OpGroupNonUniformShuffleXor"
  | 347 => match os with
    | ty :: id :: v :: sc :: d :: _ => .ok (.groupShuffleUp ty id v sc d)
    | _ => .error "OpGroupNonUniformShuffleUp"
  | 348 => match os with
    | ty :: id :: v :: sc :: d :: _ => .ok (.groupShuffleDown ty id v sc d)
    | _ => .error "OpGroupNonUniformShuffleDown"
  | 337 => match os with
    | ty :: id :: v :: sc :: g :: _ => .ok (.groupBroadcast ty id v sc g)
    | _ => .error "OpGroupNonUniformBroadcast"
  | 334 => match os with
    | ty :: id :: v :: sc :: _ => .ok (.groupAll ty id v sc)
    | _ => .error "OpGroupNonUniformAll"
  | 335 => match os with
    | ty :: id :: v :: sc :: _ => .ok (.groupAny ty id v sc)
    | _ => .error "OpGroupNonUniformAny"
  | 349 => match os with
    | ty :: id :: v :: sc :: gop :: _ => .ok (.groupReduce ty id v sc gop)
    | _ => .error "OpGroupNonUniformIAdd"
  | 350 => match os with
    | ty :: id :: v :: sc :: gop :: cl :: _ => .ok (.groupFAdd ty id v sc gop cl)
    | ty :: id :: v :: sc :: gop :: [] => .ok (.groupFAdd ty id v sc gop 0)
    | _ => .error "OpGroupNonUniformFAdd"
  | 358 => match os with
    | ty :: id :: v :: sc :: gop :: cl :: _ => .ok (.groupFMax ty id v sc gop cl)
    | ty :: id :: v :: sc :: gop :: [] => .ok (.groupFMax ty id v sc gop 0)
    | _ => .error "OpGroupNonUniformFMax"
  | _ => .error s!"unmapped opcode {ri.opcode}"

/-- Decode a full instruction stream into `Op`s, failing on the first unmapped
or malformed instruction. -/
def decodeOps (ris : List RawInst) : Except String (List Op) := do
  let rec go : List RawInst → Except String (List Op)
    | [] => .ok []
    | r :: rs => do
      let o ← decodeOp r
      let rest ← go rs
      .ok (o :: rest)
  go ris

/-! ### Decoder-mapping decisions (the backlog's specific items)

Each is a `rfl`-decided fact that `decodeOp` routes the raw opcode onto the
intended `Op` constructor — `BitwiseAnd`/`BitwiseOr`/`BitwiseXor` onto `ibin`,
and `VectorTimesScalar` onto `vectorTimesScalar`. -/

@[simp] theorem decodeOp_bitwiseAnd (ty id a b : Id) :
    decodeOp { opcode := 199, wordCount := 5, operands := [ty, id, a, b] } =
      .ok (.ibin .and ty id a b) := rfl

@[simp] theorem decodeOp_bitwiseOr (ty id a b : Id) :
    decodeOp { opcode := 197, wordCount := 5, operands := [ty, id, a, b] } =
      .ok (.ibin .or ty id a b) := rfl

@[simp] theorem decodeOp_bitwiseXor (ty id a b : Id) :
    decodeOp { opcode := 198, wordCount := 5, operands := [ty, id, a, b] } =
      .ok (.ibin .xor ty id a b) := rfl

@[simp] theorem decodeOp_vectorTimesScalar (ty id v s : Id) :
    decodeOp { opcode := 142, wordCount := 5, operands := [ty, id, v, s] } =
      .ok (.vectorTimesScalar ty id v s) := rfl

/-! ### Type resolution, declarative skip, and the program decoder

`OpConstant` and the width-resolved conversions need a result type's kind;
SPIR-V declares types before use, so a single upfront pass builds the table. -/

/-- Resolved scalar type info (for constant resolution). -/
inductive TyInfo where
  | int (width : Nat) (signed : Bool)
  | float (width : Nat)
  | vector (elem : Id) (n : Nat)
  /-- `OpTypeCooperativeMatrixKHR` (4456): recorded by its component type so
  width resolution sees through it (e.g. an `OpFConvert` whose result type is
  a cooperative matrix resolves at the component's float width). The matrix
  values themselves are the cooperative-matrix (Phase-3) content gap. -/
  | coopMatrix (comp : Id)
deriving Repr, DecidableEq

/-- Collect scalar type declarations (`OpTypeInt`/`OpTypeFloat`/`OpTypeVector`
and `OpTypeCooperativeMatrixKHR`) as `id → info`. -/
def collectTypes (insts : List RawInst) : List (Id × TyInfo) :=
  insts.filterMap fun r =>
    match r.opcode, r.operands with
    | 21, id :: w :: s :: _ => some (id, .int w (s != 0))
    | 22, id :: w :: _ => some (id, .float w)
    | 23, id :: comp :: n :: _ => some (id, .vector comp n)
    | 4456, id :: comp :: _ => some (id, .coopMatrix comp)
    | _, _ => none

/-- Look up a type id's resolved info. -/
def lookupTy (types : List (Id × TyInfo)) (id : Id) : Option TyInfo :=
  (types.find? fun p => p.1 == id).map (·.2)

/-- The float width a result type denotes — the type's own width if it is a
float, its component's width if it is a float vector, or the component's
width if it is a cooperative matrix (matching `exec`'s `fconvert`/
`ufconvert`/`sfconvert`, which compare `wd` against the component). -/
def resolveFloatWidth (types : List (Id × TyInfo)) (ty : Id) : Option Nat :=
  match lookupTy types ty with
  | some (.float w) => some w
  | some (.vector comp _) =>
    match lookupTy types comp with | some (.float w) => some w | _ => none
  | some (.coopMatrix comp) =>
    match lookupTy types comp with | some (.float w) => some w | _ => none
  | _ => none

/-- Assemble a constant's value from its operand words at the given width
(one word at ≤ 32 bits, low/high pair above). -/
def constValue (width : Nat) (ws : List Nat) : Int :=
  if width ≤ 32 then
    match ws with | w :: _ => (w : Int) | [] => 0
  else
    match ws with
    | lo :: hi :: _ => (hi : Int) * (2 ^ 32 : Int) + (lo : Int)
    | w :: _ => (w : Int)
    | [] => 0

/-- Collect constant values (`OpConstant`) as `id → value`, resolving each
value at its declared width. -/
def collectConstants (types : List (Id × TyInfo)) (insts : List RawInst) :
    List (Id × Int) :=
  insts.filterMap fun r =>
    match r.opcode, r.operands with
    | 43, ty :: id :: _ =>
      match lookupTy types ty with
      | some (.int w _) => some (id, constValue w (r.operands.drop 2))
      | some (.float w) => some (id, constValue w (r.operands.drop 2))
      | _ => none
    | 50, ty :: id :: _ =>
      match lookupTy types ty with
      | some (.int w _) => some (id, constValue w (r.operands.drop 2))
      | some (.float w) => some (id, constValue w (r.operands.drop 2))
      | _ => none
    | _, _ => none

/-- Declarative/structural opcodes the decoder **skips** (bookkeeping with no
`Op` counterpart), from `coverage.py`'s classification of the SPIR-V grammar:
capabilities, names, decorations, source, entry point/memory model/execution
modes, function scaffolding, and the structural type/constant forms. -/
def declOpcodes : List Nat :=
  -- Correction (2026-12-20):44 (OpConstantComposite),50 (OpSpecConstant),
  --51 (OpSpecConstantComposite) and52 (OpSpecConstantOp) were previously
  -- classified declarative and
  -- skipped, which left their result ids DANGLING — any execution reading a
  -- specialization default (Br/Bc/HSK/D_split/WorkGroupSize…) faulted with
  -- "operand is not an integer". They are semantic (they carry the binary's
  -- specialization defaults) and are decoded in `decodeOpTy`.
  [0,1,2,3,4,5,6,7,10,11,14,15,16,17,25,26,27,29,30,31,33,34,35,36,37,38,39,
   41,42,45,46,48,49,54,55,56,71,72,73,74,75,322,323,327,331,
   4456,5370,5371]

/-- Is this opcode declarative (skip it)? -/
def isDeclOpcode (op : Nat) : Bool := declOpcodes.contains op

/-- Decode a raw instruction with a type table: handles the type-resolved
`OpConstant`, delegating everything else to `decodeOp`. -/
def decodeOpTy (types : List (Id × TyInfo)) (ri : RawInst) : Except String Op :=
  let os := ri.operands
  match ri.opcode with
  -- OpConstant (43) and OpSpecConstant (50): the same operand shape
  -- (type, id, default literal); for the raw binary the spec default IS
  -- the value (pipeline specialization happens after compilation).
  | 43 | 50 =>
    match os with
    | ty :: id :: _ =>
      match lookupTy types ty with
      | some (.int w _) => .ok (.constantInt ty id (constValue w (os.drop 2)))
      | some (.float w) => .ok (.constantFloat ty id (constValue w (os.drop 2)))
      | _ => .error "OpConstant: result type is not a scalar type"
    | _ => .error "OpConstant"
  -- OpConstantComposite (44) and OpSpecConstantComposite (51): identical
  -- operands to OpCompositeConstruct (type, id, component ids)
  | 44 | 51 =>
    decodeOp { ri with opcode := 80 }
  -- OpSpecConstantOp (52): (type, id, embedded-opcode, args…) — decode the
  -- embedded operation over the outer result type/id
  | 52 =>
    match os with
    | ty :: id :: eop :: args =>
      match decodeOp { opcode := eop, wordCount := ri.wordCount, operands := ty :: id :: args } with
      | .ok o => .ok o
      | .error e => .error s!"OpSpecConstantOp eop={eop} args={args}: {e}"
    | _ => .error s!"OpSpecConstantOp-shape: {ri.operands}"
  -- width-resolved float conversions (wd = the result float/component width)
  | 112 =>
    match os with
    | ty :: r :: a :: _ =>
      match resolveFloatWidth types ty with
      | some wd => .ok (.ufconvert ty r a wd)
      | none => .error "OpConvertUToF: result type is not a float type"
    | _ => .error "OpConvertUToF"
  | 111 =>
    match os with
    | ty :: r :: a :: _ =>
      match resolveFloatWidth types ty with
      | some wd => .ok (.sfconvert ty r a wd)
      | none => .error "OpConvertSToF: result type is not a float type"
    | _ => .error "OpConvertSToF"
  | 110 =>
    match os with
    | ty :: r :: a :: _ =>
      match lookupTy types ty with
      | some (.int _ true) => .ok (.ftos ty r a)
      | some (.vector comp _) =>
        match lookupTy types comp with
        | some (.int _ true) => .ok (.ftos ty r a)
        | _ => .error "OpConvertFToS: the result vector's component is not a signed integer type"
      | _ => .error "OpConvertFToS: result type is not a signed integer type"
    | _ => .error "OpConvertFToS"
  -- SPV_VALVE_mixed_float_dot_product: scalar f32 result, two2-component
  -- f16/bf16 vectors, f32 accumulator
  | 6916 =>
    match os with
    | ty :: r :: v1 :: v2 :: acc :: _ =>
      match lookupTy types ty with
      | some (.float 32) => .ok (.fdot2MixAcc32 ty r v1 v2 acc)
      | _ => .error "OpFDot2MixAcc32VALVE: result type must be scalar float32"
    | _ => .error "OpFDot2MixAcc32VALVE"
  | 115 =>
    match os with
    | ty :: r :: a :: _ =>
      match resolveFloatWidth types ty with
      | some wd => .ok (.fconvert ty r a wd)
      | none => .error "OpFConvert: result type is not a float type"
    | _ => .error "OpFConvert"
  -- extended-instruction dispatch: operands [ty, r, set, inst, args…] route to
  -- the dedicated constructor by GLSL.std.450 instruction number
  | 12 =>
    match os with
    | ty :: r :: set :: inst :: args =>
      match inst with
      | 1 | 4 | 21 | 27 =>
        match args with
        | arg :: _ => .ok (.extInst ty r set inst arg)
        | _ => .error "OpExtInst: missing operand"
      | 26 | 40 =>
        match args with
        | a :: b :: _ => .ok (.fext2 inst ty r a b)
        | _ => .error "OpExtInst: missing operands"
      | 38 =>
        match args with
        | a :: b :: _ => .ok (.iumin ty r a b)
        | _ => .error "OpExtInst: missing operands"
      | 43 =>
        match args with
        | x :: lo :: hi :: _ => .ok (.fclamp ty r x lo hi)
        | _ => .error "OpExtInst: missing operands"
      | 50 =>
        match args with
        | x :: y :: z :: _ => .ok (.ffma ty r x y z)
        | _ => .error "OpExtInst: missing operands"
      | _ => .error s!"OpExtInst: unsupported instruction {inst}"
    | _ => .error "OpExtInst"
  -- OpTypeArray: length already substituted with its constant value by `normalize`
  | 28 =>
    match os with
    | id :: elem :: len :: _ => .ok (.typeArray id elem len)
    | _ => .error "OpTypeArray"
  | _ => decodeOp ri

/-! ### Structural normalisation (increment #14)

The subset has no `OpFunctionCall`/`OpPhi`/`OpSwitch`/`OpVectorShuffle`
constructors, so a decoded module must be *normalised* into the flat,
branch-by-index form `exec` runs: functions are inlined, `OpSwitch` expands to
`OpBranchConditional` chains, `OpVectorShuffle` decomposes into
`OpCompositeExtract`+`OpCompositeConstruct`, `OpPhi` lowers to copies at each
predecessor's end, and `OpUnreachable` becomes a conservative `OpReturn`. The
result's branch targets are label *ids*; `link` then rewrites them to instruction
*indices* (what `exec`'s `pc := target` requires). -/

/-- A parsed function: its parameters (`type`, `id`) and its body instructions
(the run after the `OpFunctionParameter`s, up to but excluding `OpFunctionEnd`). -/
structure FuncDef where
  params : List (Id × Id)
  body : List RawInst
deriving Repr

/-- Split a raw stream into (header instructions before the first `OpFunction`,
entry-function id from `OpEntryPoint`, function definitions). A single `foldl`
tracks the function being accumulated. -/
def splitModule (insts : List RawInst) :
    List RawInst × Option Id × List (Id × FuncDef) :=
  let header := insts.takeWhile fun r => r.opcode != 54
  let entry := (insts.find? fun r => r.opcode == 15).bind fun r => r.operands[1]?
  let step (st : Option (Id × List (Id × Id) × List RawInst) × List (Id × FuncDef))
      (r : RawInst) :
      Option (Id × List (Id × Id) × List RawInst) × List (Id × FuncDef) :=
    let (cur, acc) := st
    if r.opcode == 54 then
      (some (r.operands.getD 1 0, [], []), acc)
    else if r.opcode == 55 then
      match cur with
      | some (id, ps, body) =>
        match r.operands with
        | ty :: p :: _ => (some (id, ps ++ [(ty, p)], body), acc)
        | _ => (some (id, ps, body), acc)
      | none => (none, acc)
    else if r.opcode == 56 then
      match cur with
      | some (id, ps, body) =>
        (none, (id, { params := ps, body := body.reverse }) :: acc)
      | none => (none, acc)
    else
      match cur with
      | some (id, ps, body) => (some (id, ps, r :: body), acc)
      | none => (none, acc)
  let (_, funcs) := insts.foldl step (none, [])
  (header, entry, funcs.reverse)

/-- Rewrite a body's label references (definitions and branch/merge targets) to
fresh ids, so inlining one function twice never duplicates a label id (which
would make index-based `branch` ambiguous). Only label positions are touched;
loop/selection *control* operands are literals and are left alone. Returns the
renamed body and the next fresh id. -/
def renameLabels (fresh : Nat) (body : List RawInst) : List RawInst × Nat :=
  let labelIds := body.filterMap fun r =>
    if r.opcode == 248 then r.operands.head? else none
  let mp := labelIds.zip ((List.range labelIds.length).map (· + fresh))
  let ren (v : Id) : Id :=
    match mp.find? (·.1 == v) with | some (_, v') => v' | none => v
  let fix (r : RawInst) : RawInst :=
    match r.opcode with
    | 248 | 249 | 250 => { r with operands := r.operands.map ren }
    | 246 | 247 =>
      match r.operands with
      | t :: c :: rest => { r with operands := ren t :: c :: rest }
      | vs => { r with operands := vs.map ren }
    | 245 | 251 =>
      -- OpPhi parents / OpSwitch targets sit at the odd operand positions
      -- (values, literals, selector, and types at the even ones are left alone).
      let newOps := ((List.range r.operands.length).zip r.operands).map
        (fun p => if p.1 % 2 == 1 then ren p.2 else p.2)
      { r with operands := newOps }
    | _ => r
  (body.map fix, fresh + labelIds.length)

/-- Inline every `OpFunctionCall` in `body` by splicing the callee's (label-
renamed) body: parameters are initialised with `OpCopyObject` copies from the
call's arguments, `OpReturnValue` becomes copy-the-result + branch to a fresh
continuation label placed after the inlined body, and `OpReturn` branches to it.
`partial` because the call graph's acyclicity (Vulkan forbids recursion) is not
proved here. -/
partial def inlineCalls (funcs : List (Id × FuncDef)) (fresh : Nat)
    (body : List RawInst) : List RawInst × Nat :=
  match body with
  | [] => ([], fresh)
  | r :: tail =>
    if r.opcode == 57 then
      let callTy := r.operands.getD 0 0
      let callId := r.operands.getD 1 0
      let fnId := r.operands.getD 2 0
      let args := r.operands.drop 3
      match funcs.find? (·.1 == fnId) with
      | none =>
        let (rest, f) := inlineCalls funcs fresh tail
        (rest, f)
      | some (_, fd) =>
        let cont := fresh
        let fresh := fresh + 1
        let (renBody, fresh) := renameLabels fresh fd.body
        -- recurse: expand any calls *within* the callee's body too
        let (renBody, fresh) := inlineCalls funcs fresh renBody
        let initP := fd.params.zipWith (fun tp a =>
          match tp with
          | (pty, p) => ({ opcode := 83, wordCount := 4, operands := [pty, p, a] } : RawInst))
          args
        let finish (rr : RawInst) : List RawInst :=
          if rr.opcode == 254 then
            [ { opcode := 83, wordCount := 4, operands := [callTy, callId, rr.operands.getD 0 0] }
            , { opcode := 249, wordCount := 2, operands := [cont] } ]
          else if rr.opcode == 253 then
            [ { opcode := 249, wordCount := 2, operands := [cont] } ]
          else [ rr ]
        let renBody := renBody.flatMap finish
        let (rest, fresh) := inlineCalls funcs fresh tail
        (initP ++ renBody ++ [{ opcode := 248, wordCount := 2, operands := [cont] }] ++ rest, fresh)
    else
      let (rest, fresh) := inlineCalls funcs fresh tail
      (r :: rest, fresh)

/-- The result type of the instruction that defines `id` (first
result-producing instruction with `id` in result position). -/
def findDefType (insts : List RawInst) (id : Id) : Option Id :=
  let noRes (op : Nat) : Bool :=
    op == 62 || op == 224 || op == 225 || op == 246 || op == 247 || op == 248
      || op == 249 || op == 250 || op == 251 || op == 253 || op == 254 || op == 255
  (insts.find? fun r => !noRes r.opcode && r.operands[1]? == some id)
    |>.map (fun r => r.operands.getD 0 0)

/-- A bool type id in the module (result type for `OpIEqual`). -/
def findBoolType (insts : List RawInst) : Option Id :=
  (insts.find? fun r => r.opcode == 20).map (fun r => r.operands.getD 0 0)

/-- Is this opcode a block terminator? -/
def isTerm (op : Nat) : Bool :=
  op == 249 || op == 250 || op == 251 || op == 253 || op == 254 || op == 255

/-- Expand an `OpSwitch` into an `OpIEqual` + `OpBranchConditional` chain: test
the selector against each case literal (as a constant of the selector's type)
and branch to its target, falling through to the next test, ending at the
default. Fresh ids supply the constants, comparisons, and continuation labels. -/
def expandSwitch (selTy boolTy sel dflt : Id) (pairs : List (Nat × Id))
    (fresh : Nat) : List RawInst × Nat :=
  match pairs with
  | [] => ([{ opcode := 249, wordCount := 2, operands := [dflt] }], fresh)
  | (lit, tgt) :: rest =>
    let constId := fresh
    let cmpId := fresh + 1
    let const : RawInst := { opcode := 43, wordCount := 4, operands := [selTy, constId, lit] }
    let cmp : RawInst := { opcode := 170, wordCount := 5, operands := [boolTy, cmpId, sel, constId] }
    match rest with
    | [] =>
      let bc : RawInst := { opcode := 250, wordCount := 4, operands := [cmpId, tgt, dflt] }
      ([const, cmp, bc], fresh + 2)
    | _ =>
      let lbl := fresh + 2
      let bc : RawInst := { opcode := 250, wordCount := 4, operands := [cmpId, tgt, lbl] }
      let li : RawInst := { opcode := 248, wordCount := 2, operands := [lbl] }
      let (more, f') := expandSwitch selTy boolTy sel dflt rest (fresh + 3)
      ([const, cmp, bc, li] ++ more, f')

/-- Type-declaration opcodes (their result id sits first, unlike value
instructions). -/
def typeDeclOpcode : Nat → Bool
  | 19 | 20 | 21 | 22 | 23 | 24 | 25 | 26 | 27 | 28 | 29 | 30 | 31 | 32 => true
  | _ => false

/-- The raw type declaration defining `id`. -/
def findTypeDef (insts : List RawInst) (id : Id) : Option RawInst :=
  insts.find? fun r => typeDeclOpcode r.opcode && r.operands.head? == some id

/-- The pointee of a pointer type declaration (`OpTypePointer`: id, sc, pointee). -/
def pointerPointee (insts : List RawInst) (ptrTy : Id) : Option Id :=
  match findTypeDef insts ptrTy with
  | some r => if r.opcode == 32 then r.operands[2]? else none
  | none => none

mutual
/-- Model cell size of a raw type: scalars/vectors/matrices occupy one cell
(the model's `load` reads one cell), arrays `len × elem` cells, structs the
sum of their fields; runtime arrays and pointers are unsized here. -/
def rawCellSize (insts : List RawInst) (consts : List (Id × Int)) :
    Nat → Id → Option Nat
  | 0, _ => none
  | n + 1, tyId =>
    match findTypeDef insts tyId with
    | none => none
    | some r =>
      match r.opcode with
      | 19 | 20 | 21 | 22 | 23 | 24 => some 1
      | 28 =>
        match r.operands with
        | _ :: elem :: lenId :: _ =>
          match consts.find? (·.1 == lenId) with
          | some (_, v) => (rawCellSize insts consts n elem).map (· * v.toNat)
          | none => none
        | _ => none
      | 30 =>
        match r.operands with
        | _ :: fields => sumCells insts consts n fields
        | _ => none
      | _ => none

/-- Sum of cell sizes of a field list. -/
def sumCells (insts : List RawInst) (consts : List (Id × Int)) :
    Nat → List Id → Option Nat
  | 0, _ => none
  | _, [] => some 0
  | n + 1, f :: fs =>
    match rawCellSize insts consts n f, sumCells insts consts n fs with
    | some a, some b => some (a + b)
    | _, _ => none
end

/-- Per-index cell factors for a multi-index access chain: a list of
dynamic `(index id, factor)` terms plus a constant offset (constant
indices and struct-field offsets are folded in). `none` when the chain
needs something the model cannot provide: a *dynamic* struct-field index,
an unsized mid-level size, or a vector-component step (the model stores a
whole vector in one cell). -/
def chainStrides (insts : List RawInst) (consts : List (Id × Int)) :
    Nat → Id → List Id → Option (List (Id × Nat) × Nat)
  | 0, _, _ => none
  | _, _, [] => some ([], 0)
  | n + 1, cur, ix :: rest =>
    match findTypeDef insts cur with
    | none => none
    | some r =>
      match r.opcode with
      | 28 | 29 =>
        -- array / runtime array: the index selects an element
        match r.operands with
        | _ :: elem :: _ =>
          match rawCellSize insts consts n elem, chainStrides insts consts n elem rest with
          | some sz, some (terms, k) =>
            match consts.find? (·.1 == ix) with
            | some (_, v) => some (terms, k + v.toNat * sz)
            | none => some ((ix, sz) :: terms, k)
          | _, _ => none
        | _ => none
      | 30 =>
        -- struct: the index must be a constant; the contribution is the
        -- byte-less cell offset of that field, then continue in the field
        match r.operands, consts.find? (·.1 == ix) with
        | _ :: fields, some (_, v) =>
          let c := v.toNat
          match sumCells insts consts n (fields.take c), fields[c]? with
          | some off, some fty =>
            (chainStrides insts consts n fty rest).map fun (terms, k) => (terms, k + off)
          | _, _ => none
        | _, _ => none
      | _ => none

/-- Lower a multi-index `OpAccessChain` to arithmetic plus a single-index
chain (the model's `exec` models one index as `base + i`). Emits stride
constants, `OpIMul`/`OpIAdd` at int32 (the exec rule requires operand
widths equal to the result width) and the final single-index chain.
Returns the replacement instructions and the updated fresh-id supply. -/
def lowerAccessChain (insts : List RawInst) (consts : List (Id × Int))
    (types : List (Id × TyInfo)) (fresh : Id) (r : RawInst) :
    Option (List RawInst × Id) :=
  match r.operands with
  | ty :: res :: base :: idxs =>
    if idxs.length ≤ 1 then none
    else
      match findDefType insts base with
      | none => none
      | some baseTy =>
      match pointerPointee insts baseTy with
      | none => none
      | some pointee =>
      match chainStrides insts consts 16 pointee idxs with
      | none => none
      | some (terms, k) =>
      -- an integer type for the arithmetic: prefer int32 (program indices
      -- are int32 and exec requires operand widths equal to the result width)
      match (types.find? fun p => match p.2 with | .int 32 _ => true | _ => false).map (·.1) with
      | none => none
      | some intTy =>
      -- stride constants and multiplications for the dynamic terms
      let foldTerms (st : List RawInst × Id × List Id) (t : Id × Nat) :
          List RawInst × Id × List Id :=
        let (acc, fr, ids) := st
        let (idx, fac) := t
        if fac = 1 then (acc, fr, ids ++ [idx])
        else
          let sid := fr
          let cid := fr + 1
          (acc ++ [({ opcode := 43, wordCount := 4, operands := [intTy, sid, fac] } : RawInst),
                   ({ opcode := 132, wordCount := 5, operands := [intTy, cid, idx, sid] } : RawInst)],
           fr + 2, ids ++ [cid])
      let (acc1, fr1, ids1) := terms.foldl foldTerms ([], fresh, [])
      -- the constant part (folded struct offsets / constant indices)
      let (acc2, fr2, ids2) :=
        if k = 0 then (acc1, fr1, ids1)
        else
          let cid := fr1
          (acc1 ++ [({ opcode := 43, wordCount := 4, operands := [intTy, cid, k] } : RawInst)],
           fr1 + 1, ids1 ++ [cid])
      -- sum the contributions
      let foldSum (st : List RawInst × Id × Id) (x : Id) : List RawInst × Id × Id :=
        let (acc, fr, accId) := st
        let nid := fr
        (acc ++ [({ opcode := 128, wordCount := 5, operands := [intTy, nid, accId, x] } : RawInst)],
         fr + 1, nid)
      let (acc3, fr3, totalId) :=
        match ids2 with
        | [] =>
          let cid := fr2
          (acc2 ++ [({ opcode := 43, wordCount := 4, operands := [intTy, cid, 0] } : RawInst)],
           fr2 + 1, cid)
        | x :: rest => rest.foldl foldSum (acc2, fr2, x)
      some (acc3 ++ [({ opcode := 65, wordCount := 5, operands := [ty, res, base, totalId] } : RawInst)],
            fr3)
  | _ => none

/-- Per-instruction normalisation with a fresh-id supply: `OpUnreachable`→
`OpReturn`, `OpTypeArray` length resolution, `OpVectorShuffle` decomposition
into `OpCompositeExtract`+`OpCompositeConstruct`, and `OpSwitch` expansion. -/
def transformPass (types : List (Id × TyInfo)) (consts : List (Id × Int))
    (insts : List RawInst) (fresh : Nat) : List RawInst × Nat :=
  insts.foldl (fun (st : List RawInst × Nat) r =>
    let (out, f) := st
    if r.opcode == 255 then
      (out ++ [{ r with opcode := 253 }], f)
    else if r.opcode == 28 then
      match r.operands with
      | id :: elem :: lenId :: rest =>
        match consts.find? (·.1 == lenId) with
        | some (_, v) => (out ++ [{ r with operands := [id, elem, v.toNat] ++ rest }], f)
        | none => (out ++ [r], f)
      | _ => (out ++ [r], f)
    else if r.opcode == 79 then
      match r.operands with
      | ty :: res :: v1 :: v2 :: comps =>
        match lookupTy types ty with
        | some (.vector compTy n) =>
          let step (s : List RawInst × Nat × List Id) (c : Nat) :=
            let (os, ff, tmps) := s
            let src := if c < n then v1 else v2
            let idx := if c < n then c else c - n
            let ex : RawInst := { opcode := 81, wordCount := 5, operands := [compTy, ff, src, idx] }
            (os ++ [ex], ff + 1, tmps ++ [ff])
          let (exs, f', tmps) := comps.foldl step ([], f, [])
          let ctor : RawInst := { opcode := 80, wordCount := 3 + tmps.length, operands := [ty, res] ++ tmps }
          (out ++ exs ++ [ctor], f')
        | _ => (out ++ [r], f)
      | _ => (out ++ [r], f)
    else if r.opcode == 251 then
      match r.operands with
      | sel :: dflt :: caseOps =>
        match findDefType insts sel, findBoolType insts with
        | some selTy, some boolTy =>
          let pairs := (List.range (caseOps.length / 2)).filterMap fun i =>
            match caseOps[2*i]?, caseOps[2*i+1]? with
            | some lit, some tgt => some (lit, tgt)
            | _, _ => none
          let (chain, f') := expandSwitch selTy boolTy sel dflt pairs f
          (out ++ chain, f')
        | _, _ => (out ++ [r], f)
      | _ => (out ++ [r], f)
    else if r.opcode == 65 then
      -- multi-index OpAccessChain: lower to arithmetic + a single-index
      -- chain (exec models one index only); unresolved chains pass through
      -- unchanged (exec reports the modelled-subset boundary)
      match r.operands with
      | _ :: _ :: _ :: idxs =>
        if idxs.length ≤ 1 then (out ++ [r], f)
        else
          match lowerAccessChain insts consts types f r with
          | some (repl, f') => (out ++ repl, f')
          | none => (out ++ [r], f)
      | _ => (out ++ [r], f)
    else (out ++ [r], f)
  ) ([], fresh)

/-- Lower `OpPhi` to `OpCopyObject` at each predecessor's terminator (SSA
destruction) and drop the phi itself. Each phi's result id is unique, so a copy
at a predecessor sets it only for that edge; dominance guarantees no other
block reads it before its own predecessor's copy. -/
def lowerPhi (insts : List RawInst) : List RawInst :=
  let phis : List (Id × Id × List (Id × Id)) :=
    insts.filterMap fun r =>
      if r.opcode == 245 then
        match r.operands with
        | ty :: res :: pairs =>
          let prs := (List.range (pairs.length / 2)).filterMap fun i =>
            match pairs[2*i]?, pairs[2*i+1]? with
            | some v, some p => some (v, p)
            | _, _ => none
          some (ty, res, prs)
        | _ => none
      else none
  (insts.foldl (fun (st : List RawInst × Option Id) r =>
    let (acc, cur) := st
    if r.opcode == 248 then
      (acc ++ [r], some (r.operands.getD 0 0))
    else if r.opcode == 245 then
      (acc, cur)
    else if isTerm r.opcode then
      let copies := match cur with
        | some l =>
          phis.filterMap fun p =>
            match p with
            | (ty, res, prs) =>
              match prs.find? (·.2 == l) with
              | some (v, _) => some ({ opcode := 83, wordCount := 4, operands := [ty, res, v] } : RawInst)
              | none => none
        | none => []
      (acc ++ copies ++ [r], cur)
    else
      (acc ++ [r], cur)
  ) ([], none)).1

/-- Normalise a raw module to a flat stream: header + entry function with calls
inlined, then per-instruction transforms (unreachable/typeArray/shuffle/switch),
then phi lowering. Fresh ids start at `bound`. -/
def normalize (bound : Nat) (insts : List RawInst) : List RawInst :=
  let (header, entry, funcs) := splitModule insts
  let entryBody := match entry with
    | some eid => ((funcs.find? (·.1 == eid)).map (·.2.body)).getD []
    | none => []
  let (expanded, _) := inlineCalls funcs bound entryBody
  let all := header ++ expanded
  let types := collectTypes all
  let consts := collectConstants types all
  let (step1, _) := transformPass types consts all bound
  lowerPhi step1

/-- Decode a normalised module's instruction stream: skip declarative
instructions, map semantic ones (resolving `OpConstant` against the type
table), and fail on the first still-deferred semantic instruction. -/
def decodeProgram (bound : Nat) (insts : List RawInst) : Except String (List Op) :=
  let norm := normalize bound insts
  let types := collectTypes norm
  let rec go : List RawInst → Except String (List Op)
    | [] => .ok []
    | r :: rs =>
      if isDeclOpcode r.opcode then go rs
      else
        match decodeOpTy types r with
        | .error e => .error e
        | .ok o =>
          match go rs with
          | .error e => .error e
          | .ok rest => .ok (o :: rest)
  go norm

/-- Label positions in a program: `(label id, index)` for every `Op.label`. -/
def labelPositions (prog : List Op) : List (Id × Nat) :=
  ((List.range prog.length).zip prog).filterMap fun p =>
    match p with
    | (i, .label id) => some (id, i)
    | _ => none

/-- Resolve a label id to its instruction index, or error if undefined. -/
def resolveLabel (lblAt : List (Id × Nat)) (t : Id) : Except String Nat :=
  match lblAt.find? (·.1 == t) with
  | some (_, i) => .ok i
  | none => .error s!"unresolved label {t}"

/-- Rewrite a program's branch and merge targets from label ids to indices
(leaving every other instruction — and labels themselves — unchanged). -/
def rewriteTargets (lblAt : List (Id × Nat)) (o : Op) : Except String Op :=
  match o with
  | .branch t => (resolveLabel lblAt t).map Op.branch
  | .branchConditional c t f => do
    let t' ← resolveLabel lblAt t
    let f' ← resolveLabel lblAt f
    pure (.branchConditional c t' f')
  | .loopMerge m ctl => (resolveLabel lblAt m).map fun m' => .loopMerge m' ctl
  | .selectionMerge m ctl => (resolveLabel lblAt m).map fun m' => .selectionMerge m' ctl
  | _ => pure o

/-- Rewrite every instruction's targets — a structural-recursion spelling of
`List.mapM (rewriteTargets lblAt)` that inducts cleanly (unlike `List.mapM`'s
accumulator `.loop`). Written with an explicit `match` (not `do`) so `simp`
iota-reduces it. -/
def rewriteAll (lblAt : List (Id × Nat)) : List Op → Except String (List Op)
  | [] => .ok []
  | o :: os =>
    match rewriteTargets lblAt o with
    | .error e => .error e
    | .ok o' =>
      match rewriteAll lblAt os with
      | .error e => .error e
      | .ok os' => .ok (o' :: os')

/-- Resolve a decoded program's label-id branch and merge targets to instruction
*indices* — what `exec`'s `pc := target` and `Module.targetsResolved` require —
producing a runnable `Module`. -/
def link (prog : List Op) : Except String Module := do
  let linked ← rewriteAll (labelPositions prog) prog
  pure linked.toArray

/-- Decode a SPIR-V binary into a runnable, linked `Module`: word-stream decode,
structural normalisation, per-opcode mapping, and label-id → index resolution. -/
def decodeLinked (ws : List Nat) : Except String Module := do
  let m ← decodeModule ws
  let ops ← decodeProgram m.header.bound m.insts
  link ops

/-- `List.find?` returning `some x` means `x` is in the list. -/
theorem find?_mem {α} (p : α → Bool) (l : List α) (x : α)
    (h : List.find? p l = some x) : x ∈ l := by
  induction l with
  | nil => simp [List.find?] at h
  | cons a l ih =>
    simp only [List.find?] at h
    cases hf : p a with
    | false => simp [hf] at h; exact List.mem_cons_of_mem _ (ih h)
    | true => simp [hf] at h; subst h; exact List.mem_cons_self

/-- A member of a `zip` sits at the shared index in both lists. -/
theorem zip_get {α β} (l₁ : List α) :
    ∀ (l₂ : List β) (a : α) (b : β), (a, b) ∈ List.zip l₁ l₂ →
      ∃ k : Nat, l₁[k]? = some a ∧ l₂[k]? = some b := by
  induction l₁ with
  | nil => intro l₂ a b h; simp [List.zip] at h
  | cons x xs ih =>
    intro l₂ a b h
    cases l₂ with
    | nil => simp [List.zip] at h
    | cons y ys =>
      simp only [List.zip] at h
      rcases List.mem_cons.1 h with h | h
      · simp at h; rcases h with ⟨rfl, rfl⟩
        exact ⟨0, rfl, rfl⟩
      · rcases ih ys a b h with ⟨k, hk1, hk2⟩
        exact ⟨k + 1, hk1, hk2⟩

/-- Membership in `labelPositions` pins the label to that instruction index. -/
theorem labelPositions_mem (ops : List Op) (id : Id) (i : Nat)
    (h : (id, i) ∈ labelPositions ops) : ops[i]? = some (.label id) := by
  unfold labelPositions at h
  rcases List.mem_filterMap.mp h with ⟨⟨j, op⟩, hzip, heq⟩
  cases op with
  | label l =>
    simp at heq
    rcases heq with ⟨rfl, rfl⟩
    rcases zip_get _ _ _ _ hzip with ⟨k, hk1, hk2⟩
    rcases List.getElem?_eq_some_iff.mp hk1 with ⟨hklt, _⟩
    have hklt2 : k < ops.length := by simpa using hklt
    have heq2 : (List.range ops.length)[k]? = some k := List.getElem?_range hklt2
    simp [heq2] at hk1
    rw [hk1] at hk2
    exact hk2
  | _ => simp at heq

/-- `rewriteTargets` yielding `.branch t` means the input was a `.branch`,
whose label id resolved to index `t`. -/
theorem rewriteTargets_branch_src {lblAt : List (Id × Nat)} {x : Op} {t : Nat}
    (h : rewriteTargets lblAt x = .ok (.branch t)) :
    ∃ t', x = .branch t' ∧ resolveLabel lblAt t' = .ok t := by
  cases x with
  | branch t' =>
    simp only [rewriteTargets] at h
    cases hf : resolveLabel lblAt t' with
    | error e => simp [hf, Except.map] at h
    | ok v =>
      simp [hf, Except.map] at h
      subst h
      exact ⟨t', rfl, hf⟩
  | branchConditional c t' f' =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt t' with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (Op.branch t) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      cases h2 : resolveLabel lblAt f' with
      | error e =>
        simp [h2] at h
        have h' : (Except.error e : Except String Op) = .ok (Op.branch t) := h
        simp at h'
      | ok w =>
        simp [h2] at h
        have h' : (.ok (.branchConditional c v w) : Except String Op) = .ok (Op.branch t) := h
        simp at h'
  | loopMerge m ctl =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt m with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (Op.branch t) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      have h' : (.ok (.loopMerge v ctl) : Except String Op) = .ok (Op.branch t) := h
      simp at h'
  | selectionMerge m ctl =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt m with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (Op.branch t) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      have h' : (.ok (.selectionMerge v ctl) : Except String Op) = .ok (Op.branch t) := h
      simp at h'
  | _ =>
    exact absurd h (by
      intro heq
      simp only [rewriteTargets] at heq
      have h' : (.ok _ : Except String Op) = .ok (Op.branch t) := heq
      simp at h')

/-- `rewriteTargets` leaves a label unchanged. -/
@[simp] theorem rewriteTargets_label (lblAt : List (Id × Nat)) (id : Id) :
    rewriteTargets lblAt (.label id) = .ok (.label id) := rfl

/-- A successful `rewriteAll` applies `rewriteTargets` element-wise (forward). -/
theorem rewriteAll_ok_nth (lblAt : List (Id × Nat)) :
    ∀ (xs ys : List Op), rewriteAll lblAt xs = .ok ys →
      ∀ (i : Nat) (x : Op), xs[i]? = some x →
        ∃ y, ys[i]? = some y ∧ rewriteTargets lblAt x = .ok y := by
  intro xs
  induction xs with
  | nil => intro ys h i x hx; simp [rewriteAll] at h; subst h; simp at hx
  | cons x0 xs ih =>
    intro ys h i x hx
    simp [rewriteAll] at h
    cases hf : rewriteTargets lblAt x0 with
    | error e => simp [hf] at h
    | ok y0 =>
      simp [hf] at h
      cases hll : rewriteAll lblAt xs with
      | error e => simp [hll] at h
      | ok ys' =>
        simp [hll] at h
        subst h
        cases i with
        | zero => simp at hx; subst hx; exact ⟨y0, rfl, hf⟩
        | succ j => simp at hx; exact ih ys' hll j x hx

/-- A successful `rewriteAll` inverts element-wise (reverse): an output came
from `rewriteTargets` of the corresponding input. -/
theorem rewriteAll_ok_nth_rev (lblAt : List (Id × Nat)) :
    ∀ (xs ys : List Op), rewriteAll lblAt xs = .ok ys →
      ∀ (i : Nat) (y : Op), ys[i]? = some y →
        ∃ x, xs[i]? = some x ∧ rewriteTargets lblAt x = .ok y := by
  intro xs
  induction xs with
  | nil => intro ys h i y hy; simp [rewriteAll] at h; subst h; simp at hy
  | cons x0 xs ih =>
    intro ys h i y hy
    simp [rewriteAll] at h
    cases hf : rewriteTargets lblAt x0 with
    | error e => simp [hf] at h
    | ok y0 =>
      simp [hf] at h
      cases hll : rewriteAll lblAt xs with
      | error e => simp [hll] at h
      | ok ys' =>
        simp [hll] at h
        subst h
        cases i with
        | zero => simp at hy; subst hy; exact ⟨x0, rfl, hf⟩
        | succ j => simp at hy; exact ih ys' hll j y hy

/-- Bridge: an in-range array read of `l.toArray` agrees with the list read. -/
theorem toArray_getElem (l : List Op) (i : Nat) (h : i < l.length) :
    l.toArray[i] = l[i] := by simp

/-- Bridge: `getElem?` on `l.toArray` agrees with the list. -/
theorem toArray_getElem? (l : List Op) (i : Nat) :
    l.toArray[i]? = l[i]? := by simp

/-- `rewriteTargets` yielding `.branchConditional c t f` means the input was a
`.branchConditional` whose label ids resolved to indices `t` and `f`. -/
theorem rewriteTargets_branchConditional_src {lblAt : List (Id × Nat)} {x : Op}
    {c : Id} {t f : Nat}
    (h : rewriteTargets lblAt x = .ok (.branchConditional c t f)) :
    ∃ t' f', x = .branchConditional c t' f' ∧
      resolveLabel lblAt t' = .ok t ∧ resolveLabel lblAt f' = .ok f := by
  cases x with
  | branch t' =>
    simp only [rewriteTargets] at h
    cases hf : resolveLabel lblAt t' with
    | error e => simp [hf, Except.map] at h
    | ok v => simp [hf, Except.map] at h
  | branchConditional c₀ t₀ f₀ =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt t₀ with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (.branchConditional c t f) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      cases h2 : resolveLabel lblAt f₀ with
      | error e =>
        simp [h2] at h
        have h' : (Except.error e : Except String Op) = .ok (.branchConditional c t f) := h
        simp at h'
      | ok w =>
        simp [h2] at h
        have h' : (.ok (.branchConditional c₀ v w) : Except String Op) =
            .ok (.branchConditional c t f) := h
        simp at h'
        rcases h' with ⟨rfl, rfl, rfl⟩
        exact ⟨t₀, f₀, rfl, h1, h2⟩
  | loopMerge m₀ ctl =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt m₀ with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (.branchConditional c t f) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      have h' : (.ok (.loopMerge v ctl) : Except String Op) =
          .ok (.branchConditional c t f) := h
      simp at h'
  | selectionMerge m₀ ctl =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt m₀ with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (.branchConditional c t f) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      have h' : (.ok (.selectionMerge v ctl) : Except String Op) =
          .ok (.branchConditional c t f) := h
      simp at h'
  | _ =>
    exact absurd h (by
      intro heq
      simp only [rewriteTargets] at heq
      have h' : (.ok _ : Except String Op) = .ok (.branchConditional c t f) := heq
      simp at h')

/-- `rewriteTargets` yielding `.loopMerge t ctl` means the input was a
`.loopMerge` with the same control word whose label id resolved to `t`. -/
theorem rewriteTargets_loopMerge_src {lblAt : List (Id × Nat)} {x : Op} {t ctl : Nat}
    (h : rewriteTargets lblAt x = .ok (.loopMerge t ctl)) :
    ∃ t', x = .loopMerge t' ctl ∧ resolveLabel lblAt t' = .ok t := by
  cases x with
  | branch t' =>
    simp only [rewriteTargets] at h
    cases hf : resolveLabel lblAt t' with
    | error e => simp [hf, Except.map] at h
    | ok v => simp [hf, Except.map] at h
  | branchConditional c₀ t₀ f₀ =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt t₀ with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (.loopMerge t ctl) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      cases h2 : resolveLabel lblAt f₀ with
      | error e =>
        simp [h2] at h
        have h' : (Except.error e : Except String Op) = .ok (.loopMerge t ctl) := h
        simp at h'
      | ok w =>
        simp [h2] at h
        have h' : (.ok (.branchConditional c₀ v w) : Except String Op) =
            .ok (.loopMerge t ctl) := h
        simp at h'
  | loopMerge m₀ ctl₂ =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt m₀ with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (.loopMerge t ctl) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      have h' : (.ok (.loopMerge v ctl₂) : Except String Op) = .ok (.loopMerge t ctl) := h
      simp at h'
      rcases h' with ⟨rfl, rfl⟩
      exact ⟨m₀, rfl, h1⟩
  | selectionMerge m₀ ctl₂ =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt m₀ with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (.loopMerge t ctl) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      have h' : (.ok (.selectionMerge v ctl₂) : Except String Op) =
          .ok (.loopMerge t ctl) := h
      simp at h'
  | _ =>
    exact absurd h (by
      intro heq
      simp only [rewriteTargets] at heq
      have h' : (.ok _ : Except String Op) = .ok (.loopMerge t ctl) := heq
      simp at h')

/-- `rewriteTargets` yielding `.selectionMerge t ctl` means the input was a
`.selectionMerge` with the same control word whose label id resolved to `t`. -/
theorem rewriteTargets_selectionMerge_src {lblAt : List (Id × Nat)} {x : Op} {t ctl : Nat}
    (h : rewriteTargets lblAt x = .ok (.selectionMerge t ctl)) :
    ∃ t', x = .selectionMerge t' ctl ∧ resolveLabel lblAt t' = .ok t := by
  cases x with
  | branch t' =>
    simp only [rewriteTargets] at h
    cases hf : resolveLabel lblAt t' with
    | error e => simp [hf, Except.map] at h
    | ok v => simp [hf, Except.map] at h
  | branchConditional c₀ t₀ f₀ =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt t₀ with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (.selectionMerge t ctl) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      cases h2 : resolveLabel lblAt f₀ with
      | error e =>
        simp [h2] at h
        have h' : (Except.error e : Except String Op) = .ok (.selectionMerge t ctl) := h
        simp at h'
      | ok w =>
        simp [h2] at h
        have h' : (.ok (.branchConditional c₀ v w) : Except String Op) =
            .ok (.selectionMerge t ctl) := h
        simp at h'
  | loopMerge m₀ ctl₂ =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt m₀ with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (.selectionMerge t ctl) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      have h' : (.ok (.loopMerge v ctl₂) : Except String Op) =
          .ok (.selectionMerge t ctl) := h
      simp at h'
  | selectionMerge m₀ ctl₂ =>
    simp only [rewriteTargets] at h
    cases h1 : resolveLabel lblAt m₀ with
    | error e =>
      simp [h1] at h
      have h' : (Except.error e : Except String Op) = .ok (.selectionMerge t ctl) := h
      simp at h'
    | ok v =>
      simp [h1] at h
      have h' : (.ok (.selectionMerge v ctl₂) : Except String Op) =
          .ok (.selectionMerge t ctl) := h
      simp at h'
      rcases h' with ⟨rfl, rfl⟩
      exact ⟨m₀, rfl, h1⟩
  | _ =>
    exact absurd h (by
      intro heq
      simp only [rewriteTargets] at heq
      have h' : (.ok _ : Except String Op) = .ok (.selectionMerge t ctl) := heq
      simp at h')

/-- A successful `resolveLabel` means the label id sits at that index. -/
theorem resolveLabel_mem {lblAt : List (Id × Nat)} {t t' : Nat}
    (h : resolveLabel lblAt t' = .ok t) : ∃ id, (id, t) ∈ lblAt := by
  unfold resolveLabel at h
  cases hf : lblAt.find? (·.1 == t') with
  | none => simp [hf] at h
  | some pair =>
    obtain ⟨id, i⟩ := pair
    simp [hf] at h
    subst h
    exact ⟨id, find?_mem _ _ _ hf⟩

/-- A successful `link` yields a module whose branch targets are label
positions (label ids were resolved against `labelPositions`). -/
theorem link_targetsResolved {prog : List Op} {m : Module}
    (h : link prog = .ok m) : Module.targetsResolved m := by
  delta link at h
  cases hr : rewriteAll (labelPositions prog) prog with
  | error e =>
    rw [hr] at h
    have h' : (Except.error e : Except String Module) = .ok m := h
    simp at h'
  | ok linked =>
    rw [hr] at h
    have h' : (Except.ok linked.toArray : Except String Module) = .ok m := h
    injection h' with hm
    subst hm
    unfold Module.targetsResolved
    intro p
    cases hp : linked.toArray[p] with
    | branch t =>
      have hpb : p.val < linked.length := by simpa using p.isLt
      have hp2 : linked.toArray[p.val] = Op.branch t := hp
      have hpl : linked[p.val] = Op.branch t := by
        rwa [toArray_getElem linked p.val hpb] at hp2
      have hlk : linked[p.val]? = some (.branch t) :=
        List.getElem?_eq_some_iff.mpr ⟨hpb, hpl⟩
      rcases rewriteAll_ok_nth_rev (labelPositions prog) prog linked hr p.val
        (.branch t) hlk with ⟨x, _, hxr⟩
      rcases rewriteTargets_branch_src hxr with ⟨t', _, hres⟩
      rcases resolveLabel_mem hres with ⟨id, hmem⟩
      have hlab : prog[t]? = some (.label id) := labelPositions_mem prog id t hmem
      rcases rewriteAll_ok_nth (labelPositions prog) prog linked hr t
        (.label id) hlab with ⟨y, hy, hyr⟩
      simp [rewriteTargets_label] at hyr
      subst hyr
      exact ⟨id, by simpa using hy⟩
    | branchConditional c₀ t f =>
      have hpb : p.val < linked.length := by simpa using p.isLt
      have hp2 : linked.toArray[p.val] = Op.branchConditional c₀ t f := hp
      have hpl : linked[p.val] = Op.branchConditional c₀ t f := by
        rwa [toArray_getElem linked p.val hpb] at hp2
      have hlk : linked[p.val]? = some (.branchConditional c₀ t f) :=
        List.getElem?_eq_some_iff.mpr ⟨hpb, hpl⟩
      rcases rewriteAll_ok_nth_rev (labelPositions prog) prog linked hr p.val
        (.branchConditional c₀ t f) hlk with ⟨x, _, hxr⟩
      rcases rewriteTargets_branchConditional_src hxr with
        ⟨t', f', _, hres1, hres2⟩
      rcases resolveLabel_mem hres1 with ⟨id₁, hmem1⟩
      rcases resolveLabel_mem hres2 with ⟨id₂, hmem2⟩
      have hlab1 : prog[t]? = some (.label id₁) :=
        labelPositions_mem prog id₁ t hmem1
      have hlab2 : prog[f]? = some (.label id₂) :=
        labelPositions_mem prog id₂ f hmem2
      rcases rewriteAll_ok_nth (labelPositions prog) prog linked hr t
        (.label id₁) hlab1 with ⟨y₁, hy1, hyr1⟩
      simp [rewriteTargets_label] at hyr1
      subst hyr1
      rcases rewriteAll_ok_nth (labelPositions prog) prog linked hr f
        (.label id₂) hlab2 with ⟨y₂, hy2, hyr2⟩
      simp [rewriteTargets_label] at hyr2
      subst hyr2
      exact ⟨id₁, id₂, by simpa using hy1, by simpa using hy2⟩
    | _ =>
      trivial

/-- A successful `decodeLinked` yields a module with resolved branch targets. -/
theorem decodeLinked_targetsResolved {ws : List Nat} {m : Module}
    (h : decodeLinked ws = .ok m) : Module.targetsResolved m := by
  delta decodeLinked at h
  cases hm : decodeModule ws with
  | error e =>
    rw [hm] at h
    have h' : (Except.error e : Except String Module) = .ok m := h
    simp at h'
  | ok m₀ =>
    rw [hm] at h
    have h' : ((do let ops ← decodeProgram m₀.header.bound m₀.insts; link ops) :
        Except String Module) = .ok m := h
    cases hd : decodeProgram m₀.header.bound m₀.insts with
    | error e =>
      rw [hd] at h'
      have h'' : (Except.error e : Except String Module) = .ok m := h'
      simp at h''
    | ok ops =>
      rw [hd] at h'
      have h'' : (link ops : Except String Module) = .ok m := h'
      exact link_targetsResolved h''

/-- A successful `link` yields a module whose merge targets are label
positions (the mirror of `link_targetsResolved` for `mergesResolved`). -/
theorem link_mergesResolved {prog : List Op} {m : Module}
    (h : link prog = .ok m) : Module.mergesResolved m := by
  delta link at h
  cases hr : rewriteAll (labelPositions prog) prog with
  | error e =>
    rw [hr] at h
    have h' : (Except.error e : Except String Module) = .ok m := h
    simp at h'
  | ok linked =>
    rw [hr] at h
    have h' : (Except.ok linked.toArray : Except String Module) = .ok m := h
    injection h' with hm
    subst hm
    unfold Module.mergesResolved
    intro p
    cases hp : linked.toArray[p] with
    | loopMerge t ctl =>
      have hpb : p.val < linked.length := by simpa using p.isLt
      have hp2 : linked.toArray[p.val] = Op.loopMerge t ctl := hp
      have hpl : linked[p.val] = Op.loopMerge t ctl := by
        rwa [toArray_getElem linked p.val hpb] at hp2
      have hlk : linked[p.val]? = some (.loopMerge t ctl) :=
        List.getElem?_eq_some_iff.mpr ⟨hpb, hpl⟩
      rcases rewriteAll_ok_nth_rev (labelPositions prog) prog linked hr p.val
        (.loopMerge t ctl) hlk with ⟨x, _, hxr⟩
      rcases rewriteTargets_loopMerge_src hxr with ⟨t', _, hres⟩
      rcases resolveLabel_mem hres with ⟨id, hmem⟩
      have hlab : prog[t]? = some (.label id) := labelPositions_mem prog id t hmem
      rcases rewriteAll_ok_nth (labelPositions prog) prog linked hr t
        (.label id) hlab with ⟨y, hy, hyr⟩
      simp [rewriteTargets_label] at hyr
      subst hyr
      exact ⟨id, by simpa using hy⟩
    | selectionMerge t ctl =>
      have hpb : p.val < linked.length := by simpa using p.isLt
      have hp2 : linked.toArray[p.val] = Op.selectionMerge t ctl := hp
      have hpl : linked[p.val] = Op.selectionMerge t ctl := by
        rwa [toArray_getElem linked p.val hpb] at hp2
      have hlk : linked[p.val]? = some (.selectionMerge t ctl) :=
        List.getElem?_eq_some_iff.mpr ⟨hpb, hpl⟩
      rcases rewriteAll_ok_nth_rev (labelPositions prog) prog linked hr p.val
        (.selectionMerge t ctl) hlk with ⟨x, _, hxr⟩
      rcases rewriteTargets_selectionMerge_src hxr with ⟨t', _, hres⟩
      rcases resolveLabel_mem hres with ⟨id, hmem⟩
      have hlab : prog[t]? = some (.label id) := labelPositions_mem prog id t hmem
      rcases rewriteAll_ok_nth (labelPositions prog) prog linked hr t
        (.label id) hlab with ⟨y, hy, hyr⟩
      simp [rewriteTargets_label] at hyr
      subst hyr
      exact ⟨id, by simpa using hy⟩
    | _ =>
      trivial

/-- A successful `decodeLinked` yields a module whose merge targets are
label positions. -/
theorem decodeLinked_mergesResolved {ws : List Nat} {m : Module}
    (h : decodeLinked ws = .ok m) : Module.mergesResolved m := by
  delta decodeLinked at h
  cases hm : decodeModule ws with
  | error e =>
    rw [hm] at h
    have h' : (Except.error e : Except String Module) = .ok m := h
    simp at h'
  | ok m₀ =>
    rw [hm] at h
    have h' : ((do let ops ← decodeProgram m₀.header.bound m₀.insts; link ops) :
        Except String Module) = .ok m := h
    cases hd : decodeProgram m₀.header.bound m₀.insts with
    | error e =>
      rw [hd] at h'
      have h'' : (Except.error e : Except String Module) = .ok m := h'
      simp at h''
    | ok ops =>
      rw [hd] at h'
      have h'' : (link ops : Except String Module) = .ok m := h'
      exact link_mergesResolved h''

/-- **Bounded control-flow well-formedness of a decoded module**: both
branch and merge targets resolve to label positions (the full
`Module.cfResolved` pair, tying `decodeLinked` to the `exec` driver's
target requirements). -/
theorem decodeLinked_cfResolved {ws : List Nat} {m : Module}
    (h : decodeLinked ws = .ok m) : Module.cfResolved m :=
  ⟨decodeLinked_targetsResolved h, decodeLinked_mergesResolved h⟩

end PtxSem.Spirv
