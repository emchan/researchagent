# Cross-links (bidirectional)

isa-sage links **out** to tensorverify / aihw / hwaccel, and those repos link **back** to
isa-sage. All links are relative within `/content`. Gaps are marked; nothing is invented.

## 13.1 isa-sage -> tensorverify

| isa-sage topic | tensorverify source | What it provides |
|---|---|---|
| AMD CDNA3 MFMA / CDNA5 WMMA | [`../tensorverify/notes/mi300x-cdna3-isa.html`](../tensorverify/notes/mi300x-cdna3-isa.html), [`../tensorverify/notes/cdna5-isa.html`](../tensorverify/notes/cdna5-isa.html) | verified V_MFMA_* / V_WMMA_* mnemonics, shape spaces, TDM/MWAIT/cluster barriers |
| Intel AMX (CPU matrix) | [`../tensorverify/notes/intel-amx.html`](../tensorverify/notes/intel-amx.html) | AMX tile / TDPBSSD / TDPBF16PS |
| Intel vISA / Xe DPAS | [`../tensorverify/notes/intel-visa.html`](../tensorverify/notes/intel-visa.html) | Xe GPU matrix path |
| Arm SME | [`../tensorverify/notes/arm-sme.html`](../tensorverify/notes/arm-sme.html) | SME FMOPA/FMOPS/UMOPA, ZA tile |
| RISC-V formal semantics | [`../tensorverify/notes/riscv-formal.html`](../tensorverify/notes/riscv-formal.html) | RISC-V formal model |
| Trainium / Neuron | [`../tensorverify/notes/trainium-arch.html`](../tensorverify/notes/trainium-arch.html) | TensorE 128x128 systolic vs vector |
| formal-verification tools | [`../tensorverify/notes/`](../tensorverify/index.html) (`*.html`, lean/kani/...) | verification methodology context |

## 13.2 isa-sage -> aihw

| isa-sage topic | aihw source | What it provides |
|---|---|---|
| memory-ordering / coherence models | [`../aihw/findings-qwen4-35b-a3b.html`](../aihw/findings-qwen4-35b-a3b.html) | x86-TSO vs weak (Arm/RISC-V/POWER) vs GPU relaxed models |
| accelerator memory hierarchy | [`../aihw/README.md`](../aihw/README.md), [`../aihw/index.html`](../aihw/index.html) | cache / LDS / HBM hierarchy context |

> The ISA-level atomics/sync mapping (chapter 11.3) is the **ISA** view; the **microarchitectural**
> memory-ordering and coherence discussion lives in aihw. Cross-reference, not duplication.

## 13.3 isa-sage -> hwaccel

| isa-sage topic | hwaccel source | What it provides |
|---|---|---|
| kernel dispatch per backend | [`../hwaccel/README.md`](../hwaccel/README.md), [`../hwaccel/static.html`](../hwaccel/static.html), [`../hwaccel/index.html`](../hwaccel/index.html) | CUDA/ROCm/OpenVINO/Vitis/Neuron/CANN dispatch |
| static analysis of kernels | [`../hwaccel/static-analysis/`](../hwaccel/static.html) (per-kernel pages, aggregate in [`../hwaccel/static.html`](../hwaccel/static.html)) | kernel-level static analysis |

## 13.4 Back-links (those repos -> isa-sage)

Each repo's `PROGRESS.md` carries an appended timestamped entry linking back to
[`../isa-sage/index.html`](../isa-sage/index.html) (the isa-sage report). This makes the linking
bidirectional without modifying any existing content (append-only).

## 13.5 Scope note

- **tensorverify** is the primary source for verified GPU/NPU matrix mnemonics (CDNA3/CDNA5,
  AMX, SME, vISA, Trainium). isa-sage re-uses those verified facts and cites the tensorverify
  notes as the source.
- **aihw** owns the memory-ordering / coherence discussion; isa-sage only gives the ISA-level
  mapping and points to aihw for the model-level treatment.
- **hwaccel** owns kernel dispatch; isa-sage points to it for the per-backend dispatch view.
- No content is duplicated across repos; each repo is the source of truth for its domain, and
  isa-sage cross-references rather than re-derives.
