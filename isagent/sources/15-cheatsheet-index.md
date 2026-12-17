# Instruction cheat-sheet index — instructions linked to the detailed docs

One row per instruction or instruction group: what it is called, its encoding/bit fields
**where the chapter sources document them** (otherwise the detailed docs own that detail — no
encodings are invented here), and links to the detailed documentation. Chapter references point
at the per-family cheat sheets in this atlas.

## x86-64 (Ch. 3)

| Instruction / group | Bit fields / encoding (where documented) | Detailed docs | Cheat-sheet chapter |
|---|---|---|---|
| `MOVAPS` / `MOVAPD` / `MOVDQA` vector moves | — see detailed docs (VEX/EVEX forms) | [instructionsets.com/x86](https://instructionsets.com/x86/) | Ch. 3 |
| `TILELOADD` / `TILESTORED` (AMX tile load/store) | Tile rows/bytes from the tile config loaded by `LDTILECFG` (XTILECFG state) | [instructionsets.com/x86](https://instructionsets.com/x86/) · [Intel AMX note](../tensorverify/notes/intel-amx.html) | Ch. 3 |
| `LDTILECFG` / `STTILECFG` (AMX tile config) | Loads/stores the XTILECFG tile-configuration state (XSAVE component XTILEDATA) | [instructionsets.com/x86](https://instructionsets.com/x86/) · [Intel AMX note](../tensorverify/notes/intel-amx.html) | Ch. 3 |
| `TDPBSSD` (AMX int8 matrix multiply) | — see detailed docs | [instructionsets.com/x86](https://instructionsets.com/x86/) · [Intel AMX note](../tensorverify/notes/intel-amx.html) | Ch. 3 |
| `TDPBF16PS` (AMX bf16 matrix multiply) | — see detailed docs | [instructionsets.com/x86](https://instructionsets.com/x86/) · [Intel AMX note](../tensorverify/notes/intel-amx.html) | Ch. 3 |
| `VDPBUSD` / `VDPBSSD` (VNNI dot product) | — see detailed docs | [instructionsets.com/x86](https://instructionsets.com/x86/) | Ch. 3 |
| `CMPXCHG16B` (atomic compare-exchange) | — see detailed docs | [instructionsets.com/x86](https://instructionsets.com/x86/) | Ch. 3 |
| `MFENCE` / `LFENCE` / `SFENCE` (fences) | — see detailed docs | [instructionsets.com/x86](https://instructionsets.com/x86/) | Ch. 3 |
| `XSAVE` / `XGETBV` (state save / XCR0 read) | XSAVE components incl. AVX mask/YMM/ZMM and AMX XTILECFG/XTILEDATA | [instructionsets.com/x86](https://instructionsets.com/x86/) | Ch. 3 |
| APX encoding (future) | REX2 prefix; doubles GPRs 16 to 32 (r0-r31); EVEX-encoded `[not-checked]` | [instructionsets.com/x86](https://instructionsets.com/x86/) | Ch. 3 |

## AArch64 / Arm (Ch. 4)

| Instruction / group | Bit fields / encoding (where documented) | Detailed docs | Cheat-sheet chapter |
|---|---|---|---|
| `FMOPA` / `FMOPS` / `UMOPA` (SME outer-product MMA) | ZA tile operand shapes — see detailed docs | [instructionsets.com/arm](https://instructionsets.com/arm/) · [Arm SME note](../tensorverify/notes/arm-sme.html) | Ch. 4 |
| `SMMLA` / `USDOT` (I8MM int8 matmul) | — see detailed docs | [instructionsets.com/arm](https://instructionsets.com/arm/) | Ch. 4 |
| `LD1` / `ST1` (NEON/SVE load/store single structure) | — see detailed docs | [instructionsets.com/arm](https://instructionsets.com/arm/) | Ch. 4 |
| `CAS` / `CASP` / `SWP` / `LDADD` (LSE atomics) | — see detailed docs | [instructionsets.com/arm](https://instructionsets.com/arm/) | Ch. 4 |

## RISC-V (Ch. 5)

| Instruction / group | Bit fields / encoding (where documented) | Detailed docs | Cheat-sheet chapter |
|---|---|---|---|
| `LR` / `SC` (load-reserved/store-conditional) | — see detailed docs | [instructionsets.com/risc-v](https://instructionsets.com/risc-v/) | Ch. 5 |
| `AMOADD` / `AMOSWAP` (atomics) | — see detailed docs | [instructionsets.com/risc-v](https://instructionsets.com/risc-v/) | Ch. 5 |
| Zba / Zbb integer extensions | — see detailed docs | [instructionsets.com/risc-v](https://instructionsets.com/risc-v/) | Ch. 5 |
| `cfzero.eqz` (Zicond conditional zero) | — see detailed docs | [instructionsets.com/risc-v](https://instructionsets.com/risc-v/) | Ch. 5 |
| Matrix TGs IME / VME / AME | Encodings `[not-checked]` — task groups not ratified, no stable ISA | [instructionsets.com/risc-v](https://instructionsets.com/risc-v/) · [RISC-V formal note](../tensorverify/notes/riscv-formal.html) | Ch. 5 |

## POWER / s390x (Ch. 6)

| Instruction / group | Bit fields / encoding (where documented) | Detailed docs | Cheat-sheet chapter |
|---|---|---|---|
| `lwarx` / `stwcx` (load/store conditional) | — see detailed docs | [instructionsets.com/powerisa](https://instructionsets.com/powerisa/) | Ch. 6 |
| `lxvd2x` / `stxvd2x` (VSX load/store) | — see detailed docs | [instructionsets.com/powerisa](https://instructionsets.com/powerisa/) | Ch. 6 |
| `xvf32ger` / `xvf16ger2` (MMA outer product) | — see detailed docs | [instructionsets.com/powerisa](https://instructionsets.com/powerisa/) | Ch. 6 |
| `dcbt` / `dcbf` (cache hint/block ops) | — see detailed docs | [instructionsets.com/powerisa](https://instructionsets.com/powerisa/) | Ch. 6 |

## NVIDIA PTX (Ch. 7)

| Instruction / group | Bit fields / encoding (where documented) | Detailed docs | Cheat-sheet chapter |
|---|---|---|---|
| `mma.sync` (warp matrix multiply-accumulate) | Shape/semantics qualifiers — see detailed docs | [instructionsets.com/ptx/categories](https://instructionsets.com/ptx/categories/) | Ch. 7 |
| `wgmma` (warpgroup matrix multiply-accumulate) | — see detailed docs | [instructionsets.com/ptx/categories](https://instructionsets.com/ptx/categories/) | Ch. 7 |
| `tcgen05` (5th-gen TensorCore ops) | — see detailed docs | [instructionsets.com/ptx/categories](https://instructionsets.com/ptx/categories/) | Ch. 7 |
| `cp.async` (incl. bulk async-copy/TMA forms) | — see detailed docs | [instructionsets.com/ptx/categories](https://instructionsets.com/ptx/categories/) | Ch. 7 |
| `mbarrier` / `bar.sync` (barriers) | — see detailed docs | [instructionsets.com/ptx/categories](https://instructionsets.com/ptx/categories/) | Ch. 7 |
| `elect.sync` (elect one lane) | — see detailed docs | [instructionsets.com/ptx/categories](https://instructionsets.com/ptx/categories/) | Ch. 7 |

## AMD GPU (Ch. 8)

| Instruction / group | Bit fields / encoding (where documented) | Detailed docs | Cheat-sheet chapter |
|---|---|---|---|
| `V_MFMA` (CDNA matrix fused multiply-add) | Shape/datatype fields per CDNA3 vs CDNA5 diff (Ch. 8.2) | [instructionsets.com/amdgpu](https://instructionsets.com/amdgpu/) · [CDNA5 note](../tensorverify/notes/cdna5-isa.html) · [CDNA3 note](../tensorverify/notes/mi300x-cdna3-isa.html) | Ch. 8 |
| `V_WMMA` (CDNA5/RDNA wave matrix multiply-accumulate) | Renamed from `V_MFMA` shapes in CDNA5 (Ch. 8.2) | [instructionsets.com/amdgpu](https://instructionsets.com/amdgpu/) · [CDNA5 note](../tensorverify/notes/cdna5-isa.html) | Ch. 8 |
| `V_DOT2` / `V_DOT4` / `V_DOT8` (dot products) | Dtype-pair fields per Ch. 8.2 diff table | [instructionsets.com/amdgpu/categories](https://instructionsets.com/amdgpu/categories/) | Ch. 8 |
| `TENSOR_LOAD_TO_LDS` (CDNA5 Tensor Data Mover) | Up to 5-D tensor descriptors; D# descriptor SGPR sets (2 or 4); LDS padding | [instructionsets.com/amdgpu](https://instructionsets.com/amdgpu/) · [CDNA5 note](../tensorverify/notes/cdna5-isa.html) | Ch. 8 |
| `GLOBAL_LOAD_MONITOR` (MWAIT family) | Width forms `B32`/`B64`/`B128` (Ch. 8.2) | [instructionsets.com/amdgpu](https://instructionsets.com/amdgpu/) · [CDNA5 note](../tensorverify/notes/cdna5-isa.html) | Ch. 8 |
| `gfx908` / `gfx90a` / `gfx950` / `gfx1030` / `gfx1100` / `gfx1101` / `gfx1102` / `gfx1103` / `gfx1151` / `gfx1200` / `gfx1201` targets | Target-name mapping (see Ch. 8.1 detail paragraphs) | [ROCm GPU specifications](https://rocm.docs.amd.com/en/latest/reference/gpu-specs.html) | Ch. 8 |

## Intel GPU / Apple / mobile (Ch. 9)

| Instruction / group | Bit fields / encoding (where documented) | Detailed docs | Cheat-sheet chapter |
|---|---|---|---|
| `DPAS` / `DPASW` (Xe dot-product accumulate) | — see detailed docs | [Intel vISA note](../tensorverify/notes/intel-visa.html) | Ch. 9 |
| `LSC` load/store cache ops (Xe) | — see detailed docs | [Intel vISA note](../tensorverify/notes/intel-visa.html) | Ch. 9 |

## ASIC / NPU (Ch. 10)

| Instruction / group | Bit fields / encoding (where documented) | Detailed docs | Cheat-sheet chapter |
|---|---|---|---|
| `LoadStationary` / `MultiplyMoving` (Neuron TensorE) | Proprietary encoding — no public bit-level docs `[proprietary]` | [Trainium note](../tensorverify/notes/trainium-arch.html) | Ch. 10 |
| `MXU` systolic array ops (TPU) | Proprietary — systolic dataflow as documented in Ch. 10 `[not-checked]` | — (proprietary; see Ch. 10) | Ch. 10 |
| `HMX` (Hexagon matrix extension) | Not implemented in QEMU (Ch. 10) — no public bit-level docs `[not-checked]` | — (see Ch. 10) | Ch. 10 |

<div class="takeaways"><strong>Takeaways — Instruction cheat-sheet index</strong>
<ul>
<li>The index lists one row per instruction or instruction group across the x86, Arm, RISC-V, POWER/s390x, NVIDIA PTX, AMD GPU, Intel/Apple/mobile, and ASIC/NPU chapters, linking each row to its detailed documentation and cheat-sheet chapter.</li>
<li>Encoding and bit-field detail is shown only where the chapter sources actually document it; otherwise the detailed docs own that detail and no encodings are invented here.</li>
<li>Where encodings are genuinely undocumented the rows say so explicitly — for example the unratified RISC-V matrix task groups, the future APX encoding marked not-checked, and the proprietary or not-QEMU-implemented NPU matrix operations.</li>
<li>Rows that do carry documented fields point at the chapter diff tables that define them, such as AMD CDNA3-versus-CDNA5 shape and datatype fields, tensor-descriptor forms, and memory-monitor width forms.</li>
</ul></div>
