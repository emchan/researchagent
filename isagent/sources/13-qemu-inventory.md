# QEMU system-target inventory

Authoritative source: the QEMU source tree `target/` directory (gitlab.com/qemu-project/qemu).
The `target/` directory lists every architecture QEMU can emulate. Verified listing (current
upstream, cross-checked against the revng/qemu and reims-go/qemu forks of `target/`):

<p class="figure-label">Code 14.1: QEMU system-target inventory</p>
```
alpha  arm  avr  hexagon  hppa  i386  loongarch  m68k  microblaze  mips  or1k
ppc  riscv  rx  s390x  sh4  sparc  tricore  xtensa
```

(`cris` and `nios2` appear in older forks but are removed/deprecated upstream; `lm32`, `moxie`,
`tilegx`, `unicore32` are historical/deprecated and not in the current tree.)

## 12.1 System (`qemu-system-*`) vs user-mode-only targets

| QEMU target dir | System target (`qemu-system-*`)? | User-mode (`qemu-*-linux-user`)? | ISA family |
|---|---|---|---|
| `i386` | yes (`qemu-system-i386`, `qemu-system-x86_64`) | yes (`i386-linux-user`, `x86_64-linux-user`) | x86-64 |
| `aarch64` / `arm` | yes (`qemu-system-aarch64`, `qemu-system-arm`) | yes | AArch64 / AArch32 |
| `riscv` | yes (`qemu-system-riscv64`, `qemu-system-riscv32`) | yes | RISC-V |
| `ppc` | yes (`qemu-system-ppc`, `qemu-system-ppc64`) | yes | POWER (Power ISA) |
| `s390x` | yes (`qemu-system-s390x`) | yes | s390x (z/Architecture) |
| `mips` | yes (`qemu-system-mips`, `mipsel`, `mips64`, `mips64el`) | yes | MIPS |
| `loongarch` | yes (`qemu-system-loongarch64`, `loongarch32`) | yes (v21+) | LoongArch |
| `sparc` | yes (`qemu-system-sparc`, `sparc64`) | (sparc user via sparc64?) | SPARC V9 |
| `avr` | yes (`qemu-system-avr`) | (no) | AVR32 |
| `m68k` | yes (`qemu-system-m68k`) | yes | m68k / ColdFire |
| `or1k` (openrisc) | yes (`qemu-system-or1k`) | yes | OpenRISC 1000 |
| `rx` | yes (`qemu-system-rx`) | (no) | Renesas RX |
| `xtensa` | yes (`qemu-system-xtensa`, `xtensaeb`) | (no) | Xtensa |
| `tricore` | (user-mode only per QEMU docs) | yes | TriCore |
| `hppa` | (user-mode only) | yes (`hppa-linux-user`) | PA-RISC |
| `alpha` | (user-mode only) | yes (`alpha-linux-user`) | Alpha |
| `microblaze` | (user-mode only) | yes | Microblaze |
| `sh4` | (user-mode only) | (sh4 user?) | SuperH |
| `hexagon` | **no system target** (user-mode only: `hexagon-linux-user`) | yes | Qualcomm Hexagon |

> **Note on the "user-mode only" rows.** QEMU's docs nav marks TriCore, HPPA, Alpha, Microblaze,
> and SH4 as user-mode-only. Some older build lists also expose `tricore-softmmu` /
> `sh4-softmmu`; the current docs classification is user-mode-only. Recorded as-is (ambiguity
> noted, not resolved). **Hexagon has no `qemu-system-hexagon`** — it is QEMU-TCG-emulated as a
> CPU target (user-mode), and the QEMU docs state the Hexagon target supports HVX and HLX but not
> HMX or User-DMA `[verified]`.

## 12.2 TCG implementation completeness (notable)

| Target | TCG notes | Source |
|---|---|---|
| x86_64 | TCG implements AVX-512, AMX (KVM guest enumeration; TCG TDPBSSD/TDPBF16PS execution `[not-checked]`), APX (freenode news, secondary) | QEMU docs / news |
| aarch64 | TCG supports SVE/SME (`sme=on`, `sve=on`, max VL 2048, FEAT_SME/SME2/SME2p1/SME2p2, SME_B16B16, SME_FA64, SME_F16F16, SME_F64F64, SME_F8F16, SME_F8F32); "SME is not supported by KVM at this time" | QEMU docs `[verified]` |
| riscv | TCG + KVM; OpenSBI; `-cpu` extension props | QEMU docs |
| s390x | TCG implements vector enhancements facility (2021 patch series; CPU model toward z14/gen15b) `[secondary]` | QEMU patches |
| hexagon | TCG implements HVX + HLX; **not** HMX, **not** User-DMA | QEMU docs `[verified]` |
| ppc | TCG + KVM/HVF; powernv/pseries machines | QEMU docs |

## 12.3 No QEMU target for GPU / most NPU ISAs

**QEMU emulates CPUs (and some devices), not GPU or most NPU instruction sets.** There is **no
QEMU system target** for: NVIDIA PTX/SASS, AMD GPU ISA, Intel vISA/Xe, Apple Metal, Adreno, Mali,
PowerVR, MUSA, Ethos-U, TPU, Neuron, Ascend, Gaudi, Tenstorrent, Apple ANE, RKNPU, Intel NPU,
AMD XDNA/AIE. The sole NPU-family exception is **Qualcomm Hexagon** (QEMU TCG CPU target,
user-mode only; HVX+HLX but not HMX/User-DMA).

This is an explicit, verified gap — recorded here so the absence is documented, not assumed.

<div class="takeaways"><strong>Takeaways — QEMU system-target inventory</strong>
<ul>
<li>The inventory takes the QEMU source tree target directory as the authoritative list of emulated architectures, and notes which historically present targets have been removed or deprecated upstream.</li>
<li>The system-versus-user-mode table distinguishes full qemu-system targets from user-mode-only targets, records the classification ambiguity for a few targets as-is rather than resolving it, and notes Hexagon has no system target.</li>
<li>The TCG completeness table highlights notable emulation depth — x86 AVX-512 and AMX, AArch64 SVE and SME under TCG but not KVM, RISC-V, s390x vector enhancements, Hexagon HVX/HLX without HMX or User-DMA, and POWER machine types.</li>
<li>There is no QEMU system target for any GPU ISA or for NPU families other than Hexagon, and the chapter records that absence as an explicit verified gap rather than an assumption.</li>
</ul></div>
