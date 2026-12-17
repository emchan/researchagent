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
  deriving Repr, DecidableEq, Inhabited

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
arrival is registered, and the last arrival releases the round. Every other
instruction is the single-invocation `step`, with memory read from and written
back to the shared `WgConfig.mem`. -/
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

end PtxSem.Spirv
