# ISA feature gaps: unique, missing, cost of absence, and compiler compensation

This chapter compares ISA feature classes across families on four axes the per-family chapters
(3-11) describe but do not line up: **which features are unique** to one family, **which are missing**
from others, **what it costs** a vendor/user not to have a feature others ship, and **whether a compiler
can compensate**. Gap marks follow the house rule: `[not-checked]` / `[proprietary]` where a public
catalog is absent; nothing is invented. Feature presence is read against the master table (Ch. 2) and the
cross-ISA equivalents (Ch. 12); where a family's catalog is proprietary the cell is marked, never guessed.

## 17.1 Feature-class comparison

| Feature class | Present in | Unique to | Missing from | Cost of not having it | Compiler compensates? |
|---|---|---|---|---|---|
| Matrix / tensor MAC | x86 AMX, AArch64 SME/SVE2, RISC-V matrix TG `[not-ratified]`, POWER MMA, NVIDIA PTX `mma`, AMD MFMA/WMMA, Intel DPAS | AMD CDNA5 block-scaled FP4/6/8 (`V_WMMA_SCALE*`); sparse 2:4 (NVIDIA, CDNA3+) | fp8 on x86 / SVE / RISC-V / POWER `[not-checked]` | quantized train/infer throughput; FP8/FP4 memory win | **partial** — emulate MAC as outer-product/scalar loops, but at a fraction of the hardware rate; cannot add fp8/sparsity |
| Vector / SIMD | x86 AVX-512, AArch64 SVE/SVE2, RISC-V V, POWER VSX/VMX | SVE scalable vectors + predication; AVX-512 mask registers | none fundamental (width varies) | peak width; portability of vector code | **yes** — auto-vectorization + loop transforms recover width; predication vs masks is a codegen choice |
| Gather / scatter (indexed) | x86 AVX-512, AArch64 SVE, RISC-V V (indexed) | — | POWER VSX `[not-checked]`; AVX2 | indirect access (embeddings, histograms, sparse) is slow | **partial** — scalar gather loop or masked ops are correct but slower; no HW indexed op to hit |
| Atomics / memory model | x86 TSO (strong), s390x (strong); AArch64 / RISC-V / POWER (weak, acquire/release) | x86 TSO simplicity | weak models lack TSO | lock-free code needs explicit fences/atomics | **no** (for the guarantee) — compiler inserts barriers per the model but cannot change hardware ordering strength across devices |
| Crypto extensions | x86 AES-NI/VAES/SHA-NI, AArch64 crypto, RISC-V Zkn, ARM SVE crypto | — | RISC-V baseline (Zkn is separate); some mobile `[not-checked]` | software crypto is slower / higher energy | **partial** — constant-time software AES is correct but slower; side-channel margin is a hardware property |
| Low-precision FP (bf16/fp8/fp4, block-scale) | NVIDIA fp8, AMD CDNA5 block-scale, AArch64 bf16 (SME) | AMD block-scaled FP4/6/8 | x86 / SVE / RISC-V / POWER `[not-checked]` | quantized throughput + KV-cache memory | **partial** — convert+emulate, not native rate |
| Sparse 2:4 structured | NVIDIA (2:4), AMD CDNA3+ | 2:4 HW sparsity | everywhere else | 2:4 sparsity speedup absent | **no** — a compiler cannot create hardware sparsity; algorithmic sparsening gives no HW gain |
| Isolation / TEE / pointer auth | AArch64 PAuth/MEC/CCA, s390x, POWER | (family-specific) | RISC-V baseline (extensions emerging) `[not-checked]` | sandbox / confidentiality leans on OS/hypervisor | **no** — isolation is a hardware/OS property; a compiler cannot add it |
| Prefetch / streaming / non-temporal | all families (varying completeness) | — | completeness varies | memory-streaming efficiency | **yes** — intrinsics + loop scheduling recover most of it |

## 17.2 Can compilers compensate? (the layered answer)

**Yes for shape.** Width, layout, and loop order are exactly what compilers already move: auto-vectorization
recovers narrow vectors, loop transformation recovers a missing gather's locality, and an outer-product
decomposition emulates a missing matrix unit. The penalty is *cost* — more instructions, more energy, more
latency — not correctness. This is the compensation that makes a "missing" feature survivable.

**Partially for semantics a compiler controls inside one core.** Predication vs mask registers, barrier
insertion for a weak memory model, and constant-time software crypto are all codegen choices; a good
compiler bridges them. But each bridge spends instructions/energy that the hardware feature would have
made free, and constant-time crypto's side-channel margin is ultimately a hardware property a software
loop only approximates.

**No for hardware guarantees.** Memory-ordering *strength* across devices, the atomicity of specific
ops, native low-precision / sparsity throughput, and isolation / TEE cannot be emulated away — emulation
changes their cost, not the guarantee. Sparse 2:4 and fp8 block-scale are throughput features with no
software equivalent at rate; isolation and pointer-auth are security properties, not performance ones.

**Net:** compiler compensation converts a missing feature into a *performance / efficiency* penalty for
the shape-and-semantics classes, and leaves the *guarantee* classes (memory model, sparsity, low-precision
rate, isolation) as real hardware gaps. That is why the feature gaps above are a cost axis, not a
freebie — and why the co-design loop (hardware then enables the next model shape) keeps pulling new
features into silicon rather than leaving them to the compiler.

## References

- Master ISA component table (Ch. 2) and cross-ISA equivalents (Ch. 12) in this atlas.
- Vendor catalogs used for presence marks: instructionsets.com per-ISA extension catalogs; vendor ISA manuals.
- `[not-checked]` / `[proprietary]` marks follow the atlas evidence discipline (never invented).