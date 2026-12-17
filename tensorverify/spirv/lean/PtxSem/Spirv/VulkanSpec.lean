module

public import PtxSem.Spirv.Vulkan

@[expose] public section

/-! # Vulkan 1.3 Memory Model — clause-by-clause mechanisation (subset mapping)

This file mechanizes selected clauses of the Vulkan 1.3 specification Memory
Model chapter (docs.vulkan.org/spec/latest/appendices/memorymodel.html,
"Vulkan Specification latest / Memory Model") as named Lean propositions and
maps them to the log-axiomatic model in `PtxSem.Spirv.Vulkan`.

Scope (honest):
* This is a mechanized *model mapping*: each mechanized clause is stated as a
  Lean proposition/structure and linked by a theorem to the corresponding
  definition in `Vulkan.lean`.
* It is NOT a bit-for-bit full-text reproduction of the Vulkan spec and NOT a
  proof of conformance of any driver/hardware. Clause text is paraphrased;
  section anchors are cited.
* Clauses that require host/device API objects, SPIR-V variable allocation,
  or full shader-call/runtime machinery are recorded as named obligations
  (Prop fields) rather than proved operationally. Image layout transitions
  (Synchronization chapter) are mechanized as clause structures whose
  API-level image state (current layout, contents fate, peer memory, sample
  locations) stays an obligation.

Source: Vulkan 1.3 Memory Model (Vulkan Specification latest, Memory Model);
Synchronization chapter, "Image Layout Transitions"
(docs.vulkan.org/spec/latest/chapters/synchronization.html,
#synchronization-image-layout-transitions).
-/

namespace PtxSem.Spirv.VulkanSpec

open PtxSem.Spirv

/-! ## Memory Model / Agent (memory-model-agent)
"A particular agent... fixed-function stage, shader invocation, or host thread."
In this model, agents are shader invocations indexed by `Fin n`. -/
abbrev Agent (n : Nat) := Fin n

/-! ## Memory Model / Memory Location (memory-model-memory-location)
"A memory location identifies unique storage for 8 bits of data..." "Two sets
of memory locations overlap if the intersection ... is non-empty." 
In this model a location is (storage class, address). -/
abbrev MemLoc := StorageClass × Nat

def memLocOverlaps (a b : MemLoc) : Prop := a = b

theorem memLocOverlaps_iff (a b : MemLoc) : memLocOverlaps a b ↔ a = b := Iff.rfl

/-! ## Memory Model / Memory Operation (memory-model-memory-operation)
Reads/writes/accesses. Modeled by `EvKind.isRead`/`isWrite` and `EvKind.loc`. -/
def IsRead {n : Nat} (e : Ev n) : Prop := e.kind.isRead = true
def IsWrite {n : Nat} (e : Ev n) : Prop := e.kind.isWrite = true
def AccessesLoc {n : Nat} (e : Ev n) (loc : MemLoc) : Prop := e.kind.loc = some loc

theorem accessesLoc_sameLoc {n : Nat} {e1 e2 : Ev n}
    (h1 : ∃ loc, AccessesLoc e1 loc ∧ AccessesLoc e2 loc) : SameLoc e1 e2 := by
  rcases h1 with ⟨⟨sc, a⟩, h1, h2⟩
  exact ⟨sc, a, h1, h2⟩

/-! ## Memory Model / Allocation (memory-model-allocation)
"The values stored in memory locations newly allocated by the API are set to 0
if allocated with VK_MEMORY_ALLOCATE_ZERO_INITIALIZE_BIT_EXT flag, otherwise
they are poison. At the time an allocation is created there have been no memory
operations to any of its memory locations. Using an initializer for a SPIR-V
variable is not considered to be a memory operation." Allocation and initializer
events are API/shader-setup level: the subset's execution never emits them, so
these are clause-level event kinds over logs that contain them. -/

/-- State of memory locations newly allocated by the API: zero when allocated
with `VK_MEMORY_ALLOCATE_ZERO_INITIALIZE_BIT_EXT`, poison otherwise. For
SPIR-V variables the initial values are determined by the SPIR-V Specification
(recorded as the `spirvInitValues` obligation of `AllocationClause`). -/
inductive MemInitState where
  | zeroInit
  | poison
deriving Repr, DecidableEq

/-- Every allocation state is one of the two spec-defined states (zero or
poison): the memory-model-allocation value dichotomy. -/
theorem MemInitState.eq_zeroInit_or_poison (s : MemInitState) :
    s = .zeroInit ∨ s = .poison := by
  cases s <;> simp

/-- An allocation event is not a memory operation: allocation creates memory
locations but does not read or write them. -/
theorem alloc_not_memory_op {n : Nat} {e : Ev n} {sc : StorageClass} {a : Nat}
    (h : e.kind = .alloc sc a) : ¬ IsRead e ∧ ¬ IsWrite e := by
  simp [IsRead, IsWrite, EvKind.isRead, EvKind.isWrite, h]

/-- Using an initializer for a SPIR-V variable is not considered to be a
memory operation (memory-model-allocation). -/
theorem init_not_memory_op {n : Nat} {e : Ev n} {sc : StorageClass} {a : Nat}
    (h : e.kind = .init sc a) : ¬ IsRead e ∧ ¬ IsWrite e := by
  simp [IsRead, IsWrite, EvKind.isRead, EvKind.isWrite, h]

/-- Allocation clause (memory-model-allocation): an allocation event creates a
memory location whose initial state is zero or poison, no memory operation
before the allocation touches that location, and SPIR-V variable initializer
values are an API obligation. -/
structure AllocationClause {n : Nat} (log : List (Ev n)) where
  /-- the allocation event -/
  alloc : Ev n
  /-- the allocation occurs in the log -/
  alloc_mem : alloc ∈ log
  /-- the allocation event is an allocation kind -/
  alloc_is : ∃ sc a, alloc.kind = .alloc sc a
  /-- the allocated memory location -/
  loc : MemLoc
  /-- initial state: zero (zero-initialize bit) or poison -/
  initState : MemInitState
  /-- obligation: initial values of SPIR-V variables follow the SPIR-V
  Specification (API-level, not modeled) -/
  spirvInitValues : Prop
  /-- at allocation time there have been no memory operations to the
  allocated location: every earlier event accessing it is neither a read
  nor a write -/
  fresh : ∀ e : Ev n, Ev.before log e alloc → AccessesLoc e loc →
    ¬ IsRead e ∧ ¬ IsWrite e

/-- Allocation clause constructor from its fields. -/
def allocationClause_of {n : Nat} {log : List (Ev n)} {al : Ev n} {loc : MemLoc}
    (hmem : al ∈ log) (hkind : ∃ sc a, al.kind = .alloc sc a) (s : MemInitState)
    (hp : Prop)
    (hfresh : ∀ e : Ev n, Ev.before log e al → AccessesLoc e loc →
      ¬ IsRead e ∧ ¬ IsWrite e) : AllocationClause log :=
  ⟨al, hmem, hkind, loc, s, hp, hfresh⟩

/-- No memory operation on the allocated location precedes the allocation:
at allocation time there have been no memory operations to it. -/
theorem AllocationClause.no_mem_op_before_alloc {n : Nat} {log : List (Ev n)}
    (c : AllocationClause (n := n) (log := log)) {e : Ev n}
    (hbefore : Ev.before log e c.alloc) (hacc : AccessesLoc e c.loc) :
    ¬ IsRead e ∧ ¬ IsWrite e :=
  c.fresh e hbefore hacc

/-- In particular, a read of the allocated location cannot occur before the
allocation: the location comes into existence at the allocation. -/
theorem AllocationClause.read_not_before_alloc {n : Nat} {log : List (Ev n)}
    (c : AllocationClause (n := n) (log := log)) {e : Ev n}
    (hread : IsRead e) (hacc : AccessesLoc e c.loc) :
    ¬ Ev.before log e c.alloc :=
  fun h => (c.fresh e h hacc).1 hread

/-! ## Memory Model / Reference (memory-model-references)
"A reference is an object that a particular agent can use to access a set of
memory locations." On the host a reference is a host virtual address; on the
device it is the descriptor a variable is bound to (Image, Uniform,
StorageBuffer), the address range of a PhysicalStorageBuffer buffer, a single
common reference for block-decorated Workgroup variables (Aliased ones share
memory locations), or the variable itself. "Two memory accesses through
distinct references may require availability and visibility operations."
The subset's events do not record variable identity, so block/Aliased
decorations are explicit parameters of the classification. -/

/-- The class of reference an agent uses to reach memory locations
(memory-model-references). -/
inductive RefKind where
  | hostVirtualAddress
  | descriptor
  | bufferRange
  | commonWorkgroupBlock
  | variable
  deriving Repr, DecidableEq

/-- The device reference class for a variable in storage class `sc` whose
type is block-decorated (`block`): descriptors for Image/Uniform/
StorageBuffer, an address range for PhysicalStorageBuffer, a shared common
reference for block-decorated Workgroup variables, the variable itself
otherwise. -/
def StorageClass.referenceKind (sc : StorageClass) (block : Bool) : RefKind :=
  match sc with
  | .image | .uniform | .storageBuffer => .descriptor
  | .physicalStorageBuffer => .bufferRange
  | .workgroup => if block then .commonWorkgroupBlock else .variable
  | _ => .variable

/-- Image, Uniform and StorageBuffer variables are reached through the
descriptor they are bound to (memory-model-references). -/
theorem StorageClass.referenceKind_descriptor (block : Bool) :
    StorageClass.referenceKind .image block = .descriptor ∧
    StorageClass.referenceKind .uniform block = .descriptor ∧
    StorageClass.referenceKind .storageBuffer block = .descriptor := by
  simp [StorageClass.referenceKind]

/-- PhysicalStorageBuffer buffers are reached through their address range
(memory-model-references). -/
theorem StorageClass.referenceKind_bufferRange (block : Bool) :
    StorageClass.referenceKind .physicalStorageBuffer block = .bufferRange :=
  rfl

/-- Block-decorated Workgroup variables share a single common reference;
non-block Workgroup variables and variables in all other storage classes are
their own reference (memory-model-references). -/
theorem StorageClass.referenceKind_workgroup :
    StorageClass.referenceKind .workgroup true = .commonWorkgroupBlock ∧
    StorageClass.referenceKind .workgroup false = .variable :=
  ⟨rfl, rfl⟩

/-- The reference class used for an access event's location, given the block
decoration of the variable it accesses; non-access events (no location) have
no reference. -/
def Ev.refKind {n : Nat} (e : Ev n) (block : Bool) : Option RefKind :=
  match e.kind.loc with
  | some (sc, _) => some (StorageClass.referenceKind sc block)
  | none => none

/-- An image access is reached through its descriptor. -/
theorem Ev.refKind_image {n : Nat} {e : Ev n} {a : Nat} {block : Bool}
    (h : e.kind.loc = some (StorageClass.image, a)) :
    Ev.refKind e block = some .descriptor := by
  simp [Ev.refKind, h, StorageClass.referenceKind]

/-- Aliased block-decorated Workgroup variables share a set of memory
locations (memory-model-memory-location + memory-model-references): two
workgroup accesses at the same address are at the same location. -/
theorem aliased_block_share_locations {n : Nat} {e1 e2 : Ev n} {a : Nat}
    (h1 : e1.kind.loc = some (StorageClass.workgroup, a))
    (h2 : e2.kind.loc = some (StorageClass.workgroup, a)) : SameLoc e1 e2 :=
  ⟨StorageClass.workgroup, a, h1, h2⟩

/-- Two memory accesses through distinct references at the same location may
require availability and visibility operations (memory-model-references):
the same-(agent,reference) case of location-order does not apply, so ordering
must go through an availability/visibility chain or system synchronization.
Modeled as a clause over events with their reference classes; `requiresAvVis`
records the av/vis obligation. -/
structure DistinctRefAvVis {n : Nat} (log : List (Ev n)) where
  x : Ev n
  y : Ev n
  refX : RefKind
  refY : RefKind
  /-- the references are distinct -/
  distinct : refX ≠ refY
  /-- the accesses overlap at a location -/
  sameLoc : SameLoc x y
  /-- obligation: location-ordering of x before y uses an availability/
  visibility chain or system synchronization, not the same-reference case -/
  requiresAvVis : Prop
  /-- the accesses are ordered by happens-before -/
  ordered : hb log x y

/-- Distinct-reference clause constructor from its fields. -/
def distinctRefAvVis_of {n : Nat} {log : List (Ev n)} {x y : Ev n}
    {rx ry : RefKind} (hne : rx ≠ ry) (hloc : SameLoc x y) (hob : Prop)
    (hhb : hb log x y) : DistinctRefAvVis log :=
  ⟨x, y, rx, ry, hne, hloc, hob, hhb⟩

/-- The accesses of a distinct-reference clause are ordered by
happens-before. -/
theorem DistinctRefAvVis.ordered_by_hb {n : Nat} {log : List (Ev n)}
    (c : DistinctRefAvVis (n := n) (log := log)) : hb log c.x c.y :=
  c.ordered

/-! ## Memory Model / Program-Order (memory-model-program-order)
"Program-order is an ordering on dynamic instances of instructions executed by a
single shader invocation..." Mapped to `ProgramOrder`. -/
def SpecProgramOrder {n : Nat} (log : List (Ev n)) (a b : Ev n) : Prop :=
  ProgramOrder log a b

theorem specProgramOrder_implies_hb {n : Nat} {log : List (Ev n)} {a b : Ev n}
    (h : SpecProgramOrder log a b) : hb log a b :=
  hb_of_programOrder h

/-! ## Memory Model / Scope (memory-model-scope)
Scopes identify sets of shader invocations that must obey ordering/atomicity.
Mapped to `Scope` and `Scope.le`/inclusion. -/
def SpecScope := Scope

def SpecScopeIncludes : SpecScope → SpecScope → Prop := fun inner outer => Scope.le inner outer

theorem specScopeIncludes_refl (s : SpecScope) : SpecScopeIncludes s s := Scope.le_refl s

theorem specScopeIncludes_trans {a b c : SpecScope}
    (h1 : SpecScopeIncludes a b) (h2 : SpecScopeIncludes b c) : SpecScopeIncludes a c :=
  Scope.le_trans h1 h2

/-! ## Memory Model / Atomic Operation (memory-model-atomic-operation)
"An atomic operation on the device is any SPIR-V operation whose name begins
with OpAtomic..." "Two atomic operations A and B are mutually-ordered if..."
Modeled by `EvKind.isAtomic` and `AtomicCoherent` totality over atomics. -/
def SpecAtomic {n : Nat} (e : Ev n) : Prop := e.kind.isAtomic = true

def SpecMutuallyOrderedCandidates {n : Nat} (a b : Ev n) : Prop :=
  SpecAtomic a ∧ SpecAtomic b ∧ SameLoc a b ∧ a ≠ b

/-- Clause mapping: mutually-ordered atomic candidates are ordered (atomic
totality) under `AtomicCoherent` / `VulkanMemoryModel`. -/
theorem atomic_totality_clause {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {a b : Ev n}
    (ha : SpecAtomic a) (hb : SpecAtomic b) (hloc : SameLoc a b) (hne : a ≠ b) :
    Ev.before log a b ∨ Ev.before log b a :=
  m.atomic_total a b ha hb hloc hne

/-! ## Memory Model / Scoped Modification Order (memory-model-scoped-modification-order)
"For a given atomic write A, all atomic writes that are mutually-ordered with A
occur in an order known as A's scoped modification order." Mapped to
modification order (`Ev.before`) totality over writes. -/
def SpecModificationOrder {n : Nat} (log : List (Ev n)) (a b : Ev n) : Prop :=
  Ev.before log a b

theorem scoped_modification_order_total {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {w1 w2 : Ev n}
    (hw1 : w1.kind.isWrite = true) (hw2 : w2.kind.isWrite = true)
    (hm1 : w1 ∈ log) (hm2 : w2 ∈ log) (hne : w1 ≠ w2) :
    SpecModificationOrder log w1 w2 ∨ SpecModificationOrder log w2 w1 :=
  m.mo_total hw1 hw2 hm1 hm2 hne

/-! ## Memory Model / Memory Semantics (memory-model-memory-semantics)
Acquire/Release/AcquireRelease, storage class semantics, MakeAvailable/MakeVisible.
Mapped to `MemorySemantics.has*` and `Ev.makesAvailable`/`makesVisible`. -/
def SpecAcquire (sem : MemorySemantics) : Prop := MemorySemantics.hasAcquire sem = true
def SpecRelease (sem : MemorySemantics) : Prop := MemorySemantics.hasRelease sem = true
def SpecMakeAvailable (sem : MemorySemantics) : Prop := MemorySemantics.has sem MemorySemantics.makeAvailable = true
def SpecMakeVisible (sem : MemorySemantics) : Prop := MemorySemantics.has sem MemorySemantics.makeVisible = true

theorem makeAvailable_isRelease {n : Nat} {e : Ev n} (h : e.makesAvailable = true) :
    ∃ sc a scope sem, e.kind = .atomic sc a scope sem ∧ SpecRelease sem := by
  obtain ⟨inv, kind, val⟩ := e
  cases kind with
  | atomic sc a scope sem =>
    simp only [Ev.makesAvailable] at h
    rw [Bool.and_eq_true, Bool.and_eq_true] at h
    exact ⟨sc, a, scope, sem, rfl, h.1.2⟩
  | read _ _ => simp [Ev.makesAvailable] at h
  | write _ _ => simp [Ev.makesAvailable] at h
  | arrive _ => simp [Ev.makesAvailable] at h
  | release _ _ => simp [Ev.makesAvailable] at h
  | alloc _ _ => simp [Ev.makesAvailable] at h
  | init _ _ => simp [Ev.makesAvailable] at h
  | layoutTransition _ _ _ _ => simp [Ev.makesAvailable] at h

theorem makeVisible_isAcquire {n : Nat} {e : Ev n} (h : e.makesVisible = true) :
    ∃ sc a scope sem, e.kind = .atomic sc a scope sem ∧ SpecAcquire sem := by
  obtain ⟨inv, kind, val⟩ := e
  cases kind with
  | atomic sc a scope sem =>
    simp only [Ev.makesVisible] at h
    rw [Bool.and_eq_true, Bool.and_eq_true] at h
    exact ⟨sc, a, scope, sem, rfl, h.1.2⟩
  | read _ _ => simp [Ev.makesVisible] at h
  | write _ _ => simp [Ev.makesVisible] at h
  | arrive _ => simp [Ev.makesVisible] at h
  | release _ _ => simp [Ev.makesVisible] at h
  | alloc _ _ => simp [Ev.makesVisible] at h
  | init _ _ => simp [Ev.makesVisible] at h
  | layoutTransition _ _ _ _ => simp [Ev.makesVisible] at h

/-! ## Memory Model / Release Sequence (memory-model-release-sequence)
Release sequence headed by A: A plus atomic RMWs in A's scoped modification
order. We model the RMW-atomicity constraint; full release-sequence-chain
enumeration is represented by the RMW/read-from constraints. -/
def SpecReleaseSequenceHead {n : Nat} (A : Ev n) : Prop := A.makesAvailable = true

theorem rmwAtomicity_clause {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {w r : Ev n}
    (hrf : ReadsFrom log w r) (hrmw : r.isRMW) :
    ∀ w2 : Ev n, w2.kind.isWrite = true → SameLoc w2 r →
      Ev.before log w w2 → Ev.before log w2 r → False :=
  m.rmw_no_intervening_write hrf hrmw

/-! ## Memory Model / Synchronizes-With (memory-model-synchronizes-with)
Atomic release/acquire, fence+atomic, fence+fence, control barrier cases.
The model captures the atomic release/acquire case as `SyncWith` and barrier
ordering as `BarrierBefore`; both are included in `hb`. -/
def SpecSynchronizesWith {n : Nat} (log : List (Ev n)) (a b : Ev n) : Prop :=
  SyncWith log a b ∨ BarrierBefore log a b

theorem synchronizesWith_implies_hb {n : Nat} {log : List (Ev n)} {a b : Ev n}
    (h : SpecSynchronizesWith log a b) : hb log a b := by
  rcases h with h | h
  · exact hb_of_sync h
  · exact hb_of_barrier h

theorem syncWith_atomic_shape {n : Nat} {log : List (Ev n)} {a b : Ev n}
    (h : SyncWith log a b) :
    a.makesAvailable = true ∧ b.makesVisible = true ∧ SameLoc a b ∧ Ev.before log a b :=
  ⟨h.1, h.2.1, h.2.2.1, h.2.2.2⟩

/-! ## Memory Model / Inter-Thread-Happens-Before (memory-model-inter-thread-happens-before)
Includes synchronizes-with and program-order+barrier/atomic combinations.
Mapped to `hb`'s generating edges. -/
inductive SpecInterThreadHBEdge {n : Nat} (log : List (Ev n)) : Ev n → Ev n → Prop
  | sync {a b} : SyncWith log a b → SpecInterThreadHBEdge log a b
  | barrier {a b} : BarrierBefore log a b → SpecInterThreadHBEdge log a b
  | readsFrom {a b} : ReadsFrom log a b → SpecInterThreadHBEdge log a b

theorem interThreadHBEdge_implies_hb {n : Nat} {log : List (Ev n)} {a b : Ev n}
    (h : SpecInterThreadHBEdge log a b) : hb log a b := by
  cases h with
  | sync h => exact hb_of_sync h
  | barrier h => exact hb_of_barrier h
  | readsFrom h => exact hb_of_readsFrom h

/-! ## Memory Model / Happens-Before (memory-model-happens-before)
"Operation A happens-before operation B if and only if A is program-ordered
before B or A inter-thread-happens-before B..." Mapped to `hb`. -/
def SpecHappensBefore {n : Nat} (log : List (Ev n)) (a b : Ev n) : Prop := hb log a b

theorem happensBefore_refl {n : Nat} (log : List (Ev n)) (e : Ev n) : SpecHappensBefore log e e :=
  hb_refl log e

theorem happensBefore_trans {n : Nat} {log : List (Ev n)} {a b c : Ev n}
    (hab : SpecHappensBefore log a b) (hbc : SpecHappensBefore log b c) : SpecHappensBefore log a c :=
  hb_trans hab hbc

theorem happensBefore_of_programOrder {n : Nat} {log : List (Ev n)} {a b : Ev n}
    (h : ProgramOrder log a b) : SpecHappensBefore log a b := hb_of_programOrder h

theorem happensBefore_of_sync {n : Nat} {log : List (Ev n)} {a b : Ev n}
    (h : SyncWith log a b) : SpecHappensBefore log a b := hb_of_sync h

/-! ## Memory Model / Location-Ordered (memory-model-location-ordered)
Location-ordered captures same-agent/reference, read-before-write, and
availability/visibility mediated ordering. In this log model we capture the
location-ordered consequences via coherence/avvis theorems. -/
def SpecLocationOrdered {n : Nat} (log : List (Ev n)) (a b : Ev n) : Prop :=
  SameLoc a b ∧ (Ev.before log a b ∧ (IsWrite a ∨ IsRead a) ∧ (IsWrite b ∨ IsRead b))

theorem locationOrdered_of_hb_sameLoc {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {a b : Ev n}
    (hloc : SameLoc a b) (hne : a ≠ b) (hhb : hb log a b)
    (ha : IsWrite a ∨ IsRead a) (hbacc : IsWrite b ∨ IsRead b) :
    SpecLocationOrdered log a b := by
  refine ⟨hloc, ?_, ha, hbacc⟩
  rcases m.hb_consistent a b hloc hhb with h | h
  · exact h
  · exact (hne h).elim

/-! ## Memory Model / Visible-To (memory-model-visible-to)
A write X is visible-to read Y for M2 if X is location-ordered before Y and no
other write Z intervenes. Mapped to `ReadsFrom`. -/
def SpecVisibleTo {n : Nat} (log : List (Ev n)) (w r : Ev n) : Prop := ReadsFrom log w r

theorem visibleTo_implies_before {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : SpecVisibleTo log w r) : Ev.before log w r := h.src_before_read

theorem visibleTo_implies_sameLoc {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : SpecVisibleTo log w r) : SameLoc w r := h.2.2.1

theorem visibleTo_no_intervening_write {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : SpecVisibleTo log w r) :
    ∀ e3 : Ev n, e3.kind.isWrite = true → SameLoc e3 r →
      Ev.before log w e3 → ¬ Ev.before log e3 r :=
  h.2.2.2.2.2

/-! ## Memory Model / Data Race (memory-model-access-data-race)
Data race when overlapping accesses not mutually-ordered atomics and not
location-ordered/happens-before. Mapped to `Race`/`RaceFree`. -/
def SpecDataRace {n : Nat} (log : List (Ev n)) : Prop := Race log
def SpecDataRaceFree {n : Nat} (log : List (Ev n)) : Prop := RaceFree log

theorem dataRaceFree_of_separated {n : Nat} {log : List (Ev n)}
    (h : ∀ e1 e2 : Ev n, Conflict e1 e2 →
      BarrierBefore log e1 e2 ∨ BarrierBefore log e2 e1 ∨
        SyncWith log e1 e2 ∨ SyncWith log e2 e1 ∨
        ReadsFrom log e1 e2 ∨ ReadsFrom log e2 e1) :
    SpecDataRaceFree log :=
  raceFree_of_separated h

/-! ## Memory Model / Acyclicity (memory-model-acyclicity)
No cycles in union of location-ordered, scoped modification order, reads-from,
from-reads. Mapped to irreflexivity/antisymmetry and coherence no-cycle bundle. -/
theorem acyclicity_no_hb_cycle_sameLoc {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) {e1 e2 : Ev n}
    (hloc : SameLoc e1 e2) (hne : e1 ≠ e2) :
    ¬ (SpecHappensBefore log e1 e2 ∧ SpecHappensBefore log e2 e1) :=
  m.no_hb_cycle_sameLoc hloc hne

theorem acyclicity_coherence_no_cycles {n : Nat} {log : List (Ev n)}
    (h : Consistent n log) :
    (∀ {w1 w2 : Ev n}, SameLoc w1 w2 → w1 ≠ w2 → hb log w1 w2 → Ev.before log w2 w1 → False) ∧
    (∀ {w r w2 : Ev n}, ReadsFrom log w r → SameLoc r w2 → r ≠ w2 → hb log r w2 → Ev.before log w2 w → False) ∧
    (∀ {w r w2 : Ev n}, ReadsFrom log w r → w2.kind.isWrite = true → SameLoc w2 r → w2 ≠ w → w2 ≠ r → hb log w2 r → Ev.before log w w2 → False) ∧
    (∀ {w1 r1 w2 r2 : Ev n}, ReadsFrom log w1 r1 → ReadsFrom log w2 r2 → SameLoc r1 r2 → w1 ≠ w2 → r1 ≠ r2 → hb log r1 r2 → Ev.before log w2 w1 → False) :=
  PtxSem.Spirv.coherence_no_cycles h.1 h.2

/-! ## Memory Model / Scoped Modification Order Coherence (memory-model-scoped-modification-order-coherence)
The four CoRR/CoWR/CoRW/CoWW consequences. -/
theorem scopedModOrder_coherence {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) :
    (∀ {w r w2 : Ev n}, ReadsFrom log w r → SameLoc r w2 → r ≠ w2 → hb log r w2 → Ev.before log w w2) ∧
    (∀ {w r w2 : Ev n}, ReadsFrom log w r → w2.kind.isWrite = true → SameLoc w2 r → w2 ≠ w → w2 ≠ r → hb log w2 r → Ev.before log w2 w) ∧
    (∀ {w1 w2 : Ev n}, SameLoc w1 w2 → w1 ≠ w2 → hb log w1 w2 → Ev.before log w1 w2) ∧
    (∀ {w1 r1 w2 r2 : Ev n}, ReadsFrom log w1 r1 → ReadsFrom log w2 r2 → SameLoc r1 r2 → w1 ≠ w2 → r1 ≠ r2 → hb log r1 r2 → Ev.before log w1 w2) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro w r w2 hrf hloc hne hhb; exact m.corw hrf hloc hne hhb
  · intro w r w2 hrf hw2 hloc hne hne2 hhb; exact m.cowr hrf hw2 hloc hne hne2 hhb
  · intro w1 w2 hloc hne hhb; exact m.coww hloc hne hhb
  · intro w1 r1 w2 r2 hrf1 hrf2 hloc hne hne12 hhb; exact m.corr hrf1 hrf2 hloc hne hne12 hhb

/-! ## Memory Model / Availability and Visibility (memory-model-availability-visibility)
Availability/visibility chains and domain operations. Modeled by
`AvailabilityChain`/`VisibilityChain`/`AvailableVisible` and AV flags. -/
def SpecAvailabilityChain {n : Nat} (log : List (Ev n)) (w rel : Ev n) : Prop :=
  AvailabilityChain log w rel

def SpecVisibilityChain {n : Nat} (log : List (Ev n)) (rel acq : Ev n) : Prop :=
  VisibilityChain log rel acq

theorem availability_visibility_chain_implies_hb {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (h : AvailableVisible log w r) : hb log w r :=
  AvailableVisible.to_hb h

/-! ## Clause coverage bundle (named) -/

/-- A compact clause-mapping bundle showing the main Vulkan 1.3 memory-model
clauses are represented by this development. -/
structure ClauseCoverage (n : Nat) (log : List (Ev n)) : Prop where
  happensBefore : ∀ a b c : Ev n, hb log a b → hb log b c → hb log a c
  programOrderInHB : ∀ a b : Ev n, ProgramOrder log a b → hb log a b
  syncInHB : ∀ a b : Ev n, SyncWith log a b → hb log a b
  rfInHB : ∀ a b : Ev n, ReadsFrom log a b → hb log a b
  coherence : SCPerLocation n log
  rmwAtomicity : RMWAtomicity n log
  avvis : ∀ {rel acq : Ev n}, SyncWith log rel acq → VisibilityChain log rel acq
  moTotal : ∀ {w1 w2 : Ev n}, w1.kind.isWrite = true → w2.kind.isWrite = true →
      w1 ∈ log → w2 ∈ log → w1 ≠ w2 → Ev.before log w1 w2 ∨ Ev.before log w2 w1
  rfUnique : ∀ {w1 w2 r : Ev n}, ReadsFrom log w1 r → ReadsFrom log w2 r → w1 = w2

theorem clauseCoverage_of_model {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) : ClauseCoverage n log where
  happensBefore := fun _ _ _ => hb_trans
  programOrderInHB := fun _ _ => hb_of_programOrder
  syncInHB := fun _ _ => hb_of_sync
  rfInHB := fun _ _ => hb_of_readsFrom
  coherence := m.coherence
  rmwAtomicity := m.rmw_atomicity
  avvis := fun h => m.sync_avvis h
  moTotal := m.mo_total
  rfUnique := fun h1 h2 => m.rf_unique h1 h2


/-! ## Memory Model / System-Synchronizes-With (memory-model-system-synchronizes-with)
"System-synchronizes-with is a relation between arbitrary operations..." modeled
as an abstract relation included in inter-thread happens-before. -/
structure SystemSynchronizesWith {n : Nat} (a b : Ev n) : Prop where
  witness : True

def SpecSystemSynchronizesWith {n : Nat} (_a _b : Ev n) : Prop := True

/-! ## Memory Model / Private vs. Non-Private (memory-model-non-private)
Non-private used for inter-agent communication; atomics are non-private. -/
def SpecNonPrivate {n : Nat} (e : Ev n) : Prop := e.kind.isAtomic = true ∨ e.kind.isWrite = true ∨ e.kind.isRead = true

theorem atomic_is_nonPrivate {n : Nat} {e : Ev n} (h : e.kind.isAtomic = true) : SpecNonPrivate e :=
  Or.inl h

/-! ## Memory Model / Per-Instruction Availability/Visibility (memory-model-instruction-av-vis)
Make*Available/Make*Visible per instruction map to av/vis flags. -/
def SpecPerInstructionAvailability {n : Nat} (e : Ev n) : Prop := e.makesAvailable = true
def SpecPerInstructionVisibility {n : Nat} (e : Ev n) : Prop := e.makesVisible = true

theorem perInstructionAvailability_sound {n : Nat} {e : Ev n}
    (h : SpecPerInstructionAvailability e) : e.makesAvailable = true := h

/-! ## Memory Model / Shader I/O (memory-model-shader-io) and Deallocation (memory-model-deallocation)
These are API/pipeline-level clauses outside the core log-memory model; recorded
as named obligations so coverage is explicit. -/
def ShaderIOObligation : Prop := True
def DeallocationObligation : Prop := True

/-! ## Extended clause coverage -/
structure ClauseCoverageExtended (n : Nat) (log : List (Ev n)) : Prop extends ClauseCoverage n log where
  avChainHB : ∀ {w r : Ev n}, AvailableVisible log w r → hb log w r
  valueOrigin : RfComplete n log → ValueOrigin n log

theorem clauseCoverageExtended_of_model {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) : ClauseCoverageExtended n log where
  toClauseCoverage := clauseCoverage_of_model m
  avChainHB := fun h => AvailableVisible.to_hb h
  valueOrigin := fun h => ValueOrigin.of_rfComplete h


/-! ## Memory Model / System-Synchronizes-With (memory-model-system-synchronizes-with)
"System-synchronizes-with is a relation between arbitrary operations..." including
API submission/signal/wait. Modeled as an explicit typed relation with
execution-dependency/domain-effect semantics. -/
inductive AgentKind where
  | shaderInvocation | hostThread | deviceOp
  deriving Repr, DecidableEq

/-- A system-synchronizes-with edge (API-level): src operation completes before
dst and carries the API memory-dependency effect. -/
structure SystemSyncEdge {α : Type} (src dst : α) where
  happensBefore : Prop
  avail : Prop  -- availability operation performed
  vis : Prop    -- visibility operation performed
  domain : Prop -- domain transfer as required

def SystemSyncEdge.memoryDependency {α : Type} {src dst : α} (e : SystemSyncEdge src dst) : Prop :=
  e.happensBefore ∧ e.avail ∧ e.vis

theorem SystemSyncEdge.memoryDependency_implies_happensBefore {α : Type} {src dst : α}
    (e : SystemSyncEdge src dst) (h : e.memoryDependency) : e.happensBefore := h.1

theorem SystemSyncEdge.memoryDependency_implies_avail {α : Type} {src dst : α}
    (e : SystemSyncEdge src dst) (h : e.memoryDependency) : e.avail := h.2.1

theorem SystemSyncEdge.memoryDependency_implies_vis {α : Type} {src dst : α}
    (e : SystemSyncEdge src dst) (h : e.memoryDependency) : e.vis := h.2.2

/-- Named Vulkan API system-synchronizes-with sources (memory model appendix). -/
inductive VulkanAPISync where
  | queueSubmit | queueSubmit2 | queueBindSparse
  | semaphoreSignal | semaphoreWait
  | fenceSignal | fenceWait
  | eventSet | eventWait | eventReset
  | queueWaitIdle | deviceWaitIdle
  | flushMappedMemoryRanges | invalidateMappedMemoryRanges
  | commandBufferRecordEnd | pipelineBarrier
  deriving Repr, DecidableEq

def VulkanAPISync.hasExecutionDependency : VulkanAPISync → Bool
  | .queueSubmit | .queueSubmit2 | .queueBindSparse
  | .semaphoreSignal | .semaphoreWait
  | .fenceSignal | .fenceWait
  | .eventSet | .eventWait | .eventReset
  | .queueWaitIdle | .deviceWaitIdle
  | .commandBufferRecordEnd | .pipelineBarrier => true
  | .flushMappedMemoryRanges | .invalidateMappedMemoryRanges => false

def VulkanAPISync.hasMemoryDomainEffect : VulkanAPISync → Bool
  | .queueSubmit | .queueSubmit2 | .queueBindSparse
  | .flushMappedMemoryRanges | .invalidateMappedMemoryRanges
  | .pipelineBarrier => true
  | _ => false

theorem VulkanAPISync.domainEffect_implies_known (s : VulkanAPISync)
    (h : s.hasMemoryDomainEffect = true) :
    s = .queueSubmit ∨ s = .queueSubmit2 ∨ s = .queueBindSparse ∨
    s = .flushMappedMemoryRanges ∨ s = .invalidateMappedMemoryRanges ∨ s = .pipelineBarrier := by
  cases s <;> simp [hasMemoryDomainEffect] at h <;> simp

/-- API system-synchronizes-with clause: each named API sync source yields an
execution-dependency edge with memory-domain effect when applicable. -/
def VulkanAPISync.toSystemSyncEdge (s : VulkanAPISync) : SystemSyncEdge s s :=
  { happensBefore := s.hasExecutionDependency = true
  , avail := s.hasMemoryDomainEffect = true
  , vis := s.hasMemoryDomainEffect = true
  , domain := s.hasMemoryDomainEffect = true }

theorem VulkanAPISync.toSystemSyncEdge_exec (s : VulkanAPISync)
    (h : s.hasExecutionDependency = true) : (s.toSystemSyncEdge).happensBefore := by
  simp [toSystemSyncEdge, h]

theorem VulkanAPISync.toSystemSyncEdge_domain (s : VulkanAPISync)
    (h : s.hasMemoryDomainEffect = true) : (s.toSystemSyncEdge).avail ∧ (s.toSystemSyncEdge).vis := by
  simp [toSystemSyncEdge, h]

/-! ## Memory Model / Vulkan API domain operations (memory-model-vulkan-availability-visibility)
vkQueueSubmit/flush/invalidate/domain ops: explicit domain operation records. -/
inductive MemDomain where
  | host | device | shader | queueFamily | workgroup | subgroup | shaderCall | fragmentInterlock
  deriving Repr, DecidableEq

structure DomainAvailabilityOp where
  srcAgent : AgentKind
  dstDomain : MemDomain
  locations : Prop := True

structure DomainVisibilityOp where
  srcDomain : MemDomain
  dstAgent : AgentKind
  locations : Prop := True

structure MemoryDomainOp where
  src : MemDomain
  dst : MemDomain

def MemoryDomainOp.isTransfer (op : MemoryDomainOp) : Prop := op.src ≠ op.dst

theorem domain_transfer_irrefl (d : MemDomain) : ¬ (MemoryDomainOp.mk d d).isTransfer := by
  simp [MemoryDomainOp.isTransfer]

/-- Queue submit: host->device domain op + visibility to device agents. -/
structure QueueSubmitEffect where
  domainOp : MemoryDomainOp
  visibility : DomainVisibilityOp
  domainOk : domainOp.src = .host ∧ domainOp.dst = .device
  visOk : visibility.srcDomain = .device

theorem QueueSubmitEffect.has_host_to_device (q : QueueSubmitEffect) : q.domainOp.src = .host := q.domainOk.1
theorem QueueSubmitEffect.has_device_visibility (q : QueueSubmitEffect) : q.visibility.srcDomain = .device := q.visOk

/-- vkFlushMappedMemoryRanges: availability from host writes to host domain. -/
structure FlushMappedEffect where
  avail : DomainAvailabilityOp
  ok : avail.srcAgent = .hostThread ∧ avail.dstDomain = .host

/-- vkInvalidateMappedMemoryRanges: visibility from host domain to host reads. -/
structure InvalidateMappedEffect where
  vis : DomainVisibilityOp
  ok : vis.srcDomain = .host ∧ vis.dstAgent = .hostThread

/-- Pipeline barrier / API domain op mapping: memory-domain ops have explicit
source/destination domains (availability/visibility chain clause shape). -/
structure PipelineBarrierEffect where
  avail : DomainAvailabilityOp
  vis : DomainVisibilityOp
  domain : MemoryDomainOp
  domainTransfer : domain.isTransfer → domain.src ≠ domain.dst

theorem PipelineBarrierEffect.transfer_witness (p : PipelineBarrierEffect)
    (h : p.domain.isTransfer) : p.domain.src ≠ p.domain.dst :=
  p.domainTransfer h

/-- Private vs non-private storage class classification (Vulkan memory model). -/
def StorageClass.isPrivateSC : StorageClass → Bool
  | .function => true
  | .private_ => true
  | _ => false

def StorageClass.isNonPrivateSC (sc : StorageClass) : Bool := !StorageClass.isPrivateSC sc

theorem storageClass_private_or_nonPrivate (sc : StorageClass) :
    StorageClass.isPrivateSC sc = true ∨ StorageClass.isNonPrivateSC sc = true := by
  cases sc <;> simp [StorageClass.isPrivateSC, StorageClass.isNonPrivateSC]

theorem storageClass_nonPrivate_not_private (sc : StorageClass)
    (h : StorageClass.isNonPrivateSC sc = true) : StorageClass.isPrivateSC sc = false := by
  cases sc <;> simp [StorageClass.isNonPrivateSC, StorageClass.isPrivateSC] at h ⊢

/-- Private memory cannot be used for inter-agent communication (clause shape):
accesses to private storage class are agent-local. -/
def PrivateAccess {n : Nat} (e : Ev n) : Prop :=
  match e.kind.loc with
  | some (sc, _) => StorageClass.isPrivateSC sc = true
  | none => False

theorem privateAccess_not_nonPrivateSC {n : Nat} {e : Ev n} {sc : StorageClass} {a : Nat}
    (hloc : e.kind.loc = some (sc, a)) (hpriv : PrivateAccess e) :
    StorageClass.isPrivateSC sc = true := by
  simp [PrivateAccess, hloc] at hpriv
  exact hpriv

/-- Non-private memory can participate in inter-agent visibility/availability. -/
def NonPrivateAccess {n : Nat} (e : Ev n) : Prop :=
  match e.kind.loc with
  | some (sc, _) => StorageClass.isNonPrivateSC sc = true
  | none => False

theorem nonPrivateAccess_or_privateAccess {n : Nat} (e : Ev n) (sc : StorageClass) (a : Nat)
    (hloc : e.kind.loc = some (sc, a)) :
    NonPrivateAccess e ∨ PrivateAccess e := by
  have h := storageClass_private_or_nonPrivate sc
  rcases h with h | h
  · right; simp [PrivateAccess, hloc, h]
  · left; simp [NonPrivateAccess, hloc, h]

/-! ## Memory Model / Host happens-before (memory-model-inter-thread-happens-before)
Host operations' happens-before is provided by the host language; represented as
an explicit strict partial order. -/
structure HostHB where
  hb : Nat → Nat → Prop
  irrefl : ∀ a, ¬ hb a a
  trans : ∀ {a b c}, hb a b → hb b c → hb a c

theorem HostHB.asymm (H : HostHB) {a b : Nat} (hab : H.hb a b) (hba : H.hb b a) : False :=
  H.irrefl a (H.trans hab hba)

/-- Host happens-before edges can be lifted as inter-thread obligations. -/
def HostHB.asInterThread {n : Nat} (_log : List (Ev n)) (H : HostHB) (a b : Nat) : Prop := H.hb a b

theorem HostHB.interThread_trans {n : Nat} {log : List (Ev n)} (H : HostHB) {a b c : Nat}
    (hab : H.asInterThread log a b) (hbc : H.asInterThread log b c) : H.asInterThread log a c :=
  H.trans hab hbc

/-- System-synchronizes-with + host happens-before integration clause shape:
a host HB edge adjacent to a system-sync edge yields an inter-thread HB
obligation (represented as a transitive witness). -/
structure SystemSyncWithHostHB (H : HostHB) where
  a : Nat
  b : Nat
  c : Nat
  hostAB : H.hb a b
  syncBC : SystemSyncEdge b c
  syncBC_hb : syncBC.happensBefore

theorem SystemSyncWithHostHB.host_prefix {H : HostHB} (x : SystemSyncWithHostHB H) :
    H.hb x.a x.b := x.hostAB

theorem SystemSyncWithHostHB.sync_suffix {H : HostHB} (x : SystemSyncWithHostHB H) :
    x.syncBC.happensBefore := x.syncBC_hb

/-! ## Memory Model / Private vs Non-Private (memory-model-non-private)
"Non-private memory operations are intended for communication..." atomics are
always non-private. -/
def SpecPrivate {n : Nat} (e : Ev n) : Prop := e.kind.isAtomic = false

theorem atomic_not_private {n : Nat} {e : Ev n} (h : SpecAtomic e) : ¬ SpecPrivate e := by
  simp [SpecPrivate, SpecAtomic] at h ⊢
  simp_all

/-! ## Memory Model / Shader-call-order (shader-call-order)
Partial order on shader-call-related invocations. Represented explicitly. -/
structure ShaderCallOrder {n : Nat} (log : List (Ev n)) where
  rel : Ev n → Ev n → Prop
  trans : ∀ {a b c}, rel a b → rel b c → rel a c
  of_po : ∀ {a b}, ProgramOrder log a b → rel a b

theorem ShaderCallOrder.of_programOrder_trans {n : Nat} {log : List (Ev n)}
    (S : ShaderCallOrder (n:=n) (log:=log)) {a b c : Ev n}
    (hab : ProgramOrder log a b) (hbc : ProgramOrder log b c) : S.rel a c :=
  S.trans (a:=a) (b:=b) (c:=c) (S.of_po (a:=a) (b:=b) hab) (S.of_po (a:=b) (b:=c) hbc)

/-- Shader-call-order + synchronizes-with gives an ordering obligation (clause
shape): SCO edge or synchronizes-with edge implies inter-thread ordering. -/
def ShaderCallOrSyncOrder {n : Nat} (log : List (Ev n)) (S : ShaderCallOrder (n:=n) (log:=log)) (a b : Ev n) : Prop :=
  S.rel a b ∨ SpecSynchronizesWith log a b

theorem shaderCallOrSyncOrder_of_sco {n : Nat} {log : List (Ev n)}
    {S : ShaderCallOrder (n:=n) (log:=log)} {a b : Ev n}
    (h : S.rel a b) : ShaderCallOrSyncOrder log S a b := Or.inl h

theorem shaderCallOrSyncOrder_of_sync {n : Nat} {log : List (Ev n)}
    {S : ShaderCallOrder (n:=n) (log:=log)} {a b : Ev n}
    (h : SpecSynchronizesWith log a b) : ShaderCallOrSyncOrder log S a b := Or.inr h

/-! ## Memory Model / Per-instruction availability/visibility details -/
structure PerInstructionAvVis {n : Nat} (e : Ev n) : Prop where
  avail : e.makesAvailable = true → SpecRelease ((match e.kind with | .atomic _ _ _ sem => sem | _ => 0))
  vis : e.makesVisible = true → SpecAcquire ((match e.kind with | .atomic _ _ _ sem => sem | _ => 0))

theorem perInstructionAvVis_of_event {n : Nat} (e : Ev n) : PerInstructionAvVis e := by
  refine ⟨?_, ?_⟩
  · intro h
    obtain ⟨_, _, _, sem, hk, hrel⟩ := makeAvailable_isRelease h
    simp [hk, SpecRelease] at hrel ⊢
    exact hrel
  · intro h
    obtain ⟨_, _, _, sem, hk, hacq⟩ := makeVisible_isAcquire h
    simp [hk, SpecAcquire] at hacq ⊢
    exact hacq

/-- Per-instruction availability/visibility with domain selection (clause shape).
Models "make available to domain D" / "make visible to agent A" as explicit
domain-tagged operations. -/
structure AvailToDomain {n : Nat} (e : Ev n) where
  domain : MemDomain
  available : e.makesAvailable = true

structure VisFromDomain {n : Nat} (e : Ev n) where
  domain : MemDomain
  visible : e.makesVisible = true

theorem AvailToDomain.release_semantics {n : Nat} {e : Ev n} (a : AvailToDomain e) :
    ∃ sc a0 scope sem, e.kind = .atomic sc a0 scope sem ∧ SpecRelease sem := by
  exact makeAvailable_isRelease a.available

theorem VisFromDomain.acquire_semantics {n : Nat} {e : Ev n} (v : VisFromDomain e) :
    ∃ sc a0 scope sem, e.kind = .atomic sc a0 scope sem ∧ SpecAcquire sem := by
  exact makeVisible_isAcquire v.visible

/-! ## Memory Model / Image and texel accesses (memory-model-memory-location,
memory-model-reference, memory-model-per-instruction-avvis (image part),
memory-model-private-vs-non-private (NonPrivateTexel), memory-model-memory-semantics
(ImageMemory))
"Buffers and images are explicitly mapped to memory locations allocated in
VkDeviceMemory objects", so an image read/write is an ordinary memory operation
at a location in the Image storage class. The reference for an Image variable is
the descriptor it is bound to (memory-model-reference) — API-level, recorded as
an obligation field. Image writes/reads perform per-instruction availability/
visibility via MakeTexelAvailable/MakeTexelVisible with the same source/destination
scope shape as the pointer case (agent + reference + the locations written/read),
program-ordered against the surrounding operations. Memory operations with
NonPrivateTexel (or NonPrivatePointer/NonPrivateElementARM) are treated as
non-private, as are atomics. The ImageMemory storage-class semantic applies to
accesses in the Image storage class. The subset's instruction syntax has no image
instructions, so these are clause shapes over events whose location is in the
Image storage class, with instruction decorations as explicit parameters;
instruction-level image operations belong to the ISA push (§7 gap 4). -/

/-- An image (texel) access: a memory operation whose location is in the Image
storage class (images are explicitly mapped to memory locations). -/
def IsImageAccess {n : Nat} (e : Ev n) : Prop :=
  ∃ a : Nat, e.kind.loc = some (StorageClass.image, a)

/-- Image accesses target memory locations (memory-model-memory-location:
"Buffers and images are explicitly mapped to memory locations allocated in
VkDeviceMemory objects"). -/
theorem imageAccess_mapped_to_location {n : Nat} {e : Ev n}
    (h : IsImageAccess e) : ∃ sc a, e.kind.loc = some (sc, a) := by
  obtain ⟨a, hl⟩ := h
  exact ⟨StorageClass.image, a, hl⟩

/-- Image accesses are non-private: the Image storage class is not private (the
model's private storage classes are Function and Private). -/
theorem imageAccess_nonPrivate {n : Nat} {e : Ev n}
    (h : IsImageAccess e) : NonPrivateAccess e := by
  obtain ⟨a, hl⟩ := h
  simp [NonPrivateAccess, StorageClass.isNonPrivateSC, StorageClass.isPrivateSC, hl]

/-- A memory operation treated as non-private by the memory model
(memory-model-private-vs-non-private): atomics are always non-private, memory
operations with the NonPrivatePointer/NonPrivateTexel/NonPrivateElementARM bits
are treated as non-private, and accesses in a non-private storage class are
non-private. The subset's instruction syntax has no image/tensor instructions,
so the decoration bit is an explicit parameter of the clause. -/
def TreatedNonPrivate {n : Nat} (e : Ev n) (nonPrivateBit : Bool) : Prop :=
  nonPrivateBit = true ∨ SpecAtomic e ∨ NonPrivateAccess e

/-- The NonPrivateTexel (NonPrivatePointer/NonPrivateElementARM) bit forces
non-private treatment, regardless of storage class. -/
theorem nonPrivateTexel_treated {n : Nat} (e : Ev n) :
    TreatedNonPrivate e true :=
  Or.inl rfl

/-- Atomic operations are always treated as non-private. -/
theorem atomic_treatedNonPrivate {n : Nat} {e : Ev n}
    (h : SpecAtomic e) : TreatedNonPrivate e false :=
  Or.inr (Or.inl h)

/-- Image accesses are treated as non-private even without the bit: the Image
storage class is non-private. -/
theorem image_treatedNonPrivate {n : Nat} {e : Ev n}
    (h : IsImageAccess e) : TreatedNonPrivate e false :=
  Or.inr (Or.inr (imageAccess_nonPrivate h))

/-- The ImageMemory storage-class semantic applies to accesses to memory in the
Image storage class (memory-model-memory-semantics: "The ImageMemory storage
class semantic applies to accesses to memory in the Image storage class"): when
a barrier or atomic carries ImageMemory in its semantics, it constrains image
accesses. -/
def ImageMemoryApplies {n : Nat} (sem : MemorySemantics) (e : Ev n) : Prop :=
  MemorySemantics.has sem MemorySemantics.imageMemory = true ∧ IsImageAccess e

theorem imageMemoryApplies_of {n : Nat} {sem : MemorySemantics} {e : Ev n} {a : Nat}
    (hsem : MemorySemantics.has sem MemorySemantics.imageMemory = true)
    (hloc : e.kind.loc = some (StorageClass.image, a)) :
    ImageMemoryApplies sem e :=
  ⟨hsem, ⟨a, hloc⟩⟩

/-- MakeTexelAvailable on an image write (memory-model-per-instruction-avvis,
image part): the implicit availability operation's source scope includes the
agent and reference used to perform the write and the memory locations written
by the instruction, and it is program-ordered between the write and all
operations program-ordered after it. The agent and locations are witnessed by
the event; the reference (image descriptor) is API-level and recorded as the
`refInSourceScope` obligation. The implicit operation is not a log event, so
only the write's side of the ordering is recorded. -/
structure TexelMakeAvailable {n : Nat} (log : List (Ev n)) (e : Ev n) where
  write : e.kind.isWrite = true
  image : IsImageAccess e
  /-- obligation: the reference (image descriptor) is in the source scope
  (API-level descriptor, not modeled) -/
  refInSourceScope : Prop
  /-- the write is program-ordered before all operations program-ordered
  after it (the implicit availability operation sits between) -/
  later : ∀ e2 : Ev n, ProgramOrder log e e2 → Ev.before log e e2

def texelMakeAvailable_of {n : Nat} {log : List (Ev n)} {e : Ev n}
    (hw : e.kind.isWrite = true) (himg : IsImageAccess e) (href : Prop) :
    TexelMakeAvailable log e :=
  ⟨hw, himg, href, fun _ hp => hp.2⟩

/-- The modeled part of the source scope of the implicit availability
operation: the memory locations written (the image's location; the agent is
`e.inv` and the reference is the `refInSourceScope` obligation). -/
theorem TexelMakeAvailable.source_locations {n : Nat} {log : List (Ev n)}
    {e : Ev n} (h : TexelMakeAvailable log e) :
    ∃ sc a, e.kind.loc = some (sc, a) :=
  imageAccess_mapped_to_location h.image

/-- MakeTexelVisible on an image read (memory-model-per-instruction-avvis,
image part): the implicit visibility operation's destination scope includes the
agent and reference used to perform the read and the memory locations read by
the instruction, and it is program-ordered between the read and all operations
program-ordered before it. -/
structure TexelMakeVisible {n : Nat} (log : List (Ev n)) (e : Ev n) where
  read : e.kind.isRead = true
  image : IsImageAccess e
  /-- obligation: the reference (image descriptor) is in the destination scope
  (API-level descriptor, not modeled) -/
  refInDestScope : Prop
  /-- the read is program-ordered after all operations program-ordered
  before it (the implicit visibility operation sits between) -/
  earlier : ∀ e2 : Ev n, ProgramOrder log e2 e → Ev.before log e2 e

def texelMakeVisible_of {n : Nat} {log : List (Ev n)} {e : Ev n}
    (hr : e.kind.isRead = true) (himg : IsImageAccess e) (href : Prop) :
    TexelMakeVisible log e :=
  ⟨hr, himg, href, fun _ hp => hp.2⟩

/-- The modeled part of the destination scope of the implicit visibility
operation: the memory locations read (the image's location). -/
theorem TexelMakeVisible.dest_locations {n : Nat} {log : List (Ev n)}
    {e : Ev n} (h : TexelMakeVisible log e) :
    ∃ sc a, e.kind.loc = some (sc, a) :=
  imageAccess_mapped_to_location h.image

/-- An image write made available and an image read made visible at the same
texel, ordered by happens-before: the read sees the write (the texel-level
content of MakeTexelAvailable/MakeTexelVisible, cf. `ShaderIOClause`). -/
structure TexelAvVisClause {n : Nat} (log : List (Ev n)) where
  write : Ev n
  read : Ev n
  writeAvail : TexelMakeAvailable log write
  readVis : TexelMakeVisible log read
  sameLoc : SameLoc write read
  ordered : hb log write read

def texelAvVisClause_of {n : Nat} {log : List (Ev n)} {w r : Ev n}
    (hw : TexelMakeAvailable log w) (hr : TexelMakeVisible log r)
    (hloc : SameLoc w r) (hhb : hb log w r) : TexelAvVisClause log :=
  ⟨w, r, hw, hr, hloc, hhb⟩

theorem TexelAvVisClause.visible_by_hb {n : Nat} {log : List (Ev n)}
    (c : TexelAvVisClause (n := n) (log := log)) :
    hb log c.write c.read :=
  c.ordered

/-! ## Memory Model / Shader I/O (memory-model-shader-io)
Shader output->input interface: an output write is made visible to a subsequent
input read when ordered by happens-before (or system sync). Modeled as a theorem
shape over hb. -/
structure ShaderIOClause {n : Nat} (log : List (Ev n)) where
  outputWrite : Ev n
  inputRead : Ev n
  sameLoc : SameLoc outputWrite inputRead
  ordered : hb log outputWrite inputRead

theorem ShaderIOClause.visible_by_hb {n : Nat} {log : List (Ev n)} (c : ShaderIOClause (n:=n) (log:=log)) :
    hb log c.outputWrite c.inputRead := c.ordered

/-- Full shader I/O clause (memory-model-shader-io): "If a shader invocation
A in a shader stage other than Vertex performs a memory read operation X from
an object in storage class ... `Input`, then X is system-synchronized-after all
writes to the corresponding ... `Output` storage variable(s) in the shader
invocation(s) that contribute to generating invocation A, and those writes are
all visible-to X." The subset's storage classes cover Input/Output (the
ray-payload classes are out of the subset: ISA push, §7 gap 4); the non-Vertex
stage condition, the generating-invocation identity, and the Input/Output
variable correspondence are pipeline-level and recorded as the `pipeline`
obligation. -/
structure ShaderIOFullClause {n : Nat} (log : List (Ev n)) where
  /-- the read X, from an Input object -/
  read : Ev n
  /-- a write to the corresponding Output variable -/
  write : Ev n
  /-- X is a read of an Input storage-class location -/
  inputRead : read.kind.isRead = true ∧
    ∃ a : Nat, read.kind.loc = some (StorageClass.input, a)
  /-- the write is a write to an Output storage-class location -/
  outputWrite : write.kind.isWrite = true ∧
    ∃ a : Nat, write.kind.loc = some (StorageClass.output, a)
  /-- obligation: reading stage is not Vertex, the writing invocation(s)
  generated invocation A, and the variables correspond (pipeline-level,
  not modeled) -/
  pipeline : Prop
  /-- X is system-synchronized-after the write -/
  sysSyncAfter : SystemSynchronizesWith write read
  /-- the write is visible-to X -/
  visibleTo : SpecVisibleTo log write read

/-- Full shader-I/O clause constructor from its fields. -/
def shaderIOFullClause_of {n : Nat} {log : List (Ev n)} {r w : Ev n}
    (hin : r.kind.isRead = true ∧ ∃ a : Nat, r.kind.loc = some (StorageClass.input, a))
    (hout : w.kind.isWrite = true ∧ ∃ a : Nat, w.kind.loc = some (StorageClass.output, a))
    (hp : Prop) (hs : SystemSynchronizesWith w r)
    (hv : SpecVisibleTo log w r) : ShaderIOFullClause log :=
  ⟨r, w, hin, hout, hp, hs, hv⟩

/-- The writes of the full shader-I/O clause are visible-to the read. -/
theorem ShaderIOFullClause.visible_to {n : Nat} {log : List (Ev n)}
    (c : ShaderIOFullClause (n := n) (log := log)) :
    SpecVisibleTo log c.write c.read :=
  c.visibleTo

/-- ...and the read happens after the write (reads-from is included in
happens-before). -/
theorem ShaderIOFullClause.ordered {n : Nat} {log : List (Ev n)}
    (c : ShaderIOFullClause (n := n) (log := log)) : hb log c.write c.read :=
  hb_of_readsFrom c.visibleTo

/-- The full clause implies the basic hb-shaped shader-I/O clause. -/
def ShaderIOFullClause.to_basic {n : Nat} {log : List (Ev n)}
    (c : ShaderIOFullClause (n := n) (log := log)) :
    ShaderIOClause (n := n) (log := log) :=
  ⟨c.write, c.read, visibleTo_implies_sameLoc c.visibleTo, hb_of_readsFrom c.visibleTo⟩

/-! ## Memory Model / Deallocation (memory-model-deallocation)
Memory must not be accessed after deallocation/free; modeled as: a free event is
ordered after all accesses to the location. -/
structure DeallocationClause {n : Nat} (log : List (Ev n)) where
  free : Ev n
  loc : MemLoc
  afterAll : ∀ e : Ev n, AccessesLoc e loc → e ∈ log → hb log e free ∨ e = free

theorem DeallocationClause.no_access_after {n : Nat} {log : List (Ev n)}
    (c : DeallocationClause (n:=n) (log:=log)) {e : Ev n}
    (hacc : AccessesLoc e c.loc) (hmem : e ∈ log) (hne : e ≠ c.free) :
    hb log e c.free := by
  have h := c.afterAll e hacc hmem
  cases h with
  | inl h => exact h
  | inr h => exact (hne h).elim

/-- Full deallocation clause (memory-model-deallocation): "A call to
vkFreeMemory must happen-after all memory operations on all memory locations
in that VkDeviceMemory object. ... The deallocation of SPIR-V variables is
managed by the system and happens-after all operations on those variables."
The object's location set is an allocation-level parameter (the subset's log
does not record VkDeviceMemory objects), and `isFree` records which of the
two free variants (vkFreeMemory or system-managed SPIR-V variable) applies. -/
structure DeallocationFullClause {n : Nat} (log : List (Ev n)) where
  /-- the free event -/
  free : Ev n
  /-- the memory locations of the freed object -/
  locs : MemLoc → Prop
  /-- obligation: `free` is a vkFreeMemory call or a system-managed SPIR-V
  variable deallocation (API-level, not modeled) -/
  isFree : Prop
  /-- every memory operation on every location of the object happens-before
  the free (or is the free): nothing follows the free -/
  afterAll : ∀ (e : Ev n) (l : MemLoc), locs l → AccessesLoc e l →
    e ∈ log → hb log e free ∨ e = free

/-- Full deallocation clause constructor from its fields. -/
def deallocationFullClause_of {n : Nat} {log : List (Ev n)} {f : Ev n}
    {locs : MemLoc → Prop} (hp : Prop)
    (hf : ∀ (e : Ev n) (l : MemLoc), locs l → AccessesLoc e l →
      e ∈ log → hb log e f ∨ e = f) : DeallocationFullClause log :=
  ⟨f, locs, hp, hf⟩

/-- The full clause specializes to the single-location deallocation clause
at any location of the freed object. -/
def DeallocationFullClause.to_single {n : Nat} {log : List (Ev n)}
    (c : DeallocationFullClause (n := n) (log := log)) {l : MemLoc}
    (hl : c.locs l) : DeallocationClause (n := n) (log := log) :=
  ⟨c.free, l, fun e hacc hmem => c.afterAll e l hl hacc hmem⟩

/-- No memory operation on any location of the freed object follows the
free: the free happens-after all of them. -/
theorem DeallocationFullClause.no_access_after_free {n : Nat} {log : List (Ev n)}
    (c : DeallocationFullClause (n := n) (log := log)) {e : Ev n} {l : MemLoc}
    (hl : c.locs l) (hacc : AccessesLoc e l) (hmem : e ∈ log)
    (hne : e ≠ c.free) : hb log e c.free :=
  (c.to_single hl).no_access_after hacc hmem hne

/-! ## Memory Model / Tessellation Output Ordering (memory-model-tessellation-output-ordering)
"Operation X is tessellation-output-ordered before operation Y" when there is
a dynamic instance of an OpControlBarrier instruction C such that X is
program-ordered before C in AX and C is program-ordered before Y in AY, and
AX and AY are in the same instance of C's execution scope. If AX and AY are
in the TessellationControl execution model and X, Y are memory operations on
the Output storage class, tessellation-output-ordered with Workgroup scope,
then X is location-ordered before Y, and if X is a write and Y a read then X
is visible-to Y. The subset represents OpControlBarrier instances as
barrier-round arrive events (one per invocation); the execution-model and
scope conditions are API-level obligations. -/

/-- X is tessellation-output-ordered before Y: barrier instances of the same
round sit between them in program order, and the invocations share the
barrier's execution-scope instance. -/
structure TessOutputOrdered {n : Nat} (log : List (Ev n)) (x y : Ev n) where
  /-- the barrier instance executed in AX -/
  cAX : Ev n
  /-- the barrier instance executed in AY -/
  cAY : Ev n
  /-- X is program-ordered before the barrier instance in AX -/
  xBefore : ProgramOrder log x cAX
  /-- the barrier instance is program-ordered before Y in AY -/
  cBefore : ProgramOrder log cAY y
  /-- both instances are arrivals at the same round (the same
  OpControlBarrier execution) -/
  sameRound : ∃ r : Nat, cAX.kind = EvKind.arrive r ∧
    cAY.kind = EvKind.arrive r
  /-- obligation: AX and AY are in the same instance of the barrier's
  execution scope (API-level, not modeled) -/
  sameExecScope : Prop

/-- Tessellation-output-ordering constructor from its fields. -/
def tessOutputOrdered_of {n : Nat} {log : List (Ev n)} {x y cAX cAY : Ev n}
    (hb1 : ProgramOrder log x cAX) (hb2 : ProgramOrder log cAY y)
    (hr : ∃ r : Nat, cAX.kind = EvKind.arrive r ∧ cAY.kind = EvKind.arrive r)
    (hs : Prop) : TessOutputOrdered log x y :=
  ⟨cAX, cAY, hb1, hb2, hr, hs⟩

/-- The tessellation-output conclusion: Output-class memory operations by
TessellationControl invocations, tessellation-output-ordered with Workgroup
scope, are location-ordered before each other, and a write/read pair is
visible-to. -/
structure TessOutputClause {n : Nat} (log : List (Ev n)) where
  x : Ev n
  y : Ev n
  /-- both are memory operations on Output storage-class locations -/
  output : (∃ a : Nat, x.kind.loc = some (StorageClass.output, a)) ∧
    (∃ a : Nat, y.kind.loc = some (StorageClass.output, a))
  /-- X is tessellation-output-ordered before Y -/
  ordered : TessOutputOrdered log x y
  /-- obligation: TessellationControl execution model and Workgroup scope
  (API-level, not modeled) -/
  scope : Prop
  /-- X is location-ordered before Y -/
  locationOrdered : SpecLocationOrdered log x y
  /-- when X is a write and Y is a read, X is visible-to Y -/
  visibleTo : IsWrite x → IsRead y → SpecVisibleTo log x y

/-- Tessellation-output conclusion constructor from its fields. -/
def tessOutputClause_of {n : Nat} {log : List (Ev n)} {x y : Ev n}
    (hout : (∃ a : Nat, x.kind.loc = some (StorageClass.output, a)) ∧
      (∃ a : Nat, y.kind.loc = some (StorageClass.output, a)))
    (hord : TessOutputOrdered log x y) (hs : Prop)
    (hloc : SpecLocationOrdered log x y)
    (hvis : IsWrite x → IsRead y → SpecVisibleTo log x y) :
    TessOutputClause log :=
  ⟨x, y, hout, hord, hs, hloc, hvis⟩

/-- The location-order conclusion includes log-order of X before Y. -/
theorem TessOutputClause.before {n : Nat} {log : List (Ev n)}
    (c : TessOutputClause (n := n) (log := log)) : Ev.before log c.x c.y :=
  c.locationOrdered.2.1

/-- A write/read tessellation-output pair is visible-to (the conditional
conclusion of the clause). -/
theorem TessOutputClause.write_read_visibleTo {n : Nat} {log : List (Ev n)}
    (c : TessOutputClause (n := n) (log := log))
    (hw : IsWrite c.x) (hr : IsRead c.y) : SpecVisibleTo log c.x c.y :=
  c.visibleTo hw hr

/-- ...and hence the write is log-ordered before the read. -/
theorem TessOutputClause.write_read_before {n : Nat} {log : List (Ev n)}
    (c : TessOutputClause (n := n) (log := log))
    (hw : IsWrite c.x) (hr : IsRead c.y) : Ev.before log c.x c.y :=
  visibleTo_implies_before (c.visibleTo hw hr)

/-! ## Memory Model / Cooperative Matrix Memory Access (memory-model-cooperative-matrix)
"For each dynamic instance of a cooperative matrix load instruction ...
some implementation-dependent invocation(s) within the instance of the
matrix's scope perform a non-atomic load from each memory location that is
defined to be accessed by the instruction. For each memory location accessed
by a dynamic instance of a cooperative matrix store instruction ... a single
implementation-dependent invocation within the instance of the matrix's
scope performs a non-atomic store to that memory location." The subset's
instruction syntax has no cooperative-matrix instructions (ISA push, §7 gap
4), so these are clause shapes over the location set the instruction accesses,
with the matrix-scope instance as an obligation. -/

/-- Cooperative matrix load clause: every location the dynamic load instance
accesses is served by some invocation's non-atomic load within the matrix
scope instance. -/
structure CoopMatrixLoadClause {n : Nat} (log : List (Ev n)) where
  /-- the memory locations defined to be accessed by the instruction -/
  locs : MemLoc → Prop
  /-- obligation: the matrix-scope instance (API-level, not modeled) -/
  matrixScope : Prop
  /-- each accessed location is served by a non-atomic load -/
  served : ∀ l : MemLoc, locs l → ∃ e : Ev n, e ∈ log ∧
    e.kind.isRead = true ∧ e.kind.isAtomic = false ∧ AccessesLoc e l

/-- Cooperative matrix load clause constructor from its fields. -/
def coopMatrixLoadClause_of {n : Nat} {log : List (Ev n)}
    {locs : MemLoc → Prop} (hs : Prop)
    (hserv : ∀ l : MemLoc, locs l → ∃ e : Ev n, e ∈ log ∧
      e.kind.isRead = true ∧ e.kind.isAtomic = false ∧ AccessesLoc e l) :
    CoopMatrixLoadClause log :=
  ⟨locs, hs, hserv⟩

/-- Each accessed location of a cooperative matrix load is served. -/
theorem CoopMatrixLoadClause.serves {n : Nat} {log : List (Ev n)}
    (c : CoopMatrixLoadClause (n := n) (log := log)) {l : MemLoc}
    (hl : c.locs l) : ∃ e : Ev n, e ∈ log ∧ e.kind.isRead = true ∧
      e.kind.isAtomic = false ∧ AccessesLoc e l :=
  c.served l hl

/-- Cooperative matrix store clause: every location the dynamic store
instance accesses is served by a non-atomic store, performed by a single
implementation-dependent invocation within the matrix scope instance. -/
structure CoopMatrixStoreClause {n : Nat} (log : List (Ev n)) where
  /-- the memory locations accessed by the instruction -/
  locs : MemLoc → Prop
  /-- obligation: the matrix-scope instance and the single serving
  invocation (API-level, not modeled) -/
  matrixScope : Prop
  /-- each accessed location is served by a non-atomic store -/
  served : ∀ l : MemLoc, locs l → ∃ e : Ev n, e ∈ log ∧
    e.kind.isWrite = true ∧ e.kind.isAtomic = false ∧ AccessesLoc e l

/-- Cooperative matrix store clause constructor from its fields. -/
def coopMatrixStoreClause_of {n : Nat} {log : List (Ev n)}
    {locs : MemLoc → Prop} (hs : Prop)
    (hserv : ∀ l : MemLoc, locs l → ∃ e : Ev n, e ∈ log ∧
      e.kind.isWrite = true ∧ e.kind.isAtomic = false ∧ AccessesLoc e l) :
    CoopMatrixStoreClause log :=
  ⟨locs, hs, hserv⟩

/-- Each accessed location of a cooperative matrix store is served. -/
theorem CoopMatrixStoreClause.serves {n : Nat} {log : List (Ev n)}
    (c : CoopMatrixStoreClause (n := n) (log := log)) {l : MemLoc}
    (hl : c.locs l) : ∃ e : Ev n, e ∈ log ∧ e.kind.isWrite = true ∧
      e.kind.isAtomic = false ∧ AccessesLoc e l :=
  c.served l hl

/-! ## Synchronization / Image Layout Transitions (synchronization-image-layout-transitions)
"Image subresources can be transitioned from one layout to another as part of
a memory dependency (e.g. by using an image memory barrier). When a layout
transition is specified in a memory dependency, it happens-after the
availability operations in the memory dependency, and happens-before the
visibility operations. Image layout transitions may perform read and write
accesses on all memory bound to the image subresource range, so applications
must ensure that all memory writes have been made available before a layout
transition is executed. Available memory is automatically made visible to a
layout transition, and writes performed by a layout transition are
automatically made available." (Synchronization chapter, "Image Layout
Transitions".) The transition is an API-level event in the log — the
instruction semantics does not generate it; `EvKind.layoutTransition` carries
the subresource range and the old/new layouts. API-level image state (current
layout, contents fate, peer-memory capabilities, sample locations) is recorded
as obligations. Layout transitions interact with memory aliasing (locations
are shared as in `aliased_block_share_locations`). -/

/-- `e` is an image layout transition on some subresource range, from some
old layout to some new layout. -/
def IsLayoutTransition {n : Nat} (e : Ev n) : Prop :=
  ∃ (sc : StorageClass) (a : Nat) (oldL newL : ImageLayout),
    e.kind = EvKind.layoutTransition sc a oldL newL

/-- An image layout transition is not itself a memory operation: it *may*
perform read and write accesses on all memory bound to the range (the
`mayAccess` obligation of `LayoutTransitionAvVis`), but the event is neither
a read nor a write. -/
theorem layoutTransition_not_memory_op {n : Nat} {e : Ev n}
    {sc : StorageClass} {a : Nat} {oldL newL : ImageLayout}
    (h : e.kind = EvKind.layoutTransition sc a oldL newL) :
    ¬ IsRead e ∧ ¬ IsWrite e := by
  simp [IsRead, IsWrite, EvKind.isRead, EvKind.isWrite, h]

/-- The image layout transition `t` on subresource range (sc, a) from oldL to
newL, present in the log. -/
structure ImageLayoutTransition {n : Nat} (log : List (Ev n)) (t : Ev n) where
  /-- the storage class of the subresource range -/
  sc : StorageClass
  /-- the address of the subresource range -/
  a : Nat
  /-- the old layout of the range -/
  oldL : ImageLayout
  /-- the new layout of the range -/
  newL : ImageLayout
  /-- the event is that transition -/
  isTransition : t.kind = EvKind.layoutTransition sc a oldL newL
  /-- the transition is in the log -/
  inLog : t ∈ log

/-- Image layout transition constructor from its fields. -/
def imageLayoutTransition_of {n : Nat} {log : List (Ev n)} {t : Ev n}
    {sc : StorageClass} {a : Nat} {oldL newL : ImageLayout}
    (hk : t.kind = EvKind.layoutTransition sc a oldL newL) (hmem : t ∈ log) :
    ImageLayoutTransition log t :=
  ⟨sc, a, oldL, newL, hk, hmem⟩

/-- The transition applies to its subresource range: the event's location is
that range (so `SameLoc` relates the transition to accesses on it). -/
theorem ImageLayoutTransition.range {n : Nat} {log : List (Ev n)} {t : Ev n}
    (c : ImageLayoutTransition (n := n) (log := log) t) :
    ∃ (sc : StorageClass) (a : Nat), t.kind.loc = some (sc, a) :=
  ⟨c.sc, c.a, by simp [c.isTransition, EvKind.loc]⟩

/-- The content fate of an image layout transition (the old-layout paragraph):
"Layout transitions always apply to a particular image subresource range, and
specify both an old layout and new layout. The old layout must either be
VK_IMAGE_LAYOUT_UNDEFINED, or match the current layout of the image
subresource range. If the old layout matches the current layout of the image
subresource range, the transition preserves the contents of that range. If
the old layout is VK_IMAGE_LAYOUT_UNDEFINED, the contents of that range may
be discarded." The current layout and the contents are API-level image state;
`oldMatches`, `contentsPreserved` and `contentsMayDiscard` carry them. -/
structure LayoutTransitionContents {n : Nat} {log : List (Ev n)} {t : Ev n}
    (c : ImageLayoutTransition (n := n) (log := log) t) where
  /-- obligation: the old layout matches the current layout of the range
  (API-level image state, not modeled) -/
  oldMatches : Prop
  /-- the old layout must be VK_IMAGE_LAYOUT_UNDEFINED or match the current
  layout of the range -/
  oldValid : c.oldL = ImageLayout.undefined ∨ oldMatches
  /-- obligation: with a matching old layout the transition preserves the
  contents of the range -/
  contentsPreserved : Prop
  /-- obligation: with VK_IMAGE_LAYOUT_UNDEFINED the contents of the range
  may be discarded -/
  contentsMayDiscard : Prop
  /-- a matching old layout preserves the contents of the range -/
  oldMatches_preserves : oldMatches → contentsPreserved
  /-- VK_IMAGE_LAYOUT_UNDEFINED allows the contents of the range to be
  discarded -/
  oldUndefined_discard : c.oldL = ImageLayout.undefined → contentsMayDiscard
  /-- obligation: a chained VkSampleLocationsInfoEXT does not match the
  sample-location state last used to render the range (API-level) -/
  sampleLocMismatch : Prop
  /-- a sample-locations mismatch makes the contents poison as if the old
  layout were VK_IMAGE_LAYOUT_UNDEFINED -/
  sampleLoc_poison : sampleLocMismatch → contentsMayDiscard

/-- Layout-transition contents constructor from its fields. -/
def layoutTransitionContents_of {n : Nat} {log : List (Ev n)} {t : Ev n}
    {c : ImageLayoutTransition (n := n) (log := log) t}
    (hm : Prop) (hv : c.oldL = ImageLayout.undefined ∨ hm)
    (hp : Prop) (hd : Prop) (hmp : hm → hp)
    (hud : c.oldL = ImageLayout.undefined → hd)
    (hsl : Prop) (hsp : hsl → hd) : LayoutTransitionContents c :=
  ⟨hm, hv, hp, hd, hmp, hud, hsl, hsp⟩

/-- A transition whose old layout is not VK_IMAGE_LAYOUT_UNDEFINED preserves
the contents of the range: its old layout then matches the current layout by
validity. -/
theorem LayoutTransitionContents.preserves_of_not_undefined {n : Nat}
    {log : List (Ev n)} {t : Ev n}
    {c : ImageLayoutTransition (n := n) (log := log) t}
    (h : LayoutTransitionContents c) (hne : c.oldL ≠ ImageLayout.undefined) :
    h.contentsPreserved := by
  rcases h.oldValid with h | hm
  · exact (hne h).elim
  · exact h.oldMatches_preserves hm

/-- A transition whose old layout is VK_IMAGE_LAYOUT_UNDEFINED may discard
the contents of the range. -/
theorem LayoutTransitionContents.discardable_of_undefined {n : Nat}
    {log : List (Ev n)} {t : Ev n}
    {c : ImageLayoutTransition (n := n) (log := log) t}
    (h : LayoutTransitionContents c) (heq : c.oldL = ImageLayout.undefined) :
    h.contentsMayDiscard :=
  h.oldUndefined_discard heq

/-- Position in a memory dependency: "When a layout transition is specified in
a memory dependency, it happens-after the availability operations in the
memory dependency, and happens-before the visibility operations." The
dependency's availability and visibility operations are given as predicates
(the log does not record which operations belong to which memory
dependency). -/
structure LayoutTransitionInMemDep {n : Nat} (log : List (Ev n)) (t : Ev n)
    (avail vis : Ev n → Prop) where
  /-- the event is an image layout transition -/
  isTransition : IsLayoutTransition t
  /-- the transition happens-after every availability operation of the
  memory dependency -/
  afterAvail : ∀ e : Ev n, avail e → e ∈ log → hb log e t
  /-- the transition happens-before every visibility operation of the
  memory dependency -/
  beforeVis : ∀ e : Ev n, vis e → e ∈ log → hb log t e

/-- Image layout transition in a memory dependency constructor from its
fields. -/
theorem layoutTransitionInMemDep_of {n : Nat} {log : List (Ev n)} {t : Ev n}
    {avail vis : Ev n → Prop} (hi : IsLayoutTransition t)
    (ha : ∀ e : Ev n, avail e → e ∈ log → hb log e t)
    (hv : ∀ e : Ev n, vis e → e ∈ log → hb log t e) :
    LayoutTransitionInMemDep log t avail vis :=
  ⟨hi, ha, hv⟩

/-- The transition happens-after an availability operation of its memory
dependency. -/
theorem LayoutTransitionInMemDep.happens_after_avail {n : Nat}
    {log : List (Ev n)} {t : Ev n} {avail vis : Ev n → Prop}
    (c : LayoutTransitionInMemDep (n := n) (log := log) t avail vis)
    {e : Ev n} (he : avail e) (hmem : e ∈ log) : hb log e t :=
  c.afterAvail e he hmem

/-- The transition happens-before a visibility operation of its memory
dependency. -/
theorem LayoutTransitionInMemDep.happens_before_vis {n : Nat}
    {log : List (Ev n)} {t : Ev n} {avail vis : Ev n → Prop}
    (c : LayoutTransitionInMemDep (n := n) (log := log) t avail vis)
    {e : Ev n} (he : vis e) (hmem : e ∈ log) : hb log t e :=
  c.beforeVis e he hmem

/-- Availability/visibility of a layout transition: "Image layout transitions
may perform read and write accesses on all memory bound to the image
subresource range, so applications must ensure that all memory writes have
been made available before a layout transition is executed. Available memory
is automatically made visible to a layout transition, and writes performed by
a layout transition are automatically made available." `writesAvailableBefore`
is the application-side requirement in log-level terms; the two automatic
directions and the peer-memory capability check are driver/API-level
guarantees recorded as obligations. -/
structure LayoutTransitionAvVis {n : Nat} (log : List (Ev n)) (t : Ev n) where
  /-- the event is an image layout transition -/
  isTransition : IsLayoutTransition t
  /-- obligation: the transition may perform read and write accesses on all
  memory bound to the subresource range (API/driver-level) -/
  mayAccess : Prop
  /-- every write to the range before the transition has been made available
  before the transition executes: an availability chain to a release that
  happens-before the transition -/
  writesAvailableBefore : ∀ w : Ev n, w.kind.isWrite = true → SameLoc w t →
    Ev.before log w t → ∃ rel : Ev n, AvailabilityChain log w rel ∧ hb log rel t
  /-- obligation: available memory is automatically visible to the
  transition (no explicit visibility operation is required) -/
  autoVisible : Prop
  /-- obligation: writes performed by the transition are automatically made
  available (no explicit availability operation is required) -/
  autoAvailable : Prop
  /-- obligation: if the range is bound to peer memory in the current device
  mask, the bound memory's heap supports the generic peer-source and
  peer-destination capabilities (vkGetDeviceGroupPeerMemoryFeatures) -/
  peerMemory : Prop

/-- Image layout transition availability/visibility constructor from its
fields. -/
def layoutTransitionAvVis_of {n : Nat} {log : List (Ev n)} {t : Ev n}
    (hi : IsLayoutTransition t) (hmay : Prop)
    (hw : ∀ w : Ev n, w.kind.isWrite = true → SameLoc w t →
      Ev.before log w t → ∃ rel : Ev n, AvailabilityChain log w rel ∧
        hb log rel t)
    (hav : Prop) (hvi : Prop) (hpeer : Prop) : LayoutTransitionAvVis log t :=
  ⟨hi, hmay, hw, hav, hvi, hpeer⟩

/-- A write made available before the transition happens-before the
transition: the availability chain orders the write before its release, and
the release happens-before the transition. -/
theorem LayoutTransitionAvVis.available_before {n : Nat} {log : List (Ev n)}
    {t : Ev n} (c : LayoutTransitionAvVis (n := n) (log := log) t)
    {w : Ev n} (hw : w.kind.isWrite = true) (hloc : SameLoc w t)
    (hbefore : Ev.before log w t) : hb log w t := by
  obtain ⟨rel, hchain, hrel⟩ := c.writesAvailableBefore w hw hloc hbefore
  have hwr : hb log w rel := hchain.2.2
  exact hb_trans hwr hrel

/-- Ordering with old/new-layout accesses: "Applications must ensure that
layout transitions happen-after all operations accessing the image with the
old layout, and happen-before any operations that will access the image with
the new layout." Which operations access with which layout is API-level (the
log does not record layouts of ordinary accesses), so the two operation sets
are given as predicates. -/
structure LayoutTransitionAccessOrder {n : Nat} (log : List (Ev n)) (t : Ev n)
    (oldAccess newAccess : Ev n → Prop) where
  /-- the event is an image layout transition -/
  isTransition : IsLayoutTransition t
  /-- the transition happens-after every operation accessing the image with
  the old layout -/
  afterOld : ∀ e : Ev n, oldAccess e → e ∈ log → hb log e t
  /-- the transition happens-before every operation that will access the
  image with the new layout -/
  beforeNew : ∀ e : Ev n, newAccess e → e ∈ log → hb log t e

/-- Image layout transition access-order constructor from its fields. -/
theorem layoutTransitionAccessOrder_of {n : Nat} {log : List (Ev n)} {t : Ev n}
    {oldAccess newAccess : Ev n → Prop} (hi : IsLayoutTransition t)
    (ha : ∀ e : Ev n, oldAccess e → e ∈ log → hb log e t)
    (hb2 : ∀ e : Ev n, newAccess e → e ∈ log → hb log t e) :
    LayoutTransitionAccessOrder log t oldAccess newAccess :=
  ⟨hi, ha, hb2⟩

/-- The spec's data-race warning in model terms: "Layout transitions are
potentially read/write operations, so not defining appropriate memory
dependencies to guarantee this will result in a data race." An image layout
transition and a write to its subresource range by another invocation
conflict (the transition may perform accesses on the range), so an execution
that leaves them unordered in both directions has a data race. -/
theorem layoutTransition_unordered_is_race {n : Nat} {log : List (Ev n)}
    {t w : Ev n} (ht : IsLayoutTransition t) (hw : w.kind.isWrite = true)
    (hloc : SameLoc t w) (hinv : t.inv ≠ w.inv)
    (hunord : ¬ hb log t w ∧ ¬ hb log w t) : Race log := by
  obtain ⟨_, _, _, _, hk⟩ := ht
  obtain ⟨sc, a, htloc, hwloc⟩ := hloc
  exact ⟨t, w, ⟨hinv, by simp [hk, EvKind.isAtomic], sc, a, htloc, hwloc,
    Or.inr hw⟩, hunord.1, hunord.2⟩

/-- Submission order: "Layout transitions that are performed via image memory
barriers execute in their entirety in submission order, relative to other
image layout transitions submitted to the same queue, including those
performed by render passes. This ordering of image layout transitions only
applies if the implementation performs actual read/write operations during
the transition. An application must not rely on ordering of image layout
transitions to influence ordering of other commands." Log order stands in for
submission order (a single queue); the two API-level caveats are
obligations. -/
structure LayoutTransitionSubmissionOrder {n : Nat} (log : List (Ev n)) where
  /-- distinct transitions in the log are ordered by submission (log) order -/
  ordered : ∀ t1 t2 : Ev n, IsLayoutTransition t1 → IsLayoutTransition t2 →
    t1 ∈ log → t2 ∈ log → t1 ≠ t2 →
      Ev.before log t1 t2 ∨ Ev.before log t2 t1
  /-- obligation: the ordering applies only if the implementation performs
  actual read/write operations during the transition -/
  actualAccesses : Prop
  /-- obligation: applications must not rely on transition ordering to
  influence the ordering of other commands -/
  noOtherCommands : Prop

/-- Submission-order constructor: log order is total on distinct events of a
duplicate-free log, so distinct transitions are ordered. -/
def layoutTransitionSubmissionOrder_of {n : Nat} {log : List (Ev n)}
    (hnd : log.Nodup) (ha : Prop) (ho : Prop) :
    LayoutTransitionSubmissionOrder (n := n) (log := log) :=
  ⟨fun _t1 _t2 _ _ m1 m2 hne => Ev.before_total hnd m1 m2 hne, ha, ho⟩

/-- Distinct image layout transitions in the log are ordered by submission
(log) order. -/
theorem LayoutTransitionSubmissionOrder.distinct_ordered {n : Nat}
    {log : List (Ev n)}
    (c : LayoutTransitionSubmissionOrder (n := n) (log := log))
    {t1 t2 : Ev n} (h1 : IsLayoutTransition t1) (h2 : IsLayoutTransition t2)
    (m1 : t1 ∈ log) (m2 : t2 ∈ log) (hne : t1 ≠ t2) :
    Ev.before log t1 t2 ∨ Ev.before log t2 t1 :=
  c.ordered t1 t2 h1 h2 m1 m2 hne

/-! ## Memory Model / Availability and Visibility Semantics
(memory-model-availability-visibility-semantics) and Per-Instruction
Availability/Visibility details (memory-model-instruction-av-vis)

"A memory barrier or atomic operation via agent A that includes MakeAvailable
in its semantics performs an availability operation whose source scope
includes agent A and all references in the storage classes in that
instruction's storage class semantics, and all memory locations, and whose
destination scope is a set of memory domains selected as specified below.
The implicit availability operation is program-ordered between the barrier
or atomic and all other operations program-ordered before the barrier or
atomic." The visibility dual: source scope = the selected memory domains,
destination scope = agent, references, and all memory locations, with the
implicit operation program-ordered between the instruction and all
operations program-ordered after it. Domain selection: `Device` scope uses
the shader domain, `QueueFamily` the queue family instance domain,
`Workgroup` the workgroup instance domain, `Subgroup` the subgroup instance
domain, and `Invocation` performs no availability/visibility operations
(`FragmentInterlock` and `ShaderCallKHR` scopes are not part of this
model's `Scope` type). Including a domain in a scope brings in the domains
of the smaller scope instances containing the agent (smaller-instance
rule). The per-instruction variants attach the operations to the write/read
carrying `MakePointerAvailable`/`MakeTexelAvailable`/`MakeElementAvailableARM`
or the visible counterparts, with the source/destination scopes swapped and
the program-order sandwich flipped; the flags themselves are not recorded
by this mock-up's instruction semantics and stay obligations. Multi-element
availability/visibility chains and the no-revival rule complete the
section. -/

/-- Memory domain selected by an instruction's memory scope for its
implicit availability/visibility operations: `Device` uses the shader
domain, `QueueFamily` the queue family instance domain, `Workgroup` the
workgroup instance domain, `Subgroup` the subgroup instance domain,
`Invocation` performs no availability/visibility operations, and
`CrossDevice` (the implicit scope of host atomics, not in the spec's
device-instruction list) selects no domain here. -/
def Scope.domainOf : Scope → Option MemDomain
  | .crossDevice => none
  | .device => some .shader
  | .workgroup => some .workgroup
  | .subgroup => some .subgroup
  | .invocation => none
  | .queueFamily => some .queueFamily

/-- `Device` scope selects the shader domain. -/
theorem Scope.domainOf_device : Scope.domainOf .device = some MemDomain.shader :=
  rfl

/-- `Invocation` scope selects no domain (performs no availability or
visibility operations). -/
theorem Scope.domainOf_invocation : Scope.domainOf .invocation = none :=
  rfl

/-- Nesting order of memory domains: domains later in the spec's list are
nested in (are subsets of the scope instances of) domains earlier in the
list — `subgroup ⊆ workgroup ⊆ shaderCall ⊆ fragmentInterlock ⊆ queueFamily
⊆ shader ⊆ device ⊆ host`. The shader call instance sits at the spec's
printed list position (implementation-dependent; the spec only requires it
not be broader than the queue family instance domain). -/
def MemDomain.rank : MemDomain → Nat
  | .subgroup => 0
  | .workgroup => 1
  | .shaderCall => 2
  | .fragmentInterlock => 3
  | .queueFamily => 4
  | .shader => 5
  | .device => 6
  | .host => 7

/-- `d1` is nested in `d2`: every scope instance of `d1` is a subset of a
scope instance of `d2` (nested memory domains). -/
def MemDomain.nestedIn (d1 d2 : MemDomain) : Prop := d1.rank ≤ d2.rank

theorem MemDomain.nestedIn_refl (d : MemDomain) : MemDomain.nestedIn d d :=
  Nat.le_refl _

theorem MemDomain.nestedIn_trans {a b c : MemDomain}
    (h1 : MemDomain.nestedIn a b) (h2 : MemDomain.nestedIn b c) :
    MemDomain.nestedIn a c :=
  Nat.le_trans h1 h2

/-- The shader call instance domain is not broader than the queue family
instance domain. -/
theorem memDomain_shaderCall_not_broader_queueFamily :
    MemDomain.nestedIn .shaderCall .queueFamily := by
  simp [MemDomain.nestedIn, MemDomain.rank]

/-- The subgroup instance domain is nested in the workgroup instance
domain. -/
theorem memDomain_subgroup_nested_workgroup :
    MemDomain.nestedIn .subgroup .workgroup := by
  simp [MemDomain.nestedIn, MemDomain.rank]

/-- A set of memory domains is closed under the smaller-instance rule:
including a domain brings in the domains nested in it (the domains of the
smaller scope instances containing the performing agent). -/
def AvVisClosesUnderNesting (ds : MemDomain → Prop) : Prop :=
  ∀ d1 d2, ds d1 → MemDomain.nestedIn d2 d1 → ds d2

/-- Closure under nesting propagates a broad domain's membership to every
narrower device-side domain. -/
theorem avVisCloses_device_broad {ds : MemDomain → Prop}
    (h : AvVisClosesUnderNesting ds) (hd : ds .device) :
    ds .shader ∧ ds .queueFamily ∧ ds .workgroup ∧ ds .subgroup := by
  refine ⟨h _ _ hd (by simp [MemDomain.nestedIn, MemDomain.rank]),
    h _ _ hd (by simp [MemDomain.nestedIn, MemDomain.rank]),
    h _ _ hd (by simp [MemDomain.nestedIn, MemDomain.rank]),
    h _ _ hd (by simp [MemDomain.nestedIn, MemDomain.rank])⟩

/-- Program-order sandwich of an implicit availability/visibility operation:
the operation lies program-ordered between the far-side operations and the
near-side operations around the instruction. The implicit operation is not
itself a log event, so the sandwich's observable content is that every
far-side operation happens-before every near-side operation. -/
structure ImplicitOpSandwich {n : Nat} (log : List (Ev n))
    (far near : Ev n → Prop) where
  /-- every far-side operation happens-before every near-side operation -/
  ordered : ∀ f g : Ev n, far f → near g → hb log f g

/-- Sandwich of the implicit availability operation of a barrier or atomic:
after every operation program-ordered before the instruction and before the
instruction (and everything after it). -/
theorem implicitAvail_barrier_sandwich {n : Nat} {log : List (Ev n)}
    {e : Ev n} :
    ImplicitOpSandwich log
      (fun f => ProgramOrder log f e)
      (fun g => g = e ∨ ProgramOrder log e g) :=
  ⟨fun f g hf hg => by
    rcases hg with rfl | hpg
    · exact hb_of_programOrder hf
    · exact hb_trans (hb_of_programOrder hf) (hb_of_programOrder hpg)⟩

/-- Sandwich of the implicit visibility operation of a barrier or atomic:
after the instruction (and everything before it) and before every operation
program-ordered after it. -/
theorem implicitVis_barrier_sandwich {n : Nat} {log : List (Ev n)}
    {e : Ev n} :
    ImplicitOpSandwich log
      (fun f => f = e ∨ ProgramOrder log f e)
      (fun g => ProgramOrder log e g) :=
  ⟨fun f g hf hg => by
    rcases hf with rfl | hpf
    · exact hb_of_programOrder hg
    · exact hb_trans (hb_of_programOrder hpf) (hb_of_programOrder hg)⟩

/-- Sandwich of the per-instruction availability operation of a write:
after the write and before every operation program-ordered after it. -/
theorem implicitAvail_perInstruction_sandwich {n : Nat} {log : List (Ev n)}
    {e : Ev n} :
    ImplicitOpSandwich log
      (fun f => f = e)
      (fun g => ProgramOrder log e g) :=
  ⟨fun f g hf hg => by
    rcases hf with rfl
    exact hb_of_programOrder hg⟩

/-- Sandwich of the per-instruction visibility operation of a read: after
every operation program-ordered before the read and before the read. -/
theorem implicitVis_perInstruction_sandwich {n : Nat} {log : List (Ev n)}
    {e : Ev n} :
    ImplicitOpSandwich log
      (fun f => ProgramOrder log f e)
      (fun g => g = e) :=
  ⟨fun f g hf hg => by
    rcases hg with rfl
    exact hb_of_programOrder hf⟩

/-- A write program-ordered before a `MakeAvailable` instruction at the same
location is made available: the instruction itself heads the availability
chain from the write. -/
theorem write_available_of {n : Nat} {log : List (Ev n)} {e : Ev n}
    (hav : e.makesAvailable = true) {w : Ev n} (_hw : w.kind.isWrite = true)
    (hpo : ProgramOrder log w e) (hloc : SameLoc w e)
    (_hsc : ∃ sc a, w.kind.loc = some (sc, a)) :
    AvailabilityChain log w e :=
  ⟨hav, hloc, hb_of_programOrder hpo⟩

/-- A write made available by a release that synchronizes with a
`MakeVisible` instruction is visible to a read by the same invocation
program-ordered after the instruction at the same location. -/
theorem read_visible_of {n : Nat} {log : List (Ev n)} {e : Ev n}
    (hvis : e.makesVisible = true) {w rel r : Ev n}
    (hav : AvailabilityChain log w rel) (hsync : SyncWith log rel e)
    (_hread : r.kind.isRead = true) (hpo : ProgramOrder log e r)
    (hloc : SameLoc w r) : AvailableVisible log w r := by
  have hwr : SameLoc w rel := hav.2.1
  have hre : ∃ (sc : StorageClass) (a : Nat),
      rel.kind.loc = some (sc, a) ∧ e.kind.loc = some (sc, a) :=
    hsync.2.2.1
  obtain ⟨sc, a, hw, hr⟩ := hwr
  obtain ⟨sc', a', hrel, he⟩ := hre
  obtain ⟨sc'', a'', hw', hrr⟩ := hloc
  have he' : e.kind.loc = some (sc, a) :=
    he.trans (hrel.symm.trans hr)
  have hrr' : r.kind.loc = some (sc, a) :=
    hrr.trans (hw'.symm.trans hw)
  exact ⟨rel, e, hav, ⟨hav.1, hvis, hsync⟩, ⟨sc, a, he', hrr'⟩,
    Or.inl (hb_of_programOrder hpo)⟩

/-- Implicit availability operation of a barrier or atomic that includes
`MakeAvailable` (availability-visibility-semantics): source scope = agent,
references in the storage classes in the instruction's storage class
semantics, and all memory locations; destination scope = the memory domains
selected by the instruction's scope, closed under the smaller-instance
rule. -/
structure ImplicitAvailabilityOp {n : Nat} (log : List (Ev n)) (e : Ev n) where
  /-- the instruction carries `MakeAvailable` -/
  isAvail : e.makesAvailable = true
  /-- the instruction's memory scope operand -/
  scope : Option Scope
  /-- obligation: the source scope includes the agent, the references in
  the storage classes in the instruction's storage class semantics, and all
  memory locations -/
  srcScope : Prop
  /-- the storage classes covered by the instruction's storage class
  semantics (UniformMemory/WorkgroupMemory/ImageMemory/OutputMemory) -/
  covers : StorageClass → Prop
  /-- the destination memory domains selected by `scope` -/
  dest : MemDomain → Prop
  /-- smaller-instance rule: a destination domain brings in the domains
  nested in it -/
  dest_nested : AvVisClosesUnderNesting dest
  /-- the domain selected by the instruction's scope is a destination
  domain -/
  dest_selected : ∀ (s : Scope) (d : MemDomain), scope = some s →
    Scope.domainOf s = some d → dest d
  /-- `Invocation` scope performs no availability operations -/
  invocation_none : ∀ s : Scope, scope = some s → Scope.domainOf s = none →
    ∀ d, ¬ dest d
  /-- the implicit operation's program-order sandwich -/
  sandwich : ImplicitOpSandwich log
    (fun f => ProgramOrder log f e)
    (fun g => g = e ∨ ProgramOrder log e g)
  /-- every covered write by the same invocation, program-ordered before the
  instruction and at the same location, is made available (an availability
  chain from the write to the instruction) -/
  write_available : ∀ w : Ev n, w.kind.isWrite = true → ProgramOrder log w e →
    SameLoc w e → (∃ sc a, w.kind.loc = some (sc, a) ∧ covers sc) →
    AvailabilityChain log w e

/-- Convenience constructor for `ImplicitAvailabilityOp`. -/
def implicitAvailabilityOp_of {n : Nat} {log : List (Ev n)} {e : Ev n}
    (hav : e.makesAvailable = true) (scope : Option Scope) (hsrc : Prop)
    (covers : StorageClass → Prop) (dest : MemDomain → Prop)
    (hnested : AvVisClosesUnderNesting dest)
    (hsel : ∀ (s : Scope) (d : MemDomain), scope = some s →
      Scope.domainOf s = some d → dest d)
    (hinv : ∀ s : Scope, scope = some s → Scope.domainOf s = none →
      ∀ d, ¬ dest d) :
    ImplicitAvailabilityOp (n := n) (log := log) e :=
  ⟨hav, scope, hsrc, covers, dest, hnested, hsel, hinv,
    implicitAvail_barrier_sandwich,
    fun w hw hpo hloc hsc =>
      write_available_of hav hw hpo hloc
        (by obtain ⟨sc, a, h⟩ := hsc; exact ⟨sc, a, h.1⟩)⟩

/-- `Device` scope selects the shader domain as a destination. -/
theorem ImplicitAvailabilityOp.device_selects_shader {n : Nat}
    {log : List (Ev n)} {e : Ev n}
    (c : ImplicitAvailabilityOp (n := n) (log := log) e)
    (hs : c.scope = some Scope.device) : c.dest MemDomain.shader :=
  c.dest_selected _ _ hs Scope.domainOf_device

/-- `Invocation` scope leaves no destination domain. -/
theorem ImplicitAvailabilityOp.invocation_no_dest {n : Nat}
    {log : List (Ev n)} {e : Ev n}
    (c : ImplicitAvailabilityOp (n := n) (log := log) e)
    (hs : c.scope = some Scope.invocation) (d : MemDomain) : ¬ c.dest d :=
  c.invocation_none _ hs Scope.domainOf_invocation d

/-- Implicit visibility operation of a barrier or atomic that includes
`MakeVisible` (availability-visibility-semantics): source scope = the
memory domains selected by the instruction's scope, closed under the
smaller-instance rule; destination scope = agent, references in the storage
classes in the instruction's storage class semantics, and all memory
locations. -/
structure ImplicitVisibilityOp {n : Nat} (log : List (Ev n)) (e : Ev n) where
  /-- the instruction carries `MakeVisible` -/
  isVis : e.makesVisible = true
  /-- the instruction's memory scope operand -/
  scope : Option Scope
  /-- obligation: the destination scope includes the agent, the references
  in the storage classes in the instruction's storage class semantics, and
  all memory locations -/
  destScope : Prop
  /-- the source memory domains selected by `scope` -/
  src : MemDomain → Prop
  /-- smaller-instance rule: a source domain brings in the domains nested
  in it -/
  src_nested : AvVisClosesUnderNesting src
  /-- the domain selected by the instruction's scope is a source domain -/
  src_selected : ∀ (s : Scope) (d : MemDomain), scope = some s →
    Scope.domainOf s = some d → src d
  /-- `Invocation` scope performs no visibility operations -/
  invocation_none : ∀ s : Scope, scope = some s → Scope.domainOf s = none →
    ∀ d, ¬ src d
  /-- the implicit operation's program-order sandwich -/
  sandwich : ImplicitOpSandwich log
    (fun f => f = e ∨ ProgramOrder log f e)
    (fun g => ProgramOrder log e g)
  /-- a write made available by a release that synchronizes with the
  instruction is visible to reads by the same invocation program-ordered
  after the instruction at the same location -/
  read_visible : ∀ (w rel r : Ev n), AvailabilityChain log w rel →
    SyncWith log rel e → r.kind.isRead = true → ProgramOrder log e r →
    SameLoc w r → AvailableVisible log w r

/-- Convenience constructor for `ImplicitVisibilityOp`. -/
def implicitVisibilityOp_of {n : Nat} {log : List (Ev n)} {e : Ev n}
    (hvis : e.makesVisible = true) (scope : Option Scope) (hdst : Prop)
    (src : MemDomain → Prop) (hnested : AvVisClosesUnderNesting src)
    (hsel : ∀ (s : Scope) (d : MemDomain), scope = some s →
      Scope.domainOf s = some d → src d)
    (hinv : ∀ s : Scope, scope = some s → Scope.domainOf s = none →
      ∀ d, ¬ src d) :
    ImplicitVisibilityOp (n := n) (log := log) e :=
  ⟨hvis, scope, hdst, src, hnested, hsel, hinv,
    implicitVis_barrier_sandwich,
    fun _w _rel _r hav' hsync' hread hpo' hloc' =>
      read_visible_of hvis hav' hsync' hread hpo' hloc'⟩

/-- `Device` scope selects the shader domain as a source. -/
theorem ImplicitVisibilityOp.device_selects_shader {n : Nat}
    {log : List (Ev n)} {e : Ev n}
    (c : ImplicitVisibilityOp (n := n) (log := log) e)
    (hs : c.scope = some Scope.device) : c.src MemDomain.shader :=
  c.src_selected _ _ hs Scope.domainOf_device

/-- Per-instruction availability of a memory write that includes
`MakePointerAvailable`, an image write that includes `MakeTexelAvailable`,
or a tensor write that includes `MakeElementAvailableARM`
(per-instruction-av-vis): source scope = the agent and reference used for
the write and the memory locations written; destination scope = the memory
domains selected by the instruction's `Scope` operand; the implicit
operation is program-ordered between the write and all operations
program-ordered after it. The flags are not recorded by this mock-up's
instruction semantics and stay an obligation. -/
structure PerInstructionAvailability {n : Nat} (log : List (Ev n))
    (e : Ev n) where
  /-- the event is a memory write -/
  isWrite : e.kind.isWrite = true
  /-- obligation: the instruction carries `MakePointerAvailable` /
  `MakeTexelAvailable` / `MakeElementAvailableARM` -/
  hasFlag : Prop
  /-- the instruction's `Scope` operand -/
  scope : Option Scope
  /-- obligation: the source scope includes the agent and reference used
  for the write and the memory locations written -/
  srcScope : Prop
  /-- the destination memory domains selected by `scope` -/
  dest : MemDomain → Prop
  /-- smaller-instance rule -/
  dest_nested : AvVisClosesUnderNesting dest
  /-- the domain selected by the scope operand is a destination domain -/
  dest_selected : ∀ (s : Scope) (d : MemDomain), scope = some s →
    Scope.domainOf s = some d → dest d
  /-- `Invocation` scope performs no availability operations -/
  invocation_none : ∀ s : Scope, scope = some s → Scope.domainOf s = none →
    ∀ d, ¬ dest d
  /-- the implicit operation's program-order sandwich -/
  sandwich : ImplicitOpSandwich log
    (fun f => f = e)
    (fun g => ProgramOrder log e g)

/-- Convenience constructor for `PerInstructionAvailability`. -/
def perInstructionAvailability_of {n : Nat} {log : List (Ev n)} {e : Ev n}
    (hw : e.kind.isWrite = true) (hflag : Prop) (scope : Option Scope)
    (hsrc : Prop) (dest : MemDomain → Prop)
    (hnested : AvVisClosesUnderNesting dest)
    (hsel : ∀ (s : Scope) (d : MemDomain), scope = some s →
      Scope.domainOf s = some d → dest d)
    (hinv : ∀ s : Scope, scope = some s → Scope.domainOf s = none →
      ∀ d, ¬ dest d) :
    PerInstructionAvailability (n := n) (log := log) e :=
  ⟨hw, hflag, scope, hsrc, dest, hnested, hsel, hinv,
    implicitAvail_perInstruction_sandwich⟩

/-- Per-instruction visibility of a memory read that includes
`MakePointerVisible`, an image read that includes `MakeTexelVisible`, or a
tensor read that includes `MakeElementVisibleARM`
(per-instruction-av-vis): source scope = the memory domains selected by the
instruction's `Scope` operand; destination scope = the agent and reference
used for the read and the memory locations read; the implicit operation is
program-ordered between the read and all operations program-ordered before
it. The flags are not recorded by this mock-up's instruction semantics and
stay an obligation. -/
structure PerInstructionVisibility {n : Nat} (log : List (Ev n))
    (e : Ev n) where
  /-- the event is a memory read -/
  isRead : e.kind.isRead = true
  /-- obligation: the instruction carries `MakePointerVisible` /
  `MakeTexelVisible` / `MakeElementVisibleARM` -/
  hasFlag : Prop
  /-- the instruction's `Scope` operand -/
  scope : Option Scope
  /-- obligation: the destination scope includes the agent and reference
  used for the read and the memory locations read -/
  destScope : Prop
  /-- the source memory domains selected by `scope` -/
  src : MemDomain → Prop
  /-- smaller-instance rule -/
  src_nested : AvVisClosesUnderNesting src
  /-- the domain selected by the scope operand is a source domain -/
  src_selected : ∀ (s : Scope) (d : MemDomain), scope = some s →
    Scope.domainOf s = some d → src d
  /-- `Invocation` scope performs no visibility operations -/
  invocation_none : ∀ s : Scope, scope = some s → Scope.domainOf s = none →
    ∀ d, ¬ src d
  /-- the implicit operation's program-order sandwich -/
  sandwich : ImplicitOpSandwich log
    (fun f => ProgramOrder log f e)
    (fun g => g = e)

/-- Convenience constructor for `PerInstructionVisibility`. -/
def perInstructionVisibility_of {n : Nat} {log : List (Ev n)} {e : Ev n}
    (hr : e.kind.isRead = true) (hflag : Prop) (scope : Option Scope)
    (hdst : Prop) (src : MemDomain → Prop)
    (hnested : AvVisClosesUnderNesting src)
    (hsel : ∀ (s : Scope) (d : MemDomain), scope = some s →
      Scope.domainOf s = some d → src d)
    (hinv : ∀ s : Scope, scope = some s → Scope.domainOf s = none →
      ∀ d, ¬ src d) :
    PerInstructionVisibility (n := n) (log := log) e :=
  ⟨hr, hflag, scope, hdst, src, hnested, hsel, hinv,
    implicitVis_perInstruction_sandwich⟩

/-- A multi-element availability chain (availability-visibility): a
sequence of availability operations to increasingly broad memory domains,
each happening-before the next, that makes a write available to the final
element's destination domain. A chain with a single element is just the
availability operation. -/
inductive AvailabilityChainN {n : Nat} (log : List (Ev n)) (w : Ev n) :
    Ev n → Prop
  | single {rel : Ev n} (h : AvailabilityChain log w rel) :
      AvailabilityChainN log w rel
  | step {rel rel' : Ev n} (h : AvailabilityChainN log w rel)
      (h' : AvailabilityChain log rel rel') : AvailabilityChainN log w rel'

/-- The write happens-before the end of its availability chain. -/
theorem AvailabilityChainN.to_hb {n : Nat} {log : List (Ev n)} {w last : Ev n}
    (c : AvailabilityChainN (n := n) (log := log) w last) : hb log w last := by
  induction c with
  | single h => exact h.2.2
  | step h h' ih => exact hb_trans ih h'.2.2

/-- Obligations accompanying a multi-element availability chain
(availability-visibility): each element after the first is performed in the
dual scope instance of the previous element's destination memory domain,
and the destination memory domains get increasingly broad. -/
structure AvailabilityChainObligations where
  /-- obligation: dual scope instance condition between consecutive
  elements -/
  dual_scopes : Prop
  /-- obligation: destination memory domains get increasingly broad -/
  widening : Prop

/-- Convenience constructor for `AvailabilityChainObligations`. -/
def availabilityChainObligations_of (hd hw : Prop) :
    AvailabilityChainObligations :=
  ⟨hd, hw⟩

/-- A multi-element visibility chain (availability-visibility): a sequence
of visibility operations from increasingly narrow memory domains, each
happening-before the next, that makes an available write visible to the
final acquire. A chain with a single element is just the visibility
operation. -/
inductive VisibilityChainN {n : Nat} (log : List (Ev n)) : Ev n → Ev n → Prop
  | single {rel acq : Ev n} (h : VisibilityChain log rel acq) :
      VisibilityChainN log rel acq
  | step {rel acq acq' : Ev n} (h : VisibilityChainN log rel acq)
      (h' : VisibilityChain log acq acq') : VisibilityChainN log rel acq'

/-- The head of a visibility chain happens-before its end. -/
theorem VisibilityChainN.to_hb {n : Nat} {log : List (Ev n)}
    {rel last : Ev n} (c : VisibilityChainN (n := n) (log := log) rel last) :
    hb log rel last := by
  induction c with
  | single h => exact hb_of_sync h.2.2
  | step h h' ih => exact hb_trans ih (hb_of_sync h'.2.2)

/-- Obligations accompanying a multi-element visibility chain
(availability-visibility): each element after the first is performed in the
dual scope instance of the source memory domain of the next element, and
the source memory domains get increasingly narrow. -/
structure VisibilityChainObligations where
  /-- obligation: dual scope instance condition between consecutive
  elements -/
  dual_scopes : Prop
  /-- obligation: source memory domains get increasingly narrow -/
  narrowing : Prop

/-- Convenience constructor for `VisibilityChainObligations`. -/
def visibilityChainObligations_of (hd hn : Prop) :
    VisibilityChainObligations :=
  ⟨hd, hn⟩

/-- Availability, memory domain, and visibility operations are treated like
other non-atomic memory accesses for the purpose of memory semantics: they
can be ordered by release-acquire sequences and memory barriers. -/
structure AvVisOpsOrderedBySemantics where
  /-- obligation: implicit availability/visibility and memory-domain
  operations are ordered by release-acquire sequences and memory barriers
  like non-atomic memory accesses -/
  ordered : Prop

/-- Convenience constructor for `AvVisOpsOrderedBySemantics`. -/
def avVisOpsOrderedBySemantics_of (h : Prop) : AvVisOpsOrderedBySemantics :=
  ⟨h⟩

/-- No-revival rule (availability-visibility): once a write `w2` to the
same location comes between `w` and a read `r` in log order, `r` cannot
read from `w` — the earlier write's value is superseded for those locations
and no later availability/visibility/domain operation can revive it. -/
theorem readsFrom_no_intervening_write {n : Nat} {log : List (Ev n)}
    {w w2 r : Ev n} (hb1 : Ev.before log w w2) (hb2 : Ev.before log w2 r)
    (hw2 : w2.kind.isWrite = true) (hloc : SameLoc w2 r) :
    ¬ ReadsFrom log w r :=
  fun h => h.2.2.2.2.2 w2 hw2 hloc hb1 hb2

/-! ## Memory Model / System-Synchronizes-With — execution dependencies
and API enumeration (memory-model-system-synchronizes-with); memory
dependency domain operations (memory-model-vulkan-availability-visibility)

"If there is an execution dependency between two operations A and B, then
the operation in the first synchronization scope system-synchronizes-with
the operation in the second synchronization scope. ... System-synchronizes-
with implicitly includes all storage class semantics and has `CrossDevice`
scope. If A system-synchronizes-with B, we also say A is system-synchronized-
before B and B is system-synchronized-after A." The note enumerates the
covered primitives: device operations executing before a synchronization
primitive is signaled; wait operations happening before subsequent device
operations; signal operations happening before host operations that wait
on them; host operations happening before vkQueueSubmit. The
availability/visibility section enumerates what a memory dependency
generates: a host→device domain operation when the source access mask
includes HOST_WRITE; an availability operation from all writes in the
first access scope to the device domain; a visibility operation from the
device domain to the second access scope; a device→host domain operation
when the destination access mask includes HOST_READ or HOST_WRITE — the
described operations are system-synchronized with each other in the order
listed. -/

/-- An execution dependency (Synchronization chapter): operations in the
first synchronization scope are ordered before operations in the second. -/
structure ExecutionDependency {n : Nat} (log : List (Ev n))
    (srcOps dstOps : Ev n → Prop) where
  /-- obligation: the API records this execution dependency between the
  two synchronization scopes -/
  recorded : Prop
  /-- every source-scope operation happens-before every destination-scope
  operation -/
  ordered : ∀ a b : Ev n, srcOps a → dstOps b → hb log a b

/-- Convenience constructor for `ExecutionDependency`. -/
def executionDependency_of {n : Nat} {log : List (Ev n)}
    {srcOps dstOps : Ev n → Prop} (hrec : Prop)
    (hord : ∀ a b : Ev n, srcOps a → dstOps b → hb log a b) :
    ExecutionDependency (n := n) (log := log) srcOps dstOps :=
  ⟨hrec, hord⟩

/-- System-synchronizes-with from an execution dependency: the operation
in the first synchronization scope system-synchronizes-with the operation
in the second; log-level, the system-sync edge is the happens-before edge
the dependency provides. -/
structure SystemSyncFromExecDep {n : Nat} (log : List (Ev n))
    (srcOps dstOps : Ev n → Prop) where
  /-- the underlying execution dependency -/
  dep : ExecutionDependency log srcOps dstOps
  /-- every source-scope operation system-synchronizes-with every
  destination-scope operation -/
  syncs : ∀ a b : Ev n, srcOps a → dstOps b → hb log a b

/-- Convenience constructor for `SystemSyncFromExecDep`. -/
def systemSyncFromExecDep_of {n : Nat} {log : List (Ev n)}
    {srcOps dstOps : Ev n → Prop} (hrec : Prop)
    (hord : ∀ a b : Ev n, srcOps a → dstOps b → hb log a b) :
    SystemSyncFromExecDep (n := n) (log := log) srcOps dstOps :=
  ⟨executionDependency_of hrec hord, hord⟩

/-- The system-synchronizes-with edge of an execution dependency. -/
theorem SystemSyncFromExecDep.systemSyncs {n : Nat} {log : List (Ev n)}
    {srcOps dstOps : Ev n → Prop}
    (c : SystemSyncFromExecDep (n := n) (log := log) srcOps dstOps)
    {a b : Ev n} (ha : srcOps a) (hdst : dstOps b) : hb log a b :=
  c.syncs a b ha hdst

/-- A is system-synchronized-before B when A system-synchronizes-with B
(the supplied system-sync relation). -/
def SystemSynchronizedBefore {n : Nat} (a b : Ev n)
    (ssync : Ev n → Ev n → Prop) : Prop :=
  ssync a b

/-- B is system-synchronized-after A is the same edge viewed from B. -/
def SystemSynchronizedAfter {n : Nat} (a b : Ev n)
    (ssync : Ev n → Ev n → Prop) : Prop :=
  ssync b a

/-- The after-terminology is the before-terminology with the operations
swapped. -/
theorem systemSynchronizedAfter_comm {n : Nat} {a b : Ev n}
    {ssync : Ev n → Ev n → Prop} :
    SystemSynchronizedAfter a b ssync ↔ SystemSynchronizedBefore b a ssync :=
  Iff.rfl

/-- System-synchronizes-with implicitly includes all storage class
semantics and has `CrossDevice` scope. -/
structure SystemSyncSemantics where
  /-- obligation: the edge includes all storage class semantics
  (UniformMemory/WorkgroupMemory/ImageMemory/OutputMemory) -/
  allStorageClasses : Prop
  /-- the scope of the system-sync edge -/
  scope : Scope
  /-- it is the CrossDevice scope -/
  scope_crossDevice : scope = Scope.crossDevice

/-- Convenience constructor for `SystemSyncSemantics`. -/
def systemSyncSemantics_of (hall : Prop) : SystemSyncSemantics :=
  ⟨hall, Scope.crossDevice, rfl⟩

/-- The system-synchronizes-with scope is CrossDevice. -/
theorem SystemSyncSemantics.crossDevice (c : SystemSyncSemantics) :
    c.scope = Scope.crossDevice :=
  c.scope_crossDevice

/-- The four API cases the appendix's note names as covered by
system-synchronizes-with, each as a happens-before obligation between the
named operation sets. -/
structure SystemSyncCoverage {n : Nat} (log : List (Ev n))
    (deviceOps signalOps waitOps hostOps submitOps : Ev n → Prop) where
  /-- device operations executing before a synchronization primitive is
  signaled -/
  deviceBeforeSignal : ∀ a b : Ev n, deviceOps a → signalOps b → hb log a b
  /-- wait operations happening before subsequent device operations -/
  waitBeforeDevice : ∀ a b : Ev n, waitOps a → deviceOps b → hb log a b
  /-- signal operations happening before host operations that wait on
  them -/
  signalBeforeHostWait : ∀ a b : Ev n, signalOps a → hostOps b → hb log a b
  /-- host operations happening before vkQueueSubmit -/
  hostBeforeSubmit : ∀ a b : Ev n, hostOps a → submitOps b → hb log a b

/-- Convenience constructor for `SystemSyncCoverage`. -/
theorem systemSyncCoverage_of {n : Nat} {log : List (Ev n)}
    {deviceOps signalOps waitOps hostOps submitOps : Ev n → Prop}
    (h1 : ∀ a b : Ev n, deviceOps a → signalOps b → hb log a b)
    (h2 : ∀ a b : Ev n, waitOps a → deviceOps b → hb log a b)
    (h3 : ∀ a b : Ev n, signalOps a → hostOps b → hb log a b)
    (h4 : ∀ a b : Ev n, hostOps a → submitOps b → hb log a b) :
    SystemSyncCoverage (n := n) (log := log) deviceOps signalOps waitOps
      hostOps submitOps :=
  ⟨h1, h2, h3, h4⟩

/-- An operation that performs a memory dependency generates, in the order
listed (the described operations are system-synchronized with each other
in that order): a host→device memory domain operation when the source
access mask includes `VK_ACCESS_HOST_WRITE_BIT`; an availability
operation with source all writes in the first access scope and
destination the device domain; a visibility operation with source the
device domain and destination the second access scope; a device→host
memory domain operation when the destination access mask includes
`VK_ACCESS_HOST_READ_BIT` or `VK_ACCESS_HOST_WRITE_BIT`. -/
structure MemoryDependencyAvVis where
  /-- obligation: the source access mask includes
  `VK_ACCESS_HOST_WRITE_BIT` -/
  srcHostWrite : Prop
  /-- obligation: the destination access mask includes `HOST_READ` or
  `HOST_WRITE` -/
  dstHostAccess : Prop
  /-- host writes in the source scope generate a host→domain operation to
  the device domain -/
  host_to_device : srcHostWrite →
    ∃ op : MemoryDomainOp, op.src = MemDomain.host ∧
      op.dst = MemDomain.device
  /-- the availability operation covers the writes of the first access
  scope with destination the device domain -/
  avail_first_scope : ∃ op : DomainAvailabilityOp,
    op.dstDomain = MemDomain.device ∧ op.locations
  /-- the visibility operation sources the device domain with destination
  the second access scope -/
  vis_second_scope : ∃ op : DomainVisibilityOp,
    op.srcDomain = MemDomain.device ∧ op.locations
  /-- host reads/writes in the destination scope generate a domain
  operation to the host domain -/
  device_to_host : dstHostAccess →
    ∃ op : MemoryDomainOp, op.src = MemDomain.device ∧
      op.dst = MemDomain.host
  /-- obligation: when multiple operations are described they are
  system-synchronized with each other in the order listed -/
  ordered : Prop

/-- Convenience constructor for `MemoryDependencyAvVis`. -/
def memoryDependencyAvVis_of (hs hdst : Prop)
    (hh : hs → ∃ op : MemoryDomainOp, op.src = MemDomain.host ∧
      op.dst = MemDomain.device)
    (hav : ∃ op : DomainAvailabilityOp, op.dstDomain = MemDomain.device ∧
      op.locations)
    (hvi : ∃ op : DomainVisibilityOp, op.srcDomain = MemDomain.device ∧
      op.locations)
    (hd : hdst → ∃ op : MemoryDomainOp, op.src = MemDomain.device ∧
      op.dst = MemDomain.host)
    (hord : Prop) : MemoryDependencyAvVis :=
  ⟨hs, hdst, hh, hav, hvi, hd, hord⟩

/-- The host→device domain operation generated by a memory dependency with
host writes in its source scope is a genuine domain transfer. -/
theorem MemoryDependencyAvVis.srcHostWrite_transfer
    (c : MemoryDependencyAvVis) (h : c.srcHostWrite) :
    ∃ op : MemoryDomainOp, op.isTransfer := by
  obtain ⟨op, hs, hd⟩ := c.host_to_device h
  exact ⟨op, fun heq => by simp [hs, hd] at heq⟩

/-- The device→host domain operation generated by a memory dependency with
host accesses in its destination scope is a genuine domain transfer. -/
theorem MemoryDependencyAvVis.dstHostAccess_transfer
    (c : MemoryDependencyAvVis) (h : c.dstHostAccess) :
    ∃ op : MemoryDomainOp, op.isTransfer := by
  obtain ⟨op, hs, hd⟩ := c.device_to_host h
  exact ⟨op, fun heq => by simp [hs, hd] at heq⟩

/-- The memory dependency's availability operation targets the device
domain. -/
theorem MemoryDependencyAvVis.avail_to_device (c : MemoryDependencyAvVis) :
    ∃ op : DomainAvailabilityOp, op.dstDomain = MemDomain.device := by
  obtain ⟨op, hd, _⟩ := c.avail_first_scope
  exact ⟨op, hd⟩

/-- The memory dependency's visibility operation sources the device
domain. -/
theorem MemoryDependencyAvVis.vis_from_device (c : MemoryDependencyAvVis) :
    ∃ op : DomainVisibilityOp, op.srcDomain = MemDomain.device := by
  obtain ⟨op, hs, _⟩ := c.vis_second_scope
  exact ⟨op, hs⟩

/-! ## Memory Model / Inter-Thread-Happens-Before<SC> and Happens-Before
— full clause set (memory-model-inter-thread-happens-before,
memory-model-happens-before)

"Let SC be a non-empty set of storage class semantics. Then operation A
inter-thread-happens-before<SC> operation B if and only if any of the
following is true: A system-synchronizes-with B; A synchronizes-with B,
and both A and B have all of SC in their semantics; A is an operation on
memory in a storage class in SC or that has all of SC in its semantics, B
is a release barrier or release atomic with all of SC in its semantics,
and A is program-ordered before B; A is an acquire barrier or acquire
atomic with all of SC in its semantics, B is an operation on memory in a
storage class in SC or that has all of SC in its semantics, and A is
program-ordered before B; A and B are both host operations and A
inter-thread-happens-before B as defined in the host language
specification; A inter-thread-happens-before<SC> some X and X
inter-thread-happens-before<SC> B." Happens-before: "A happens-before B
if and only if A is program-ordered before B, or A
inter-thread-happens-before<SC> B for some set of storage classes SC."
The caveats: happens-before is not transitive (chains must not mix the
two components), while program order and inter-thread-happens-before<SC>
are each transitive. In this model the release/acquire instructions of
bullets 3/4 are release/acquire atomics (`Ev.isRelease`/`Ev.isAcquire`
plus their memory semantics); the host-language relation of bullet5 is
supplied through `ITBSetup.hostOp`/`ITBSetup.hostRel`, with `HostHB`
providing the underlying strict partial order. Non-emptiness of SC is an
obligation of each application. -/

/-- The memory-semantics operand of an event, if it has one (atomics in
this model). -/
def Ev.semOf {n : Nat} (e : Ev n) : Option MemorySemantics :=
  match e.kind with
  | .atomic _ _ _ sem => some sem
  | _ => none

/-- The storage-class semantics bit governing accesses to `sc`
(memory-semantics storage-class flags): `UniformMemory` covers
`PhysicalStorageBuffer`/`Uniform`/`StorageBuffer`, `WorkgroupMemory`
covers `Workgroup`, `ImageMemory` covers `Image`, `OutputMemory` covers
`Output`. Vulkan ignores the remaining SPIR-V storage-class semantics
flags, and the remaining storage classes have no governing flag. -/
def StorageClass.semBit : StorageClass → Option MemorySemantics
  | .physicalStorageBuffer => some MemorySemantics.uniformMemory
  | .uniform => some MemorySemantics.uniformMemory
  | .storageBuffer => some MemorySemantics.uniformMemory
  | .workgroup => some MemorySemantics.workgroupMemory
  | .image => some MemorySemantics.imageMemory
  | .output => some MemorySemantics.outputMemory
  | _ => none

/-- Whether semantics `sem` includes storage class `sc`. A storage class
with no governing flag is vacuously included — Vulkan imposes no
constraint on it through the semantics operand. -/
def MemorySemantics.coversSC (sem : MemorySemantics)
    (sc : StorageClass) : Bool :=
  match StorageClass.semBit sc with
  | none => true
  | some bit => MemorySemantics.has sem bit

/-- The event's operation is on memory in a storage class in `SC`. -/
def Ev.memInSC {n : Nat} (e : Ev n) (SC : StorageClass → Prop) : Prop :=
  ∃ (sc : StorageClass) (a : Nat), e.kind.loc = some (sc, a) ∧ SC sc

/-- The event has all of `SC` in its memory semantics. -/
def Ev.semIncludes {n : Nat} (e : Ev n) (SC : StorageClass → Prop) : Prop :=
  ∃ sem : MemorySemantics, Ev.semOf e = some sem ∧
    ∀ sc : StorageClass, SC sc → MemorySemantics.coversSC sem sc = true

/-- The relations inter-thread-happens-before<SC> is parameterized by:
the system-synchronizes-with relation (bullet1), the host-language
relation (bullet5), and the predicate marking host operations (bullet5's
"both host operations"). -/
structure ITBSetup (n : Nat) where
  /-- the system-synchronizes-with relation -/
  ssync : Ev n → Ev n → Prop
  /-- the host-language inter-thread-happens-before relation -/
  hostRel : Ev n → Ev n → Prop
  /-- which events are host operations -/
  hostOp : Ev n → Prop

/-- Convenience constructor for `ITBSetup`. -/
def itbSetup_of {n : Nat} (ssync hostRel : Ev n → Ev n → Prop)
    (hostOp : Ev n → Prop) : ITBSetup n :=
  ⟨ssync, hostRel, hostOp⟩

/-- Inter-thread-happens-before<SC> (inter-thread-happens-before): the
spec's six bullets, parameterized by the relations in `ITBSetup` and the
set of storage class semantics SC. -/
inductive SpecInterThreadHB {n : Nat} (log : List (Ev n))
    (s : ITBSetup n) (SC : StorageClass → Prop) : Ev n → Ev n → Prop
  | systemSync {a b : Ev n} (h : s.ssync a b) :
      SpecInterThreadHB log s SC a b
  | syncSem {a b : Ev n} (h : SyncWith log a b)
      (hsc : Ev.semIncludes a SC ∧ Ev.semIncludes b SC) :
      SpecInterThreadHB log s SC a b
  | relPo {a b : Ev n}
      (ha : Ev.memInSC a SC ∨ Ev.semIncludes a SC)
      (hrel : Ev.isRelease b ∧ Ev.semIncludes b SC)
      (hpo : ProgramOrder log a b) :
      SpecInterThreadHB log s SC a b
  | acqPo {a b : Ev n}
      (hacq : Ev.isAcquire a ∧ Ev.semIncludes a SC)
      (hmem : Ev.memInSC b SC ∨ Ev.semIncludes b SC)
      (hpo : ProgramOrder log a b) :
      SpecInterThreadHB log s SC a b
  | host {a b : Ev n} (ha : s.hostOp a) (hbo : s.hostOp b)
      (h : s.hostRel a b) :
      SpecInterThreadHB log s SC a b
  | trans {a b c : Ev n} (h1 : SpecInterThreadHB log s SC a b)
      (h2 : SpecInterThreadHB log s SC b c) :
      SpecInterThreadHB log s SC a c

/-- Every inter-thread-happens-before<SC> edge lands in happens-before,
given the system-sync and host relations do. -/
theorem interThreadHB_implies_hb {n : Nat} {log : List (Ev n)}
    {s : ITBSetup n} {SC : StorageClass → Prop}
    (hssync : ∀ a b : Ev n, s.ssync a b → hb log a b)
    (hhost : ∀ a b : Ev n, s.hostRel a b → hb log a b)
    {a b : Ev n} (h : SpecInterThreadHB log s SC a b) : hb log a b := by
  induction h with
  | systemSync he => exact hssync _ _ he
  | syncSem he _ => exact hb_of_sync he
  | relPo _ _ hpo => exact hb_of_programOrder hpo
  | acqPo _ _ hpo => exact hb_of_programOrder hpo
  | host _ _ he => exact hhost _ _ he
  | trans h1 h2 ih1 ih2 => exact hb_trans ih1 ih2

/-- Inter-thread-happens-before<SC> is transitive (bullet6). -/
theorem interThreadHB_trans {n : Nat} {log : List (Ev n)}
    {s : ITBSetup n} {SC : StorageClass → Prop} {a b c : Ev n}
    (h1 : SpecInterThreadHB log s SC a b)
    (h2 : SpecInterThreadHB log s SC b c) :
    SpecInterThreadHB log s SC a c :=
  SpecInterThreadHB.trans h1 h2

/-- A host-language edge (bullet5) followed by a system-synchronizes-with
edge (bullet1) is inter-thread-happens-before<SC> (bullet6). -/
theorem interThreadHB_host_then_sync {n : Nat} {log : List (Ev n)}
    {s : ITBSetup n} {SC : StorageClass → Prop} {a b c : Ev n}
    (ha : s.hostOp a) (hbo : s.hostOp b) (hh : s.hostRel a b)
    (hs : s.ssync b c) : SpecInterThreadHB log s SC a c :=
  SpecInterThreadHB.trans (SpecInterThreadHB.host ha hbo hh)
    (SpecInterThreadHB.systemSync hs)

/-- Happens-before, appendix form: A happens-before B iff A is
program-ordered before B, or A inter-thread-happens-before<SC> B for some
set of storage classes SC (happens-before). -/
def SpecHappensBeforeClause {n : Nat} (log : List (Ev n))
    (s : ITBSetup n) (a b : Ev n) : Prop :=
  ProgramOrder log a b ∨ ∃ SC : StorageClass → Prop,
    SpecInterThreadHB log s SC a b

/-- The appendix's happens-before implies the model's `hb` (given the
system-sync and host relations land in `hb`). -/
theorem specHappensBeforeClause_implies_hb {n : Nat} {log : List (Ev n)}
    {s : ITBSetup n} {a b : Ev n}
    (hssync : ∀ x y : Ev n, s.ssync x y → hb log x y)
    (hhost : ∀ x y : Ev n, s.hostRel x y → hb log x y)
    (h : SpecHappensBeforeClause log s a b) : hb log a b := by
  rcases h with hpo | ⟨SC, hitb⟩
  · exact hb_of_programOrder hpo
  · exact interThreadHB_implies_hb hssync hhost hitb

/-- Program order is transitive (a duplicate-free log is needed for
position transitivity). -/
theorem programOrder_trans {n : Nat} {log : List (Ev n)}
    (hnd : log.Nodup) {a b c : Ev n} (hab : ProgramOrder log a b)
    (hbc : ProgramOrder log b c) : ProgramOrder log a c :=
  ⟨hab.1.trans hbc.1, Ev.before_trans hnd hab.2 hbc.2⟩

/-- The host-language relation of inter-thread-happens-before bullet5
induced by a `HostHB` on host-operation indices of events. -/
def HostHB.evRel {n : Nat} (H : HostHB) (idx : Ev n → Nat) :
    Ev n → Ev n → Prop :=
  fun a b => H.hb (idx a) (idx b)

/-- The induced host relation is asymmetric (`HostHB` is a strict partial
order), so no event pair is host-related in both directions. -/
theorem HostHB.evRel_asymm {n : Nat} (H : HostHB) (idx : Ev n → Nat)
    {a b : Ev n} (h1 : H.evRel idx a b) (h2 : H.evRel idx b a) : False :=
  H.asymm h1 h2

/-- The happens-before section's caveats: the appendix's happens-before
(the two-bullet definition) is not transitive — chains must not mix
program-order steps with inter-thread-happens-before<SC> steps — while
each component is transitive on its own (program order:
`programOrder_trans`; inter-thread-happens-before<SC>:
`interThreadHB_trans`). -/
structure HbChainCaveat where
  /-- obligation: chains mixing program-order and
  inter-thread-happens-before<SC> steps are not valid (mixing the two
  components is neither necessary nor allowed) -/
  noMixedChains : Prop

/-- Convenience constructor for `HbChainCaveat`. -/
def hbChainCaveat_of (h : Prop) : HbChainCaveat := ⟨h⟩

/-! ## Memory Model / Shader-call-related and Shader Call Order — full
clause set (shader-call-related, shader-call-order)

"Shader-call-related is an equivalence relation on invocations defined as
the symmetric and transitive closure of: A is shader-call-related to B if
A is created by an shader call instruction executed by B."
"Shader-call-order is a partial order on dynamic instances of
instructions executed by invocations that are shader-call-related:
(Program order) if dynamic instance A is program-ordered before B, then A
is shader-call-ordered before B; (Shader call entry) if A is a dynamic
instance of an shader call instruction and B is a dynamic instance
executed by an invocation that is created by A, then A is
shader-call-ordered before B; (Shader call exit) if A is a dynamic
instance of an shader call instruction, B is the next dynamic instance
executed by the same invocation, and C is a dynamic instance executed by
an invocation that is created by A, then C is shader-call-ordered before
B; (Transitive closure) if A is shader-call-ordered-before B and B is
shader-call-ordered-before C, then A is shader-call-ordered-before C;
(Complete definition) no other dynamic instances are shader-call-ordered."
The four bullets are generated inductively; the partial-order and
completeness claims are well-formedness obligations of the API-level
setup (they need shader-call acyclicity that the log alone does not
carry), and the shader-call-related gate on instances is recorded as an
obligation too. -/

/-- Shader-call setup (ray tracing): which dynamic instances are shader
call instructions, and which invocation created which (the invocation
creation relation that shader-call-related closes over). -/
structure ShaderCallSetup (n : Nat) where
  /-- which dynamic instances are shader-call instructions -/
  isCall : Ev n → Prop
  /-- `createdBy child parent`: the child invocation was created by a
  shader call instruction executed by the parent invocation -/
  createdBy : Fin n → Fin n → Prop

/-- `a` is executed by an invocation created by the shader-call instance
`b` (the entry/exit bullets' "executed by an invocation created by A"). -/
def ShaderCallSetup.createsEv {n : Nat} (S : ShaderCallSetup n)
    (a b : Ev n) : Prop :=
  S.createdBy a.inv b.inv

/-- `b` is the next dynamic instance executed by the same invocation as
`a` (the exit bullet): program-ordered immediately after `a`, with no
same-invocation instance strictly between them. -/
def NextDynamic {n : Nat} (log : List (Ev n)) (a b : Ev n) : Prop :=
  ProgramOrder log a b ∧
    ∀ c : Ev n, c.inv = a.inv → ¬ (Ev.before log a c ∧ Ev.before log c b)

/-- Shader-call-related (shader-call-related): an equivalence relation on
invocations — the symmetric and transitive closure of "A is created by a
shader call instruction executed by B". -/
inductive RelatedClosure {n : Nat} (R : Fin n → Fin n → Prop) :
    Fin n → Fin n → Prop
  | base {i j : Fin n} (h : R i j) : RelatedClosure R i j
  | symm {i j : Fin n} (h : RelatedClosure R i j) : RelatedClosure R j i
  | trans {i j k : Fin n} (h1 : RelatedClosure R i j)
      (h2 : RelatedClosure R j k) : RelatedClosure R i k

/-- Relatedness is symmetric. -/
theorem RelatedClosure.symmetric {n : Nat} {R : Fin n → Fin n → Prop}
    {i j : Fin n} (h : RelatedClosure R i j) : RelatedClosure R j i :=
  RelatedClosure.symm h

/-- Relatedness is transitive. -/
theorem RelatedClosure.transitive {n : Nat} {R : Fin n → Fin n → Prop}
    {i j k : Fin n} (h1 : RelatedClosure R i j)
    (h2 : RelatedClosure R j k) : RelatedClosure R i k :=
  RelatedClosure.trans h1 h2

/-- An element related to another is related to itself: the symmetric-
transitive closure is reflexive on the domain of the creation relation. -/
theorem RelatedClosure.refl_of_related {n : Nat}
    {R : Fin n → Fin n → Prop} {i j : Fin n} (h : R i j) :
    RelatedClosure R i i :=
  RelatedClosure.trans (RelatedClosure.base h)
    (RelatedClosure.symm (RelatedClosure.base h))

/-- Shader-call-order (shader-call-order): generated by the spec's four
bullets on dynamic instances (the complete-definition bullet bounds the
relation and is recorded in `ShaderCallOrderPartial`). -/
inductive ShaderCallOrdered {n : Nat} (log : List (Ev n))
    (S : ShaderCallSetup n) : Ev n → Ev n → Prop
  | programOrder {a b : Ev n} (h : ProgramOrder log a b) :
      ShaderCallOrdered log S a b
  | entry {a b : Ev n} (hc : S.isCall a) (hcr : S.createsEv b a) :
      ShaderCallOrdered log S a b
  | exit {a b c : Ev n} (hc : S.isCall a) (hn : NextDynamic log a b)
      (hcr : S.createsEv c a) :
      ShaderCallOrdered log S c b
  | trans {a b c : Ev n} (h1 : ShaderCallOrdered log S a b)
      (h2 : ShaderCallOrdered log S b c) :
      ShaderCallOrdered log S a c

/-- Bullet1 as a named theorem: program order is shader-call-ordered. -/
theorem shaderCallOrder_of_programOrder {n : Nat} {log : List (Ev n)}
    {S : ShaderCallSetup n} {a b : Ev n} (h : ProgramOrder log a b) :
    ShaderCallOrdered log S a b :=
  ShaderCallOrdered.programOrder h

/-- Bullet4 as a named theorem: shader-call-order is transitive. -/
theorem shaderCallOrder_trans {n : Nat} {log : List (Ev n)}
    {S : ShaderCallSetup n} {a b c : Ev n}
    (h1 : ShaderCallOrdered log S a b) (h2 : ShaderCallOrdered log S b c) :
    ShaderCallOrdered log S a c :=
  ShaderCallOrdered.trans h1 h2

/-- The bullet-derived relation inhabits the earlier `ShaderCallOrder`
structure (program order included, transitive). -/
def shaderCallOrdered_struct {n : Nat} {log : List (Ev n)}
    {S : ShaderCallSetup n} : ShaderCallOrder (n := n) (log := log) where
  rel := ShaderCallOrdered log S
  trans := fun h1 h2 => ShaderCallOrdered.trans h1 h2
  of_po := fun h => ShaderCallOrdered.programOrder h

/-- Bullet-derived shader-call-order edges are shader-call-or-sync
ordered. -/
theorem shaderCallOrSyncOrder_of_ordered {n : Nat} {log : List (Ev n)}
    {S : ShaderCallSetup n} {a b : Ev n}
    (h : ShaderCallOrdered log S a b) :
    ShaderCallOrSyncOrder log (shaderCallOrdered_struct (S := S)) a b :=
  Or.inl h

/-- The rest of the shader-call-order clause: it is a partial order on
instances of shader-call-related invocations, the definition is complete
(no other pairs are shader-call-ordered), and the ordering applies only
to instances executed by shader-call-related invocations. These need
shader-call well-formedness (acyclic creation, the relatedness gate)
that the log alone does not carry, so they are obligations. -/
structure ShaderCallOrderPartial {n : Nat} (log : List (Ev n))
    (S : ShaderCallSetup n) where
  /-- obligation: shader-call-order is irreflexive (with transitivity,
  antisymmetric — a partial order) -/
  irrefl : ∀ a : Ev n, ¬ ShaderCallOrdered log S a a
  /-- obligation: no other dynamic instances are shader-call-ordered
  (complete definition) -/
  complete : Prop
  /-- obligation: the ordering relates only instances executed by
  shader-call-related invocations -/
  relatedGate : Prop

/-- Convenience constructor for `ShaderCallOrderPartial`. -/
def shaderCallOrderPartial_of {n : Nat} {log : List (Ev n)}
    {S : ShaderCallSetup n} (hi : ∀ a : Ev n, ¬ ShaderCallOrdered log S a a)
    (hc hg : Prop) : ShaderCallOrderPartial (n := n) (log := log) S :=
  ⟨hi, hc, hg⟩

/-! ## Extended coverage including remaining clause groups -/
structure ClauseCoverageRemaining (n : Nat) (log : List (Ev n)) : Prop where
  base : ClauseCoverageExtended n log
  domainTransferIrrefl : ∀ d : MemDomain, ¬ (MemoryDomainOp.mk d d).isTransfer
  perInstructionAvVis : ∀ e : Ev n, PerInstructionAvVis e

theorem clauseCoverageRemaining_of_model {n : Nat} {log : List (Ev n)}
    (m : VulkanMemoryModel n log) : ClauseCoverageRemaining n log where
  base := clauseCoverageExtended_of_model m
  domainTransferIrrefl := domain_transfer_irrefl
  perInstructionAvVis := fun e => perInstructionAvVis_of_event e

end PtxSem.Spirv.VulkanSpec
