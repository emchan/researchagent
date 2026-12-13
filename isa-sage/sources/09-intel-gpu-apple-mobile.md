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
