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

<div class="takeaways"><strong>Takeaways — RISC-V</strong>
<ul>
<li>The extension timeline lists ratified extensions with catalog form counts, including the ratified vector extension and the Zba/Zbb/Zbc/Zbs integer extensions.</li>
<li>The verified vector-family table groups V instructions by arithmetic, reduction, permute, and mask operations, plus the Zvk crypto vector instructions.</li>
<li>Matrix support is not ratified: the chapter tracks the integrated, vector, and attached matrix task groups at their respective development stages, and records their mnemonics and encodings as not-checked because there is no stable ISA yet.</li>
<li>The cross-ISA table contrasts RISC-V vector-length agnosticism via vtype/vl and its mask registers with SVE predication, fixed-width AVX-512, and fixed-width POWER vector forms.</li>
</ul></div>
