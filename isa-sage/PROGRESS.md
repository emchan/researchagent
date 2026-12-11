# isa-sage — progress log

Running checkpoint for the ISA deep-dive task defined in `README.md`. Task defined
2026-12-11 on user request ("ISA Sage", folder `isa-sage`): master table of ISA
components plus per-instruction cheat sheets for the ISAs referenced by `tensorverify/`,
across CPU/GPU/ASIC, version through time, with cross-ISA equivalents.

## Deliverable status

| Deliverable | Status | Evidence |
|---|---|---|
| `isa-sage/README.md` (task definition) | done | Created 2026-12-11; cross-links to tensorverify (canonical correctness), aihw, hwaccel |
| Master ISA component table (compute/data/sync/vector/matrix/memory × family/version) | ☐ TODO | Not started; spec in README step 2 |
| Per-family/version cheat sheets (every instruction) | ☐ TODO | Not started; spec in README step 3 |
| Cross-ISA equivalents (MFMA vs WMMA vs WGMMA, …) | ☐ TODO | Not started; spec in README step 4 |
| `isa-sage-{MODELNAME}-{DATE}.html` (+ `index.html` copy) | ☐ TODO | No report yet; no `index.html` in this folder until the first report is generated |

## Scope notes

- Source ISA list starts from tensorverify's ISA References and its step 9 (`isa.db`)
  platform coverage (CPU: x86-64/AMX, AArch64/SME, RISC-V; GPU: NVIDIA PTX/SASS, AMD
  GCN/RDNA/CDNA, Intel Xe, Apple, Qualcomm, Arm, Imagination, Moore Threads; ASIC/NPU:
  Hexagon, Ethos-U, XDNA, Intel NPU, TPU, Trainium, Ascend, Gaudi, Tenstorrent, ANE, RKNPU).
- `isa.db` (tensorverify step 9, machine-readable) is the structured companion; these
  cheat sheets are the human-readable atlas. Consume `isa.db` when it exists; do not
  block on it.
- Reciprocal links added from tensorverify ISA References + cross-reference list and
  from the root README Projects table / Cross-project map (2026-12-11).

## 2026-12-11 — QEMU system-target coverage added to the inventory

Per user request, README step 1 now requires every inventoried ISA to record its QEMU
system-emulator target + implementation reference (per-target docs, `target/<arch>`
source, CPU-feature flags and emulation limits), below the official ISA spec in the
source hierarchy. Coverage checked against the QEMU master targets list (15 system
targets: Arm, AVR, LoongArch, ColdFire, MIPS, OpenRISC, PowerPC, RISC-V, RX, s390x,
Sparc32, Sparc64, x86, Xtensa, Hexagon): previously missing from the inventory were
POWER, s390x, MIPS/nanoMIPS, SPARC32/64, LoongArch, AVR, ColdFire/m68k, OpenRISC,
RX and Xtensa — all now inventoried (full cheat sheets for AI-relevant targets;
catalog-level for legacy/embedded). GPU/ASIC families mostly have no QEMU system
target and are recorded as such. Cross-link added in tensorverify step 9 sources.
