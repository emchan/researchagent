# Scope, method, and evidence model

## 1.1 What this atlas is

`isagent` is the **descriptive ISA reference atlas** for the `/content` workspace: an inventory of
every instruction set architecture (ISA) referenced across the CPU / GPU / ASIC landscape that the
sibling analyses (`tensorverify`, `aihw`, `hwaccel`, `llm`, `disruptive`, `applications`,
`agentic-ecosystem`) touch, with:

- a **master ISA component table** (component class x family x version),
- **per-family/version cheat sheets** covering every instruction *class* the documentation
  supports, with version-through-time diff tables and cross-ISA equivalents,
- a **QEMU system-target inventory** (which QEMU binary emulates which ISA, and how completely),
- **explicit gap marks** where documentation is proprietary, unavailable, or not checked.

It is the *lookup* companion. **Formal semantics / correctness use of these facts stays in
`tensorverify`** (see [tensorverify/README.md](../tensorverify/index.html)); hardware mechanisms
(memory ordering, coherence, NUMA, chiplets) stay in `aihw`; real-repository kernel/dispatch
evidence stays in `hwaccel`. This atlas describes; it does not replace those canonical sources.

## 1.2 Evidence model (every fact carries a tag)

| Tag | Meaning |
|---|---|
| `[verified]` | Checked against a primary source (vendor spec, official docs, or the ISA's own reference manual) during this build; source URL recorded in the chapter. |
| `[secondary]` | Checked against a secondary source (vendor blog, news, wiki, third-party catalog) during this build. |
| `[not-checked]` | Not independently verified in this build; recorded as a gap, never invented. |
| `[proprietary]` | The ISA/encoding is proprietary and no public documentation exists; recorded as a gap. |
| `[no-source]` | No public source available at build time (e.g. vendor NDA docs); recorded as a gap. |

Gaps are **marked, never invented**. Where a fact could not be verified it is written as
`[not-checked]` with the pointer that would settle it, not guessed.

## 1.3 Method

1. Inventory every ISA referenced by the sibling analyses (CPU / GPU / ASIC), including every
   QEMU system target (the QEMU source tree `target/` directory is the authoritative list of
   emulated architectures).
2. For each family: record the QEMU system target (or explicit "no QEMU target"), the
   implementation reference (official ISA manual / catalog), and the version timeline.
3. Build the master component table (component class x family x version) with per-cell
   representative instructions and status tags.
4. Write per-family/version cheat sheets to documentation-supported depth, with version diff
   tables (e.g. CDNA3 vs CDNA5, AVX2 -> AVX-512 -> AVX10 -> APX) and cross-ISA equivalents
   (MFMA vs WMMA vs WGMMA vs TCGen05, SVE vs AVX-512 vs AMX, ...).
5. Cross-link `tensorverify` / `aihw` / `hwaccel` both ways; generate the self-contained report
   per [REPORTING.md](../REPORTING.md); verify with `researchagent-check-html` + parser /
   link / back-link audits.

## 1.4 Family inventory (what is covered)

**CPU families:** x86-64 (Intel + AMD), AArch64 (Arm), RISC-V (RV64GC + V + matrix TGs),
POWER (Power ISA), s390x (z/Architecture), plus the remaining QEMU system-target CPU families
(MIPS, LoongArch, SPARC, AVR32, m68k/ColdFire, OpenRISC, RX, Xtensa, Tricore, HPPA, Alpha,
Microblaze, SH4).

**GPU families:** NVIDIA (PTX / SASS), AMD (GCN / CDNA / RDNA), Intel (Xe / vISA), Apple
(Metal), Qualcomm (Adreno), Arm (Mali), Imagination (PowerVR), Moore Threads (MUSA).

**ASIC / NPU families:** Qualcomm Hexagon (QEMU-targetable), Arm Ethos-U, AMD XDNA / AIE,
Intel NPU, Google TPU, AWS Neuron (Trainium), Huawei Ascend, Habana / Intel Gaudi, Tenstorrent,
Apple ANE, Rockchip RKNPU.

## 1.5 QEMU system targets (the emulable set)

QEMU's `target/` directory (gitlab.com/qemu-project/qemu) contains the emulated architectures.
The **system** targets (full machine emulation, `qemu-system-*`) are:

| QEMU system target | ISA family | Notes |
|---|---|---|
| `qemu-system-i386` / `x86_64` | x86-64 | TCG + KVM/HVF/WHL; AMX/AVX-512 see [x86 chapter](#x86-64-intel--amd-cheat-sheet) |
| `qemu-system-aarch64` | AArch64 (Arm) | TCG supports SVE/SME (see [Arm chapter](#aarch64-arm-cheat-sheet)) |
| `qemu-system-arm` | AArch32 (Arm) | TCG + KVM |
| `qemu-system-riscv64` / `riscv32` | RISC-V | TCG + KVM; OpenSBI; `-cpu` extension props |
| `qemu-system-ppc64` / `ppc` | POWER (Power ISA) | TCG + KVM/HVF; powernv/pseries machines |
| `qemu-system-s390x` | s390x (z/Architecture) | TCG + KVM; vector facility see [s390x chapter](#power--s390x--other-qemu-system-targets) |
| `qemu-system-mips` / `mipsel` / `mips64el` | MIPS | TCG; nanoMIPS support |
| `qemu-system-loongarch{64,32}` | LoongArch | TCG; Loongson |
| `qemu-system-sparc64` / `sparc32` | SPARC (V9) | TCG |
| `qemu-system-avr` | AVR32 | TCG |
| `qemu-system-m68k` | m68k / ColdFire | TCG |
| `qemu-system-or1k` | OpenRISC 1000 | TCG |
| `qemu-system-rx` | Renesas RX | TCG |
| `qemu-system-xtensa{eb,el}` | Xtensa | TCG |
| `qemu-system-tricore` | TriCore (user-mode only per QEMU docs) | TCG |
| `qemu-system-hppa` | PA-RISC (user-mode only) | TCG |
| `qemu-system-alpha` | Alpha (user-mode only) | TCG |
| `qemu-system-microblaze` | Microblaze (user-mode only) | TCG |
| `qemu-system-sh4` | SuperH (user-mode only) | TCG |

`[verified]` against the QEMU source tree `target/` listing and the QEMU docs nav (user-mode-only
targets flagged as such by QEMU). **No QEMU system target exists for any GPU ISA** (NVIDIA SASS,
AMD GPU ISA, Intel vISA, Metal, Adreno, Mali, PowerVR, MUSA) or for the NPU ISA families
(Hexagon HMX, Ethos-U command stream, TPU, Neuron, Ascend, Gaudi, Tenstorrent, ANE, RKNPU) —
QEMU emulates CPUs and some devices, not these instruction sets. Hexagon is the one NPU family
with a QEMU TCG target (see [ASIC chapter](#asic--npu-families-cheat-sheet)).

## 1.6 Implementation references (primary sources)

| Family | Primary reference | Status |
|---|---|---|
| x86-64 | Intel SDMs + AVX-512 / AVX10 / APX specs; AMD APM + PPRs; `instructionsets.com/x86/` catalog | `[verified]` catalog counts |
| AArch64 | Arm ARM (DDI 0487); `instructionsets.com/arm/` catalog; QEMU arm target docs | `[verified]` catalog counts |
| RISC-V | RISC-V unprivileged/privileged specs; matrix TG repos (`riscv/integrated-matrix-extension`, `riscv/riscv-vme`, `riscv/riscv-attached-matrix-extension`; re-verified 2026-12-12); `instructionsets.com/risc-v/` catalog | `[verified]` catalog counts |
| POWER | IBM Power ISA (openpower); `instructionsets.com/powerisa/` catalog | `[verified]` catalog counts |
| s390x | IBM z/Architecture Principles of Operation; IBM vector redbook | `[secondary]` (redbook) |
| NVIDIA GPU | NVIDIA PTX ISA doc (9.5); CUDA docs; SASS = proprietary | PTX `[verified]`; SASS `[proprietary]` |
| AMD GPU | AMD GPU-IR / CDNA / RDNA ISA docs; `instructionsets.com/amdgpu/` catalog; ROCm blogs | `[secondary]` catalog |
| Intel Xe | Intel vISA spec (intel-graphics-compiler `documentation/visa/`) | `[verified]` catalog |
| Apple Metal | Metal Shading Language spec (Apple); ISA = proprietary | `[proprietary]` |
| Adreno / Mali / PowerVR / MUSA | vendor docs / NDA | `[no-source]` / `[not-checked]` |
| Hexagon | Qualcomm HVX/HLX PRMs (80-N2040-61, 80-N3040-23); QEMU hexagon target | `[secondary]` |
| TPU / Neuron / Ascend / Gaudi / Tenstorrent / ANE / RKNPU / Ethos-U / XDNA | vendor papers / docs | mixed; gaps marked per chapter |

<div class="takeaways"><strong>Takeaways — Scope and evidence model</strong>
<ul>
<li>This atlas is a descriptive ISA lookup companion: it inventories CPU, GPU, and ASIC/NPU families and their QEMU targets, while formal semantics stays in tensorverify, hardware mechanisms in aihw, and kernel-dispatch evidence in hwaccel.</li>
<li>Every fact carries an evidence tag — verified, secondary, not-checked, proprietary, or no-source — and unverified items are recorded as gaps with a pointer, never invented.</li>
<li>The method is to build a master component table and per-family cheat sheets with version timelines, version-diff tables, and cross-ISA equivalents, then cross-link the sibling analyses in both directions.</li>
<li>The inventory and implementation-reference tables cover the main CPU families and remaining QEMU CPU targets, the GPU families from NVIDIA to MUSA, and the ASIC/NPU families, noting that no QEMU system target exists for GPU ISAs and Hexagon is the one NPU family with a QEMU TCG target.</li>
</ul></div>
