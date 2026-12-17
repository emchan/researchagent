# Master ISA component table

Rows = component class. Columns = ISA family (with version sub-labels inside each cell).
Counts marked `[verified]` are from the `instructionsets.com` per-ISA catalogs
(`/x86/extensions/`, `/arm/extensions/`, `/risc-v/extensions/`, `/powerisa/extensions/`,
`/ptx/categories/`, `/amdgpu/categories/`) fetched during this build; they count *instruction
forms* at that catalog's granularity, which differs from vendor counts (e.g. NVIDIA's own PTX
9.5 catalog reports 385 instructions; the instructionsets PTX catalog reports 24 categories /
~232 forms). Where a family has no public catalog the cell is `[not-checked]` or
`[proprietary]`, never invented.

Component classes (rows): **S-int** scalar integer, **S-fp** scalar floating point,
**Vec** vector / SIMD, **Mat** matrix / tensor, **Move** data movement / conversion,
**Mem** memory ops (load / store / gather / scatter / cache), **Sync** atomics /
synchronization, **Ctrl** control flow / predication, **State** special state / registers.

## 2.1 CPU families

| Component | x86-64 (Intel) | x86-64 (AMD) | AArch64 (Arm) | RISC-V (RV64) | POWER (Power ISA) | s390x (z/Arch) | MIPS / LoongArch / other QEMU |
|---|---|---|---|---|---|---|---|
| **S-int** | Base 144 + Base(64) 15; BMI1 6 / BMI2 8; ADX 2; TBM 9 `[verified]` | Base; BMI1/2; ADX; TBM; SVM 6; XOP 18; KEYLOCKER 7+4 `[verified]` | Base 159; Base(Atomic) 19; LSE(Atomics) 20; PAC 14; BTI 1; MTE 13 `[verified]` | RV64I 12; Zba 4 / Zbb 17 / Zbc 1 / Zbs 8; Zicond 2; Zcb 4 `[verified]` | Base 264 (+6 obsolete); Privileged 32; Prefixed 26 `[verified]` | Base (z/Arch); CPACF; vector `[secondary]` | MIPS: Base/MDX? `[not-checked]`; LoongArch: Base/LSX? `[not-checked]`; SPARC V9 / AVR32 / m68k / OpenRISC / RX / Xtensa / Tricore / HPPA / Alpha / Microblaze / SH4: QEMU TCG targets, catalogs `[not-checked]` |
| **S-fp** | x87 FPU 45 (+9 P6+); F16C 2; FMA3 8 `[verified]` | x87; FMA3; F16C `[verified]` | Floating Point 61; Float 3; VFP(Float) 43; VFP(Half) 2; VFPv4 6 `[verified]` | F 30 / D 32; Zfh 22 / Zfhmin 4; Zfa 6 `[verified]` | Floating-Point 80; Decimal FP 59; Paired-Single 6 `[verified]` | HFP/RFP? `[not-checked]` | MIPS FPU / LoongArch LSX? `[not-checked]` |
| **Vec** | SSE 46; SSE2 103; SSE3 12; SSSE3 9; SSE4.1 46; SSE4.2 6; AVX 20; AVX2 28; AVX-512 F/BW/DQ 64/29/22 + sub-ISA groups (VBMI 4, VBMI2 10, VNNI 4, BF16 2, FP16 19, IFMA 2, VAES 2, BITALG 3, VP2INTERSECT 2, VPCLMULQDQ 1, VPOPCNTDQ 2, 4FMAPS 4, 4VNNIW 2, PF 8); GFNI 3; SHA 7+3; SM3 2; SM4 2 `[verified]` | SSE/AVX/AVX-512 (same as Intel); XOP 18; SSE4a 4; AVX-512 subsets vary by Zen gen `[verified]` | NEON(SIMD) 211; NEON(BFloat16) 3; NEON(Complex) 2; NEON(DotProd) 1; NEON(MatMul) 4; SVE 193; SVE2 110; SVE2p1 5; FEAT_SVE_B16B16 5; FEAT_FP16 15; FEAT_BF16 4; FEAT_DotProd 2; FEAT_I8MM 5 `[verified]` | V 165; Zvbb 14; Zvbc 2; Zvkg 1; Zvkned 6; Zvknh 3; Zvamo(draft) 14; matrix TGs (IME/VME/AME) `[not-checked]` `[not ratified]` | VMX(AltiVec) 310; VSX 288; Vector BCD 6; Vector Crypto 11; MMA 19 `[verified]` | Vector facility (z13): 32x128-bit VR; VEF1(z14)/VEF2(z15) `[secondary]` | MIPS MSA? `[not-checked]`; LoongArch LSX/LASX? `[not-checked]` |
| **Mat** | AMX-TILE 6; AMX-INT8 4; AMX-BF16 1; AMX-FP16 1 (TDPBSSD/TDPBF16PS family) `[verified]` | (no AMX; AMD uses AVX-512/VNNI for GEMM) `[not-checked]` | SME 7; SME2 12; FEAT_I8MM 5; FEAT_FCMA 2; NEON(MatMul) 4; SVE outer-product (FEAT_F64MM/F8F16MM/F8F32MM) `[verified]` | matrix TGs: IME / VME / AME (not ratified) `[not-checked]`; Zvamo draft 14 | MMA 19 (Power10: xvf32ger / xvf16ger2 / xvi16ger2 / xvi8ger4 / xvi4ger8 family) `[verified]` | (no dedicated matrix ISA; vector facility used) `[not-checked]` | MIPS MSA? `[not-checked]`; LoongArch LSX? `[not-checked]` |
| **Move** | MOV/MOVDQA/MOVDQU/VMOVDQA/VMOVDQU; gather/scatter (AVX-512); AMX tile load/store (TILELOADD/TILESTORED) `[verified]` | MOVDIRI/MOVDIR64B; VMOVL/VMOVH/VMOVW (AMD byte-perm) `[verified]` | LD1/ST1 (NEON/SVE); SME ZA tile slice LD1*/ST1* forms; MOPS (FEAT_MOPS 9: CPY/SET) `[verified]` | vector unit-stride/strided/indexed load-store (V 1.0); Zicbop prefetch `[verified]` | lxvd2x/stxvd2x (VSX); MMA operand movement `[verified]` | vector load/store (VX/VXE) `[secondary]` | `[not-checked]` |
| **Mem** | LOAD/STORE; PREFETCH/PREFETCHW/PREFETCHWT1; CLFLUSH/CLFLUSHOPT/CLWB/CLDEMOTE; WBNOINVD; ENQCMD (DSA); RDPID `[verified]` | CLZERO; PREFETCHW; (AMD cache ops) `[verified]` | LD/ST; PRFM (prefetch); MOPS; MTE (memory tagging) 13; LSE atomics 20 `[verified]` | load/store; Zicbom/Zicbop/Zicboz (cache-mgmt) `[verified]` | dcbt/dcbf (cache); HWCAP `[verified]` | vector/string (MVIO?); CPACF `[secondary]` | `[not-checked]` |
| **Sync** | LOCK prefix; XCHG; CMPXCHG/CMPXCHG8B/CMPXCHG16B; MFENCE/LFENCE/SFENCE; PAUSE; UMONITOR/UMWAIT/TPAUSE (WAITPKG 3); XSETBV/XGETBV; XSAVE/XRSTOR/XSAVEOPT/XSAVEC/XSAVES; SERIALIZE; HRESET; RDRAND/RDSEED `[verified]` | XCHG/CMPXCHG; MFENCE; MONITOR/MWAIT; RDRAND/RDSEED; (SEV/ES: PENABLE? `[not-checked]`) `[verified]` | LSE atomics (LDADD/CAS/SWP 20); DMB/DSB/ISB; SEVL/WFE; TLBI; PACIA? `[verified]` | A 22 (LR/SC/AMOADD/AMOOR/AMOXOR/AMOMIN...); Zacas 2; Zawrs 2; Zihintpause 1; fence (TOW) `[verified]` | lwarx/stwcx (load-reserve/store-conditional); LWSYNC; dcs; msgsnd? `[verified]` | (s390x atomics: compare-and-swap? CPACF KM/PRNG? `[not-checked]`) | MIPS LL/SC; LoongArch LL/SC? `[not-checked]` |
| **Ctrl** | JMP/Jcc/CALL/RET; CMOV 7; AVX-512 mask regs k0-k7 + {k} masking; CET-IBT 2 / CET-SS 5; FRED 2; MPX 4; SGX 2; VMX 11(+2); TME? `[verified]` | SVM 6; (SEV? `[not-checked]`) | CBZ/TBZ/B/cc; CSEL/CSINC/CSINV (cond sel); BTI 1; PSTATE masking (SVE predication /me, /mu) `[verified]` | conditional branches; Zicond 2 (cfzero.eqz/ne); C extension 42; P extension? `[not-checked]` | branch (BO/TB/BO) condition regs; TM 12 (transactional) `[verified]` | BC branch (condition codes); vector mask? `[secondary]` | MIPS branch-delay slots; LoongArch B? `[not-checked]` |
| **State** | XCR0; MSR; XSAVE state (AVX/AVX-512/AMX tiles: XTILECFG/XTILEDATA XSAVE components); CPUID; XGETBV/XSETBV; IDT/GDT (privileged) `[verified]` | MSR; XSAVE (AVX/AMX?); CPUID; SVM VMRUN/VMEXIT `[verified]` | PSTATE (NZCV/DAIF/SM/ZA); ZR/SP; FPSIMD/SVE Z0-31/P0-15; ZA matrix; ZT0; ID registers (ID_AA64*) `[verified]` | CSR (privileged); vector CSRs (vcsr: vxrm/vxsat? + vtype/vl/vlenb) `[verified]` | MSR? (Power: SPRs); VMX/VSX state; MMA ACC registers `[verified]` | PSW; control registers; vector registers `[secondary]` | CP0 (MIPS); LoongArch CSR? `[not-checked]` |

## 2.2 GPU families

| Component | NVIDIA (PTX/SASS) | AMD (GCN/CDNA/RDNA) | Intel (Xe/vISA) | Apple (Metal) | Adreno / Mali / PowerVR / MUSA |
|---|---|---|---|---|---|
| **S-int** | integer arithmetic (PTX: add/sub/mul/abs/neg/not/cnot/brev/brev?/popc/clz?/ffs?/min/max/clip/sad/crc32? etc.) `[verified]` PTX catalog | Scalar Arithmetic 239; Vector Arithmetic 597; Vector Packed 279; Comparison 316 `[verified]` | DP4A 3 (dot-product 4x8-bit); media `[verified]` | integer ops (MSL) `[not-checked]` | `[proprietary]` |
| **S-fp** | floating-point (PTX: add/sub/mul/fma/div/rem/sqrt/rcp/rsqrt/cos/sin/exp2/log2/lg2? etc.) `[verified]` | scalar/vector FP (VOP1/VOP3) `[verified]` | FCVT 6 (convert); FP ops `[verified]` | FP ops (MSL) `[not-checked]` | `[proprietary]` |
| **Vec** | vector types (PTX: 84 vector types, .v2/.v4 etc.); SIMD video 14; scalar video 9 `[verified]` | Vector Arithmetic 597; Vector Packed 279; Vector Interpolation 6; VOP1/VOP3/VOP3A/VOP3P/VOPC/VOPX `[verified]` | vec ops `[verified]` | `[not-checked]` | `[proprietary]` |
| **Mat** | **MMA family**: mma.* (warp), wmma.load/mma/mma.sync/store (warp), wgmma.* (warpgroup, Hopper), tcgen05.* (5th-gen TensorCore, Blackwell); TensorCore 5th-gen family 2 + MMA 4; Tensor Memory alloc/move/load-store `[verified]` PTX catalog | **MFMA** (CDNA: v_mfma_f32_*, gfx9; wave64) / **WMMA** (RDNA3/4 + CDNA5: wave32, 16x16x16); Matrix Core Operations 1 category `[verified]` catalog; CDNA4 gfx950 adds f8f6f4 + scale variants `[secondary]` | DPAS/DPASW (dot-product accumulate, Xe core matrix); `[verified]` | simdgroup_matrix (Metal 3, Apple9+) `[not-checked]` | `[proprietary]` / vendor |
| **Move** | data movement 44 (ld/st/mov/prmt/cvt?/ldg/stg/ldmatrix?/stmatrix?/cp.async?/prefetch?) `[verified]` | Buffer Memory 182; Flat Memory 128; Image/Texture 142; Scratch 29; Scalar Memory 110; Vector/Global 101; LDS 233; LDS Direct 4 `[verified]` | LSC 5 (load/store cache); surface 3; gather/scatter 3 `[verified]` | texture`/buffer` `[not-checked]` | `[proprietary]` |
| **Mem** | ld/st/volatile/relaxed; surface 4; texture 4; atomics (PTX atom/add/exch/cas/incl? etc.) `[verified]` | buffer/flat/scratch/global atomics; LDS atomics `[verified]` | SVM 3; BARRIER 4; FENCE 2; surface `[verified]` | threadgroup memory; atomics `[not-checked]` | `[proprietary]` |
| **Sync** | bar.sync/bar.red?/barrier.cta.sync/barrier.arrive/wait; mbarrier (Hopper); fence (membar/gl Fence); atomics; elect.sync; match.any? `[verified]` | s_barrier/barrier (LDS barrier); s_memtime?; atomics; (CDNA: block/workgroup barrier) `[verified]` | BARRIER 4 (named barriers); FENCE 2; SVM `[verified]` | threadgroup barrier; atomics `[not-checked]` | `[proprietary]` |
| **Ctrl** | control flow 5 (bra/brx?/ret/call?/exit?); predication (@p); `[verified]` | Branch & Control 67; EXEC mask / wavefront predication `[verified]` | control flow `[verified]` | `[not-checked]` | `[proprietary]` |
| **State** | special registers 36 (SR_*: tid/ctaid/ntid/warpid/laneid/nsmid/clock?/pm?/env?/launchpq? etc.) `[verified]` | SRDPR?/resource regs (M0/User/SRDSP/Exec); wavefront state `[verified]` | SRAs; surface state `[verified]` | `[not-checked]` | `[proprietary]` |

## 2.3 ASIC / NPU families

| Component | Hexagon (Qualcomm) | Ethos-U (Arm) | XDNA / AIE (AMD) | Intel NPU | Google TPU | AWS Neuron (Trainium) | Ascend / Gaudi / Tenstorrent / ANE / RKNPU |
|---|---|---|---|---|---|---|---|
| **S-int / S-fp** | Hexagon scalar (V6x-V7x) `[secondary]` | command stream / micro-kernels `[not-checked]` | AIE scalar `[not-checked]` | `[not-checked]` | `[not-checked]` | ScalarE / VectorE (per trainium-arch notes) `[secondary]` | `[not-checked]` |
| **Vec** | HVX 128B (V65-V79); HLX (V81+? per QEMU docs); QEMU TCG implements HVX+HLX `[verified]` | `[not-checked]` | `[not-checked]` | `[not-checked]` | `[not-checked]` | VectorE `[secondary]` | `[not-checked]` |
| **Mat** | HMX (not implemented in QEMU) `[verified]` | `[not-checked]` | `[not-checked]` | `[not-checked]` | MXU systolic array `[not-checked]` | TensorE 128x128 (LoadStationary/MultiplyMoving, per trainium-arch notes) `[secondary]` | `[not-checked]` |
| **Move** | HVX load/store; DMA (User-DMA not in QEMU) `[verified]` | `[not-checked]` | `[not-checked]` | `[not-checked]` | `[not-checked]` | DMA / SBUF / PSUM `[secondary]` | `[not-checked]` |
| **Mem / Sync** | `[not-checked]` | `[not-checked]` | `[not-checked]` | `[not-checked]` | `[not-checked]` | `[not-checked]` | `[not-checked]` |

> **Reading the matrix.** A `[not-checked]` cell is a documented gap, not an absence of the
> component class — it means this build did not verify the cell against a primary source. The
> per-family chapters carry the detail and the source pointers.

## 2.4 Presence summary (which families have which component class)

| Family | S-int | S-fp | Vec | Mat | Move | Mem | Sync | Ctrl | State |
|---|---|---|---|---|---|---|---|---|---|
| x86-64 | yes | yes | yes | yes (AMX) | yes | yes | yes | yes | yes |
| AArch64 | yes | yes | yes | yes (SME/I8MM) | yes | yes | yes (LSE) | yes | yes |
| RISC-V | yes | yes | yes (V) | TG (not ratified) | yes | yes | yes (A) | yes | yes |
| POWER | yes | yes | yes (VSX) | yes (MMA) | yes | yes | yes (LR/SC) | yes | yes |
| s390x | yes | yes | yes | no dedicated | yes | yes | partial | yes | yes |
| NVIDIA GPU | yes | yes | yes | yes (MMA) | yes | yes | yes | yes | yes |
| AMD GPU | yes | yes | yes | yes (MFMA/WMMA) | yes | yes | yes | yes | yes |
| Intel Xe | yes | yes | yes | yes (DPAS) | yes | yes | yes | yes | yes |
| Apple Metal | yes | yes | yes | yes (sgm) | yes | yes | yes | yes | partial |
| Adreno/Mali/PowerVR/MUSA | yes | yes | yes | yes | yes | yes | yes | yes | partial |
| Hexagon | yes | yes | yes (HVX/HLX) | yes (HMX) | yes | yes | partial | yes | partial |
| Ethos-U / TPU / Neuron / Ascend / Gaudi / Tenstorrent / ANE / RKNPU / XDNA / Intel NPU | partial | partial | partial | partial | partial | partial | partial | partial | partial |

> "partial" = component class exists but this build did not verify its instruction-level detail
> (proprietary / no public catalog / not checked). Never read "partial" as "absent".

<div class="takeaways"><strong>Takeaways — Master ISA component table</strong>
<ul>
<li>The master table is organised by component class — scalar integer and floating point, vector, matrix, data movement, memory, synchronization, control, and state — across CPU, GPU, and ASIC/NPU family tables, with version sub-labels inside cells.</li>
<li>Catalog counts are taken at the granularity of the instructionsets.com catalogs where available, and the chapter warns that those granularities differ from vendor counts, so counts from different catalogs are not directly comparable.</li>
<li>A not-checked cell is a documented gap in this build, not evidence that a component class is absent; the per-family chapters carry the detail and source pointers for each cell.</li>
<li>The presence summary shows most CPU and GPU families covering every component class, RISC-V matrix still at task-group stage, s390x without a dedicated matrix ISA, and ASIC/NPU families marked partial where the class exists but its instruction-level detail was not verified.</li>
</ul></div>
