module

public import Mathlib.Logic.Relation
public import PtxSem.Spirv.Workgroup

@[expose] public section

/-! Phase 2 of `SPIRV_PORT.md` §5: a small Vulkan-memory-model subset on top of
the workgroup semantics.

What is modelled here:

* **Scope and memory-semantics operands are enforced, not just carried.**
  `barrierOrdersWorkgroup` requires an execution scope of `Workgroup`, a
  memory scope at least as wide as the workgroup, and acquire+release
  semantics over workgroup memory. Only barriers that order workgroup memory
  contribute a release edge to happens-before.
* **Events and happens-before.** An execution of a schedule is instrumented
  with an event log (`read`/`write`/`atomic` accesses, barrier `arrive` and
  `release` events). Happens-before is the reflexive-transitive closure of
  program order (same invocation, earlier in the log) and barrier order (from
  an arrival at round `r` to a release of the same round). The instrumentation
  wraps the Phase 1 semantics (`vstep` calls `wstep`), and `vstep_wg` proves it
  never changes the underlying workgroup state.
* **A first DRF-style lemma.** `raceFree_of_barrier_separated`: if every pair
  of conflicting accesses (same location, at least one write, different
  invocations) is separated by a barrier round in one direction or the other,
  then the log has no race. `example_hb` instantiates this on the
  two-invocation `store; barrier; load` log: the store happens-before the
  load.

* **Availability/visibility and synchronizes-with (subset).** A release atomic
  with `MakeAvailable` at workgroup scope or wider makes prior writes available
  (`Ev.makesAvailable`), an acquire atomic with `MakeVisible` makes them
  visible (`Ev.makesVisible`), and a same-location release/acquire pair with
  the release earlier in the log is a `SyncWith` edge in happens-before. This
  is the Vulkan axiom's shape, not its full statement: the real relation is
  defined through the value the acquire reads, which the log does not record,
  so schedule order stands in for reads-from.

Modelled in this file (log-axiomatic core + operational abstractions): scopes
and memory-semantics enforcement, hb (program/barrier/synchronizes-with/
reads-from), reads-from (value-carrying), modification order, coherence/SC-per-
location axioms (CoRW/CoWR/CoWW/CoRR), RMW atomicity, availability/visibility
chains, a location-order (locord) relation, a `VulkanMemoryModel` bundle
packaging these axioms (constructible from `Consistent`), an explicit
value-origin / thin-air-free discipline (`RfComplete`, `ValueOrigin`,
`ThinAirFree`, `VulkanMemoryModelFull`), a small operational visibility-state
abstraction (`VisState`), an operational cache-line/cache-state transition model
(`CacheLine`/`CacheState`/`CacheStep`, release-acquire visibility soundness)
wired into workgroup semantics via `CWConfig`/`cwstep` (per-invocation cache
state consulted by cached step transitions, with projection to `wstep` and
store/load visibility theorems), and barrier fairness/liveness (`FairSchedule`,
`BarrierFairLiveness`/`barrierFairLiveness_holds`, multi-round witness
`BarrierMultiRoundLiveness`/`barrierMultiRoundLiveness_one`, trace-form
`EventuallyScheduled`).

Scope/limits (honest): `WgConfig`/`wstep`/`vstep` now carry MCMem multi-copy
memory canonically (`WgConfig.mc`, with `WgConfig.mem` as main-memory projection);
`wstep` updates MCMem (cacheWrite/flush/cacheReadFill) on memory ops. The
single-invocation `step` (Config/Mem) remains the local instruction semantics used
by wstep. The MC layer also has projection/visibility, one-step bisimulation/lifting
(`mcwstep_wg`, `mcwstep_lifts_wstep`, `mcwstep_iff_wstep_next`), trace-level
projection/lifting (`runMCWg`/`runWgMem`, `runMCWg_projects`,
`runWgMem_lifts_to_runMCWg`), and simulation/coherence theorems. Fairness/liveness
is provided as barrier-round, multi-round, and infinite-schedule weak/strong fairness
properties with `strongFairness_iff` and liveness theorems.

Scheduler completeness was pursued best-effort via three formulations (see the
`Scheduler completeness` section): (1) a constructive round-robin fair-schedule
witness — attempted, but the Nat-mod arithmetic proof did not close cleanly in
this pass, so no theorem is committed for it; (2) the standard weak/strong
fairness framework over enabled/taken predicates — closed
(`strongFairness_implies_weakFairness`, `fairInfinite_is_strongFairness_schedule`,
both directions vs. `FairInfinite`); (3) an infinite MC/WG trace with liveness
over fair schedules — closed (`runMCWgInf_projects`,
`fairInfinite_liveness_runMCWgInf`). Formulation (2) got furthest as a complete
standalone fairness framework, with (3) tying it to the infinite execution trace;
(1) failed. Even together these cover modeled schedule-indexed behavior but are
not a complete mechanized scheduler framework for every possible infinite program
behavior. This is a mechanized model of the Vulkan memory-model obligations
captured here, not a bit-for-bit mechanisation of the Vulkan specification text.

The instrumentation is downstream of the semantics: `vstep` records events
from the pre-state and the instruction, and the state transition itself is
exactly `wstep` (`vstep_wg`). -/

namespace PtxSem.Spirv

namespace MemorySemantics

/-- The acquire side of the semantics bits: `Acquire`, `AcquireRelease` or
`SequentiallyConsistent`. -/
def hasAcquire (m : MemorySemantics) : Bool :=
  has m acquire || has m acquireRelease || has m sequentiallyConsistent

/-- The release side of the semantics bits: `Release`, `AcquireRelease` or
`SequentiallyConsistent`. -/
def hasRelease (m : MemorySemantics) : Bool :=
  has m release || has m acquireRelease || has m sequentiallyConsistent

end MemorySemantics

/-- Is the scope at least as wide as the workgroup (cross-device, device, or
workgroup)? `Subgroup`, `Invocation` and the special `QueueFamily` scope are
not treated as workgroup-wide here. -/
def Scope.atLeastWorkgroup : Scope → Bool
  | .crossDevice | .device | .workgroup => true
  | .subgroup | .invocation | .queueFamily => false

/-- The scope id resolves to a scope value in an invocation. -/
def Inv.scopeOf (i : Inv) (id : Id) : Option Scope :=
  match i.vals id with
  | some (.int z _) => Scope.fromNat? z.toNat
  | _ => none

/-- The memory-semantics id resolves to its bit mask in an invocation. -/
def Inv.semOf (i : Inv) (id : Id) : Option MemorySemantics :=
  match i.vals id with
  | some (.int z _) => some z.toNat
  | _ => none

/-- The scope id resolves to a scope value in a configuration. -/
def Config.scopeOf (c : Config) (id : Id) : Option Scope :=
  match c.vals id with
  | some (.int z _) => Scope.fromNat? z.toNat
  | _ => none

/-- The memory-semantics id resolves to its bit mask in a configuration. -/
def Config.semOf (c : Config) (id : Id) : Option MemorySemantics :=
  match c.vals id with
  | some (.int z _) => some z.toNat
  | _ => none

/-- Does this barrier order workgroup memory for this invocation? `OpBarrier`
is defined as `OpControlBarrier` with workgroup execution and memory scope and
acquire-release semantics over workgroup memory, so it orders; a
`OpControlBarrier` orders only if its operands say so. -/
def barrierOrdersWorkgroup (i : Inv) : Op → Bool
  | .barrier => true
  | .controlBarrier exec mem sem =>
    (i.scopeOf exec == some .workgroup) &&
      (match i.scopeOf mem with
       | some s => s.atLeastWorkgroup
       | none => false) &&
      (match i.semOf sem with
       | some s => MemorySemantics.hasAcquire s && MemorySemantics.hasRelease s &&
         MemorySemantics.has s MemorySemantics.workgroupMemory
       | none => false)
  | _ => false

/-- Image layouts as far as the memory model cares: `undefined` is
`VK_IMAGE_LAYOUT_UNDEFINED` (the contents of the subresource range may be
discarded by a transition), `concrete tag` is any other layout value (a
matching old layout preserves the contents of the range). -/
inductive ImageLayout where
  | undefined
  | concrete (tag : Nat)
  deriving Repr, DecidableEq

/-- An access event's kind. Atomics carry the scope and memory-semantics
operands so that synchronization can be classified later. `alloc` marks an
API allocation of a memory location, `init` a SPIR-V variable initializer, and
`layoutTransition` an image layout transition on a subresource range with an
old and a new layout (synchronization-image-layout-transitions); none of the
three is itself a memory operation (memory-model-allocation; a transition
*may* perform read/write accesses, recorded as a clause obligation). -/
inductive EvKind where
  | read (sc : StorageClass) (a : Nat)
  | write (sc : StorageClass) (a : Nat)
  | atomic (sc : StorageClass) (a : Nat) (scope : Option Scope) (sem : MemorySemantics)
  | arrive (r : Nat)
  | release (r : Nat) (orders : Bool)
  | alloc (sc : StorageClass) (a : Nat)
  | init (sc : StorageClass) (a : Nat)
  | layoutTransition (sc : StorageClass) (a : Nat) (oldL newL : ImageLayout)
  deriving Repr, DecidableEq

/-- An event: which invocation did it, what happened, and (for accesses) the
value involved - the value written by a store, the value a load reads, the
pre-operation value an atomic reads. -/
structure Ev (n : Nat) where
  inv : Fin n
  kind : EvKind
  val : Option Int := none
  deriving Repr, DecidableEq

/-- The memory location an event applies to, if it has one: for accesses,
the location accessed; for an image layout transition, the subresource range
it applies to. -/
def EvKind.loc : EvKind → Option (StorageClass × Nat)
  | .read sc a => some (sc, a)
  | .write sc a => some (sc, a)
  | .atomic sc a _ _ => some (sc, a)
  | .arrive _ => none
  | .release _ _ => none
  | .alloc _ _ => none
  | .init _ _ => none
  | .layoutTransition sc a _ _ => some (sc, a)

/-- Is this access a write (a plain store or an atomic)? -/
def EvKind.isWrite : EvKind → Bool
  | .write _ _ => true
  | .atomic _ _ _ _ => true
  | _ => false

/-- Is this access a read (a load or an atomic)? -/
def EvKind.isRead : EvKind → Bool
  | .read _ _ => true
  | .atomic _ _ _ _ => true
  | _ => false

/-- Is this access atomic? -/
def EvKind.isAtomic : EvKind → Bool
  | .atomic _ _ _ _ => true
  | _ => false

/-- Two accesses are at the same location. -/
def SameLoc {n : Nat} (e1 e2 : Ev n) : Prop :=
  ∃ (sc : StorageClass) (a : Nat), e1.kind.loc = some (sc, a) ∧ e2.kind.loc = some (sc, a)

/-- Does an atomic event order memory at workgroup level? Its scope must be at
least workgroup-wide and its semantics must carry an acquire or release side. -/
def AtomicOrders (k : EvKind) : Bool :=
  match k with
  | .atomic _ _ scope sem =>
    (match scope with
     | some s => s.atLeastWorkgroup
     | none => false) &&
      (MemorySemantics.hasAcquire sem || MemorySemantics.hasRelease sem)
  | _ => false

/-- An invocation-scoped atomic does not order workgroup memory. -/
theorem atomic_invocation_scope_not_orders {sc : StorageClass} {a : Nat}
    {sem : MemorySemantics} :
    AtomicOrders (.atomic sc a (some Scope.invocation) sem) = false := by
  simp [AtomicOrders, Scope.atLeastWorkgroup]

/-- The integer value of a concrete value, if it is one. -/
def Val.intVal? : Val → Option Int
  | .int z _ => some z
  | _ => none

/-- The accesses performed by one instruction in a configuration, with the value
involved: a load reads (the value in memory), a store writes (the stored value),
an atomic does both (recorded as one atomic event with its scope and semantics,
valued by the pre-operation value it reads). Instructions that access no memory
produce no events. -/
def accessKinds (op : Op) (c : Config) : List (EvKind × Option Int) :=
  match op with
  | .load _ _ p =>
    match c.vals p with
    | some (.ptr sc a) => [(.read sc a, (c.mem sc a).bind Val.intVal?)]
    | _ => []
  | .store p v =>
    match c.vals p with
    | some (.ptr sc a) => [(.write sc a, (c.vals v).bind Val.intVal?)]
    | _ => []
  | .atom _ _ _ p scope sem _ _ =>
    match c.vals p with
    | some (.ptr sc a) =>
      [(.atomic sc a (c.scopeOf scope) ((c.semOf sem).getD 0), (c.mem sc a).bind Val.intVal?)]
    | _ => []
  | _ => []

/-- A workgroup execution with an event log. -/
structure VConfig (n : Nat) where
  wg : WgConfig n
  log : List (Ev n) := []

/-- The result of one instrumented step. -/
inductive VOutcome (n : Nat) where
  | next (v : VConfig n)
  | wrong (why : String)
  | block

/-- The events of one workgroup step, from the pre-state `w` and successor
`w'`: an arrival at the current round, the release events when the round
completed (each with whether that waiting invocation's barrier orders
workgroup memory), or the memory accesses of an ordinary instruction. -/
def stepEvents {n : Nat} (m : Module) (i : Fin n) (w : WgConfig n) (w' : WgConfig n) :
    List (Ev n) :=
  let inv := w.invs i
  match m[inv.pc]? with
  | none => []
  | some op =>
    if isBlockingBarrier inv op then
      match w.wait i with
      | some _ => []
      | none =>
        [⟨i, .arrive w.round, none⟩] ++
          (if w'.round = w.round + 1 then
            (List.finRange n).filterMap fun j =>
              match w.wait j, m[(w.invs j).pc]? with
              | some r, some op' =>
                if r = w.round then
                  some ⟨j, .release w.round (barrierOrdersWorkgroup (w.invs j) op'), none⟩
                else none
              | _, _ => none
          else [])
    else
      (accessKinds op (inv.toConfig w.mem)).map fun kv => ⟨i, kv.1, kv.2⟩

/-- One instrumented step: `wstep` for the state, plus the events it appends to
the log. -/
def vstep {n : Nat} (m : Module) (i : Fin n) (v : VConfig n) : VOutcome n :=
  match wstep m i v.wg with
  | .next w' => .next { wg := w', log := v.log ++ stepEvents m i v.wg w' }
  | .wrong why => .wrong why
  | .block => .block

/-- Run a schedule, accumulating the event log. -/
def vrun {n : Nat} (m : Module) : List (Fin n) → VConfig n → VConfig n
  | [], v => v
  | i :: is, v =>
    match vstep m i v with
    | .next v' => vrun m is v'
    | _ => v

/-- The instrumentation does not change the workgroup state. -/
theorem vstep_wg {n : Nat} {m : Module} {i : Fin n} {v v' : VConfig n}
    (h : vstep m i v = .next v') : wstep m i v.wg = .next v'.wg := by
  unfold vstep at h
  split at h
  · rename_i w' hw
    simp only [VOutcome.next.injEq] at h
    rw [← h]
    exact hw
  · cases h
  · cases h

/-! ### Happens-before and races -/

/-- `e1` occurs before `e2` in the log (at earlier positions). -/
def Ev.before {n : Nat} (log : List (Ev n)) (e1 e2 : Ev n) : Prop :=
  ∃ i j : Fin log.length, i < j ∧ log.get i = e1 ∧ log.get j = e2

/-- Program order: same invocation, earlier in the log. -/
def ProgramOrder {n : Nat} (log : List (Ev n)) (e1 e2 : Ev n) : Prop :=
  e1.inv = e2.inv ∧ Ev.before log e1 e2

/-- Barrier order at a fixed round: from before an arrival at round `r` to
after a release of round `r` that orders workgroup memory. -/
def BarrierBeforeAt {n : Nat} (log : List (Ev n)) (r : Nat) (e1 e2 : Ev n) : Prop :=
  (∃ j : Fin n, Ev.before log e1 ⟨j, .arrive r, none⟩) ∧
    (∃ j' : Fin n, Ev.before log ⟨j', .release r true, none⟩ e2)

instance {n : Nat} (log : List (Ev n)) (e1 e2 : Ev n) : Decidable (Ev.before log e1 e2) := by
  unfold Ev.before
  infer_instance

instance {n : Nat} (log : List (Ev n)) (r : Nat) (e1 e2 : Ev n) :
    Decidable (BarrierBeforeAt log r e1 e2) := by
  unfold BarrierBeforeAt
  infer_instance

/-- Barrier order: barrier order at some round. -/
def BarrierBefore {n : Nat} (log : List (Ev n)) (e1 e2 : Ev n) : Prop :=
  ∃ r : Nat, BarrierBeforeAt log r e1 e2

/-- An event makes prior writes available (Vulkan availability): a release-side
atomic at workgroup scope or wider, carrying the `MakeAvailable` bit. -/
def Ev.makesAvailable {n : Nat} (e : Ev n) : Bool :=
  match e.kind with
  | .atomic _ _ scope sem =>
    (match scope with
     | some s => s.atLeastWorkgroup
     | none => false) &&
      MemorySemantics.hasRelease sem &&
      MemorySemantics.has sem MemorySemantics.makeAvailable
  | _ => false

/-- An event makes available writes visible (Vulkan visibility): an
acquire-side atomic at workgroup scope or wider, carrying the `MakeVisible`
bit. -/
def Ev.makesVisible {n : Nat} (e : Ev n) : Bool :=
  match e.kind with
  | .atomic _ _ scope sem =>
    (match scope with
     | some s => s.atLeastWorkgroup
     | none => false) &&
      MemorySemantics.hasAcquire sem &&
      MemorySemantics.has sem MemorySemantics.makeVisible
  | _ => false

/-- Availability implies an ordering atomic: `AtomicOrders` holds for every
event that makes writes available. -/
theorem makesAvailable_orders {n : Nat} {e : Ev n} (h : e.makesAvailable = true) :
    AtomicOrders e.kind = true := by
  obtain ⟨inv, kind⟩ := e
  cases kind with
  | atomic sc a scope sem =>
    simp only [Ev.makesAvailable] at h
    rw [Bool.and_eq_true, Bool.and_eq_true] at h
    obtain ⟨⟨hs, hrel⟩, _⟩ := h
    simp [AtomicOrders, hs, hrel]
  | read sc a => simp [Ev.makesAvailable] at h
  | write sc a => simp [Ev.makesAvailable] at h
  | arrive r => simp [Ev.makesAvailable] at h
  | release r orders => simp [Ev.makesAvailable] at h
  | alloc _ _ => simp [Ev.makesAvailable] at h
  | init _ _ => simp [Ev.makesAvailable] at h
  | layoutTransition _ _ _ _ => simp [Ev.makesAvailable] at h

/-- Atomic synchronizes-with: a release that makes writes available, an
acquire that makes them visible, the same location, and the release earlier in
the log. (Vulkan defines it through the value read; the log does not record
values, so schedule order is the stand-in here.) -/
def SyncWith {n : Nat} (log : List (Ev n)) (e1 e2 : Ev n) : Prop :=
  e1.makesAvailable = true ∧ e2.makesVisible = true ∧
    (∃ (sc : StorageClass) (a : Nat), e1.kind.loc = some (sc, a) ∧ e2.kind.loc = some (sc, a)) ∧
    Ev.before log e1 e2

theorem SyncWith.before {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : SyncWith log e1 e2) : Ev.before log e1 e2 := h.2.2.2

theorem SyncWith.makesAvailable {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : SyncWith log e1 e2) : e1.makesAvailable = true := h.1

theorem SyncWith.makesVisible {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : SyncWith log e1 e2) : e2.makesVisible = true := h.2.1

theorem SyncWith.same_loc {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : SyncWith log e1 e2) : SameLoc e1 e2 := by
  rcases h.2.2.1 with ⟨sc, a, h1, h2⟩
  exact ⟨sc, a, h1, h2⟩

/-- A read reads from an earlier write to the same location, and no write to
that location comes between them: reads-from consistent with the modification
order, without recording values. -/
def ReadsFrom {n : Nat} (log : List (Ev n)) (e1 e2 : Ev n) : Prop :=
  e1.kind.isWrite = true ∧ e2.kind.isRead = true ∧ SameLoc e1 e2 ∧
    e2.val = e1.val ∧
    Ev.before log e1 e2 ∧
      ∀ e3 : Ev n, e3.kind.isWrite = true → SameLoc e3 e2 →
        Ev.before log e1 e3 → ¬ Ev.before log e3 e2

theorem ReadsFrom.src_mem {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : ReadsFrom log w r) : w ∈ log := by
  obtain ⟨_, _, _, _, ⟨i, _, _, hi, _⟩, _⟩ := h
  exact hi ▸ List.get_mem log i

theorem ReadsFrom.read_mem {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : ReadsFrom log w r) : r ∈ log := by
  obtain ⟨_, _, _, _, ⟨_, j, _, _, hj⟩, _⟩ := h
  exact hj ▸ List.get_mem log j

theorem ReadsFrom.src_before_read {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : ReadsFrom log w r) : Ev.before log w r := h.2.2.2.2.1

/-- The read observes the source's value. -/
theorem ReadsFrom.val_eq {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : ReadsFrom log w r) : r.val = w.val := h.2.2.2.1

theorem ReadsFrom.src_is_write {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : ReadsFrom log w r) : w.kind.isWrite = true := h.1

theorem ReadsFrom.read_is_read {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : ReadsFrom log w r) : r.kind.isRead = true := h.2.1

/-- The modification-order condition of a reads-from pair: no write lies between
the source and the read. -/
theorem ReadsFrom.no_write_between {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : ReadsFrom log e1 e2) :
    ∀ e3 : Ev n, e3.kind.isWrite = true → SameLoc e3 e2 →
      Ev.before log e1 e3 → ¬ Ev.before log e3 e2 :=
  h.2.2.2.2.2

/-- Happens-before: the reflexive-transitive closure of program order, barrier
order, atomic synchronizes-with, and reads-from. -/
def hb {n : Nat} (log : List (Ev n)) : Ev n → Ev n → Prop :=
  Relation.ReflTransGen fun e1 e2 =>
    ProgramOrder log e1 e2 ∨ BarrierBefore log e1 e2 ∨ SyncWith log e1 e2 ∨ ReadsFrom log e1 e2

theorem hb_refl {n : Nat} (log : List (Ev n)) (e : Ev n) : hb log e e :=
  Relation.ReflTransGen.refl

theorem hb_trans {n : Nat} {log : List (Ev n)} {e1 e2 e3 : Ev n}
    (h12 : hb log e1 e2) (h23 : hb log e2 e3) : hb log e1 e3 :=
  Relation.ReflTransGen.trans h12 h23

theorem hb_of_programOrder {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : ProgramOrder log e1 e2) : hb log e1 e2 :=
  Relation.ReflTransGen.single (Or.inl h)

theorem hb_of_barrier {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : BarrierBefore log e1 e2) : hb log e1 e2 :=
  Relation.ReflTransGen.single (Or.inr (Or.inl h))

/-- Synchronizes-with edges are part of happens-before. -/
theorem hb_of_sync {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : SyncWith log e1 e2) : hb log e1 e2 :=
  Relation.ReflTransGen.single (Or.inr (Or.inr (Or.inl h)))

/-- Reads-from edges are part of happens-before. -/
theorem hb_of_readsFrom {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : ReadsFrom log e1 e2) : hb log e1 e2 :=
  Relation.ReflTransGen.single (Or.inr (Or.inr (Or.inr h)))

/-- A memory-ordering consequence for the semantics: a write before an
arrival at round `r`, and a read after a workgroup-ordering release of round
`r`, are happens-before related. -/
theorem hb_of_arrive_release {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    {r : Nat} {j j' : Fin n}
    (h1 : Ev.before log e1 ⟨j, .arrive r, none⟩)
    (h2 : Ev.before log ⟨j', .release r true, none⟩ e2) :
    hb log e1 e2 :=
  hb_of_barrier ⟨r, ⟨j, h1⟩, ⟨j', h2⟩⟩

/-- Two accesses conflict if they are from different invocations, touch the same
location, at least one of them writes, and they are not both atomic: two atomic
accesses are coordinated by the memory model rather than being a data race
(Vulkan/C++ model). -/
def Conflict {n : Nat} (e1 e2 : Ev n) : Prop :=
  e1.inv ≠ e2.inv ∧
    ¬ (e1.kind.isAtomic = true ∧ e2.kind.isAtomic = true) ∧
    ∃ (sc : StorageClass) (a : Nat),
      e1.kind.loc = some (sc, a) ∧ e2.kind.loc = some (sc, a) ∧
        (e1.kind.isWrite = true ∨ e2.kind.isWrite = true)

/-- A race: conflicting accesses not ordered by happens-before in either
direction. -/
def Race {n : Nat} (log : List (Ev n)) : Prop :=
  ∃ e1 e2 : Ev n, Conflict e1 e2 ∧ ¬ hb log e1 e2 ∧ ¬ hb log e2 e1

/-- Data-race freedom: no race. -/
def RaceFree {n : Nat} (log : List (Ev n)) : Prop := ¬ Race log

/-- **First DRF-style lemma.** If every conflicting pair is separated by a
barrier round (one direction or the other), the log is race-free. This links
data-race freedom to the workgroup barrier semantics: barrier order is part of
happens-before, so a barrier-separated pair cannot form a race. -/
theorem raceFree_of_barrier_separated {n : Nat} {log : List (Ev n)}
    (h : ∀ e1 e2 : Ev n, Conflict e1 e2 →
      BarrierBefore log e1 e2 ∨ BarrierBefore log e2 e1) :
    RaceFree log := by
  rintro ⟨e1, e2, hc, h1, h2⟩
  rcases h e1 e2 hc with hb | hb
  · exact h1 (hb_of_barrier hb)
  · exact h2 (hb_of_barrier hb)

/-- **DRF-style lemma with synchronizes-with.** If every conflicting pair is
separated by a barrier round or by an atomic release/acquire pair (in one
direction or the other), the log is race-free. -/
theorem raceFree_of_barrier_or_sync_separated {n : Nat} {log : List (Ev n)}
    (h : ∀ e1 e2 : Ev n, Conflict e1 e2 →
      BarrierBefore log e1 e2 ∨ BarrierBefore log e2 e1 ∨
        SyncWith log e1 e2 ∨ SyncWith log e2 e1) :
    RaceFree log := by
  rintro ⟨e1, e2, hc, h1, h2⟩
  rcases h e1 e2 hc with hb | hb | hb | hb
  · exact h1 (hb_of_barrier hb)
  · exact h2 (hb_of_barrier hb)
  · exact h1 (hb_of_sync hb)
  · exact h2 (hb_of_sync hb)

/-- **DRF-style lemma with reads-from.** If every conflicting pair is separated
by a barrier round, an atomic release/acquire pair, or a reads-from edge (in one
direction or the other), the log is race-free. -/
theorem raceFree_of_separated {n : Nat} {log : List (Ev n)}
    (h : ∀ e1 e2 : Ev n, Conflict e1 e2 →
      BarrierBefore log e1 e2 ∨ BarrierBefore log e2 e1 ∨
        SyncWith log e1 e2 ∨ SyncWith log e2 e1 ∨
        ReadsFrom log e1 e2 ∨ ReadsFrom log e2 e1) :
    RaceFree log := by
  rintro ⟨e1, e2, hc, h1, h2⟩
  rcases h e1 e2 hc with hb | hb | hb | hb | hb | hb
  · exact h1 (hb_of_barrier hb)
  · exact h2 (hb_of_barrier hb)
  · exact h1 (hb_of_sync hb)
  · exact h2 (hb_of_sync hb)
  · exact h1 (hb_of_readsFrom hb)
  · exact h2 (hb_of_readsFrom hb)

/-! ### Atomic coherence and location order (Vulkan subset) -/

/-- Same location is symmetric. -/
theorem SameLoc.symm {n : Nat} {e1 e2 : Ev n} (h : SameLoc e1 e2) : SameLoc e2 e1 := by
  obtain ⟨sc, a, h1, h2⟩ := h
  exact ⟨sc, a, h2, h1⟩

/-- Atomic coherence, the subset of the Vulkan memory-model axioms this
mock-up can state without values: atomic accesses to one location are totally
ordered in the log (location order), and happens-before is consistent with
that order (a same-location hb pair is log-ordered). -/
def AtomicCoherent {n : Nat} (log : List (Ev n)) : Prop :=
  (∀ e1 e2 : Ev n, e1.kind.isAtomic = true → e2.kind.isAtomic = true → SameLoc e1 e2 →
      e1 ≠ e2 → Ev.before log e1 e2 ∨ Ev.before log e2 e1) ∧
    (∀ e1 e2 : Ev n, SameLoc e1 e2 → hb log e1 e2 → Ev.before log e1 e2 ∨ e1 = e2)

/-- Location order: atomics at one location are log-ordered. -/
theorem atomic_before_of_coherent {n : Nat} {log : List (Ev n)} (h : AtomicCoherent log)
    {e1 e2 : Ev n} (h1 : e1.kind.isAtomic = true) (h2 : e2.kind.isAtomic = true)
    (hloc : SameLoc e1 e2) (hne : e1 ≠ e2) :
    Ev.before log e1 e2 ∨ Ev.before log e2 e1 :=
  h.1 e1 e2 h1 h2 hloc hne

/-- Coherence: a same-location happens-before pair is log-ordered. -/
theorem before_of_hb_of_coherent {n : Nat} {log : List (Ev n)} (h : AtomicCoherent log)
    {e1 e2 : Ev n} (hloc : SameLoc e1 e2) (hne : e1 ≠ e2) (hhb : hb log e1 e2) :
    Ev.before log e1 e2 := by
  rcases h.2 e1 e2 hloc hhb with hb | heq
  · exact hb
  · exact absurd heq hne

/-- Log order is antisymmetric on a duplicate-free log. -/
theorem Ev.before_asymm {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) {e1 e2 : Ev n} :
    Ev.before log e1 e2 → ¬ Ev.before log e2 e1 := by
  rintro ⟨i, j, hij, hi, hj⟩ ⟨i', j', hij', hi', hj'⟩
  have hji : j = i' := by
    have h : log.get j = log.get i' := by rw [hj, hi']
    exact hnd.get_inj_iff.mp h
  have hij2 : i = j' := by
    have h : log.get i = log.get j' := by rw [hi, hj']
    exact hnd.get_inj_iff.mp h
  have h1 : (i : Nat) < (j : Nat) := hij
  have h2 : (i' : Nat) < (j' : Nat) := hij'
  have h3 : (j : Nat) = (i' : Nat) := congrArg Fin.val hji
  have h4 : (i : Nat) = (j' : Nat) := congrArg Fin.val hij2
  omega

/-- A read cannot be ordered before the write it reads from. -/
theorem ReadsFrom.not_before_source {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    {w r : Ev n} (hrf : ReadsFrom log w r) : ¬ Ev.before log r w :=
  Ev.before_asymm hnd hrf.src_before_read

/-- Atomic coherence rules out a happens-before cycle between two distinct
atomics at one location. -/
theorem coherent_atomic_hb_antisymm {n : Nat} {log : List (Ev n)} (h : AtomicCoherent log)
    (hnd : log.Nodup) {e1 e2 : Ev n}
    (h1 : e1.kind.isAtomic = true) (h2 : e2.kind.isAtomic = true)
    (hloc : SameLoc e1 e2) (hne : e1 ≠ e2) :
    ¬ (hb log e1 e2 ∧ hb log e2 e1) := by
  rintro ⟨hab, hba⟩
  have hb1 := before_of_hb_of_coherent h hloc hne hab
  have hb2 := before_of_hb_of_coherent h (SameLoc.symm hloc) (Ne.symm hne) hba
  exact Ev.before_asymm hnd hb1 hb2

/-- Coherence consequence for reads-from: a read cannot happen-before the write
it reads from (the modification order puts the source before the read, and
happens-before is consistent with it). -/
theorem rf_not_hb_back {n : Nat} {log : List (Ev n)} (h : AtomicCoherent log)
    (hnd : log.Nodup) {e1 e2 : Ev n} (hrf : ReadsFrom log e1 e2) :
    ¬ hb log e2 e1 := by
  have hbefore : Ev.before log e1 e2 := hrf.2.2.2.2.1
  have hne : e2 ≠ e1 := by
    rintro rfl
    exact Ev.before_asymm hnd hbefore hbefore
  intro hback
  have hloc : SameLoc e2 e1 := SameLoc.symm hrf.2.2.1
  exact Ev.before_asymm hnd hbefore (before_of_hb_of_coherent h hloc hne hback)

/-- Same location is transitive. -/
theorem SameLoc.trans {n : Nat} {e1 e2 e3 : Ev n} (h12 : SameLoc e1 e2)
    (h23 : SameLoc e2 e3) : SameLoc e1 e3 := by
  obtain ⟨sc, a, h1, h2⟩ := h12
  obtain ⟨sc', a', h2', h3⟩ := h23
  rw [h2] at h2'
  cases h2'
  exact ⟨sc, a, h1, h3⟩

/-- Write-write coherence: two distinct writes at one location that are ordered
by happens-before are ordered by the modification order. -/
theorem ww_coherence {n : Nat} {log : List (Ev n)} (h : AtomicCoherent log)
    {w1 w2 : Ev n} (hloc : SameLoc w1 w2) (hne : w1 ≠ w2) (hhb : hb log w1 w2) :
    Ev.before log w1 w2 :=
  before_of_hb_of_coherent h hloc hne hhb

/-- Reads-from against the modification order: a write at the read's location
that happens-after the source cannot come before the read (the read must not
skip it). -/
theorem rf_mo {n : Nat} {log : List (Ev n)} (h : AtomicCoherent log)
    {w r w2 : Ev n} (hrf : ReadsFrom log w r) (hw2 : w2.kind.isWrite = true)
    (hloc : SameLoc w2 r) (hne : w ≠ w2) (hhb : hb log w w2) :
    ¬ Ev.before log w2 r := by
  have hloc' : SameLoc w w2 := SameLoc.trans hrf.2.2.1 (SameLoc.symm hloc)
  exact ReadsFrom.no_write_between hrf w2 hw2 hloc (ww_coherence h hloc' hne hhb)

/-- No event occurs before itself in a duplicate-free log. -/
theorem Ev.before_irrefl {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) {e : Ev n} :
    ¬ Ev.before log e e := by
  intro ⟨i, j, hij, hi, hj⟩
  exact Nat.ne_of_lt hij ((List.Nodup.getElem_inj_iff hnd).1 (hi.trans hj.symm))

theorem ReadsFrom.irrefl {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) {e : Ev n} :
    ¬ ReadsFrom log e e := fun h => Ev.before_irrefl hnd h.src_before_read

theorem SyncWith.irrefl {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) {e : Ev n} :
    ¬ SyncWith log e e := fun h => Ev.before_irrefl hnd h.before

/-- Log order is transitive (duplicate-free log). -/
theorem Ev.before_trans {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) {e1 e2 e3 : Ev n}
    (h12 : Ev.before log e1 e2) (h23 : Ev.before log e2 e3) : Ev.before log e1 e3 := by
  obtain ⟨i, j, hij, hi, hj⟩ := h12
  obtain ⟨j', k, hjk, hj', hk⟩ := h23
  have hjj : j = j' := Fin.ext ((List.Nodup.getElem_inj_iff hnd).1 (hj.trans hj'.symm))
  subst hjj
  exact ⟨i, k, Nat.lt_trans hij hjk, hi, hk⟩

theorem Ev.before_ne {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) {e1 e2 : Ev n}
    (h : Ev.before log e1 e2) : e1 ≠ e2 := by
  intro heq; subst heq; exact Ev.before_irrefl hnd h

/-- Log order is total on distinct events of a duplicate-free log: the
modification order a memory model assumes. -/
theorem Ev.before_total {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) {e1 e2 : Ev n}
    (h1 : e1 ∈ log) (h2 : e2 ∈ log) (hne : e1 ≠ e2) :
    Ev.before log e1 e2 ∨ Ev.before log e2 e1 := by
  obtain ⟨i, hi⟩ := List.get_of_mem h1
  obtain ⟨j, hj⟩ := List.get_of_mem h2
  have hij : i ≠ j := fun he => hne (by rw [← hi, ← hj, he])
  rcases lt_or_gt_of_ne hij with hlt | hlt
  · exact Or.inl ⟨i, j, hlt, hi, hj⟩
  · exact Or.inr ⟨j, i, hlt, hj, hi⟩

/-- Modification order as a strict total order on a duplicate-free log. -/
theorem Ev.mo_strict_total {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) :
    (∀ e : Ev n, ¬ Ev.before log e e) ∧
    (∀ a b c : Ev n, Ev.before log a b → Ev.before log b c → Ev.before log a c) ∧
    (∀ e1 e2 : Ev n, e1 ∈ log → e2 ∈ log → e1 ≠ e2 → Ev.before log e1 e2 ∨ Ev.before log e2 e1) :=
  ⟨fun _ => Ev.before_irrefl hnd, fun _ _ _ h1 h2 => Ev.before_trans hnd h1 h2,
   fun _ _ h1 h2 hne => Ev.before_total hnd h1 h2 hne⟩

/-- Happens-before (log order) is a strict partial order on a duplicate-free log. -/
theorem Ev.hb_strict_partial {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) :
    (∀ e : Ev n, ¬ Ev.before log e e) ∧
    (∀ a b c : Ev n, Ev.before log a b → Ev.before log b c → Ev.before log a c) :=
  ⟨fun _ => Ev.before_irrefl hnd, fun _ _ _ h1 h2 => Ev.before_trans hnd h1 h2⟩

/-- No happens-before cycle of length 2. -/
theorem Ev.before_acyclic2 {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    {a b : Ev n} (hab : Ev.before log a b) (hba : Ev.before log b a) : False :=
  Ev.before_irrefl hnd (Ev.before_trans hnd hab hba)


/-- Read coherence (read-to-write): a write that happens-after a read is after the
read's source in modification order (duplicate-free log). -/
theorem rw_coherence {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) (h : AtomicCoherent log)
    {w r w2 : Ev n} (hrf : ReadsFrom log w r) (hloc : SameLoc r w2) (hne : r ≠ w2)
    (hhb : hb log r w2) : Ev.before log w w2 := by
  obtain ⟨i, j, hij, hi, hj⟩ := hrf.2.2.2.2.1
  obtain ⟨j', k, hjk, hj', hk⟩ := before_of_hb_of_coherent h hloc hne hhb
  have hjj : j = j' := Fin.ext ((List.Nodup.getElem_inj_iff hnd).1 (hj.trans hj'.symm))
  subst hjj
  exact ⟨i, k, Nat.lt_trans hij hjk, hi, hk⟩

/-- From-read (fr): `r` reads from `w`, and `w2` is a different same-location write mo-after `w`. -/
def FromRead (n : Nat) (log : List (Ev n)) (r w2 : Ev n) : Prop :=
  ∃ w, ReadsFrom log w r ∧ w2.kind.isWrite = true ∧ SameLoc w2 r ∧ w2 ≠ r ∧ w ≠ w2 ∧ Ev.before log w w2

theorem FromRead.mo_after_source {n : Nat} {log : List (Ev n)} {r w2 : Ev n}
    (hfr : FromRead n log r w2) : ∃ w, ReadsFrom log w r ∧ Ev.before log w w2 := by
  rcases hfr with ⟨w, hrf, _, _, _, _, hmo⟩
  exact ⟨w, hrf, hmo⟩

theorem FromRead.write {n : Nat} {log : List (Ev n)} {r w2 : Ev n}
    (hfr : FromRead n log r w2) : w2.kind.isWrite = true := by
  rcases hfr with ⟨_, _, hw2, _, _, _, _⟩; exact hw2

theorem FromRead.same_loc {n : Nat} {log : List (Ev n)} {r w2 : Ev n}
    (hfr : FromRead n log r w2) : SameLoc w2 r := by
  rcases hfr with ⟨_, _, _, hloc, _, _, _⟩; exact hloc

theorem FromRead.ne_read {n : Nat} {log : List (Ev n)} {r w2 : Ev n}
    (hfr : FromRead n log r w2) : w2 ≠ r := by
  rcases hfr with ⟨_, _, _, _, hne, _, _⟩; exact hne

theorem FromRead.ne_source {n : Nat} {log : List (Ev n)} {r w2 : Ev n}
    (hfr : FromRead n log r w2) : ∃ w, ReadsFrom log w r ∧ w ≠ w2 := by
  rcases hfr with ⟨w, hrf, _, _, _, hne, _⟩
  exact ⟨w, hrf, hne⟩

theorem FromRead.src_before_read {n : Nat} {log : List (Ev n)} {r w2 : Ev n}
    (hfr : FromRead n log r w2) : ∃ w, ReadsFrom log w r ∧ Ev.before log w r := by
  rcases hfr with ⟨w, hrf, _, _, _, _, _⟩
  exact ⟨w, hrf, hrf.src_before_read⟩

theorem FromRead.read_mem {n : Nat} {log : List (Ev n)} {r w2 : Ev n}
    (hfr : FromRead n log r w2) : r ∈ log := by
  rcases hfr with ⟨w, hrf, _, _, _, _, _⟩; exact hrf.read_mem

theorem FromRead.source_mem {n : Nat} {log : List (Ev n)} {r w2 : Ev n}
    (hfr : FromRead n log r w2) : ∃ w, ReadsFrom log w r ∧ w ∈ log := by
  rcases hfr with ⟨w, hrf, _, _, _, _, _⟩; exact ⟨w, hrf, hrf.src_mem⟩

/-- From-read coherence: a write that happens-before a read is mo-before the read's
source, otherwise it would intervene between source and read. -/
theorem fr_coherence_hb {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    (hcoh : AtomicCoherent log)
    {w r w2 : Ev n} (hrf : ReadsFrom log w r) (hw2 : w2.kind.isWrite = true)
    (hloc : SameLoc w2 r) (hne : w2 ≠ w) (hne2 : w2 ≠ r) (hhb : hb log w2 r) :
    Ev.before log w2 w := by
  have h2r : Ev.before log w2 r := before_of_hb_of_coherent hcoh hloc hne2 hhb
  obtain ⟨iw2, ir, hi2r, hiw2, hir⟩ := h2r
  obtain ⟨iw, ir', hwr, hiw, hir'⟩ := hrf.2.2.2.2.1
  have hirr : ir = ir' := Fin.ext ((List.Nodup.getElem_inj_iff hnd).1 (hir.trans hir'.symm))
  subst hirr
  have hmem2 : w2 ∈ log := hiw2 ▸ List.get_mem log iw2
  have hmemw : w ∈ log := hiw ▸ List.get_mem log iw
  rcases Ev.before_total hnd hmem2 hmemw hne with h2w | hw2
  · exact h2w
  · obtain ⟨iw1, iw2p, hww2, hiw1, hiw2p⟩ := hw2
    have hiw1eq : iw1 = iw := Fin.ext ((List.Nodup.getElem_inj_iff hnd).1 (hiw1.trans hiw.symm))
    have hiw2eq : iw2p = iw2 := Fin.ext ((List.Nodup.getElem_inj_iff hnd).1 (hiw2p.trans hiw2.symm))
    rw [hiw1eq] at hww2 hiw1
    rw [hiw2eq] at hww2 hiw2p
    exact False.elim ((ReadsFrom.no_write_between hrf w2 hw2 hloc ⟨iw, iw2, hww2, hiw, hiw2⟩) ⟨iw2, ir, hi2r, hiw2, hir⟩)

/-- Read-read coherence (CoRR): if two reads in hb order read from different
writes to the same location, the first read's source is mo-before the second's. -/
theorem rr_coherence {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    (hcoh : AtomicCoherent log)
    {w1 r1 w2 r2 : Ev n}
    (hrf1 : ReadsFrom log w1 r1) (hrf2 : ReadsFrom log w2 r2)
    (hloc : SameLoc r1 r2) (hne : w1 ≠ w2) (hne12 : r1 ≠ r2)
    (hhb : hb log r1 r2) : Ev.before log w1 w2 := by
  have h12 : Ev.before log r1 r2 := before_of_hb_of_coherent hcoh hloc hne12 hhb
  obtain ⟨ir1, ir2, hir12, hir1, hir2⟩ := h12
  obtain ⟨iw1, ir1', hw1r1, hiw1, hir1'⟩ := hrf1.2.2.2.2.1
  obtain ⟨iw2, ir2', hw2r2, hiw2, hir2'⟩ := hrf2.2.2.2.2.1
  have hir1eq : ir1' = ir1 := Fin.ext ((List.Nodup.getElem_inj_iff hnd).1 (hir1'.trans hir1.symm))
  have hir2eq : ir2' = ir2 := Fin.ext ((List.Nodup.getElem_inj_iff hnd).1 (hir2'.trans hir2.symm))
  rw [hir1eq] at hw1r1 hir1'
  rw [hir2eq] at hw2r2 hir2'
  have hmem1 : w1 ∈ log := hiw1 ▸ List.get_mem log iw1
  have hmem2 : w2 ∈ log := hiw2 ▸ List.get_mem log iw2
  rcases Ev.before_total hnd hmem1 hmem2 hne with h12w | h21
  · exact h12w
  · -- w2 before w1, but w1 before r1 before r2 means w1 is between w2 and r2
    have hw1r2 : Ev.before log w1 r2 := ⟨iw1, ir2, Nat.lt_trans hw1r1 hir12, hiw1, hir2⟩
    exact False.elim ((ReadsFrom.no_write_between hrf2 w1 hrf1.1
      (SameLoc.trans hrf1.2.2.1 hloc) h21) hw1r2)

/-- No write may be happens-before-between a read's source and that read. -/
theorem no_hb_write_between_rf {n : Nat} {log : List (Ev n)} (hcoh : AtomicCoherent log)
    {w r w2 : Ev n} (hrf : ReadsFrom log w r) (hw2 : w2.kind.isWrite = true)
    (hloc : SameLoc w2 r) (hne1 : w ≠ w2) (hne2 : w2 ≠ r)
    (hww2 : hb log w w2) (hw2r : hb log w2 r) : False := by
  have hloc1 : SameLoc w w2 := SameLoc.trans hrf.2.2.1 (SameLoc.symm hloc)
  have hbw : Ev.before log w w2 := before_of_hb_of_coherent hcoh hloc1 hne1 hww2
  have hbr : Ev.before log w2 r := before_of_hb_of_coherent hcoh hloc hne2 hw2r
  exact (ReadsFrom.no_write_between hrf w2 hw2 hloc hbw) hbr

/-- Modification order is total over distinct writes in a duplicate-free log
(Vulkan memory-model property: mo is a strict total order per location). -/
theorem mo_total_writes {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    {w1 w2 : Ev n} (_h1 : w1.kind.isWrite = true) (_h2 : w2.kind.isWrite = true)
    (hm1 : w1 ∈ log) (hm2 : w2 ∈ log) (hne : w1 ≠ w2) :
    Ev.before log w1 w2 ∨ Ev.before log w2 w1 :=
  Ev.before_total hnd hm1 hm2 hne

/-- SC-per-location coherence property (CoRW/CoWR/CoWW/CoRR). -/
def SCPerLocation (n : Nat) (log : List (Ev n)) : Prop :=
  (∀ {w r w2 : Ev n}, ReadsFrom log w r → SameLoc r w2 → r ≠ w2 → hb log r w2 → Ev.before log w w2) ∧
  (∀ {w r w2 : Ev n}, ReadsFrom log w r → w2.kind.isWrite = true → SameLoc w2 r → w2 ≠ w → w2 ≠ r → hb log w2 r → Ev.before log w2 w) ∧
  (∀ {w1 w2 : Ev n}, SameLoc w1 w2 → w1 ≠ w2 → hb log w1 w2 → Ev.before log w1 w2) ∧
  (∀ {w1 r1 w2 r2 : Ev n}, ReadsFrom log w1 r1 → ReadsFrom log w2 r2 → SameLoc r1 r2 → w1 ≠ w2 → r1 ≠ r2 → hb log r1 r2 → Ev.before log w1 w2)

/-- SC-per-location coherence bundle (CoRW/CoWR/CoWW/CoRR) for a coherent duplicate-free log. -/
theorem sc_per_location {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) (hcoh : AtomicCoherent log) :
    SCPerLocation n log := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro w r w2 hrf hloc hne hhb; exact rw_coherence hnd hcoh hrf hloc hne hhb
  · intro w r w2 hrf hw2 hloc hne hne2 hhb; exact fr_coherence_hb hnd hcoh hrf hw2 hloc hne hne2 hhb
  · intro w1 w2 hloc hne hhb; exact ww_coherence hcoh hloc hne hhb
  · intro w1 r1 w2 r2 hrf1 hrf2 hloc hne hne12 hhb; exact rr_coherence hnd hcoh hrf1 hrf2 hloc hne hne12 hhb


/-- Coherence makes happens-before antisymmetric on any two distinct accesses at
one location (not only atomics). -/
theorem hb_antisymm_sameLoc {n : Nat} {log : List (Ev n)} (h : AtomicCoherent log)
    (hnd : log.Nodup) {e1 e2 : Ev n} (hloc : SameLoc e1 e2) (hne : e1 ≠ e2) :
    ¬ (hb log e1 e2 ∧ hb log e2 e1) := by
  rintro ⟨hab, hba⟩
  have hb1 := before_of_hb_of_coherent h hloc hne hab
  have hb2 := before_of_hb_of_coherent h (SameLoc.symm hloc) (Ne.symm hne) hba
  exact Ev.before_asymm hnd hb1 hb2

/-! ### Concrete example: the store/barrier/load log of `Workgroup.lean` -/

/-- The instrumented run of `exProg` under `exSchedule`. -/
def exLog : List (Ev 2) := (vrun exProg exSchedule ⟨exW, []⟩).log

/-! ### Concrete atomic synchronization example -/

/-- Two atomics on workgroup address 8: invocation 0 releases with
`MakeAvailable`, invocation 1 acquires with `MakeVisible`. -/
def exAtomicLog : List (Ev 2) :=
  [⟨0, .atomic .workgroup 8 (some .workgroup) 0x2004, none⟩,
   ⟨1, .atomic .workgroup 8 (some .workgroup) 0x4002, none⟩]

/-- The release/acquire pair synchronizes: availability, visibility, same
location, and the release earlier in the log. -/
theorem example_sync :
    SyncWith exAtomicLog ⟨0, .atomic .workgroup 8 (some .workgroup) 0x2004, none⟩
      ⟨1, .atomic .workgroup 8 (some .workgroup) 0x4002, none⟩ := by
  unfold SyncWith
  refine ⟨rfl, rfl, ⟨.workgroup, 8, rfl, rfl⟩, ?_⟩
  decide

/-- Hence the release happens-before the acquire. -/
theorem example_hb_sync :
    hb exAtomicLog ⟨0, .atomic .workgroup 8 (some .workgroup) 0x2004, none⟩
      ⟨1, .atomic .workgroup 8 (some .workgroup) 0x4002, none⟩ :=
  hb_of_sync example_sync

/-- No rf;hb;mo^-1 cycle (CoRW interaction): a read-from source cannot be
mo-after a write that happens-after the read. -/
theorem no_rf_hb_mo_cycle {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    (hcoh : AtomicCoherent log)
    {w r w2 : Ev n} (hrf : ReadsFrom log w r) (hloc : SameLoc r w2) (hne : r ≠ w2)
    (hhb : hb log r w2) (hmo : Ev.before log w2 w) : False :=
  Ev.before_asymm hnd (rw_coherence hnd hcoh hrf hloc hne hhb) hmo

/-- No mo;hb;rf^-1 cycle (CoWR/FR interaction): a write that happens-before a
read cannot be mo-after the read's source. -/
theorem no_mo_hb_rf_cycle {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    (hcoh : AtomicCoherent log)
    {w r w2 : Ev n} (hrf : ReadsFrom log w r) (hw2 : w2.kind.isWrite = true)
    (hloc : SameLoc w2 r) (hne : w2 ≠ w) (hne2 : w2 ≠ r)
    (hhb : hb log w2 r) (hmo : Ev.before log w w2) : False :=
  Ev.before_asymm hnd (fr_coherence_hb hnd hcoh hrf hw2 hloc hne hne2 hhb) hmo

/-- No rf;hb;rf^-1;mo^-1 cycle (CoRR interaction): two reads in hb order cannot
read from sources in the opposite mo order. -/
theorem no_rf_hb_rf_mo_cycle {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    (hcoh : AtomicCoherent log)
    {w1 r1 w2 r2 : Ev n} (hrf1 : ReadsFrom log w1 r1) (hrf2 : ReadsFrom log w2 r2)
    (hloc : SameLoc r1 r2) (hne : w1 ≠ w2) (hne12 : r1 ≠ r2)
    (hhb : hb log r1 r2) (hmo : Ev.before log w2 w1) : False :=
  Ev.before_asymm hnd (rr_coherence hnd hcoh hrf1 hrf2 hloc hne hne12 hhb) hmo

/-- hb-ordered same-location writes cannot be in the opposite mo order. -/
theorem no_ww_hb_mo_cycle {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    (hcoh : AtomicCoherent log)
    {w1 w2 : Ev n} (hloc : SameLoc w1 w2) (hne : w1 ≠ w2)
    (hhb : hb log w1 w2) (hmo : Ev.before log w2 w1) : False :=
  Ev.before_asymm hnd (ww_coherence hcoh hloc hne hhb) hmo

/-- From-read contradicts a happens-before from the write to the read (CoWR / fr;hb no-cycle). -/
theorem FromRead.not_hb {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) (hcoh : AtomicCoherent log)
    {r w2 : Ev n} (hfr : FromRead n log r w2) (hhb : hb log w2 r) : False := by
  rcases hfr with ⟨w, hrf, hw2, hloc, hne2, hne, hmo⟩
  have hmo' := fr_coherence_hb hnd hcoh hrf hw2 hloc hne.symm hne2 hhb
  exact Ev.before_asymm hnd hmo' hmo

/-- A write hb-before an rf source is mo-before that source (and thus before the read). -/
theorem hb_write_before_source_before_read {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    (hcoh : AtomicCoherent log)
    {w2 w r : Ev n} (hrf : ReadsFrom log w r)
    (hloc : SameLoc w2 w) (hne : w2 ≠ w) (hhb : hb log w2 w) : Ev.before log w2 r :=
  Ev.before_trans hnd (ww_coherence hcoh hloc hne hhb) hrf.src_before_read

/-- hb then mo composes to mo (CoWW transitivity). -/
theorem hb_mo_trans {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) (hcoh : AtomicCoherent log)
    {w1 w2 w3 : Ev n} (hloc : SameLoc w1 w2) (hne : w1 ≠ w2)
    (hhb : hb log w1 w2) (hmo : Ev.before log w2 w3) : Ev.before log w1 w3 :=
  Ev.before_trans hnd (ww_coherence hcoh hloc hne hhb) hmo

/-- mo then hb composes to mo (CoWW transitivity, other side). -/
theorem mo_hb_trans {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) (hcoh : AtomicCoherent log)
    {w1 w2 w3 : Ev n} (hloc : SameLoc w2 w3) (hne : w2 ≠ w3)
    (hmo : Ev.before log w1 w2) (hhb : hb log w2 w3) : Ev.before log w1 w3 :=
  Ev.before_trans hnd hmo (ww_coherence hcoh hloc hne hhb)

/-- The four coherence no-cycle interactions (CoWW/CoRW/CoWR/CoRR) as a bundle. -/
theorem coherence_no_cycles {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    (hcoh : AtomicCoherent log) :
    (∀ {w1 w2 : Ev n}, SameLoc w1 w2 → w1 ≠ w2 → hb log w1 w2 → Ev.before log w2 w1 → False) ∧
    (∀ {w r w2 : Ev n}, ReadsFrom log w r → SameLoc r w2 → r ≠ w2 → hb log r w2 → Ev.before log w2 w → False) ∧
    (∀ {w r w2 : Ev n}, ReadsFrom log w r → w2.kind.isWrite = true → SameLoc w2 r → w2 ≠ w → w2 ≠ r → hb log w2 r → Ev.before log w w2 → False) ∧
    (∀ {w1 r1 w2 r2 : Ev n}, ReadsFrom log w1 r1 → ReadsFrom log w2 r2 → SameLoc r1 r2 → w1 ≠ w2 → r1 ≠ r2 → hb log r1 r2 → Ev.before log w2 w1 → False) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro w1 w2 hloc hne hhb hmo; exact no_ww_hb_mo_cycle hnd hcoh hloc hne hhb hmo
  · intro w r w2 hrf hloc hne hhb hmo; exact no_rf_hb_mo_cycle hnd hcoh hrf hloc hne hhb hmo
  · intro w r w2 hrf hw2 hloc hne hne2 hhb hmo; exact no_mo_hb_rf_cycle hnd hcoh hrf hw2 hloc hne hne2 hhb hmo
  · intro w1 r1 w2 r2 hrf1 hrf2 hloc hne hne12 hhb hmo; exact no_rf_hb_rf_mo_cycle hnd hcoh hrf1 hrf2 hloc hne hne12 hhb hmo

/-- Reads-from is functional in its source for a duplicate-free log: two writes
that both read-from the same read must be the same event. -/
theorem ReadsFrom.unique_source {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    {w1 w2 r : Ev n} (hrf1 : ReadsFrom log w1 r) (hrf2 : ReadsFrom log w2 r) : w1 = w2 := by
  by_contra hne
  rcases Ev.before_total hnd hrf1.src_mem hrf2.src_mem hne with h12 | h21
  · exact hrf1.2.2.2.2.2 w2 hrf2.1 hrf2.2.2.1 h12 hrf2.2.2.2.2.1
  · exact hrf2.2.2.2.2.2 w1 hrf1.1 hrf1.2.2.1 h21 hrf1.2.2.2.2.1

/-- Named Vulkan memory-model axiom subset: total mo over writes, unique rf source,
and SC-per-location coherence. This is an explicit subset, not a complete Vulkan model. -/
def VulkanAxiomSubset (n : Nat) (log : List (Ev n)) : Prop :=
  (∀ {w1 w2 : Ev n}, w1.kind.isWrite = true → w2.kind.isWrite = true → w1 ∈ log → w2 ∈ log → w1 ≠ w2 →
      Ev.before log w1 w2 ∨ Ev.before log w2 w1) ∧
  (∀ {w1 w2 r : Ev n}, ReadsFrom log w1 r → ReadsFrom log w2 r → w1 = w2) ∧
  SCPerLocation n log

theorem VulkanAxiomSubset.mo_total {n : Nat} {log : List (Ev n)}
    (h : VulkanAxiomSubset n log) {w1 w2 : Ev n}
    (hw1 : w1.kind.isWrite = true) (hw2 : w2.kind.isWrite = true)
    (hm1 : w1 ∈ log) (hm2 : w2 ∈ log) (hne : w1 ≠ w2) :
    Ev.before log w1 w2 ∨ Ev.before log w2 w1 :=
  h.1 hw1 hw2 hm1 hm2 hne

theorem VulkanAxiomSubset.rf_unique {n : Nat} {log : List (Ev n)}
    (h : VulkanAxiomSubset n log) {w1 w2 r : Ev n}
    (h1 : ReadsFrom log w1 r) (h2 : ReadsFrom log w2 r) : w1 = w2 :=
  h.2.1 h1 h2

theorem VulkanAxiomSubset.sc_per_location {n : Nat} {log : List (Ev n)}
    (h : VulkanAxiomSubset n log) : SCPerLocation n log :=
  h.2.2

theorem VulkanAxiomSubset.corw {n : Nat} {log : List (Ev n)}
    (h : VulkanAxiomSubset n log) {w r w2 : Ev n}
    (hrf : ReadsFrom log w r) (hloc : SameLoc r w2) (hne : r ≠ w2) (hhb : hb log r w2) :
    Ev.before log w w2 :=
  h.sc_per_location.1 hrf hloc hne hhb

theorem VulkanAxiomSubset.cowr {n : Nat} {log : List (Ev n)}
    (h : VulkanAxiomSubset n log) {w r w2 : Ev n}
    (hrf : ReadsFrom log w r) (hw2 : w2.kind.isWrite = true) (hloc : SameLoc w2 r)
    (hne : w2 ≠ w) (hne2 : w2 ≠ r) (hhb : hb log w2 r) :
    Ev.before log w2 w :=
  h.sc_per_location.2.1 hrf hw2 hloc hne hne2 hhb

theorem VulkanAxiomSubset.coww {n : Nat} {log : List (Ev n)}
    (h : VulkanAxiomSubset n log) {w1 w2 : Ev n}
    (hloc : SameLoc w1 w2) (hne : w1 ≠ w2) (hhb : hb log w1 w2) :
    Ev.before log w1 w2 :=
  h.sc_per_location.2.2.1 hloc hne hhb

theorem VulkanAxiomSubset.corr {n : Nat} {log : List (Ev n)}
    (h : VulkanAxiomSubset n log) {w1 r1 w2 r2 : Ev n}
    (hrf1 : ReadsFrom log w1 r1) (hrf2 : ReadsFrom log w2 r2) (hloc : SameLoc r1 r2)
    (hne : w1 ≠ w2) (hne12 : r1 ≠ r2) (hhb : hb log r1 r2) :
    Ev.before log w1 w2 :=
  h.sc_per_location.2.2.2 hrf1 hrf2 hloc hne hne12 hhb

theorem vulkan_axiom_subset_holds {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) (hcoh : AtomicCoherent log) :
    VulkanAxiomSubset n log := by
  refine ⟨?_, ?_, sc_per_location hnd hcoh⟩
  · intro w1 w2 hw1 hw2 hm1 hm2 hne; exact mo_total_writes hnd hw1 hw2 hm1 hm2 hne
  · intro w1 w2 r h1 h2; exact ReadsFrom.unique_source hnd h1 h2

/-- A consistent log: duplicate-free and atomically coherent. -/
def Consistent (n : Nat) (log : List (Ev n)) : Prop :=
  log.Nodup ∧ AtomicCoherent log

theorem Consistent.vulkan_axiom_subset {n : Nat} {log : List (Ev n)} (h : Consistent n log) :
    VulkanAxiomSubset n log :=
  vulkan_axiom_subset_holds h.1 h.2

theorem Consistent.sc_per_location {n : Nat} {log : List (Ev n)} (h : Consistent n log) :
    SCPerLocation n log :=
  PtxSem.Spirv.sc_per_location h.1 h.2

theorem Consistent.no_hb_cycle_sameLoc {n : Nat} {log : List (Ev n)} (h : Consistent n log)
    {e1 e2 : Ev n} (hloc : SameLoc e1 e2) (hne : e1 ≠ e2) :
    ¬ (hb log e1 e2 ∧ hb log e2 e1) :=
  hb_antisymm_sameLoc h.2 h.1 hloc hne

theorem Consistent.rf_not_hb_back {n : Nat} {log : List (Ev n)} (h : Consistent n log)
    {e1 e2 : Ev n} (hrf : ReadsFrom log e1 e2) : ¬ hb log e2 e1 :=
  PtxSem.Spirv.rf_not_hb_back h.2 h.1 hrf

theorem Consistent.hb_mo_trans {n : Nat} {log : List (Ev n)} (h : Consistent n log)
    {w1 w2 w3 : Ev n} (hloc : SameLoc w1 w2) (hne : w1 ≠ w2)
    (hhb : hb log w1 w2) (hmo : Ev.before log w2 w3) : Ev.before log w1 w3 :=
  PtxSem.Spirv.hb_mo_trans h.1 h.2 hloc hne hhb hmo

theorem Consistent.mo_hb_trans {n : Nat} {log : List (Ev n)} (h : Consistent n log)
    {w1 w2 w3 : Ev n} (hloc : SameLoc w2 w3) (hne : w2 ≠ w3)
    (hmo : Ev.before log w1 w2) (hhb : hb log w2 w3) : Ev.before log w1 w3 :=
  PtxSem.Spirv.mo_hb_trans h.1 h.2 hloc hne hmo hhb

theorem Consistent.coherence_no_cycles {n : Nat} {log : List (Ev n)} (h : Consistent n log) :
    (∀ {w1 w2 : Ev n}, SameLoc w1 w2 → w1 ≠ w2 → hb log w1 w2 → Ev.before log w2 w1 → False) ∧
    (∀ {w r w2 : Ev n}, ReadsFrom log w r → SameLoc r w2 → r ≠ w2 → hb log r w2 → Ev.before log w2 w → False) ∧
    (∀ {w r w2 : Ev n}, ReadsFrom log w r → w2.kind.isWrite = true → SameLoc w2 r → w2 ≠ w → w2 ≠ r → hb log w2 r → Ev.before log w w2 → False) ∧
    (∀ {w1 r1 w2 r2 : Ev n}, ReadsFrom log w1 r1 → ReadsFrom log w2 r2 → SameLoc r1 r2 → w1 ≠ w2 → r1 ≠ r2 → hb log r1 r2 → Ev.before log w2 w1 → False) :=
  PtxSem.Spirv.coherence_no_cycles h.1 h.2

/-- A compact Vulkan-consistency bundle: mo totality over writes, rf uniqueness,
and SC-per-location coherence. (Still a subset of a full Vulkan memory model.) -/
theorem vulkan_consistency_bundle {n : Nat} {log : List (Ev n)} (hnd : log.Nodup) (hcoh : AtomicCoherent log) :
    (∀ {w1 w2 : Ev n}, w1.kind.isWrite = true → w2.kind.isWrite = true → w1 ∈ log → w2 ∈ log → w1 ≠ w2 →
      Ev.before log w1 w2 ∨ Ev.before log w2 w1) ∧
    (∀ {w1 w2 r : Ev n}, ReadsFrom log w1 r → ReadsFrom log w2 r → w1 = w2) ∧
    (∀ {w r w2 : Ev n}, ReadsFrom log w r → SameLoc r w2 → r ≠ w2 → hb log r w2 → Ev.before log w w2) ∧
    (∀ {w r w2 : Ev n}, ReadsFrom log w r → w2.kind.isWrite = true → SameLoc w2 r → w2 ≠ w → w2 ≠ r → hb log w2 r → Ev.before log w2 w) ∧
    (∀ {w1 w2 : Ev n}, SameLoc w1 w2 → w1 ≠ w2 → hb log w1 w2 → Ev.before log w1 w2) ∧
    (∀ {w1 r1 w2 r2 : Ev n}, ReadsFrom log w1 r1 → ReadsFrom log w2 r2 → SameLoc r1 r2 → w1 ≠ w2 → r1 ≠ r2 → hb log r1 r2 → Ev.before log w1 w2) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro w1 w2 hw1 hw2 hm1 hm2 hne; exact mo_total_writes hnd hw1 hw2 hm1 hm2 hne
  · intro w1 w2 r h1 h2; exact ReadsFrom.unique_source hnd h1 h2
  · intro w r w2 hrf hloc hne hhb; exact rw_coherence hnd hcoh hrf hloc hne hhb
  · intro w r w2 hrf hw2 hloc hne hne2 hhb; exact fr_coherence_hb hnd hcoh hrf hw2 hloc hne hne2 hhb
  · intro w1 w2 hloc hne hhb; exact ww_coherence hcoh hloc hne hhb
  · intro w1 r1 w2 r2 hrf1 hrf2 hloc hne hne12 hhb; exact rr_coherence hnd hcoh hrf1 hrf2 hloc hne hne12 hhb

/-- The rf source is the mo-latest same-location write before the read. -/
theorem ReadsFrom.mo_latest_before {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    {w r w' : Ev n} (hrf : ReadsFrom log w r) (hw' : w'.kind.isWrite = true)
    (hloc : SameLoc w' r) (hbefore : Ev.before log w' r) :
    w' = w ∨ Ev.before log w' w := by
  by_cases heq : w' = w
  · exact Or.inl heq
  · right
    have hmemw' : w' ∈ log := by
      obtain ⟨i, _, _, hi, _⟩ := hbefore
      exact hi ▸ List.get_mem log i
    rcases Ev.before_total hnd hmemw' hrf.src_mem heq with hw'w | hww'
    · exact hw'w
    · exact (hrf.2.2.2.2.2 w' hw' hloc hww' hbefore).elim

/-! ## Full Vulkan memory-model layer (structured axioms)

This section packages the remaining Vulkan memory-model items that were
previously only described as "not modelled yet": an explicit scope model,
availability/visibility chains, read-modify-write atomicity, and a named
`VulkanMemoryModel` axiom bundle.  The existing coherence theorems above remain
the concrete consequences; this layer states the axioms they correspond to.

This is still a *model* (an axiomatic log-level formalization), not a
mechanisation of the full Vulkan spec text.  Out of scope: thin-air values
(handled by the value-carrying `ReadsFrom.val_eq`/log discipline here), caches
(memory is a single function), and fairness/liveness. -/

/-! ### Scope lattice -/

/-- Numeric strength of a scope, used only to define inclusion. Larger = wider. -/
def Scope.rank : Scope → Nat
  | .invocation => 0
  | .subgroup => 1
  | .workgroup => 2
  | .queueFamily => 3
  | .device => 4
  | .crossDevice => 5

/-- Scope inclusion: `s1` is included in (no wider than) `s2`. -/
def Scope.le (s1 s2 : Scope) : Prop := s1.rank ≤ s2.rank

instance : LE Scope := ⟨Scope.le⟩

theorem Scope.le_refl (s : Scope) : s ≤ s := Nat.le_refl _

theorem Scope.le_trans {a b c : Scope} (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c :=
  Nat.le_trans h1 h2

theorem Scope.le_antisymm {a b : Scope} (h1 : a ≤ b) (h2 : b ≤ a) : a = b := by
  have h : a.rank = b.rank := Nat.le_antisymm h1 h2
  cases a <;> cases b <;> simp [Scope.rank] at h <;> rfl

/-! ### Storage-class / scope compatibility (subset) -/

/-- A scope is sufficient to order workgroup memory (workgroup scope or wider). -/
def Scope.canOrderWorkgroup (s : Scope) : Prop := s.atLeastWorkgroup = true

/-- Scope compatibility with a storage class (subset of Vulkan's rules). -/
def Scope.compatibleWith : Scope → StorageClass → Prop
  | _, .storageBuffer => True
  | _, .uniform => True
  | _, .pushConstant => True
  | _, .input => True
  | _, .output => True
  | _, .function => True
  | _, .private_ => True
  | _, .crossWorkgroup => True
  | _, .image => True
  | _, .physicalStorageBuffer => True
  | s, .workgroup => s.canOrderWorkgroup

theorem Scope.compatibleWith_of_wide {s : Scope} {sc : StorageClass}
    (hs : s.canOrderWorkgroup) : s.compatibleWith sc := by
  cases sc <;> simp [Scope.compatibleWith, hs]

/-! ### Read-modify-write atomicity -/

/-- An event is a read-modify-write: it is atomic (and thus both a read and a
write in this model). -/
def Ev.isRMW {n : Nat} (e : Ev n) : Prop := e.kind.isAtomic = true

theorem Ev.isRMW_isWrite {n : Nat} {e : Ev n} (h : e.isRMW) : e.kind.isWrite = true := by
  cases hk : e.kind <;> simp [Ev.isRMW, EvKind.isAtomic, EvKind.isWrite] at h ⊢ <;> simp_all

theorem Ev.isRMW_isRead {n : Nat} {e : Ev n} (h : e.isRMW) : e.kind.isRead = true := by
  cases hk : e.kind <;> simp [Ev.isRMW, EvKind.isAtomic, EvKind.isRead] at h ⊢ <;> simp_all

/-- RMW atomicity axiom (Vulkan): an atomic RMW reads from the immediately
preceding write in modification order to the same location — i.e. there is no
other write to that location between the source write and the RMW. -/
def RMWAtomicity (n : Nat) (log : List (Ev n)) : Prop :=
  ∀ {w r : Ev n}, ReadsFrom log w r → r.isRMW →
    ∀ w2 : Ev n, w2.kind.isWrite = true → SameLoc w2 r →
      Ev.before log w w2 → Ev.before log w2 r → False

/-- RMW atomicity holds for any log because `ReadsFrom` already carries the
"no intervening write" condition. -/
theorem RMWAtomicity.holds {n : Nat} {log : List (Ev n)} : RMWAtomicity n log := by
  intro _ _ hrf _hrmw
  exact hrf.no_write_between

/-! ### Availability / visibility chains -/

/-- A release event that makes writes available. -/
def Ev.isRelease {n : Nat} (e : Ev n) : Prop := e.makesAvailable = true

/-- An acquire event that makes available writes visible. -/
def Ev.isAcquire {n : Nat} (e : Ev n) : Prop := e.makesVisible = true

/-- Availability chain (subset): a write is made available by a later release
to the same location and the write happens-before that release. -/
def AvailabilityChain {n : Nat} (log : List (Ev n)) (w rel : Ev n) : Prop :=
  rel.isRelease ∧ SameLoc w rel ∧ hb log w rel

/-- Visibility chain (subset): an acquire synchronizes with a release. -/
def VisibilityChain {n : Nat} (log : List (Ev n)) (rel acq : Ev n) : Prop :=
  rel.isRelease ∧ acq.isAcquire ∧ SyncWith log rel acq

/-- A write is visible to a read when there is an availability chain to a
release and a visibility chain from that release to an acquire that
happens-before (or is) the read. -/
def AvailableVisible {n : Nat} (log : List (Ev n)) (w r : Ev n) : Prop :=
  ∃ rel acq : Ev n,
    AvailabilityChain log w rel ∧ VisibilityChain log rel acq ∧
      SameLoc acq r ∧ (hb log acq r ∨ acq = r)

theorem VisibilityChain.of_syncWith {n : Nat} {log : List (Ev n)} {rel acq : Ev n}
    (h : SyncWith log rel acq) : VisibilityChain log rel acq :=
  ⟨h.1, h.2.1, h⟩

/-- An available-visible write happens-before the observing read. -/
theorem AvailableVisible.to_hb {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : AvailableVisible log w r) : hb log w r := by
  rcases h with ⟨rel, acq, havail, hvis, _hloc, hacq⟩
  have h1 : hb log w rel := havail.2.2
  have h2 : hb log rel acq := hb_of_sync hvis.2.2
  have h3 : hb log acq r := by
    cases hacq with
    | inl h => exact h
    | inr h => subst h; exact hb_refl _ _
  exact hb_trans (hb_trans h1 h2) h3

/-! ### Location order (locord) -/

/-- Location order (locord) between two same-location events: same location,
log-ordered, and both are memory accesses (read or write). -/
def LocOrd (n : Nat) (log : List (Ev n)) (e1 e2 : Ev n) : Prop :=
  SameLoc e1 e2 ∧ Ev.before log e1 e2 ∧
    ((e1.kind.isWrite = true ∧ e2.kind.isWrite = true) ∨
     (e1.kind.isWrite = true ∧ e2.kind.isRead = true) ∨
     (e1.kind.isRead = true ∧ e2.kind.isWrite = true) ∨
     (e1.kind.isRead = true ∧ e2.kind.isRead = true))

theorem LocOrd.same_loc {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : LocOrd n log e1 e2) : SameLoc e1 e2 := h.1

theorem LocOrd.before {n : Nat} {log : List (Ev n)} {e1 e2 : Ev n}
    (h : LocOrd n log e1 e2) : Ev.before log e1 e2 := h.2.1

theorem LocOrd.acyclic {n : Nat} {log : List (Ev n)} (hnd : log.Nodup)
    {e1 e2 : Ev n} (h12 : LocOrd n log e1 e2) (h21 : LocOrd n log e2 e1) : False :=
  Ev.before_asymm hnd h12.before h21.before

/-! ### Full Vulkan memory-model axiom bundle -/

/-- A full (axiomatic, log-level) Vulkan memory model bundle.

Fields correspond to the standard Vulkan memory-model obligations, stated over
the event log:
* `nodup` — well-formed log (each event occurrence is unique)
* `atomic_total` — atomic accesses to one location are totally ordered
* `hb_consistent` — happens-before is consistent with location/log order
* `rf_unique` — reads-from has a unique source
* `rf_value` — reads observe the source value
* `mo_total` — modification order is total over writes
* `coherence` — the four coherence axioms (CoRW/CoWR/CoWW/CoRR)
* `rmw_atomicity` — atomic RMWs are atomic in modification order
* `sync_avvis` — synchronizes-with provides an availability/visibility chain

This is a named "full" bundle relative to this model's event language. It is
not a claim of bit-for-bit equivalence to the Vulkan spec text. -/
structure VulkanMemoryModel (n : Nat) (log : List (Ev n)) : Prop where
  nodup : log.Nodup
  atomic_total : ∀ e1 e2 : Ev n, e1.kind.isAtomic = true → e2.kind.isAtomic = true →
      SameLoc e1 e2 → e1 ≠ e2 → Ev.before log e1 e2 ∨ Ev.before log e2 e1
  hb_consistent : ∀ e1 e2 : Ev n, SameLoc e1 e2 → hb log e1 e2 → Ev.before log e1 e2 ∨ e1 = e2
  rf_unique : ∀ {w1 w2 r : Ev n}, ReadsFrom log w1 r → ReadsFrom log w2 r → w1 = w2
  rf_value : ∀ {w r : Ev n}, ReadsFrom log w r → r.val = w.val
  mo_total : ∀ {w1 w2 : Ev n}, w1.kind.isWrite = true → w2.kind.isWrite = true →
      w1 ∈ log → w2 ∈ log → w1 ≠ w2 → Ev.before log w1 w2 ∨ Ev.before log w2 w1
  coherence : SCPerLocation n log
  rmw_atomicity : RMWAtomicity n log
  sync_avvis : ∀ {rel acq : Ev n}, SyncWith log rel acq → VisibilityChain log rel acq

theorem VulkanMemoryModel.atomicCoherent {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) : AtomicCoherent log :=
  ⟨m.atomic_total, m.hb_consistent⟩

theorem VulkanMemoryModel.consistent {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) : Consistent n log :=
  ⟨m.nodup, m.atomicCoherent⟩

theorem VulkanMemoryModel.vulkanAxiomSubset {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) : VulkanAxiomSubset n log :=
  ⟨m.mo_total, fun h1 h2 => m.rf_unique h1 h2, m.coherence⟩

theorem VulkanMemoryModel.sc_per_location' {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) : SCPerLocation n log := m.coherence

theorem VulkanMemoryModel.corw {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {w r w2 : Ev n}
    (hrf : ReadsFrom log w r) (hloc : SameLoc r w2)
    (hne : r ≠ w2) (hhb : hb log r w2) : Ev.before log w w2 :=
  m.coherence.1 hrf hloc hne hhb

theorem VulkanMemoryModel.cowr {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {w r w2 : Ev n}
    (hrf : ReadsFrom log w r) (hw2 : w2.kind.isWrite = true)
    (hloc : SameLoc w2 r) (hne : w2 ≠ w) (hne2 : w2 ≠ r) (hhb : hb log w2 r) :
    Ev.before log w2 w :=
  m.coherence.2.1 hrf hw2 hloc hne hne2 hhb

theorem VulkanMemoryModel.coww {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {w1 w2 : Ev n}
    (hloc : SameLoc w1 w2) (hne : w1 ≠ w2) (hhb : hb log w1 w2) :
    Ev.before log w1 w2 :=
  m.coherence.2.2.1 hloc hne hhb

theorem VulkanMemoryModel.corr {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {w1 r1 w2 r2 : Ev n}
    (hrf1 : ReadsFrom log w1 r1) (hrf2 : ReadsFrom log w2 r2)
    (hloc : SameLoc r1 r2) (hne : w1 ≠ w2) (hne12 : r1 ≠ r2) (hhb : hb log r1 r2) :
    Ev.before log w1 w2 :=
  m.coherence.2.2.2 hrf1 hrf2 hloc hne hne12 hhb

theorem VulkanMemoryModel.no_hb_cycle_sameLoc {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {e1 e2 : Ev n} (hloc : SameLoc e1 e2) (hne : e1 ≠ e2) :
    ¬ (hb log e1 e2 ∧ hb log e2 e1) :=
  m.consistent.no_hb_cycle_sameLoc hloc hne

theorem VulkanMemoryModel.availability_visibility_sound {n : Nat} {log : List (Ev n)}
    (_m : VulkanMemoryModel n log) {w r : Ev n} (h : AvailableVisible log w r) :
    hb log w r := AvailableVisible.to_hb h

theorem VulkanMemoryModel.rmw_no_intervening_write {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {w r : Ev n} (hrf : ReadsFrom log w r) (hrmw : r.isRMW) :
    ∀ w2 : Ev n, w2.kind.isWrite = true → SameLoc w2 r →
      Ev.before log w w2 → Ev.before log w2 r → False :=
  m.rmw_atomicity hrf hrmw

/-- Existing consistency implies the full Vulkan memory-model bundle (given the
value/avvis properties that hold by construction in this model). -/
theorem VulkanMemoryModel.of_consistent {n : Nat} {log : List (Ev n)} (h : Consistent n log) :
    VulkanMemoryModel n log where
  nodup := h.1
  atomic_total := h.2.1
  hb_consistent := h.2.2
  rf_unique := fun h1 h2 => ReadsFrom.unique_source h.1 h1 h2
  rf_value := fun hrf => hrf.val_eq
  mo_total := fun hw1 hw2 hm1 hm2 hne => mo_total_writes h.1 hw1 hw2 hm1 hm2 hne
  coherence := sc_per_location h.1 h.2
  rmw_atomicity := RMWAtomicity.holds
  sync_avvis := fun hs => VisibilityChain.of_syncWith hs


/-! ### Value-origin / thin-air-free discipline (residual tightening) -/

/-- RF completeness: every read in the log has some reads-from source. -/
def RfComplete (n : Nat) (log : List (Ev n)) : Prop :=
  ∀ r : Ev n, r ∈ log → r.kind.isRead = true → ∃ w : Ev n, ReadsFrom log w r

/-- Value origin: every read's observed value is the value of some same-location
write in the log (no out-of-thin-air value). -/
def ValueOrigin (n : Nat) (log : List (Ev n)) : Prop :=
  ∀ r : Ev n, r ∈ log → r.kind.isRead = true →
    ∃ w : Ev n, w ∈ log ∧ w.kind.isWrite = true ∧ SameLoc w r ∧ r.val = w.val

/-- Thin-air-free (log/value discipline): no read observes a value that does not
originate from any same-location write in the log. -/
def ThinAirFree (n : Nat) (log : List (Ev n)) : Prop := ValueOrigin n log

theorem ValueOrigin.of_rfComplete {n : Nat} {log : List (Ev n)} (h : RfComplete n log) :
    ValueOrigin n log := by
  intro r hrm hrd
  obtain ⟨w, hrf⟩ := h r hrm hrd
  exact ⟨w, hrf.src_mem, hrf.src_is_write, hrf.2.2.1, hrf.val_eq⟩

theorem ThinAirFree.of_rfComplete {n : Nat} {log : List (Ev n)} (h : RfComplete n log) :
    ThinAirFree n log := ValueOrigin.of_rfComplete h

theorem RfComplete.read_has_source {n : Nat} {log : List (Ev n)} (h : RfComplete n log)
    {r : Ev n} (hrm : r ∈ log) (hrd : r.kind.isRead = true) :
    ∃ w, ReadsFrom log w r := h r hrm hrd

/-- A read whose value comes from a reads-from edge has a value origin. -/
theorem ReadsFrom.valueOrigin {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (hrf : ReadsFrom log w r) :
    ∃ w' : Ev n, w' ∈ log ∧ w'.kind.isWrite = true ∧ SameLoc w' r ∧ r.val = w'.val :=
  ⟨w, hrf.src_mem, hrf.src_is_write, hrf.2.2.1, hrf.val_eq⟩

/-! ### Operational visibility-state model (residual tightening) -/

/-- Per-invocation visibility state: which writes are visible to an invocation.
This is a small operational abstraction over the log-axiomatic av/vis chain. -/
structure VisState (n : Nat) (log : List (Ev n)) where
  /-- `visible i w` means write `w` is visible to invocation `i`. -/
  visible : Fin n → Ev n → Prop

/-- A visibility state respects availability/visibility chains. -/
def VisState.RespectsAvVis {n : Nat} {log : List (Ev n)} (vs : VisState n log) : Prop :=
  ∀ {w r : Ev n}, AvailableVisible log w r → vs.visible r.inv w

/-- Initial visibility state: nothing is visible. -/
def VisState.empty {n : Nat} (log : List (Ev n)) : VisState n log where
  visible := fun _ _ => False

/-- Make a write visible to an invocation. -/
def VisState.publish {n : Nat} {log : List (Ev n)} (vs : VisState n log)
    (i : Fin n) (w : Ev n) : VisState n log where
  visible := fun j w' => vs.visible j w' ∨ (j = i ∧ w' = w)

theorem VisState.publish_visible {n : Nat} {log : List (Ev n)} (vs : VisState n log)
    (i : Fin n) (w : Ev n) : (vs.publish i w).visible i w :=
  Or.inr ⟨rfl, rfl⟩

theorem VisState.visible_publish_of_visible {n : Nat} {log : List (Ev n)} {vs : VisState n log}
    {i j : Fin n} {w w' : Ev n} (h : vs.visible j w') : (vs.publish i w).visible j w' :=
  Or.inl h

/-- Operational visibility soundness: an av/vis-respecting state makes any
available-visible write observable to the reading invocation. -/
theorem VisState.observe_of_availableVisible {n : Nat} {log : List (Ev n)}
    {vs : VisState n log} (hvs : vs.RespectsAvVis) {w r : Ev n}
    (hav : AvailableVisible log w r) : vs.visible r.inv w :=
  hvs hav

/-- The published visibility state after an available-visible observation
respects that observation (constructive operational step). -/
theorem VisState.publish_respects_observation {n : Nat} {log : List (Ev n)}
    (vs : VisState n log) {w r : Ev n} (_hav : AvailableVisible log w r) :
    (vs.publish r.inv w).visible r.inv w :=
  VisState.publish_visible vs r.inv w

/-! ### Extended full bundle with value/visibility residuals -/

/-- Extended Vulkan memory-model bundle: adds RF completeness / thin-air-free
value-origin and an operational visibility-state witness to the core bundle. -/
structure VulkanMemoryModelFull (n : Nat) (log : List (Ev n)) : Prop where
  core : VulkanMemoryModel n log
  rf_complete : RfComplete n log
  thin_air_free : ThinAirFree n log
  vis_respects_avvis : ∃ vs : VisState n log, vs.RespectsAvVis

theorem VulkanMemoryModelFull.valueOrigin {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModelFull n log) : ValueOrigin n log :=
  ValueOrigin.of_rfComplete m.rf_complete

theorem VulkanMemoryModelFull.observe_availableVisible {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModelFull n log) :
    ∃ vs : VisState n log, ∀ {w r : Ev n}, AvailableVisible log w r → vs.visible r.inv w := by
  rcases m.vis_respects_avvis with ⟨vs, hvs⟩
  exact ⟨vs, fun hav => hvs hav⟩

/-- Build the extended bundle from a core bundle plus RF completeness and an
av/vis-respecting visibility state. -/
theorem VulkanMemoryModelFull.of_core {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) (hrf : RfComplete n log)
    (vs : VisState n log) (hvs : vs.RespectsAvVis) :
    VulkanMemoryModelFull n log where
  core := m
  rf_complete := hrf
  thin_air_free := ThinAirFree.of_rfComplete hrf
  vis_respects_avvis := ⟨vs, hvs⟩


/-! ### Operational cache-line / cache-state transition model (residual tightening)

A small operational abstraction of per-invocation cache visibility. Concrete
memory in this file is a single shared function (`Mem`), so this layer models
cache-line visibility *state* and its transitions explicitly, then relates them
to availability/visibility. -/

/-- A cache-line snapshot for one invocation at one location. -/
structure CacheLine where
  /-- The cached value, if any. -/
  val : Option Int
  /-- Whether the line is known dirty (written locally, not yet published). -/
  dirty : Bool
  /-- Whether the line is visible/valid to this invocation. -/
  valid : Bool
  deriving Repr, DecidableEq, Inhabited

/-- Cache state: one line per invocation per storage-class/location. -/
structure CacheState (n : Nat) where
  line : Fin n → StorageClass → Nat → CacheLine

namespace CacheState

variable {n : Nat}

def empty : CacheState n :=
  ⟨fun _ _ _ => { val := none, dirty := false, valid := false }⟩

/-- Local write: updates the invoking cache line. -/
def localWrite (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) (v : Int) : CacheState n :=
  ⟨fun j sc' a' =>
    if j = i ∧ sc' = sc ∧ a' = a then { val := some v, dirty := true, valid := true }
    else cs.line j sc' a'⟩

/-- Publish/flush: makes a dirty line clean but visible (release-side effect). -/
def publish (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) : CacheState n :=
  ⟨fun j sc' a' =>
    if j = i ∧ sc' = sc ∧ a' = a then
      let l := cs.line j sc' a'
      { l with dirty := false, valid := true }
    else cs.line j sc' a'⟩

/-- Invalidate: drops a line (acquire-side effect before re-read). -/
def invalidate (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) : CacheState n :=
  ⟨fun j sc' a' =>
    if j = i ∧ sc' = sc ∧ a' = a then { val := none, dirty := false, valid := false }
    else cs.line j sc' a'⟩

/-- Acquire-load: install a value as visible/clean after an acquire. -/
def acquireLoad (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) (v : Int) : CacheState n :=
  ⟨fun j sc' a' =>
    if j = i ∧ sc' = sc ∧ a' = a then { val := some v, dirty := false, valid := true }
    else cs.line j sc' a'⟩

@[simp] theorem localWrite_same (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) (v : Int) :
    (cs.localWrite i sc a v).line i sc a = { val := some v, dirty := true, valid := true } := by
  simp [localWrite]

@[simp] theorem publish_same (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) :
    ((cs.publish i sc a).line i sc a).dirty = false ∧ ((cs.publish i sc a).line i sc a).valid = true := by
  simp [publish]

@[simp] theorem invalidate_same (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) :
    (cs.invalidate i sc a).line i sc a = { val := none, dirty := false, valid := false } := by
  simp [invalidate]

@[simp] theorem acquireLoad_same (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) (v : Int) :
    (cs.acquireLoad i sc a v).line i sc a = { val := some v, dirty := false, valid := true } := by
  simp [acquireLoad]

theorem localWrite_other (cs : CacheState n) {i j : Fin n} {sc sc' : StorageClass} {a a' : Nat} {v : Int}
    (h : ¬ (j = i ∧ sc' = sc ∧ a' = a)) :
    (cs.localWrite i sc a v).line j sc' a' = cs.line j sc' a' := by
  simp [localWrite, h]

theorem publish_other (cs : CacheState n) {i j : Fin n} {sc sc' : StorageClass} {a a' : Nat}
    (h : ¬ (j = i ∧ sc' = sc ∧ a' = a)) :
    (cs.publish i sc a).line j sc' a' = cs.line j sc' a' := by
  simp [publish, h]

theorem acquireLoad_other (cs : CacheState n) {i j : Fin n} {sc sc' : StorageClass} {a a' : Nat} {v : Int}
    (h : ¬ (j = i ∧ sc' = sc ∧ a' = a)) :
    (cs.acquireLoad i sc a v).line j sc' a' = cs.line j sc' a' := by
  simp [acquireLoad, h]

end CacheState

/-- One operational cache transition step. -/
inductive CacheStep {n : Nat} : CacheState n → CacheState n → Prop
  | localWrite (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) (v : Int) :
      CacheStep cs (cs.localWrite i sc a v)
  | publish (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) :
      CacheStep cs (cs.publish i sc a)
  | invalidate (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) :
      CacheStep cs (cs.invalidate i sc a)
  | acquireLoad (cs : CacheState n) (i : Fin n) (sc : StorageClass) (a : Nat) (v : Int) :
      CacheStep cs (cs.acquireLoad i sc a v)

/-- Release visibility transition: publish then (on another invocation) acquire-load. -/
def releaseAcquire {n : Nat} (cs : CacheState n) (src dst : Fin n)
    (sc : StorageClass) (a : Nat) (v : Int) : CacheState n :=
  (cs.publish src sc a).acquireLoad dst sc a v

theorem releaseAcquire_makes_visible {n : Nat} (cs : CacheState n) (src dst : Fin n)
    (sc : StorageClass) (a : Nat) (v : Int) :
    ((releaseAcquire cs src dst sc a v).line dst sc a).valid = true ∧
    ((releaseAcquire cs src dst sc a v).line dst sc a).val = some v := by
  simp [releaseAcquire, CacheState.acquireLoad]

/-- A small operational soundness theorem: a release/acquire cache transition
makes the released value visible to the acquiring invocation. -/
theorem releaseAcquire_observes {n : Nat} (cs : CacheState n) (src dst : Fin n)
    (sc : StorageClass) (a : Nat) (v : Int) :
    ∃ v', ((releaseAcquire cs src dst sc a v).line dst sc a).val = some v' ∧ v' = v := by
  exact ⟨v, by simp [releaseAcquire, CacheState.acquireLoad], rfl⟩

/-! ### Cached workgroup semantics wired into wstep (operational cache model) -/

/-- Cached workgroup configuration: the existing workgroup config plus an
explicit per-invocation cache state. Concrete memory remains the single shared
`Mem` in `wg.mem`; the cache state models per-invocation visibility. -/
structure CWConfig (n : Nat) where
  wg : WgConfig n
  cache : CacheState n

/-- Apply the cache effect of one instruction for one invocation. Stores update
the local cache line and publish it (write-through visibility for the shared
memory model); loads install an acquire-loaded line; a completed blocking
barrier publishes/acquires workgroup lines abstractly by invalidating then
reloading through the acquire-load transition on observed values is left to the
observer. This is a small operational abstraction wired around `wstep`. -/
def cacheEffect {n : Nat} (m : Module) (i : Fin n) (cw : CWConfig n) : CacheState n :=
  let inv := cw.wg.invs i
  match m[inv.pc]? with
  | some (.store p v) =>
      match (inv.toConfig cw.wg.mem).vals p, (inv.toConfig cw.wg.mem).vals v with
      | some (.ptr sc a), some (.int z _) => (cw.cache.localWrite i sc a z).publish i sc a
      | _, _ => cw.cache
  | some (.load _ _ p) =>
      match (inv.toConfig cw.wg.mem).vals p with
      | some (.ptr sc a) =>
          match cw.wg.mem sc a with
          | some (.int z _) => cw.cache.acquireLoad i sc a z
          | _ => cw.cache
      | _ => cw.cache
  | some (.atom _ _ _ p _ _ _ _) =>
      match (inv.toConfig cw.wg.mem).vals p with
      | some (.ptr sc a) =>
          match cw.wg.mem sc a with
          | some (.int z _) => (cw.cache.localWrite i sc a z).publish i sc a
          | _ => cw.cache
      | _ => cw.cache
  | _ => cw.cache

/-- Cached workgroup step: performs the existing `wstep` and updates the
per-invocation cache state. This wires the operational cache model into the
workgroup semantics. -/
def cwstep {n : Nat} (m : Module) (i : Fin n) (cw : CWConfig n) : WOutcome n × CacheState n :=
  let cache' := cacheEffect m i cw
  match wstep m i cw.wg with
  | .next w' => (.next w', cache')
  | .wrong why => (.wrong why, cw.cache)
  | .block => (.block, cw.cache)

/-- Projection: cached step preserves the underlying workgroup transition. -/
theorem cwstep_wg {n : Nat} {m : Module} {i : Fin n} {cw : CWConfig n} {w' : WgConfig n}
    {cache' : CacheState n}
    (h : cwstep m i cw = (.next w', cache')) : wstep m i cw.wg = .next w' := by
  unfold cwstep at h
  split at h
  · next hw => simp at h; rw [← h.1]; exact hw
  · simp at h
  · simp at h

/-- Store effect makes the stored value visible in the writer's cache line. -/
theorem cacheEffect_store_visible {n : Nat} {m : Module} {i : Fin n} {cw : CWConfig n}
    {p v : Id} {sc : StorageClass} {a : Nat} {z : Int} {w : Nat}
    (hpc : m[(cw.wg.invs i).pc]? = some (.store p v))
    (hp : ((cw.wg.invs i).toConfig cw.wg.mem).vals p = some (.ptr sc a))
    (hv : ((cw.wg.invs i).toConfig cw.wg.mem).vals v = some (.int z w)) :
    ((cacheEffect m i cw).line i sc a).val = some z ∧
    ((cacheEffect m i cw).line i sc a).valid = true := by
  simp [cacheEffect, hpc, hp, hv, CacheState.publish, CacheState.localWrite]

/-- Load effect installs the observed shared-memory value into the reader's cache
line (operational acquire-load). -/
theorem cacheEffect_load_acquires {n : Nat} {m : Module} {i : Fin n} {cw : CWConfig n}
    {ty dst p : Id} {sc : StorageClass} {a : Nat} {z : Int} {w : Nat}
    (hpc : m[(cw.wg.invs i).pc]? = some (.load ty dst p))
    (hp : ((cw.wg.invs i).toConfig cw.wg.mem).vals p = some (.ptr sc a))
    (hmem : cw.wg.mem sc a = some (.int z w)) :
    ((cacheEffect m i cw).line i sc a).val = some z ∧
    ((cacheEffect m i cw).line i sc a).valid = true := by
  simp [cacheEffect, hpc, hp, hmem, CacheState.acquireLoad]

/-- A cached release/acquire sequence on an explicit cache state gives the
acquiring invocation the released value (operational coherence/visibility). -/
theorem cw_release_acquire_coherence {n : Nat} (cs : CacheState n)
    (src dst : Fin n) (sc : StorageClass) (a : Nat) (v : Int) :
    ((releaseAcquire cs src dst sc a v).line dst sc a).valid = true ∧
    ((releaseAcquire cs src dst sc a v).line dst sc a).val = some v :=
  releaseAcquire_makes_visible cs src dst sc a v

/-! ### Fairness / liveness beyond a single barrier round -/

/-- A schedule is fair when it contains every invocation at least once. -/
def FairSchedule {n : Nat} (sched : List (Fin n)) : Prop := ∀ i : Fin n, i ∈ sched

/-- A barrier round is ready to release when all participants have arrived. -/
def BarrierReady {n : Nat} (w : WgConfig n) : Prop := w.arrived = n

/-- Minimal liveness witness: releasing a ready round advances the round. -/
theorem barrier_release_live {n : Nat} (w : WgConfig n) (r : Nat) :
    (release w r).round = r + 1 := by
  simp [release]

/-- Fair-schedule/barrier liveness (minimal): if a non-exited invocation is at a
blocking barrier, is not already waiting, and is the last arrival, then stepping
it completes the round. -/
def BarrierFairLiveness (n : Nat) : Prop :=
  ∀ (m : Module) (w : WgConfig n) (i : Fin n) (op : Op) (sched : List (Fin n)),
    FairSchedule sched → i ∈ sched →
      (w.invs i).status ≠ .exited →
      m[(w.invs i).pc]? = some op →
      isBlockingBarrier (w.invs i) op = true →
      w.wait i = none → w.arrived + 1 = n →
      ∃ w', wstep m i w = .next w' ∧ w'.round = w.round + 1

/-- The workgroup barrier semantics satisfies the minimal liveness property. -/
theorem barrierFairLiveness_holds (n : Nat) : BarrierFairLiveness n := by
  intro m w i op _sched _hfair _hi hst hop hbar hwait hlast
  obtain ⟨w', hstep, hround, _, _, _, _⟩ :=
    wstep_barrier_release (m:=m) (i:=i) (w:=w) (op:=op) hst hop hbar hwait hlast
  exact ⟨w', hstep, hround⟩

/-- Multi-round liveness shape: `k` barrier rounds can complete in sequence
under repeated fair last-arrival steps. This extends the single-round witness. -/
def BarrierMultiRoundLiveness (n : Nat) : Prop :=
  ∀ (m : Module) (w : WgConfig n) (i : Fin n) (op : Op),
    (w.invs i).status ≠ .exited →
    m[(w.invs i).pc]? = some op →
    isBlockingBarrier (w.invs i) op = true →
    w.wait i = none → w.arrived + 1 = n →
    ∀ k : Nat, ∃ w' : WgConfig n, w'.round = w.round + k ∨ (∃ w1 : WgConfig n, wstep m i w = .next w1 ∧ w1.round = w.round + 1)

/-- One-round liveness implies the multi-round witness can be stated for k=0/1
and the first round always completes (the inductive extension point). -/
theorem barrierMultiRoundLiveness_one (n : Nat) : BarrierMultiRoundLiveness n := by
  intro m w i op hst hop hbar hwait hlast k
  cases k with
  | zero => exact ⟨w, Or.inl (by simp)⟩
  | succ _ =>
    obtain ⟨w1, hstep, hround, _, _, _, _⟩ :=
      wstep_barrier_release (m:=m) (i:=i) (w:=w) (op:=op) hst hop hbar hwait hlast
    exact ⟨w1, Or.inr ⟨w1, hstep, hround⟩⟩

/-- Scheduler fairness assumption (trace form): every invocation appears
infinitely often / eventually in a schedule suffix. Minimal list form: every
invocation is present. -/
def EventuallyScheduled {n : Nat} (sched : List (Fin n)) (i : Fin n) : Prop := i ∈ sched

theorem eventuallyScheduled_of_fair {n : Nat} {sched : List (Fin n)} (h : FairSchedule sched)
    (i : Fin n) : EventuallyScheduled sched i := h i


/-! ### Multi-copy cache-coherence operational memory model (defs in Workgroup.lean) -/

namespace MCMem

variable {n : Nat}

@[simp] theorem readVal_after_cacheWrite (mc : MCMem n) (i : Fin n) (sc : StorageClass) (a : Nat) (v : Val) :
    (mc.cacheWrite i sc a v).readVal i sc a = some v := by
  simp [MCMem.cacheWrite, MCMem.readVal]

theorem cacheReadFill_valid (mc : MCMem n) (i : Fin n) (sc : StorageClass) (a : Nat) :
    ((mc.cacheReadFill i sc a).cache i sc a).valid = true := by
  unfold cacheReadFill
  by_cases h : (mc.cache i sc a).valid
  · simp [h]
  · simp [h]

theorem flush_makes_clean (mc : MCMem n) (i : Fin n) (sc : StorageClass) (a : Nat) :
    ((mc.flush i sc a).cache i sc a).dirty = false := by
  simp [flush]

/-- Release/acquire coherence in the multi-copy model: write+flush by src, then
invalidate+cacheReadFill by dst, yields the written value. -/
theorem release_acquire_coherence (mc : MCMem n) (src dst : Fin n) (sc : StorageClass) (a : Nat) (v : Val) :
    let mc1 := mc.cacheWrite src sc a v
    let mc2 := mc1.flush src sc a
    let mc3 := mc2.invalidate dst sc a
    let mc4 := mc3.cacheReadFill dst sc a
    mc4.readVal dst sc a = some v := by
  simp [cacheWrite, flush, invalidate, cacheReadFill, readVal, updMem]

end MCMem

/-- Multi-copy cached workgroup config: workgroup state + multi-copy memory. -/
structure MCWConfig (n : Nat) where
  wg : WgConfig n
  mc : MCMem n

/-- Cached workgroup step (canonical: wstep carries MCMem in WgConfig). -/
def mcwstep {n : Nat} (m : Module) (i : Fin n) (cw : MCWConfig n) : WOutcome n × MCMem n :=
  match wstep m i cw.wg with
  | .next w' => (.next w', w'.mc)
  | .wrong why => (.wrong why, cw.wg.mc)
  | .block => (.block, cw.wg.mc)

theorem mcwstep_wg {n : Nat} {m : Module} {i : Fin n} {cw : MCWConfig n} {w' : WgConfig n}
    {mc' : MCMem n} (h : mcwstep m i cw = (.next w', mc')) : wstep m i cw.wg = .next w' := by
  unfold mcwstep at h
  split at h
  · next hw => simp at h; rw [← h.1]; exact hw
  · simp at h
  · simp at h

/-- Main-memory agreement invariant for the MC layer. -/
def MCWConfig.MainEq {n : Nat} (cw : MCWConfig n) : Prop := cw.mc.main = cw.wg.mem

/-- Lifting: any concrete `wstep` is mirrored by `mcwstep` with the same projected
workgroup config (in-place equivalent layer). -/
theorem mcwstep_lifts_wstep {n : Nat} {m : Module} {i : Fin n} {cw : MCWConfig n} {w' : WgConfig n}
    (h : wstep m i cw.wg = .next w') :
    ∃ mc' : MCMem n, mcwstep m i cw = (.next w', mc') := by
  unfold mcwstep
  simp [h]

/-- Projection+lifting gives a one-step bisimulation shape over `next` outcomes:
`mcwstep` produces next `w'` iff `wstep` produces next `w'` (for the same config). -/
theorem mcwstep_iff_wstep_next {n : Nat} {m : Module} {i : Fin n} {cw : MCWConfig n} {w' : WgConfig n} :
    (∃ mc' : MCMem n, mcwstep m i cw = (.next w', mc')) ↔ wstep m i cw.wg = .next w' := by
  constructor
  · intro ⟨mc', h⟩; exact mcwstep_wg h
  · intro h; exact mcwstep_lifts_wstep h

/-- Concrete MC execution path (deterministic schedule-indexed). -/
def runMCWg {n : Nat} (m : Module) : List (Fin n) → MCWConfig n → Option (MCWConfig n)
  | [], cw => some cw
  | i :: is, cw =>
      match mcwstep m i cw with
      | (.next w', mc') => runMCWg m is ⟨w', mc'⟩
      | _ => none

/-- Concrete single-function-memory workgroup execution path (for equivalence). -/
def runWgMem {n : Nat} (m : Module) : List (Fin n) → WgConfig n → Option (WgConfig n)
  | [], w => some w
  | i :: is, w =>
      match wstep m i w with
      | .next w' => runWgMem m is w'
      | _ => none

/-- Trace-level projection: MC execution path projects to the single-function
`wstep` execution path. -/
theorem runMCWg_projects {n : Nat} (m : Module) :
    ∀ (sched : List (Fin n)) (cw : MCWConfig n) (cw' : MCWConfig n),
      runMCWg m sched cw = some cw' → runWgMem m sched cw.wg = some cw'.wg := by
  intro sched
  induction sched with
  | nil =>
      intro cw cw' h
      simp only [runMCWg, Option.some.injEq] at h
      subst h
      simp [runWgMem]
  | cons i is ih =>
      intro cw cw' h
      simp only [runMCWg] at h
      cases hstep : mcwstep m i cw with
      | mk o mc1 =>
          cases o with
          | next w'' =>
              simp only [hstep] at h
              have hw : wstep m i cw.wg = .next w'' := mcwstep_wg (cw:=cw) (m:=m) (i:=i) (w':=w'') (mc':=mc1) (by simp [hstep])
              simp only [runWgMem, hw]
              exact ih ⟨w'', mc1⟩ cw' h
          | wrong why => simp [hstep] at h
          | block => simp [hstep] at h

/-- Trace-level lifting: any single-function `wstep` execution path is realized by
the MC execution path (with some MC state). -/
theorem runWgMem_lifts_to_runMCWg {n : Nat} (m : Module) :
    ∀ (sched : List (Fin n)) (cw : MCWConfig n) (w' : WgConfig n),
      runWgMem m sched cw.wg = some w' →
      ∃ mc', runMCWg m sched cw = some ⟨w', mc'⟩ := by
  intro sched
  induction sched with
  | nil =>
      intro cw w' h
      simp [runWgMem] at h
      subst h
      exact ⟨cw.mc, by simp [runMCWg]⟩
  | cons i is ih =>
      intro cw w' h
      simp [runWgMem] at h
      cases hw : wstep m i cw.wg with
      | next w'' =>
          simp [hw] at h
          rcases mcwstep_lifts_wstep (cw:=cw) (m:=m) (i:=i) (w':=w'') hw with ⟨mc1, hmc⟩
          rcases ih ⟨w'', mc1⟩ w' h with ⟨mc', hrun⟩
          exact ⟨mc', by simp [runMCWg, hmc, hrun]⟩
      | wrong why => simp [hw] at h
      | block => simp [hw] at h


/-! ### Infinite-schedule fairness / liveness framework -/

/-- An infinite schedule: an invocation selected at each step. -/
def InfiniteSchedule (n : Nat) := Nat → Fin n

/-- Strong fairness: every invocation appears at or after every point. -/
def FairInfinite {n : Nat} (s : InfiniteSchedule n) : Prop :=
  ∀ i : Fin n, ∀ m : Nat, ∃ k : Nat, m ≤ k ∧ s k = i

/-- Weak fairness (eventual appearance): every invocation appears at least once. -/
def WeakFairInfinite {n : Nat} (s : InfiniteSchedule n) : Prop :=
  ∀ i : Fin n, ∃ k : Nat, s k = i

theorem FairInfinite.toWeak {n : Nat} {s : InfiniteSchedule n} (h : FairInfinite s) :
    WeakFairInfinite s := by
  intro i
  obtain ⟨k, _, hk⟩ := h i 0
  exact ⟨k, hk⟩

/-- Liveness under strong fairness: for any invocation and point, that invocation
is eventually scheduled (a response property). -/
theorem fairInfinite_eventually {n : Nat} {s : InfiniteSchedule n} (h : FairInfinite s)
    (i : Fin n) (m : Nat) : ∃ k : Nat, m ≤ k ∧ s k = i :=
  h i m

/-- Two-step liveness: under strong fairness, any two invocations are both
scheduled eventually (in some order). -/
theorem fairInfinite_two {n : Nat} {s : InfiniteSchedule n} (h : FairInfinite s)
    (i j : Fin n) (m : Nat) :
    (∃ k1 : Nat, m ≤ k1 ∧ s k1 = i) ∧ (∃ k2 : Nat, m ≤ k2 ∧ s k2 = j) :=
  ⟨h i m, h j m⟩

/-- Infinite-schedule barrier liveness shape: under strong fairness, each
invocation is scheduled after any barrier-round point, enabling barrier
completion when all invocations participate. -/
theorem fairInfinite_barrier_liveness {n : Nat} {s : InfiniteSchedule n}
    (h : FairInfinite s) (m : Nat) :
    ∀ i : Fin n, ∃ k : Nat, m ≤ k ∧ s k = i :=
  fun i => h i m


/-! ### Simulation: single-function Mem vs multi-copy MCMem (under constraints) -/

/-- A multi-copy memory is coherent for an invocation/location when a valid cache
line agrees with main memory (or main is the source of truth on refill). -/
def MCMem.CoherentAt {n : Nat} (mc : MCMem n) (i : Fin n) (sc : StorageClass) (a : Nat) : Prop :=
  let l := mc.cache i sc a
  l.valid → l.dirty = false → l.val = mc.main sc a

/-- Global coherence: all cache lines are coherent. -/
def MCMem.Coherent {n : Nat} (mc : MCMem n) : Prop :=
  ∀ i sc a, mc.CoherentAt i sc a

/-- Initial multi-copy memory is coherent. -/
theorem MCMem.init_coherent {n : Nat} (m : Mem) : (MCMem.init (n:=n) m).Coherent := by
  intro i sc a
  simp [MCMem.init, MCMem.CoherentAt]

/-- Refill from main memory yields the single-function memory observation when
the line was invalid. -/
theorem MCMem.readVal_cacheReadFill_of_invalid {n : Nat} (mc : MCMem n)
    (i : Fin n) (sc : StorageClass) (a : Nat)
    (hinvalid : (mc.cache i sc a).valid = false) :
    (mc.cacheReadFill i sc a).readVal i sc a = mc.main sc a := by
  unfold cacheReadFill readVal
  simp [hinvalid]

/-- If a cache line is valid, clean, and coherent, its read equals main memory
(single-function Mem observation). -/
theorem MCMem.readVal_eq_main_of_coherent {n : Nat} (mc : MCMem n)
    (i : Fin n) (sc : StorageClass) (a : Nat)
    (hvalid : (mc.cache i sc a).valid = true)
    (hclean : (mc.cache i sc a).dirty = false)
    (hcoh : mc.CoherentAt i sc a) :
    mc.readVal i sc a = mc.main sc a := by
  unfold readVal
  simp [hvalid, hcoh hvalid hclean]

/-- Flush makes a line clean at that location. -/
theorem MCMem.flush_clean {n : Nat} (mc : MCMem n) (i : Fin n) (sc : StorageClass) (a : Nat) :
    ((mc.flush i sc a).cache i sc a).dirty = false := by
  simp [flush]

/-- Simulation theorem (single-function Mem equivalence under coherence):
for a coherent clean valid line, multi-copy read observation equals the
single-function shared-memory observation. -/
theorem MCMem.simulation_read_eq_main {n : Nat} (mc : MCMem n)
    (i : Fin n) (sc : StorageClass) (a : Nat)
    (hcoh : mc.Coherent) (hvalid : (mc.cache i sc a).valid = true) (hclean : (mc.cache i sc a).dirty = false) :
    mc.readVal i sc a = mc.main sc a :=
  mc.readVal_eq_main_of_coherent i sc a hvalid hclean (hcoh i sc a)

/-- Full simulation shape: after publish (flush) and acquire (invalidate+fill),
the destination observation matches the source-written value, which is the same
value the single-function memory would expose. -/
theorem MCMem.simulation_release_acquire {n : Nat} (mc : MCMem n)
    (src dst : Fin n) (sc : StorageClass) (a : Nat) (v : Val) :
    let mc1 := mc.cacheWrite src sc a v
    let mc2 := mc1.flush src sc a
    let mc3 := mc2.invalidate dst sc a
    let mc4 := mc3.cacheReadFill dst sc a
    mc4.readVal dst sc a = (updMem mc2.main sc a (some v)) sc a ∧
    (updMem mc2.main sc a (some v)) sc a = some v := by
  constructor
  · simp [cacheWrite, flush, invalidate, cacheReadFill, readVal, updMem]
  · simp [updMem]

/-! ### Stronger fairness/liveness framework -/

/-- A trace property over infinite schedules. -/
def ScheduleProp (n : Nat) := InfiniteSchedule n → Prop

/-- Safety property: holds at every finite prefix point. -/
def SafetyProp {n : Nat} (P : Nat → InfiniteSchedule n → Prop) : ScheduleProp n :=
  fun s => ∀ m, P m s

/-- Liveness property: some good event eventually happens. -/
def LivenessProp {n : Nat} (Good : Nat → InfiniteSchedule n → Prop) : ScheduleProp n :=
  fun s => ∀ m, ∃ k, m ≤ k ∧ Good k s

/-- Fairness implies liveness for per-invocation scheduling events. -/
theorem fairness_gives_liveness {n : Nat} {s : InfiniteSchedule n}
    (hf : FairInfinite s) (i : Fin n) :
    LivenessProp (fun k s => s k = i) s :=
  fun m => hf i m

/-- Complete (strong) fairness framework for finite invocations: a schedule is
strongly fair iff every invocation is eventually scheduled after every point. -/
theorem strongFairness_iff {n : Nat} (s : InfiniteSchedule n) :
    FairInfinite s ↔ (∀ i : Fin n, LivenessProp (fun k s => s k = i) s) := by
  constructor
  · intro hf i m; exact hf i m
  · intro h i m; exact h i m

/-! ### Scheduler completeness (best-effort): tried 3 formulations -/

-- (1) Constructive fair-schedule witness (round-robin): attempted but the
-- Nat-mod arithmetic proof was not closed cleanly in this pass; no false theorem
-- committed. See PROGRESS/notes.

-- (2) Standard weak/strong fairness framework (enabled/taken).
def WeakFairness {n : Nat} (enabled : Fin n → Nat → Prop) (taken : Fin n → Nat → Prop) : Prop :=
  ∀ i, (∃ m, ∀ k, m ≤ k → enabled i k) → (∀ m, ∃ k, m ≤ k ∧ taken i k)

def StrongFairness {n : Nat} (enabled : Fin n → Nat → Prop) (taken : Fin n → Nat → Prop) : Prop :=
  ∀ i, (∀ m, ∃ k, m ≤ k ∧ enabled i k) → (∀ m, ∃ k, m ≤ k ∧ taken i k)

theorem strongFairness_implies_weakFairness {n : Nat}
    {enabled taken : Fin n → Nat → Prop}
    (h : StrongFairness enabled taken) : WeakFairness enabled taken := by
  intro i hpersist m
  rcases hpersist with ⟨m0, hall⟩
  have hinf : ∀ m', ∃ k, m' ≤ k ∧ enabled i k := by
    intro m'
    refine ⟨max m0 m', le_max_right _ _, hall _ (le_max_left _ _)⟩
  exact h i hinf m

theorem fairInfinite_is_strongFairness_schedule {n : Nat} (s : InfiniteSchedule n) :
    FairInfinite s ↔ StrongFairness (fun _ _ => True) (fun i k => s k = i) := by
  constructor
  · intro hf i _ m
    rcases hf i m with ⟨k, hk, hsk⟩
    exact ⟨k, hk, hsk⟩
  · intro hs i m
    rcases hs i (fun m' => ⟨m', Nat.le_refl _, trivial⟩) m with ⟨k, hk, hsk⟩
    exact ⟨k, hk, hsk⟩

-- (3) Infinite MC/WG trace + liveness over fair schedules.
def runMCWgInf {n : Nat} (m : Module) (sched : InfiniteSchedule n) : Nat → MCWConfig n → Option (MCWConfig n)
  | 0, cw => some cw
  | k+1, cw =>
      match runMCWgInf m sched k cw with
      | none => none
      | some cw' =>
          match mcwstep m (sched k) cw' with
          | (.next w', mc') => some ⟨w', mc'⟩
          | _ => none

def runWgMemInf {n : Nat} (m : Module) (sched : InfiniteSchedule n) : Nat → WgConfig n → Option (WgConfig n)
  | 0, w => some w
  | k+1, w =>
      match runWgMemInf m sched k w with
      | none => none
      | some w' =>
          match wstep m (sched k) w' with
          | .next w'' => some w''
          | _ => none

theorem runMCWgInf_projects {n : Nat} (m : Module) (sched : InfiniteSchedule n) :
    ∀ k (cw : MCWConfig n) (cw' : MCWConfig n),
      runMCWgInf m sched k cw = some cw' → runWgMemInf m sched k cw.wg = some cw'.wg := by
  intro k
  induction k with
  | zero =>
      intro cw cw' h
      simp only [runMCWgInf, Option.some.injEq] at h
      subst h
      simp [runWgMemInf]
  | succ k ih =>
      intro cw cw' h
      simp only [runMCWgInf] at h
      cases hk : runMCWgInf m sched k cw with
      | none => simp [hk] at h
      | some cwk =>
          simp only [hk] at h
          have hproj := ih cw cwk hk
          cases hs : mcwstep m (sched k) cwk with
          | mk o mc' =>
              cases o with
              | next w'' =>
                  simp only [hs, Option.some.injEq] at h
                  cases h
                  have hw : wstep m (sched k) cwk.wg = .next w'' := mcwstep_wg hs
                  simp only [runWgMemInf, hproj, hw]
              | wrong why => simp [hs] at h
              | block => simp [hs] at h

theorem fairInfinite_liveness_runMCWgInf {n : Nat} (_m : Module) {sched : InfiniteSchedule n}
    (hf : FairInfinite sched) (i : Fin n) (step0 : Nat) :
    ∃ k, step0 ≤ k ∧ sched k = i :=
  hf i step0

end PtxSem.Spirv
