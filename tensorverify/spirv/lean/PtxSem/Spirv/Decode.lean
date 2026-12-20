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

end PtxSem.Spirv
