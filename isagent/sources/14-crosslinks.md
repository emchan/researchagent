# Cross-links (bidirectional)

isagent links **out** to tensorverify / aihw / hwaccel, and those repos link **back** to
isagent. All links are relative within `/content`. Gaps are marked; nothing is invented.

## 13.1 isagent -> tensorverify

| isagent topic | tensorverify source | What it provides |
|---|---|---|
| AMD CDNA3 MFMA / CDNA5 WMMA | [`../tensorverify/notes/mi300x-cdna3-isa.html`](../tensorverify/notes/mi300x-cdna3-isa.html), [`../tensorverify/notes/cdna5-isa.html`](../tensorverify/notes/cdna5-isa.html) | verified V_MFMA_* / V_WMMA_* mnemonics, shape spaces, TDM/MWAIT/cluster barriers |
| Intel AMX (CPU matrix) | [`../tensorverify/notes/intel-amx.html`](../tensorverify/notes/intel-amx.html) | AMX tile / TDPBSSD / TDPBF16PS |
| Intel vISA / Xe DPAS | [`../tensorverify/notes/intel-visa.html`](../tensorverify/notes/intel-visa.html) | Xe GPU matrix path |
| Arm SME | [`../tensorverify/notes/arm-sme.html`](../tensorverify/notes/arm-sme.html) | SME FMOPA/FMOPS/UMOPA, ZA tile |
| RISC-V formal semantics | [`../tensorverify/notes/riscv-formal.html`](../tensorverify/notes/riscv-formal.html) | RISC-V formal model |
| Trainium / Neuron | [`../tensorverify/notes/trainium-arch.html`](../tensorverify/notes/trainium-arch.html) | TensorE 128x128 systolic vs vector |
| formal-verification tools | [`../tensorverify/notes/`](../tensorverify/index.html) (`*.html`, lean/kani/...) | verification methodology context |

## 13.2 isagent -> aihw

| isagent topic | aihw source | What it provides |
|---|---|---|
| memory-ordering / coherence models | [`../aihw/findings-qwen4-35b-a3b.html`](../aihw/findings-qwen4-35b-a3b.html) | x86-TSO vs weak (Arm/RISC-V/POWER) vs GPU relaxed models |
| accelerator memory hierarchy | [`../aihw/README.md`](../aihw/README.md), [`../aihw/index.html`](../aihw/index.html) | cache / LDS / HBM hierarchy context |

> The ISA-level atomics/sync mapping (chapter 11.3) is the **ISA** view; the **microarchitectural**
> memory-ordering and coherence discussion lives in aihw. Cross-reference, not duplication.

## 13.3 isagent -> hwaccel

| isagent topic | hwaccel source | What it provides |
|---|---|---|
| kernel dispatch per backend | [`../hwaccel/README.md`](../hwaccel/README.md), [`../hwaccel/static.html`](../hwaccel/static.html), [`../hwaccel/index.html`](../hwaccel/index.html) | CUDA/ROCm/OpenVINO/Vitis/Neuron/CANN dispatch |
| static analysis of kernels | [`../hwaccel/static-analysis/`](../hwaccel/static.html) (per-kernel pages, aggregate in [`../hwaccel/static.html`](../hwaccel/static.html)) | kernel-level static analysis |

## 13.4 Back-links (those repos -> isagent)

Each repo's `PROGRESS.md` carries an appended timestamped entry linking back to
[`../isagent/index.html`](../isagent/index.html) (the isagent report). This makes the linking
bidirectional without modifying any existing content (append-only).

## 13.5 Scope note

- **tensorverify** is the primary source for verified GPU/NPU matrix mnemonics (CDNA3/CDNA5,
  AMX, SME, vISA, Trainium). isagent re-uses those verified facts and cites the tensorverify
  notes as the source.
- **aihw** owns the memory-ordering / coherence discussion; isagent only gives the ISA-level
  mapping and points to aihw for the model-level treatment.
- **hwaccel** owns kernel dispatch; isagent points to it for the per-backend dispatch view.
- No content is duplicated across repos; each repo is the source of truth for its domain, and
  isagent cross-references rather than re-derives.

<div class="takeaways"><strong>Takeaways — Cross-links</strong>
<ul>
<li>Linking is bidirectional and entirely relative within the workspace: this atlas links out to tensorverify, aihw, and hwaccel, and each of those repos links back append-only from its progress log without modifying existing content.</li>
<li>tensorverify is the primary source for verified GPU and NPU matrix mnemonics and formal semantics, covering AMD CDNA, Intel AMX and vISA, Arm SME, RISC-V formal models, and Trainium architecture.</li>
<li>aihw owns the microarchitectural memory-ordering and coherence treatment and accelerator memory hierarchy, whereas this atlas provides only the ISA-level atomics and synchronization mapping.</li>
<li>hwaccel owns per-backend kernel dispatch and kernel static analysis, so this atlas cross-references those views instead of duplicating them — each repo remains the source of truth for its own domain.</li>
</ul></div>
