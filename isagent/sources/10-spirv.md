# SPIR-V / Vulkan compute (`[secondary]`, some `[not-checked]`)

This chapter covers **SPIR-V** (Standard Portable Intermediate Representation), the binary instruction format used by **Vulkan** compute shaders / kernels (and also by OpenCL and other Khronos flows). It is an **ISA-like IR** (instruction set with opcodes, types, memory model, and execution model), not a CPU/GPU vendor silicon ISA like PTX/SASS/GFX. Treat vendor GPU ISA manuals as canonical for what executes on hardware; treat SPIR-V as the portable kernel ISA consumed by Vulkan drivers/compilers.

**Evidence tags:** `[verified]` = checked against primary Khronos spec text; `[secondary]` = Khronos overview/registry/manual summary; `[not-checked]` = plausible but not re-opened here. Vulkan/SPIR-V specs and extensions evolve; version/extension details should be rechecked against the Khronos registry when used for a proof claim.

## 15.1 Scope / boundary

| Item | Classification | Notes |
|---|---|---|
| SPIR-V | Portable binary instruction set / IR `[secondary]` | Khronos-defined opcode/operand format; versioned (1.0+). |
| Vulkan | API + execution/memory model `[secondary]` | Vulkan dispatches SPIR-V compute shaders; Vulkan is not itself an instruction set. |
| GLSL/HLSL | Source languages `[secondary]` | Compile to SPIR-V (e.g. glslangValidator, DXC); source is not the ISA. |
| Driver compiler (SPIR-V -> GPU ISA) | Implementation boundary `[not-checked]` | Correctness depends on compiler + hardware; analogous to PTX->SASS boundary. |
| OpenCL SPIR-V | Related use `[secondary]` | Shares SPIR-V core ideas but different environment rules; do not conflate with Vulkan compute environment. |

## 15.2 Where SPIR-V fits

| Layer | Canonical home in this repo | Role |
|---|---|---|
| SPIR-V instruction/operand semantics | `isagent` (this chapter) | Descriptive instruction/format reference. |
| Vulkan/SPIR-V kernel correctness proofs | `tensorverify` | Formal semantics, proof obligations, translation validation. |
| Vulkan dispatch/runtime/backend behavior | `hwaccel` | Real pipeline/dispatch/compiler/runtime evidence. |
| GPU hardware mechanism | `aihw` | What executes after lowering to vendor ISA. |

## 15.3 Execution model (compute) `[secondary]`

| Concept | SPIR-V/Vulkan meaning | Notes |
|---|---|---|
| Invocation | One shader/kernel lane instance | Similar to CUDA thread / SIMT lane. |
| Workgroup | Group of invocations sharing workgroup memory | Similar to CUDA block / OpenCL work-group. |
| Subgroup | Implementation-defined subset of invocations executing in lockstep/SIMD-like fashion | Size may be implementation-dependent unless controlled by extensions/features. |
| Dispatch | Host/API launches `local_size * group_count` invocations | Entry point is an `OpFunction` with execution mode. |
| Execution modes | `LocalSize`, `LocalSizeId`, etc. | Declares workgroup shape / entry properties. |
| Memory scopes | `CrossDevice`, `Device`, `Workgroup`, `Subgroup`, `Invocation` `[secondary]` | Used by atomics/barriers/memory operations. |
| Memory semantics | Acquire/Release/AcquireRelease/SequentiallyConsistent/Volatile/etc. `[secondary]` | Must match Vulkan memory model rules. |

## 15.4 Instruction categories (cheat-sheet view) `[secondary]`

SPIR-V is typed and SSA-form. Instructions are identified by opcode names (`Op...`).

| Category | Representative opcodes | Verification / pitfall note |
|---|---|---|
| Misc/structure | `OpCapability`, `OpExtension`, `OpMemoryModel`, `OpEntryPoint`, `OpExecutionMode`, `OpDecorate` | Wrong capability/memory-model declarations invalidate the module. |
| Types/constants | `OpTypeInt`, `OpTypeFloat`, `OpTypeVector`, `OpTypePointer`, `OpConstant`, `OpSpecConstant` | Types are explicit; width/signedness matter. |
| Functions/control flow | `OpFunction`, `OpLabel`, `OpBranch`, `OpBranchConditional`, `OpSwitch`, `OpReturn`, `OpPhi`, `OpLoopMerge`, `OpSelectionMerge` | Structured-control-flow rules are a common source of invalid modules/proof obligations. |
| Arithmetic | `OpIAdd`, `OpFAdd`, `OpFMul`, `OpFMA`, `OpSDiv`, `OpUDiv`, `OpFDiv` | Floating behavior depends on decorations/precision/fast-math environment. |
| Bit/logical | `OpBitwiseAnd`, `OpShiftLeftLogical`, `OpSelect` | Integer width/undefined-behavior edges need care. |
| Memory | `OpVariable`, `OpLoad`, `OpStore`, `OpAccessChain`, `OpPtrAccessChain`, `OpCopyMemory` | Storage class + alignment + memory access mask are critical. |
| Atomics/barriers | `OpAtomicLoad/Store/Exchange/IAdd/CompareExchange`, `OpControlBarrier`, `OpMemoryBarrier` | Memory scope/semantics are the hard part for proofs. |
| Derivatives/group | `OpGroupNonUniform*`, subgroup ops | Require subgroup capabilities; behavior is subgroup-scope-sensitive. |
| Conversions | `OpConvertFToS`, `OpBitcast`, `OpSConvert` | Bitcasts vs numeric conversions must not be conflated. |
| Composite | `OpCompositeConstruct/Extract/Insert`, `OpVectorShuffle` | Useful for packing/unpacking tensor lanes. |
| Cooperative matrix (extension) `[not-checked]` | `OpCooperativeMatrix*` / `VK_KHR_cooperative_matrix` family | Extension/capability dependent; closest analogue to WMMA/MFMA-style matrix ops. |

## 15.5 Memory model / synchronization (verification hotspot) `[secondary]`

| Area | What to check | Why it matters |
|---|---|---|
| Memory model | Vulkan memory model vs legacy SPIR-V memory model | Affects legal reorderings/visibility assumptions. |
| Aliasing | Storage-buffer/image/shared-memory aliasing rules | Wrong alias assumptions break proofs. |
| Atomics | Scope + semantics + storage class | Data races / missing synchronization are undefined or device-lost behavior. |
| Barriers | Execution barrier vs memory barrier semantics | `OpControlBarrier` couples execution + memory; wrong scope is unsound. |
| Private/workgroup/storage buffers | Distinct storage classes (`Private`, `Workgroup`, `StorageBuffer`, `Uniform`, etc.) | Proofs must model address spaces separately. |

## 15.6 Can Vulkan / SPIR-V be formally verified? `[secondary]`

Short answer: **parts of it can, but “Vulkan” as a whole is not one monolithic formally-proved object.**

| Target | Verifiable? | Evidence / note |
|---|---|---|
| SPIR-V module validity/structure | Yes, mechanically checkable `[secondary]` | `spirv-val` enforces structural/spec validity rules (not full semantic correctness). |
| SPIR-V/Vulkan memory model | Partly / formally modeled `[secondary]` | The Vulkan Memory Model has formal work/publications and a spec model; this is the strongest formal foundation, but applies to memory-model behavior, not every driver. |
| Compiler transforms (SPIR-V -> SPIR-V / source -> SPIR-V / SPIR-V -> ISA) | Partly `[not-checked]` | Possible via translation validation, verified compilers, or testing; no blanket proof for production Vulkan stacks. |
| Individual Vulkan compute kernels (SPIR-V programs) | Yes, in principle `[secondary]` | Same shape as PTX kernel verification: model semantics, assert pre/postconditions, prove with SMT/interactive theorem prover. Practical tooling is less mature than PTX-focused flows. |
| Vulkan driver + hardware execution end-to-end | Very hard / usually no `[not-checked]` | Requires trusted model of driver compiler, runtime, GPU ISA, and memory system; analogous to PTX->SASS trust gap. |
| Vulkan API conformance | Tested/certified, not fully formally proved `[secondary]` | CTS/validation layers provide strong testing/diagnostics, not a total formal proof. |

**Practical verification path (tensor-kernel style):**
1. Define/choose a formal semantics for the SPIR-V subset used (types, memory ops, atomics, subgroup ops). `[not-checked]`
2. Prove kernel properties at SPIR-V level (bounds, races, functional equivalence). `[not-checked]`
3. Validate lowering to vendor ISA (or trust driver/toolchain boundary explicitly), similar to PTX->SASS. `[not-checked]`
4. Check memory-model assumptions against Vulkan memory model rules for the target features/extensions. `[secondary]`

## 15.7 Gaps / not-checked

- No line-by-line SPIR-V opcode table is vendored here; use the Khronos SPIR-V specification/registry for opcode-level claims. `[not-checked]`
- Extension coverage (cooperative matrix, subgroup matrix, ray tracing, bfloat16/float8, etc.) is not enumerated exhaustively. `[not-checked]`
- No end-to-end Vulkan compute kernel proof was executed in this pass. `[not-checked]`
- Driver-lowering correctness (SPIR-V -> vendor GPU ISA) remains an explicit trust boundary unless separately validated. `[not-checked]`

## 15.8 Primary / secondary sources

- Khronos SPIR-V Registry / Specification — https://registry.khronos.org/SPIR-V/ `[secondary]`
- Vulkan Specification (includes Vulkan memory model / SPIR-V environment) — https://registry.khronos.org/vulkan/ `[secondary]`
- SPIR-V Tools (`spirv-val`, `spirv-opt`) — https://github.com/KhronosGroup/SPIRV-Tools `[secondary]`
- Vulkan Validation Layers — https://github.com/KhronosGroup/Vulkan-ValidationLayers `[secondary]`
- Vulkan Memory Model materials (Khronos) — https://www.khronos.org/blog/comparing-the-vulkan-spir-v-memory-model-to-cs-basically-what-you-need-to-know `[secondary]`

<!-- BEGIN:encoding-bitfields (generated by helpers/gen_encoding_sources.py — do not edit by hand) -->
## Encoding & bitfields — objdump/LLVM primary sources

<p>Generated section. Pinned refs: GNU Binutils <code>binutils-2_47</code> (commit <code>6ce87bbc521c</code>), LLVM <code>llvmorg-23.1.8</code> (commit <code>8bd1f7f0e771</code>), QEMU master @ 2026-12-17; all URLs probed HTTP 200 on 2026-12-17. Full per-file link matrix and gap ledger: <a href='#ch16'>ch. 16</a>.</p>

### SPIR-V (container IR)

<table>
<thead><tr><th>Field</th><th>Bits</th><th>Meaning</th><th>Source (file + symbol/line)</th></tr></thead>
<tbody>
<tr><td>Word stream</td><td><code>word0 = opcode[15:0] | operand-count[31:16]; subsequent words = operands</code></td><td>SPIR-V is a 32-bit word-stream container IR; 'opcode' is a word-field, not a machine opcode byte</td><td>llvm/lib/Target/SPIRV/MCTargetDesc/ [verified present]; word layout per SPIR-V spec (ch. 10 cites Khronos registry)</td></tr>
</tbody>
</table>

<p><strong>Gap:</strong> SPIR-V is a container IR, not a machine ISA — no objdump-style disassembler applies; LLVM SPIRV target is MCTargetDesc-only.</p>

<p><strong>GNU vs LLVM:</strong> N/A — container IR documented by Khronos registry (ch. 10).</p>
<!-- END:encoding-bitfields -->

<div class="takeaways"><strong>Takeaways — SPIR-V and Vulkan compute</strong>
<ul>
<li>SPIR-V is framed as a portable, typed binary IR consumed by Vulkan drivers — an ISA-like format, not a vendor silicon ISA — with the driver compiler to a vendor GPU ISA as an explicit trust boundary analogous to PTX-to-SASS lowering.</li>
<li>The chapter assigns each layer a canonical home: descriptive SPIR-V reference here, kernel correctness proofs in tensorverify, dispatch and runtime evidence in hwaccel, and post-lowering hardware behaviour in aihw.</li>
<li>The compute execution model covers invocations, workgroups, subgroups, dispatch, and execution modes, and the instruction-category table groups the typed SSA-form opcodes from structure and control flow through memory, atomics, barriers, subgroup, and cooperative-matrix extension operations.</li>
<li>Memory and synchronization are flagged as the verification hotspot: storage classes, aliasing rules, atomic scopes and semantics, and execution-versus-memory barriers must all be modelled correctly for a sound proof.</li>
<li>The verification outlook is graded rather than blanket: module validity is mechanically checkable, the Vulkan memory model is the strongest formal foundation, individual kernels are provable in principle, but end-to-end driver-plus-hardware proof is recorded as very hard, with opcode-level and extension coverage left as gaps.</li>
</ul></div>
