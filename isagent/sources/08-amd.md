# AMD GPU (GCN / CDNA / RDNA) cheat sheet

> **No QEMU system target.** QEMU does not emulate AMD GPU ISAs. Implementation reference: AMD
> Instinct CDNA ISA guides (CDNA3 / CDNA5), ROCm / AMD GPU-IR docs, `instructionsets.com/amdgpu/`.
> Cross-links: tensorverify [`notes/mi300x-cdna3-isa.html`](../tensorverify/notes/mi300x-cdna3-isa.html), [`notes/cdna5-isa.html`](../tensorverify/notes/cdna5-isa.html).

## 8.1 Architecture generations

| Generation | Products | Matrix ISA | Wave | Notes |
|---|---|---|---|---|
| GCN (gfx9, Vega/Fiji) | R9 Fury / Vega / MI25 / MI50/60/100 | v_mfma_* (4x4x4 / 16x16x16) | wave64 | first MFMA (gfx900) |
| CDNA (MI100/MI200/MI300) | MI100 / MI250 / MI300X | **V_MFMA_*** | wave64 | matrix fused-multiply-add; 2:4 sparse (§7.4) |
| CDNA5 (MI350/MI450-class) | MI350 / MI355 / MI400 | **V_WMMA_*** | wave32 (doc mentions wave64 but device supports only wave32) | block-scaled F4/F6/F8; TDM; clusters; MWAIT |
| RDNA (gfx10/11/12) | RX 6000/7000/9000 | WMMA (wave32) | wave32 | RDNA3/4 add WMMA 16x16x16 |
| RDNA3 iGPU (`gfx1103`) | Phoenix / Hawk Point integrated (Radeon 780M/760M/740M) | WMMA (wave32) | wave32 | `gfx1103` is the RDNA3 integrated-GPU target: 12/8/4 CU for 780M/760M/740M [verified]; historically run via `HSA_OVERRIDE_GFX_VERSION` mapping to `gfx1102`, official ROCm support reported from ROCm 7.13 TP `[secondary]` |

**`gfx1103` in detail.** The `gfx1103` target name users meet in ROCm tooling is AMD's RDNA3
integrated GPU in Phoenix/Hawk Point APUs (Radeon 780M/760M/740M iGPUs), listed under RDNA3 in
the ROCm GPU specifications table (12/8/4 compute units respectively) [verified]
(<https://rocm.docs.amd.com/en/latest/reference/gpu-specs.html>). Before official support,
`gfx1103` parts were commonly run by overriding the reported GFX version to the discrete
RDNA3 part `gfx1102` via `HSA_OVERRIDE_GFX_VERSION` [secondary]; official support is reported
from ROCm 7.13 TP — check the current ROCm support matrix before targeting it [check]. The neighbouring discrete targets follow the same naming scheme —
`gfx1100`/`gfx1101`/`gfx1102` (RDNA3 discrete parts) and `gfx1200`/`gfx1201` (RDNA4), with
`gfx1030` (RDNA2), `gfx908` (CDNA), and `gfx90a` (CDNA2) on the older branches [secondary]
(same ROCm GPU specifications table; verify each target name against the current ROCm support
matrix). The next integrated step is `gfx1151` — the Radeon 8060S in Strix Halo (Ryzen AI
Max+ class APUs): RDNA 3.5, 40 CUs [verified] (same ROCm GPU specifications table), up to
2.9 GHz with shared LPDDR5x-8000 on a 256-bit interface (up to 128 GB unified memory,
BIOS-allocated GPU carveout) [secondary].

## 8.2 CDNA3 (MI300X) vs CDNA5 (MI450-class) — version diff table `[verified]`

Sources: tensorverify [`notes/mi300x-cdna3-isa.html`](../tensorverify/notes/mi300x-cdna3-isa.html) (CDNA3, 561-page PDF, 2025-08-05) and
[`notes/cdna5-isa.html`](../tensorverify/notes/cdna5-isa.html) (CDNA5, 832-page PDF, 2026-07-27). Verified facts:

| Feature | CDNA3 (MI300X) | CDNA5 (MI450-class) | Delta |
|---|---|---|---|
| Matrix mnemonic naming | `V_MFMA_*` (zero "WMMA" strings in the CDNA3 PDF) | `V_WMMA_*` | **rename MFMA -> WMMA** |
| Wave width | wave64 | wave32 (device supports only wave32) | **wave64 -> wave32** |
| MFMA/WMMA shapes | 4x4x4 / 16x16x{4,8,16,32} / 32x32x{1,2,4,8,16} | 16x16x{4,32,64,128} / 32x16x128 | shape space changed |
| FP8/BF8 inputs | V_MFMA_F32_16X16X32_FP8_FP8, _BF8_BF8, _BF8_FP8, _FP8_BF8, _FP8_FP8; 32x32x16 variants | V_WMMA_F32_16X16X64_FP8_FP8, K=128 variants | K widened (32->64/128) |
| Block-scaled F4/F6/F8 | (none) | V_WMMA_SCALE16_F32_16X16X128_F8F6F4, V_WMMA_SCALE_F32_16X16X128_F8F6F4, V_WMMA_SCALE16_F32_32X16X128_F4, V_WMMA_SCALE_F32_32X16X128_F4; scales E8M0/E5M3/E4M3 | **new (CDNA5)** |
| Sparse (2:4) | 2:4 sparsity (§7.4) | V_SWMMAC_* sparse WMMA | present in both |
| Tensor Data Mover | (none) | TDM: TENSOR_LOAD_TO_LDS / TENSOR_STORE_FROM_LDS, up to 5-D tensors, TENSORcnt / S_WAIT_TENSORCNT, D# descriptors (2 or 4 SGPR sets), LDS padding | **new (CDNA5)** |
| Workgroup clusters | (none; device sync via GWS semaphores) | cluster barriers (IDs -3 user / -4 trap), cluster CWSR protocol (§5.6.6.1) | **new (CDNA5)** |
| MWAIT | (none) | GLOBAL_LOAD_MONITOR_{B32,B64,B128}, FLAT_LOAD_MONITOR_*, S_MONITOR_SLEEP (L2 "M" tag, wake-all) | **new (CDNA5)** |
| Named barriers | workgroup barrier signal/wait | named barriers 0-16 (S_BARRIER_INIT/JOIN/LEAVE) + cluster barriers | expanded |
| Dot products | V_DOT2 (F32_F16/I32_I16/U32_U16 + complex), V_DOT4 (I32_I8/U32_U8), V_DOT8 (I32_I4/U32_I4) | V_DOT4 (IU8/U8), V_DOT8 (IU4/U4) | V_DOT2 not listed for CDNA5 in the note |
| Memory scope | memory scope / temporal control fields on buffer instrs (§9.1.10); relaxed consistency w/ ack ordering | ISA SCOPE 4 levels: 0=WGP, 1=SE, 2=DEV, 3=SYS; acquire=INV, release=WB | scope model formalised |
| Atomics | BUFFER_ATOMIC_*, FLAT_ATOMIC_*, GLOBAL_ATOMIC_*, scalar atomics, LDS atomics, PK_ADD_F16 | same families + BUFFER_ATOMIC_COND_SUB_U32 / _SUB_CLAMP_U32, PK_ADD_F16/BF16 | CDNA5 adds conditional/clamped |
| Doc extent | 561 PDF pages (2025-08-05) | 832 PDF pages (2026-07-27) | +271 pages |

## 8.3 AMDGPU instruction catalog (instructionsets.com) `[verified]`

From `instructionsets.com/amdgpu/categories/` (19 categories):

| Category | Forms |
|---|---|
| Vector Arithmetic | 597 |
| Comparison | 316 |
| Vector Packed Arithmetic | 279 |
| Scalar Arithmetic | 239 |
| LDS / Data Share | 233 |
| Buffer Memory | 182 |
| Image / Texture Memory | 142 |
| Flat Memory | 128 |
| Scalar Memory | 110 |
| Vector/Global Memory | 101 |
| Branch & Control | 67 |
| Scratch Memory | 29 |
| Vector Interpolation | 6 |
| LDS Direct / Parameter Fetch | 4 |
| Lane Operations | 3 |
| Atomics | 2 |
| Barriers | 1 |
| Export | 2 |
| Matrix Core Operations | 1 |

> "Matrix Core Operations" is listed as 1 category (the MFMA/WMMA family); the per-instruction
> MFMA/WMMA mnemonics are documented in the AMD ISA PDFs (see 8.2), not as separate catalog rows.

## 8.4 MFMA vs WMMA vs NVIDIA MMA vs Arm SME (cross-ISA)

| Component | AMD CDNA3 MFMA | AMD CDNA5 WMMA | NVIDIA mma/wgmma | Arm SME | Intel AMX |
|---|---|---|---|---|---|
| f32 accum, f16/bf16 in | V_MFMA_F32_16X16X16_F16 / _BF16 | V_WMMA_F32_16X16X32_F16 / _BF16 | mma.sync m16n8k16 f16 | SME FMOPA | AMX TDPBF16PS |
| fp8 | V_MFMA_F32_16X16X32_FP8_FP8 | V_WMMA_F32_16X16X64_FP8_FP8 | mma.sync (fp8)? | (none) | (none) |
| block-scaled F4/F6/F8 | (none) | V_WMMA_SCALE*_F8F6F4 | (none) | (none) | (none) |
| int8 | V_MFMA_I32_16X16X32_I8 | V_WMMA_I32_16X16X64_IU8 | mma.sync s8 | SME UMOPA | AMX TDPBSSD |
| sparse 2:4 | §7.4 | V_SWMMAC_* | (wmma sparse?) | (none) | (none) |
| accumulator layout | VGPR (lane-mapped, §7.1.4) | VGPR (VOP3P) | registers / tensor memory | ZA tile | tile regs |

## 8.5 Cross-links

- tensorverify: [`notes/mi300x-cdna3-isa.html`](../tensorverify/notes/mi300x-cdna3-isa.html), [`notes/cdna5-isa.html`](../tensorverify/notes/cdna5-isa.html), [`notes/intel-amx.html`](../tensorverify/notes/intel-amx.html),
  [`notes/arm-sme.html`](../tensorverify/notes/arm-sme.html), [`notes/trainium-arch.html`](../tensorverify/notes/trainium-arch.html).
- hwaccel: ROCm/HIP kernel dispatch -> [`../hwaccel/README.md`](../hwaccel/index.html).
- aihw: AMD memory hierarchy / coherence -> [`../aihw/`](../aihw/index.html).

## 8.6 RDNA 3 MES firmware architecture doc (GPUOpen, 2024) `[verified]`

AMD published the *Micro Engine Scheduler Specification* via GPUOpen in May 2024 (release
announced 2024-05-09; the document itself is internally dated April 2024) — a 54-page PDF
describing the RDNA 3 scheduling architecture: the Micro Engine Scheduler (MES) firmware
and the hardware Queue Manager components that participate in scheduling graphics and
compute work on RDNA 3 GPUs. AMD states the document introduces the overall scheduling
architecture and is *not* meant to serve as a programming guide `[verified]`
(<https://gpuopen.com/download/micro_engine_scheduler.pdf>; indexed at
<https://gpuopen.com/amd-gpu-architecture-programming-documentation/>).

Key points `[verified]` (from the PDF):

- **Two-level scheduling.** The GPU frontend has three micro-processors for scheduling,
  compute, and gfx firmware. Scheduler firmware maps application queues onto the hardware
  queues attached to the GFX/compute pipes; the Queue Manager hardware then selects a ready
  hardware queue (a "connected queue") to run on the shader complex. Firmware influences
  Queue Manager selection via knobs such as hardware-queue priority and quantum.
- **Scheduler firmware components.** Scheduler APIs (driver -> MES queue ring commands),
  scheduler context (HQD / VMID / GDS / process / gang state), API processor, core
  scheduler, and an interrupt handler for message, queue-manager, timer, and software
  interrupts.
- **Scheduling algorithm.** Round-robin over 12 queue lists (queue type x priority level),
  with four priority levels — Real-time, Focus, Normal, Low — mirroring the Microsoft GPU
  scheduling specification. Prioritization knobs include mid-command-buffer preemption,
  wave limiting, pipe priority, dispatch tunneling, queue quantum, and compute-unit
  reservation.
- **MES API surface (pp. 16-46).** Catalogued driver-to-firmware operations include
  `MES_SCH_API_ADD_QUEUE` / `REMOVE_QUEUE`, `SUSPEND` / `RESUME`, `PERFORM_YIELD`,
  `SET_SCHEDULING_CONFIG`, gang-priority and scheduling-config APIs, scheduler-status
  queries, and misc register/memory/debug operations (`WRITE_REG`, `READ_REG`, ...).

Boundary note: MES is a firmware/hardware scheduling interface, not an instruction ISA;
it is recorded here as an execution-model companion to the RDNA 3 ISA guides (canonical
catalog entry in `aihw/`). The release was reported at the time as AMD making the
documentation public (without NDA) while the MES firmware source itself remained under
internal legal review `[secondary]`
(<https://www.phoronix.com/news/AMD-MES-Firmware-Docs>, 2024-05-09).

<!-- BEGIN:encoding-bitfields (generated by helpers/gen_encoding_sources.py — do not edit by hand) -->
## Encoding & bitfields — objdump/LLVM primary sources

<p>Generated section. Pinned refs: GNU Binutils <code>binutils-2_47</code> (commit <code>6ce87bbc521c</code>), LLVM <code>llvmorg-23.1.8</code> (commit <code>8bd1f7f0e771</code>), QEMU master @ 2026-12-17; all URLs probed HTTP 200 on 2026-12-17. Full per-file link matrix and gap ledger: <a href='#ch16'>ch. 16</a>.</p>

### AMD GPU (GCN / RDNA / CDNA)

<table>
<thead><tr><th>Field</th><th>Bits</th><th>Meaning</th><th>Source (file + symbol/line)</th></tr></thead>
<tbody>
<tr><td>Enc32 / Enc64</td><td><code>32-bit and 64-bit instruction words</code></td><td>AMDGPU uses Enc32 (SI/CI/VI...) and Enc64 (GFX9+) encoding classes; the opcode field position varies by encoding class and instruction category (SOP1/SOP2/SOPC/VOP1/VOP3/...)</td><td>llvm/lib/Target/AMDGPU/SIInstrFormats.td:295-300 Enc32/Enc64 [verified]; per-category opcode fields in the VOP*/SOP*/BUF/DS/FLAT/MIMG .td files [verified present]</td></tr>
<tr><td>Vendor machine-readable ISA</td><td><code>AMD GPU-Open ISA XML</code></td><td>AMD publishes machine-readable instruction/encoding XML for CDNA/RDNA — the authoritative encoding reference</td><td>https://gpuopen.com/machine-readable-isa/ [verified HTTP 200 on 2026-12-17]; also cited by tensorverify README</td></tr>
</tbody>
</table>

<p><strong>GNU vs LLVM:</strong> LLVM AMDGPU is the primary open-source encoder/decoder; AMD's GPU-Open ISA XML is the vendor reference. GNU Binutils has no AMD GPU target.</p>
<!-- END:encoding-bitfields -->

<div class="takeaways"><strong>Takeaways — AMD GPU (GCN / CDNA / RDNA)</strong>
<ul>
<li>The generations table traces AMD GPU architecture from GCN through CDNA and RDNA to CDNA5-class parts, including the shift from MFMA on wave64 to WMMA on wave32 and the naming of the RDNA3 integrated gfx1103 target.</li>
<li>The CDNA3-versus-CDNA5 diff table and the verified instructionsets.com catalog together show how matrix shapes, data types, sparse support, and block-scaled formats evolved between generations.</li>
<li>The cross-ISA table contrasts AMD MFMA and WMMA accumulator layouts and supported precisions with NVIDIA MMA, Arm SME, and Intel AMX, including CDNA5-only block-scaled and sparse forms.</li>
<li>The RDNA 3 MES section documents a two-level scheduling design — scheduler firmware mapping application queues to hardware queues, with queue-manager selection — and catalogues its driver-to-firmware API surface, while noting MES is a scheduling interface rather than an instruction ISA.</li>
</ul></div>
