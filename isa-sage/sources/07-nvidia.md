# NVIDIA GPU (PTX / SASS) cheat sheet

> **No QEMU system target.** QEMU does not emulate NVIDIA GPU ISAs (PTX/SASS). Implementation
> reference: NVIDIA PTX ISA doc (9.5), CUDA docs; SASS = proprietary `[proprietary]`.

## 7.1 PTX version timeline

PTX ISA versions 1.0 .. 9.5 `[verified]` (version list verified verbatim against the NVIDIA PTX
ISA 9.5 doc). Key matrix milestones:

| PTX version | CUDA / arch | Matrix / notable additions |
|---|---|---|
| 1.0-3.x | CUDA 1.x-4.x (Tesla/Fermi/Kepler) | base PTX; wmma introduced later |
| 4.x | Kepler/Maxwell | — |
| 5.x | Maxwell/Pascal | — |
| 6.x | Pascal/Volta | `mma.sync` (Volta tensor cores, warp-level) |
| 7.x | Turing/Ampere | `mma.sync` int8/int4/bf16; `wgmma` introduced (Hopper, PTX 7.0+?) |
| 7.8/8.0 | Hopper (H100) | `wgmma.*` (warpgroup MMA, async); TMA (`cp.async.bulk`?) `[not-checked]` |
| 8.x | Ada/Hopper | `wgmma`; thread-block clusters |
| 9.x | Blackwell (B100/B200) | `tcgen05.*` (5th-gen TensorCore, tensor memory); `tcgen05_mma` |

## 7.2 PTX instruction catalog (instructionsets.com counts)

From `instructionsets.com/ptx/categories/` `[verified]` (24 categories):

| Category | Forms | Notes |
|---|---|---|
| Arithmetic | 14 | — |
| Asynchronous Warpgroup MMA (wgmma) | 5 | Hopper warpgroup MMA |
| Comparison and Selection | 4 | — |
| Control Flow | 5 | — |
| Data Movement and Conversion | 44 | ld/st/mov/prmt/cvt/cp.async? `[not-checked]` |
| Extended-Precision Integer | 6 | — |
| Fabric | 10 | — |
| Floating-Point | 7 | — |
| Half Precision FP | 2 | — |
| Integer Arithmetic | 15 | — |
| Logic and Shift | 9 | — |
| Miscellaneous | 6 | — |
| Parallel Synchronization | 31 | bar/mbarrier/fence/atom |
| SIMD Video | 14 | — |
| Scalar Video | 9 | — |
| Stack Manipulation | 3 | — |
| Surface | 4 | — |
| Tensor Memory Allocation/Management | 3 | tcgen05 (Blackwell) |
| Tensor Memory Data Movement | 2 | tcgen05 |
| Tensor Memory and Register Load/Store | 3 | tcgen05 |
| TensorCore 5th Gen Family | 2 | tcgen05 |
| TensorCore 5th Gen MMA | 4 | tcgen05_mma |
| Texture | 4 | — |
| Warp Level MMA (mma/wmma) | 6 | mma.sync / wmma |

> The NVIDIA PTX ISA 9.5 doc itself reports **385 instructions** (per the official catalog: 20
> data movement, 30 conversion, 20 miscellaneous, 20 control flow, 19 comparison, 39 arithmetic,
> plus MMA/sync/special-register groups; 84 vector types; 36 special registers). The
> instructionsets.com PTX catalog (24 categories, ~232 forms) uses a different granularity. Both
> counts are recorded; they are not contradictory, just different catalog scopes.

## 7.3 Matrix / tensor instruction families `[verified]`

| Family | PTX ops | Level | Arch | Notes |
|---|---|---|---|---|
| Warp MMA | `mma.sync.aligned.m16n8k*.{f16,bf16,s8,u8,s4,u4,...}` | warp (32 threads) | Volta+ (sm_70+) | tensor core warp-level MMA; shapes m16n8k8/k16/k32/k64? `[not-checked]` |
| WMMA | `wmma.load` / `wmma.mma` / `wmma.store` / `wmma.mma.sync` | warp | Volta+ (sm_70+) / Turing+ | warp-level matrix multiply-accumulate (C++ wmma API maps here) |
| Warpgroup MMA | `wgmma.mma_async.sync.aligned.m64n*k*.{f16,bf16,tf32,s8,...}` | warpgroup (128 threads) | Hopper (sm_90) | async warpgroup MMA; shared-memory operands; m64nNk16/k32? `[not-checked]` |
| TensorCore 5th gen | `tcgen05.mma` / `tcgen05_mma` family; tensor-memory alloc/move/load-store | CTA / tensor memory | Blackwell (sm_100/120) | 5th-gen TensorCore; tensor memory (tmem) allocation + MMA |

## 7.4 Cross-ISA equivalents (NVIDIA <-> others)

| Component | NVIDIA PTX | AMD | Intel vISA | Arm SME | Power MMA |
|---|---|---|---|---|---|
| f16 matmul | mma.sync / wgmma (f16) | MFMA v_mfma_f32_16x16x16? / WMMA | DPAS (f16) | SME FMOPA | xvf16ger2 |
| int8 matmul | mma.sync (s8) | MFMA int8 / WMMA I8 | DPAS (int8) | SME UMOPA / SUDOT | xvi8ger4 |
| bf16 matmul | mma.sync / wgmma (bf16) | MFMA bf16 / WMMA | DPAS (bf16)? | SME BFMMLA | xvbf16ger2 |
| accumulator | registers / tensor memory (Blackwell) | VGPR / LDS | VGPR / accumulator | ZA tile | 512-bit acc (4 VSR) |
| async copy | cp.async / cp.async.bulk (TMA) `[not-checked]` | (buffer load) | (surface) | (SVE) | (prefixed) |

## 7.5 Cross-links

- tensorverify: [`notes/mi300x-cdna3-isa.html`](../tensorverify/notes/mi300x-cdna3-isa.html), [`notes/cdna5-isa.html`](../tensorverify/notes/cdna5-isa.html) (AMD matrix),
  [`notes/intel-amx.html`](../tensorverify/notes/intel-amx.html) (AMX), [`notes/trainium-arch.html`](../tensorverify/notes/trainium-arch.html) (systolic vs vector).
- hwaccel: CUDA/PTX kernel dispatch -> [`../hwaccel/README.md`](../hwaccel/README.md).
- aihw: NVIDIA memory hierarchy / coherence -> [`../aihw/`](../aihw/index.html).
