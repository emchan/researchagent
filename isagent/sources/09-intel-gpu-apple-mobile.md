# Intel GPU (Xe / vISA), Apple (Metal), mobile GPUs (Adreno / Mali / PowerVR / MUSA)

> **No QEMU system target** for any of these. QEMU does not emulate GPU instruction sets.
> Implementation references: Intel vISA spec (intel-graphics-compiler `documentation/visa/`);
> Apple Metal Shading Language spec; Adreno/Mali/PowerVR/MUSA = vendor / proprietary.

## 9.1 Intel Xe (vISA)

vISA (Intel's GPU ISA) catalog counts from `instructionsets.com/` (fetched) `[verified]`:

| Category | Forms | Notes |
|---|---|---|
| 8-bit | 11 | — |
| 16-bit | 32 | — |
| 32-bit | 20 | — |
| 64-bit | 3 | — |
| Block | 6 | — |
| Send | 13 | — |
| Message Flow Control | 20 | — |
| Arithmetic | 17 | — |
| Channel / Surface | 6 | — |
| **DPAS** | **3** | **dot-product accumulate (Xe core matrix / Xe-HPC)** |
| Data Port | 2 | — |
| SIMD16 | 8 | — |
| SIMD8 | 8 | — |
| FIA | 2 | — |
| SFID | 3 | — |
| Media | 21 | — |
| Miscellaneous | 21 | — |
| LSC (load/store cache) | 5 | — |
| BARRIER | 4 | — |
| SYNC | 2 | — |
| Surface | 3 | — |
| Gather / Scatter | 3 | — |

- **DPAS (Xe-HPC / Xe core matrix):** dot-product accumulate for int8/fp16/bf16; the Intel
  counterpart to NVIDIA mma / AMD MFMA / Arm SME. Cross-link: tensorverify [`notes/intel-amx.html`](../tensorverify/notes/intel-amx.html)
  (CPU AMX) and [`notes/intel-visa.html`](../tensorverify/notes/intel-visa.html).
- Intel discrete GPU matrix path: DPAS (Xe-HPC) + DP4A (media). Intel integrated GPU: EU/Xe
  vector ops. `[not-checked]` for exact DPAS shapes.

## 9.2 Apple (Metal)

- Metal Shading Language (MSL) is the programming model; the underlying GPU ISA is
  **proprietary** `[proprietary]`. Apple does not publish a machine-level ISA reference.
- Matrix: `simdgroup_matrix` (Metal 3, Apple9+ / M1+) — warp-level matrix multiply-accumulate,
  the Apple counterpart to NVIDIA wmma/mma and AMD WMMA. `[not-checked]` for exact tile shapes.
- Apple ANE (Apple Neural Engine): proprietary; not documented at ISA level. `[proprietary]`.
- **No QEMU target.**

## 9.3 Mobile / other GPUs

| GPU | Vendor | ISA documentation | QEMU | Matrix path |
|---|---|---|---|---|
| Adreno | Qualcomm | proprietary (no public ISA ref) `[proprietary]` | none | `[not-checked]` |
| Mali | Arm | proprietary (no public ISA ref) `[proprietary]` | none | `[not-checked]` |
| PowerVR | Imagination | proprietary `[proprietary]` | none | `[not-checked]` |
| MUSA (Moore Threads) | Moore Threads | vendor docs (MTT S-series) `[not-checked]` | none | `[not-checked]` |

> These are recorded as gaps (`[proprietary]` / `[not-checked]`), never invented. No public
> machine-level ISA reference was found in this build for Adreno / Mali / PowerVR / MUSA.

## 9.4 Cross-ISA equivalents (GPU matrix paths)

| Component | Intel DPAS | NVIDIA mma/wgmma | AMD MFMA/WMMA | Arm SME | Apple simdgroup_matrix |
|---|---|---|---|---|---|
| int8 dot | DPAS (int8) | mma.sync s8 | MFMA/WMMA I8 | SME UMOPA | `[not-checked]` |
| f16/bf16 matmul | DPAS (f16/bf16) | mma/wgmma | MFMA/WMMA | SME FMOPA | simdgroup_matrix `[not-checked]` |
| level | warp / subgroup | warp / warpgroup / CTA | wave / warp | streaming SVE2A | simdgroup |

## 9.5 Intel scheduling — command streamers + GuC firmware (contrast §8.6, §7.6) `[verified]`

Intel has no single branded scheduler-engine specification PDF comparable to AMD's MES
document (§8.6), and no GigaThread-style named engine (§7.6); GPU scheduling responsibility
is split between **hardware command streamers** and the **GuC firmware**, and is documented
across the PRMs and GuC/KMD references instead — functionally more open than NVIDIA's
fragmentary whitepaper coverage, less consolidated than AMD's single MES spec `[verified]`
(checked 2026-12-13):

- **Hardware side — command streamers + execlists.** Each engine (Render, Blitter, Video,
  Video Enhancement, Compute command streamers) has its own command streamer (common
  front-end + engine-specific back-end). Scheduling is via execlists, the HW-SW interface
  that schedules a *context* as the fundamental submission unit: per-context ring buffer and
  logical ring context, submission by writing the context descriptor to the execlist submit
  port (ELSP), HW context-state save/restore on switches, and preemption. Documented in the
  per-generation open-source PRMs' Command Stream Programming volumes (e.g. DG1 Vol. 8,
  indexed at <https://www.intel.com/content/www/us/en/docs/graphics-for-linux/developer-reference/1-0/discrete-gpu.html>).
- **Firmware side — GuC submission.** The graphics microcontroller (GuC, in the GT since
  gen9) performs low-latency graphics context scheduling: the host registers contexts
  (per-context GuC IDs), enables scheduling, and submits via H2G/G2H command-transport
  messages; GuC handles timeslicing/preemption that the legacy execlist backend did in the
  driver. Only 4 GuC priority bands exist (highest reserved for the kernel), so driver
  priorities map onto 3 user bands `[verified]`
  (<https://docs.kernel.org/gpu/i915.html>; Intel whitepaper: GuC "designed to perform
  graphics workload scheduling on the various graphics parallel engines", host submits
  through doorbells — <https://cdrdv2-public.intel.com/609249/609249-final-enabling-intel-guc-huc-advanced-gpu-features-v1-1-1.pdf>;
  scheduler-mode API in the GuC KMD API reference —
  <https://www.intel.com/content/www/us/en/docs/graphics-for-linux/developer-reference/1-0/guc-kmd-api.html>).
  The upstream i915/xe kernel documentation is the living, detailed GuC-submission reference
  (CTB transport, registration/enable/submit/deregister flows, control-plane messages for
  priority/timeslice/preemption timeout) `[verified]`.
- **Not the scheduler:** the HuC (media authentication) and GSC (graphics security
  controller — PXP/HDCP root of trust, reached via the GSCCS engine) microcontrollers handle
  security/media duties, not workload scheduling `[verified]` (same kernel firmware docs).

## 9.6 Apple GPU scheduling — API-level only; hardware scheduler undocumented `[verified]`

Apple publishes no hardware scheduler/firmware specification comparable to AMD's MES
document (§8.6) — and no named scheduler engine (contrast §7.6, §9.5). Public Apple
documentation is entirely at the Metal API level `[verified]`: a command queue executes
command buffers in enqueue order; a committed buffer is scheduled once dependencies on
prior buffers are satisfied (scheduled/completed handlers expose exactly this); and Metal
automatically overlaps independent vertex/fragment/compute workloads on the GPU's
independent hardware channels, tracking dependencies only at resource granularity
(<https://developer.apple.com/documentation/metal/mtlcommandbuffer>;
<https://developer.apple.com/videos/play/wwdc2020/10632/>). The tile-based deferred
rendering architecture itself is described only at that level. The underlying ISA remains
proprietary (§9.2).

What detailed hardware/scheduling structure is public comes from reverse engineering
`[secondary]`: the Asahi Linux AGX documentation describes the OS interface as brokered by
an ASC coprocessor running Apple firmware (RTKit channels), with per-work-type work
channels (TA tile accelerator / 3D / compute), GPU work queues, work items, and firmware
micro-sequences, and notes the community driver was built with "no hardware documentation
of any kind" (<https://asahilinux.org/docs/hw/soc/agx/>; Mesa Asahi driver docs at
<https://docs.mesa3d.org/drivers/asahi.html>). Recorded as an explicit gap: no public
Apple scheduler specification found (checked 2026-12-13).

## 9.7 Qualcomm Adreno scheduling — CP firmware, documented by open-source drivers `[verified]`

Qualcomm likewise publishes no MES-comparable scheduler/firmware architecture
specification (none found in a 2026-12-13 search; public Qualcomm materials are product
briefs and API-level programming content). Adreno scheduling lives in the **command
processor (CP) firmware**: the driver writes PM4 command packets into ring buffers and the
CP firmware parses and executes the stream, including context save/restore on switches.
The de facto documentation is the open-source Mesa freedreno driver `[verified]`:

- **Adreno 2xx-4xx:** CP = Prefetch Parser (PFP) + Micro Engine (ME) micro-controllers.
- **Adreno 5xx/6xx+:** a unified firmware ISA ("afuc", QRisc in newer Mesa) on a single
  SQE microcontroller that processes the command stream and writes hardware registers,
  with per-cluster register contexts (CP_MEMPOOL) pipelining state updates ahead of draws
  and draw-state batching for tiled rendering. LPAC (a660+) is a cut-down SQE copy for
  low-priority async compute, booted by the SQE; on a7xx the SQE splits into BR/BV for
  concurrent binning.
- Register/context-switch interfaces are also visible in the upstream msm kernel headers
  (CP ring-buffer and context-switch save/restore registers) `[secondary]`.

Sources: <https://docs.mesa3d.org/drivers/freedreno.html> (CP/PFP/ME/SQE/LPAC roles,
pipelining, draw states); Mesa `afuc` firmware documentation (two-controller design,
firmware ISA, queues). Official scheduling policy remains undocumented; recorded as a gap
with the open-source driver documentation as the closest primary-quality source.

<!-- BEGIN:encoding-bitfields (generated by helpers/gen_encoding_sources.py — do not edit by hand) -->
## Encoding & bitfields — objdump/LLVM primary sources

<p>Generated section. Pinned refs: GNU Binutils <code>binutils-2_47</code> (commit <code>6ce87bbc521c</code>), LLVM <code>llvmorg-23.1.8</code> (commit <code>8bd1f7f0e771</code>), QEMU master @ 2026-12-17; all URLs probed HTTP 200 on 2026-12-17. Full per-file link matrix and gap ledger: <a href='#ch16'>ch. 16</a>.</p>

### Intel GPU (Xe / vISA / SPIR-V)

<table>
<thead><tr><th>Field</th><th>Bits</th><th>Meaning</th><th>Source (file + symbol/line)</th></tr></thead>
<tbody>
<tr><td>SPIR-V</td><td><code>32-bit word stream: word0 = opcode[15:0] | operand-count[31:16]</code></td><td>SPIR-V is a container IR (word stream), not a machine ISA; LLVM's SPIRV target is MCTargetDesc-only (no Disassembler/)</td><td>llvm/lib/Target/SPIRV/MCTargetDesc/ [verified present]; word layout per SPIR-V spec (ch. 10 cites Khronos registry)</td></tr>
<tr><td>Intel Xe / vISA</td><td><code>proprietary</code></td><td>Intel's Xe GPU machine ISA (vISA/DXGS) is documented only by vendor tools (IGC) — no open objdump/LLVM machine-code path</td><td>gap recorded honestly; ch. 09 already covers Intel Xe at documentation level</td></tr>
</tbody>
</table>

<p><strong>Gap:</strong> Intel Xe machine ISA (vISA) is proprietary (IGC). SPIR-V is a container IR, not machine code; LLVM SPIRV target is MCTargetDesc-only. Gap recorded honestly per directive.</p>

<p><strong>GNU vs LLVM:</strong> N/A — proprietary vendor tools; SPIR-V container documented by Khronos.</p>

### Apple GPU / Metal + Apple Neural Engine + Arm Mali/ETHOS

<table>
<thead><tr><th>Field</th><th>Bits</th><th>Meaning</th><th>Source (file + symbol/line)</th></tr></thead>
<tbody>
<tr><td>Apple Metal / AGX</td><td><code>proprietary</code></td><td>Apple GPU machine code is undocumented; Metal Shading Language is the supported surface</td><td>gap recorded honestly; ch. 09 covers Apple at documentation level</td></tr>
<tr><td>Arm Mali / Ethos-U</td><td><code>proprietary (Arm)</code></td><td>Arm Mali/ETHOS machine encodings are in Arm's TRM/UIA docs, not in binutils/LLVM mainline</td><td>gap recorded honestly; ch. 09/11 cover Arm at documentation level</td></tr>
</tbody>
</table>

<p><strong>Gap:</strong> No open objdump/LLVM machine-code path for Apple GPU/Metal, Arm Mali, or Ethos-U at the pinned refs. Gaps recorded honestly per directive.</p>

<p><strong>GNU vs LLVM:</strong> N/A — proprietary vendor tools.</p>
<!-- END:encoding-bitfields -->

<div class="takeaways"><strong>Takeaways — Intel GPU, Apple and mobile GPUs</strong>
<ul>
<li>Intel Xe is covered through the vISA catalog, whose category table includes DPAS dot-product accumulate as the Xe matrix path, with detailed semantics delegated to the linked Intel vISA note.</li>
<li>Apple Metal is recorded as a proprietary ISA behind the Metal Shading Language, with simdgroup_matrix as the not-checked warp-level matrix counterpart and the Apple Neural Engine likewise proprietary.</li>
<li>Adreno, Mali, PowerVR, and MUSA are tabulated purely as documented gaps — proprietary or not-checked, with no invented instruction detail and no QEMU target for any of them.</li>
<li>The cross-ISA GPU table aligns Intel DPAS, NVIDIA MMA/wgmma, AMD MFMA/WMMA, Arm SME, and Apple simdgroup_matrix by precision and by execution level, from warp and warpgroup to streaming SME and simdgroup.</li>
<li>The scheduling sections contrast the vendors: Intel splits scheduling between command streamers and GuC firmware with no single branded spec, Apple documents only the API level with the hardware scheduler undocumented, and Qualcomm Adreno scheduling is documented de facto by the open-source Mesa command-processor firmware.</li>
</ul></div>
