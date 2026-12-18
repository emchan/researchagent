# ISAgent (isagent)

> **Stack level — ISA (HW-silicon contract):** researchagent uses agents to research how agents work, from agent to LLM to SW to HW to silicon, making cross-layer insights along the way. This subproject studies the **ISA (HW-silicon contract)** layer: the instruction-set contract where software meets silicon Level map: [Academy Ch. 0 — Anatomy of an agent viewed from each level](../academy/README.md).

> **Academy foundation:** New to the basics? Start with the [`academy`](../academy/README.md) subproject — Ch. 1 (CPUs) and Ch. 2 (GPU execution) come before the ISA cheat sheets.


## Goal

Deep-dive every instruction-set architecture (ISA) referenced by
[tensorverify](../tensorverify/README.md), across **CPU, GPU, and ASIC/NPU** hardware:
one master table of ISA components, detailed per-instruction cheat sheets for every
instruction of every family and version through time (e.g. CDNA 3 vs CDNA 5, PTX ISA
revisions, RDNA generations), and cross-ISA comparisons of equivalents (e.g. MFMA vs
WMMA vs WGMMA vs `mma.sync` vs AMX tiles vs SME matrix ops).

`isagent` is the descriptive ISA reference atlas of this repository. It does not replace
proofs: **formal semantics and correctness remain canonical in `tensorverify`**; hardware
mechanisms remain canonical in `aihw/`; real kernel usage/dispatch evidence remains in
`hwaccel/`. Cheat sheets link to those homes instead of restating them.

## Shared scaffolding + cross-project references

Follow [REPORTING.md](../REPORTING.md) for shared report scaffolding; preserve local
additions and stricter checks in this README. Keep the generated report self-contained
while linking to sibling projects for canonical material rather than copying it.

- **[tensorverify](../tensorverify/README.md)** — canonical ISA-verification layer: formal
  instruction semantics, tensor-kernel correctness, data movement, fusion, coherence,
  data exclusivity, and the **ISA References** list this project deep-dives. Its step 9
  (`isa.db`, machine-readable per-instruction database) is the structured companion to
  these cheat sheets: consume `isa.db` rows when available; do not duplicate them as
  prose dumps.
- **[aihw](../aihw/README.md)** — hardware mechanisms behind the ISAs (tensor cores /
  matrix units, memory systems, interconnects, packaging) and vendor manuals;
  `isagent` describes instructions, `aihw` describes the silicon executing them.
- **[hwaccel](../hwaccel/README.md)** — real kernels, dispatch paths, and driver evidence
  per backend; cheat-sheet examples and equivalents should cite hwaccel snippets/kernels
  where a family is actually used.
- **[llm](../llm/README.md)** — model-side workloads (attention, GEMM, quantization) whose
  instruction requirements motivate the matrix/vector cheat sheets.

## Procedure

1. **Inventory the ISAs.** Start from tensorverify's ISA References (PTX ISA, AMD
   machine-readable ISA XML + `IsaDecoder`, CDNA 3/5 PDFs, Intel AMX, Arm SME, Intel
   vISA, Trainium) and tensorverify step 9's platform coverage, across all three classes:
   - **CPU:** x86-64 (+ AMX tile ops, AVX-512 / AVX10), AArch64 (+ SVE/SVE2, SME/SME2),
     RISC-V (base + vector + matrix extensions as documented), PowerPC/POWER
     (PowerNV/pSeries), s390x (incl. CPACF), MIPS + nanoMIPS, SPARC32/SPARC64 (V9),
     LoongArch, and the QEMU-supported embedded/legacy targets (AVR, ColdFire/m68k,
     OpenRISC 1000, RX, Xtensa) at catalog depth (see the QEMU paragraph below).
   - **GPU:** NVIDIA PTX + SASS, AMD GCN / RDNA 1–4 / CDNA 1–5, Intel Xe, Apple GPU
     (Metal/AGX — documentation-limited), Qualcomm Adreno, Arm Mali, Imagination
     PowerVR, Moore Threads MUSA.
   - **ASIC / NPU:** Qualcomm Hexagon, Arm Ethos-U, AMD XDNA/AIE, Intel NPU, Google TPU,
     AWS Trainium/Neuron, Huawei Ascend, Habana Gaudi, Tenstorrent, Apple Neural Engine,
     Rockchip RKNPU.
   **QEMU implementation references (required per family).** Every inventoried ISA must
   also record its QEMU system-emulator target — the full supported set is the QEMU
   System Emulator Targets list (Arm, AVR, LoongArch, ColdFire, MIPS, OpenRISC,
   PowerPC, RISC-V, RX, s390x, Sparc32, Sparc64, x86, Xtensa, Hexagon;
   <https://www.qemu.org/docs/master/system/targets.html>) — with the per-target docs
   page and implementation source (`target/<arch>/` in `qemu-project/qemu`, e.g. Arm
   SVE/SME CPU-feature properties, x86 CPU models, RISC-V extension probing) cited in
   the cheat sheet. QEMU is functional emulation (TCG; KVM/HVF acceleration is
   host-only): treat it as an implementation reference below the official ISA
   specification, never as overriding it, and record emulation limits (e.g. the CXL
   model's single-host, no-coherency-protocol scope in `aihw/`/`hwaccel/`). Coverage
   rule: every QEMU system target appears in the master table — AI-relevant targets
   (x86, AArch64, RISC-V, POWER, s390x, Hexagon, plus the GPU/ASIC families above,
   most of which have no QEMU system target) get full cheat sheets; legacy/embedded
   targets (AVR, ColdFire, OpenRISC, RX, Xtensa, SPARC, MIPS, LoongArch) get
   catalog-level sheets (instruction classes, version timeline, QEMU target and
   implementation links) unless tensorverify/aihw evidence pulls a family deeper.
   For each ISA record: vendor, family, every version/release, hardware targets
   (`gfx*`, `sm_*`, …), source document title + revision + date + URL + license, and
   access date. Machine-readable sources first (AMD ISA XML, official PTX ISA);
   instructionsets.com (CC0 dataset/API) and cross-ISA compare pages are secondary
   navigation only — verify semantics against the official document they cite.
   Include a family only to the depth its public/vendor documentation supports:
   proprietary encodings (e.g. SASS opcodes, TPU/ANE internals) are marked
   `proprietary — encoding not public` / `no source available`, never invented.
2. **Build the master table.** One sortable/filterable matrix: rows = ISA component
   classes, columns = ISA families × versions, cells = representative instruction(s) +
   version introduced + link into the cheat sheet. Component classes must cover at
   minimum: scalar compute (integer/float/other), **vector** (SIMD/SVE/RVV-style ops),
   **matrix/tensor** (mma/MFMA/WMMA/WGMMA/AMX/SME and equivalents), **data movement and
   conversion** (moves, casts, packing, layout transforms such as matrix load/store),
   **memory ops** (loads/stores, atomics, async copy / TMA-style bulk tensor ops,
   address spaces — managed-memory migration under NVIDIA UVM / Linux HMM is driver/OS
   level, not an instruction; canonical mechanism in `hwaccel/docs/drivers.md`, hardware
   in `aihw/`), **synchronization** (barriers, fences, mbarrier-style objects,
   warp/wavefront sync), plus control flow/predication and special registers/state
   spaces where the ISA exposes them. Missing capability in a cell is shown as explicit
   N/A with reason (REPORTING.md "no blank combinations" directive), never left blank.
3. **Write per-family cheat sheets, version through time.** One section per ISA family,
   subsections per version. Every instruction is covered, grouped by the component
   classes of step 2, with: mnemonic, syntax, encoding/opcode bits where publicly
   specified, operand table (name/kind/type/width/constraints/encoding fields),
   semantics in pseudocode, introduced/deprecated version, hardware targets, and
   evidence status (`official-pdf`, `machine-readable-xml`, `vendor-doc-only`,
   `secondary-index`, `inferred`, `not checked`). Each cheat sheet also carries a **QEMU implementation** line: system target binary
(`qemu-system-<target>`), target docs page, implementation source directory, and
relevant CPU-feature flags/limits, or an explicit "no QEMU system target" for
GPU/ASIC families QEMU does not emulate as CPUs. Include a **version-diff table** per
   family (e.g. CDNA 3 → CDNA 4 → CDNA 5: MFMA/wave64 replaced by WMMA/wave32, block
   scaling, tensor-memory changes — sourced, cross-linked to tensorverify's verified
   findings rather than re-derived). Plain-English explanation before every code sample;
   syntax-highlight schedules/assembly snippets with the language named.
4. **Compare equivalents across ISAs.** Dedicated comparison tables/pages for equivalent
   computations: matrix multiply-accumulate (MFMA vs WMMA vs WGMMA vs PTX `mma.sync` /
   `wgmma` vs AMX tile vs SME FMOPA-class ops vs TPU MXU systolic behavior), bit-field
   extract/insert (the instructionsets.com cross-vendor compare is the worked pattern),
   async copy/TMA equivalents, barrier/fence families, and vector widen/narrow pairs.
   Compare shape, dtype/formats (incl. block scaling), accumulation, operand locations
   (registers vs shared/matrix memory), layout/fragment ownership, issue model
   (sync vs async warpgroup), sparsity, and versionintroduced. Cross-vendor mappings are
   semantic relationships, **not** guaranteed one-to-one compiler translations — state
   restrictions explicitly; where no equivalent exists, say "no equivalent — composition
   required" with the composing instructions named.
5. **Cross-link both ways.** Every cheat-sheet claim links to the canonical home:
   semantics/correctness to `tensorverify/` (notes, references, findings sections),
   hardware mechanism to `aihw/`, real usage to `hwaccel/` (snippets, kernels, dispatch).
   Reciprocal links from tensorverify's ISA References and cross-reference list point
   here for descriptive ISA facts. Do not copy tensorverify proof content or aihw
   silicon descriptions into cheat sheets beyond the sentence needed to orient the reader.
6. **Relation to tensorverify step 9 (`isa.db`).** `isa.db` is the machine-readable,
   row-per-instruction database (tensorverify step 9); `isagent` cheat sheets are the
   human-readable atlas. When `isa.db` exists, generate/refresh cheat-sheet tables from
   it where practical and keep the two consistent (same source documents, revisions,
   access dates, evidence vocabulary). Until then, vendor documents are the source and
   `isa.db` step 9 remains a separate tensorverify task — do not block cheat sheets on it.
7. **Publish.** Generate one self-contained interactive HTML report
   `isagent-{MODELNAME}-{DATE}.html` in this folder (then copy it to `index.html` per
   the repository convention), plus the Markdown sources it is rendered from. The master
   table anchors the executive summary; cheat sheets and equivalents are its main body.
8. **Disassembler & assembly-generation sources + opcode-encoding bitfields (added 2026-12-17 on user request).** For every inventoried ISA family, record verified primary-source links to the disassembler and assembly-generation routines in GNU Binutils (binutils-gdb: `opcodes/*-dis.c`, `gas/config/tc-*.c`, opcode/encoding tables) and LLVM (llvm-project: `lib/Target/<T>/` Disassembler, AsmPrinter/MCCodeEmitter, encoding `.td` files), pinned to a release tag/commit with per-file URLs and access dates. Per family, add an "Encoding & bitfields" table (field | bits | meaning | source file + symbol) read from those sources, noting GNU-vs-LLVM divergences. Families with no open objdump/LLVM machine-code path (NVIDIA SASS, Intel vISA/Xe, Apple Metal, most ASIC/NPU) carry an explicit recorded gap linking the closest primary/open reference (vendor docs, QEMU `target/<arch>/` decoders, AMD machine-readable ISA XML). Never invent encodings; unresolvable cells stay `[not-checked]` with a resolution path. Consolidated matrix + pinned refs + gap ledger: `sources/16-objdump-llvm-sources.md` (generated by `helpers/gen_encoding_sources.py`, which also injects the per-chapter Encoding sections; pinned refs recorded in that chapter).

## Deliverable

| Output | Contents |
| :--- | :--- |
| `isagent-{MODELNAME}-{DATE}.html` (+ `index.html` copy) | Self-contained interactive ISA atlas: master component table, per-family/version cheat sheets with every instruction, version-diff tables, cross-ISA equivalent comparisons, searchable/filterable instruction tables, `#` permalinks + deep links, live section search, model + generation-date attribution, floating AI-generated disclaimer, section-numbered figures/tables/code per REPORTING.md |
| Markdown sources for the report | Source of truth for the HTML; checked in alongside it |
| `PROGRESS.md` | Checkpoint log: ISA inventory status, per-family coverage, gaps (`not checked`, `no source available`, `proprietary`) |

Verification (per REPORTING.md, stricter here): every instruction row traces to a named
source document/revision/access date; sampled encodings/semantics spot-checked against
official PDFs or machine-readable XML (`IsaDecoder` decode where applicable, recorded as
performed/not performed); figures render correctly at narrow (~375px) and wide
(≥1600px) viewports with no clipped/overflowing art (wide tables in contained scroll
wrappers, per the global responsive directive); HTML well-formed with all anchors
resolving; no invented opcodes, encodings, or timings; Jekyll/Liquid safety for every
Markdown source (never emit a literal Liquid opener — wrap PTX operand examples in raw
blocks or paraphrase them). Work in chunks (inventory → master table → per-family cheat
sheets by class CPU/GPU/ASIC → equivalents → publish), ≤3 subagents at a time.

## Other notes

- Follow [REPORTING.md](../REPORTING.md) checkpointing, review, and subagent limits.
- Use relative paths (`../tensorverify/README.md`, `../aihw/README.md`) when linking
  sibling projects from this folder's documents.
- This task definition was added 2026-12-11 on user request; the deliverable report
  `isagent-qwen4-35B-A3B-2026-12-12.html` (mirrored to `index.html`) now exists.
  Record execution status in `PROGRESS.md` as the deep dive proceeds.
- The objdump/LLVM source-link + opcode-encoding-bitfield task was added 2026-12-17 on user
  request (Procedure step 8); delivered in `isagent-qwen4-35B-A3B-2026-12-17.html` (mirrored
  to `index.html`) with chapter `sources/16-objdump-llvm-sources.md` and per-chapter
  "Encoding & bitfields" sections.

## Steering — user directives (append-only)

- 2026-12-14 (user): Make isagent a **single scrollable page**: when each section ends, navigate to
  the next (scroll-snap section navigation; tab buttons become in-page quick-nav, all sections
  visible in one document).
