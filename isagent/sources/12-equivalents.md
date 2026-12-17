# Cross-ISA equivalents (master)

Consolidated cross-ISA equivalent tables. Each row maps one component concept across families.
`[not-checked]` / `[proprietary]` marks gaps; nothing is invented.

## 11.1 Matrix / tensor multiply-accumulate

| Concept | x86 AMX | AArch64 SME/SVE2 | RISC-V matrix TG | POWER MMA | NVIDIA PTX | AMD MFMA/WMMA | Intel DPAS | Arm SVE2 |
|---|---|---|---|---|---|---|---|---|
| int8 -> i32 accum | TDPBSSD / TDPBSUD / TDPBUSD / TDPBUUD | SME UMOPA; SUDOT (I8MM) | matrix TG (not ratified) | xvi8ger4 / xvi4ger8 | mma.sync s8 | V_MFMA_I32_16X16X32_I8 / V_WMMA_I32_16X16X64_IU8 | DPAS int8 | SVE2 (outer product) |
| f16/bf16 -> f32 accum | TDPBF16PS / TDPFP16PS | SME FMOPA; BFMMLA/BFDOT | matrix TG | xvf16ger2 / xvbf16ger2 | mma.sync / wgmma f16/bf16 | V_MFMA_F32_16X16X16_F16 / _BF16; V_WMMA_F32_16X16X32_F16 / _BF16 | DPAS f16/bf16 | SVE2 |
| fp8 | (none) | (none) | (none) | (none) | mma.sync fp8? | V_MFMA_F32_16X16X32_FP8_FP8 / V_WMMA_F32_16X16X64_FP8_FP8 | (none) | (none) |
| block-scaled F4/F6/F8 | (none) | (none) | (none) | (none) | (none) | V_WMMA_SCALE*_F8F6F4 (CDNA5) | (none) | (none) |
| sparse 2:4 | (none) | (none) | (none) | (none) | (wmma sparse?) | CDNA3 §7.4 / CDNA5 V_SWMMAC_* | (none) | (none) |
| accumulator | tile regs (TMRA-TMR7? `[not-checked]`) | ZA tile | matrix TG | 512-bit acc (4 VSR) | registers / tensor memory (Blackwell) | VGPR (VOP3P) | VGPR | Z (vector) |

## 11.2 Vector / SIMD

| Concept | x86 AVX-512 | AArch64 SVE/SVE2 | RISC-V V | POWER VSX/VMX | NVIDIA PTX | AMD GPU | Intel vISA |
|---|---|---|---|---|---|---|---|
| fixed vs scalable | fixed 512-bit | scalable (VL 128-2048) | scalable (vtype/vl) | fixed 128/256 | fixed (warp) | fixed (wave) | fixed (SIMD8/16) |
| mask / predication | k0-k7 opmask | P0-P15 | v0-v7 mask regs | VSX? | @p predicate | EXEC mask | (none) |
| int8 dot | VPDPBUSD/VPDPWSSD (VNNI) | SVE2 CDOT? / SUDOT | Zvkned (AES); matrix TG | xvi8ger4 | mma.sync | V_DOT4/V_DOT8 | DP4A |
| bf16 | VDPBF16PS / VCVTNE2PS2BF16 | BFDOT/BFMLALB/BFMLALT/BFMMLA | (matrix TG) | xvbf16ger2 | mma bf16 | WMMA bf16 | DPAS bf16? |

## 11.3 Atomics / synchronization

| Concept | x86 | AArch64 | RISC-V | POWER | NVIDIA PTX | AMD GPU | s390x |
|---|---|---|---|---|---|---|---|
| compare-exchange | CMPXCHG/CMPXCHG16B + LOCK | LSE CAS (CASP?/CASA? `[not-checked]`) | A (LR/SC, AMOSWAP); Zacas | lwarx/stwcx | atom.exch?/atom.cas? | BUFFER_ATOMIC_CMPSWAP | (s390x CAS `[not-checked]`) |
| fetch-add | LOCK XADD? / (no XADD instr; via LOCK) | LSE LDADD | A AMOADD | (lwarx/stwcx loop) | atom.add | BUFFER_ATOMIC_ADD | (vector?) |
| barrier | MFENCE/LFENCE/SFENCE + PAUSE | DMB/DSB/ISB + SEVL/WFE | fence (TOW) + Zihintpause | LWSYNC + lwarx/stwcx | bar.sync/mbarrier | S_BARRIER_SIGNAL/WAIT + named + cluster | (vector?) |
| memory model | x86-TSO | weak (DMB/DSB scopes) | RVWMO (weak) | weak + LWSYNC | relaxed + fence | relaxed + SCOPE (WGP/SE/DEV/SYS) | (z/Arch model) |

> Memory-ordering / coherence deep-dive lives in `aihw`, not here. This table is the ISA-level
> mapping only.

## 11.4 Data movement / conversion

| Concept | x86 | AArch64 | RISC-V V | POWER | NVIDIA PTX | AMD GPU |
|---|---|---|---|---|---|---|
| unit-stride load | VMOVDQA64/VMOVDQU64 | SVE LD1B/LD1W? | VLE/VSE | xvlsbb?/lxvd2x | ld.global | buffer_load |
| gather / scatter | VPGATHERDD?/VSCATTERDD? | SVE LD1 (gather)? | VLOX/VSOX (indexed) | pxvd2x? | ld.global.v*? | (none) |
| convert (fp<->int) | VCVTPS2PH/VCVTPH2PS (F16C) | SVE FCVT? | VFCVT.F.X.V/VFCVT.X.F.V | xscvdpsx?/?? | cvt | (VOP1) |
| prefetch | PREFETCH/PREFETCHW/PREFETCHWT1 | PRFM | (Zicbop cbo.prefetch?) | dcbt/dcbf? | prefetch | scalar prefetch |
| cache mgmt | CLFLUSH/CLFLUSHOPT/CLWB/CLDEMOTE | (MTE? / DC CVAP?) | Zicbom/Zicboz (cbo.clean/flush/zero) | dcbt/dcbf? | (none) | S_DCACHE_INV |

## 11.5 Matrix-path dataflow comparison

| Family | Dataflow | Accumulator | Notes |
|---|---|---|---|
| x86 AMX | tile (16-row x N-col) outer product | tile regs (TMRA-TMR7? `[not-checked]`) | TDPBSSD/TDPBF16PS |
| Arm SME | outer product into ZA | ZA tile (streaming SVE2A) | FMOPA/FMOPS/UMOPA |
| RISC-V matrix TG | (not ratified) | (matrix TG) | IME/VME/AME |
| POWER MMA | GER rank-k outer product | 512-bit acc (4 VSR) | xvf16ger2/xvi8ger4 |
| NVIDIA mma/wgmma/tcgen05 | warp / warpgroup / tensor memory | registers / tensor memory (Blackwell) | mma.sync / wgmma / tcgen05_mma |
| AMD MFMA/WMMA | wave/warp outer product | VGPR (VOP3P) | V_MFMA_* / V_WMMA_* |
| Intel DPAS | dot-product accumulate | VGPR | DPAS |
| Trainium TensorE | 128x128 systolic (LoadStationary/MultiplyMoving) | SBUF/PSUM | `[secondary]` |
| TPU MXU | systolic array | (MXU) | `[not-checked]` |
| Ascend Cube | 16x16x16 cube | (Cube) | `[not-checked]` |
| Hexagon HMX | (matrix unit) | (HMX) | not in QEMU |

<div class="takeaways"><strong>Takeaways — Cross-ISA equivalents</strong>
<ul>
<li>This master chapter consolidates one-concept-per-row equivalent tables across families, carrying not-checked and proprietary gap marks through rather than inventing mappings.</li>
<li>The matrix multiply-accumulate table aligns int8, f16/bf16, fp8, block-scaled, and sparse forms across AMX, SME/SVE2, POWER MMA, PTX MMA families, AMD MFMA/WMMA, and Intel DPAS, with differing accumulator structures per family.</li>
<li>The vector table contrasts fixed-width and scalable-vector designs and their masking or predication mechanisms, and the atomics table maps compare-exchange, fetch-add, and barriers per family alongside each family's named memory model.</li>
<li>The data-movement table covers unit-stride and indexed loads, conversions, prefetch, and cache management, while explicitly leaving the memory-ordering deep dive to aihw.</li>
<li>The closing dataflow comparison classifies each matrix path as tile outer-product, ger outer-product, warp or warpgroup MMA, or systolic, with its accumulator storage noted per family.</li>
</ul></div>
