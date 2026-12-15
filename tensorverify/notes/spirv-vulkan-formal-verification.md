# SPIR-V / Vulkan compute — formal verification notes

Status: `[secondary]` / `[not-checked]` (scoping note; not a proof)

## Scope

- **SPIR-V** is the portable binary instruction/IR used by Vulkan compute shaders. It is the ISA-level artifact to model (analogous to PTX in PTX-level flows).
- **Vulkan** is the API + execution/memory model around SPIR-V modules. "Formally verifying Vulkan" is ambiguous; verification targets must be stated precisely.

## What can be formally verified

| Target | Feasibility | Notes |
|---|---|---|
| SPIR-V module structural validity | Mechanical / decidable checks | `spirv-val` enforces spec rules; this is validation, not semantic correctness proof. |
| Vulkan/SPIR-V memory model rules | Formal model exists (partial formalization) | Useful for reasoning about atomics/barriers/visibility; does not prove a driver implementation. |
| Individual SPIR-V compute kernel semantics | Feasible in principle | Define semantics for the used SPIR-V subset, then prove functional/race/bounds properties (SMT/ITP). Tooling is less mature than PTX-focused Lean/SMT flows. |
| SPIR-V -> SPIR-V transforms (optimizer/legalizer) | Feasible by translation validation/proof | Per-transform/per-program evidence; not a blanket guarantee. |
| SPIR-V -> vendor GPU ISA lowering (driver compiler) | Hard | Same trust boundary as PTX -> SASS; needs compiler proof/translation validation or explicit trust assumption. |
| Full Vulkan driver/runtime/hardware stack | Very hard / generally no | End-to-end proof would require trusted models across driver, compiler, runtime, and silicon. |
| Vulkan API conformance | Tested, not formally proved | CTS + validation layers give strong runtime/spec diagnostics. |

## Practical path for tensor kernels

1. Model the SPIR-V subset used by the kernel (types, control flow, memory ops, subgroup/atomics extensions).
2. Prove kernel-level properties at SPIR-V level (functional equivalence, bounds, synchronization/race freedom).
3. State the trust boundary for SPIR-V-to-hardware lowering (driver compiler/hardware) explicitly.
4. Validate Vulkan memory-model assumptions for enabled features/extensions.

## Evidence / sources

- Khronos SPIR-V Registry / Specification — https://registry.khronos.org/SPIR-V/
- Vulkan Specification — https://registry.khronos.org/vulkan/
- SPIR-V Tools — https://github.com/KhronosGroup/SPIRV-Tools
- Vulkan Validation Layers — https://github.com/KhronosGroup/Vulkan-ValidationLayers
- Khronos Vulkan Memory Model overview — https://www.khronos.org/blog/comparing-the-vulkan-spir-v-memory-model-to-cs-basically-what-you-need-to-know

Cross-links: `isagent/sources/10-spirv.md` (ISA/IR cheat sheet), `hwaccel/` (runtime/dispatch), `aihw/` (hardware mechanisms).
