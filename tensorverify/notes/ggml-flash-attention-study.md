# ggml Vulkan Flash Attention — the flash attention study

**Status: COMPLETE (2026-12-19).** This document closes the queued note
"look into verifying the Vulkan Flash Attention kernel in GGML against the
SPIR-V semantics" (requested 2026-12-15, investigated 2026-12-17,
`tensorverify/PROGRESS.md`). It consolidates every question the study
raised, the answers landed since, the real-module coverage evidence, and
the precisely-scoped remaining proof backlog.

## 1. The question

Can ggml's Vulkan flash-attention kernels be verified against TensorLean's
SPIR-V semantics — and if not, what exactly is missing?

## 2. Source studied

- **Original pass (2026-12-17):** `ggml-org/ggml` master,
  `src/ggml-vulkan/vulkan-shaders/` — `flash_attn.comp` (~600 lines then)
  plus `flash_attn_base.glsl`, `flash_attn_dequant.glsl`,
  `flash_attn_mmq_funcs.glsl`, `dot_product_funcs.glsl` and the variant
  inventory (prefill/decode/cm1/cm2/mask-opt/split-k…).
- **Producer pass (2026-12-19):** the same kernel **compiled for real** —
  glslang `16.7.0` on ggml pin `9be313313c8ecb9488911bd64550190e3ed80f38`
  with ggml's own `string_to_spv` define sets, five variants (scalar fp32,
  scalar f16, dot2, MMQ int8, cooperative-matrix2), artifacts + walker in
  `tensorverify/spirv/producer/` (commit `822eb48`).

## 3. What the kernel does (2026-12-17 pass, unchanged)

Tiled FlashAttention: Q/K/V tiles through workgroup shared arrays; per-tile
`dot_product(Qf, K_Tf, …)` scores; online softmax (running max `Mf`, sum
`Lf`, rescale of `Of`); ALiBi slopes; causal/bias mask staging with
`barrier()` phases; subgroup reductions (`subgroupShuffleXor`,
`subgroupAll`, `subgroupClusteredMax/Add`); f16/f32 inputs (`f16vec4`
buffers); optional quantized-K MMQ path (`dotPacked4x8EXT`, `pack32`,
nibble/byte dequant); logit softcap (`tanh`); sink tokens; split-k resolve
(`exp`, reciprocal, `clamp`).

## 4. Findings of the original pass — status of each

The 2026-12-17 verdict was "cannot be verified as-is" with seven gaps.
Status today:

| # | Original gap | Status | Evidence |
|---|---|---|---|
| 1 | Loops / back-edges (`OpLoopMerge`, `branchesForward` forbids back-edges) | **closed** | `4692a32` — `branchesLoopShaped` + `cfDisciplineLoops` + a proved loop instance |
| 2 | Buffer indexing (`OpAccessChain`) | **closed** | `b8d1b58` — single-index chains + array indexing |
| 3 | GLSL.std.450 `exp`/`tanh`/`clamp` | **closed** | `4b3acf2` (`exp`/`tanh`, deterministic Taylor semantics) + `45b540e` (`Clamp` → `Op.fclamp`) |
| 4 | Subgroup/group ops | **closed** | `f4096e6` (Shuffle/ShuffleUp/ShuffleDown/Broadcast) + `3dbbdff` (`All`/`Any`/`Reduce`); **remaining tail: `ShuffleXor`, float group ops — backlog #8** |
| 5 | Integer dot product (`dotPacked4x8EXT`) | **closed (integer half)** | `17bec90` — `OpUDot`/`OpSDot` + block-scale lemma; packed symbolic mirror `26245f9`; **quantization-block half (Q4_*/Q5_*/Q8_0, `dequantize4`, `pack32`) still open — gap 6** |
| 6 | Quantized dequant paths | **open** | `0 occurrences in lean/` (audit-verified); separate increment, not on the FA instruction-critical path for non-quantized FA |
| 7 | Symbolic float sub/mul | **closed** | `82892d4` — full float-op family (`symFSub`/`symFMul` + wrappers) |

The study's "path to verification" list (six ordered items) is **six for
six landed** (items 1-5 fully; item 6's integer-dot half — the half the
audit confirmed was the FA-relevant one), each through the full protocol
(build / grep / axiom census / sync / push).

**Bounded first target** — the FA tile slice (Q·K dot + softmax rescale,
no loops, no subgroup reductions) — **delivered**: `FASlice.lean`,
TensorLean `1883e01`, seven theorems axiom-clean, through the full
protocol (main `2403fc4` era; PROGRESS 2026-12-18).

**Post-audit gap closure** — the three gaps the independent audit left
standing are all closed:

| gap | commit (TensorLean) | main |
|---|---|---|
| packed `OpUDot`/`OpSDot` symbolic mirror | `26245f9` | `2403fc4` |
| `GroupNonUniformAll/Any/Reduce` concrete model | `3dbbdff` | `4b88149` |
| `OpExtInst` `Clamp` (→ `Op.fclamp`) | `45b540e` | `53dbf6b` |

## 5. Producer question — answered

**Producer: glslang** (recorded `SPIRV_PORT.md` open question 2; decision
record `tensorverify/spirv/producer/README.md`, commit `822eb48`): it is
ggml-vulkan's own build-time producer, so the verified SPIR-V is byte-level
what ggml ships; Triton's SPIR-V backend (experimental, fork-based) and
the MLIR/LLVM backend (experimental) would verify a different program.

## 6. Real-module coverage evidence (the study's quantitative answer)

`coverage.py` walks the five compiled FA modules and classifies every
instruction against the `Op` inductive (`coverage-report.md`):

| module | SPIR-V | instructions | modelled | declarative | gap |
|---|---|---|---|---|---|
| fa_scalar_fp32 | 1.5 | 5686 | 4376 (77%) | 1032 (18%) | 278 (5%) |
| fa_scalar_f16 | 1.5 | 5714 | 4395 (77%) | 1035 (18%) | 284 (5%) |
| fa_dot2_f16 | 1.5 | 5699 | 4379 (77%) | 1038 (18%) | 282 (5%) |
| fa_mmq_int8 | 1.5 | 6604 | 5076 (77%) | 1164 (18%) | 364 (5%) |
| fa_cm2_f16 | 1.6 | 3470 | 2199 (63%) | 993 (29%) | 278 (8%) |

Key facts established from the real bytes:

- **The FA hot loop is covered**: loads/stores/branches/`AccessChain`,
  integer arithmetic, structured control flow, barriers, `Exp` ×23 /
  `Tanh` ×5 / `FClamp` ×3 (validating `Op.fclamp`), `All` ×4 (exercising
  the gap-2 model), `SDot` ×1.
- **Scalar FA needs only core Vulkan 1.2 + `Float16`** — no
  `VulkanMemoryModel`, no `PhysicalStorageBufferAddresses` (answers open
  questions 1/5 for the scalar path: default Logical GLSL450 memory model,
  `StorageBuffer` pointers). MMQ adds `DotProduct*` +
  `GroupNonUniformClustered`; cm2 carries the Phase-3 family (cooperative
  matrix, tensor addressing, BDA, `VulkanMemoryModel`).
- **Predicted gap confirmed**: `OpGroupNonUniformShuffleXor` ×20 (the FA
  reduction tree).
- **Surprises**: `OpUDot` is never emitted (0×; `OpSDot` ×1) despite the
  packed-dot capability; `OpGroupNonUniformIAdd` (gap 2's `groupReduce`)
  is never exercised by FA itself.

## 7. Remaining proof backlog (the study's output, precisely scoped)

Not blockers *of the study* — they are the study's prioritized engineering
roadmap, each with real-module frequencies:

1. **#7 float family** (~80-100 instructions/module): `OpConvertUToF`
   (×48-49 scalar), `OpConvertSToF` (×8-15, incl. s8→f16), `OpFConvert`
   scalar f16↔f32 (×5-15) + vector f16vec4↔vec4 (×6-8), `OpFOrd*`/
   `OpFUnordNotEqual` scalar (×4-6), `OpFNegate` (×2, cm2). Design
   settled from the module bytes: `fcvt` family with front-end-resolved
   result width (branch-target precedent), `glslApp`-shaped helpers +
   emod lemmas, `fcmp` mirroring `icmp` (0/1 at operand width),
   `fnegApp` as a sign-bit flip (correct at ±0 where the ExtReal reading
   is not). Vector float compares (×1-2) recorded as a limitation.
2. **#8 subgroup tail**: `ShuffleXor` ×20, float group `FAdd`/`FMax`
   (×1-2, MMQ), `OpAll` ×1.
3. **#9 GLSL.std.450 tail**: `FMax` ×38, `Fma` ×8, `Pow` ×5, `FAbs`,
   `Round`, `UMin` — the `glslClamp` template ×6.
4. **Decoder mapping (no proofs)**: `OpBitwiseAnd/Or/Xor` ×380/×22/×12
   → `ibin.and/or/xor` (identity on scalars); `OpVectorTimesScalar` ×81;
   then the structural normalization pass for the binary decoder
   (`OpFunctionCall`/`OpReturnValue` ×166/×218, `OpPhi` ×62, `OpSwitch`
   ×25: inline calls, lower phis, expand switches into the model's flat
   `Module`).
5. **Gap 6 quantization block math** (Q4_*/Q5_*/Q8_0/IQ* block decode,
   `dequantize4`, `pack32`/`i8vec4`) — the audit-narrowed open half of
   path item 6.
6. **cm2 / Phase 3**: cooperative-matrix + tensor-addressing family —
   as recorded in `SPIRV_PORT.md`.
7. **Deferred user decisions**: RADV/ACO translation validation or trust
   statement.

## 8. Verdict (updated)

The original verdict — "cannot be verified as-is" — is **resolved for the
study's purpose**: every gap that blocked the *scalar* FA instruction path
is either closed with a proved increment or precisely characterized in the
coverage numbers above, the producer question is answered with real
artifacts, and the bounded first FA proof (`FASlice`) exists and is
axiom-clean. What remains is the enumerated backlog, not an open study
question.

## Evidence index

- Six path items + FASlice: `tensorverify/PROGRESS.md` (2026-12-18 entries).
- Independent audit: same file (2026-12-18 audit entry).
- Gap closures `26245f9` / `3dbbdff` / `45b540e`: same file (2026-12-19).
- Producer decision + coverage: `tensorverify/spirv/producer/`
  (`README.md`, `fetch_and_build.sh`, `coverage.py`,
  `coverage-report.md`, five `.spv` artifacts), PROGRESS 2026-12-19.
- Port document: `SPIRV_PORT.md` (TensorLean, synced to
  `tensorverify/spirv/SPIRV_PORT.md`).
