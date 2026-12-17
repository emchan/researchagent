# ASIC / NPU families cheat sheet

> QEMU system targets for NPUs: **only Hexagon** has a QEMU TCG target (`target/hexagon/`;
> QEMU docs: "the current target supports HVX and HLX, but does not support HMX or User-DMA"
> `[verified]`). All other NPU families here have **no QEMU system target**. Implementation
> references: vendor PRMs / docs / papers; gaps marked, never invented.

## 10.1 Qualcomm Hexagon (the one QEMU-targetable NPU)

- **QEMU:** `target/hexagon/` TCG translator; QEMU docs system/hexagon.html states the current
  target supports **HVX and HLX** but **not HMX or User-DMA** `[verified]`. (No `qemu-system-hexagon`
  machine is documented; Hexagon is QEMU-TCG-emulated as a CPU target.)
- **HVX (Hexagon Vector eXtensions):** 128-byte vector engine (V65-V79). PRM 80-N2040-61
  (Hexagon Vector Extensions Programmer's Reference Manual) `[secondary]`.
- **HLX:** the newer Hexagon vector/tensor extension (V81+? per QEMU docs) `[not-checked]` for
  exact version gate.
- **HMX (Hexagon Matrix eXtension):** the matrix/tensor unit; **not implemented in QEMU**
  `[verified]`. Instruction set `[not-checked]` (no public PRM seen in this build).
- **User-DMA:** not implemented in QEMU `[verified]`.
- HVX instruction families (from HVX PRM): vector load/store, arithmetic, compare, shift,
  permute, dot-product (vmpy/vdot?), etc. `[not-checked]` for exact mnemonics.

## 10.2 Other NPU / ASIC families (no QEMU target)

| Family | Vendor | Matrix path | QEMU | Documentation status |
|---|---|---|---|---|
| Ethos-U (Ethos-U55/U65) | Arm | command stream / micro-kernels (NPU command streamer) | none | `[not-checked]` (Arm Ethos-U tech docs) |
| XDNA / AIE | AMD | AIE tile array (scalar + vector + matrix) | none | `[not-checked]` (AMD XDNA / Vitis AI docs) |
| Intel NPU (Movidya / VPU) | Intel | VPU / NPU (OpenVINO) | none | `[not-checked]` |
| TPU (v/edge) | Google | MXU systolic array (128x128? `[not-checked]`) | none | `[not-checked]` (Google TPU docs / papers) |
| Neuron (Trainium / Inferentia) | AWS | **TensorE 128x128 systolic** (LoadStationary / MultiplyMoving), VectorE, ScalarE | none | `[secondary]` (trainium-arch notes; tensorverify [`notes/trainium-arch.html`](../tensorverify/notes/trainium-arch.html)) |
| Ascend (Da Vinci) | Huawei | Cube unit (16x16x16 matrix) + Vector + Scalar | none | `[not-checked]` |
| Gaudi (Habana) | Habana / Intel | Tensor engine (8x? `[not-checked]`) | none | `[not-checked]` |
| Tenstorrent (Wormhole/Blackhole) | Tenstorrent | Tensix cores (RISC-V + matrix unit) | none | `[not-checked]` |
| Apple ANE | Apple | proprietary | none | `[proprietary]` |
| RKNPU (Rockchip) | Rockchip | `[not-checked]` | none | `[not-checked]` |

## 10.3 Cross-ISA equivalents (NPU matrix paths)

| Component | Hexagon HMX | Trainium TensorE | TPU MXU | Ascend Cube | SME | AMX |
|---|---|---|---|---|---|---|
| int8 matmul | HMX `[not-checked]` | TensorE (LoadStationary) | MXU | Cube 16x16x16 | SME UMOPA | AMX TDPBSSD |
| f16/bf16 matmul | HMX `[not-checked]` | TensorE | MXU | Cube | SME FMOPA | AMX TDPBF16PS |
| structure | vector + matrix | 128x128 systolic | systolic array | cube (16x16x16) | outer product into ZA | tile (16-row) |

> Systolic-array NPUs (Trainium TensorE, TPU MXU, Ascend Cube) have a fundamentally different
> dataflow (weight-stationary / output-stationary systolic) than the vector/tile matrix paths
> (SME ZA, AMX tiles, MFMA/WMMA). See tensorverify [`notes/trainium-arch.html`](../tensorverify/notes/trainium-arch.html) for the
> systolic-vs-vector comparison.

## 10.4 Cross-links

- tensorverify: [`notes/trainium-arch.html`](../tensorverify/notes/trainium-arch.html), [`notes/arm-sme.html`](../tensorverify/notes/arm-sme.html), [`notes/intel-amx.html`](../tensorverify/notes/intel-amx.html),
  [`notes/cdna5-isa.html`](../tensorverify/notes/cdna5-isa.html).
- aihw: NPU/accelerator memory hierarchy & coherence -> [`../aihw/`](../aihw/index.html).
- hwaccel: NPU kernel dispatch (OpenVINO / Vitis AI / Neuron / CANN) -> [`../hwaccel/README.md`](../hwaccel/README.md).

<div class="takeaways"><strong>Takeaways — ASIC and NPU families</strong>
<ul>
<li>Hexagon is the only NPU family with a QEMU TCG target, and the chapter is explicit that QEMU supports its HVX and HLX vector extensions but not HMX matrix operations or User-DMA.</li>
<li>The Hexagon section separates what is documented — the HVX vector engine from its programmer's reference — from what is not: exact HLX version gating and the HMX instruction set are marked not-checked.</li>
<li>The survey table of other families — Ethos-U, XDNA/AIE, Intel NPU, TPU, Neuron, Ascend, Gaudi, Tenstorrent, ANE, and RKNPU — records each matrix path with its documentation status, so proprietary and not-checked families are gaps rather than inventions.</li>
<li>The cross-ISA table contrasts systolic-array NPUs such as Trainium TensorE, the TPU MXU, and the Ascend Cube with the vector and tile-based matrix paths of SME and AMX, a dataflow difference the chapter highlights as fundamental.</li>
</ul></div>
