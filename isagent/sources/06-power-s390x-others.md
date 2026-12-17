# POWER / s390x / other QEMU system targets

> QEMU system targets covered here: `qemu-system-ppc64`/`ppc` (POWER), `qemu-system-s390x`
> (z/Architecture), plus the user-mode-only and other-architecture TCG targets: MIPS
> (`qemu-system-mips*`), LoongArch (`qemu-system-loongarch*`), SPARC (`qemu-system-sparc*`),
> AVR32 (`qemu-system-avr`), m68k/ColdFire (`qemu-system-m68k`), OpenRISC (`qemu-system-or1k`),
> RX (`qemu-system-rx`), Xtensa (`qemu-system-xtensa*`), TriCore, HPPA, Alpha, Microblaze, SH4.
> Implementation reference: IBM Power ISA (openpower); IBM z/Architecture PoO; `instructionsets.com/powerisa/`.

## 6.1 POWER (Power ISA)

Catalog counts from `instructionsets.com/powerisa/extensions/` `[verified]`:

| Extension | Forms | Key instructions |
|---|---|---|
| Base | 264 (+6 obsolete) | add/addc/addco/adde/addme/... (XO-form), branch (BO/TB), load/store, cmp, rldcrL/rlwimi/... |
| Privileged | 32 | (privileged: tlbie?/hrfid?/rfid?/... `[not-checked]`) |
| Prefixed | 26 | (prefixed: popcntb?/... `[not-checked]`) |
| Floating-Point | 80 | fadd/fsub/fmul/fdiv/fsqrt/fcmp/fcfid/... |
| Decimal FP | 59 | (decimal: xscp?/... `[not-checked]`) |
| Paired-Single FP | 6 | (psq: vaddsp?/... `[not-checked]`) |
| VMX (AltiVec) | 310 | vaddubm?/vaddsws?/vmulow?/vperm?/vsl?/v AND?/... (128-bit AltiVec) |
| VSX | 288 | xvp?/xxsplat?/xvadd?/xvsub?/xvmadd?/... (256-bit VSX, Power8+) |
| Vector BCD | 6 | (bcd: vadduqm? `[not-checked]`) |
| Vector Crypto | 11 | (crypto: vshasigmaw?/vclmul? `[not-checked]`) |
| **MMA** | **19** | **xvf16ger2/xvf16ger2pp/xvf16ger2pn/xvf32ger/xvf32gerpp/xvf64ger/xvf64gernn/xvf64gerpp/xvi16ger2/xvi16ger2s/xvi8ger4/xvi8ger4pp/xvi4ger8/xvi4ger8pp/xvbf16ger2/xxmfacc/xxmtacc/xxsetaccz + prefixed masked variants (pmxvf16ger2pp/pmxvf32gerpp/pmxvf64gernn/pmxvi8ger4pp)** `[verified]` |

**MMA (Power10) `[verified]`:** the 19 MMA instructions are GER (general element-wise rank)
outer-product accumulate ops on a 512-bit accumulator (composed of 4 VSRs):
- float: xvf16ger2 (f16 rank-2), xvf32ger (f32 rank-1), xvf64ger (f64 rank-1), xvbf16ger2 (bf16 rank-2)
- int: xvi16ger2 (i16 rank-2), xvi8ger4 (i8 rank-4), xvi4ger8 (i4 rank-8)
- accumulator control: xxmfacc (acc->VSR), xxmtacc (VSR->acc), xxsetaccz (zero acc)
- each has +/- sign variants (pp/pn/nn) and prefixed masked variants (pmx*)

## 6.2 s390x (z/Architecture)

- Vector facility (z13): 32 x 128-bit vector registers (VR0-15 overlay FPR0-15); vector
  load/store/arith/compare/shift/logic `[secondary]` (IBM redbook vector_optimization.pdf +
  Wikipedia Z/Architecture).
- VEF1 (z14): quadruple-precision + vector packed decimal `[secondary]`.
- VEF2 (z15): further vector extensions `[secondary]`.
- QEMU s390x/tcg implemented the vector enhancements facility (2021 patch series; CPU model
  bumped toward z14/gen15b) `[secondary]`.
- Instruction catalog: `[not-checked]` (no instructionsets.com/s390x group seen; recorded as a gap).

## 6.3 Other QEMU system-target CPU families

These are QEMU TCG targets; no public instruction catalog was found in this build. Recorded as
`[not-checked]` gaps with the QEMU target as the implementation reference:

| QEMU target | ISA family | Status |
|---|---|---|
| `qemu-system-mips` / `mipsel` / `mips64el` | MIPS (MIPS I-IV / microMIPS / nanoMIPS) | `[not-checked]` — QEMU TCG; MIPS MSA? `[not-checked]` |
| `qemu-system-loongarch64` / `loongarch32` | LoongArch (Loongson) | `[not-checked]` — LSX/LASX SIMD? `[not-checked]` |
| `qemu-system-sparc64` / `sparc32` | SPARC V9 | `[not-checked]` |
| `qemu-system-avr` | AVR32 | `[not-checked]` |
| `qemu-system-m68k` | m68k / ColdFire | `[not-checked]` |
| `qemu-system-or1k` | OpenRISC 1000 | `[not-checked]` |
| `qemu-system-rx` | Renesas RX | `[not-checked]` |
| `qemu-system-xtensaeb` / `xtensael` | Xtensa | `[not-checked]` |
| `qemu-system-tricore` | TriCore (user-mode only per QEMU docs) | `[not-checked]` |
| `qemu-system-hppa` | PA-RISC (user-mode only) | `[not-checked]` |
| `qemu-system-alpha` | Alpha (user-mode only) | `[not-checked]` |
| `qemu-system-microblaze` | Microblaze (user-mode only) | `[not-checked]` |
| `qemu-system-sh4` | SuperH (user-mode only) | `[not-checked]` |

> **No QEMU system target exists for any GPU or NPU ISA** except Hexagon (see the ASIC chapter).
> QEMU emulates CPUs (and some devices), not GPU/NPU instruction sets.

<div class="takeaways"><strong>Takeaways — POWER, s390x and other QEMU targets</strong>
<ul>
<li>The POWER section lists catalog form counts by extension, from base and floating point through VMX AltiVec and VSX, and highlights the MMA outer-product instructions.</li>
<li>Power MMA is presented as general element-wise rank outer-product operations accumulating into a wide accumulator composed of vector registers, covering float and integer variants plus accumulator control and masked prefixed forms.</li>
<li>The s390x section describes the vector facility and its later enhancements from secondary sources, and explicitly records the missing public instruction catalog as a not-checked gap.</li>
<li>The remaining QEMU CPU families — MIPS, LoongArch, SPARC, AVR, m68k, OpenRISC, RX, Xtensa, and the user-mode-only targets — are tabulated as not-checked gaps with the QEMU target as implementation reference, and the chapter notes there is no QEMU system target for GPU or NPU ISAs except Hexagon.</li>
</ul></div>
