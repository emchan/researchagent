# AArch64 (Arm) cheat sheet

> QEMU system targets: `qemu-system-aarch64` (Arm64), `qemu-system-arm` (Arm32). TCG supports
> SVE/SME: `sme=on`, `sve=on`, max vector length 2048 bits, and feature props FEAT_SME,
> FEAT_SME2, FEAT_SME2p1, FEAT_SME2p2, SME_B16B16, SME_FA64, SME_F16F16, SME_F64F64,
> SME_F8F16, SME_F8F32 `[verified]` (QEMU docs; "SME is not supported by KVM at this time").
> Implementation reference: Arm ARM (DDI 0487); `instructionsets.com/arm/` catalog.

## 4.1 Version timeline (feature -> architecture version)

Feature/version mapping from `lelegard/arm-cpusysregs` features.md + Wikipedia AArch64 +
llama.cpp issue #29884 `[verified]` / `[secondary]`:

| Feature | Architecture version | Instruction count (catalog) | Notes |
|---|---|---|---|
| Base (AArch64) | ARMv8.0 | Base 159; Base(Atomic) 19; Base(System) 4 | A64 base integer/FP |
| Advanced SIMD (NEON) | ARMv8.0 | NEON(SIMD) 211 | fixed 128-bit SIMD |
| FP (AArch64) | ARMv8.0 | Floating Point 61; Float 3 | — |
| SVE | ARMv8.2 | SVE 193 | scalable vector (VL 128-2048 bits) |
| FP16 (NEON) | ARMv8.2? | FEAT_FP16 15 | half-precision |
| DotProd | ARMv8.2? | FEAT_DotProd 2; NEON(DotProd) 1 | SDOT/UDOT int8 dot |
| BF16 | ARMv8.6? | FEAT_BF16 4; NEON(BFloat16) 3 | bfloat16 |
| I8MM | ARMv8.6 | FEAT_I8MM 5; I8MM 1 | int8 matrix (SMMLA/USDOT?) |
| SVE2 | ARMv9.0 (=8.5) | SVE2 110 | superset of SVE+NEON DSP |
| LSE (atomics) | ARMv8.1? | LSE(Atomics) 20 | LDADD/CAS/SWP |
| PAC | ARMv8.3? | PAC 14 | pointer auth |
| MTE | ARMv8.5? | MTE 13 | memory tagging |
| SME | ARMv9.2 (=8.7) | SME 7 | scalable matrix extension (ZA tile) |
| SME2 | ARMv9.2 | SME2 12 | — |
| SME2p1 | ARMv9.2 | (not grouped) | QEMU FEAT_SME2p1 |
| SME2p2 | ARMv9.5 | (not grouped) | QEMU FEAT_SME2p2 |
| SVE2p1 | ARMv9.2 | SVE2p1 5 | — |
| SVE2p2 | ARMv9.5 | (not grouped) | — |
| SVE2p3 | ARMv9.6 | (not grouped) | — |
| FEAT_SVE_B16B16 | ARMv9.2? | 5 | bf16 SVE matmul? |
| FEAT_FCMA | ARMv8.6? | 2 | complex add? |
| FEAT_MOPS | ARMv9? | 9 | memory ops (CPY/SET) |
| FEAT_GCS | ARMv9? | 1 (+3 Security) | guard control stack |
| FEAT_CPA | ARMv9.5? | 4 | — |
| FEAT_THE | ARMv9? | 4 | hardening |
| FEAT_CSV3 | ARMv9? | 1 | speculation |
| FEAT_CHK | ARMv9? | 1 | checksum? |
| FEAT_BRBE | ARMv9? | 1 | branch record |
| FEAT_SYSREG128 | ARMv9? | 2 | 128-bit sysregs |
| FEAT_RNG | ARMv8.5? | 2 | random |
| FEAT_FRINTTS | ARMv8.5? | 4 | float-to-int |
| FEAT_JSCVT | ARMv8.5? | 1 | JS convert |
| FEAT_FlagM | ARMv8.4? | 4 | flag manipulation |
| CSSC | ARMv8.4? | 3 | (CSSC: complex? `[not-checked]`) |
| BTI | ARMv8.5? | 1 | branch target id |
| TME | ARMv9? | 3 | transactional |
| FEAT_CPP | ARMv9? | 1 | — |

> **Version-mapping caveat.** The "Architecture version" column merges Arm's marketing version
> (Armv8.x-A / Armv9.x-A) with the FEAT_* naming; sources differ on whether SME is "ARMv8.7" or
> "ARMv9.2" (they are the same architecture, two naming schemes). Recorded as-is.

## 4.2 Component classes (representative instructions)

| Component | Representative instructions (AArch64) | Notes |
|---|---|---|
| **S-int** | ADD/SUB/MUL/SMUL?/UMUL?/SDIV/UDIV/NEG/MVN/AND/ORR/EOR/ORN/BIC/BEV?; LSE (LDADD/LDCLR/LDSET/LDEOR/STADD?/CAS/SWP/LDSPB?/LDAPR?); PAC (PACIA/PACDA/AUTIA?/AUTDA?/XPAC?/XAUT?); PAC 14; BTI 1; MTE (IRG/STG/STZG/ADDG?/...); MOPS (CPYF/CPYD/CPYE/SETF/SETD/SETE?); LSE atomics 20 | — |
| **S-fp** | FADD/FSUB/FMUL/FDIV/FSQRT/FMAX?/FMIN?/FMOV/FABS/FNEG/FSqrt?; VFP(Float) 43; FP16 (FEAT_FP16 15); BF16 (FEAT_BF16 4); FRINTTS 4; JSCVT 1 | — |
| **Vec (NEON)** | ADD/VADD?/SUB/MUL/MLA?/MLS?/AND/ORR/EOR/BSL/BIT/SHL/SHR/USHL?/SRSHR?/RSHR?/TBL/TBX/ZIP/UZP/TRN/EXT/INS/DUP/LD1/ST1/...; NEON(SIMD) 211; NEON(MatMul) 4; NEON(Complex) 2; NEON(Crypto/SIMD) 1 | fixed 128-bit |
| **Vec (SVE/SVE2)** | SVE 193; SVE2 110; SVE2p1 5; predication (P0-P15, /me /mu); scalable VL (128-2048 bits); SVE_B16B16 5; SVE2p2/p3 (not grouped) | vector-length agnostic |
| **Mat (SME)** | SME 7 (FMOPA/FMOPS float outer-product, UMOPA unsigned int outer-product, RDSVL, SMSTART, SMSTOP, ZERO); SME2 12; ZA tile; streaming mode (SM); FEAT_I8MM SUDOT (signed-unsigned int8 dot); FEAT_BF16 BFDOT/BFMLALB/BFMLALT/BFMMLA/BFCVT `[verified]` | streaming SVE2A + ZA matrix storage |
| **Move** | LD1/ST1 (NEON/SVE); LDR/STR/LDRB/...; MOPS (CPYF/CPYD/CPYE/SETF/SETD/SETE); SVE LD1B/LD1H/LD1W?/ST1*? | — |
| **Mem** | LDR/STR/LDRB/STRB/...; PRFM (prefetch); MTE (memory tagging); MOPS; LSE atomics | — |
| **Sync** | LSE (LDADD/LDCLR/LDSET/LDEOR/CAS/SWP/LDSPB?/LDAPR?); DMB/DSB/ISB; SEVL/WFE/WFIT?; TLBI (TLBI VMALLE1IS?/...); LSE atomics 20; TME 3 | — |
| **Ctrl** | B/BL/BR/BLR/RET/CBZ/TBZ/B.cc/CCMP/CSINV/CSINC/CSNEG/CSEL/CSETM/...; BTI; PSTATE masking (SVE predication); MTE?; PAC? | — |
| **State** | PSTATE (NZCV/DAIF/SM/ZA/FFR?); ZR/SP; FPSIMD (V0-V31)/SVE (Z0-Z31, P0-P15); ZA matrix; ZT0; ID_AA64*; SCTLR/TTBR/TCR/MAIR?/ESR/... | — |

## 4.3 SME / SVE matrix path (cross-ISA)

| Component | AArch64 SME | AArch64 SVE2 | NVIDIA PTX | AMD MFMA/WMMA | Intel AMX |
|---|---|---|---|---|---|
| int8 matmul | SME FMOPA (int8)? `[not-checked]`; I8MM SMMLA/USDOT? | SVE2 (outer product) | mma.sync (int8) | MFMA v_mfma_i32? / WMMA I8 | AMX TDPBSSD |
| bf16 matmul | SME FMOPA? / FEAT_BF16 | SVE2 | mma.sync (bf16) | MFMA f32_bf16 / WMMA | AMX TDPBF16PS |
| fp16 matmul | SME FMOPA? / FEAT_FP16 | SVE2 | mma.sync (f16) | MFMA f32_f16 / WMMA | AMX TDPFP16PS? |
| tile / accumulator | ZA (streaming) | Z (vector) | registers / tensor memory | VGPR accumulator | TMRA-TMR7? `[not-checked]` |

## 4.4 Cross-links

- tensorverify: [`notes/arm-sme.html`](../tensorverify/notes/arm-sme.html) (SME deep-dive),
  [`notes/riscv-formal.html`](../tensorverify/notes/riscv-formal.html) (formal
  semantics), [`notes/trainium-arch.html`](../tensorverify/notes/trainium-arch.html) (systolic vs vector).
- aihw: memory-ordering model (Arm weak ordering vs x86-TSO) -> [`../aihw/findings-qwen4-35b-a3b.html`](../aihw/findings-qwen4-35b-a3b.html).
- hwaccel: Arm SVE/SME kernel dispatch -> [`../hwaccel/README.md`](../hwaccel/index.html).

<!-- BEGIN:encoding-bitfields (generated by helpers/gen_encoding_sources.py — do not edit by hand) -->
## Encoding & bitfields — objdump/LLVM primary sources

<p>Generated section. Pinned refs: GNU Binutils <code>binutils-2_47</code> (commit <code>6ce87bbc521c</code>), LLVM <code>llvmorg-23.1.8</code> (commit <code>8bd1f7f0e771</code>), QEMU master @ 2026-12-17; all URLs probed HTTP 200 on 2026-12-17. Full per-file link matrix and gap ledger: <a href='#ch16'>ch. 16</a>.</p>

### AArch64 (incl. SVE/SVE2, SME/SME2)

<table>
<thead><tr><th>Field</th><th>Bits</th><th>Meaning</th><th>Source (file + symbol/line)</th></tr></thead>
<tbody>
<tr><td>Instruction width</td><td><code>fixed 32-bit</code></td><td>every base instruction is exactly 32 bits; the top bits select the instruction group</td><td>llvm/lib/Target/AArch64/AArch64InstrFormats.td:85 field bits<32> Inst [verified]</td></tr>
<tr><td>Group select / opcode fields</td><td><code>bits[31:25] group; op0/op1 fields per group</code></td><td>Arm ARM splits the 32-bit space by bits[28:25] (op0) and further op1/opcode fields; data-processing immediate vs register, branches, loads/stores, system, SVE, SME</td><td>opcodes/aarch64-opc.c + aarch64-tbl.h (generated tables); LLVM AArch64InstrFormats.td literal patterns — [not-checked] per-group bit positions; resolution path: decode AArch64InstrFormats.td let Inst{...} patterns at the pinned tag</td></tr>
<tr><td>SVE / SME</td><td><code>predicates P0-P15 in Pg/Zm fields; streaming mode adds SME opcode space</code></td><td>SVE reuses the vector opcode space with predicate operands; SME adds its own encoding group (SVCR etc.)</td><td>opcodes/aarch64-opc.c (SVE/SME rows); ch. 04 §SVE — [not-checked] exact bit positions; resolution path: same as above</td></tr>
</tbody>
</table>

<p><strong>GNU vs LLVM:</strong> GNU keeps hand-maintained .tbl sources generated into aarch64-tbl.h; LLVM writes the same bit patterns as TableGen let Inst{...} literals. Both mirror the Arm ARM encoding diagrams.</p>
<!-- END:encoding-bitfields -->

<div class="takeaways"><strong>Takeaways — AArch64 (Arm)</strong>
<ul>
<li>The feature timeline maps Arm features to architecture versions, from base A64 and fixed-width NEON through SVE, SVE2, and the SME family, with catalog counts per feature group.</li>
<li>NEON is fixed-width SIMD, whereas SVE and SVE2 are vector-length agnostic with predicated execution, and the scalable vector length is the key difference from fixed-width vector ISAs.</li>
<li>SME takes the matrix path via outer-product operations into the ZA tile in streaming mode, complemented by I8MM int8 dot products and BF16 matrix instructions in the component table.</li>
<li>The component-class table spans scalar integer (including LSE atomics, PAC, MTE, and MOPS), scalar floating point, vector, matrix, movement, memory, synchronization, control, and architectural state.</li>
<li>QEMU TCG supports SVE and SME through feature properties, while the chapter records that SME is not supported by KVM at this time.</li>
</ul></div>
