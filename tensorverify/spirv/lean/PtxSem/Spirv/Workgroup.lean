module

public import PtxSem.Spirv.Semantics

@[expose] public section

/-! Workgroup-level semantics for the SPIR-V subset (Phase 1 of
`SPIRV_PORT.md` §5): several invocations share one memory, and `OpBarrier` /
`OpControlBarrier` block until every invocation has arrived at the same barrier
round.

The model is deliberately small and honest:

* memory is a canonical multi-copy `MCMem` (shared main memory plus per-invocation
  caches) in `WgConfig.mc` (`WgConfig.mem` projects main memory), so stores/loads
  update cache state and a write before a barrier is visible after the barrier;
* a barrier is a round: an invocation that executes it registers its arrival
  and waits; when the last invocation arrives, every waiting invocation is
  released together (its program counter advances past the barrier);
* scope and memory-semantics operands are checked only for the execution scope
  being `Workgroup` (`OpBarrier` is always a workgroup barrier); the Vulkan
  memory model's availability/visibility rules are not formalized;
* scheduling is an explicit argument (an invocation index per step): `wrun`
  takes the schedule as a list, so progress statements are about schedules in
  which every invocation eventually arrives. -/

namespace PtxSem.Spirv

/-- One invocation's private state: the program counter, the id tables, and the
thread status. Memory is owned by the workgroup (`WgConfig.mem`), not here. -/
structure Inv where
  pc : Nat := 0
  types : Id → Option SpvTy := fun _ => none
  vals : Id → Option Val := fun _ => none
  status : Status := .running

/-- An invocation's private state with the shared memory attached, as the
single-invocation `exec`/`step` expect it. -/
def Inv.toConfig (i : Inv) (mem : Mem) : Config :=
  { pc := i.pc, types := i.types, vals := i.vals, mem := mem, status := i.status }

/-- The private part of a single-invocation configuration. -/
def Inv.ofConfig (c : Config) : Inv :=
  { pc := c.pc, types := c.types, vals := c.vals, status := c.status }

/-- A cache line in the multi-copy memory model. -/
structure MCCacheLine where
  val : Option Val
  dirty : Bool
  valid : Bool
  deriving Repr, Inhabited

/-- Multi-copy memory: one shared main memory plus one cache per invocation. -/
structure MCMem (n : Nat) where
  main : Mem
  cache : Fin n → StorageClass → Nat → MCCacheLine

namespace MCMem

variable {n : Nat}

def init (m : Mem) : MCMem n :=
  ⟨m, fun _ _ _ => { val := none, dirty := false, valid := false }⟩

def cacheWrite (mc : MCMem n) (i : Fin n) (sc : StorageClass) (a : Nat) (v : Val) : MCMem n :=
  ⟨mc.main, fun j sc' a' => if j = i ∧ sc' = sc ∧ a' = a then { val := some v, dirty := true, valid := true } else mc.cache j sc' a'⟩

def flush (mc : MCMem n) (i : Fin n) (sc : StorageClass) (a : Nat) : MCMem n :=
  let l := mc.cache i sc a
  ⟨if l.dirty then updMem mc.main sc a l.val else mc.main,
   fun j sc' a' => if j = i ∧ sc' = sc ∧ a' = a then { l with dirty := false, valid := true } else mc.cache j sc' a'⟩

def invalidate (mc : MCMem n) (i : Fin n) (sc : StorageClass) (a : Nat) : MCMem n :=
  ⟨mc.main, fun j sc' a' => if j = i ∧ sc' = sc ∧ a' = a then { val := none, dirty := false, valid := false } else mc.cache j sc' a'⟩

def cacheReadFill (mc : MCMem n) (i : Fin n) (sc : StorageClass) (a : Nat) : MCMem n :=
  let l := mc.cache i sc a
  if l.valid then mc
  else ⟨mc.main, fun j sc' a' => if j = i ∧ sc' = sc ∧ a' = a then { val := mc.main sc a, dirty := false, valid := true } else mc.cache j sc' a'⟩

def readVal (mc : MCMem n) (i : Fin n) (sc : StorageClass) (a : Nat) : Option Val :=
  let l := mc.cache i sc a
  if l.valid then l.val else mc.main sc a

end MCMem

/-- A workgroup configuration: `n` invocations, shared multi-copy memory,
the barrier round each invocation waits at (`wait`, `none` if not waiting),
the current round, and how many invocations have arrived at it. -/
structure WgConfig (n : Nat) where
  invs : Fin n → Inv := fun _ => {}
  mc : MCMem n := MCMem.init (fun _ _ => none)
  wait : Fin n → Option Nat := fun _ => none
  round : Nat := 0
  arrived : Nat := 0

/-- Shared-memory projection (main memory). -/
def WgConfig.mem {n : Nat} (w : WgConfig n) : Mem := w.mc.main

/-- The result of one workgroup step. -/
inductive WOutcome (n : Nat) where
  | next (w : WgConfig n)
  | wrong (why : String)
  | block

/-- Does the scope operand `id` resolve to workgroup scope in this invocation? -/
def scopeIsWorkgroup (i : Inv) (id : Id) : Bool :=
  match i.vals id with
  | some (.int z _) => Scope.fromNat? z.toNat == some .workgroup
  | _ => false

/-- Is this instruction a blocking workgroup barrier for this invocation? -/
def isBlockingBarrier (i : Inv) : Op → Bool
  | .barrier => true
  | .controlBarrier exec _mem _sem => scopeIsWorkgroup i exec
  | _ => false

/-- Does the scope operand `id` resolve to subgroup scope in this invocation? -/
def scopeIsSubgroup (i : Inv) (id : Id) : Bool :=
  match i.vals id with
  | some (.int z _) => Scope.fromNat? z.toNat == some .subgroup
  | _ => false

/-- The integers every invocation of the group holds at `val`: `none` when
some invocation lacks an integer there (the group-wide collectives read the
whole group, so a single hole makes the read undefined). -/
def groupIntVals {n : Nat} (w : WgConfig n) (val : Id) : Option (List Int) :=
  (List.finRange n).foldl (init := some []) fun acc j =>
    match acc, (w.invs j).vals val with
    | some zs, some (.int z _) => some (z :: zs)
    | _, _ => none

/-- The floats held by the invocations in `[lo, hi)` at `val`, in index
order: `none` when some member of the range lacks a float there. -/
def groupFloatsIn {n : Nat} (w : WgConfig n) (val lo hi : Nat) : Option (List Int) :=
  (List.finRange n).foldl (init := some []) fun acc j =>
    if lo ≤ j.val ∧ j.val < hi then
      match acc, (w.invs j).vals val with
      | some zs, some (.float z _) => some (zs ++ [z])
      | _, _ => none
    else acc

/-- Is this instruction a subgroup collective? -/
def isGroupOp : Op → Bool
  | .groupShuffle .. | .groupShuffleUp .. | .groupShuffleDown ..
  | .groupBroadcast .. | .groupAll .. | .groupAny .. | .groupReduce ..
  | .groupShuffleXor .. | .groupFAdd .. | .groupFMax .. => true
  | _ => false

/-- Advance invocation `i` past a collective: register `r` receives `v` and
the program counter moves on. Memory is untouched. -/
def groupAdvance {n : Nat} (w : WgConfig n) (i : Fin n) (r : Id) (v : Val) : WgConfig n :=
  { w with invs := upd w.invs i { w.invs i with
      vals := upd (w.invs i).vals r (some v), pc := (w.invs i).pc + 1 } }

/-- Execute a subgroup collective for invocation `i`. The group is modelled as
the **whole workgroup** — a stated simplification: real subgroups are
partitions of the workgroup, so this view reads only values other invocations
actually hold, but it may read across a partition boundary that hardware would
not. A scope operand that is not `Subgroup`, a source invocation outside the
group or without the value reports `wrong`; `ShuffleUp`/`ShuffleDown` fall
back to the invoking invocation's own value when the source would leave the
group (SPIR-V leaves that case undefined, so any refinement is sound).
`All`/`Any` read every invocation's integer at `value` (a hole anywhere in
the group reports `wrong`) and store the 32-bit `1`/`0`; `Reduce` sums the
group's integers modulo `2 ^ 32` at the plain `Reduce` operation and rejects
the scans (recorded). The result type operand is not checked (recorded
limitation). -/
def groupStep {n : Nat} (i : Fin n) (op : Op) (w : WgConfig n) : WOutcome n :=
  let inv := w.invs i
  match op with
  | .groupShuffle _ r val scope id =>
    if scopeIsSubgroup inv scope then
      match inv.vals id with
      | some (.int z _) =>
        if h : z.toNat < n then
          match (w.invs ⟨z.toNat, h⟩).vals val with
          | some v => .next (groupAdvance w i r v)
          | none => .wrong "a subgroup collective's source invocation does not have the value"
        else .wrong "a subgroup collective's source invocation is not in the group"
      | _ => .wrong "OpGroupNonUniformShuffle: the source id is not an integer"
    else .wrong "OpGroupNonUniformShuffle: the execution scope is not Subgroup"
  | .groupBroadcast _ r val scope id =>
    if scopeIsSubgroup inv scope then
      match inv.vals id with
      | some (.int z _) =>
        if h : z.toNat < n then
          match (w.invs ⟨z.toNat, h⟩).vals val with
          | some v => .next (groupAdvance w i r v)
          | none => .wrong "a subgroup collective's source invocation does not have the value"
        else .wrong "a subgroup collective's source invocation is not in the group"
      | _ => .wrong "OpGroupNonUniformBroadcast: the source id is not an integer"
    else .wrong "OpGroupNonUniformBroadcast: the execution scope is not Subgroup"
  | .groupShuffleDown _ r val scope delta =>
    if scopeIsSubgroup inv scope then
      match inv.vals delta with
      | some (.int d _) =>
        if h : i.val + d.toNat < n then
          match (w.invs ⟨i.val + d.toNat, h⟩).vals val with
          | some v => .next (groupAdvance w i r v)
          | none => .wrong "a subgroup collective's source invocation does not have the value"
        else
          match inv.vals val with
          | some v => .next (groupAdvance w i r v)
          | none => .wrong "a subgroup collective's invoking invocation does not have the value"
      | _ => .wrong "OpGroupNonUniformShuffleDown: the delta is not an integer"
    else .wrong "OpGroupNonUniformShuffleDown: the execution scope is not Subgroup"
  | .groupShuffleUp _ r val scope delta =>
    if scopeIsSubgroup inv scope then
      match inv.vals delta with
      | some (.int d _) =>
        if _h : d.toNat ≤ i.val then
          if h2 : i.val - d.toNat < n then
            match (w.invs ⟨i.val - d.toNat, h2⟩).vals val with
            | some v => .next (groupAdvance w i r v)
            | none => .wrong "a subgroup collective's source invocation does not have the value"
          else .wrong "a subgroup collective's source invocation is not in the group"
        else
          match inv.vals val with
          | some v => .next (groupAdvance w i r v)
          | none => .wrong "a subgroup collective's invoking invocation does not have the value"
      | _ => .wrong "OpGroupNonUniformShuffleUp: the delta is not an integer"
    else .wrong "OpGroupNonUniformShuffleUp: the execution scope is not Subgroup"
  | .groupAll _ r val scope =>
    if scopeIsSubgroup inv scope then
      match groupIntVals w val with
      | some zs =>
        .next (groupAdvance w i r
          (.int (if (zs.all fun z => decide (z ≠ 0)) then 1 else 0) 32))
      | none => .wrong "a subgroup collective's invocation does not have the integer value"
    else .wrong "OpGroupNonUniformAll: the execution scope is not Subgroup"
  | .groupAny _ r val scope =>
    if scopeIsSubgroup inv scope then
      match groupIntVals w val with
      | some zs =>
        .next (groupAdvance w i r
          (.int (if (zs.any fun z => decide (z ≠ 0)) then 1 else 0) 32))
      | none => .wrong "a subgroup collective's invocation does not have the integer value"
    else .wrong "OpGroupNonUniformAny: the execution scope is not Subgroup"
  | .groupReduce _ r val scope gop =>
    if scopeIsSubgroup inv scope then
      if gop = 0 then
        match groupIntVals w val with
        | some zs => .next (groupAdvance w i r (.int (zs.sum % 2 ^ 32) 32))
        | none => .wrong "a subgroup collective's invocation does not have the integer value"
      else .wrong "OpGroupNonUniformReduce: only the plain Reduce operation is modelled"
    else .wrong "OpGroupNonUniformReduce: the execution scope is not Subgroup"
  | .groupShuffleXor _ r val scope id =>
    if scopeIsSubgroup inv scope then
      match inv.vals id with
      | some (.int z _) =>
        if h : (i.val ^^^ z.toNat) < n then
          match (w.invs ⟨i.val ^^^ z.toNat, h⟩).vals val with
          | some v => .next (groupAdvance w i r v)
          | none => .wrong "a subgroup collective's source invocation does not have the value"
        else .wrong "a subgroup collective's source invocation is not in the group"
      | _ => .wrong "OpGroupNonUniformShuffleXor: the source id is not an integer"
    else .wrong "OpGroupNonUniformShuffleXor: the execution scope is not Subgroup"
  | .groupFAdd _ r val scope gop cluster =>
    if scopeIsSubgroup inv scope then
      match gop, inv.vals val with
      | 0, some (.float _ wd) =>
        match groupFloatsIn w val 0 n with
        | some zs =>
          match floatGroupSum wd zs with
          | some z => .next (groupAdvance w i r (.float z wd))
          | none => .wrong "a subgroup collective's float sum is undefined"
        | none => .wrong "a subgroup collective's invocation does not have the float value"
      | 3, some (.float _ wd) =>
        match inv.vals cluster with
        | some (.int cz _) =>
          if cz.toNat = 0 then
            .wrong "OpGroupNonUniformFAdd: the cluster size is not positive"
          else
            let base := (i.val / cz.toNat) * cz.toNat
            match groupFloatsIn w val base (min (base + cz.toNat) n) with
            | some zs =>
              match floatGroupSum wd zs with
              | some z => .next (groupAdvance w i r (.float z wd))
              | none => .wrong "a subgroup collective's float sum is undefined"
            | none => .wrong "a subgroup collective's invocation does not have the float value"
        | _ => .wrong "OpGroupNonUniformFAdd: the cluster size is not an integer"
      | 1, _ | 2, _ =>
        .wrong "OpGroupNonUniformFAdd: only Reduce and ClusteredReduce are modelled"
      | _, _ => .wrong "a subgroup collective's invocation does not have the float value"
    else .wrong "OpGroupNonUniformFAdd: the execution scope is not Subgroup"
  | .groupFMax _ r val scope gop cluster =>
    if scopeIsSubgroup inv scope then
      match gop, inv.vals val with
      | 0, some (.float _ wd) =>
        match groupFloatsIn w val 0 n with
        | some zs =>
          match floatGroupMax wd zs with
          | some z => .next (groupAdvance w i r (.float z wd))
          | none => .wrong "a subgroup collective's float maximum is undefined"
        | none => .wrong "a subgroup collective's invocation does not have the float value"
      | 3, some (.float _ wd) =>
        match inv.vals cluster with
        | some (.int cz _) =>
          if cz.toNat = 0 then
            .wrong "OpGroupNonUniformFMax: the cluster size is not positive"
          else
            let base := (i.val / cz.toNat) * cz.toNat
            match groupFloatsIn w val base (min (base + cz.toNat) n) with
            | some zs =>
              match floatGroupMax wd zs with
              | some z => .next (groupAdvance w i r (.float z wd))
              | none => .wrong "a subgroup collective's float maximum is undefined"
            | none => .wrong "a subgroup collective's invocation does not have the float value"
        | _ => .wrong "OpGroupNonUniformFMax: the cluster size is not an integer"
      | 1, _ | 2, _ =>
        .wrong "OpGroupNonUniformFMax: only Reduce and ClusteredReduce are modelled"
      | _, _ => .wrong "a subgroup collective's invocation does not have the float value"
    else .wrong "OpGroupNonUniformFMax: the execution scope is not Subgroup"
  | _ => .wrong "groupStep: not a subgroup collective"

/-- Release everyone waiting at round `r`: advance each waiting invocation's
program counter past its barrier, clear the wait table, and start round `r+1`.
Memory is untouched. -/
def release {n : Nat} (w : WgConfig n) (r : Nat) : WgConfig n :=
  { w with
    invs := fun j => if w.wait j = some r then { w.invs j with pc := (w.invs j).pc + 1 } else w.invs j,
    wait := fun _ => none,
    round := r + 1,
    arrived := 0 }

/-- Register invocation `i`'s arrival at the current round; if it was the last
one, release the round. -/
def arrive {n : Nat} (w : WgConfig n) (i : Fin n) : WgConfig n :=
  let r := w.round
  let w1 : WgConfig n := { w with wait := upd w.wait i (some r), arrived := w.arrived + 1 }
  if w1.arrived = n then release w1 r else w1

/-- One instruction of invocation `i` in the workgroup. Barrier instructions
are intercepted: an invocation waiting at the current round is blocked, a new
arrival is registered, and the last arrival releases the round. Subgroup
collectives are intercepted next, because only this multi-invocation view can
read the source invocation's registers. Every other instruction is the
single-invocation `step`, with memory read from and written back to the shared
`WgConfig.mem`. -/
def wstep {n : Nat} (m : Module) (i : Fin n) (w : WgConfig n) : WOutcome n :=
  let inv := w.invs i
  if inv.status = .exited then .block
  else
    match m[inv.pc]? with
    | none => .block
    | some op =>
      if isBlockingBarrier inv op then
        match w.wait i with
        | some _ => .block
        | none => .next (arrive w i)
      else if isGroupOp op then
        groupStep i op w
      else
        match step m (inv.toConfig w.mem) with
        | .next c =>
            let mc' : MCMem n := match op with
              | .store p v =>
                  match (inv.toConfig w.mem).vals p, (inv.toConfig w.mem).vals v with
                  | some (.ptr sc a), some v' => (w.mc.cacheWrite i sc a v').flush i sc a
                  | _, _ => { w.mc with main := c.mem }
              | .load _ _ p =>
                  match (inv.toConfig w.mem).vals p with
                  | some (.ptr sc a) => w.mc.cacheReadFill i sc a
                  | _ => { w.mc with main := c.mem }
              | _ => { w.mc with main := c.mem }
            .next { w with invs := upd w.invs i (Inv.ofConfig c), mc := mc' }
        | .wrong why => .wrong why
        | .block => .block

/-- Run a schedule (a list of invocation indices), stopping when a scheduled
invocation cannot step. -/
def wrun {n : Nat} (m : Module) : List (Fin n) → WgConfig n → WgConfig n
  | [], w => w
  | i :: is, w =>
    match wstep m i w with
    | .next w' => wrun m is w'
    | _ => w

@[simp] theorem release_round {n : Nat} (w : WgConfig n) (r : Nat) :
    (release w r).round = r + 1 := rfl

@[simp] theorem release_arrived {n : Nat} (w : WgConfig n) (r : Nat) :
    (release w r).arrived = 0 := rfl

@[simp] theorem release_wait {n : Nat} (w : WgConfig n) (r : Nat) :
    (release w r).wait = fun _ => none := rfl

@[simp] theorem release_mem {n : Nat} (w : WgConfig n) (r : Nat) :
    (release w r).mem = w.mem := rfl

/-- A waiting invocation's program counter advances on release. -/
theorem release_pc_of_wait {n : Nat} {w : WgConfig n} {r : Nat} {j : Fin n}
    (h : w.wait j = some r) :
    (release w r).invs j = { w.invs j with pc := (w.invs j).pc + 1 } := by
  simp [release, h]

/-- A non-waiting invocation is untouched by release. -/
theorem release_pc_of_not_wait {n : Nat} {w : WgConfig n} {r : Nat} {j : Fin n}
    (h : w.wait j ≠ some r) :
    (release w r).invs j = w.invs j := by
  simp [release, h]

/-- An arrival that does not complete the round just records the wait. -/
theorem arrive_not_last {n : Nat} {w : WgConfig n} {i : Fin n} (h : w.arrived + 1 ≠ n) :
    arrive w i = { w with wait := upd w.wait i (some w.round), arrived := w.arrived + 1 } := by
  simp [arrive, h]

/-- The last arrival releases the round. -/
theorem arrive_last {n : Nat} {w : WgConfig n} {i : Fin n} (h : w.arrived + 1 = n) :
    arrive w i =
      release { w with wait := upd w.wait i (some w.round), arrived := w.arrived + 1 } w.round := by
  simp [arrive, h]

/-- The last arrival completes the round: round number, wait table, counter,
memory, and every waiting invocation's program counter are all determined. -/
theorem wstep_barrier_release {n : Nat} {m : Module} {i : Fin n} {w : WgConfig n} {op : Op}
    (hst : (w.invs i).status ≠ .exited)
    (hop : m[(w.invs i).pc]? = some op)
    (hbar : isBlockingBarrier (w.invs i) op = true)
    (hwait : w.wait i = none)
    (hlast : w.arrived + 1 = n) :
    ∃ w', wstep m i w = .next w' ∧ w'.round = w.round + 1 ∧ w'.arrived = 0 ∧
      w'.wait = (fun _ => none) ∧ w'.mem = w.mem ∧
      ∀ j, w.wait j = some w.round →
        w'.invs j = { w.invs j with pc := (w.invs j).pc + 1 } := by
  have harr := arrive_last (w := w) (i := i) hlast
  refine ⟨release { w with wait := upd w.wait i (some w.round), arrived := w.arrived + 1 } w.round,
    ?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [wstep, hst, hop, hbar, hwait, harr]
  · simp [harr, release, WgConfig.mem]
  · simp [harr, release]
  · simp [harr, release]
  · simp [harr, release, WgConfig.mem]
  · intro j hj
    have hji : j ≠ i := by
      rintro rfl
      rw [hwait] at hj
      cases hj
    have hw1 : (upd w.wait i (some w.round)) j = some w.round := by
      rw [upd_ne _ _ _ hji]
      exact hj
    simp [release, hw1, WgConfig.mem]

/-- Arrival never changes memory (release leaves it alone and the wait update
does not touch it). -/
theorem arrive_mem {n : Nat} (w : WgConfig n) (i : Fin n) : (arrive w i).mem = w.mem := by
  by_cases h : w.arrived + 1 = n
  · rw [arrive_last h]; simp [release, WgConfig.mem]
  · rw [arrive_not_last h]; rfl

/-- A barrier step does not change memory: a write before the barrier is still
there after it. -/
theorem wstep_barrier_mem {n : Nat} {m : Module} {i : Fin n} {w w' : WgConfig n} {op : Op}
    (hst : (w.invs i).status ≠ .exited)
    (hop : m[(w.invs i).pc]? = some op)
    (hbar : isBlockingBarrier (w.invs i) op = true)
    (hwait : w.wait i = none)
    (h : wstep m i w = .next w') :
    w'.mem = w.mem := by
  by_cases hlast : w.arrived + 1 = n
  · obtain ⟨w0, hw0, _, _, _, hmem, _⟩ := wstep_barrier_release hst hop hbar hwait hlast
    simp only [h, WOutcome.next.injEq] at hw0
    subst hw0; exact hmem
  · have hw : wstep m i w = .next (arrive w i) := by
      simp [wstep, hst, hop, hbar, hwait]
    simp only [hw, WOutcome.next.injEq] at h
    subst h; exact arrive_mem w i

/-- A load after a barrier reads a value that was written before it (same
address, single shared memory, no intervening write). -/
theorem barrier_write_visible {n : Nat} {m : Module} {i : Fin n} {w w' : WgConfig n} {op : Op}
    {a : Nat} {x : Val}
    (hst : (w.invs i).status ≠ .exited)
    (hop : m[(w.invs i).pc]? = some op)
    (hbar : isBlockingBarrier (w.invs i) op = true)
    (hwait : w.wait i = none)
    (hstep : wstep m i w = .next w')
    (hmem : w.mem .workgroup a = some x) :
    w'.mem .workgroup a = some x := by
  rw [wstep_barrier_mem hst hop hbar hwait hstep, hmem]

/-- A collective's advance never touches memory. -/
theorem groupAdvance_mem {n : Nat} (w : WgConfig n) (i : Fin n) (r : Id) (v : Val) :
    (groupAdvance w i r v).mem = w.mem := rfl

/-- A collective's advance leaves every other invocation untouched. -/
theorem groupAdvance_invs_ne {n : Nat} {w : WgConfig n} {i : Fin n} {r : Id} {v : Val}
    {j : Fin n} (h : j ≠ i) :
    (groupAdvance w i r v).invs j = w.invs j := by
  simp [groupAdvance, upd_ne _ _ _ h]

/-- Single-invocation `exec` rejects subgroup collectives: only the
workgroup model can see the other invocations. -/
theorem exec_groupOp_wrong {c : Config} {op : Op} (h : isGroupOp op = true) :
    exec op c = .wrong "subgroup collectives are executed by the workgroup model, not by exec" := by
  cases op <;> simp [isGroupOp, exec] at h ⊢

/-- A shuffle reads the source invocation's register and advances. -/
theorem groupStep_groupShuffle {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id} {z : Int} {wd : Nat} {v : Val}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hid : (w.invs i).vals id = some (.int z wd))
    (hsrc : z.toNat < n)
    (hv : (w.invs ⟨z.toNat, hsrc⟩).vals val = some v) :
    groupStep i (.groupShuffle ty r val scope id) w
      = .next (groupAdvance w i r v) := by
  simp [groupStep, hsc, hid, hv, hsrc]

/-- A broadcast reads the source invocation's register and advances. -/
theorem groupStep_groupBroadcast {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id} {z : Int} {wd : Nat} {v : Val}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hid : (w.invs i).vals id = some (.int z wd))
    (hsrc : z.toNat < n)
    (hv : (w.invs ⟨z.toNat, hsrc⟩).vals val = some v) :
    groupStep i (.groupBroadcast ty r val scope id) w
      = .next (groupAdvance w i r v) := by
  simp [groupStep, hsc, hid, hv, hsrc]

/-- A shuffle-down whose source is still in the group reads that
invocation's register. -/
theorem groupStep_groupShuffleDown {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope delta : Id} {d : Int} {wd : Nat} {v : Val}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hdd : (w.invs i).vals delta = some (.int d wd))
    (hsrc : i.val + d.toNat < n)
    (hv : (w.invs ⟨i.val + d.toNat, hsrc⟩).vals val = some v) :
    groupStep i (.groupShuffleDown ty r val scope delta) w
      = .next (groupAdvance w i r v) := by
  simp [groupStep, hsc, hdd, hv, hsrc]

/-- A shuffle-down whose source would leave the group falls back to the
invoking invocation's own value (SPIR-V leaves that case undefined). -/
theorem groupStep_groupShuffleDown_own {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope delta : Id} {d : Int} {wd : Nat} {v : Val}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hdd : (w.invs i).vals delta = some (.int d wd))
    (hno : ¬(i.val + d.toNat < n))
    (hv : (w.invs i).vals val = some v) :
    groupStep i (.groupShuffleDown ty r val scope delta) w
      = .next (groupAdvance w i r v) := by
  simp [groupStep, hsc, hdd, hv, hno]

/-- A shuffle-up whose source is still in the group reads that invocation's
register. -/
theorem groupStep_groupShuffleUp {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope delta : Id} {d : Int} {wd : Nat} {v : Val}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hdd : (w.invs i).vals delta = some (.int d wd))
    (hle : d.toNat ≤ i.val)
    (hsrc : i.val - d.toNat < n)
    (hv : (w.invs ⟨i.val - d.toNat, hsrc⟩).vals val = some v) :
    groupStep i (.groupShuffleUp ty r val scope delta) w
      = .next (groupAdvance w i r v) := by
  simp [groupStep, hsc, hdd, hle, hv, hsrc]

/-- A shuffle-up whose source would leave the group falls back to the
invoking invocation's own value. -/
theorem groupStep_groupShuffleUp_own {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope delta : Id} {d : Int} {wd : Nat} {v : Val}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hdd : (w.invs i).vals delta = some (.int d wd))
    (hnle : ¬(d.toNat ≤ i.val))
    (hv : (w.invs i).vals val = some v) :
    groupStep i (.groupShuffleUp ty r val scope delta) w
      = .next (groupAdvance w i r v) := by
  simp [groupStep, hsc, hdd, hv, hnle]

/-- A collective whose scope operand is not `Subgroup` reports `wrong`. -/
theorem groupStep_groupShuffle_no_scope {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = false) :
    groupStep i (.groupShuffle ty r val scope id) w
      = .wrong "OpGroupNonUniformShuffle: the execution scope is not Subgroup" := by
  simp [groupStep, hsc]

/-- A shuffle-down whose scope operand is not `Subgroup` reports `wrong`. -/
theorem groupStep_groupShuffleDown_no_scope {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope delta : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = false) :
    groupStep i (.groupShuffleDown ty r val scope delta) w
      = .wrong "OpGroupNonUniformShuffleDown: the execution scope is not Subgroup" := by
  simp [groupStep, hsc]

/-- A shuffle-up whose scope operand is not `Subgroup` reports `wrong`. -/
theorem groupStep_groupShuffleUp_no_scope {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope delta : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = false) :
    groupStep i (.groupShuffleUp ty r val scope delta) w
      = .wrong "OpGroupNonUniformShuffleUp: the execution scope is not Subgroup" := by
  simp [groupStep, hsc]

/-- A broadcast whose scope operand is not `Subgroup` reports `wrong`. -/
theorem groupStep_groupBroadcast_no_scope {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = false) :
    groupStep i (.groupBroadcast ty r val scope id) w
      = .wrong "OpGroupNonUniformBroadcast: the execution scope is not Subgroup" := by
  simp [groupStep, hsc]

/-- A shuffle whose source id is not an integer reports `wrong`. -/
theorem groupStep_groupShuffle_bad_id {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hid : (w.invs i).vals id = none) :
    groupStep i (.groupShuffle ty r val scope id) w
      = .wrong "OpGroupNonUniformShuffle: the source id is not an integer" := by
  simp [groupStep, hsc, hid]

/-- A shuffle whose source invocation lacks the value reports `wrong`. -/
theorem groupStep_groupShuffle_missing {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id} {z : Int} {wd : Nat}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hid : (w.invs i).vals id = some (.int z wd))
    (hsrc : z.toNat < n)
    (hv : (w.invs ⟨z.toNat, hsrc⟩).vals val = none) :
    groupStep i (.groupShuffle ty r val scope id) w
      = .wrong "a subgroup collective's source invocation does not have the value" := by
  simp [groupStep, hsc, hid, hv, hsrc]

/-- An `All` over a group where every invocation holds a nonzero integer
reads `1`. -/
theorem groupStep_groupAll {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {zs : List Int}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hvals : groupIntVals w val = some zs)
    (hall : (zs.all fun z => decide (z ≠ 0)) = true) :
    groupStep i (.groupAll ty r val scope) w
      = .next (groupAdvance w i r (.int 1 32)) := by
  simp only [groupStep, hsc, hvals]
  simp only [hall]
  simp

/-- An `All` over a group holding a zero reads `0`. -/
theorem groupStep_groupAll_zero {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {zs : List Int}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hvals : groupIntVals w val = some zs)
    (hall : (zs.all fun z => decide (z ≠ 0)) = false) :
    groupStep i (.groupAll ty r val scope) w
      = .next (groupAdvance w i r (.int 0 32)) := by
  simp only [groupStep, hsc, hvals]
  simp only [hall]
  simp

/-- An `Any` over a group holding a nonzero integer reads `1`. -/
theorem groupStep_groupAny {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {zs : List Int}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hvals : groupIntVals w val = some zs)
    (hany : (zs.any fun z => decide (z ≠ 0)) = true) :
    groupStep i (.groupAny ty r val scope) w
      = .next (groupAdvance w i r (.int 1 32)) := by
  simp only [groupStep, hsc, hvals]
  simp only [hany]
  simp

/-- An `Any` over a group of zeros reads `0`. -/
theorem groupStep_groupAny_zero {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {zs : List Int}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hvals : groupIntVals w val = some zs)
    (hany : (zs.any fun z => decide (z ≠ 0)) = false) :
    groupStep i (.groupAny ty r val scope) w
      = .next (groupAdvance w i r (.int 0 32)) := by
  simp only [groupStep, hsc, hvals]
  simp only [hany]
  simp

/-- A `Reduce` over the group sums the integers modulo `2 ^ 32`. -/
theorem groupStep_groupReduce {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat} {zs : List Int}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hgop : gop = 0)
    (hvals : groupIntVals w val = some zs) :
    groupStep i (.groupReduce ty r val scope gop) w
      = .next (groupAdvance w i r (.int (zs.sum % 2 ^ 32) 32)) := by
  simp [groupStep, hsc, hgop, hvals]

/-- An `All` whose scope operand is not `Subgroup` reports `wrong`. -/
theorem groupStep_groupAll_no_scope {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = false) :
    groupStep i (.groupAll ty r val scope) w
      = .wrong "OpGroupNonUniformAll: the execution scope is not Subgroup" := by
  simp [groupStep, hsc]

/-- An `Any` whose scope operand is not `Subgroup` reports `wrong`. -/
theorem groupStep_groupAny_no_scope {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = false) :
    groupStep i (.groupAny ty r val scope) w
      = .wrong "OpGroupNonUniformAny: the execution scope is not Subgroup" := by
  simp [groupStep, hsc]

/-- A `Reduce` whose scope operand is not `Subgroup` reports `wrong`. -/
theorem groupStep_groupReduce_no_scope {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat}
    (hsc : scopeIsSubgroup (w.invs i) scope = false) :
    groupStep i (.groupReduce ty r val scope gop) w
      = .wrong "OpGroupNonUniformReduce: the execution scope is not Subgroup" := by
  simp [groupStep, hsc]

/-- An `All` whose group has a hole (some invocation lacks the integer)
reports `wrong`. -/
theorem groupStep_groupAll_missing {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hvals : groupIntVals w val = none) :
    groupStep i (.groupAll ty r val scope) w
      = .wrong "a subgroup collective's invocation does not have the integer value" := by
  simp [groupStep, hsc, hvals]

/-- An `Any` whose group has a hole reports `wrong`. -/
theorem groupStep_groupAny_missing {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hvals : groupIntVals w val = none) :
    groupStep i (.groupAny ty r val scope) w
      = .wrong "a subgroup collective's invocation does not have the integer value" := by
  simp [groupStep, hsc, hvals]

/-- A `Reduce` whose group has a hole reports `wrong`. -/
theorem groupStep_groupReduce_missing {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hgop : gop = 0)
    (hvals : groupIntVals w val = none) :
    groupStep i (.groupReduce ty r val scope gop) w
      = .wrong "a subgroup collective's invocation does not have the integer value" := by
  simp [groupStep, hsc, hgop, hvals]

/-- A `Reduce` with a scan operation (inclusive or exclusive) reports
`wrong` (recorded limitation). -/
theorem groupStep_groupReduce_scan {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hgop : gop ≠ 0) :
    groupStep i (.groupReduce ty r val scope gop) w
      = .wrong "OpGroupNonUniformReduce: only the plain Reduce operation is modelled" := by
  simp [groupStep, hsc, hgop]

/-- The workgroup step runs an `All` end to end. -/
theorem wstep_groupAll {m : Module} {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {zs : List Int}
    (hst : (w.invs i).status ≠ .exited)
    (hm : m[(w.invs i).pc]? = some (.groupAll ty r val scope))
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hvals : groupIntVals w val = some zs)
    (hall : (zs.all fun z => decide (z ≠ 0)) = true) :
    wstep m i w = .next (groupAdvance w i r (.int 1 32)) := by
  simp only [wstep, hst, hm, isBlockingBarrier, isGroupOp, groupStep, hsc, hvals]
  simp only [hall]
  simp


/-- A shuffle-xor reads the `i xor id` invocation's register and advances
(the FA reduction tree). -/
theorem groupStep_groupShuffleXor {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id} {z : Int} {wd : Nat} {v : Val}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hid : (w.invs i).vals id = some (.int z wd))
    (hsrc : i.val ^^^ z.toNat < n)
    (hv : (w.invs ⟨i.val ^^^ z.toNat, hsrc⟩).vals val = some v) :
    groupStep i (.groupShuffleXor ty r val scope id) w
      = .next (groupAdvance w i r v) := by
  simp [groupStep, hsc, hid, hv, hsrc]

/-- A shuffle-xor whose scope operand is not `Subgroup` reports `wrong`. -/
theorem groupStep_groupShuffleXor_no_scope {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = false) :
    groupStep i (.groupShuffleXor ty r val scope id) w
      = .wrong "OpGroupNonUniformShuffleXor: the execution scope is not Subgroup" := by
  simp [groupStep, hsc]

/-- A shuffle-xor whose mask is not an integer reports `wrong`. -/
theorem groupStep_groupShuffleXor_bad_id {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hid : (w.invs i).vals id = none) :
    groupStep i (.groupShuffleXor ty r val scope id) w
      = .wrong "OpGroupNonUniformShuffleXor: the source id is not an integer" := by
  simp [groupStep, hsc, hid]

/-- A shuffle-xor whose source invocation lacks the value reports `wrong`. -/
theorem groupStep_groupShuffleXor_missing {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id} {z : Int} {wd : Nat}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hid : (w.invs i).vals id = some (.int z wd))
    (hsrc : i.val ^^^ z.toNat < n)
    (hv : (w.invs ⟨i.val ^^^ z.toNat, hsrc⟩).vals val = none) :
    groupStep i (.groupShuffleXor ty r val scope id) w
      = .wrong "a subgroup collective's source invocation does not have the value" := by
  simp [groupStep, hsc, hid, hv, hsrc]

/-- An `FAdd` Reduce sums the group's floats at the invoking
invocation's width. -/
theorem groupStep_groupFAdd {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat} {cluster : Id}
        {fv : Int} {wd : Nat} {zs : List Int} {z : Int}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hgop : gop = 0)
    (hwd : (w.invs i).vals val = some (.float fv wd))
    (hvals : groupFloatsIn w val 0 n = some zs)
    (hf : floatGroupSum wd zs = some z) :
    groupStep i (.groupFAdd ty r val scope gop cluster) w
      = .next (groupAdvance w i r (.float z wd)) := by
  simp [groupStep, hsc, hgop, hwd, hvals, hf]

/-- An `FAdd` ClusteredReduce sums the invoking invocation's cluster of
the size in the `cluster` register. -/
theorem groupStep_groupFAdd_cluster {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat} {cluster : Id}
    {fv : Int} {wd : Nat} {cz : Int} {cw : Nat} {zs : List Int} {z : Int}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hgop : gop = 3)
    (hwd : (w.invs i).vals val = some (.float fv wd))
    (hcl : (w.invs i).vals cluster = some (.int cz cw))
    (hpos : cz.toNat ≠ 0)
    (hvals : groupFloatsIn w val ((i.val / cz.toNat) * cz.toNat)
      (min ((i.val / cz.toNat) * cz.toNat + cz.toNat) n) = some zs)
    (hf : floatGroupSum wd zs = some z) :
    groupStep i (.groupFAdd ty r val scope gop cluster) w
      = .next (groupAdvance w i r (.float z wd)) := by
  simp [groupStep, hsc, hgop, hwd, hcl, hpos, hvals, hf]

/-- An `FAdd` whose scope operand is not `Subgroup` reports `wrong`. -/
theorem groupStep_groupFAdd_no_scope {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat} {cluster : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = false) :
    groupStep i (.groupFAdd ty r val scope gop cluster) w
      = .wrong "OpGroupNonUniformFAdd: the execution scope is not Subgroup" := by
  simp [groupStep, hsc]

/-- An `FAdd` whose group has a hole (some invocation lacks the float)
reports `wrong`. -/
theorem groupStep_groupFAdd_missing {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat} {cluster : Id}
    {fv : Int} {wd : Nat}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hgop : gop = 0)
    (hwd : (w.invs i).vals val = some (.float fv wd))
    (hvals : groupFloatsIn w val 0 n = none) :
    groupStep i (.groupFAdd ty r val scope gop cluster) w
      = .wrong "a subgroup collective's invocation does not have the float value" := by
  simp [groupStep, hsc, hgop, hwd, hvals]

/-- An `FMax` Reduce folds the group's floats to their maximum. -/
theorem groupStep_groupFMax {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat} {cluster : Id}
    {fv : Int} {wd : Nat} {zs : List Int} {z : Int}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hgop : gop = 0)
    (hwd : (w.invs i).vals val = some (.float fv wd))
    (hvals : groupFloatsIn w val 0 n = some zs)
    (hf : floatGroupMax wd zs = some z) :
    groupStep i (.groupFMax ty r val scope gop cluster) w
      = .next (groupAdvance w i r (.float z wd)) := by
  simp [groupStep, hsc, hgop, hwd, hvals, hf]

/-- An `FMax` ClusteredReduce folds the invoking invocation's cluster. -/
theorem groupStep_groupFMax_cluster {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat} {cluster : Id}
    {fv : Int} {wd : Nat} {cz : Int} {cw : Nat} {zs : List Int} {z : Int}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hgop : gop = 3)
    (hwd : (w.invs i).vals val = some (.float fv wd))
    (hcl : (w.invs i).vals cluster = some (.int cz cw))
    (hpos : cz.toNat ≠ 0)
    (hvals : groupFloatsIn w val ((i.val / cz.toNat) * cz.toNat)
      (min ((i.val / cz.toNat) * cz.toNat + cz.toNat) n) = some zs)
    (hf : floatGroupMax wd zs = some z) :
    groupStep i (.groupFMax ty r val scope gop cluster) w
      = .next (groupAdvance w i r (.float z wd)) := by
  simp [groupStep, hsc, hgop, hwd, hcl, hpos, hvals, hf]

/-- An `FMax` whose scope operand is not `Subgroup` reports `wrong`. -/
theorem groupStep_groupFMax_no_scope {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat} {cluster : Id}
    (hsc : scopeIsSubgroup (w.invs i) scope = false) :
    groupStep i (.groupFMax ty r val scope gop cluster) w
      = .wrong "OpGroupNonUniformFMax: the execution scope is not Subgroup" := by
  simp [groupStep, hsc]

/-- An `FMax` whose group has a hole reports `wrong`. -/
theorem groupStep_groupFMax_missing {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope : Id} {gop : Nat} {cluster : Id}
    {fv : Int} {wd : Nat}
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hgop : gop = 0)
    (hwd : (w.invs i).vals val = some (.float fv wd))
    (hvals : groupFloatsIn w val 0 n = none) :
    groupStep i (.groupFMax ty r val scope gop cluster) w
      = .wrong "a subgroup collective's invocation does not have the float value" := by
  simp [groupStep, hsc, hgop, hwd, hvals]

/-- The workgroup step runs a shuffle end to end. -/
theorem wstep_groupShuffle {m : Module} {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope id : Id} {z : Int} {wd : Nat} {v : Val}
    (hst : (w.invs i).status ≠ .exited)
    (hm : m[(w.invs i).pc]? = some (.groupShuffle ty r val scope id))
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hid : (w.invs i).vals id = some (.int z wd))
    (hsrc : z.toNat < n)
    (hv : (w.invs ⟨z.toNat, hsrc⟩).vals val = some v) :
    wstep m i w = .next (groupAdvance w i r v) := by
  simp [wstep, hst, hm, isBlockingBarrier, isGroupOp, groupStep, hsc, hid, hv, hsrc]

/-- The workgroup step runs a shuffle-down end to end. -/
theorem wstep_groupShuffleDown {m : Module} {n : Nat} {i : Fin n} {w : WgConfig n}
    {ty r val scope delta : Id} {d : Int} {wd : Nat} {v : Val}
    (hst : (w.invs i).status ≠ .exited)
    (hm : m[(w.invs i).pc]? = some (.groupShuffleDown ty r val scope delta))
    (hsc : scopeIsSubgroup (w.invs i) scope = true)
    (hdd : (w.invs i).vals delta = some (.int d wd))
    (hsrc : i.val + d.toNat < n)
    (hv : (w.invs ⟨i.val + d.toNat, hsrc⟩).vals val = some v) :
    wstep m i w = .next (groupAdvance w i r v) := by
  simp [wstep, hst, hm, isBlockingBarrier, isGroupOp, groupStep, hsc, hdd, hv, hsrc]

/-! ### A concrete two-invocation example -/

/-- Types: id 0 is a 32-bit integer, id 1 a pointer to workgroup memory. -/
def exTypes : Id → Option SpvTy
  | 0 => some (.int 32 false)
  | 1 => some (.pointer .workgroup 0)
  | _ => none

/-- Values: id 4 points at workgroup address 8, id 5 is `42`. -/
def exVals : Id → Option Val
  | 4 => some (.ptr .workgroup 8)
  | 5 => some (.int 42 32)
  | _ => none

/-- An invocation with the shared id tables at program counter `pc`. -/
def exInv (pc : Nat) : Inv :=
  { pc := pc, types := exTypes, vals := exVals }

/-- `store [4] <- [5]; barrier; [6] <- load [4]`. -/
def exProg : Module := #[.store 4 5, .barrier, .load 0 6 4]

/-- Invocation 0 starts at the store, invocation 1 at the barrier. -/
def exW : WgConfig 2 :=
  { invs := fun j => if j = 0 then exInv 0 else exInv 1 }

/-- The schedule `0, 0, 1, 1`: invocation 0 stores then arrives, invocation 1
arrives (releasing the round), then loads. -/
def exSchedule : List (Fin 2) := [0, 0, 1, 1]

/-- Subgroup-collective example values: register 7 holds `42` in every
invocation, register 8 selects source invocation 0, register 9 is the
`Subgroup` scope (3). -/
def exShuffleVals : Id → Option Val
  | 7 => some (.int 42 32)
  | 8 => some (.int 0 32)
  | 9 => some (.int 3 32)
  | _ => none

/-- An invocation at program counter `pc` with those values. -/
def exShuffleInv (pc : Nat) : Inv :=
  { pc := pc, vals := exShuffleVals }

/-- `groupShuffle` into register 10: every invocation reads invocation 0's
register 7. -/
def exShuffleProg : Module := #[.groupShuffle 0 10 7 9 8]

/-- Both invocations start at pc0 with the shared values. -/
def exShuffleW : WgConfig 2 :=
  { invs := fun _ => exShuffleInv 0 }

/-- The schedule `0, 1`. -/
def exShuffleSchedule : List (Fin 2) := [0, 1]

/-- After the schedule, invocation 1 holds `42` in register 10 (the result)
and has advanced past the collective; so does invocation 0 (it shuffles its
own register 7, the id being 0). -/
theorem exShuffle_result :
    (((wrun exShuffleProg exShuffleSchedule exShuffleW).invs 1).vals 10
      = some (.int 42 32) ∧
      ((wrun exShuffleProg exShuffleSchedule exShuffleW).invs 1).pc = 1) ∧
    (((wrun exShuffleProg exShuffleSchedule exShuffleW).invs 0).vals 10
      = some (.int 42 32) ∧
      ((wrun exShuffleProg exShuffleSchedule exShuffleW).invs 0).pc = 1) := by
  simp [wrun, wstep, exShuffleProg, exShuffleW, exShuffleSchedule, exShuffleInv,
    exShuffleVals, isBlockingBarrier, isGroupOp, groupStep, scopeIsSubgroup,
    Scope.fromNat?, groupAdvance, upd]

end PtxSem.Spirv
