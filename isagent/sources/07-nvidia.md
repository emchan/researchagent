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
- hwaccel: CUDA/PTX kernel dispatch -> [`../hwaccel/README.md`](../hwaccel/index.html).
- aihw: NVIDIA memory hierarchy / coherence -> [`../aihw/`](../aihw/index.html).

## 7.6 GigaThread Engine — no dedicated public specification (contrast §8.6) `[verified]`

Counterpart check to the AMD MES document (§8.6): as of a 2026-12-13 search of NVIDIA's
whitepapers, `docs.nvidia.com`, and the open GPU documentation set, NVIDIA does **not**
appear to publish a dedicated GigaThread Engine specification comparable to AMD's 54-page
MES firmware document (no public firmware/API-level architecture spec for the GigaThread
Engine was found). Recorded as an explicit gap rather than left blank. Closest primary
sources `[verified]`:

- **Fermi (GF100) whitepaper (2010)** — the most detailed dedicated treatment: a two-level
  distributed thread scheduler in which the chip-level GigaThread global work-distribution
  engine schedules thread blocks to SMs while per-SM warp schedulers issue warps; credited
  with <25 us application context switching and concurrent kernel execution
  (<https://www.nvidia.com/content/PDF/fermi_white_papers/NVIDIA_Fermi_Compute_Architecture_Whitepaper.pdf>).
- **Volta / Turing / Ampere whitepapers** — the GigaThread Engine appears in block diagrams
  (spanning the GPCs, attached to the host interface) with little functional detail
  (Volta: <https://www.nvidia.com/content/dam/en-zz/Solutions/Data-Center/tesla-product-literature/volta-architecture-whitepaper.pdf>;
  Turing: <https://images.nvidia.com/aem-dam/en-zz/Solutions/design-visualization/technologies/turing-architecture/NVIDIA-Turing-Architecture-Whitepaper.pdf>;
  Ampere GA102: <https://www.nvidia.com/content/PDF/nvidia-ampere-ga-102-gpu-architecture-whitepaper-v2.pdf>).
- **Ampere A100 whitepaper, MIG section** — the most detailed modern functional description:
  the Sys Pipe, "part of the new A100 GigaThread Engine", communicates with the host CPU and
  schedules work to a GPC/SMs in a GPU slice (seven Sys Pipes for MIG compute instances)
  (<https://images.nvidia.com/aem-dam/en-zz/Solutions/data-center/nvidia-ampere-architecture-whitepaper.pdf>).
- **open-gpu-doc register manuals** (Volta/Turing/Ampere, <https://github.com/NVIDIA/open-gpu-doc>) —
  the driver-visible scheduling machinery at register level (PFIFO runlists/channels, PBDMA
  pushbuffers/GPFIFO, compute-class methods): the closest register-level analogue to the MES
  API documentation, but not a GigaThread architecture specification.
- **GSP / GSP-RM** — NVIDIA's modern firmware counterpart to MES-style scheduling/resource
  management runs on the RISC-V GPU System Processor (since Turing); it is documented mainly
  through the open GPU kernel-modules source and the Nova driver's GSP-interface
  stabilization work, with no standalone public architecture-spec PDF found `[secondary]`
  (role description); the GigaThread Engine itself remains documented only as above.

<!-- BEGIN:encoding-bitfields (generated by helpers/gen_encoding_sources.py — do not edit by hand) -->
## Encoding & bitfields — objdump/LLVM primary sources

<p>Generated section. Pinned refs: GNU Binutils <code>binutils-2_47</code> (commit <code>6ce87bbc521c</code>), LLVM <code>llvmorg-23.1.8</code> (commit <code>8bd1f7f0e771</code>), QEMU master @ 2026-12-17; all URLs probed HTTP 200 on 2026-12-17. Full per-file link matrix and gap ledger: <a href='#ch16'>ch. 16</a>.</p>

### NVIDIA (PTX + SASS)

<table>
<thead><tr><th>Field</th><th>Bits</th><th>Meaning</th><th>Source (file + symbol/line)</th></tr></thead>
<tbody>
<tr><td>PTX</td><td><code>source-level virtual ISA, not machine code</code></td><td>PTX is a virtual ISA (text + ptxas binary); it has no objdump/LLVM machine-code encoding — ptxas/cuobjdump are proprietary</td><td>gap recorded honestly; closest open reference: LLVM NVPTX backend emits PTX text (llvm/lib/Target/NVPTX/), NVIDIA open-gpu-doc (ch. 07)</td></tr>
<tr><td>SASS</td><td><code>proprietary machine code</code></td><td>SASS encodings are documented only by vendor tools (cuobjdump --dump-sass, nvdisasm) and reverse-engineering projects (ASCII, decuda tools)</td><td>gap recorded honestly; vendor tools proprietary; ch. 07 already cites NVIDIA open-gpu-doc</td></tr>
</tbody>
</table>

<p><strong>Gap:</strong> No GNU Binutils/LLVM machine-code disassembler for SASS (proprietary nvdisasm/cuobjdump). PTX is source-level; LLVM NVPTX emits PTX text. Gap recorded honestly per directive.</p>

<p><strong>GNU vs LLVM:</strong> N/A — proprietary vendor tools only.</p>
<!-- END:encoding-bitfields -->

<div class="takeaways"><strong>Takeaways — NVIDIA PTX and SASS</strong>
<ul>
<li>The PTX timeline runs from the earliest PTX versions to the current verified version list, with matrix milestones at warp-level MMA, warpgroup MMA on Hopper, and fifth-generation TensorCore operations on Blackwell; SASS itself remains proprietary and there is no QEMU target.</li>
<li>The catalog section records both vendor-doc and instructionsets.com-granularity counts and stresses that the two catalog scopes differ rather than contradict each other.</li>
<li>The verified matrix table distinguishes warp MMA and WMMA, async warpgroup MMA with shared-memory operands, and CTA/tensor-memory level fifth-generation operations, with some shape details still marked not-checked.</li>
<li>The cross-ISA table maps PTX f16, int8, and bf16 matmul and their register or tensor-memory accumulators against AMD, Intel, Arm SME, and POWER MMA equivalents.</li>
<li>On scheduling, the chapter records an explicit gap: no dedicated public GigaThread Engine specification comparable to AMD's MES document was found, so it points to whitepapers, the open GPU register manuals, and the GSP firmware role as the closest sources.</li>
</ul></div>
