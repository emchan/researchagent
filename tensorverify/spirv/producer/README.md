# SPIR-V producer: glslang on ggml's flash-attention shaders

**Decision (2026-12-19): glslang.** This records the answer to
`SPIRV_PORT.md` open question 2 ("Which producer? Triton's SPIR-V backend,
glslang from GLSL, MLIR's SPIR-V dialect …"). The choice is deferred into
the port document's next code increment; this directory is the decision
record, the artifacts, and the evidence.

## Why glslang (and not Triton / MLIR)

- **It is ggml's own producer.** ggml-vulkan compiles its GLSL shaders with
  the shaderc/glslang toolchain at build time
  (`vulkan-shaders-gen.cpp`, `--glslc`), so glslang on ggml's
  `flash_attn.comp` yields the SPIR-V ggml actually ships and RADV consumes.
  Triton (experimental, fork-dwelling SPIR-V backend) and the MLIR/LLVM
  SPIR-V backend (experimental) would verify the model against a *different*
  flash attention, not ggml's.
- **The model's subset was reverse-engineered from exactly these shaders.**
  The six path items (shuffles, exp/tanh, structured loops, integer dot,
  …) map 1:1 onto `flash_attn.comp`'s source; this run closes the loop by
  choosing "the subset from actual produced modules, not from the spec".
- **It composes with the RADV/ACO trust chain**: the verified artifact sits
  on the exact edge ggml users run.

## Pins (all fetched by `fetch_and_build.sh`)

| artifact | pin |
|---|---|
| ggml shader sources | `9be313313c8ecb9488911bd64550190e3ed80f38` (master HEAD at decision time: `1b7fc2e968ac`) |
| SPIRV-Headers grammar JSONs | `ce4f29cd5a7b` |
| glslang | release `16.7.0` (`glslang-16.7.0-linux-x86_64-release.tar.gz`) |

## Recipe and recorded deviations

`fetch_and_build.sh` mirrors ggml's `string_to_spv` recipe
(`glslc -fshader-stage=compute --target-env=vulkan1.2 [-O] -DK=V …`), with
three deviations, all coverage-neutral:

1. **glslangValidator stands in for glslc** (shaderc ships no release
   binaries): same Glslang front-end; glslc only adds driver conveniences.
2. **no `-O`** (spirv-opt is not in the glslang release): instruction
   *counts* are pre-optimization; the *opcode set* is unaffected.
3. **`#extension GL_GOOGLE_include_directive : require` injected** after
   `#version` (glslc enables `#include` implicitly, glslang requires the
   extension declared): preprocessor-only, no effect on the SPIR-V.

Five variants, one per FA recipe path in `vulkan-shaders-gen.cpp`
(fp16/f16acc=false define sets): `fa_scalar_fp32`, `fa_scalar_f16`,
`fa_dot2_f16` (+`DOT2_F16`), `fa_mmq_int8` (+`MMQ`, `FA_MMQ_MIXED`),
`fa_cm2_f16` (cooperative-matrix2 shader, `--target-env=vulkan1.3`).

## Findings (full data: `coverage-report.md`)

Headline (instructions per module):

| module | SPIR-V | instr | modelled | decl | gap |
|---|---|---|---|---|---|
| fa_scalar_fp32 | 1.5 | 5686 | 4376 (77%) | 1032 (18%) | 278 (5%) |
| fa_scalar_f16 | 1.5 | 5714 | 4395 | 1035 | 284 |
| fa_dot2_f16 | 1.5 | 5699 | 4379 | 1038 | 282 |
| fa_mmq_int8 | 1.5 | 6604 | 5076 | 1164 | 364 |
| fa_cm2_f16 | 1.6 | 3470 | 2199 | 993 | 278 |

- **The FA hot loop is covered**: loads/stores/branches/`AccessChain`,
  integer arithmetic, structured control flow, barriers, `OpExtInst Exp`
  (×23 union) / `Tanh` (×5), `OpGroupNonUniformAll` (×4 — exercise for the
  gap-2 model), `OpSDot` (×1).
- **`OpExtInst FClamp` (43) appears ×3** — real-module validation of the
  dedicated `Op.fclamp` constructor (gap 3).
- **Scalar path needs only core Vulkan 1.2 + `Float16`** — no
  `VulkanMemoryModel`, no `PhysicalStorageBufferAddresses`
  (answers open questions 1 and 5 *for the scalar FA path*: default
  Logical GLSL450 model, `StorageBuffer` pointers). `mmq` adds
  `DotProduct*` + `GroupNonUniformClustered`; `cm2` is the Phase-3 family
  (cooperative matrix + tensor addressing + BDA + `VulkanMemoryModel`).
- **Top semantic gaps** (union counts): `OpBitwiseAnd` ×380, `OpReturnValue`
  ×218, `OpConvertUToF` ×206, `OpFunctionCall` ×166, `OpFConvert` ×112,
  `OpVectorTimesScalar` ×81, `OpPhi` ×62, `OpConvertSToF` ×40, `OpSwitch`
  ×25, `OpBitwiseOr/Xor` ×34, **`OpGroupNonUniformShuffleXor` ×20** (the
  predicted FA-reduction-tree gap), `OpVectorShuffle` ×20, float compares
  (`OpFOrd*`) ×~30, then the cooperative-matrix/tensor family (cm2 only).
- **Unmodelled GLSL.std.450 instructions**: `FMax` ×38, `Fma` ×8, `Pow` ×5,
  `FAbs`, `Round`, `UMin` (model has Exp/Tanh/FClamp only).
- Surprises worth recording: **`OpUDot` never appears** (0×; `OpSDot` ×1 in
  mmq) although `DotProductInput4x8BitPacked` is declared — glslang lowers
  most `dot4*` uses; **`OpGroupNonUniformIAdd` (gap 2's `groupReduce`
  semantics) is never exercised by FA** — it is exercised by ggml's other
  subgroup users (`subgroupAdd` in matmul/vertex paths).

## Proposed increments (priority = frequency × ease)

1. **#7 — float family**: `OpConvertUToF`/`OpConvertSToF`/`OpFConvert`
   (~80/module), `OpFOrd*`/`OpFUnord*` compares, `OpFNegate` — needs
   decode/convert/encode float semantics in the `floatBin`/`glslApp` style
   plus an `fcmp` on decoded floats.
2. **#8 — subgroup tail**: `OpGroupNonUniformShuffleXor` (FA's reduction
   tree), float group ops `OpGroupNonUniformFAdd`/`FMax` (mmq), `OpAll`.
3. **#9 — GLSL.std.450 tail**: `FMax`/`Fma`/`Pow`/`FAbs`/`Round`/`UMin`
   through the `glslApp`-with-more-instructions template (the `glslClamp`
   pattern ×6).
4. **Decoder mapping (no new proofs)**: `OpBitwiseAnd/Or/Xor` →
   `ibin.and/or/xor` (identity on scalars) — record as a mapping decision.
5. **Structural normalization (decoder front-end, not proofs)**:
   `OpFunctionCall`/`OpReturnValue`, `OpPhi`, `OpSwitch` — inline functions,
   lower phis to registers, expand switches before feeding the model's flat
   `Module` (architectural decision for the binary decoder).
6. **cm2 family**: cooperative matrix / tensor addressing / BDA /
   `VulkanMemoryModel` — Phase 3, as recorded.

## Reproduce

```sh
bash fetch_and_build.sh          # pinned toolchain + sources + 5 variants + report
python3 coverage.py spv/*.spv    # re-emit the report to stdout
```
