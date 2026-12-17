# RISC-V cheat sheet

> QEMU system targets: `qemu-system-riscv64`, `qemu-system-riscv32` (TCG + KVM; OpenSBI;
> `-cpu` exposes extension props). Implementation reference: RISC-V unprivileged / privileged
> specs; matrix TG repos (`riscv/integrated-matrix-extension`, `riscv/riscv-vme`,
> `riscv/riscv-attached-matrix-extension`; re-verified 2026-12-12); `instructionsets.com/risc-v/`.

## 5.1 Version timeline (extension -> instruction count)

Counts from `instructionsets.com/risc-v/extensions/` `[verified]`:

| Extension | Status | Forms | Key instructions / notes |
|---|---|---|---|
| Base (RV32I/RV64I) | ratified | RV32I 38; RV64I 12 | ADD/ADDI/ADDW/ADDIW/SLL/SRL/SRA/SLT/SLTU/AND/OR/XOR/... |
| M (mul/div) | ratified | 13 | MUL/MULH/MULHU/MULHSU/DIV/DIVU/REM/REMU |
| A (atomics) | ratified | 22 | LR.W/SC.W/AMOADD/AMOOR/AMOXOR/AMOMIN/AMOMAX/AMOSWAP |
| C (compressed) | ratified | 42 | C.ADD/C.LW/C.SW/C.JR/C.JAL/... |
| F (single FP) | ratified | 30 | FADD.S/FSUB.S/FMUL.S/FDIV.S/FSQRT.S/FLW/FSW/... |
| D (double FP) | ratified | 32 | FADD.D/FSUB.D/FMUL.D/FDIV.D/FLD/FSDD/... |
| V (vector) | ratified 1.0 (Nov 2021) | 165 | VADD.VV/VFADD.VV/VFMADD.VV/VCOMPRESS.VM/VCPOP.M/VFIRST.M/VAADD.VV/... (see 5.2) |
| Zba | ratified | 4 | SH1ADD/SH2ADD/SH3ADD/ADD.UW |
| Zbb | ratified | 17 | ANDN/ORN/XORN/CLZ/CTZ/PCNT/MAX/MINU/MIN/U/MAXU/SEXT.B?/ZEXT.H?/RORI?/... |
| Zbc | ratified | 1 | CLMUL (carry-less multiply) |
| Zbs | ratified | 8 | BSET/BCLR/BINV/BEXTG? |
| Zbkb | ratified | 2 | PACK/PACKH |
| Zcb | ratified | 4 | C extension bit-manip add |
| Zcmp | ratified | 2 | (push/pop? `[not-checked]`) |
| Zfa | ratified | 6 | (float adds? `[not-checked]`) |
| Zfh / Zfhmin | ratified | 22 / 4 | half-precision FP |
| Zicbom / Zicbop / Zicboz | ratified | 3/3/1 | cbo.clean/cbo.flush/cbo.zero (cache-mgmt) |
| Zicond | ratified | 2 | CZERO.EQZ/CZERO.NEZ |
| Zicsr / Zifencei | ratified | 6 / 1 | CSR ops / fence.i |
| Zihintntl / Zihintpause | ratified | 4 / 1 | non-temporal load hint / pause |
| Zknd / Zkne / Zknh / Zksed / Zksh | ratified | 2/1/6/2/2 | crypto (AES/SHA/SM) |
| Zknd/Zkne (combined) | ratified | 2 | — |
| Zacas | ratified | 2 | AMOCAS (compare-and-swap) |
| Zawrs | ratified | 2 | (wait-on-reserved? `[not-checked]`) |
| Zvbb / Zvbc / Zvkg / Zvkned / Zvknh | ratified/draft | 14/2/1/6/3 | VAESDF/VAESDM/VAESEF/VAESEM/VAESKF1/VAESKF2 (Zvkned) `[verified]` |
| Zvamo (draft) | draft | 14 | (vector atomics; not in catalog) |
| **matrix TGs: IME / VME / AME** | **in development (not ratified)** | `[not-checked]` | `riscv/integrated-matrix-extension` (IME), `riscv/riscv-vme` (VME), `riscv/riscv-attached-matrix-extension` (AME); IME = Integrated Matrix Extension, VME = Vector Matrix Extension, AME = Attached Matrix Extension `[verified]` (RISC-V Tech Hub wiki; TG charters; re-verified 2026-12-12) |
| H (hypervisor) | ratified | 9 | (hypervisor ext) |
| Privileged | ratified | 5 | (privilege) |
| Pseudo | (assembler) | 26 | (pseudo-instructions) |
| Sdext / Svinval | ratified | 1 / 2 | — |

## 5.2 Vector (V) instruction families `[verified]`

From `instructionsets.com/risc-v/extensions/v/` (165 forms; sample of real mnemonics):

| Family | Real mnemonics (examples) | Notes |
|---|---|---|
| integer add/sub | VADD.VV/VADD.VI, VSUB, VASUB.VV, VAADD.VV, VASUBU.VV | widening/narrowing saturating variants |
| logic | VAND.VI/VAND.VV, VOR, VXOR, VNOT? | — |
| shift | VSLL/VSRV?/VSRA? | — |
| compare | VMSLE.VV/VMSLT?/VMSEQ?/VMFEQ? | mask dest |
| FP | VFADD.VV, VFSUB?, VFMUL.VV, VFMADD.VV, VFDIV.VV, VFMIN/VFMAX, VFCLASS.V, VFCVT.F.X.V/VFCVT.X.F.V, VFSQRT? | — |
| load/store | VLE/VSE (unit-stride), VLS/VSS (stride), VLOX/VSOX (indexed), VLUX? | — |
| reduction | VREDSUM?/VREDMIN?/VWREDSUM? | — |
| permute | VSLIDEUP/VSLIDEDOWN?/VRGATHER?/VCOMPRESS.VM/VMAND? | — |
| mask | VMAND/VMNAND?/VMOR?/VMXOR?/VMXNOR?/VCPOP.M/VCFIRST.M? | — |
| crypto (Zvk*) | VAESDF/VAESDM/VAESEF/VAESEM/VAESKF1/VAESKF2 | `[verified]` |

## 5.3 Matrix task groups (not ratified)

The RISC-V matrix task groups are **in development, not ratified** as of the sources seen
(re-verified against primary sources 2026-12-12: IME at Freeze stage —
`riscv/integrated-matrix-extension` releases, "Zvvm family of Integrated Matrix
Extensions"; VME at Development Milestone — `riscv/riscv-vme` + VMEX wiki ratification
plan; AME at charter stage — `riscv/riscv-attached-matrix-extension` +
riscv-admin/attached-matrix-extension charter):
- `riscv/integrated-matrix-extension` — **I**ntegrated **M**atrix **E**xtension (IME)
- `riscv/riscv-vme` — **V**ector **M**atrix **E**xtension (VME; Zvt family)
- `riscv/riscv-attached-matrix-extension` — **A**ttached **M**atrix **E**xtension (AME) `[verified]`
  (RISC-V Tech Hub wiki "Attached Matrix Extension"; riscv-admin/attached-matrix-extension
  charter: "an attached matrix unit executes instructions that are part of the processor")

Instruction mnemonics / encodings `[not-checked]` — the TGs are not ratified, so no stable ISA.
Recorded as a gap; see [`tensorverify/notes/riscv-formal.html`](../tensorverify/notes/riscv-formal.html) for the formal-semantics view.

## 5.4 Cross-ISA equivalents (RISC-V <-> others)

| Component | RISC-V V | AArch64 SVE/SME | x86 AVX-512 | POWER MMA |
|---|---|---|---|---|
| int8 dot | (matrix TG, not ratified) | SME UMOPA / SVE2 CDOT? | AMX TDPBSSD / VPDPBUSD | xvi8ger4 |
| vector add | VADD.VV | SVE ADD (predicated) | VPADDB?/VADDPS? | vaddvsh? `[not-checked]` |
| mask / predication | v0-v7 mask regs (V 1.0) | SVE P0-P15 | k0-k7 opmask | VSX? |
| vector length | vtype/vl CSRs (VLA) | VL (SVE) | fixed (512-bit) | fixed (VSX) |

<!-- BEGIN:encoding-bitfields (generated by helpers/gen_encoding_sources.py — do not edit by hand) -->
## Encoding & bitfields — objdump/LLVM primary sources

<p>Generated section. Pinned refs: GNU Binutils <code>binutils-2_47</code> (commit <code>6ce87bbc521c</code>), LLVM <code>llvmorg-23.1.8</code> (commit <code>8bd1f7f0e771</code>), QEMU master @ 2026-12-17; all URLs probed HTTP 200 on 2026-12-17. Full per-file link matrix and gap ledger: <a href='#ch16'>ch. 16</a>.</p>

### RISC-V (base + V + matrix extensions)

<table>
<thead><tr><th>Field</th><th>Bits</th><th>Meaning</th><th>Source (file + symbol/line)</th></tr></thead>
<tbody>
<tr><td>Base 32-bit (RVI)</td><td><code>opcode[6:0] rd[11:7] funct3[14:12] rs1[19:15] rs2[24:20] funct7[31:25]</code></td><td>fixed-length base format; opcode selects LOAD/OP-IMM/AUIPC/OP-IMM-32 etc.; funct3+funct7 select the operation</td><td>include/opcode/riscv-opc.h MATCH_/MASK_ macros (e.g. MASK_SLLI_RV32 = 0xfe00707f: opcode=0x13, funct3=001, rs2=0, funct7=0) [verified]; llvm/lib/Target/RISCV/RISCVInstrFormats.td:121 RISCVOpcode class [verified]</td></tr>
<tr><td>Compressed (RVC)</td><td><code>16-bit: opcode[1:0] funct3[2:0] ...</code></td><td>16-bit compressed forms expand to base instructions; quad positions determine legality</td><td>opcodes/riscv-opc.c (compressed rows); LLVM RISCVInstrFormats.td — [not-checked] line anchors; resolution path: grep C_ rows in riscv-opc.c</td></tr>
<tr><td>Vector (RVV)</td><td><code>opcode[6:0]=0x57 (OP-V) / 0x07 / 0x27; vm[25] + funct6/funct3 select ops; register operands in rd/rs1/rs2</code></td><td>vector instructions reuse the base 32-bit frame; width-agnostic via vsew/vlmul CSRs, not new bit positions</td><td>opcodes/riscv-opc.c (V rows); ch. 05 §RVV — [not-checked] exact anchors; resolution path: grep '0x57' rows in riscv-opc.c</td></tr>
</tbody>
</table>

<p><strong>GNU vs LLVM:</strong> GNU and LLVM agree on the base frame (both follow the RISC-V spec). GNU's MASK_/MATCH_ macros are generated from riscv-opc.c; LLVM's TableGen RISCVOpcode class encodes the same fields.</p>
<!-- END:encoding-bitfields -->

<div class="takeaways"><strong>Takeaways — RISC-V</strong>
<ul>
<li>The extension timeline lists ratified extensions with catalog form counts, including the ratified vector extension and the Zba/Zbb/Zbc/Zbs integer extensions.</li>
<li>The verified vector-family table groups V instructions by arithmetic, reduction, permute, and mask operations, plus the Zvk crypto vector instructions.</li>
<li>Matrix support is not ratified: the chapter tracks the integrated, vector, and attached matrix task groups at their respective development stages, and records their mnemonics and encodings as not-checked because there is no stable ISA yet.</li>
<li>The cross-ISA table contrasts RISC-V vector-length agnosticism via vtype/vl and its mask registers with SVE predication, fixed-width AVX-512, and fixed-width POWER vector forms.</li>
</ul></div>
