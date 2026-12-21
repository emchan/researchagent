# Porting TensorLean's verification stack to SPIR-V: first assessment

Status: engineering spike on branch `spirv-port-attempt` (checkout
`/home/emchan/TensorLean`, based on local `main` at `d83b242`, whose parent is
the `6d255d5` mentioned in the task context; Lean `v4.34.1`). Not a port, not a
proof of anything about SPIR-V yet. This document records what I found in the
existing PTX stack, how PTX concepts map to SPIR-V/Vulkan, what the trust
boundaries are, a phased plan, and open questions. A progress section at the
end says what actually compiled.

## 1. What is in the checkout

The Lean library `lean/PtxSem` has 40 files (~19.8k lines): 26 under
`PtxSem/Semantics/` (instruction syntax, values and memory, thread/CTA/grid
steps, float semantics, TMA, mbarrier, tcgen05, wgmma) and 14 under
`PtxSem/Symbolic/` (symbolic terms, symbolic registers, simplification, and the
meta-theory soundness proofs). Around it sit `Frontend/` (PTX source frontend),
`Reconstruct/` (proof reconstruction, the DRF model, numeric reasoning),
`Spec/` (tensor-level specification language) and `specs/` (CUDA/CuTe kernels'
specifications). `PtxSemSemantics.lean` and `ProofCore.lean` are the umbrella
modules.

## 2. What is ISA-generic and what is PTX-specific today

| Layer | Where | Verdict | Why |
|---|---|---|---|
| Tensor-level spec language | `lean/Spec/`, `specs/` | **ISA-generic** | `Tensor ℝ`, `requires`, `spec_math`, `spec_layout`, `spec_tol` describe the mathematical result and data layout of a kernel. CUDA/CuTe naming is surface syntax. Reusable unchanged for a SPIR-V target. |
| Float formats and exact-value numerics | `lean/Spec/Numerics/`, `PtxSem/Semantics/Float.lean`, `FloatBits.lean`, `Reconstruct/Numerics/` | **Mostly ISA-generic** | `FloatFormat` (IEEE exponent/mantissa fields, rounding), exact values in a linearly ordered field, round-off bounds and perturbation reasoning. The PTX `FTy` enum (`f16`, `bf16`, `f32x2`, …) and `Val 𝕜` wrapper are PTX-specific packaging. |
| Values, cells, memory interface | `PtxSem/Semantics/Memory.lean`, `MemoryCells.lean` | **Mixed** | `Val 𝕜 = int | num | pair` and the element-granular `MemRead`/`rd`/`wr` abstraction are ISA-neutral; `Space` (`.global .shared .param .generic`), mbarriers and tensor maps are PTX concepts. |
| Instruction AST | `PtxSem/Semantics/Syntax.lean` (586 lines) | **PTX-specific** | `Instr` is the PTX ISA: `ld/st` with state spaces, `setp`, `fma`, `wgmma`, `tcgen05.*`, `mbarrier.*`, `cp.async.bulk`, `vote/shfl/redux`, `bar`, clusters. The *shape* (typed registers, `Operand τ`, `Address τ`, guards, program = array) is portable. |
| Per-thread step | `ThreadState.lean`, `ThreadStep.lean` (1090 lines) | **PTX-specific** | `exec : Instr → Thread → CTAShared → Outcome` with `Outcome = next | block | wrong`; one case per PTX instruction. The monad/outcome style is portable. |
| CTA / warp / grid steps | `CTAState.lean`, `WarpStep.lean`, `CTAStep.lean`, `GridStep.lean` | **PTX-specific** | Interleaving semantics for PTX threads, warp collectives, mbarrier rounds, TMA async agents, cluster barriers, grid-level launch/cancel. The thread/CTA/grid decomposition maps to SPIR-V's invocation/workgroup/dispatch only approximately. |
| Structured control flow | `PtxSem/Semantics/Structured/` | **Mixed** | `Stmt = skip | instr | seq | ite | doWhile` is generic; `instr` carries a PTX `GInstr`, and `bra`/`ret` handling is PTX's. |
| PTX frontend | `lean/Frontend/` | **PTX-specific** | Lexer/parser/translate PTX text into `Instr`. A SPIR-V port needs a SPIR-V binary decoder instead. |
| Symbolic term language | `PtxSem/Symbolic/SymTerm.lean` (2278 lines) | **Architecture generic, signature PTX-specific** | `SymTerm` over variables and `Fn1/Fn2/Fn3` is a good reusable design, but the function symbols *are* PTX operations (`iun`, `cvt`, `fun1`, `wgmma`, …), and `Var` includes PTX concepts (`sreg`, `warpValue`, `tmapBytes`, `initShared`, `globalLoad`). |
| Symbolic execution | `SymRegs.lean`, `Simplify/` | **PTX-specific** | `SymRegs.step` is a case per PTX instruction; the simplification engine is mostly arithmetic over terms (reusable). |
| Soundness meta-theory | `Symbolic/MetaTheory/` (~9k lines) | **PTX-specific proofs** | `StepSound`, `StepSoundVal`, `GridSoundVal` (`sgrid_finished_finalMem_sound`), `LoopSound` prove the symbolic engine against the PTX `exec` semantics. They must be redone for any new ISA semantics. |
| Proof reconstruction / memory model | `Reconstruct/` | **Mixed** | `Numerics/` is generic float reasoning; `DlfDrf/` is the PTX weak-memory DRF-SC development; `Rules`, `CertRules`, `Denote`, `StmtCert` are tied to PTX instructions and the symbolic terms. |

Bottom line: TensorLean's *pipeline architecture* (PTX → structured program →
symbolic terms → happens-before graph → DRF/termination → sequential
functional correctness vs. a tensor spec → float round-off bounds) and its
*top and bottom* layers (spec language, float numerics) are ISA-generic. The
middle of the stack (instruction AST, thread/CTA/grid semantics, symbolic
instruction signature, memory-model reconstruction) is PTX throughout. A
SPIR-V port is a re-instantiation of the pipeline, not a patch of the PTX
files.

## 3. PTX → SPIR-V concept mapping

| Concept | PTX (TensorLean model) | SPIR-V / Vulkan |
|---|---|---|
| Execution hierarchy | thread → warp (32) → CTA → cluster → grid (`Launch`, `CTAConfig`, `GridConfig`) | invocation → subgroup → workgroup → (no cluster in core) → workgroups of a dispatch. Entry point `OpEntryPoint GLCompute`, sizes via `OpExecutionMode LocalSize` / `WorkgroupSize`; builtins `WorkgroupId`, `LocalInvocationId`, `GlobalInvocationId`, `NumWorkgroups`, `SubgroupLocalInvocationId`, `SubgroupId`. AMD subgroups are wave32 or wave64, not always 32. |
| Registers | typed `Reg τ` (`pred`, `b8…b128`) | SSA ids of `OpTypeInt/Bool/Float/Pointer` results; no predicate register class (booleans are values), no register-width notion beyond the type |
| Memory spaces | `.global .shared .param .generic` (+ const/local in PTX proper) | storage classes: `StorageBuffer`/`Uniform` (global), `Workgroup` (shared), `Private`/`Function` (thread-local), `PushConstant`, `UniformConstant`, `Input`/`Output`; `PhysicalStorageBuffer` (buffer device address) for raw pointers |
| Addressing | 64-bit global/param/generic, 32-bit shared; generic addresses placed by `Launch.spaceAt` | logical pointers (`OpTypePointer`) per storage class; conversion with `OpConvertPtrToU`, `OpConvertUToPtr`, `OpPtrAccessChain`; no generic space unless `PhysicalStorageBuffer` |
| Memory model | PTX weak model: `.weak/.relaxed/.acquire/.release/.volatile/.sc`, scopes `.cta .cluster .gpu .sys`, proxy fences (`fence.proxy.async`), mbarrier; the DRF development in `Reconstruct/DlfDrf` | SPIR-V has a default (pre-Vulkan, GLSL-like) memory model and the optional **Vulkan memory model** (`VK_KHR_vulkan_memory_model`): scopes `Invocation/Subgroup/Workgroup/Device/CrossDevice/QueueFamily`, semantics bits `Acquire/Release/AcquireRelease/SequentiallyConsistent`, availability/visibility (`MakeAvailable`/`MakeVisible`), plus storage-class bits (`UniformMemory`, `WorkgroupMemory`, `CrossWorkgroupMemory`, `SubgroupMemory`, …). This is the closest analogue to PTX's axiomatic model. |
| Barriers | `bar.sync/arrive`, `barrier.cluster.arrive/wait`, `membar`, `fence.proxy.async` | `OpControlBarrier` (execution scope, memory scope, memory semantics), `OpMemoryBarrier` (memory scope, semantics), `OpBarrier` (= workgroup-scope acquire-release on workgroup memory). Subgroup barriers are `OpControlBarrier` with `Subgroup` scope. |
| Warp/subgroup collective | `vote.sync`, `ballot`, `shfl.sync`, `redux.sync`, `match` | `OpGroupNonUniformAll/Any/Ballot/Shuffle/ShuffleUp/ShuffleDown/ShuffleXor/Reduce*/Elect`, `OpSubgroupBallotKHR` (legacy) |
| Atom/red | `atom/red` with `.sem/.scope`, integer or `add` float, vector forms | `OpAtomicLoad/Store/Exchange/CompareExchange/IAdd/ISub/SMin/SMax/UMin/UMax/And/Or/Xor`, `OpAtomicFAddEXT`; each takes a scope id and a semantics id. Split-phase via `OpAtomicFlag*` |
| mbarrier | `mbarrier.init/arrive/expect_tx/try_wait/inval` (`MBar`) | no direct equivalent; Vulkan synchronisation is barriers, semaphores and fences. Closest patterns: `OpControlBarrier` + `OpAtomic*` flags |
| Async copies / TMA | `cp.async.*`, `cp.async.bulk*`, tensor maps (`TensorMap`) | no core TMA equivalent; `SPV_KHR_*` async-copy extensions and cooperative-matrix load/store are the nearest pieces |
| Matrix / cooperative ops | `mma.sync`, `wgmma`, `tcgen05.mma/ld/st/cp`, `ldmatrix/stmatrix` | `OpTypeCooperativeMatrixKHR` + `OpCooperativeMatrixLoad/Store/MulAddKHR` (`SPV_KHR_cooperative_matrix`), `SPV_NV_cooperative_matrix2`, `SPV_NV_tensor_addressing`; on AMD RDNA3 these lower to WMMA. WGMMA's warpgroup asynchrony and tcgen05 tensor memory have no core SPIR-V analogue. |
| Tensor memory | tcgen05 tensor memory (`Launch.tmemBase`) | none |
| Special registers | `%tid/%ctaid/%nctaid/%laneid/%gridid/...` (`SReg`) | builtin variables (`gl_*`, decorated `BuiltIn`), plus `WorkgroupSize` |
| Kernel parameters | `.param` space, tensor maps | `Uniform`/`StorageBuffer` descriptors, `PushConstant` block, and **specialization constants** (`OpSpecConstant`, `OpSpecConstantOp`, `OpDecorate SpecId`), which are shape/parameter values fixed at pipeline creation rather than dispatch |
| Launch | `Launch` (ctaid, nctaid, ntid, cluster, tmaps, param block) | dispatch dimensions + `LocalSize` + descriptor sets; no cluster equivalent in the core model |

The important asymmetries: SPIR-V is SSA, so the register file is replaced by
an id → value map; the Vulkan memory model needs availability/visibility
reasoning that PTX expresses with proxies and mbarriers; and SPIR-V has no
mbarrier/TMA/tensor-memory concepts, so kernels that rely on them do not port
without extensions or a different decomposition.

### 3.1 Instruction-level correspondence for the modeled subset (SPIR-V → PTX)

The concept table above is structural; this is the **semantic
correspondence**, at three levels, each row naming the theorem that
establishes it. The connection point to TensorLean's existing PTX
semantics is `SymExpr.toTerm : ITy → SymExpr → SymTerm` (in
`lean/PtxSem/Spirv/Bridge.lean`), with the operator maps
`IOp.toIBin` and `ICmp.toCmp`/`ICmp.setpTy`.

**Level 1 — expressions.** `SymExpr.toTerm_eval`: for every
`Supported` expression (constants, variables, add/sub/mul, bitwise at
the result width) under an unsigned integer type, the PTX term's
`SymTerm.eval` equals the SPIR-V `SymExpr.eval` modulo the width;
`SymExpr.toTerm_simplifyFold` is the structural commuting square with
constant folding.

**Level 2 — instructions** (the commuting square: concrete `exec` ↔
symbolic step ↔ PTX term register file):

| SPIR-V (modeled subset) | PTX form | correspondence theorems |
|---|---|---|
| `OpConstant`, variable reads | `SymTerm.const (z % 2^bits)`, `SymTerm.var (.param x w)` | `SymExpr.toTerm_eval` (const/var cases) |
| `OpIAdd`/`OpISub`/`OpIMul` (`.ibin` add/sub/mul) | `Fn2.ibin` via `IOp.toIBin` (`add`/`sub`/`mul.lo`) | `fn2_eval_ibin_unsigned`, `SymExpr.toTerm_eval`, `symIBin_sound`, `step_ibin_sound`, `symIBin_matchTerms`, `step_ibin_matchTerms(Map)` |
| `OpBitwise*` (and/or/xor) | `Fn2.ibin and/or/xor` | `symIBin_bitwise_sound`, `step_ibin_bitwise_matchTerms(Map)` |
| `OpSDiv`/`OpUDiv`/`OpSMod`/`OpUMod` | `Fn2.ibin div/rem` | mapped by `toTerm`; **outside the `Supported` eval fragment** (honest gap — the div-by-zero/signedness conventions are not yet related at eval level); register level: `symIBin_divmod_sound`, `step_ibin_divmod_matchTerms(Map)` |
| `OpShiftRight*` (in-`.ibin`) and `OpShiftLeftLogical` | `Fn2.shl`/`Fn2.shr` | `symIBin_shl_sound`, `symIBin_shr_sound`, `step_ibin_shl/shr_matchTerms(_frame)`, `step_shl_matchTerms_frame` — also outside the eval fragment |
| `OpIEqual` and friends (`.icmp`) | `Fn2.setp (ICmp.toCmp c) (ICmp.setpTy t c)` | `symIcmp_sound`, `symIcmp_matchTerms`, `step_icmp_matchTerms(Map)` — also outside the eval fragment |
| `OpLogicalAnd`/`OpLogicalOr` | `Fn2.ibin and/or` on the 0/1 representation | `symLogicalAnd/Or_sound`, `step_logicalAnd/Or_matchTerms(Map)` |
| `OpLogicalNot` | xor-with-1 term | `symLogicalNot_sound`, `step_logicalNot_matchTerms(Map)` |
| `OpSNegate` | PTX negation | `symNeg_sound`, `symNeg_matchTermsMap`, `step_neg_matchTerms(_frame)` |
| `OpCopyObject` | register copy | `symCopy_sound`, `symCopy_matchTerms`, `step_copy_matchTerms(Map)` |
| `OpUConvert`/`OpSConvert` | width-reducing conversion | `symUConvert_sound`; **frame-only** (`step_uconvert/sconvert_matchTerms_frame`) — the destination's term shape changes |
| `OpSelect` | conditional merge of the two operand terms | `symSelect_sound`, `step_select_matchTerms(_frame)` |
| `OpBitcast` | value-level tag swap (no term change) | `symBitcast_sound`, `step_bitcast_matchTerms_frame` |
| `OpFAdd`/`OpFSub`/`OpFMul`/`OpFDiv` | PTX float arithmetic | `symFAdd/FSub/Mul/Div_sound`; **frame-only** (`step_fadd/fsub/fmul/fdiv_matchTerms_frame`) — float values carry no PTX term (`SymVal.toTerm` returns `none`) |
| `OpExtInst` unary GLSL.std.450 (`Exp`/`Tanh`/`FAbs`/`Round`, scalar and vector); `Clamp` (43) as its own `Op.fclamp` (scalar and vector), plus the increment-#9 forms `fext2`/`ffma`/`iumin` | no PTX term counterpart (float values carry none; PTX has no exp instruction in the modelled subset) | **frame-only** (`step_fext_matchTerms(Map)_frame` + vector reading, `stepPaths_..._frame`, and the `fclamp` frames), plus `symFExt_sound`/`symFExt_vector_sound`/`symFClamp_sound`/`symFClamp_vector_sound`, guards `exec_extInst_unsupported` (widened to four hypotheses — only `Exp` (27), `Tanh` (21), `FAbs` (4) and `Round` (1) are modelled, with the message naming them)/`exec_extInst_no_type`/`exec_fclamp_no_type`/`exec_fclamp_bad_width`; increment #9 adds the symbolic family (`fext2`/`ffma`/`iumin` nodes + eval/simplify, `SymExpr.fext2`/`ffma`/`iumin`, residue lemmas) and the bridge frames; the exp/tanh value is the model's fixed Taylor approximation (no hardware agreement claimed); `if_neg` is used in place of the deprecated `ite_eq_right` for the same rewrite |
| `OpVectorTimesScalar` (`x * s`) — increment #10, the first binary form modeled on the scalar float type | no PTX term counterpart for the float result; the comparison forms yield the subset's 0/1 integer at the operand width | **frame-only** (`step_vectimescalar_matchTerms(Map)_frame`, plus `symVectimescalar_sound` and the scalar/vector wrapper families), guards `exec_vectimescalar_no_type`; helpers `vectimesApp` are `glslBinApp`-shaped with residue lemma `vectimesApp_emod`, `fnegApp` flips the sign bit (correct at ±0) |
| `OpFConvert`/`OpConvertUToF`/`OpConvertSToF`, `OpFOrd*`/`OpFUnordNotEqual`, `OpFNegate`, and the binary/ternary/int GLSL.std.450 forms `OpFMax`/`OpPow` (as `Op.fext2`), `OpFma` (as `Op.ffma`), `OpUMin` (as `Op.iumin`) — the FA float family, increments #7/#9 | no PTX term counterpart for the float results; the comparisons yield the subset's 0/1 integer at the operand width | **frame-only** (`step_fconvert/ufconvert/sfconvert/fcmp/fneg_matchTerms(Map)_frame` + path frames), `symFConvert`/`symUFConvert`/`symSFConvert`/`symFNeg`/`symFCmp_sound` + the scalar/vector wrapper families, guards `exec_*_no_type`; the conversion result width is front-end-resolved in the `Op` (`wd`, the branch-target precedent), helpers `fcvtApp`/`fnegApp`/`fcmpApp` are `glslApp`-shaped with residue lemmas, `fnegApp` flips the sign bit (correct at ±0) |
| `OpLoad`/`OpStore` | PTX memory | correspondence at the `Match`/`MatchMem` level (`SMem.concrete` ↔ memory), not terms: `symLoad/symStore_sound`, `step_load/store_sound`, `step_store_matchTerms(Map)` |
| `OpAtomic*` | PTX atomics | `step_atom_matchTerms(Map)`, `stepPaths_atom_matchTermsMap` |
| `OpBarrier`/`OpControlBarrier`/`OpMemoryBarrier`/`OpReturn` | `bar.sync`/`membar`/exit | `step_barrier/controlBarrier/memoryBarrier/return_matchTerms*` (frame) |
| `OpLabel`/`OpBranch`/`OpBranchConditional`/`OpLoopMerge`/`OpSelectionMerge` | program counter | pc-level: `step_branch_pc`, `step_branchConditional_pc`, plus `step_label/branch/branchConditional/loopMerge/selectionMerge_matchTerms*`; `Match` does not relate the pc (documented) |
| `OpComposite*` and vector arithmetic | no PTX term counterpart (`SymVal.toTerm` is `none` for non-scalars) | SPIR-V-internal soundness only (`symComposite*_sound`, `sym*_vector_sound`); term correspondence not claimed (honest gap) |
| `OpAccessChain` (single-index) | address arithmetic (pointers carry no PTX term) | **frame-only** (`step_accessChain_matchTerms(Map)_frame`, `stepPaths_..._frame`), plus `symAccessChain_sound`, guards `exec_accessChain_multi_index`/`exec_accessChain_no_type` |
| `OpGroupNonUniformShuffle`/`ShuffleUp`/`ShuffleDown`/`Broadcast`/`All`/`Any`/`Reduce` (workgroup model) | `shfl.sync` (the PTX `WarpStep` lane view), `vote.sync`/`redux.sync` (votes and reduce) | concrete-level only: `groupStep_groupShuffle*` + `groupStep_groupAll`/`groupAny`/`groupReduce` (+ guards) and the `wstep` wrappers (`wstep_groupShuffle`, `wstep_groupShuffleDown`, `wstep_groupAll`) — no symbolic `Match` layer for `wstep` (honest gap) |
| `OpUDot`/`OpSDot` (scalar-int vector shape, explicit `packed` flag) | PTX integer dot-product path (MMQ) | correspondence chain: `symUDot_sound`/`symSDot_sound` + `step_udot/sdot_sound`, `stepSimp_…`, `stepPre_…`, `stepPaths_…` (eight wrappers), guards `zipIDotS_concrete` (unpacked) + `zipIDotS_packed_concrete` (packed, 32-bit), frame bridges; **both readings mirrored** (`SymExpr.dotSum` / `SymExpr.dotSumPacked`) |
| `OpType*`/`OpVariable` declarations | — | `Match` does not relate types, so no correspondence obligation (documented) |

**Level 3 — programs.** Each symbolic step matches a concrete step
(`step_*_sound`) and preserves the PTX term file outside the
destination (`step_*_matchTerms*`), so by induction a whole module's
execution preserves the correspondence; the pc is deliberately not
related by `Match`. The **translation-validation witness** is
`lean/PtxSem/Spirv/Correspondence.lean`: `prog_translation_validates`
shows the example kernel `prog` computes the same value in both
readings — the SPIR-V driver reaches `16 = 7 + 9` in id `3`
(`prog_computes`) and the PTX term of the kernel's result expression
evaluates to `16` — with `prog_result_toTerm_eval` deriving the term
side from the general `SymExpr.toTerm_eval`.

## 4. Trust boundaries

On the PTX side the chain is: CUDA/Triton source → PTX → `ptxas` → SASS →
hardware. TensorLean reasons about the PTX *operational semantics model*
(`PtxSem/Semantics/`) and, at the bottom, about exact float values; the
model-to-ISA and compiler/hardware steps are explicit trust assumptions.

For a SPIR-V target the chain is:

```
kernel source (Triton / GLSL / MLIR / HIP …)
        │  producer: trusted unless validated
        ▼
SPIR-V module ── spirv-val ──► validated structure, not semantics
        │
        │  ← what a SPIR-V port of TensorLean would model (spec semantics)
        ▼
Vulkan driver compiler (Mesa RADV/ACO, or AMDVLK/LLPC)
        │  trusted unless translation-validated
        ▼
AMD GPU ISA: gfx1103 / gfx1151 (RDNA3-family; gfx1151 is RDNA3.5)
        │  hardware memory model + instruction semantics: trusted
        ▼
silicon
```

So a SPIR-V-level proof is *relative to* (i) the SPIR-V specification version
and enabled extensions, (ii) the Vulkan memory model if the module uses it,
(iii) the driver compiler's lowering, (iv) AMD's implementation of the ISA and
memory model. TensorLean's PTX work has the same shape of boundary at
`ptxas`/SASS/hardware; the SPIR-V side additionally has to pin down which
memory model (default vs. Vulkan) and which driver version.

## 5. Phased plan

**Phase 0 (this spike, started): SPIR-V syntax and single-invocation core.**
A SPIR-V instruction/type AST for a scalar compute subset, a `Config` with id →
type/value tables and storage-class memory, `exec`/`step`/`run` in the style of
`ThreadStep`, and first theorems (determinism, modular-add correctness,
store/load, a concrete computed program). *Delivered here: see the progress
section (barriers and float arithmetic were stubs at the spike and are now
modelled — see §7).*

**Phase 1 (first milestone after the spike): workgroup-level semantics.**
Extend the configuration to `n` invocations sharing `Workgroup` memory and add
`OpControlBarrier`/`OpMemoryBarrier` with execution scope `Workgroup` and
memory semantics `AcquireRelease | WorkgroupMemory`, including blocking until
all invocations arrive and a barrier-round notion in the style of
`CTAConfig.barDone`/`releaseBar`. Prove progress (every arriving round
completes) and memory-visibility lemmas (a workgroup write before a barrier is
visible to a load after it). This is the smallest layer where SPIR-V's memory
model has observable content. *Delivered in `lean/PtxSem/Spirv/Workgroup.lean`
after the spike: see §7.*

**Phase 2: Vulkan-memory-model subset and DRF.**
Formalize the subset of `VK_KHR_vulkan_memory_model` used by compute kernels
(scope/semantics on atomics and barriers, availability/visibility), build the
happens-before graph over it, and re-prove the DRF-SC reduction analogue of
`Reconstruct/DlfDrf` for that subset. Decide explicitly between the default
SPIR-V model and the Vulkan model. *Partially delivered in
`lean/PtxSem/Spirv/Vulkan.lean` (scope/semantics enforcement, event log,
happens-before, first DRF separation lemma): see §7.*

**Phase 3: symbolic engine for SPIR-V and step soundness.**
Give `SymTerm` a SPIR-V instruction signature (`Fn*` constructors for the
subset), port `SymRegs.step` and the `StepSound`/`StepSoundVal` style proof
against the Phase 1/2 semantics, then re-use the ISA-generic parts of the
pipeline (spec language, float numerics, SMT bridge) for functional
correctness. *Started in `lean/PtxSem/Spirv/Symbolic.lean` (SymExpr / SymRegs /
SMem / Match, step soundness for `OpIAdd`/`OpISub`/`OpIMul`, `OpLoad`/`OpStore`
and `OpFAdd`, first merge lemma): see §7.*

**Later phases:** cooperative-matrix extension subset (Phase 3's model must
include `OpCooperativeMatrix*` before any tensor-core kernel can be verified);
translation validation or an explicit trust statement for RADV/ACO's SPIR-V →
RDNA lowering; integration with the existing `Spec` library.

**First three concrete milestones** (the ones above, in order): (1) workgroup
semantics with barriers and progress/visibility lemmas; (2) Vulkan memory model
subset + happens-before + DRF reduction; (3) symbolic execution + step
soundness for the scalar subset.

## 6. Open questions

1. **Which SPIR-V environment?** SPIR-V version, Vulkan version, and whether
   kernels use `VK_KHR_vulkan_memory_model`. The default SPIR-V memory model and
   the Vulkan one are different formal objects.
2. **Which producer?** Triton's SPIR-V backend, glslang from GLSL, MLIR's SPIR-V
   dialect, or HIP/ROCm paths produce very different subsets. The subset to
   model should be chosen from actual produced modules, not from the spec.
   **Resolved 2026-12-19: glslang** — ggml-vulkan's own build-time producer.
   Five real flash-attention modules (scalar fp32/f16, dot2, MMQ int8,
   cooperative-matrix2; SPIR-V 1.5/1.6) were compiled at pinned versions
   (glslang 16.7.0, ggml `9be3133`) and classified instruction-by-
   instruction against the `Op` inductive in
   `tensorverify/spirv/producer/` — 77% modelled / 18% declarative / 5%
   gap on the scalar path, with the prioritized gap backlog (#7 float
   family, #8 subgroup tail, #9 GLSL ext-inst tail) recorded there.
   Triton/MLIR deferred: they would verify a different program than
   ggml's.
3. **Subgroup size.** AMD waves are 32 or 64 depending on the kernel/mode;
   NVIDIA's warp is 32. Any proof about warp collectives must state the wave
   size, and kernels that assume 32 do not port unchanged.
4. **Cooperative matrix extension.** `SPV_KHR_cooperative_matrix` vs.
   `SPV_NV_cooperative_matrix2` vs. vendor extensions; what RADV exposes on
   gfx1103/gfx1151; how `OpCooperativeMatrixLoadKHR` maps to WMMA fragments.
5. **Pointer model.** Descriptor-set based pointers (`StorageBuffer` +
   `OpAccessChain`) vs. buffer device address (`PhysicalStorageBuffer`). The
   latter is closer to PTX's 64-bit global addresses but needs an extension and
   alignment rules.
6. **Float semantics.** SPIR-V allows relaxed precision and `FastMath`
   decorations. TensorLean's float reasoning is exact-value based; the port
   needs a policy (exact by default, decorations as explicit assumptions).
7. **Async copies / mbarrier / TMA.** SPIR-V/Vulkan has no direct analogue.
   Do we restrict to kernels that only use barriers, or model Vulkan's
   semaphore/extension machinery?
8. **Reuse boundary.** Which of `Spec`, `Reconstruct/Numerics` and the SMT
   bridge can be reused unchanged, and which symbolic/meta-theory files must be
   forked per ISA? My reading: `Spec` and the numerics are reusable; the
   symbolic engine needs a new signature and the soundness proofs a new
   development.
9. **Driver trust.** Is the RADV/ACO lowering to be trusted (assumption) or
   translation-validated? The latter is a project of its own.
   **Resolved 2026-12-20: explicit trusted assumption, scoped and
   evidenced** — for the current scope (ggml's flash-attention SPIR-V on
   AMD RDNA via Mesa RADV) the SPIR-V → ACO → RDNA lowering is *assumed*,
   and the assumption is stated rather than silent:
   - **What is proved ends at the model's SPIR-V `exec` semantics** (the
     `faRegion_*` theorems in `lean/PtxSem/Spirv/ConcreteWindow.lean`,
     `decodeLinked_fa_correspondence`); every claim about *hardware* adds
     this assumption on top: the driver compiles the module so that its
     observable behaviour equals the model's `exec` reading.
   - **Evidence backing the assumption (2026-12-20, AMD Radeon 780M /
     gfx1103, Mesa 25.2.8, `radv-validation/`):** Vulkan CTS compute
     baseline `Failed: 0/69638` on RADV+ACO; ggml
     `test-backend-ops -o FLASH_ATTN_EXT`: 6,188 OK / 0 Fail against
     ggml's CPU oracle; the standalone Route B harness — loading the *same
     five `.spv` artifacts the theorems are about — matches a
     double-precision CPU reference on 8 configurations × 3 variants under
     ACO **and** under `RADV_DEBUG=llvm` (24/24 + 24/24), so the observed
     contract is backend-independent across RADV's two compilers.
   - **Scope:** Mesa/RADV 25.2.8 + ACO on this device only; the
     assumption must be re-discharged (re-run
     `radv-validation/runbook.md`) after any driver, backend or GPU
     change. Other vendors are out of scope here (the NVIDIA/Intel
     evidence lives in the parallel PROGRESS record, commit `b103e56`);
     the NV-cooperative-matrix2 artifacts cannot execute on RADV at all
     (`EXT_SKIP`, runbook findings).
   - **Not claimed:** no translation validation of ACO, no claim about
     RDNA ISA semantics — if a proof-grade hardware statement is ever
     needed, the upgrade path is ACO translation validation (still "a
     project of its own") or a verified lowering; until then every
     hardware-facing corollary must cite this statement explicitly.
   - Concrete reminder of why module-edge checks matter at this trust
     boundary: feeding RADV a module with an unexposed SPIR-V extension
     **segfaults** `libvulkan_radeon.so` instead of returning an error
     (runbook finding, 2026-12-20) — the harness pre-flights
     `OpExtension` strings for that reason.
10. **Bitwise instructions.** A symbolic `OpIAnd` needs an `Int`-level bitwise-and
    with modular lemmas; the imported Mathlib modules provide only `Nat` bitwise
    operations (`Int.land` is not available here), so the concrete `intBin` uses
    `Nat`-land on residues while a symbolic counterpart would need that lemma first.
11. **Path-sensitive default engine.** `SymState.step` is a function, so it cannot
    branch on addresses. `SymState.loadStep` now provides the path-sensitive default load
    step (with a zero-initial-memory fallback outcome when no write targets the address,
    `SMem.loadPaths_nil_iff`) and `loadStep_sound` proves it; the remaining question is
    whether to replace the `SMem.Stable`-based `step` load entirely or keep both.

## 7. Progress and findings (this spike)

**Build result.** `LAKE_JOBS=2 lake -d lean build` in the TensorLean Lean
container: `Build completed successfully (4023 jobs).` with exit status 0
(the 3 new jobs are the 3 new modules; the checkout was at 4020 jobs before).
No `sorry` or `admit` appears in the new files; `#print axioms` on every new
theorem reports only `propext` (no `sorryAx`).

**Verification protocol (applied to every landed increment).** Every
theorem/clause claim reported from this port is machine-checked, never
self-assessed:

1. **Proofs live in the checkout** — `lean/PtxSem/Spirv/*.lean` on branch
   `spirv-port-attempt`. A proof is a kernel-accepted term or tactic script;
   a wrong one is a compile error.
2. **Build = kernel type-checking** — `lake` is not on host PATH and memory is
   tight, so each check runs in the pinned container:
   `podman run --rm -v /home/emchan/TensorLean:/workspace -w /workspace -e LAKE_JOBS=2 localhost/tensorlean-lean:4.34.1 bash -lc 'lake -d lean build'`.
   Pass criterion: `Build completed successfully (N jobs)` (4030 jobs as of
   the integer-dot/quantization increment), exit 0, no `^error:` lines. Lean's kernel re-checks
   every declaration of every module; an unsolved goal, wrong tactic, or type
   mismatch is a hard error that must be fixed before committing.
3. **No placeholders** — `grep -rn "sorry\|admit"` over the touched files must
   be empty. A `sorry` compiles, so this alone is insufficient → check 4.
4. **Axiom census** — a scratch file with `#print axioms PtxSem.Spirv.<thm>`
   for each new theorem, run via `lake -d lean env lean AxChk.lean`.
   Acceptable: `propext` / `Classical.choice` / `Quot.sound` (Lean/Mathlib's
   standard logical axioms; many theorems are axiom-free). Disqualifying:
   `sorryAx` (a hidden `sorry`) or anything unusual.
5. **Only then** — local commit on `spirv-port-attempt` (never pushed),
   `tensorverify/spirv/sync-from-tensorlean.sh` mirror sync, and a
   researchagent `draft` push with a `tensorverify/PROGRESS.md` entry
   recording the build and axiom results.

**Files created** (all uncommitted work of this spike):

- `SPIRV_PORT.md` (this document)
- `lean/PtxSem/Spirv/Syntax.lean`:
  `Id`, `StorageClass`, `Scope`, `MemorySemantics` bits, `SpvTy`, `IOp`,
  `FOp`, `AtomOp`, and `Op` with type declarations, `OpConstant`,
  `OpVariable`, `OpLoad`, `OpStore`, integer/float binary ops, `OpBarrier`,
  `OpControlBarrier`, `OpMemoryBarrier`, atomics and `OpReturn`.
- `lean/PtxSem/Spirv/Semantics.lean`: `Val`, storage-class memory, `Config`
  (id → type and id → value tables, memory, status), `Outcome`
  (`next | wrong | block`), `exec`, `step`, `run`, `runTo`.
- `lean/PtxSem/Spirv/Theory.lean`: the proved lemmas below.

**Proved** (small, honest characterization):

- `step_deterministic`: two one-step successors of the same configuration are
  equal. Because `step` is a *function*, this is inherited from the definition;
  the theorem records it but its content is in the deterministic case analysis
  of `exec`, not in the proof.
- `run_deterministic`: `n` steps from one state end in one state (induction on
  the fuel).
- `exec_ibin_add`: `OpIAdd` on two `w`-bit integers writes the modular sum.
- `add_emod_two_pow`: the modular sum does not depend on the operands'
  representatives (`Int.add_emod`).
- `exec_store`, `exec_load`, `exec_store_load`: a store, a load, and the
  two-instruction store-then-load readback.
- `prog_computes`: a concrete four-instruction module
  (`OpTypeInt`, two `OpConstant`s, `OpIAdd`) computes `7 + 9 = 16` into id 3,
  by `decide` (kernel evaluation, no `native_decide`).

These do not prove anything about SPIR-V as a specification: they are lemmas
about the skeleton's own definitions.

**Stubbed or not modelled** (all visible in the code):

- float arithmetic: `OpFAdd`/`OpFSub`/`OpFMul`/`OpFDiv` are IEEE-754 operations
  (decode, exact arithmetic, round to nearest even, encode) for the widths
  16/32/64, reusing the shared numeric core; signed zeros and NaN payloads are
  not modelled (the exact-value model has one zero, so division by zero takes
  the positive-zero convention, and NaN results are the canonical quiet NaN);
- `OpBarrier`, `OpControlBarrier`, `OpMemoryBarrier`: a single invocation has
  nothing to wait for, so they are steps that change nothing; scopes and
  memory-semantics operands are carried by the AST but not enforced (the
  workgroup-level model in `Workgroup.lean` adds blocking rounds and workgroup
  scope checking; the Vulkan memory model and subgroup scopes are still not
  modelled);
- atomic scope/semantics: every atomic is one sequential step (the memory
  model is not modelled); only the value effect is;
- `OpVariable`: allocation is address = result id in its storage class (no
  aliasing, no layout, no alignment checks);
- type declarations are executed as instructions (fine for straight-line
  modules, not for SPIR-V's module-global declarations);
- no `OpCooperativeMatrix*`, no entry points or builtins, no
  specialization constants. (Control flow — `OpBranch`/
  `OpBranchConditional`/`OpLoopMerge`/`OpSelectionMerge` — and vectors
  were added after the spike, and the workgroup-level model in
  `Workgroup.lean` provides multiple invocations sharing workgroup
  memory; subgroup partitions, entry points and the Vulkan memory model
  remain unmodelled.)

**Checked vs. assumed.**

- Checked: the Lean code compiles in the pinned toolchain as part of the
  `PtxSem` library; the theorems have no `sorryAx`; the SPIR-V memory-semantics
  and scope constants used in `Syntax.lean` (Acquire 0x2, Release 0x4,
  AcquireRelease 0x8, SequentiallyConsistent 0x10, UniformMemory 0x40,
  SubgroupMemory 0x80, WorkgroupMemory 0x100, CrossWorkgroupMemory 0x200,
  MakeAvailable 0x2000, MakeVisible 0x4000, Volatile 0x8000; Scope 0–5) were
  matched against the SPIR-V unified specification HTML fetched from
  `registry.khronos.org/SPIR-V`.
- Assumed, not checked: the intended meaning of each instruction (e.g. that
  `OpBarrier` is equivalent to `OpControlBarrier Workgroup Workgroup
  AcquireRelease|WorkgroupMemory`) is taken from the specification but is not
  modelled here; the Vulkan memory model is not formalized; nothing is proved
  about AMD RDNA3/RDNA3.5 hardware or the RADV/ACO lowering; the PTX→SPIR-V
  mapping in §3 is an assessment from reading the code and my knowledge of
  both ISAs, not a verified translation.

**Phase 1 delivered** (`lean/PtxSem/Spirv/Workgroup.lean`). Workgroup-level
semantics: `WgConfig n` holds `n` invocations (`Inv`: program counter, id
tables, status), one shared `Mem`, a `wait : Fin n → Option Nat` table, a round
counter and an arrival counter. `wstep m i w` runs invocation `i`: barrier
instructions are intercepted (an arrival is registered; the last arrival
releases the round, clears the wait table, advances every waiter's program
counter past its barrier and starts round `r+1`); every other instruction is
the single-invocation `step` with memory read from and written back to the
shared `Mem`. `wrun m schedule` runs an explicit schedule of invocation
indices. `OpBarrier` is a workgroup barrier; `OpControlBarrier` blocks only
when its execution-scope operand resolves to `Workgroup`.

Proved in that file:

- `release_round`/`release_arrived`/`release_wait`/`release_mem`,
  `release_pc_of_wait`/`release_pc_of_not_wait`: the release's round, counter,
  wait table, memory and per-invocation program counters;
- `arrive_not_last`/`arrive_last`: an arrival either records the wait or
  releases the round;
- `wstep_barrier_release`: the last arrival determines the successor state
  (round `r+1`, empty wait table, unchanged memory, every waiting invocation
  advanced past its barrier);
- `arrive_mem`, `wstep_barrier_mem`, `barrier_write_visible`: barrier steps do
  not change memory, so a workgroup write before a barrier is visible to a
  load after it;
- `example_store_barrier_load`: two invocations on `store; barrier; load` with
  schedule `0,0,1,1` end with invocation 1 loading `42` into id 6, by kernel
  evaluation (`decide`).

Build after adding the module: `LAKE_JOBS=2 lake -d lean build` →
`Build completed successfully (4024 jobs).` Axiom check on the new theorems:
`propext` for all, plus `Quot.sound` on the barrier lemmas; no `sorryAx`.

**Phase 2 delivered (in part)** (`lean/PtxSem/Spirv/Vulkan.lean`). A Vulkan-memory-model
subset on top of the workgroup semantics:

- *Scope/semantics enforcement.* `barrierOrdersWorkgroup` requires execution scope
  `Workgroup`, a memory scope at least workgroup-wide, and acquire+release semantics over
  workgroup memory (`MemorySemantics.hasAcquire`/`hasRelease` cover the `AcquireRelease`
  and `SequentiallyConsistent` bits, not just the separate `Acquire`/`Release` bits);
  `OpBarrier` orders by definition. Only ordering releases contribute to happens-before.
  Atomics carry their resolved scope and memory-semantics operands in the event log, and
  `AtomicOrders` classifies when an atomic orders at workgroup level (proved:
  `atomic_invocation_scope_not_orders`).
- *Instrumented execution.* `VConfig = WgConfig + event log`; `stepEvents` logs
  read/write/atomic accesses and barrier `arrive`/`release` events (release events only
  when a round completes, each flagged with whether that waiting invocation's barrier
  orders workgroup memory); `vstep` wraps `wstep` and `vstep_wg` proves the
  instrumentation never changes the underlying workgroup state.
- *Happens-before.* `Ev.before` (position based), `ProgramOrder` (same invocation),
  `BarrierBeforeAt log r` (before an arrival at round `r` to after an ordering release of
  round `r`), `BarrierBefore`, and `hb` as the reflexive-transitive closure of their
  union; lemmas `hb_refl`, `hb_trans`, `hb_of_programOrder`, `hb_of_barrier`,
  `hb_of_arrive_release`.
- *First DRF-style lemma.* `Conflict` (different invocations, same location, at least one
  write), `Race`, `RaceFree`, and `raceFree_of_barrier_separated`: if every conflicting
  pair is barrier-separated in one direction or the other, there is no race. On the
  concrete `store; barrier; load` log, `example_barrier_before` is checked by `decide`
  and `example_hb` concludes that the store happens-before the load.

Build after adding the module: `LAKE_JOBS=2 lake -d lean build` →
`Build completed successfully (4025 jobs).` Axioms: `propext` on all new theorems
(plus `Quot.sound` on the `decide`-checked examples); no `sorryAx`.

Atomic coherence subset: `AtomicCoherent` states location order for atomics (they are
totally ordered per location in the log) and that happens-before is consistent with log
order at a location; consequences proved: `atomic_before_of_coherent`,
`before_of_hb_of_coherent`, `Ev.before_asymm` (log order is antisymmetric on a
duplicate-free log) and `coherent_atomic_hb_antisymm` (no happens-before cycle between
distinct atomics at one location). `Conflict` now excludes atomic-atomic pairs (they are
not data races), so `raceFree_of_separated` is re-checked in the refined model.
`rf_not_hb_back` is the reads-from coherence consequence: a read cannot happen-before the
write it reads from. `hb_antisymm_sameLoc` extends antisymmetry from atomics to any two
distinct accesses at one location. `Ev.before_total` proves log order is total on
distinct events of a duplicate-free log (the modification order a memory model assumes).
`SameLoc.trans`, `ww_coherence` (hb-ordered distinct writes at one location follow mo),
`rf_mo` (a write that hb-follows the source of a read cannot intervene before that read),
`rw_coherence` (a write hb-after a read is mo-after the read's source),
`fr_coherence_hb` (a write hb-before a read is mo-before the read's source) and
`rr_coherence` (two hb-ordered reads from different writes see sources in mo order),
and `no_hb_write_between_rf` (no write may be hb-between a read's source and that read)
give the basic write-write/read-write/from-read/read-read coherence consequences (under a
duplicate-free log where noted).

Not modelled in this Phase 2 subset (honest limits): the remaining Vulkan axioms (the full
modification-order/reads-from/happens-before interaction); reads-from values are tracked
for integer accesses (`Ev.val`; an atomic records the pre-operation value it reads) and
`SyncWith` still approximates synchronizes-with by schedule order; caches (memory is a single function, so every
execution of the model is already sequentially consistent); fairness; the memory model's
location/conflict formalism beyond the simple address-based one above.

**Phase 3 started** (`lean/PtxSem/Spirv/Symbolic.lean`). `SymExpr`
(const/var/add/sub/mul/ite/fadd), `SymVal` (integer of a width + expression, or pointer with a
concrete address), `SymRegs`, symbolic memory `SMem`, and `Match σ s sm c` (a concrete
configuration realizes the symbolic registers and memory under valuation σ).
Symbolic addresses and pointer-valued memory: `SymVal.ptr` carries a symbolic address,
`SymVal.concrete`/`MatchVal` give the concrete value of every symbolic value (integer,
pointer, float), and memory is a newest-first write list with a concrete interpretation
(`SMem.concrete`, `MatchMem` as memory equality). `SMem.load_concrete` reads the newest
write at an address under the `SMem.Stable` side condition (addresses nonnegative and
syntactically distinct when concretely distinct); `symLoad_sound`/`symLoad_ptr_sound` and
the general `symStore_sound` (any stored value) prove load/store soundness.
Path-sensitive memory: `SMem.loadPaths` returns each possible value with the path
condition under which it is read (`e' = ae` / `e' ≠ ae` per newer write), and
`SMem.loadPaths_concrete` proves every outcome is the concrete value when its path holds
(nonnegativity of addresses stays an assumption). This is the alternative to the
`SMem.Stable` no-alias condition. Threaded through the state: `SymState.loadPaths`
produces one state/memory outcome per path (`path := pc ++ st.path`), and
`symLoadPaths_step_sound` proves each outcome sound: if its path condition holds, the
loaded register matches the concrete `OpLoad` result. `SymState.loadStep` is the
path-sensitive default load step: the `loadPaths` outcomes, or - when no write targets the
read's storage class - one outcome binding the result to zero, the model's value for
initial memory; `loadStep_sound` proves every outcome sound if its path holds, given that
the address is nonnegative and initial memory there is zero.
The two load models are related: `SMem.load_mem_loadPaths` proves that under
`SMem.Stable` every syntactic load result is a path-sensitive outcome whose path
condition holds, so the `SMem.Stable`-based theorem is a branch of the path-sensitive
one. The general step engine gets a
path-sensitive variant: `SymState.stepPaths` (a load yields the `loadPaths` outcomes,
every other instruction the ordinary step), with `stepPaths_load_sound` and
`stepPaths_not_load`, and `SMem.loadPaths_nil_iff` (an empty outcome list means no write targets the read storage class); for non-load instructions `stepPaths_sound_of_step` reduces
soundness to the ordinary step lemmas (`stepPaths_ibin_sound`, `stepPaths_store_sound`,
`stepPaths_fadd_sound`, `stepPaths_fdiv_sound`, `stepPaths_select_sound`,
`stepPaths_neg_sound`, `stepPaths_copy_sound`). Step
soundness proved so far: `symIBin_sound` (`OpIAdd`/`OpISub`/`OpIMul`),
`symLoad_sound` and `symStore_sound`, the first merge lemma
(`SymVal.merge_int_sound`, via `ite_eval_correct`: both branches agreeing with the same
concrete value make the merged `ite` sound), and `merge_matchRegs_sound`: the merged
register file `SymRegs.merge` matches the same concrete configuration as both branches.
Float step soundness: `MatchFloat` (a component of `MatchRegs`), `SymRegs.symFAdd` and
`symFAdd_sound` (`OpFAdd`, now concluding the full `Match`), `SymRegs.symFDiv` and
`symFDiv_sound` (`OpFDiv`), resting on
`floatBin_emod_x`/`floatBin_emod_y` (the result depends on operands only through their
residues) and `floatBin_range` (a result is already a `w`-bit pattern).
Simplification: `SymExpr.simplify` (bottom-up constant folding through
`foldAdd`/`foldSub`/`foldMul`) and `SymExpr.eval_simplify` (it preserves `eval`).
Path conditions: `SymCond` (`nz`/`eq`), `PathCond`, `Holds`, `SymState` (registers +
path), `SymState.branch`, `MatchWith`, `holds_branch_true`/`holds_branch_false`, and
`merge_branches_sound`: merging the two branches of a conditional is sound under the
parent path (`merge_state_sound`).
Steps on the path-carrying state: `SymState.step` (a load takes the first
path-sensitive outcome of `loadPaths`, extending the path; every other instruction
the deterministic effect), `step_path` (a non-load instruction leaves the path
unchanged), and `MatchWith` soundness for the modelled instructions
(`step_ibin_sound`, `step_load_sound` (path-based, requiring the outcome path to
hold), `step_store_sound`; `step_fadd_sound` preserves `MatchWith` and the separate
`MatchFloat` predicate, via `MatchRegs.setFloat`/`MatchFloat.setFloat`).
Select (branching): `OpSelect` in the syntax and `exec`, `SymExpr.emod` (the
width-truncated condition), `SymRegs.symSelect` and `symSelect_sound` (the merged `ite`
follows the branch the concrete execution takes, via `MatchRegs.upd`);
`holds_select_true`/`holds_select_false` identify the two outcomes with the `nz`/`eq` path
conditions used by `SymState.branch` and `merge_branches_sound`; `stepRegs` runs it
(`step_select_sound`, `stepPre_select_sound`, `stepSimp_select_sound`).
Negation: `OpSNegate` in the syntax and `exec`, `SymRegs.symNeg` and `symNeg_sound`, with
`step_neg_sound`/`stepPre_neg_sound`/`stepSimp_neg_sound` in the step engine.
Copy: `OpCopyObject` in the syntax and `exec`, `SymRegs.symCopy` and `symCopy_sound`, with
`step_copy_sound`/`stepPre_copy_sound`/`stepSimp_copy_sound`.
Unsigned conversion: `OpUConvert` in the syntax and `exec`, `SymRegs.symUConvert` and
`symUConvert_sound` (the operand's expression reduced modulo its own width, matching the
concrete truncation), with the step, pre-simplified, post-simplified and path-sensitive
wrappers.
Shift: `OpShiftLeftLogical` in the syntax and `exec`, `SymRegs.symShl` and `symShl_sound`
(the exponent is reduced modulo its operand width so its `toNat` is the concrete shift
amount; `pow_two_emod` and `mul_pow_two_emod` are the modular lemmas), with the four
wrapper levels.
Bridge to the existing metatheory: `lean/PtxSem/Spirv/Bridge.lean` defines
`SymExpr.Supported` and a partial translation `SymExpr.toTerm` into
`PtxSem.Symbolic.SymTerm` (constants width-reduced, variables as `Var.param`,
add/sub/mul as PTX `ibin`, everything else `unknown`), and **`SymExpr.toTerm_eval`**:
for supported expressions, `SymTerm.eval` agrees with `SymExpr.eval` modulo the
integer width (unsigned type, environment mapping each parameter to its
variable's value; helper `fn2_eval_ibin_unsigned`). This needed `@[expose]` on
`Fn2.eval` and `SymTerm.eval` (module visibility only, no semantic change).
Register-level bridge: `SymVal.toTerm` (integer values only), `MatchTerms` (the term
file realizes the SPIR-V file) and `symIBin_matchTerms` (the correspondence is preserved
by a symbolic integer-binary step); the PTX side is modelled as a function `Id → SymTerm`,
an abstraction of the real `SymRegs` hash map. The same correspondence is restated
against the real `PtxSem.Symbolic.SymRegs`: `MatchTermsMap` and `symIBin_matchTermsMap`,
using `@[expose]`d `SymRegs.get`/`SymRegs.set` (module visibility only) and the local
`get_set`/`get_set_ne` lemmas; `stepRegs_ibin_matchTerms`/`step_ibin_matchTerms` (and the
`*Map` forms) lift it to the actual path-carrying `SymState.step`/`stepRegs` engine. `symCopy_matchTerms`/`step_copy_matchTerms` (and `*Map` forms) preserve the correspondence for `OpCopyObject`.
`symRegs_get_set`/`symRegs_get_set_ne` lemmas.
Simplified steps: `SymState.simplify` folds register expressions,
`MatchRegs.simplify`/`simplify_matchWith_sound` prove it preserves matching,
`SymState.stepSimp` simplifies the result of each step (`stepSimp_*` for the covered
instructions) and `SymState.stepPre` simplifies the operands first
(`stepPre_ibin_sound`, `stepPre_load_sound`, `stepPre_store_sound`,
`stepPre_fadd_sound`, `stepPre_fdiv_sound`).
Reads-from: `ReadsFrom` (an earlier write to the location read by a load, with the
read observing the write's value - events carry `Ev.val` - and no write in between:
reads-from consistent with the modification order, `ReadsFrom.no_write_between`) is
part of happens-before (`hb_of_readsFrom`), and `raceFree_of_separated` extends the
DRF lemma to barrier, synchronizes-with and reads-from separation.
Build: `LAKE_JOBS=2 lake -d lean build` → `Build completed successfully (4026 jobs).`
Axioms: `propext` (plus `Quot.sound` on the `decide` examples); no `sorryAx`.

**Status update (continuation, verified).** Full build: `LAKE_JOBS=2 lake -d lean build`
(container `localhost/tensorlean-lean:4.34.1`) -> `Build completed successfully (4027 jobs)`,
exit 0. `grep -R "sorry\|admit" lean/PtxSem/Spirv/` -> none. Sampled `#print axioms` for new
theorems show only `propext` / `Classical.choice` / `Quot.sound` (no `sorryAx`).

Additional proved work in this continuation (not a claim that the mock-up is finished):
- Symbolic bitwise ibin: `SymExpr.band/bor/bxor` (Nat.land/lor/xor on width-modular reps),
  `SymExpr.ofIBin` mapping, and proved step/stepSimp/stepPre/stepPaths soundness for
  and/or/xor (`symIBin_bitwise_sound`, ...).
- Bridge extensions: `IOp.toIBin`/`SymExpr.toTerm` for and/or/xor; `SymExpr.Supported`/
  `toTerm_eval` extended with width-consistent bitwise cases; bitwise ibin MatchTerms/Map +
  step/stepRegs/path-carrying correspondence; neg result-correspondence bridge; path-carrying
  bridge for no-reg-change ops (atom/barrier/controlBarrier/memoryBarrier/return/store) and
  for ibin/copy, plus path-carrying frame bridge for select/ineg/shl/fadd/fdiv/uconvert.
- Simplification integration (safe): `SymRegs.simplify`, `SymRegs.stepRegsSimp`, and
  `SymState.stepPre_regs_eq_stepRegsSimp` (stepPre's non-load register effect is stepRegsSimp).
- Vulkan/mo/rf/hb subset additions: `Ev.hb_strict_partial`, `Ev.before_acyclic2`,
  `no_rf_hb_mo_cycle`, `no_mo_hb_rf_cycle`, `no_rf_hb_rf_mo_cycle`, `no_ww_hb_mo_cycle`,
  `coherence_no_cycles`, `ReadsFrom.unique_source`, `ReadsFrom.mo_latest_before`,
  `hb_mo_trans`, `mo_hb_trans`, `hb_write_before_source_before_read`,
  `ReadsFrom.val_eq/src_is_write/read_is_read`, explicit `FromRead` (fr) relation with
  `ReadsFrom.not_before_source` / `ReadsFrom.irrefl` / `SyncWith.irrefl` (rf/sw ordering irreflexivity consequences),
  `FromRead.not_hb` (fr;hb no-cycle), `FromRead.mo_after_source`, `FromRead.write/same_loc/ne_read/ne_source/src_before_read/read_mem/source_mem`,
  named `SCPerLocation` property + `sc_per_location`,
  named `Consistent` log predicate + `Consistent.vulkan_axiom_subset/sc_per_location/no_hb_cycle_sameLoc/rf_not_hb_back/hb_mo_trans/mo_hb_trans/coherence_no_cycles`,
  named `VulkanAxiomSubset` + `vulkan_axiom_subset_holds` (+ mo_total/rf_unique/sc_per_location/corw/cowr/coww/corr projections) (mo-totality + rf-uniqueness + SC-per-location as explicit axiom subset),
  `vulkan_consistency_bundle` (mo-totality + rf-uniqueness + SC-per-location coherence bundle), and
  `SyncWith.before/makesAvailable/makesVisible/same_loc` accessors.
- Symbolic-array/state small properties: `SMem.loadPaths_nil`, `SMem.loadPaths_store_same`,
  `SMem.loadPaths_store_diff_addr` (aliasing eq-path + disequality-guarded older outcomes),
  `SMem.loadPaths_store_diff_sc` (different storage class does not alias),
  `SMem.concrete_store_same` / `SMem.concrete_store_diff_sc` / `SMem.concrete_store_diff_addr`
  (concrete memory readback/non-aliasing for symbolic stores),
  `step_store_then_loadPaths_same` / `step_store_then_step_load_same` (store-then-load same
  symbolic address returns the stored value on the empty path in the path-carrying model),
  `step_store_mem` (store step memory form),
  `step_store_then_load_mem` (store then load preserves stored symbolic memory),
  `step_store_same_concrete` / `step_store_diff_sc_concrete` (state-step store effects on concrete memory),
  `step_store_diff_sc_load_concrete` (disjoint-storage-class store leaves loaded concrete address unchanged),
  `step_store_diff_sc_then_loadPaths_fst` (disjoint-storage-class store preserves path-carrying load state outcomes),
  `SymState.loadPaths_mem` / `SymState.loadPaths_none` / `SymState.loadPaths_not_ptr` / `SymState.loadPaths_empty_mem` / `step_load_mem` / `stepPaths_load_mem` / `step_load_eq_first_loadPath` / `SymState.loadStep_not_ptr` (load path/memory/default-step properties),
  `SymRegs.stepMem_eq_of_not_store` / `step_mem_of_not_store` (non-store ops preserve symbolic memory),
  `stepPaths_mem_of_not_store` (all non-store path-carrying outcomes preserve symbolic memory),
  `stepPaths_store_mem` (store stepPaths carries stepped memory), and
  `stepPaths_non_load` (non-load stepPaths is singleton).

**Still not done (remaining gaps, honest):**
- **Not a complete Vulkan axiom/interaction model.** The current model proves a coherence
  subset (SC-per-location / CoWW,CoRW,CoWR,CoRR, mo_strict_total, hb strict-partial/acyclic2,
  no-cycle interactions, rf source uniqueness) but not the full Vulkan memory-model
  axiom/interaction set.
- **No full path-carrying `SymState`/symbolic-array theory.** Bridge covers selected
  supported-expr/ibin/copy/neg/frame/register-preservation correspondences (including bitwise
  and some path-carrying ops/frames) and SMem/SymState have basic path-carrying properties (loadPaths/store-load/concrete, loadPaths_mem/loadStep_mem, loadPaths/loadStep path-monotonicity, store-then-loadStep_same); this is not a full theory (no general symbolic-array memory model, no full path-merging state proof, no path-carrying symbolic-exec-equivalence theorem for the broader instruction set).
- **Simplification bridge is partly structural, partly semantic (not fully commuting at term structure).**
  `SymExpr/SymVal/SymRegs.simplify` defs were moved earlier (before `symIBin/stepRegs`) to remove the forward-ref blocker. Operand reads are now simplified in `symIBin/symNeg/symCopy/symFAdd/symFDiv/symUConvert/symSelect/symShl` (and `OpSConvert` via `symUConvert`), with soundness/bridge proofs updated. For ibin/neg/copy the register-level SymTerm bridge was refactored to target simplified terms (`ea.simplify.toTerm` / `v.simplify.toTerm`) instead of original rf-term lookup (structural API change). A semantic commuting bridge exists at eval level for the supported fragment (`SymExpr.simplify_supported`, `SymExpr.toTerm_simplify_eval`) and original-rf-shaped semantic recovery exists for simplified ibin/neg/copy bridge terms (`ibin/neg/copy_simplified_term_sem_eq_original`). `stepRegsSimp` + proved `stepPre` equivalence still exist. A full commuting `toTerm`-structure equality now exists: `SymExpr.toTerm_simplifyFold` (`e.simplify.toTerm t = SymTerm.simplifyFold (e.toTerm t)` for every expression, with `SymTerm.simplifyFold` the term-level mirror of `SymExpr.simplify`'s constant folding), and original-rf-shaped structural register-bridge recovery exists for simplified ibin/neg/copy (`ibin/neg/copy_simplified_term_struct_original`: the refactored bridge terms are the original-rf-shaped frames with `simplifyFold` applied to their operand leaves). **Remaining:** the register-level bridge API still stores simplified terms at the `rf.set` sites (recovery is via the structural theorems, not an API reversion); no other `stepRegs` operand-read site remains unsimplified.
- **Symbolic/exec instruction/semantic coverage remains a subset.** Covered: **all
  twelve `IOp` constructors via `.ibin`** — add/sub/mul/and/or/xor, sdiv/udiv/smod/umod
  (div/mod family: `symIBin_divmod_sound`/`step_ibin_divmod_sound`, the
  `*_ibin_divmod_matchTerms(Map)` bridge family, `SymExpr.idiv/imod`), and shl/shr
  (`symIBin_shl_sound`/`symIBin_shr_sound` + `step_ibin_shl/shr_sound`: shl mirrors
  `symShl`'s reduced-shift-amount shape and the `mul_pow_two_emod` argument; shr uses
  Euclidean division on the width-reduced dividend, with `Int.tdiv_eq_ediv` covering
  signed result types; bridges: frame-only for shl — `step_ibin_shl_matchTerms(Map)_frame`
  and `stepPaths_..._frame`, matching the dedicated `OpShl` frames since the shift
  destination term is not claimed — and destination-claiming for shr:
  `symIBin_shr_matchTerms(Map)`, `step*_ibin_shr_*`, `stepPaths_ibin_shr_matchTermsMap`,
  with `SymExpr.toTerm` mapping shl/shr to `Fn2.shl`/`Fn2.shr` and
  `toTerm_simplifyFold` covering the commuting square for all sixteen constructors;
  `IOp.symSupported` and `SymExpr.ofIBin` are now total over `IOp`, so
  `SymExpr.ofIBin_unsupported` is vacuous), **integer comparisons** (`OpIEqual` and
  friends via the new `Op.icmp`: `signedOf`/`intCmp` in exec, `SymExpr.icmp` with
  `symIcmp_sound`/`step_icmp_sound` and `stepSimp`/`stepPre`/`stepPaths` wrappers,
  `Fn2.setp` result terms via `ICmp.toCmp`/`ICmp.setpTy`, bridges
  `symIcmp_matchTerms(Map)`/`step*_icmp_*`/`stepPaths_icmp_matchTermsMap`; the boolean
  result is the integer 0/1 at the operands' width — the representation `OpSelect`
  already consumes as its condition; the divmod/shl/shr families also gained their
  `stepSimp`/`stepPre`/`stepPaths` soundness wrappers in this increment), load/store,
  fadd/fsub/fmul/fdiv (all four float operations — `symFSub`/`symFMul` +
  the sixteen scalar/vector wrappers), select, ineg, copy, uconvert/sconvert (incl.
  step/stepSimp/stepPre/stepPaths soundness), the dedicated
  `OpShl`, barriers/return/atom (frame). `SymExpr.Supported`/`toTerm_eval` (the
  eval-correspondence fragment) still cover only const/var/add/sub/mul/bitwise — shifts,
  div/mod and comparisons translate to terms but stay outside that fragment. **Bitcast**
  (`Op.bitcast`, the tag-changing int↔float reinterpretations at equal width) is covered:
  `Op.bitcast` + exec, `SymRegs.symBitcast` (a value-level tag swap — no new `SymExpr`),
  `symBitcast_sound`/`step_bitcast_sound` + `stepSimp`/`stepPre`/`stepPaths` wrappers, and
  frame bridges `step_bitcast_matchTerms(Map)_frame` + `stepPaths_..._frame` (the
  destination's term shape changes, so only non-destination registers are claimed, like
  the other shape-changing instructions); identity and pointer bitcasts report `wrong`.
  **Logical operations**
  (`OpLogicalAnd`/`OpLogicalOr`/`OpLogicalNot` on the 0/1 boolean representation): exec
  uses the same `Nat.land`/`lor`/`xor` formulas the symbolic layer evaluates (on boolean
  operands the bitwise formulas agree with the logical ones), with
  `symLogicalAnd/Or/Not_sound` + `step`/`stepSimp`/`stepPre`/`stepPaths` wrappers —
  and/or dispatch through `symIBin` with `IOp.and`/`IOp.or`, so their bridges reuse the
  bitwise matchTerms theorems, while not gets its own `symLogicalNot` and
  xor-with-1 result term. **Control flow (bounded)**: `OpLabel` (a no-op), `OpBranch` and
  `OpBranchConditional` (program-counter updates with the nonzero condition convention)
  are modeled — the driver (`step`) preserves a jump instruction's computed target via
  `Op.isJump` instead of incrementing the pc, with driver-level landing theorems
  (`step_branch_pc`, `step_branchConditional_pc`), register-preservation soundness for
  all three (`step_label/branch/branchConditional_sound` + stepSimp/stepPre/stepPaths
  wrappers) and barrier-style term bridges; `Match` does not relate the pc, so the
  correspondence is preserved. Structured-control-flow declarations `OpLoopMerge`/`OpSelectionMerge` (no-op recordings of the merge target and control hint) and label resolution (`Module.targetsResolved`, with the `label 0; branch 0` instance) are now modeled; bounded **merge validation** — `Module.mergesResolved` and the combined `Module.cfResolved` well-formedness predicates with proved instances (`cfResolved_label_branch_merge`, `not_targetsResolved_branch_out_of_range`) — are modeled, as is the bounded **forward-merge discipline** — `Module.mergesForward` (every merge target strictly after its own instruction) with proved instances covering the double-witness `branchConditional` case (`targetsResolved_branchConditional`, `mergesForward_selectionMerge`, `not_mergesForward_merge_in_place`), and the bounded **back-edge discipline** — `Module.branchesForward` (every branch target strictly after its own instruction) with positive/negative instances (`branchesForward_branch`, `not_branchesForward_branch_back`, `not_branchesForward_cond_back`) and the bounded **nesting discipline** — `Module.blocksNest` (a branch originating inside a structured block lands inside the block or at its merge target, so blocks do not let their branches escape) with positive instances for selection and loop blocks (`cfDiscipline_branchConditional`, `blocksNest_loopMerge`) and a negative one (`not_blocksNest_branch_escapes`) — and the bounded **dominance discipline** — `Module.mergesDominate` (the merge instruction dominates every position from itself through its merge target, via the successor-path reachability `Module.Next`/`Module.AvReaches` and `Module.dominates` — no path from the entry reaches the merge block while avoiding the merge instruction), with instances `mergesDominate_branchConditional` and `not_mergesDominate_branch_skips_merge` (a branch before the merge jumps straight to the merge target, so the obligation fails); all bundled into the bounded structured-CF checklist `Module.cfDiscipline` (targets resolve + merges forward + branches forward + blocks nest + merges dominate) and its instance `cfDiscipline_branchConditional` (pairwise dominance is completed below by `dominates_entry` and the `mergesDominate` obligations). The **loop-aware relaxation of the back-edge discipline** is now modeled:
  `Module.loopBackEdgeAt` (an `OpLoopMerge merge cont` at `h` with the branch
  at `q` inside the body — `h < cont ≤ q < merge` — targeting the header
  `h + 1`) and `Module.branchesLoopShaped` (every branch target is strictly
  forward **or** such a shaped back-edge) relax `branchesForward`, which
  rejects every backward jump; `branchesForward_branchesLoopShaped` proves
  the relaxation is conservative, `Module.cfDisciplineLoops` is the
  loop-aware checklist (identical to `cfDiscipline` except
  `branchesLoopShaped`), `cfDiscipline_cfDisciplineLoops` gives the
  containment, and the eight-instruction instance `loopEx`
  (`label; loopMerge 6 4; header; conditional exit/continue; continue;
  back-edge to header; merge; return`) is proved with the full instance set
  (`targetsResolved_loop`, `mergesResolved_loop`, `mergesForward_loop`,
  `branchesLoopShaped_loop`, `blocksNest_loop`, `mergesDominate_loop`,
  `cfDisciplineLoops_loop`), plus the negative instance
  `not_branchesLoopShaped_free_back` (a backward branch with no enclosing
  loop declaration is still rejected). **Vector integer arithmetic** — the componentwise application of the integer operations to vector-typed operands — is now modeled for **all twelve `IOp`s** (add/sub/mul, sdiv/udiv/smod/umod under their success conditions, and/or/xor, shl/shr): `Val.zipIBin`/`SymVal.zipOfIBin` zip the components at the result type's component width (with `eval_ofIBin_intBin` the twelve-operation formula correspondence (emod lemmas for the arithmetic, the double-emod congruence for the bitwise, `mul_pow_two_emod` for shl, `Int.tdiv_eq_ediv` for signed shr, zero-condition splits for div/mod) and `SymVal.zipOfIBin_concrete` the elementwise commutation lemma), the `.ibin` exec case gains a vector branch (component-type lookup and component-count guards, `exec_ibin_vector_count`), and `symIBin_vector_sound` plus the `step`/`stepSimp`/`stepPre`/`stepPaths` wrappers cover it (the scalar soundness and bridge families are premise-pinned to scalar types, so they are unaffected); the vector variants of **logical and/or** are now modeled — with the width-free component handling the boolean representation requires: `Val.zipLogical` pairs equal-width integer components (the width comes from each pair, since `.bool` carries none), the `.logicalAnd`/`.logicalOr` exec cases gain vector arms (component-type and component-count guards, `exec_logicalAnd/Or_vector_count`), `SymVal.zipLogical_concrete` is the commutation lemma, and `symLogicalAnd/Or_vector_sound` + the four wrapper families each reuse the existing symbolic `symIBin` vec case (logical dispatches through `IOp.and`/`IOp.or`); the vector variant of **logical-not** is also modeled — `Val.mapNot`/`SymVal.mapNotS` map the components (each carries its own width, as in the scalar operation), the `.logicalNot` exec case gains a vector arm (`exec_logicalNot_vector_count` guard), `eval_bxor_one` is the formula correspondence and `SymVal.mapNotS_concrete` the commutation lemma, with `symLogicalNot_vector_sound` + the four wrappers; the vector variant of **integer comparisons** is also modeled — `Val.zipIcmp`/`SymVal.zipIcmpS` pair equal-width components (each boolean result component carries the pair's width, as in the scalar comparison), the `.icmp` exec case gains a vector arm (`exec_icmp_vector_count` guard), `eval_icmp` is the formula correspondence and `SymVal.zipIcmpS_concrete` the commutation lemma, with `symIcmp_vector_sound` + the four wrappers; the vector variant of **float arithmetic** is now modeled — `Val.zipFbin` pairs components at the result type's float width (like the integer families), `SymExpr.ofFOp`/`SymVal.zipFbinS` build the componentwise float expressions (`ofFOp` is now total over `FOp` — `fadd`/`fsub`/`fmul`/`fdiv` — so the symbolic mirror is faithful for all four float operations, and `zipFbinS_concrete`'s `hop` covers all four), the `.fbin` exec case gains a vector arm (`exec_fbin_vector_count` guard), `SymVal.zipFbinS_concrete` is the commutation lemma (head bridged by `floatBin_emod_x/y` + `Option.getD_some`), and `symFAdd/symFDiv_vector_sound` + the four wrappers each plus the fadd/fdiv frame bridges' component splits complete the family — **the vector-variant families (integer arithmetic, logical, comparisons, float) are thereby complete**; the structured-CF **dominance validation is also complete for the subset** — `mergesDominate` checks the spec's header-dominates-construct obligations, `dominates_entry` records that the entry dominates every position (both `AvReaches` constructors carry the avoidance side condition, so a derivation starting on the entry is impossible), and `not_dominates_late_entry` shows the predicate discriminates non-entry pairs — general pairwise dominance beyond these obligations imposes no further check in this forward-jump subset. **Value-level composites** are now modeled: `Val.vec`/`SymVal.vec` record vector/array/matrix values as a component list; `OpCompositeConstruct`/`OpCompositeExtract`/`OpCompositeInsert` have exec cases (composite-type and component-count guards, index-path validation, `SpvTy.fits` component-count checks) with a symbolic mirror (`SymRegs.symCompositeConstruct/Extract/Insert`), step soundness (`symComposite*_sound`) and the full wrapper family (`step`/`stepSimp`/`stepPre`/`stepPaths`), backed by the commutation lemmas `List.mapM_concrete`, `SymVal.extract_concrete`, `SymVal.insert_concrete` and the fourth `MatchVec` component of `MatchRegs` (`MatchRegs.concrete`/`upd`/`simplify` extended; `MatchRegs.upd_not_vec` for non-composite destinations). The shape *types* themselves are now modeled: `SpvTy.vector`/`array`/`matrix` (component/element/column ids stored unresolved, like `pointer`'s pointee; lengths as resolved naturals, like branch targets), `OpTypeVector`/`OpTypeArray`/`OpTypeMatrix` with SPIR-V's positive-count guards (`exec_typeVector/array/matrix` + `_zero` theorems), following the existing type-declaration treatment (no register/memory soundness obligations — `Match` does not relate types; `SpvTy.fits` matches composites by component count).

  **Array addressing** — `OpAccessChain` — is now modeled for **single-index** chains:
  the result pointer is the base plus the width-reduced index under the model's
  element-granular addressing (multi-index/nested/struct descent reports `wrong` —
  recorded limitation): `Op.accessChain` + the `exec` case (storage-class, integer-index
  and one-index checks), `symAccessChain` with `symAccessChain_sound` (the load bridges'
  nonnegative-base side condition), the four wrappers, the guards
  `exec_accessChain_multi_index`/`exec_accessChain_no_type`, and frame bridges
  (`step_accessChain_matchTerms(Map)_frame` + the path-carrying variant — the destination
  is a pointer, which carries no PTX term, so only non-destination registers are claimed).

  **Scalar `OpFSub`/`OpFMul` are now claimed** (they were silently unclaimed: `exec`'s
  `floatBin` computed them but `stepRegs` only dispatched `fadd`/`fdiv`): `SymExpr`
  gained `.fsub`/`.fmul` constructors — the old `ofFOp` catch-all mapped sub/mul **to
  `fadd`**, which could not be sound — `ofFOp` is total over `FOp`, `eval`/`simplify`/
  `eval_simplify` and the Bridge's `Supported`/`toTerm_eval`/`toTerm_simplifyFold` rows
  grew the two cases, `symFSub`/`symFMul` have eq lemmas and `symFSub/symFMul_sound`
  (plus the vector twins), `SymVal.zipFbinS_concrete`'s `hop` generalized from
  `add ∨ div` to `add ∨ sub ∨ mul ∨ div`, `stepRegs` dispatches `.fbin .sub/.mul`, and
  the sixteen `step`/`stepSimp`/`stepPre`/`stepPaths` scalar+vector wrappers plus the
  fsub/fmul frame bridges complete the family — **all four float operations are now
  modeled on both the concrete and symbolic sides**.

  **Subgroup collectives** — `OpGroupNonUniformShuffle`/`ShuffleUp`/`ShuffleDown`/
  `Broadcast`/`All`/`Any`/`Reduce` — are now modeled at the **workgroup level** (`groupStep` in
  `Workgroup.lean`, intercepted by `wstep` before the single-invocation `step`, which
  rejects them via the `exec_groupOp_wrong` guard): the group is the whole workgroup
  (stated simplification — real subgroups are partitions of the workgroup, so the model
  reads only values other invocations actually hold but may read across a partition
  boundary hardware would not), out-of-range shuffle-up/down sources fall back to the
  invoking invocation's own value (SPIR-V leaves that case undefined, so any refinement
  is sound), and a non-`Subgroup` scope, a bad source id/delta or a missing source value
  reports `wrong`. `All`/`Any` read every invocation's integer at `value` through the
  `groupIntVals` group read (a hole anywhere in the group reports `wrong`) and store the
  32-bit `1`/`0`; `Reduce` sums the group's integers modulo `2 ^ 32` at the plain
  `Reduce` operation (`gop = 0`) and rejects the scans. Proved:
  `groupAdvance_mem`/`groupAdvance_invs_ne` (memory and frame),
  the computation equations (`groupStep_groupShuffle`/`groupBroadcast`/
  `groupShuffleDown`(+`_own`)/`groupShuffleUp`(+`_own`) and
  `groupStep_groupAll`(+`_zero`)/`groupStep_groupAny`(+`_zero`)/`groupStep_groupReduce`),
  seven scope guards (one per op), bad-id and missing-value guards (including the
  `groupIntVals = none` hole guards), the `groupStep_groupReduce_scan` rejection, the
  `wstep`-level wrappers (`wstep_groupAll` added) and a two-invocation `wrun` example
  (`exShuffle_result`: both invocations read `42` into register 10). Recorded limits:
  the result type operand is not checked, elect/ballot
  (`GroupNonUniformElect/Ballot`) remain unmodeled, the `Reduce` scans are rejected, and — like the rest
  of the workgroup phase — the collective layer is concrete-level: there is no symbolic
  `Match` layer for `wstep` yet.

  **Integer dot product + quantization block theory** (the MMQ path) are now modeled on
  the scalar-int vector shape: `OpUDot`/`OpSDot` with an explicit `packed` flag
  (SPIR-V derives the packed/unpacked interpretation from `DotProductInput*`
  capabilities, which the model does not track — recorded limitation). `exec` delegates
  to `dotStep` (equal-length, nonempty integer components at the result width; the
  wider-result unpacked form reports `wrong` — recorded), the symbolic mirror is
  `SymVal.zipIDotS` (with `sg`/`packed` flags, mirroring `dotResult`'s checks —
  `SymExpr.dotSum` for the unpacked reading, `SymExpr.dotSumPacked` +
  `packedPair`/`packedByte`/`sgbyte` for the packed 4×8 reading), and soundness rests on the
  correspondence chains
  `zipIDotS_concrete` (via `intsW_map_concrete(_cons)`, `allIntsW_of_intsW`,
  `dotProd_emod_some`, `dotSum_eval`, `map_eval_mod`, `intExprs_length`) and
  `zipIDotS_packed_concrete` (via `packedBytes_eval`, `packedByte_eval_bounds`,
  `sgbyte_eval`, `packedPair_eval`, `dotSumPacked_eval`; forces `w = 32`) with
  `symUDot_sound`/`symSDot_sound` + the eight `step`/`stepSimp`/`stepPre`/`stepPaths`
  wrappers (sharing `Match_setVal_int`), guards `exec_dot_no_type`/`exec_dot_len`, and
  frame bridges. The
  **quantization block theory** is `dotProd_scale_left`/`dotProd_scale_left_emod`:
  factoring a block's scale out of a quantized dot product is exact in the integers
  (hence mod any width) — the algebra that lets a quantized integer dot stand in for
  the scale-times-dequantized dot on the MMQ path.

  **Extended instructions** — `OpExtInst` for the single-operand GLSL.std.450
  instructions `Exp` (27), `Tanh` (21), `FAbs` (4) and `Round` (1) — scalar
  and vector component shapes — plus `Clamp` (43) modelled as its
  own `Op.fclamp` constructor (three operands, following the `OpBarrier`
  precedent), the binary `FMax` (40)/`Pow` (26) as `Op.fext2`, the fused
  `Fma` (50) as `Op.ffma` and the integer `UMin` (38) as `Op.iumin`
  (increments #7/#9), plus the binary `VectorTimesScalar` (12) as
  `Op.vectimescalar` (increment #10, the first modeled *binary* form on the
  scalar float type) — are now modeled on the scalar float
  type: `ratExp` is the model's exponential (a fixed 64-term Taylor polynomial —
  a deterministic approximation, **not** the correctly-rounded IEEE value;
  agreement with hardware is not claimed, a recorded limitation), `glslCore`
  mirrors `floatCore`'s conventions (NaN operand → canonical qNaN,
  `exp(+∞)=+∞`/`exp(-∞)=0`/`tanh(±∞)=±1`, zero denominator → qNaN), `glslApp`
  mirrors `floatBin` (with `glslApp_emod` the residue lemma), and the `exec`
  case checks the instruction number and operand width. `Clamp` is
  `min(max(x, lo), hi)` in the extended-real order through
  `glslClampCore`/`glslClamp` (NaN operand → canonical qNaN, infinities clamp
  in the extended order; `glslClamp_emod` the residue lemma; guards
  `exec_fclamp_no_type`/`exec_fclamp_bad_width`; `Pow` uses an exact
  integer-exponent fast path and otherwise the model's Taylor
  `exp (y · ln x)` via `ratLog`, `Fma` is the fused exact product-sum
  rounded once, `UMin` is the minimum of the unsigned residues — all
  deterministic conventions, hardware agreement not claimed). The symbolic side is
  `SymExpr.fext` with `symFExt` + `symFExt_sound` (scalar and vector) and
  `SymExpr.fclamp` with `symFClamp` + `symFClamp_sound` (scalar and
  vector), plus `SymExpr.fext2`/`ffma`/`iumin` with `symFext2_sound`/
  `symFFma_sound`/`symIUmin_sound` (the same `hsame`/`hz` bridge
  shape as `symFAdd_sound`, since both sides call the same
  `glslApp`/`glslBinApp`/`glslFmaApp`/`iuminApp`), the wrapper families,
  `exec_extInst_unsupported`/`exec_extInst_no_type` guards and
  frame bridges (the `fclamp` frames too). Recorded limits: the
  extended-instruction-set operand is not
  checked (GLSL.std.450 assumed), vector operands report `wrong`, and other
  GLSL.std.450 instructions (`Pow`, `Sqrt`, ...) are unmodeled.
- **Bitwise SymTerm result bridge is partial by design:** toTerm maps band/bor/bxor but
  Supported/toTerm_eval use a width-consistent condition; wider SymTerm/IBin/array theory is
  not complete.

- **SPIR-V binary decoder — increment #11 (foundation).** `lean/PtxSem/Spirv/Decode.lean`
  is the front half of the decoder milestone (`SPIRV_PORT.md` §3: "A SPIR-V port needs a
  SPIR-V binary decoder instead" of the PTX text lexer/parser). It decodes the *word
  stream* of a real SPIR-V binary — a 5-word header (magic `0x07230203`, version,
  generator, bound, schema) plus the instruction stream, where each instruction's first
  word packs the opcode (low 16 bits) and total word count (high 16 bits) — into
  `RawInst` (opcode, word count, operand words), without yet interpreting operands into
  the `Op` type. Declarations: `spirvMagic`, `SpirvHeader`, `RawInst`, `decodeHeader`,
  `decodeInstsFuel` (structurally-recursive on a fuel bound = input length, which always
  suffices since every instruction consumes ≥ 1 word), `decodeInsts`, `SpirvModule`,
  `decodeModule`, `instsWords`, and the soundness lemmas `instsWords_cons`,
  `decodeInstsFuel_partition` (a successful decode exactly partitions the input — the
  summed word counts equal the input length, no word lost or invented),
  `decodeHeader_len` (the header consumes exactly 5 words), and `decodeModule_partition`
  (`5 + instsWords insts = ws.length`). Malformed input (bad magic, zero word count, a
  truncated instruction) reports `Except.error` rather than looping.
  **Validated against the real ggml modules**: decoding `fa_cm2_f16.spv` yields
  `insts=3470 bound=2292 ver=67072 words=14311`, matching `coverage.py` and a Python
  reference decoder exactly on all five artifacts (5686/5714/5699/6604/3470
  instructions, exact word consumption). Recorded limits: mapping raw opcodes onto `Op`
  and the structural normalisation that inlines `OpFunctionCall`/`OpReturnValue`, lowers
  `OpPhi` and expands `OpSwitch` are the decoder milestone's **next** increment; this is
  the foundation it stands on.

- **SPIR-V binary decoder — increment #12 (opcode → `Op` mapping).** `decodeOp :
  RawInst → Except String Op` maps a decoded raw instruction's opcode and operands onto
  the `Op` subset, covering the direct (non-normalisation) semantic core: type
  declarations (`Void`/`Bool`/`Int`/`Float`/`Vector`), memory (`load`/`store`/
  `accessChain`), integer arithmetic **including the decoder-mapping decisions
  `OpBitwiseAnd`/`OpBitwiseOr`/`OpBitwiseXor` → `ibin`** and shifts, float arithmetic,
  `OpVectorTimesScalar` → `vectorTimesScalar`, integer/float comparisons, unary/logic/
  select, width-free conversions (`uconvert`/`sconvert`/`bitcast`), composites, control
  flow (`label`/`branch`/`branchConditional`/merges/`return`), barriers, subgroup
  collectives (shuffle family, `all`/`any`, reduce, `groupFAdd`/`groupFMax`). The
  specific backlog decisions are pinned by `rfl`-decided lemmas
  `decodeOp_bitwiseAnd`/`bitwiseOr`/`bitwiseXor`/`vectorTimesScalar`. `decodeOps`
  folds `decodeOp` over a stream. **Validated on `fa_scalar_fp32.spv`**: 4034/5686
  instructions map (71%); the unmapped split cleanly into declarative instructions the
  decoder *skips* (`OpCapability`/`OpName`/`OpDecorate`/`OpFunction`/…) and the deferred
  categories — constant/type/StorageClass-resolved forms (`OpConstant`, `OpTypePointer`,
  `OpVariable`, `OpTypeArray`), width-resolved conversions (`OpFConvert`/`OpConvertUToF`/
  `OpConvertSToF`), `OpExtInst`'s per-instruction dispatch, and the normalisation-requiring
  control flow (`OpFunctionCall`/`OpPhi`/`OpSwitch`/`OpReturnValue`/`OpUnreachable`) plus
  `OpVectorShuffle` — each the subject of increment #13 (opcode completion + structural
  normalisation).

- **SPIR-V binary decoder — increment #13 (opcode completion).** `decodeProgram` now
  processes a real module's instruction stream end-to-end minus normalisation: it
  **skips declarative instructions** (`isDeclOpcode`/`declOpcodes`, from `coverage.py`'s
  grammar classification) and maps the semantic core with **type resolution**. Added
  `StorageClass.fromNat?` (Syntax) → `OpVariable`/`OpTypePointer`; a `TyInfo` type table
  (`collectTypes`/`lookupTy`, an upfront pass since SPIR-V declares types before use) →
  `OpConstant` (int/float via the result type, `constValue` assembling the value words);
  `resolveFloatWidth` → the width-resolved conversions `OpConvertUToF`/`OpConvertSToF`/
  `OpFConvert` (wd = the result float/component width, matching `exec`); and `OpExtInst`
  dispatch to the dedicated GLSL.std.450 constructors (`extInst`/`fext2`/`iumin`/
  `fclamp`/`ffma` by instruction number). **Validated on `fa_scalar_fp32.spv`**:
  decl-skipped 1032 (exactly `coverage.py`'s decl count), mapped **4546/5686 (80%)**,
  deferred 108 = `OpTypeArray` (constant-id length) + the normalisation-requiring
  `OpFunctionCall`/`OpPhi`/`OpSwitch`/`OpReturnValue`/`OpUnreachable`/`OpVectorShuffle` —
  the structural-normalisation pass, the decoder milestone's final increment (#14).

- **SPIR-V binary decoder — increment #14 (structural normalisation, part 1:
  function inlining).** The subset has no `OpFunctionCall`/`OpReturnValue`
  constructors, so a decoded module must be *normalised* into the flat form `exec`
  runs. Added `splitModule` (header / entry id / function definitions via one
  `foldl`), `renameLabels` (rewrite a body's label definitions and branch/merge
  targets to fresh ids, so inlining one function twice never duplicates a label —
  which would make index-based `branch` ambiguous), `inlineCalls` (splice each
  callee's label-renamed body at the call site, initialise its parameters with
  `OpCopyObject` copies from the arguments, rewrite `OpReturnValue` to
  copy-the-result + branch to a fresh continuation label, recurse into nested
  calls), and `normalize` (header + inlined entry, plus `OpUnreachable`→`OpReturn`
  and `OpTypeArray` length-id→value resolution via `collectConstants`). `decodeOpTy`
  now maps `OpTypeArray`. **Validated on `fa_scalar_fp32.spv`**: after
  normalisation `OpFunctionCall` **35→0**, `OpReturnValue` **31→0**,
  `OpUnreachable` 15→0, and the deferred set drops **108→59** — now exactly
  `OpPhi`(14)/`OpSwitch`(25)/`OpVectorShuffle`(20), the CFG-requiring transforms
  (increment #15). `inlineCalls` is `partial` (the call graph's acyclicity —
  Vulkan forbids recursion — is not proved here); the census confirms it depends
  on **no axioms**.

- **SPIR-V binary decoder — increment #15 (normalisation part 2 + linking:
  end-to-end scalar path).** Completed the structural normalisation and added
  label-id → index linking, so `decodeLinked` turns a real `.spv` into a runnable
  `Module`. Added `transformPass` (per-instruction, fresh-id threaded:
  `OpUnreachable`→`OpReturn`, `OpTypeArray` length resolution, `OpVectorShuffle`
  → `OpCompositeExtract`+`OpCompositeConstruct`, `OpSwitch` →
  `OpIEqual`+`OpBranchConditional` chain via `expandSwitch` — using
  `findDefType` for the selector's type and `findBoolType` for the comparison's
  result type); `lowerPhi` (SSA destruction: `OpCopyObject` at each predecessor's
  terminator, phi dropped — sound because each phi's result id is unique and
  dominance blocks premature reads); and `link` (resolve branch/merge label-id
  targets to instruction indices, what `exec`'s `pc := target` needs).
  `renameLabels` now also rewrites `OpSwitch` targets and `OpPhi` parents (odd
  operand positions), and `StorageClass.fromNat?` corrects `PhysicalStorageBuffer`
  to **5349**. **End-to-end on the scalar path**: `decodeLinked` succeeds on
  `fa_scalar_fp32.spv` (10152 instructions) and `fa_scalar_f16.spv` (10146), both
  with `targetsOk = true` (every branch target resolves to a label). The other
  three modules (`fa_dot2`/`fa_mmq`/`fa_cm2`) fail only on three opcodes with no
  `Op` constructor (`OpFDot2MixAcc32VALVE` 6916, `OpConvertFToS` 110,
  `OpCreateTensorLayoutNV` 5372) — the mmq/dot2/cm2 paths' own content gaps
  (gap-6, Phase-3). Next: the correspondence theorem tying a decoded module's
  `exec` to the flash-attention reference.

- **Correspondence theorem + full decode coverage (all five modules).**
  `decodeLinked_fa_correspondence` (Correspondence.lean) states and proves the
  decoder↔flash-attention correspondence: given `decodeLinked ws = .ok m` and
  window agreement `∀ i ≤ 37, m[i]? = faSlice[i]?`, the conclusion is
  `Module.cfResolved m` (branch **and** merge targets resolve to label
  positions — `decodeLinked_targetsResolved` + `decodeLinked_mergesResolved`,
  from `decodeLinked` alone) **∧** the `exec` run's output cell holds `2.0`
  **∧** that output projection equals the reference slice's run **∧** the
  read-back register holds `2.0` (mirrors `faSlice_computes`/
  `faSlice_readback`; float facts remain hypotheses, as recorded in
  `FASlice`). Supporting lemmas: `rewriteAll_ok_nth`(_rev),
  `rewriteTargets_{branch,branchConditional,loopMerge,selectionMerge}_src`,
  `resolveLabel_mem`, `link_targetsResolved`/`link_mergesResolved`, and the
  abstract-module FA-window proofs `faWindow_prefix25`/`faWindow_exec`/
  `faWindow_matches_ref`/`faWindow_readback`.

  **Decode coverage now covers all five ggml modules** (`targetsOk = true`
  each): `fa_scalar_fp32` (10152), `fa_scalar_f16` (10146), `fa_dot2_f16`
  (10126), `fa_mmq_int8` (7508), `fa_cm2_f16` (1602). The three originally
  failing opcodes were the *first* errors only; the complete set modelled in
  this increment: `OpConvertFToS` 110 (scalar **and** vector signed-int
  results; `ftosApp` truncates toward zero, `none` exactly where SPIR-V
  leaves the result undefined), `OpSDot`/`OpUDot` 4450/4451 (mapped to the
  existing `.sdot`/`.udot` with the explicit `PackedVectorFormat` operand),
  `OpFDot2MixAcc32VALVE` 6916 (spec order: convert → two `floatBin` muls →
  two adds; the extension makes precision implementation-defined),
  `OpMatrixTimesScalar` 143, `OpTypeCooperativeMatrixKHR` 4456 (added to
  `TyInfo`/`collectTypes` so width resolution sees through it), the
  cooperative-matrix family 4459/4460/5366–5369, and the SPV_NV_tensor_
  addressing family 5373–5377/5384. The matrix/cooperative-matrix/tensor_
  layout *values* remain outside the modelled subset (the Phase-3 content
  gap): `decode` accepts those instructions, `exec` reports the subset
  boundary with a documented message — recorded in each constructor's
  docstring. gap-6 (quantization block math) is untouched.
