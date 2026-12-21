# tensorverify — progress log

Running log of partial results, written as work proceeds (README directive:
"write out partial results while processing"). Last updated: 2026-12-20.

## Deliverable status

| Deliverable | Status | Evidence |
|---|---|---|
| `findings-qwen4-35B-A3B.html` (main article) | **structural complete**; 2 tokens pending | 982,679 bytes; well-formed (0 parser errors, 0 dup IDs); all anchors resolve; JS passes `node --check` |
| Left-side outline + scrollspy + mobile drawer + `<noscript>` fallback | done | in findings file |
| Floating AI-generated disclaimer window | done | `#ai-disclaimer` + localStorage dismissal |
| Executive-summary interactive infographic (4 tabs) | done | `#overview` |
| Per-section infographics (sections 1–8) | done | `.infographic` blocks, one per section |
| Takeaways boxes (3 bullets per section) | done | `.takeaways` × 8 |
| Math infographic (worked examples) | done | §3.6 `#s3math` |
| ISA comparison table | done | Table 1 caption repositioned; capability matrix in §2 |
| `isa.db` + `isa-PLATFORM.html` pages | ☐ TODO — task defined 2026-12-10 on user request; no DB, helper, or pages yet | task spec in README step 9 (schema, CPU/GPU/NPU coverage, per-platform page contents, checks) |
| Section 9: per-paper summaries | done | 54 entries (ref-01…ref-54), theme-grouped, h3 headers in outline |
| Embedded figures (self-contained) | done | 12 WebP/SVG data URIs |
| Bug & issue table | **done** | inlined; 72 TL + 37 MJ + 6 AGG rows; `(assessed)` headers present |
| Code samples collection | **done** | inlined; 28 `<pre>` blocks; real Lean theorems (`Correctness_PTX`, `inductive hb`), PTX, CUDA, Triton |
| `notes/ARTICLENAME.html` (detailed notes) | **complete — 56/56** | all themes done + leanpde, lean-lang-fpi; every note has **Abstract** + **Contributions** (context/method/findings); arm-sme pseudo-tags escaped; AMD ISA abstracts from PDF intros; intel-amx/arm-sme full documents located via official channels (AMX 319433-061, 265 pp; SME guide 109246, 112 pp) |
| `references/ARTICLENAME.html` (full-text copies) | **complete — 56/56** | all well-formed; AMD PDFs extracted with page markers; AMX/SME real documents embedded; + leanpde, lean-lang-fpi |
| `index.html` | **complete** | byte-identical copy of the report (README directive: "Report copy") |

## Subagent budget (README cap: 3 subagents + 1 main agent)

| Slot | Session | Task | State |
|---|---|---|---|
| 1 | `ses_db5f80429ffeqqONov4nhJu2vm` | GPU-theme notes+refs (9 articles) | running (no completion notice yet) |
| 2 | `ses_db5175b5dffeaWB2a6qclsw8Jb` | bug & issue ledger | running |
| 3 | `ses_db5175b5dffd3n9vfjCO9njzex` | code samples collection | running |
| — | `ses_db32871f5ffeZiF1lANvkAVvW6` | hardware/RTL notes+refs (retry, 11 articles) | running (launched before cap directive) |
| — | `ses_db32871f5ffd1OxWTHmcaR0ocZ` | ISA-doc notes+refs (retry, 6 articles) | running (launched before cap directive) |

Dead (timed out): LLM-theme notes agent (`ses_db5f8041effePXp0e2bODL4EvR`) — left 12 notes missing
(amber-construction-verification, llm-formal-specs, verisoftbench, lean4code, leandojo, leandojo-v2,
leanstral, anthropic-formal-math, openai-math, lambdaclass-lean-intro, bend2, clara); its 13
references files were all written. First hardware/ISA agent (`ses_db5f80429ffdFJfGBbR6VTG0bA`) —
replaced by the two retries above. First code-samples+bug-table agent (`ses_db5f8041dffeg6zepfrKFOJsKs`)
— replaced by the two running agents above.

**No new subagents will be launched until the active count drops below the cap of 3.**

## Partial artifacts (persisted; see `intermediate/`)

- `intermediate/sec9_a.html` … `sec9_d.html` — 48 reference-summary entries (spliced into findings §9)
- `intermediate/block_s1..s9.html`, `block_css/overview/layout_*.html` — section blocks (spliced)
- `intermediate/figs_webp/*.b64` — 12 figure payloads (embedded as data URIs)
- `intermediate/splice_*.py` — splice scripts (pass 1 applied; pass 2 pending bug table + code samples)

## README directives added 2026-12-06/07 (each applied to deliverables)

- Figure labels: all 13 embedded figures now numbered "Figure N." with captions (`<figure id="figN">` + `<figcaption>`); fixed unresolved `{% raw %}{{FIG:forml4_overview}}{% endraw %}` token (digit in name missed by earlier regex).
- AI disclaimer: floating window in the **lower right** (`right:16px; bottom:16px`), text "AI-generated content — may contain errors", mentioning the generating model (Qwen4 35B A3B).
- Abstract + contributions in notes: all 36 existing notes post-processed (idempotent script).

## Additions 2026-12-07 (user requests)

- **REPORTING.md shared scaffolding** (merged from origin/main + origin/draft): section-based artifact
  numbering applied — tables now `2.1, 3.1, 3.2, 4.1, 4.2, 6.1, 6.2, 7.1` (section-relative), figures
  `9.1–9.14` (all in §9); attribution date in YYYY-MM-DD (2026-12-07) in metadata + disclaimer;
  cross-paper refs ("the paper's Table 4") preserved at source numbering. Working on branch `draft`.
- **Still pending from REPORTING.md**: ~~live search box~~ ✓, ~~syntax highlighting~~ ✓, ~~plain-English
  paragraph before every code sample~~ ✓ (42/42), reviewer-checklist pass (next).

- **LeanPDE** (leandojo.org/leanpde.html): README reference + notes/ + references/ + §9 ref-55 (+ Figure 14, BlowupZoo map embedded) + bibliography r41.
- **lean-lang.org FPLean book**: README reference + notes/ + references/ + §9 ref-56 + bibliography r42. Author verified: David Thrane Christiansen (Microsoft 2023, CC BY 4.0; current © 2023–2025 Lean FRO).
- **Executive-summary tabs**: "Lean in a nutshell" (6 nodes from the official §1.9 summary) + "ISA verification challenges" (8 difficulty meters).
- **§3.8** cross-language kernel examples (matmul/softmax/attention: Python vs Triton vs Lean; real TensorLean listings + canonical code, labeled).
- **§3.9** Lean cheat sheet (Table 6: language basics, functions, tactics, type classes, Mathlib, GPU-verification patterns).
- **index.html**: byte-identical copy of the report.

## Next steps (in order)

1. ~~Bug table~~ done; ~~code samples~~ done; ~~figure numbering~~ done; ~~abstract+contributions~~ done.
2. ~~Await subagents~~ — all complete (GPU 9/9, hardware/RTL 11/11, ISA 6/6).
3. ~~LLM/background notes~~ — generated by main agent (12) + post-processed.
4. **DONE — final state: findings complete (committed/pushed); notes 54/54; references 54/54; all well-formed.**
## Reviewer-checklist formal sign-off (2026-12-08)

REPORTING.md review checklist — explicit pass (Playwright 16/16 + HTMLParser + node --check):

- [x] Required sections, scope, local output name (`findings-qwen4-35B-A3B.html` + `index.html` copy),
      artifact labels (section-based: tables 2.1–7.1, figures 9.1–9.14, infographics 0.1–8.1), captions,
      floating AI disclaimer (lower-right, model named, 2026-12-07).
- [x] Citations/links/dates: references [1]–[40] + ISA refs (r1–r42); 56 §9 entries; 56 notes/ + 56
      references/ files; 100% README-link coverage (subagent-verified); attribution date YYYY-MM-DD.
- [x] Paper citations link to PDF versions whenever possible: all 9 arXiv IDs (2612.05654, 2406.01940,
      2602.01291, 2605.16819, 2607.27259, 2612.05355, 2602.18307, 2608.13077, 2612.04720) now carry
      `arxiv.org/pdf/...` links (13 added; every URL HEAD-checked HTTP 200 on 2026-12-07/08).
      Non-arXiv sources (GitHub, vendor docs, blogs) link to canonical pages; paywall status n/a
      (all papers open access on arXiv).
- [x] All charts/tables/figures/infographics render; no overlap/clipping (0px horizontal overflow after
      bug-table scroll-wrapper fix); sticky headers; tabs; infographic toggles; search; deep links;
      0 console errors; 14/14 images decode (eager loading).
- [x] No external runtime assets (0 external `src=`); all CSS/JS/images/data inline; self-contained.
- [x] Project-specific artifacts: executive-summary infographic, per-section infographics, takeaways
      boxes, ISA comparison table, ISA verification-challenge ranking, math infographic, bug & issue
      ledger (114 rows), code samples (42/42 with plain-English paragraphs), cross-language kernel
      examples, Lean cheat sheet, Lean summary infographic, per-article notes + full-text copies.
- [x] Every code sample syntax-highlighted and preceded by a standalone plain-English paragraph (42/42).
- [x] Checkpointing: PROGRESS.md maintained throughout; ≤3 subagents respected.

TTS requirement removed (user directive 2026-12-08): the shared REPORTING.md "preserve local TTS
requirements" clauses were deleted; tensorverify never had a local TTS requirement. Sibling projects
`agentic-ecosystem/README.md` and `llm/README.md` retain their own project-local TTS specs (out of
scope for this subproject; left untouched).

Final state: findings + index.html byte-identical; branch `draft` clean; ready to push.

## Corrections 2026-12-09/10 — CDNA5 facts re-checked against the official ISA doc

User flagged: "CDNA5 uses WMMA not MFMA" + "wave32 vs wave64 for CDNA5". Verified against the
official AMD "CDNA5" Instruction Set Architecture PDF (832 pp, downloaded to references/cdna5-isa.pdf):

- **WMMA, not MFMA**: doc contains `V_WMMA_*` family (103 unique names: 16x16x{4,32,64,128},
  32x16x128; sparse `V_SWMMAC_*` 16x16x{64,128}), §7.12 "Wave Matrix Multiply Accumulate (WMMA)".
  `mfma` appears **0** times in the doc. Fixed all CDNA5-tied MFMA claims (main table row, §2.2
  prose, §9.7 reference bullets, overview cards, transfer table, "AMD runs AMDGPU ISA" sentence).
- **wave32 only**: doc states verbatim "This document may make reference to 'wave64' but this
  device supports only wave32." wave32: 53 mentions; wave64: 10 (generic pseudocode `if WAVE64
  then` / STATUS field only). Fixed "Same wavefront model", "wavefront-64 semantics/execution",
  "MFMA/LDS/wave64" → CDNA3 wave64 / CDNA5 wave32.
- **Block scaling confirmed**: FP8/BF8, FP6/BF6, FP4 with 8-bit scale factors (E8M0/E5M3/E4M3),
  block size 16 or 32 — deliverable claim kept, now with doc detail.
- **"scoped"/"semaphore": 0 mentions** in the doc — fixed "global semaphore barriers" →
  `s_barrier` workgroup barriers + scoped atomics (doc: scope-qualified atomics, WGP$/L2$/DEV/SYS).
- **Async exists on CDNA5**: §10.8 Asynchronous Memory Load and Store, ASYNCcnt/TENSORcnt counters,
  Tensor DMA descriptors (§10.11.4) — fixed "No async-engine layer" claims.
- **gfx1250: 0 mentions in the doc** (doc uses "CDNA5", 866x). gfx1250=CDNA5=MI455X confirmed
  externally (Phoronix "AMD Publishes CDNA5 ISA Documentation For Instinct MI455X", SemiAnalysis
  "MI455X (gfx1250)", pantheonsim "gfx1250 (CDNA 5): wave32"). CDNA3 claims (MFMA, wave64, AGPR,
  F32_16x16x16F16/F32_32x32x8F16 shapes) verified consistent with vLLM source
  (octave_decode_mfma_cdna.cu: mfma_f32_16x16x16f16) — kept.
- aihw companion fix: "AMD MI300X (CDNA3) Matrix cores (WMMA)" → MFMA; added CDNA5 (MI455X/gfx1250)
  row (WMMA V_WMMA_*, 16x16x{4,32,64,128}, block-scaled FP4/6/8, wave32).

## 2026-12-10 — ISA references: AMD machine-readable ISA

Added the GPUOpen machine-readable GPU ISA documentation
(<https://gpuopen.com/machine-readable-isa/>) to the README **ISA References**: XML
specifications for CDNA 1–5 and RDNA 1–4, the C++ `IsaDecoder` API, and
[`GPUOpen-Tools/isa_spec_manager`](https://github.com/GPUOpen-Tools/isa_spec_manager)
(MIT; CMake ≥3.10; `explorer::Spec`). It complements the CDNA5 ISA PDF already mirrored in
`references/` and is preferred where machine-checkable instruction decoding/encodings are
needed. The same source is catalogued in `aihw/` and used by `hwaccel` step 16; no report
content changed.

## 2026-12-10 — ISA references: NVIDIA PTX ISA + instructionsets.com

Added to the README **ISA References** (tensorverify is the canonical ISA-verification
layer for these):

- **NVIDIA PTX ISA** (<https://docs.nvidia.com/cuda/parallel-thread-execution/index.html>):
  official PTX documentation, now PTX ISA 9.5 (PDF `ptx_isa_9.5.pdf`); canonical for PTX
  syntax, state spaces, memory consistency model, and instruction semantics. Complements the
  AMD machine-readable ISA added above as the NVIDIA counterpart.
- **PTX instruction index — Integer Arithmetic**
  (<https://instructionsets.com/ptx/categories/integer-arithmetic-instructions/>):
  browsable secondary index (15 instructions: `bfe`/`bfi`/`bfind`/`brev`/`clz`/`popc`/`sad`/
  `mad24`/`mul24`/`dp2a`/`dp4a`/`fns`/`bmsk`/`szext`/`clmad`, with syntax, PTX version, and
  per-instruction encoding/pseudocode links; CC0 dataset/API + decoder on the site).
  Navigation/cross-checking only — semantics verified against the official PTX ISA.
- **Cross-ISA compare: Bit-Field Extract**
  (<https://instructionsets.com/compare/bit-field-extract/>): vendor-neutral `bfe`
  definition with PTX `bfe` vs AMDGPU `v_bfe_u32`/`v_bfe_i32`/`s_bfe_u32` table and
  important-differences notes (signedness/scalar-vector split; AMDGPU packs start+length
  into SRC1 bits [4:0]/[22:16]). Page warns mappings are not guaranteed one-to-one compiler
  translations; treat as a semantic cross-reference for the ISA comparison table, verified
  against the official PTX ISA 9.5 and AMD machine-readable ISA / CDNA3 sources it cites.

- **PTX basics tutorial** (<https://viswaravi.github.io/blog/cuda/microarchitecture/ptx-basics/>):
  “CUDA PTX: Learning to Read NVIDIA’s Virtual ISA” — PTX vs SASS, instruction anatomy /
  typed operands, state spaces and generic addressing, special registers, predicates,
  CUDA → PTX walkthrough, inline-PTX pitfalls, what PTX hides vs reveals. Secondary
  tutorial background; verified against the official PTX ISA 9.5.

Same sources catalogued in `aihw/` (existing PTX entries updated 9.4 → 9.5) and referenced
by `hwaccel` step 16 for the dispatch-path ISA cross-check; no report content changed.

## 2026-12-10 — task defined: ISA database (isa.db) + per-platform pages

On user request, README step 9 now defines building `isa.db` (SQLite source of truth:
platforms / isa_versions / hardware_targets / instructions / operands / encoding_fields,
every row sourced with document revision, URL, access date, license, evidence status)
across CPU (x86-64/AMX, AArch64/SME, RISC-V), GPU (NVIDIA PTX/SASS, AMD RDNA/CDNA, Intel
Xe, Apple, Qualcomm, Arm, Imagination, Moore Threads), and NPU/accelerator (Hexagon,
Ethos-U, XDNA, Intel NPU, TPU, Trainium, Ascend, Gaudi, Tenstorrent, ANE, RKNPU) hardware —
only to documentation-supported depth, gaps marked honestly. Generated outputs:
`helpers/make_isa_html.py`, master `isa.html`, and one `isa-PLATFORM.html` per platform
family detailing ISA/version/hardware, opcodes/encodings, operands, semantics, and
evidence. No `isa.db`, helper, or pages exist yet; logged TODO in the deliverable table
above. Execution not started — separately requested.

## 2026-12-11 — cross-link to new isagent subproject

Added reciprocal pointers to the new `isagent/` subproject (ISA deep-dive atlas: master
component table + per-instruction cheat sheets, CPU/GPU/ASIC, version through time,
cross-ISA equivalents): ISA References bullet and Shared scaffolding cross-reference list.
Boundary unchanged: tensorverify remains canonical for formal semantics/correctness;
isagent is descriptive reference. No report content changed.

## 2026-12-11 — managed-memory (UVM/HMM) coherence angle noted

aihw cross-reference bullet now explicitly includes managed-memory (UVM/HMM)
migration/coherence semantics in tensorverify's scope — mechanism canonical in
hwaccel/docs/drivers.md (new UVM/HMM section) + dispatch.md §3.4, hardware/page-size
facts in aihw. No report content changed.

## 2026-12-11 — ISA references: AMD ROCm Programming Guide noted

Added to README ISA References: AMD ROCm Programming Guide (handbook v10.2.0,
https://rocm-handbook.amd.com/projects/amd-rocm-programming-guide/en/latest) as the
HIP-level programming-model/runtime/memory-management companion to the AMD
machine-readable ISA XML (streams, graphs, cooperative groups, unified memory/HMM
entry points). Catalogued canonically in aihw, linked from hwaccel drivers.md.
No report content changed.

## 2026-12-11 — QEMU system targets noted as implementation references (step 9)

Step 9 source list now names QEMU system targets
(https://www.qemu.org/docs/master/system/targets.html) as the functional-emulation
implementation references per platform; canonical per-family QEMU target/source/limit
recording lives in isagent (README step 1 + cheat-sheet QEMU line). No report content
changed.

## 2026-12-12 02:10 UTC — updater rescan (container agent): markup fixes + full checker sweep

- Fixed 118 stranded-attribute lines across 13 reference HTML files: an earlier sed had
  pushed table tag attributes (class/id/style/width) outside the closing tag as stray text
  nodes; re-attached them into the <table> opening tag in all 13 files.
- Restored missing heading anchor ids: leandojo-v2.html (+15 h2 ids: overview,
  key-features, repository-layout, requirements, installation, environment-setup,
  quick-start, working-with-agents-and-trainers, tracing-and-dataset-generation,
  leanprogress-step-prediction, proving-theorems, testing, troubleshooting--tips,
  contributing, license), sparkle.html (+1: quick-start), clafer-compiler-lean.html
  (+1: assurance-and-validation). All in-page anchors now resolve.
- Extended the shared overflow-fix style block in all 112 notes/references HTML files:
  added figure.ltx_minipage{max-width:100%;margin-left:0} and
  .ltx_listing{max-width:100%;overflow-x:auto}. This clears the pre-existing 375px
  horizontal overflow in verisoftbench.html (+163px at HEAD -> clean) and
  tensorlean-paper.html (+2562px at HEAD @375px -> clean; its 1600px overflow was
  already cleared by the earlier in-flight block).
- Full checker sweep (researchagent-check-html --widths 375,1600) over all 112 files:
  0 non-asset failures. Remaining failures are console errors for missing external
  assets in 22 reference files (136 ERR_FILE_NOT_FOUND + 6 ERR_INVALID_URL); the file
  set is identical to HEAD (verified) — pre-existing gap: archived copies reference
  remote images (GitHub/arXiv/Wikipedia media) and protocol-relative URLs that are not
  vendored. Left unfixed by design (archived verbatim copies; fetching remote binaries
  is out of scope for this directive).
- Carried gap closed: notes/trainium-arch.html + notes/txverify.html (overflow at 375px,
  deferred here from the isagent round) now PASS at 375/1600px.

## 2026-12-12 09:05 UTC — doubleagent-pass verification (container agent)

- Adversarial verification pass over this subproject's rescan claims (root PROGRESS.md
  2026-12-12 02:10 UTC entries), re-measured against primary sources: 112/112 notes+references
  files swept at 375/1600px -> 0 non-asset failures; console errors exactly 136
  ERR_FILE_NOT_FOUND + 6 ERR_INVALID_URL across the documented 22 references files (pre-existing
  gap, unchanged from HEAD, remote images deliberately not vendored — recorded as gap, not a
  defect); 0 stray stranded-attribute text nodes; anchor restoration confirmed against HEAD
  (leandojo-v2 0->15 ids, sparkle 0->1, clafer-compiler-lean 0->1); 0 unresolved in-page anchors.
- No new findings; no fixes required. Gap above remains honestly recorded.

## 2026-12-13 — append-only correction (FULL-REGENERATE run, attempt 2)

- The deliverable table's "index.html is a byte-identical copy of the findings report" line is
  true at HEAD but no longer describes the working tree: the cross-project convention (established
  2026-12-12 and applied in all projects with a dated copy) puts a single back-link paragraph
  (<- Back to main report -> index.html) in the DATED copy only; tensorverify/index.html (main)
  carries none. Verified this run: the dated findings copy differs from index.html by exactly that
  one line (diff line 194). Not a defect; recorded so the table is not read as a regression.
- Back-link/parser audits this run: 263 tracked HTML (excl. git-repos) — 0 duplicate ids,
  0 unresolved in-page anchors on mains; broken local hrefs confined to the documented archival
  references class (broken-href sets proven identical to HEAD for all 57 references files);
  back-link-signal absence = 21 files, all documented exclusion classes (17 intermediate
  fragments + 3 canonical mains + panel_b).

## 2026-12-15 — TensorLean container run reproduced (logged); AMD 780M plan re-ordered SPIR-V-first

- Ran the TensorLean proof-checking image (`localhost/tensorlean-lean:4.34.1`, CPU-only podman,
  repo mounted at /workspace, `LAKE_JOBS=2` to hold memory down) on the checkout at
  /home/emchan/TensorLean (commit 6d255d5, branch main): stage 1 mathlib cache re-fetched 8,908
  files; stage 2 `lake build` (lean/) = **4,020 jobs, success**; stage 3 `lake build` (specs/) =
  **2,690 jobs, success**. 0 errors, no `sorry`, 3,065 linter warnings in the core build (1
  deprecation warning in specs) — matches README-tensorlean.md. Logs:
  TensorLean/logs/{11-mathlib-cache,12-lean-build,13-specs-build}.log.
- AMD 780M (gfx1103, RDNA3, wave32, WMMA) implementation plan re-ordered per user request:
  **SPIR-V / Vulkan-compute semantics first**, AMDGPU gfx1103 ISA semantics second. Rationale
  (see notes/spirv-vulkan-formal-verification.md): SPIR-V has a documented memory model and is
  the realistic execution path on a 780M (Vulkan) while ROCm support for gfx1103 is recent;
  the tensor-level spec layer is shared either way. The SPIR-V → gfx1103 lowering stays an
  explicit trust boundary (the PTX → SASS analogue), so AMDGPU semantics remains the
  full-assurance step, not a replacement.

## 2026-12-15 (cont.) — target set widened: AMD 8060S + NVIDIA GTX 1080; SPIR-V kept first

Per user request, the bring-up target set now considers three GPUs:

- **Radeon 780M (`gfx1103`, RDNA3, 12 CU, wave32, WMMA)** and **Radeon 8060S (`gfx1151`,
  RDNA 3.5, Strix Halo, 40 CU, up to 2.9 GHz, LPDDR5x-8000 up to 128 GB unified)** share the
  wave32/WMMA model, so one RDNA3-family semantics plus a 3.5 delta serves both. The 8060S is
  the stronger AMD bring-up target (public RDNA 3.5 ISA guide; real ROCm presence: hwaccel
  gfx1151 CI jobs, sglang gfx1151 kernels), while the 780M stays the smaller first
  instantiation. The 8060S's 128 GB unified memory also removes the tight-memory constraint
  if development moves to that machine.
- **NVIDIA GTX 1080 (`sm_61`, Pascal, no tensor cores)**: same virtual PTX ISA as TensorLean's
  current target but an older microarchitecture. PTX-level proofs transfer in principle; the
  deltas are pre-Volta memory-consistency guarantees (the PTX formal memory model is scoped
  to sm_70+ `[check]` against PTX ISA 9.5), no `mma.sync`/`cp.async`/TMA (so the production
  tensor-kernel suite cannot run on it), and current CUDA toolchain support for sm_61
  `[check]`. Useful as a low-end soundness/abstraction check on simple kernels, not for
  reproducing FA/DeepGEMM results.
- **SPIR-V-first is strengthened by this set**: SPIR-V/Vulkan compute is the only single ISA
  path shared by all three GPUs (and the RTX 3060 present on this host), and it has the
  documented Vulkan memory model. The SPIR-V → vendor-ISA lowerings (radv for AMD, NVIDIA's
  Vulkan compiler) remain explicit trust boundaries, so AMDGPU (RDNA3/3.5) and PTX semantics
  stay the full-assurance steps.
- Suggested order: (1) SPIR-V subset + small GEMM/attention specs; (2) AMDGPU RDNA3 →
  RDNA 3.5 semantics for gfx1103/gfx1151; (3) PTX sm_61 transfer check; (4) CDNA3/CDNA5
  (MI300X/MI455X) later, since MFMA/wave64 differ beyond the shared AMDGPU state model.
- No hardware for any of the three is on this host (Intel UHD 630 + RTX 3060 only):
  compilation can run here; execution/trace validation needs those machines.

## 2026-12-15 (cont.) — SPIR-V mock-up Phase 1 delivered

- TensorLean branch `spirv-port-attempt` in /home/emchan/TensorLean (local commits only):
  `2e7c579` architecture assessment + single-invocation skeleton, `dc18e4b` workgroup
  semantics (`lean/PtxSem/Spirv/Workgroup.lean`: invocations sharing one memory, barrier
  rounds with arrival/release, explicit schedules; proved round bookkeeping, last-arrival
  release, memory-preservation and write-visibility lemmas, and a concrete two-invocation
  store/barrier/load example that loads the stored value).
- Verified: `LAKE_JOBS=2 lake -d lean build` → success (4024 jobs); no sorry/admit; axiom
  check gives propext (plus Quot.sound on the barrier lemmas), no sorryAx. Limits recorded
  in TensorLean/SPIRV_PORT.md §7: no Vulkan memory model (availability/visibility), no
  subgroup scopes, no caches, schedule-driven progress only.
- Phase 2 subset (commit `3226475`): `lean/PtxSem/Spirv/Vulkan.lean` adds scope/semantics
  enforcement (`barrierOrdersWorkgroup`; atomics carry resolved scope/semantics and
  `AtomicOrders` classifies them), an instrumented event log over the workgroup semantics
  (`vstep_wg`: instrumentation never changes the state), happens-before as the closure of
  program order + barrier order, and the first DRF-style lemma
  (`raceFree_of_barrier_separated`) with a concrete store/barrier/load HB example.
  Build: success (4025 jobs); axioms propext (+ Quot.sound on the decide examples), no sorryAx.
- Phase 2 completion + Phase 3 start (commit `8c8a164`): `Vulkan.lean` adds Vulkan
  availability/visibility predicates (`makesAvailable`/`makesVisible`, with
  `makesAvailable_orders`), atomic synchronizes-with edges folded into happens-before, and
  the extended DRF lemma `raceFree_of_barrier_or_sync_separated` (concrete `example_sync` /
  `example_hb_sync`). `Symbolic.lean` starts the SPIR-V symbolic engine (`SymExpr`, `SymVal`,
  `SymRegs`, `Match`) with step soundness for `OpIAdd` (`symIAdd_sound`). Build: success
  (4026 jobs); axioms propext (+ Quot.sound on decide examples), no sorryAx.
- Phase 3 extension (commit `5691cb8`): `Symbolic.lean` now has symbolic memory (`SMem`,
  `Match` over registers and memory) with step soundness for `OpLoad`/`OpStore`, generalized
  integer-op soundness (`symIBin_sound`: `OpIAdd`/`OpISub`/`OpIMul`), and a first merge lemma
  (`SymVal.merge_int_sound` via `ite_eval_correct`). Build: success (4026 jobs); axioms
  propext (+ Quot.sound on decide examples), no sorryAx.
- Phase 3 merge soundness (commit `a54d621`): `Symbolic.lean` adds `SymRegs.merge` (register
  file merged under a path condition into `ite` expressions) and `merge_matchRegs_sound`
  (if both symbolic files match the same concrete configuration, so does the merge), plus
  `SymVal.merge_int_or_none`. Build: success (4026 jobs); axioms propext, no sorryAx.

## Queued tasks / notes (2026-12-15, user request)

- **Task (done 2026-12-17): map Vulkan SPIR-V back to the original PTX.** For the
  kernels under study, establish the SPIR-V → PTX correspondence (translation validation
  or a documented semantic mapping) so the new SPIR-V semantics can be connected to
  TensorLean's existing PTX semantics.
  *Done:* `SPIRV_PORT.md` §3.1 tabulates the instruction-level
  correspondence for the whole modeled subset at three levels
  (expressions via `SymExpr.toTerm`/`toTerm_eval`; instructions via
  the per-op `sym*_sound` + `*_matchTerms` square, row by row with the
  honest gaps — div/mod/comparisons outside the eval fragment,
  floats/composites frame-only; programs via the step simulation) and
  `lean/PtxSem/Spirv/Correspondence.lean` carries the machine-checked
  translation-validation witness `prog_translation_validates` — the
  example kernel computes `16` in both the SPIR-V and PTX-term
  readings (`prog_computes` + `prog_result_toTerm_eval`, an instance
  of the general bridge).
- **Note (done 2026-12-17): look into verifying the Vulkan Flash Attention kernel in
  GGML** (ggml-vulkan backend) against the SPIR-V semantics. *Investigated — findings below
  (2026-12-17): does not fit the current subset as-is (loops/back-edges, access chains,
  GLSL.std.450 exp/tanh, subgroup ops, integer dot product, quantized dequant paths);
  memory-model/barrier structure and straight-line arithmetic slices do fit.*
- **Task (done 2026-12-17): create `SPIR-V-port-summary.html`** — delivered at
  `tensorverify/SPIR-V-port-summary.html` (21 KB, self-contained, well-formed: 0 parse
  errors, table totals cross-checked against the source files: 806/347/101); covers
  what/why, the three-layer methodology, the three verification gates (build/no-sorry/
  axiom census in plain English), results (memory-model clause list, instruction
  coverage, PTX correspondence, counted tables), the honest gaps incl. the ggml FA
  verdict, and a reproduce-it section. Original request: a Feynman-style,
  college-freshman-level explanation of the SPIR-V port: what the port is and why it
  exists, the methodology (log-axiomatic mock-up model + clause-by-clause mechanisation of
  the Vulkan 1.3 spec text + container-pinned builds), how the proofs are verified
  (kernel type-checking via `lake build`, no `sorry`/`admit`, `#print axioms` census), and
  the results so far (which memory-model clauses are covered, verified theorem/structure
  counts, and the honest list of remaining gaps). Plain-language analogies, no jargon
  unexplained; deliverable name as given: `SPIR-V-port-summary.html`.
- Float semantics (commit `9d28c5c`): `floatBin` in `Semantics.lean` now computes exact
  IEEE-754 add/sub/mul for 16/32/64-bit formats by reusing TensorLean's shared numeric core
  (decode → exact ℚ operation → round-to-nearest-even → encode; NaN results are the
  canonical quiet NaN; division still stubbed); lemmas `floatBin_emod_x`/`floatBin_emod_y`
  and `floatBin_range`. `Symbolic.lean` adds `MatchFloat`, `SymRegs.symFAdd` and
  `symFAdd_sound` (OpFAdd step soundness). Build: success (4026 jobs); no sorryAx; no
  sorry/admit.
- Path conditions (commit `3dbb64e`): `Symbolic.lean` adds `SymCond` (`nz`/`eq`),
  `PathCond`, `Holds`, the path-carrying `SymState`, `SymState.branch`, `MatchWith`, and
  branch/merge soundness (`holds_branch_true`/`holds_branch_false`, `merge_state_sound`,
  `merge_branches_sound`). Build: success (4026 jobs); axioms propext, Classical.choice,
  Quot.sound (classical reasoning, no sorryAx).
- Path-carrying steps (commit `f58ead3`): `SymState.step`/`stepRegs`/`stepMem`, `step_path`
  (straight-line instructions leave the path unchanged), and `MatchWith` soundness per
  instruction (`step_ibin_sound`, `step_load_sound`, `step_store_sound`, `step_fadd_sound`
  via `MatchRegs.setFloat`/`MatchFloat.setFloat`). Build: success (4026 jobs); axioms
  propext, Classical.choice, Quot.sound; no sorryAx.
- Floats in Match + simplification (commit `90bc57a`): `MatchRegs` now includes `MatchFloat`
  as its third component, so `symFAdd_sound` and `step_fadd_sound` conclude the full
  `Match`/`MatchWith` (no separate float hypothesis). Added the sound constant-folding pass
  `SymExpr.simplify` (`foldAdd`/`foldSub`/`foldMul`) with `SymExpr.eval_simplify` (eval
  preserved). Build: success (4026 jobs); axioms propext, Classical.choice, Quot.sound; no
  sorryAx.
- Simplified steps + reads-from (commit `71a68fa`): `SymState.simplify`,
  `MatchRegs.simplify`/`simplify_matchWith_sound`, `SymState.stepSimp` with simplified
  step soundness for ibin/load/store/fadd. `Vulkan.lean`: `ReadsFrom` (earlier write to the
  location a load reads) is now an edge in happens-before (`hb_of_readsFrom`), and
  `raceFree_of_separated` extends the DRF lemma to barrier/sync/reads-from separation.
  Reads-from is an approximation (no values or last-write tracking); atomic coherence
  still unmodelled. Build: success (4026 jobs); no sorryAx.
- Atomic coherence subset (commit `3a1a0e2`): `AtomicCoherent` (location order for atomics +
  hb consistent with log order), with `atomic_before_of_coherent`,
  `before_of_hb_of_coherent`, `Ev.before_asymm` and `coherent_atomic_hb_antisymm` proved;
  `Conflict` now excludes atomic-atomic pairs, so `raceFree_of_separated` is re-checked in
  the refined model. Build: success (4026 jobs); axioms propext/Quot.sound; no sorryAx.
  Remaining: values in reads-from and the full mo/rf/hb interaction.
- Pointer-valued memory (commit `8e641b2`): `SymVal.concrete`/`MatchVal` cover integer,
  pointer and float values; `MatchMem` matches all of them uniformly; `symLoad_ptr_sound`
  and `symStore_ptr_sound` prove load/store soundness for pointer values. Build: success
  (4026 jobs); axioms propext, Classical.choice, Quot.sound; no sorryAx. Pointer
  addresses remain concrete.
- Float division (commit `df0dee3`): `floatCore` now models `OpFDiv` with the shared
  `FP.div` (an exact-zero divisor takes the positive-zero convention since the exact-value
  model has no signed zero); `Symbolic.lean` adds `SymExpr.fdiv`, `SymRegs.symFDiv` and
  `symFDiv_sound`/`step_fdiv_sound`/`stepSimp_fdiv_sound`. Build: success (4026 jobs);
  axioms propext, Classical.choice, Quot.sound; no sorryAx.
- Pre-simplified operand steps (commit `13a5af2`): `SymState.stepPre` simplifies the
  register file first, then executes; `stepPre_ibin_sound`, `stepPre_load_sound`,
  `stepPre_store_sound`, `stepPre_fadd_sound`, `stepPre_fdiv_sound` prove `MatchWith`
  soundness with preconditions stated on the simplified state. Build: success (4026 jobs);
  axioms propext, Classical.choice, Quot.sound; no sorryAx.
- Symbolic pointer addresses (commit `a8827ce`): `SymVal.ptr` now carries a `SymExpr`
  address; memory is a newest-first write list (`SMem.concrete`, `MatchMem` as memory
  equality); `SMem.load_concrete` proves a load reads the newest write at the address under
  the `SMem.Stable` no-alias side condition; `symLoad_sound`, `symLoad_ptr_sound` and the
  general `symStore_sound` (any stored value) are re-proved. Build: success (4026 jobs);
  axioms propext, Classical.choice, Quot.sound; no sorryAx. Remaining: a full symbolic-array
  theory instead of the Stable side condition.
- OpSelect / branching (commit `5628a21`): `OpSelect` in the syntax and `exec`,
  `SymExpr.emod` (width-truncated condition), `SymRegs.symSelect` and
  `symSelect_sound` (merged `ite` follows the concrete branch, via `MatchRegs.upd`), plus
  `holds_select_true`/`holds_select_false` tying the two outcomes to the `nz`/`eq` path
  conditions of `SymState.branch`/`merge_branches_sound`. Build: success (4026 jobs);
  axioms propext, Classical.choice, Quot.sound; no sorryAx.
- Select in the step engine (commit `34a35ff`): `.select` added to `SymRegs.stepRegs`,
  with `step_select_sound`, `stepPre_select_sound` and `stepSimp_select_sound` proved
  from `symSelect_sound`. Build: success (4026 jobs); axioms propext, Classical.choice,
  Quot.sound; no sorryAx.
- SymTerm bridge started (commit `e6e518b`): `Bridge.lean` defines `SymExpr.Supported` and a
  partial translation `SymExpr.toTerm` into `PtxSem.Symbolic.SymTerm` (width-reduced
  constants, `Var.param` variables, PTX `ibin` arithmetic, `unknown` otherwise). The first
  soundness lemma is NOT proved: `SymTerm.eval`/`Fn2.eval` are not `@[expose]`d, so they do
  not reduce in tactic proofs across the module boundary (needs an upstream `@[expose]` or a
  restatement via exported metatheory lemmas). Build: success (4027 jobs); no sorryAx.
- SymTerm bridge soundness (commit `06018dd`): exposed `Fn2.eval`/`SymTerm.eval` with
  `@[expose]` (module visibility only; the whole-section variant broke `private` helpers in
  SymTerm.lean and was reverted), then proved `SymExpr.toTerm_eval` (and helper
  `fn2_eval_ibin_unsigned`): for the supported subset, `SymTerm.eval` agrees with
  `SymExpr.eval` modulo the integer width. Axioms propext/Classical.choice/Quot.sound; no
  sorryAx. Full-library rebuild launched to confirm the exposure change.
- Register-level bridge (commit `0d79fd2`): `SymVal.toTerm`, `MatchTerms` (a term file
  realizes the SPIR-V register file) and `symIBin_matchTerms` (the correspondence is
  preserved by a symbolic integer-binary step); the PTX side is modelled as a function
  `Id → SymTerm`, an abstraction of the real `SymRegs` hash map. Axioms: propext; no sorryAx.
- Real-`SymRegs` bridge (commit `89b360e`): `MatchTermsMap` and `symIBin_matchTermsMap`
  restate the register correspondence against `PtxSem.Symbolic.SymRegs` (hash map), using
  `@[expose]`d `SymRegs.get`/`SymRegs.set` (module visibility only) and the local
  `symRegs_get_set`/`symRegs_get_set_ne` lemmas. Axioms propext/Classical.choice/Quot.sound;
  no sorryAx.
- OpSNegate (commit `e950ce6`): ninth instruction form - syntax + `exec`, `SymRegs.symNeg`
  and `symNeg_sound`, with `step_neg_sound`/`stepPre_neg_sound`/`stepSimp_neg_sound` in the
  step engine. Axioms propext/Classical.choice/Quot.sound; no sorryAx. Full-library rebuild
  relaunched after the change.
- Path-sensitive memory (commit `27ef399`): `SMem.loadPaths` returns each possible load
  value with its path condition (`e' = ae` / `e' ≠ ae` per newer write, other storage
  classes skipped), and `SMem.loadPaths_concrete` proves every outcome is the concrete
  value when its path holds (address nonnegativity still assumed). This replaces the
  no-alias half of `SMem.Stable` at the memory level; it is not yet threaded through the
  symbolic state/instruction steps. Axioms propext/Classical.choice/Quot.sound; no sorryAx.
- Path-sensitive loads through the state (commit `b7a72df`): `SymState.loadPaths` yields one
  state/memory outcome per path (`pc ++ st.path`), and `symLoadPaths_step_sound` proves each
  outcome sound: if its path holds, the loaded register matches the concrete `OpLoad`
  result (with `Holds.append`). Axioms propext/Classical.choice/Quot.sound; no sorryAx.
  The general step engine still uses `SMem.Stable`.
- Path-sensitive step variant (commit `73d88fe`): `SymState.stepPaths` (loads yield the
  `loadPaths` outcomes, other instructions the ordinary step), `stepPaths_load_sound` and
  `stepPaths_not_load`. Axioms propext/Classical.choice/Quot.sound (propext/Quot.sound for
  the non-load lemma); no sorryAx.
- OpCopyObject + full stepPaths coverage (commit `08ab5b1`): tenth instruction form
  (`copy` in syntax/`exec`, `SymRegs.symCopy`, `symCopy_sound`,
  `step_copy_sound`/`stepPre_copy_sound`/`stepSimp_copy_sound`), and path-sensitive step
  soundness for every instruction via `stepPaths_sound_of_step` (`stepPaths_ibin_sound`,
  `stepPaths_store_sound`, `stepPaths_fadd_sound`, `stepPaths_fdiv_sound`,
  `stepPaths_select_sound`, `stepPaths_neg_sound`, `stepPaths_copy_sound`; loads use
  `stepPaths_load_sound`). Axioms propext/Classical.choice/Quot.sound; no sorryAx.
- Full-library confirmation: `lake -d lean build` → **Build completed successfully
  (4027 jobs)**, exit 0, on the current tree (after the SymTerm/SymRegs exposure
  changes). The earlier "build failed" was overlapping Lake processes in one build
  directory, not a code error (a clean rerun passed with no error lines).
- Modification-order reads-from (commit `262332d`): `ReadsFrom` now also requires
  that no write to the read's location lies between the source and the read
  (`ReadsFrom.no_write_between`), and `SameLoc` moved to the shared event section. Axioms:
  propext; no sorryAx.
- OpUConvert (commit `3c858e2`): eleventh instruction form (`uconvert` in syntax/`exec`,
  `SymRegs.symUConvert` via `SymExpr.emod`, `symUConvert_sound`, plus step, pre-simplified,
  post-simplified and path-sensitive wrappers). Axioms propext/Classical.choice/Quot.sound;
  no sorryAx.
- OpShiftLeftLogical (commit `1bd647b`): twelfth instruction form (`shl` in syntax/`exec`,
  `SymExpr.shl`, `SymRegs.symShl` with the exponent reduced modulo its operand width,
  `symShl_sound` via `pow_two_emod`/`mul_pow_two_emod`, and the four wrapper levels).
  Full-library build after the change: success (4027 jobs, exit 0); axioms
  propext/Classical.choice/Quot.sound; no sorryAx.
- Reads-from coherence (commit `bb23cb7`): `rf_not_hb_back` - a read cannot happen-before
  the write it reads from - derived from `AtomicCoherent`, `Ev.before_asymm` and
  `before_of_hb_of_coherent`. Full-library build: success (4027 jobs, exit 0); axioms
  propext/Quot.sound; no sorryAx.
- hb antisymmetry (commit `6db167a`): `hb_antisymm_sameLoc` extends the antisymmetry
  result from atomics to any two distinct accesses at one location (from `AtomicCoherent`,
  `Ev.before_asymm` and `before_of_hb_of_coherent`). Full-library build: success (4027
  jobs, exit 0); axioms propext/Quot.sound; no sorryAx.
  Note: pointer addresses in `SymVal.ptr` are already symbolic (`SymExpr`) since the
  write-list memory change (`a8827ce`); that earlier item is closed.
- Load-path characterization (commits `b5bbabc`, `2bac37d`): `SMem.loadPaths_nil_iff` -
  the path-sensitive load has no outcome exactly when no write targets the read's storage
  class (so such a read gets initial memory). The design question for making the default
  engine path-sensitive (relational step or a fresh symbolic value plus valuation update)
  is recorded as SPIRV_PORT.md §6 item 11. Full-library build: success (4027 jobs, exit 0);
  axioms propext/Quot.sound; no sorryAx.
- Path-sensitive default load step (commit `945d898`): `SymState.loadStep` returns the
  `loadPaths` outcomes, or - when no write targets the read's storage class - one outcome
  binding the result to zero (initial memory). `loadStep_sound` proves every outcome sound
  if its path holds, given nonnegative addresses and zero initial memory. Full-library
  build: success (4027 jobs, exit 0); axioms propext/Classical.choice/Quot.sound; no sorryAx.
- Load-model relationship (commit `93ec708`): `SMem.load_mem_loadPaths` - under
  `SMem.Stable`, every syntactic load result is a path-sensitive outcome whose path
  condition holds, so the Stable-based load theorem is a branch of the path-sensitive one
  (the retirement-by-derivation option; the old theorem is kept, not deleted). Full-library
  build: success (4027 jobs, exit 0); axioms propext/Classical.choice/Quot.sound; no sorryAx.
- Path-sensitive default load (commit `16e1c8d`): `SymState.step`'s load case now takes the
  first `loadPaths` outcome (path extended); the `stepRegs` load branch was removed and
  `step_load_sound`/`stepPre_load_sound`/`stepSimp_load_sound` were re-proved path-based
  (requiring the outcome path to hold); `step_path` is now stated for non-load
  instructions. The `SMem.Stable`-based load survives only as a library theorem.
  Full-library build: success (4027 jobs, exit 0); axioms
  propext/Classical.choice/Quot.sound; no sorryAx.
- Value-aware reads-from (commit `7226bd7`): `Ev` carries `val : Option Int` (written value
  for stores, read value for loads, recorded by `stepEvents` via `accessKinds`), and
  `ReadsFrom` requires the read to observe the write's value (`e2.val = e1.val`) in addition
  to same location, no intervening write and log order. `raceFree_of_separated`,
  `hb_of_readsFrom` and `rf_not_hb_back` re-proved; atomics still record no value.
  Full-library build: success (4027 jobs, exit 0); no sorryAx.
- Atomic event values (commit `00bf183`): `accessKinds` records the pre-operation
  value an atomic reads, so `Ev.val` covers stores (written value), loads (read value) and
  atomics (old value); `raceFree_of_separated` and `rf_not_hb_back` re-checked.
  Full-library build: success (4027 jobs, exit 0); no sorryAx.
- Total log order (commit `c60aab6`): `Ev.before_total` - log order is total on distinct events of a duplicate-free log (the modification order a memory model assumes). Full-library build: success (4027 jobs, exit 0); axioms propext; no sorryAx.
- Write-write/rf-mo coherence (commit `c60aab6`): `SameLoc.trans`, `ww_coherence`
  (hb-ordered distinct writes at one location follow modification order) and `rf_mo` (a
  write that hb-follows the source of a read cannot intervene before that read) proved in
  `Vulkan.lean`. Full-library build: success (4027 jobs, exit 0); axioms propext (no sorryAx).
- Read-write/from-read coherence (commit `72fee9a`): `rw_coherence` (a write hb-after a
  read is mo-after the read's source) and `fr_coherence_hb` (a write hb-before a read is
  mo-before the read's source), both under a duplicate-free log and coherence; uses
  `Ev.before_total`/`ReadsFrom.no_write_between`. Full-library build: success (4027 jobs,
  exit 0); axioms propext/Quot.sound; no sorryAx.
- Step-level SymTerm bridge (commits `a2adf42`, `6304873`): lifted `MatchTerms`/`MatchTermsMap`
  ibin correspondence to the actual path-carrying `SymState.step`/`stepRegs` engine
  (`stepRegs_ibin_matchTerms`, `step_ibin_matchTerms`, and `*Map` forms) in
  `lean/PtxSem/Spirv/Bridge.lean`. Full-library build: success (4027 jobs, exit 0);
  axioms propext/Classical.choice/Quot.sound (no sorryAx).
- SymTerm bridge for copy (commit `47e6a68`): `symCopy_matchTerms`/`step_copy_matchTerms`
  and `*Map` forms preserve the `MatchTerms`/`MatchTermsMap` correspondence across
  `OpCopyObject` in the path-carrying `SymState.step`. Full-library build: success (4027
  jobs, exit 0); axioms propext/Classical.choice/Quot.sound; no sorryAx.
- ReadsFrom well-formedness (commit `9d9f3dd`): `ReadsFrom.src_mem`, `ReadsFrom.read_mem`,
  `ReadsFrom.src_before_read` in `Vulkan.lean`. Full-library build: success (4027 jobs,
  exit 0); axioms propext; no sorryAx.
- Read-read coherence (commit `aa7119b`): `rr_coherence` (CoRR) - two hb-ordered reads
  from different writes to the same location observe sources in modification order.
  Full-library build: success (4027 jobs, exit 0); axioms propext/Quot.sound; no sorryAx.
- Barrier symbolic soundness (commit `459e77e`): `step_barrier_sound`,
  `step_controlBarrier_sound`, `step_memoryBarrier_sound` (single-invocation no-op
  semantics) in `Symbolic.lean`. Full-library build: success (4027 jobs, exit 0); axioms
  propext/Classical.choice/Quot.sound; no sorryAx.
- Return symbolic soundness (commit `6d5e350`): `step_return_sound` for `OpReturn`
  (status-only change; MatchWith regs/mem/path preserved). Full-library build: success
  (4027 jobs, exit 0); axioms propext/Classical.choice/Quot.sound; no sorryAx.
- SymTerm frame for uconvert/neg (commit `7ee5b1e`): `step_uconvert_matchTerms_frame` and
  `step_neg_matchTerms_frame` preserve `MatchTerms` on non-destination registers across
  `OpUConvert`/`OpSNegate` path-carrying steps. Full-library build: success (4027 jobs,
  exit 0); axioms propext; no sorryAx.

## 2026-12-16 — log backfill: TensorLean commits `432ea1a`…`8ae3893` (grouped)

Backfill of the ~100 local `spirv-port-attempt` commits landed after `7ee5b1e` (none
pushed). Verified state at `8ae3893`: `LAKE_JOBS=2 lake -d lean build` → **Build
completed successfully (4027 jobs)**, exit 0; `grep -R "sorry\|admit" lean/PtxSem/Spirv/`
→ no matches; sampled `#print axioms` on landed SPIR-V theorems → only
propext/Classical.choice/Quot.sound, no sorryAx.

- Symbolic bitwise ops (`56383d2`, `f959c61`, `8b3a489`, `2dfa4cb`): `SymExpr`
  band/bor/bxor via `Nat.land`/`lor`/`xor`, `symIBin_bitwise_sound`, bitwise
  `SymExpr.Supported`/`toTerm_eval` and `MatchTerms` correspondence.
- Simplification operand-read integration (`a413a1b`, `ddfbbfa`, `a2f927d`, `24aaa8b`,
  `0fa0f7c`, `3e03ac8`): `SymExpr.simplify`/`SymVal.simplify` threaded into ibin/neg,
  fadd/fdiv, uconvert/sconvert, select/shl and copy operand reads;
  `SymRegs.stepRegsSimp`/`SymState.stepPre` with `stepPre_regs_eq_stepRegsSimp`.
- Path-carrying memory theory (`74d4a3a`…`05a6a63`, `2962637`): load/store path
  properties (same/diff address, diff storage class), `loadStep` mem preservation and
  degenerate-pointer property, `loadPaths_path_mono`, store-then-load symbolic/concrete
  properties, non-store step/path memory invariants.
- Named Vulkan bundles (`4581959`, `ad297da`, `86d20c6`, `226f3f7`, `6a6ae37`, `26eae8f`,
  `0bb8763`, `94c10cd`, `796d0cd`): `VulkanAxiomSubset` + `Consistent` log predicate,
  named projections (mo/rf/sc-per-location/CoWW/CoRW/CoWR/CoRR), hb/mo interaction
  projections, coherence no-cycle bundle packaged on `Consistent`.
- OpSConvert end-to-end (`3d5f6e2`): syntax/exec/symbolic soundness (step/stepSimp/
  stepPre/stepPaths) + bridge frame.
- Simplification bridge semantic recovery (`c3b00f9`, `8ae3893`): eval-level commuting
  (`SymExpr.simplify_supported`, `SymExpr.toTerm_simplify_eval`) and original-rf-shaped
  semantic recovery (`ibin/neg/copy_simplified_term_sem_eq_original`); register-level
  structural original-rf recovery was still open (now in scope — see below).
- `SPIRV_PORT.md` §7 updated honestly (`5e23e52`).

## 2026-12-16 — §7 scope decision: maximal scope on all four gaps (user)

User selected the maximal option for each SPIRV_PORT.md §7 structural gap:

1. **Full Vulkan memory model** (1B): encode the relevant Vulkan memory-model
   axioms/interactions (scopes, storage classes, availability/visibility chains,
   synchronizes-with variants, RMWs, fences/barriers) and prove the standard
   interaction/litmus theorems.
2. **Full symbolic-array theory** (2B): first-class symbolic array/memory model
   (select/store arrays, aliasing rules) with equivalence to `SMem` and
   symbolic-exec equivalence theorems.
3. **Structural original-rf recovery** (3B): refactor the bridge so the register-level
   correspondence recovers original-rf-shaped terms structurally/equationally, not only
   semantically.
4. **Broad ISA push** (4C): keep adding ops/control flow toward real kernels.

Work sequence (dependency order): (2) symbolic-array theory → (3) structural original-rf
recovery → (1) full Vulkan memory model → (4) broad ISA push. Each increment lands as a
verified local commit on `spirv-port-attempt` (never pushed), with build + sorry/admit
grep + axiom checks recorded here.

- Symbolic-array theory (commit `602a94a`, TensorLean `spirv-port-attempt`): new
  `lean/PtxSem/Spirv/SymArray.lean` — first-class `SArray` (select/store laws,
  `read_write_*`, frame, `write_write_same`, `write_comm`), pointwise `SArray.Equiv`
  and path-conditioned `SArray.EqUnder`, aliasing rule `EqUnder.write_alias`/
  `write_alias_addr`, concrete-address bridge `SMem.toArray` with
  `toArray_concrete` and `MatchMem.toArray_eq`, syntactic view `SMem.symView` with
  store/load laws and `SMem.Equiv`, and concrete/path-conditioned equivalence
  (`SMem.concrete_store_alias`, `SMem.EqUnder`, `of_arrayEqUnder`). Verified:
  `lake -d lean build PtxSem.Spirv.SymArray` exit 0; full `lake -d lean build` →
  `Build completed successfully (4028 jobs)`, exit 0; `grep -R "sorry\|admit" lean/PtxSem/Spirv/`
  → no matches; `#print axioms` on `toArray_concrete`/`MatchMem.toArray_eq`/
  `concrete_store_alias`/`concrete_store_alias_under_path`/`EqUnder.of_arrayEqUnder`/
  `SArray.write_comm`/`SArray.EqUnder.write_alias` → only
  `propext`/`Classical.choice`/`Quot.sound`, no `sorryAx`. 
- Vulkan memory-model axiom layer (commit `f7960e2`, TensorLean `spirv-port-attempt`):
  extended `lean/PtxSem/Spirv/Vulkan.lean` with an explicit scope lattice/inclusion
  (`Scope.rank/le`, antisymmetry/transitivity), storage-class/scope compatibility,
  RMW atomicity (`Ev.isRMW`, `RMWAtomicity` derived from `ReadsFrom.no_write_between`),
  availability/visibility chains (`AvailabilityChain`/`VisibilityChain`/`AvailableVisible`
  with `AvailableVisible.to_hb`), location-order `LocOrd`, and a named
  `VulkanMemoryModel` axiom bundle (nodup, atomic totality, hb consistency, rf
  uniqueness/value, mo totality, SC-per-location coherence, RMW atomicity, sync-avvis)
  with projections and `VulkanMemoryModel.of_consistent` constructor. Verified:
  `lake -d lean build PtxSem.Spirv.Vulkan` exit 0; full `lake -d lean build` →
  `Build completed successfully (4028 jobs)`, exit 0; `grep -R "sorry\|admit" lean/PtxSem/Spirv/`
  → no matches; `#print axioms` on `RMWAtomicity.holds`/`AvailableVisible.to_hb`/
  `VulkanMemoryModel.{atomicCoherent,consistent,vulkanAxiomSubset,no_hb_cycle_sameLoc,availability_visibility_sound,rmw_no_intervening_write,of_consistent}`/`Scope.le_antisymm`
  → only `propext`/`Quot.sound`, no `sorryAx`. Honest residuals (stated in-file):
  no operational cache model (memory is a single function), no fairness/liveness,
  no full out-of-thin-air proof.

- Vulkan residual tightening (commit `1d1035f`, TensorLean): added explicit
  thin-air/value-origin discipline (`RfComplete`, `ValueOrigin`, `ThinAirFree`,
  `ValueOrigin.of_rfComplete`, `ReadsFrom.valueOrigin`) and a small operational
  visibility-state abstraction (`VisState`, `RespectsAvVis`, publish/observe theorems)
  bundled as `VulkanMemoryModelFull`. Verified: full build `Build completed successfully
  (4028 jobs)`, exit 0; `grep` no sorry/admit; new theorem axioms only `propext`.

- Vulkan cache/liveness tightening (commit `be6c7a1`, TensorLean): added operational
  `CacheLine`/`CacheState`/`CacheStep` transitions (localWrite/publish/invalidate/
  acquireLoad) with `releaseAcquire_makes_visible`/`releaseAcquire_observes`, and a
  minimal barrier fairness/liveness property (`FairSchedule`, `BarrierFairLiveness`,
  `barrierFairLiveness_holds` proved via `wstep_barrier_release`). Verified: full
  `lake -d lean build` → `Build completed successfully (4028 jobs)`, exit 0; no
  sorry/admit; axioms for new theorems only `propext`/`Classical.choice`/`Quot.sound`.

- Vulkan cached-step/liveness wiring (commit `154f099`, TensorLean): added
  `CWConfig`/`cacheEffect`/`cwstep` (explicit per-invocation cache state consulted by
  cached workgroup step transitions) with `cwstep_wg` projection to `wstep` and
  `cacheEffect_store_visible`/`cacheEffect_load_acquires`/`cw_release_acquire_coherence`
  visibility theorems; extended fairness/liveness with `BarrierMultiRoundLiveness`/
  `barrierMultiRoundLiveness_one` and `EventuallyScheduled`. Verified: full build
  `Build completed successfully (4028 jobs)`, exit 0; no sorry/admit; axioms only
  `propext`/`Classical.choice`/`Quot.sound` (and `eventuallyScheduled_of_fair` has no axioms).

- Vulkan multi-copy memory + infinite-schedule fairness (commit `eb44a72`, TensorLean):
  added `MCMem` (main memory + per-invocation caches) with `cacheWrite/flush/invalidate/
  cacheReadFill/readVal` and `release_acquire_coherence`/`readVal_after_cacheWrite`/
  `cacheReadFill_valid`/`flush_makes_clean`; added `MCWConfig`/`mcwstep` layered over
  `wstep` with `mcwstep_wg` projection; added `InfiniteSchedule` with `FairInfinite`/
  `WeakFairInfinite` and liveness theorems (`FairInfinite.toWeak`,
  `fairInfinite_eventually`, `fairInfinite_two`, `fairInfinite_barrier_liveness`).
  Verified: full build `Build completed successfully (4028 jobs)`, exit 0; no
  sorry/admit; axioms only `propext`/`Classical.choice`/`Quot.sound` (fairness
  theorems have no axioms).

- Vulkan simulation + stronger fairness (commit `f17b531`, TensorLean): added
  `MCMem.CoherentAt/Coherent`, `init_coherent`, `readVal_cacheReadFill_of_invalid`,
  `readVal_eq_main_of_coherent`, `flush_clean`, `simulation_read_eq_main`,
  `simulation_release_acquire` (multi-copy observations equal single-function `Mem`
  under coherence/publish-acquire), and `ScheduleProp/SafetyProp/LivenessProp`,
  `fairness_gives_liveness`, `strongFairness_iff`. Verified: full build 4028 jobs,
  exit 0; no sorry/admit; axioms only `propext`/`Quot.sound` or none.

- Vulkan canonical MCMem + clause-mechanisation increments (TensorLean commits
  `2db5e70`, `93f95a5`, `4419477`, `21260ae`, `e94fc99`, `102ab01`, `ef0b971`,
  `0a677af`): `WgConfig`/`wstep`/`vstep` now carry MCMem canonically
  (`WgConfig.mc`, `WgConfig.mem` projection); `wstep` applies cacheWrite/flush/
  cacheReadFill. Added MC bisimulation/trace projection-lifting
  (`mcwstep_*`, `runMCWg`/`runWgMem` projection/lifting) and simulation/coherence
  theorems. VulkanSpec.lean extended with theorem-level system-sync/domain/host-HB/
  private-nonprivate/shader-call-order/per-instruction avvis, shader-I/O/deallocation
  clause shapes, and Vulkan API system-sync source enumeration. Verified: full build
  `Build completed successfully (4029 jobs)`, exit 0; no sorry/admit.

- **Gap 1 status (Vulkan model):** verified log-axiomatic bundle + scope/RMW/avvis/LocOrd
  + value-origin/thin-air-free discipline + operational VisState + cache-state model
  (`CWConfig`/`cwstep`) + multi-copy cache-coherence model (`MCMem`/`MCWConfig`/`mcwstep`)
  + canonical MCMem in `WgConfig`/`wstep`/`vstep` + projection/visibility/coherence/
  simulation/bisimulation/trace-equivalence theorems + barrier/multi-round and
  infinite-schedule fairness/liveness (`strongFairness_iff`). Scope/limits (explicit):
  single-invocation `step` (Config/Mem) remains local instruction semantics; fairness
  covers modeled schedule-indexed behavior but not a complete mechanized scheduler
  framework for every possible infinite program behavior; not bit-for-bit Vulkan spec
  text mechanisation (remaining clause groups are structured/theorem-level but not
  full line-for-line spec prose/API-pipeline semantics).

- **Scheduler-completeness best effort (TensorLean commit `76c2978`):** user chose
  "try all 3 formulations and see which gets the furthest". Findings:
  (1) *Constructive round-robin fair-schedule witness* — **attempted, failed**: the
  Nat-mod arithmetic (`sched k = ⟨k % n, ...⟩`-style) proof did not close cleanly;
  recorded as a comment in `Vulkan.lean`, no theorem committed (nothing false
  shipped). (2) *Standard weak/strong fairness framework (enabled/taken)* —
  **furthest: closed**. `WeakFairness`/`StrongFairness` predicates,
  `strongFairness_implies_weakFairness`, and `fairInfinite_is_strongFairness_schedule`
  (both directions vs `FairInfinite`) all compile; this is a complete standalone
  fairness framework over enabled/taken characterizations. (3) *Infinite MC/WG trace
  + liveness over fair schedules* — **closed**: `runMCWgInf`/`runWgMemInf` infinite
  runners, `runMCWgInf_projects` (MC trace projects to WG trace at every length),
  `fairInfinite_liveness_runMCWgInf` (fair schedule ⇒ each invocation is
  eventually scheduled at any point). Verdict: (2) got furthest as a framework,
  (3) successfully ties fairness to the infinite execution trace; together they
  still do not cover *every* possible infinite program behavior (no constructive
  schedule witness, no full scheduler-model completeness), so the honest limit
  stands. Verified: full build `Build completed successfully (4029 jobs)`, exit 0;
  no sorry/admit; axioms only `propext`/`Classical.choice`/`Quot.sound` (the two
  fairness theorems have no axioms).

- **Image/texel clause group (TensorLean commit `03ba01a`):** mechanized the
  Vulkan 1.3 memory-model image/texel clauses against the spec text
  (memory-model-memory-location, memory-model-reference, memory-model-
  per-instruction-avvis image part, memory-model-private-vs-non-private
  NonPrivateTexel, memory-model-memory-semantics ImageMemory):
  `Syntax.lean` gains `StorageClass.image` and `MemorySemantics.imageMemory
  := 0x800`; `Vulkan.lean` `Scope.compatibleWith` gains an image case
  (images accessible at any scope in the subset); `VulkanSpec.lean` gains
  `IsImageAccess` (image accesses are memory locations — "buffers and images
  explicitly mapped to memory locations"), `imageAccess_nonPrivate`,
  `TreatedNonPrivate` (NonPrivateTexel bit / atomics / non-private storage
  classes force non-private treatment), `ImageMemoryApplies` (ImageMemory
  storage-class semantic), `TexelMakeAvailable`/`TexelMakeVisible`
  (per-instruction av/vis for image writes/reads: agent + reference +
  locations in scope, program-ordered; image-descriptor reference recorded
  as an API obligation field), and `TexelAvVisClause` (write made available,
  read made visible, same texel, hb-ordered). Verified: full build
  `Build completed successfully (4029 jobs)`, exit 0; no sorry/admit; axioms
  for the new theorems only `propext` (several axiom-free).

- **Allocation clause group (TensorLean commit `b610099`):** mechanized the
  Vulkan 1.3 memory-model allocation clauses (memory-model-allocation):
  newly allocated memory is zero (`VK_MEMORY_ALLOCATE_ZERO_INITIALIZE_BIT_EXT`)
  or poison (`MemInitState` + zero/poison dichotomy theorem); at allocation
  time there have been no memory operations to the allocated locations
  (`AllocationClause.fresh`, `no_mem_op_before_alloc`,
  `read_not_before_alloc`); using an initializer for a SPIR-V variable is not
  a memory operation (`init_not_memory_op`, `alloc_not_memory_op`). Required
  new clause-level event kinds `EvKind.alloc`/`EvKind.init` (neither maps to
  a memory location; `EvKind.loc` extended, av/vis shape proofs extended).
  SPIR-V initializer values recorded as an API obligation field. Verified:
  full build `Build completed successfully (4029 jobs)`, exit 0; no
  sorry/admit; axioms for the new theorems only `propext`.

- **Reference clause group (TensorLean commit `469c666`):** mechanized the
  Vulkan 1.3 memory-model reference clauses (memory-model-references):
  `RefKind` (host virtual address / descriptor / buffer range / common
  workgroup block / variable) with `StorageClass.referenceKind` classifier
  and taxonomy theorems (Image/Uniform/StorageBuffer → descriptor,
  PhysicalStorageBuffer → address range, block-decorated Workgroup → shared
  common reference, otherwise the variable itself); `Ev.refKind` +
  `refKind_image`; `aliased_block_share_locations` (Aliased block-decorated
  Workgroup variables share memory locations); `DistinctRefAvVis`
  ("two memory accesses through distinct references may require availability
  and visibility operations" — obligation field, hb-ordered). Required new
  `StorageClass.physicalStorageBuffer` constructor (+ `Scope.compatibleWith`
  case). Lean gotcha found and fixed: structure `where` fields do NOT accept
  multi-name binders (`x y : T` silently drops the second name) — fields must
  be declared one per line. Verified: full build
  `Build completed successfully (4029 jobs)`, exit 0; no sorry/admit; axioms
  for the new theorems only `propext` (one axiom-free).

- **Full shader-I/O and deallocation clauses (TensorLean commit `563c87e`):**
  mechanized the complete Vulkan 1.3 spec sentences for the two pipeline
  clause groups: `ShaderIOFullClause` (memory-model-shader-io) — a non-Vertex
  read X from an `Input` object (isRead + input-class location), a write to
  the corresponding `Output` variable (isWrite + output-class location),
  pipeline obligation (stage/generating-invocation/variable-correspondence,
  API-level), `SystemSynchronizesWith` (X system-synchronized-after the
  write), `SpecVisibleTo` (writes visible-to X) — with projection theorems
  `visible_to`, `ordered` (reads-from ⊆ hb), `to_basic` (implies the existing
  hb-shaped clause). `DeallocationFullClause` (memory-model-deallocation) —
  free event, object location set `MemLoc → Prop`, `isFree` obligation
  (vkFreeMemory or system-managed SPIR-V variable), `afterAll` over every
  location of the object — with `to_single` (specializes to the existing
  single-location clause) and `no_access_after_free`. Verified: full build
  `Build completed successfully (4029 jobs)`, exit 0; no sorry/admit; axioms
  for the new theorems only `propext`.

- **Tessellation output ordering clauses (TensorLean commit `7064c62`):**
  mechanized the Vulkan 1.3 tessellation-output-ordering clauses
  (memory-model-tessellation-output-ordering): `TessOutputOrdered` (x/y
  parameterized — barrier instances `cAX`/`cAY` as per-invocation arrive
  events at the same round, X program-ordered before the AX instance, the AY
  instance program-ordered before Y, shared execution-scope obligation) and
  `TessOutputClause` (Output-class memory ops both sides, WG-scope /
  TessellationControl obligations, `SpecLocationOrdered` conclusion,
  conditional visible-to for write/read pairs) with projection theorems
  `before`, `write_read_visibleTo`, `write_read_before`. Verified: full
  build `Build completed successfully (4029 jobs)`, exit 0; no sorry/admit;
  axioms for the new theorems only `propext` (one axiom-free).

- **Cooperative matrix clauses (TensorLean commit `4e3f269`):** mechanized the
  final normative Vulkan 1.3 memory-model section
  (memory-model-cooperative-matrix): `CoopMatrixLoadClause` — every location
  accessed by a dynamic cooperative-matrix load instance is served by some
  invocation's non-atomic load within the matrix-scope instance (obligation);
  `CoopMatrixStoreClause` — every accessed location served by a non-atomic
  store with a single serving invocation (obligation); constructors +
  `serves` projections. Cooperative-matrix instruction syntax is out of the
  subset (ISA push, gap 4), noted in the section doc. Verified: full build
  `Build completed successfully (4029 jobs)`, exit 0; no sorry/admit; axioms
  only `propext`.

- **Milestone — all normative memory-model appendix sections now have clause
  structures in `VulkanSpec.lean`:** agent, memory location, allocation,
  memory operation, reference, program-order, shader-call order, scope,
  atomics, scoped modification order, memory semantics, release sequence,
  synchronizes-with, system-synchronizes-with, private/non-private,
  inter-thread-HB, happens-before, availability/visibility (+ domain ops,
  av/vis semantics, per-instruction av/vis incl. image/texel), location-
  ordered, data race, visible-to, acyclicity (+ scoped-mod-order coherence),
  shader I/O (full), deallocation (full), tessellation output ordering,
  cooperative matrix. Remaining depth gaps (content, not sections): full
  API-level system-sync semantics enumeration, full host-HB integration,
  full shader-call-order ray-tracing semantics, image layout (outside the
  memory-model appendix), and instruction-level image/cooperative-matrix
  operations (gap 4 ISA push).

- **Still in progress (gaps 3/4 of the maximal scope):** structural original-rf bridge
  recovery (3B) and broad ISA push (4C).

## 2026-12-16 — `tensorverify/spirv/` mirror of the TensorLean port footprint

New folder `tensorverify/spirv/` mirrors every file the SPIR-V port changes in
`/home/emchan/TensorLean` (branch `spirv-port-attempt`, base: local `main` at
`d83b242`): `SPIRV_PORT.md`, all 9 `lean/PtxSem/Spirv/*.lean` modules (incl. the
in-progress `SymArray.lean`), full copies of the two touched upstream files
(`Symbolic/SymRegs.lean`, `Symbolic/SymTerm.lean`), `upstream-changes.patch`
(attribute-only `@[expose]` diff vs. the branch point), and `local-env/` (the
uncommitted container-build plumbing). Kept in sync by `spirv/sync-from-tensorlean.sh`
— run after each landed TensorLean increment, then commit here. Mirror verified
byte-identical to the source at sync time.


## 2026-12-16 — Verification protocol (how TensorLean claims are checked)

Every theorem/clause claim reported from the SPIR-V port is machine-checked,
never self-assessed:

1. **Proofs live in TensorLean** — `/home/emchan/TensorLean/lean/PtxSem/Spirv/*.lean`
   (branch `spirv-port-attempt`). A proof is a kernel-accepted term or tactic
   script; a wrong one is a compile error.
2. **Build = kernel type-checking** — `lake` is not on host PATH and memory is
   tight, so each check runs in the pinned container:
   `podman run --rm -v /home/emchan/TensorLean:/workspace -w /workspace -e LAKE_JOBS=2 localhost/tensorlean-lean:4.34.1 bash -lc 'lake -d lean build'`.
   Pass criterion: `Build completed successfully (4029 jobs)`, exit 0, no
   `^error:` lines. Lean's kernel re-checks every declaration of every module.
3. **No placeholders** — `grep -rn "sorry\|admit"` over touched files must be
   empty (a `sorry` compiles, so this alone is insufficient → check 4).
4. **Axiom census** — scratch file with `#print axioms PtxSem.Spirv.<thm>` per
   new theorem, run via `lake -d lean env lean AxChk.lean`. Acceptable:
   `propext`/`Classical.choice`/`Quot.sound` (standard Lean/Mathlib logical
   axioms; many theorems are axiom-free). Disqualifying: `sorryAx` (hidden
   `sorry`) or anything unusual.
5. **Then** local commit in TensorLean (never pushed), `spirv/sync-from-tensorlean.sh`
   mirror sync, and a researchagent `draft` push with a PROGRESS.md entry
   recording the build + axiom results.

Applied per clause group; the six groups landed 2026-12-16 (image/texel,
allocation, reference, full shader-I/O + deallocation, tessellation output
ordering, cooperative matrix) each passed all of the above.


## 2026-12-16 — Image layout transition clauses (TensorLean c0450fb)

Mechanized the Synchronization chapter's image layout transitions section
(docs.vulkan.org/spec/latest/chapters/synchronization.html,
#synchronization-image-layout-transitions) as clause structures in
`VulkanSpec.lean`, with `EvKind.layoutTransition (sc, a, oldL, newL)` and
`ImageLayout` (undefined / concrete) in `Vulkan.lean`:

- `ImageLayoutTransition` — transition event present in the log.
- `LayoutTransitionContents` — old layout must be UNDEFINED or match current
  (contents preserved vs may-discard; API-level image state as obligations).
- `LayoutTransitionInMemDep` — happens-after availability ops, happens-before
  visibility ops of the memory dependency.
- `LayoutTransitionAvVis` — writes-available-before requirement (log-level);
  automatic visibility/availability of transition writes as obligations.
- `LayoutTransitionAccessOrder` — after old-layout accesses, before new.
- `LayoutTransitionSubmissionOrder` — log order stands in for submission
  order on distinct transitions; actual-accesses and no-other-commands caveats
  as obligations.
- `layoutTransition_unordered_is_race` — transition + conflicting write
  unordered both ways yields a data race.

Verification per protocol: full `lake -d lean build` in the pinned container
`Build completed successfully (4029 jobs)`, exit 0; `grep sorry|admit` empty;
`#print axioms` on all 11 new/modified theorems: `propext` only, several
axiom-free, no `sorryAx`. Mirror synced (byte-identical).


## 2026-12-17 — Availability/visibility semantics + per-instruction av/vis (TensorLean cc617ab)

Mechanized the two remaining av/vis appendix sections of the Vulkan 1.3
Memory Model (memory-model-availability-visibility-semantics,
memory-model-instruction-av-vis) as clause structures in `VulkanSpec.lean`:

- `Scope.domainOf` — spec scope-to-domain selection (Device→shader,
  QueueFamily/Workgroup/Subgroup→their instance domains, Invocation→none;
  CrossDevice not in the spec's device-instruction list → none) with
  rfl-theorems.
- `MemDomain.rank`/`nestedIn` — domain nesting in the spec's list order
  (shaderCall at the printed position, proven not broader than
  queueFamily); `AvVisClosesUnderNesting` — the smaller-instance closure
  rule, with `avVisCloses_device_broad`.
- `ImplicitOpSandwich` + 4 theorems — program-order position of implicit
  availability/visibility operations (barrier: prior→op→instruction and
  instruction→op→later; per-instruction: write→op→later and
  prior→op→read), observable content as far→near happens-before.
- `ImplicitAvailabilityOp`/`ImplicitVisibilityOp` — barrier MakeAvailable/
  MakeVisible clauses: source/destination scopes, domain selection,
  invocation-none, and the effects (covered program-ordered writes are
  made available; released writes synchronizing with the acquire are
  visible to subsequent same-location reads — both proved by
  `write_available_of`/`read_visible_of`).
- `PerInstructionAvailability`/`PerInstructionVisibility` —
  MakePointer/MakeTexel/MakeElement Available/Visible clauses with the
  flipped sandwich; the flags themselves are obligations (not recorded by
  the mock-up's instruction semantics).
- `AvailabilityChainN`/`VisibilityChainN` — multi-element av/vis chains
  with `to_hb`; dual-scope-instance/widening obligations recorded.
- `AvVisOpsOrderedBySemantics`; `readsFrom_no_intervening_write` (the
  no-revival rule: an intervening same-location write excludes reads-from
  to the earlier write).

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 19 new theorems: only
standard axioms (`propext`, one `Classical.choice`/`Quot.sound`), several
axiom-free, no `sorryAx`. Mirror synced (byte-identical).


## 2026-12-17 — API system-sync enumeration + memory-dependency domain ops (TensorLean 8de14d3)

Mechanized the remaining system-synchronizes-with depth item and the
memory-dependency operation enumeration of the Vulkan 1.3 Memory Model
(memory-model-system-synchronizes-with,
memory-model-vulkan-availability-visibility) in `VulkanSpec.lean`:

- `ExecutionDependency` — source/destination synchronization scopes with
  the recorded obligation and log-level happens-before ordering.
- `SystemSyncFromExecDep` — the section's main clause: an execution
  dependency between A and B makes first-scope ops
  system-synchronize-with second-scope ops (`systemSyncs` projection).
- `SystemSynchronizedBefore`/`SystemSynchronizedAfter` — the appendix's
  terminology, with the after↔before swap proven (`Iff.rfl`).
- `SystemSyncSemantics` — implicit inclusion of all storage class
  semantics and `CrossDevice` scope (`crossDevice` proven).
- `SystemSyncCoverage` — the note's four covered API cases (device ops
  before a signaled primitive; waits before subsequent device ops; signals
  before waiting host ops; host ops before vkQueueSubmit) as happens-
  before obligations.
- `MemoryDependencyAvVis` — the four operations a memory dependency
  generates (host→device domain op on HOST_WRITE; availability op
  first-access-scope→device; visibility op device→second-access-scope;
  device→host domain op on HOST_READ/WRITE) plus the order-listed
  obligation; theorems that both domain ops are genuine transfers
  (src ≠ dst) and that avail/vis target/source the device domain.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 12 new declarations:
`propext` only or axiom-free, no `sorryAx`. Mirror synced (byte-identical).


## 2026-12-17 — Inter-thread-HB<SC> + host-HB integration (TensorLean bef843c)

Mechanized the full inter-thread-happens-before<SC> and happens-before
clause sets (memory-model-inter-thread-happens-before,
memory-model-happens-before) in `VulkanSpec.lean`, plus one additive bit
in `Syntax.lean`:

- `MemorySemantics.outputMemory` (0x1000 — the unused gap in the bit
  mask, matching SPIR-V's OutputMemory).
- `Ev.semOf`, `StorageClass.semBit`, `MemorySemantics.coversSC` — storage
  class semantics applicability per the spec's four flags; flagless
  classes vacuously covered (documented modeling choice).
- `Ev.memInSC`/`Ev.semIncludes` — the bullets' two side conditions.
- `ITBSetup` (system-sync relation, host relation, host-op predicate) +
  `SpecInterThreadHB` — the spec's six bullets as an inductive, including
  the guarded host bullet (bullet5) and transitivity (bullet6).
- `interThreadHB_implies_hb` — every bullet lands in `hb`;
  `interThreadHB_host_then_sync` — bullet5→bullet6 composition;
  `interThreadHB_trans`.
- `SpecHappensBeforeClause` — appendix happens-before
  (program-order ∨ ∃SC inter-thread-HB<SC>) with
  `specHappensBeforeClause_implies_hb`.
- `programOrder_trans` (needs Nodup, via `Ev.before_trans`);
  `HostHB.evRel`/`HostHB.evRel_asymm` — bullet5's host-language relation
  bridged from the existing `HostHB` strict partial order;
  `HbChainCaveat` — the no-mixed-chains obligation (hb not transitive
  across components).

Housekeeping: a leftover background script (previous session's
duplicate-`end` cleanup) was found hung in an infinite loop at 100% CPU
before any write; it was terminated. `git diff` confirmed
`VulkanSpec.lean` unmodified vs HEAD, one `end` marker, module rebuilt
green.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 15 new declarations:
`propext` (one with `Quot.sound`) or axiom-free, no `sorryAx`. Mirror
synced (byte-identical).


## 2026-12-17 — Shader-call-related + shader-call-order full clauses (TensorLean 850e36d)

Mechanized the last recorded §7 depth item of the Vulkan 1.3 Memory Model:
the ray-tracing shader-call sections (shader-call-related,
shader-call-order) in `VulkanSpec.lean`:

- `ShaderCallSetup` (which dynamic instances are shader-call
  instructions + invocation-level `createdBy`) with `createsEv`
  ("executed by an invocation created by A") and `NextDynamic` ("the next
  dynamic instance executed by the same invocation", log-level: program
  order with no same-invocation instance strictly between).
- `RelatedClosure` — shader-call-related as the symmetric and transitive
  closure of the creation relation; theorems: symmetry, transitivity, and
  reflexivity on the creation relation's domain (`refl_of_related`).
- `ShaderCallOrdered` — the four spec bullets as an inductive: program
  order, shader call entry, shader call exit (three-instance shape: call
  A, next-of-A instance B, created-by-A instance C ⇒ C before B), and
  transitive closure; named theorems for bullets 1 and 4.
- `shaderCallOrdered_struct` — the bullet-derived relation inhabits the
  pre-existing `ShaderCallOrder` structure; `shaderCallOrSyncOrder_of_ordered`
  bridges into `ShaderCallOrSyncOrder`.
- `ShaderCallOrderPartial` — partial order (irreflexive ⇒ antisymmetric
  with transitivity), complete definition, and the shader-call-related
  gate recorded as well-formedness obligations (they need creation
  acyclicity that the log alone does not carry — honest gap, not a
  hidden `sorry`).

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 10 new declarations:
nine axiom-free, one `propext`, no `sorryAx`. Mirror synced
(byte-identical).

With this, all recorded §7 depth items of the Vulkan model are
mechanized (image layout, av/vis semantics + per-instruction, API
system-sync enumeration, inter-thread-HB<SC> + host-HB, shader-call
order). Remaining goal items: gap 3 (structural original-rf recovery),
gap 4 (broad ISA push), and the queued tasks (SPIR-V→PTX mapping, ggml
flash attention, SPIR-V-port-summary.html).


## 2026-12-17 — Gap 3 done: commuting toTerm structure equality + original-rf structural recovery (TensorLean 8d99b48)

Completed the recorded "Simplification bridge" remaining gap in
`Bridge.lean`:

- `SymTerm.simplifyFold` — the term-level mirror of
  `SymExpr.simplify`'s constant folding: bottom-up folding of
  `ibin add/sub/mulLo` frames with constant operands (fold iff both
  constant), every other frame passing through with folded operands.
- `SymExpr.toTerm_simplifyFold` — the **full commuting structure
  equality**, unconditional over all 13 `SymExpr` constructors:
  `e.simplify.toTerm t = SymTerm.simplifyFold (e.toTerm t)`. Structural
  counterpart of the eval-level `toTerm_simplify_eval`; the add/sub/mul
  cases split on the operands' simplified forms and close via
  `emod_add`/`emod_sub`/`emod_mul` (the width-reduction commute), the
  bitwise cases rewrite with the induction hypotheses, and the
  unsupported-constructor cases are `rfl` (both sides `.unknown`).
- `ibin/neg/copy_simplified_term_struct_original` — the
  **original-rf-shaped structural register-bridge recovery**: each
  refactored simplified bridge term equals the original-rf-shaped bridge
  frame with `simplifyFold` applied to its operand leaves (structural
  counterparts of the existing `*_sem_eq_original` theorems).

`SPIRV_PORT.md`'s simplification-bridge gap note updated: commuting
equality + structural recovery recorded as done; the only remaining
aspect is that the `rf.set` sites still store simplified terms
(recovery is via the structural theorems, not an API reversion).

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 5 new declarations:
`propext` only, no `sorryAx`. Mirror synced (byte-identical).


## 2026-12-17 — Gap 4: symbolic coverage of the div/mod ISA family (TensorLean 09d29d8)

Broad ISA push: `OpSDiv`/`OpUDiv`/`OpSRem`/`OpUMod` (`.ibin`
sdiv/udiv/smod/umod) now cross the symbolic boundary end to end in
`Symbolic.lean` + `Bridge.lean`:

- `SymExpr.idiv`/`imod` constructors carrying a width and a `trunc`
  flag: the evaluation mirrors `intBin` exactly (width-reduced operands,
  `tdiv`/`/` and `tmod`/`%` chosen per flag — Lean's `Int./` is
  Euclidean, so the flag avoids any cross-convention lemma), with
  division by zero totalized to 0 where `exec` reports `wrong`.
- `SymExpr.simplify`/`eval_simplify`/`Supported` surface extended;
  `IOp.symSupported` and `SymExpr.ofIBin` cover the four ops
  (`ofIBin_unsupported` still closes: the new ops discharge its premise).
- `symIBin_divmod_sound` + `step_ibin_divmod_sound`: step soundness —
  four op cases, `by_cases` on the zero divisor (exec `wrong` branch
  vs defined branch), Match blocks mirroring `symIBin_sound`.
- Bridge: `IOp.toIBin` maps div/mod to `IBin.div`/`rem`; `toTerm` maps
  `idiv`/`imod` to `app2 ibin div/rem`; premise-false cases added to
  `simplify_supported`/`toTerm_eval`; `toTerm_simplifyFold` cases keep
  the commuting structure square holding for the new constructors.
- Full bridge family: `symIBin_divmod_matchTerms(Map)`,
  `stepRegs`/`step_ibin_divmod_matchTerms(Map)`,
  `stepPaths_ibin_divmod_matchTermsMap`.
- `SPIRV_PORT.md` coverage note updated: the symbolic ibin boundary now
  sits at the `IOp.shl`/`IOp.shr` constructors.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 10 checked
declarations: `propext`/`Classical.choice`/`Quot.sound` only (the same
standard trio as the existing soundness theorems), no `sorryAx`. Mirror
synced (byte-identical).

With gap 4 started and the div/mod family complete, the remaining goal
items are: further gap-4 breadth (shl/shr symbolic constructors, other
SPIR-V ops/control flow) and the queued tasks (SPIR-V→PTX mapping, ggml
flash attention, SPIR-V-port-summary.html).


## 2026-12-17 — Gap 4 continued: shl/shr symbolic coverage, IOp boundary closed (TensorLean d487403)

All twelve `IOp` constructors now cross the symbolic boundary
(`Symbolic.lean` + `Bridge.lean`):

- `SymExpr.shr` constructor — eval mirrors `intBin`'s shr exactly
  (width-reduced dividend and shift amount, Euclidean division, zero
  totalization when the amount is at/past the width).
- `IOp.symSupported` and `SymExpr.ofIBin` are now **total over `IOp`**
  (shl → `.shl` with the shift amount reduced mod the operand width,
  mirroring `symShl`; shr → `.shr`); both former catch-alls removed, so
  `SymExpr.ofIBin_unsupported` is vacuous (trailing simp dropped).
- `symIBin_shl_sound` + `step_ibin_shl_sound` — mirrors `symShl`'s
  `mul_pow_two_emod` argument through the `symIBin` skeleton.
- `symIBin_shr_sound` + `step_ibin_shr_sound` — `by_cases` on the shift
  guard and on the result type's signedness; the signed branch closes
  via `Int.tdiv_eq_ediv` on the non-negative reduced dividend (Lean's
  `Int./` is Euclidean — confirmed by probe).
- Bridge: `toTerm` maps shl/shr to `Fn2.shl`/`Fn2.shr`;
  `toTerm_simplifyFold` updated (shl case now rewrite-based, +shr) so
  the commuting structure square covers **all sixteen `SymExpr`
  constructors**; `simplify_supported` +shr.
- Bridges: shl gets frame-only families (`step_ibin_shl_matchTerms(Map)_frame`
  + `stepPaths_..._frame`) matching the dedicated `OpShl` frames — the
  shift destination term is honestly not claimed; shr gets
  destination-claiming families (`symIBin_shr_matchTerms(Map)`,
  step/stepRegs wrappers, `stepPaths_ibin_shr_matchTermsMap`).

`SPIRV_PORT.md`: the symbolic ibin boundary is **closed**; remaining
unmodeled surface = other SPIR-V ops (comparisons, logical/bitcast,
control flow) and shapes; `Supported`/`toTerm_eval` stays the
const/var/add/sub/mul/bitwise eval-correspondence fragment.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 15 checked
declarations: `propext`/`Classical.choice`/`Quot.sound` only, no
`sorryAx`. Mirror synced (byte-identical).


## 2026-12-17 — Gap 4 continued: integer comparison family (TensorLean 5b2295b)

New `Op.icmp` instruction family (`OpIEqual` and friends) end to end:

- **Syntax**: `ICmp` (eq/ne + six signed/unsigned variants) and
  `Op.icmp`; the boolean result is represented as the integer 0/1 at
  the operands' width — the representation `OpSelect` already consumes
  as its condition.
- **Semantics**: `signedOf` (two's-complement reinterpretation of the
  stored representative) and `intCmp`; exec case with result-type
  (bool), operand-integer and width checks.
- **Symbolic**: `SymExpr.icmp` (width-reduced operands, `intCmp`
  semantics, 0/1 result), simplify/eval_simplify cases,
  `SymRegs.symIcmp` + `symIcmp_eq`, `stepRegs` dispatch;
  `symIcmp_sound` + `step_icmp_sound` + `stepSimp`/`stepPre`/
  `stepPaths` wrappers — the exec width check discharges via `ite_true`
  so no case split is needed.
- **Backfill**: `stepSimp`/`stepPre`/`stepPaths` soundness wrappers for
  the divmod, shl and shr families (they had step soundness but lacked
  the simplified/pre/path variants the original families have).
- **Bridge**: `ICmp.toCmp` + `ICmp.setpTy` (signedness carried by the
  `setp` term's `ITy`), `toTerm` maps icmp to `Fn2.setp`,
  `toTerm_simplifyFold`/`simplify_supported` cases (commuting square
  over all seventeen `SymExpr` constructors); bridges
  `symIcmp_matchTerms(Map)`, `step/stepRegs_icmp_*`,
  `stepPaths_icmp_matchTermsMap`.

`SPIRV_PORT.md`: comparisons recorded as covered; remaining unmodeled
surface = logical/bitcast, control flow and shapes.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 16 checked
declarations: `propext`/`Classical.choice`/`Quot.sound` only, no
`sorryAx`. Mirror synced (byte-identical).


## 2026-12-17 — Gap 4 continued: OpBitcast (TensorLean 37c50c4)

New `Op.bitcast` instruction family (int↔float tag-changing bitcasts):

- **Syntax**: `Op.bitcast (ty r a)`; the subset supports the
  tag-changing casts at equal width (bits reinterpreted); identity and
  pointer bitcasts report `wrong`.
- **Semantics**: operand-kind-driven exec with result-type validation
  (int operand ⇒ float result of the same width, float operand ⇒
  integer result) — so the symbolic layer needs no type table.
- **Symbolic**: `SymRegs.symBitcast` — a value-level tag swap on the
  simplified operand, **no new `SymExpr` constructor** — with eq lemmas
  for both directions; `symBitcast_sound` proves `Match` via
  `MatchRegs.upd` (stored bits are the operand's; the flipped tag's
  concrete value agrees by `eval_simplify`), casing on the operand's
  value and the result type; `step_bitcast_sound` plus
  `stepSimp`/`stepPre`/`stepPaths` wrappers.
- **Bridge**: frame bridges (`step_bitcast_matchTerms(Map)_frame` +
  `stepPaths_..._frame`) — the destination's term shape changes (float
  results carry no term), so only non-destination registers are
  claimed, matching the other shape-changing instructions.
- `SPIRV_PORT.md`: bitcast covered; remaining unmodeled = logical ops,
  control flow, shapes.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 11 checked
declarations: `propext`/`Classical.choice`/`Quot.sound` only, no
`sorryAx`. Mirror synced (byte-identical).


## 2026-12-17 — Gap 4 continued: logical operations (TensorLean 4500cd5)

New logical instruction family (`OpLogicalAnd`/`OpLogicalOr`/
`OpLogicalNot`) on the subset's 0/1 boolean representation:

- **Syntax/semantics**: the three `Op` constructors; exec cases mirror
  the icmp structure (bool result type, integer operands, width check)
  with the exact `Nat.land`/`lor`/`xor` formulas the symbolic layer
  evaluates — on boolean operands the bitwise formulas agree with the
  logical ones (recorded in the docstrings); `logicalNot` xors with
  `(1 % 2^w)` to mirror `bxor`-with-1 byte for byte.
- **Symbolic**: `SymRegs.symLogicalNot` (`bxor` with `const 1` on the
  simplified operand) + eq lemma; and/or dispatch through `symIBin`
  with `IOp.and`/`IOp.or`; `symLogicalAnd/Or/Not_sound` — the Match
  closes by `rfl` after unfolding `eval`/`ofIBin`/`eval_simplify`
  because exec's formula is literally the symbolic evaluation — plus
  `step`/`stepSimp`/`stepPre`/`stepPaths` wrappers (12 across the
  three ops).
- **Bridge** (9 theorems): and/or reuse the bitwise matchTerms theorems
  through the `symIBin` dispatch (one-liners, with `IOp.toIBin` in the
  simp set); `not` gets its own matchTerms/Map pair (xor-with-1 result
  term) and path-carrying variants.
- Cleaned the resulting unused-simp-argument warnings (`ite_true`/`hwa`
  were already handled by the preceding rewrites).

`SPIRV_PORT.md`: logical ops covered; remaining unmodeled surface =
control flow and shapes.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 16 checked
declarations: `propext`/`Classical.choice`/`Quot.sound` only, no
`sorryAx`. Mirror synced (byte-identical).


## 2026-12-17 — Gap 4: control flow, bounded (TensorLean abfc5ce)

Bounded control-flow increment for the SPIR-V subset:

- **Syntax**: `OpLabel` (a no-op at the instruction level), `OpBranch`
  and `OpBranchConditional` (program-counter updates; targets are
  resolved pcs — label resolution is a front-end concern);
  `Op.isJump` marks the control-transfer instructions.
- **Semantics**: exec cases (the conditional uses the same nonzero
  convention as `OpSelect`); the driver (`step`) now preserves a jump
  instruction's computed target via `Op.isJump` instead of always
  incrementing the pc — sequential instructions keep `pc + 1`, so
  `run`/`runTo` needed no change (the driver never emits a jump
  `Outcome`); driver-level landing theorems `step_branch_pc` and
  `step_branchConditional_pc`.
- **Soundness**: register-preservation for all three (label is a
  no-op; branches only write the pc, which `Match` does not relate),
  with `step`/`stepSimp`/`stepPre`/`stepPaths` wrappers (12 total);
  the conditional case reads the condition but writes no register.
- **Bridges**: barrier-style term bridges
  (`step_label/branch/branchConditional_matchTerms(Map)`) — registers
  unchanged.
- `SPIRV_PORT.md`: control flow recorded (bounded); remaining
  unmodeled = structured-CF merges/validation, label resolution, and
  vector/array/matrix shapes.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0 —
including `Theory.lean`'s `run_deterministic` and the `prog_computes`
test against the driver change; `grep sorry|admit` empty;
`#print axioms` on all 12 checked declarations:
`propext`/`Classical.choice`/`Quot.sound` only, no `sorryAx`. Mirror
synced (byte-identical).


## 2026-12-17 — Gap 4: structured-CF merges + label resolution (TensorLean 01d346a)

Completes the recorded control-flow remainder (bounded):

- **Syntax**: `OpLoopMerge`/`OpSelectionMerge` — declarative merge
  records (merge target as a resolved pc + control hint as a natural);
  the subset records them and does not validate that branches respect
  the merges.
- **Semantics**: both exec cases are no-ops (declarations change no
  state); `Module.targetsResolved` — the label-resolution
  well-formedness predicate (every branch target is the position of a
  label) — with the concrete instance `targetsResolved_branch_to_label`
  for the two-instruction label-then-branch module (instance proved in
  Bridge where `fin_cases` is available; the predicate lives in Syntax
  next to `Module`, which has no Mathlib import).
- **Soundness**: register-preservation for both merges +
  `step`/`stepSimp`/`stepPre`/`stepPaths` wrappers (mirroring the
  label family), and barrier-style term bridges (`matchTerms`/`Map`
  for both).
- `SPIRV_PORT.md`: merges + label resolution recorded; remaining
  unmodeled = merge validation and vector/array/matrix shapes (the
  latter would ripple through `Val`/`SymVal`).

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 9 checked
declarations: `propext`/`Classical.choice`/`Quot.sound` only, no
`sorryAx`. Mirror synced (byte-identical).


## 2026-12-17 — Gap 4: bounded merge validation (TensorLean 35ee37b)

- **Syntax**: `Module.mergesResolved` (every `OpLoopMerge`/
  `OpSelectionMerge` target is a label position) and
  `Module.cfResolved` (branch **and** merge targets resolve — the
  bounded control-flow well-formedness check; the full
  structured-control-flow discipline remains unmodeled).
- **Instances (Bridge)**: `cfResolved_label_branch_merge` proves both
  predicates for a three-instruction construct (label, branch to it,
  merge to it) via `fin_cases`+`simp`; the negative instance
  `not_targetsResolved_branch_out_of_range` shows a branch past the
  end resolves to nothing.
- Honest limitation recorded: the predicates cover every instruction
  shape (including the double-witness `branchConditional` case), but a
  positive instance exercising that case hits a `simp` limitation on
  Fin-indexed array gets (`#[..][(fun i => i) ⟨k, ⋯⟩]` does not
  reduce) — investigated via standalone probes (only `rfl`/`decide`
  reduce that index form).

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 4 checked
declarations: `propext`/`Classical.choice`/`Quot.sound` only, no
`sorryAx`. Mirror synced (byte-identical).


## 2026-12-17 — Gap 4: shape types (TensorLean 946c625)

Shapes extension at the type level:

- **Syntax**: `SpvTy.vector`/`array`/`matrix` — component/element/column
  ids stored unresolved (mirroring `pointer`'s pointee id) and lengths
  as resolved naturals (mirroring the subset's branch targets);
  `OpTypeVector`/`OpTypeArray`/`OpTypeMatrix` constructors.
- **Semantics**: exec cases with SPIR-V's positive-count guards (zero
  count reports `wrong`), following the existing type-declaration
  treatment — no register/memory soundness obligations (`Match` does not
  relate types).
- **Theory**: six guard theorems (`exec_typeVector`/`typeArray`/
  `typeMatrix` and their `_zero` counterparts).
- **Symbolic**: `symBitcast_sound`'s exhaustive `SpvTy` cases extended
  with the three new types (premise-false, like `void`/`bool`).
- **No `Val`/`SymVal` changes**: composite *values* and
  `OpComposite*`/vector-arithmetic operations remain unmodeled — the
  recorded `Val`/`SymVal` ripple applies to those; `SpvTy.fits`'s
  catch-all rejects the new types against every value.
- `SPIRV_PORT.md`: shape types recorded as modeled; remaining =
  value-level composites and the full structured-CF discipline.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on all 6 new theorems:
`propext`/`Classical.choice`/`Quot.sound` only, no `sorryAx`. Mirror
synced (byte-identical).

## 2026-12-17 — Gap 4: forward-merge discipline + branchConditional instances (TensorLean 20e3008)

Bounded structured-CF discipline, one increment beyond merge resolution:

- **Syntax**: `Module.mergesForward` — every `OpLoopMerge`/
  `OpSelectionMerge` target is a strictly later instruction position
  (a merge never names its own instruction or an earlier one; the
  back-edge shape of the full discipline stays unmodeled).
- **Bridge instances** (the previously-remaining double-witness case):
  `targetsResolved_branchConditional` — a six-instruction construct
  with a conditional branch whose two targets both resolve to labels;
  `mergesForward_selectionMerge` — the same construct's merge points
  forward; `not_mergesForward_merge_in_place` — a merge naming itself
  fails the discipline.
- Proof technique: `intro p; fin_cases p <;> simp` with inline array
  literals (`simp` will not unfold a named def-wrapped module when
  reducing the Fin-indexed gets).
- `SPIRV_PORT.md`: instances recorded as modeled; remaining =
  full structured-CF (nesting/dominance/back-edge) and value-level
  composites.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty; `#print axioms` on the 3 new theorems
(`propext`/`Classical.choice`/`Quot.sound` only — the negative
instance uses no `Classical.choice`; no `sorryAx`). Mirror synced
(byte-identical).

## 2026-12-17 — Gap 4: back-edge discipline + cfDiscipline bundle (TensorLean f0ab143)

Second bounded structured-CF increment, closing the back-edge half:

- **Syntax**: `Module.branchesForward` — every `OpBranch`/
  `OpBranchConditional` target is a strictly later instruction
  position (forward-only jumps); `Module.cfDiscipline` — the bundled
  bounded checklist `cfResolved ∧ mergesForward ∧ branchesForward`.
- **Bridge instances**: `branchesForward_branch` (forward
  unconditional jump), `not_branchesForward_branch_back` (backwards
  branch fails), `not_branchesForward_cond_back` (one backward target
  fails the conjunction's second component), and
  `cfDiscipline_branchConditional` — the six-instruction construct
  satisfies the whole bounded discipline (`refine ⟨⟨?_, ?_⟩, ?_, ?_⟩`
  over four `fin_cases <;> simp` subgoals).
- `SPIRV_PORT.md` + `cfResolved` docstring updated: remaining
  structured-CF item is now only nesting/dominance validation.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0 (twice —
once for the code, again after docstring edits); `grep sorry|admit`
empty; `#print axioms` on the 4 new theorems:
`propext`/`Classical.choice`/`Quot.sound` only (the two negative
instances use no `Classical.choice`); no `sorryAx`. Mirror synced.

## 2026-12-17 — Gap 4: value-level composites (TensorLean 134bc07)

The last major "remain unmodeled" item — composite values:

- **Values**: `Val.vec`/`SymVal.vec` record vector/array/matrix values as
  a component list (all three shape kinds share the representation);
  `SymVal.simplify` leaves composites untouched (elementwise simplify
  through a nested `List` would need well-founded recursion — recorded
  design choice, and `concrete_simplify` stays a one-liner).
- **Ops**: `OpCompositeConstruct`/`OpCompositeExtract`/
  `OpCompositeInsert` with exec guards (result type must be composite
  via `SpvTy.compositeLen`, constituent count must match, index paths
  validated by `Val.extract`/`Val.insert`, result must `SpvTy.fits` —
  which now matches composites by component count).
- **Symbolic**: `SymRegs.symCompositeConstruct/Extract/Insert` (extract/
  insert first, simplify the result), step soundness + the full
  `step`/`stepSimp`/`stepPre`/`stepPaths` wrapper family — the same
  generic lifting the other ops use.
- **Matching**: `MatchRegs` gains a fourth `MatchVec` component
  (appended after `MatchFloat`, so only float projections shifted);
  `MatchRegs.concrete`/`upd`/`simplify` extended, plus
  `MatchRegs.upd_not_vec` for non-composite destinations.
- **Commutation lemmas**: `List.mapM_concrete` (positional symbolic/
  concrete reads), `SymVal.extract_concrete`, `SymVal.insert_concrete`
  (index walks commute with concretization).
- **Ripple** (the anticipated `Val`/`SymVal` sweep): ~10 exhaustive
  `cases v` sites gained `vec` alternatives, `SymVal.toTerm` returns
  `none` for composites (no SymTerm representation — frame-only
  bridges), bitcast frame bridges, loadPaths/loadStep/merge/simplify
  cases, and ~27 `MatchRegs`-rebuilding soundness proofs gained a
  fourth bullet (batch-scripted, with per-site manual fixes for merge,
  setFloat, simplify and the loadPaths `change`-style site).
- **Honest notes**: `Val` no longer derives `DecidableEq` (the deriving
  handler cannot handle the nested `List`; the only consumer was
  `prog_computes`, which now proves by `rfl`), `MCCacheLine` dropped its
  unused `DecidableEq`, and `SymVal.concrete` no longer reduces by
  defeq (nested recursion through `List.map`) — proofs use
  `simp [SymVal.concrete]`.
- `SPIRV_PORT.md`: composites recorded as modeled; remaining =
  **vector arithmetic** (componentwise ops on vector-typed operands —
  would ripple through the ibin/fbin/icmp soundness and bridge
  families) and nesting/dominance validation.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty, zero `declaration uses sorry` warnings;
`#print axioms` on 27 theorems (3 new soundness + 12 wrappers + 4
commutation/matching + prior set + `prog_computes`):
`propext`/`Classical.choice`/`Quot.sound` only, no `sorryAx`. Mirror
synced (byte-identical).

## 2026-12-17 — Gap 4: vector integer arithmetic (TensorLean b4c5029)

Componentwise application of the total integer operations
(add/sub/mul/and/or/xor) to vector-typed operands:

- **Exec**: `Val.zipIBin` zips two component lists at the result type's
  component width (each component must be an integer of that width;
  shapes must agree); the `.ibin` exec case gains a vector branch —
  the vector type's component id is looked up (`SpvTy.vector`'s
  unresolved component id, resolved through the type table), the
  component count is checked (`exec_ibin_vector_count` guard theorem).
- **Symbolic**: `SymVal.zipOfIBin` pairs components at their own width
  (as the scalar `symIBin` takes the width from the operand), through
  `SymExpr.ofIBin`; `symIBin` gains the vec/vec case.
- **Lemmas**: `eval_ofIBin_intBin` (the six-operation formula
  correspondence — emod_add/sub/mul for the arithmetic, the
  double-emod congruence for the bitwise, mirroring the scalar
  proofs) and `SymVal.zipOfIBin_concrete` (the elementwise commutation
  lemma: a successful concrete zip on realizing component lists is the
  concretization of the symbolic one).
- **Soundness**: `symIBin_vector_sound` + the full
  `step`/`stepSimp`/`stepPre`/`stepPaths` wrapper family. The scalar
  soundness and bridge families are premise-pinned to scalar types
  (`hty : c.types ty = some (.int w sg)`), so the new vector exec
  branch does not affect them — verified by the full build staying
  green apart from the two bridge frame sites that case on operands
  (`step_ibin_shl_matchTerms_frame` + map variant): the double-vec
  case needs the `zipOfIBin` match split — `cases h : e` does not
  rewrite occurrences under a `match` (dependent-elimination motive
  limitation; probed), so the fix is `cases hz : e <;> simp only [hz]`.
- **Design notes**: `simp only [...]` needs `List.map_cons` +
  `SymVal.concrete` in the set to reduce `zipIBin` over mapped
  component lists (nested-recursion `SymVal.concrete` does not reduce
  by defeq); `induction ... generalizing` yields implicit binders, so
  the IH applies as `@ih ...`.
- `SPIRV_PORT.md`: vector integer arithmetic recorded as modeled;
  remaining = vector div/mod, shifts, float, comparison and logical
  variants (would extend the divmod/shl/shr/fbin/icmp families
  elementwise) + nesting/dominance validation.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty, zero `declaration uses sorry` warnings;
`#print axioms` on 35 theorems (8 new: eval_ofIBin_intBin,
zipOfIBin_concrete, symIBin_vector_sound + 4 wrappers,
exec_ibin_vector_count): `propext`/`Classical.choice`/`Quot.sound`
only, no `sorryAx`. Mirror synced (byte-identical).

## 2026-12-17 — Gap 4: bounded nesting discipline (TensorLean 555cd68)

Closing the nesting half of the structured-CF bullet:

- **Syntax**: `Module.blocksNest` — a branch originating inside a
  structured block (`loopMerge`/`selectionMerge` at `p`, target `t`)
  lands at `u ≤ t`, i.e. blocks do not let their branches escape
  (entries from outside are unconstrained; back-edges remain
  `branchesForward`'s concern; indexed via `m[q]?` so no bound proof is
  needed in the statement).
- **Bundle**: `Module.cfDiscipline` gains the fourth conjunct —
  targets resolve + merges forward + branches forward + **blocks
  nest**; the `cfDiscipline_branchConditional` instance proof adds the
  fifth bullet with `interval_cases q` after `fin_cases` (the block
  positions are finite once the merge bounds are in context).
- **Instances**: `blocksNest_loopMerge` (a loop block's forward branch
  stays inside) and `not_blocksNest_branch_escapes` (a branch jumping
  past the merge target fails; derived by applying the predicate at
  the merge position and the interior position).
- `SPIRV_PORT.md`: nesting recorded as modeled; the remaining
  structured-CF item is dominance validation.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty, zero `declaration uses sorry` warnings;
`#print axioms` on the new theorems (`propext`/`Classical.choice`/
`Quot.sound` only, no `sorryAx`). Mirror synced (byte-identical).

## 2026-12-17 — Gap 4: vector integer arithmetic for all twelve IOps (TensorLean 7b53cec)

Completing the vector-ibin soundness hop from the six total operations
to every `IOp` constructor:

- `eval_ofIBin_intBin` gains six branches:
  - **div/mod** (sdiv/udiv/smod/umod): `split at h` on the zero
    condition (the else-branch carries the negation), then the eval
    side's zero-if is reduced by that negated condition after
    `subst hx/hy` aligns the forms;
  - **shl**: `split at h` on the shift bound, then
    `mul_pow_two_emod` (the existing shift lemma) closes the
    correspondence exactly;
  - **shr**: outer split on the shift bound, inner split on the
    signedness; the signed branch bridges `tdiv` with
    `Int.tdiv_eq_ediv` + `0 ≤ dividend` (`Int.emod_nonneg`),
    the unsigned branch closes directly.
- `hop` widened in `SymVal.zipOfIBin_concrete`,
  `symIBin_vector_sound` and the four step wrappers — the exec and
  zip sides already applied `intBin` to every operation, so only the
  proof-side premise grew.
- Gotchas recorded: `split at h` provides the negation in the
  else-branch (unlike guessing), while a full `simp at h` would erase
  the hypothesis by substituting the equation — inject first, `simp`
  the goal; the leading `simp only [intBin] at h` means later
  `intBin` simp args are unused (linter).
- `SPIRV_PORT.md`: vector integer arithmetic complete for all twelve
  `IOp`s; remaining vector variants = float, comparison and logical
  (boolean-result operations need width-free component handling since
  `.bool` carries no width, unlike the integer families' type-
  supplied width).

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty, zero `declaration uses sorry` warnings, no
new linter warnings in the touched regions; `#print axioms` census
(34 entries incl. the widened `eval_ofIBin_intBin`):
`propext`/`Classical.choice`/`Quot.sound` only, no `sorryAx`. Mirror
synced (byte-identical).

## 2026-12-17 — Gap 4: bounded dominance discipline (TensorLean 5c6c62e)

Reachability-based dominance for the forward-jump subset:

- **Syntax**: `Module.Next` (driver successors — fallthrough of a
  non-jump instruction, targets of a jump); `Module.AvReaches` — an
  inductive `a → b` reachability that never lands on an avoided
  position (`done`/`step` constructors, indices made explicit so
  derivations can be written positionally), with
  `Module.AvReaches_start_avoid` (a derivation starting on the
  avoided position is impossible — both constructors carry the
  `d ≠ d` side condition).
- `Module.dominates m d p := ¬ Module.AvReaches m d 0 p` — no path
  from the entry reaches `p` while avoiding `d` (unreachable
  positions are vacuously dominated; self-domination is automatic
  since no derivation can land on `d`).
- **`Module.mergesDominate`**: the merge instruction dominates every
  position from itself through its merge target — the
  header-dominates-merge-block obligation of structured control flow
  (general pairwise dominance beyond the merge obligation remains
  unmodeled, honestly recorded).
- **Bundle**: `Module.cfDiscipline` gains the fifth conjunct
  (targets resolve + merges forward + branches forward + blocks
  nest + **merges dominate**); `cfDiscipline_branchConditional`
  extended with the sixth bullet (`fin_cases` → `interval_cases` on
  the block positions → successor analysis).
- **Instances**: `mergesDominate_branchConditional` (positive — from
  the entry the only successor of position 0 is the merge itself, so
  every avoiding path is blocked at the first step) and
  `not_mergesDominate_branch_skips_merge` (negative — an explicit
  two-step `AvReaches` derivation: entry → branch → merge target,
  avoiding the merge instruction).
- Gotchas recorded: dot-notation on `.step` resolved to
  `Next.step` (use fully-qualified constructor names); a `have` whose
  type is a def-wrapped `¬` does not pin the expected type of a
  dot-notation application (annotate the `¬ AvReaches ...` form first);
  `step`'s three explicit index arguments must all be supplied; a
  bare `?` hole is a parse error (use `?_`).

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty, zero `declaration uses sorry` warnings, no
new linter warnings in the touched regions; `#print axioms` on the new
theorems — `Module.AvReaches_start_avoid` uses `propext` only, the
two instances `propext`/`Classical.choice`/`Quot.sound`, no `sorryAx`
(37-entry census). Mirror synced (byte-identical).

## 2026-12-17 — Gap 4: vector logical and/or (TensorLean 49290d7)

Width-free component handling for the boolean-representation families:

- **Syntax/exec**: `Val.zipLogical` — the componentwise logical
  operation pairing equal-width integer components (`.bool` carries
  no width, so unlike the integer families' type-supplied width the
  width comes from each pair; the per-pair `intBin` at that width
  matches `ofIBin`/`.band`'s eval). The `.logicalAnd`/`.logicalOr`
  exec cases gain vector arms: the component type must be `.bool`,
  the component counts must match (`exec_logicalAnd/Or_vector_count`
  guard theorems).
- **Commutation**: `SymVal.zipLogical_concrete` — parallel to
  `zipOfIBin_concrete` but with the single width-equality guard;
  the head case reuses `eval_ofIBin_intBin` (and/or branches).
- **Soundness**: `symLogicalAnd_vector_sound` /
  `symLogicalOr_vector_sound` + all four wrapper families each —
  the symbolic side needs no new code: logical operations dispatch
  through `symIBin IOp.and`/`IOp.or`, which already carries the
  vector case and `symIBin_eq_vec`.
- **Gotcha**: the exec vector arm was initially appended after the
  catch-all (`| _, _, _`) — Lean's "redundant alternative" error
  caught it; arms must precede the catch-all.
- `SPIRV_PORT.md`: vector logical and/or recorded as modeled;
  remaining vector variants = logical-not (needs a symbolic
  component map), float arithmetic, comparisons.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty, zero `declaration uses sorry` warnings, no
new linter warnings in the touched regions (the two reported unused-
simp warnings are pre-existing scalar sites shifted by the
insertions); `#print axioms` — 13 new entries, all
`propext`/`Classical.choice`/`Quot.sound`, no `sorryAx` (49-entry
clean census). Mirror synced (byte-identical).

## 2026-12-17 — Gap 4: vector logical not (TensorLean 4aa64d9)

Completing the vector logical family:

- **Syntax/exec**: `Val.mapNot` — componentwise xor-with-one, each
  component carrying its own width (mirroring the scalar
  operand-width formula; no type-supplied width, like and/or). The
  `.logicalNot` exec case gains a vector arm (component type `.bool`,
  component-count guard `exec_logicalNot_vector_count`).
- **Symbolic**: `SymVal.mapNotS` + the `symLogicalNot` vec case
  (elements are not simplified — the design-b composite treatment —
  so no `eval_simplify` bridge is needed); `symLogicalNot_eq_vec`
  is the register-update equation.
- **Lemmas**: `eval_bxor_one` (the xor-with-one formula
  correspondence — both sides identical after unfolding `eval`) and
  `SymVal.mapNotS_concrete` (commutation by induction, head bridged
  through `eval_bxor_one`).
- **Soundness**: `symLogicalNot_vector_sound` + all four wrappers;
  gotcha — the exec-unfold simp must include `htc` (the component
  type hypothesis), otherwise `split` hits the unreduced
  `match c.types comp` and the dependent elimination fails with a
  `Decidable.rec` motive error.
- `SPIRV_PORT.md`: vector logical family (and/or/not) complete;
  remaining vector variants = float arithmetic and comparisons.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty, zero `declaration uses sorry` warnings, no
new linter warnings in the touched regions (the two reported
unused-simp warnings are pre-existing scalar sites shifted by the
insertions); `#print axioms` — 8 new entries, all
`propext`/`Classical.choice`/`Quot.sound`, no `sorryAx`. Mirror
synced (byte-identical).

## 2026-12-17 — Gap 4: vector integer comparisons (TensorLean e4bbfe9)

- **Syntax/exec**: `Val.zipIcmp` — componentwise comparison pairing
  equal-width integer components; each boolean result component
  carries the pair's width, as in the scalar comparison (placed
  after `intCmp`, which it uses). The `.icmp` exec case gains a
  vector arm (component type `.bool`, component-count guard
  `exec_icmp_vector_count`).
- **Symbolic**: `SymVal.zipIcmpS` + the `symIcmp` vec case;
  `symIcmp_eq_vec` is the register-update equation.
- **Lemmas**: `eval_icmp` (the comparison formula correspondence —
  both sides identical after unfolding `eval`) and
  `SymVal.zipIcmpS_concrete` (commutation; the width-equality guard
  splits like the logical family's).
- **Soundness**: `symIcmp_vector_sound` + all four wrappers; gotcha
  recorded — a docstring left directly above the new definition
  creates a double-docstring parse error (`unexpected token '/--'`);
  move the original docstring down to its own declaration.
- `SPIRV_PORT.md`: vector comparisons recorded as modeled;
  remaining vector variant = float arithmetic.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty, zero `declaration uses sorry` warnings, no
new linter warnings in the touched regions (the reported deprecated
`if_pos`/`if_neg` and unused-variable warnings are pre-existing
scalar sites shifted by the insertions); `#print axioms` — 8 new
entries, all `propext`/`Classical.choice`/`Quot.sound`, no `sorryAx`
(65-entry clean census). Mirror synced (byte-identical).

## 2026-12-17 — Gap 4: vector float arithmetic (TensorLean 0515f25)

Completing the vector-variant families:

- **Syntax/exec**: `Val.zipFbin` — componentwise float operation
  pairing components at the result type's float width (placed after
  `floatBin`, which it uses); the `.fbin` exec case gains a vector
  arm (component type `.float`, component-count guard
  `exec_fbin_vector_count`).
- **Symbolic**: `SymExpr.ofFOp` (only `fadd`/`fdiv` are modeled —
  mirroring the scalar subset, which dispatches only those two) +
  `SymVal.zipFbinS`; `symFAdd`/`symFDiv` gain vec cases and
  `symFAdd_eq_vec`/`symFDiv_eq_vec` equations.
- **Commutation**: `SymVal.zipFbinS_concrete` — the head is bridged
  per operation by `rcases`-ing the supported-operations premise and
  using `floatBin_emod_x/y` + `Option.getD_some` (exactly the scalar
  proof's bridge); width-equality guard splits like the other
  families.
- **Soundness**: `symFAdd/symFDiv_vector_sound` + all four wrappers
  each; the four fadd/fdiv frame bridges (frame + map variants)
  split the `zipFbinS` match in the double-vec case (the same
  `cases hz … <;> simp only [hz]` technique as the ibin frames).
- **Gotchas**: `Val.zipFbin` initially landed before `floatBin` (same
  class as the earlier `intBin`/`intCmp` placement issues — helpers
  must follow their dependencies); the third double-docstring
  occurrence (a stranded `/-- Symbolic OpFAdd -/` above the new
  definition) — move the original docstring onto its own
  declaration.
- `SPIRV_PORT.md`: **the vector-variant families (integer
  arithmetic, logical, comparisons, float) are complete**; the
  remaining structured-CF item is general pairwise dominance beyond
  the merge obligation.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty, zero `declaration uses sorry` warnings; six
cosmetic lints in the new frame fixes (unused `upd_ne` in the
zip-none subgoal + `<;>` style hints — same class as the accepted
ibin frame lints); `#print axioms` — 12 new entries, all
`propext`/`Classical.choice`/`Quot.sound`, no `sorryAx` (77-entry
clean census). Mirror synced (byte-identical).

## 2026-12-17 — Gap 4: dominance validation complete (TensorLean 845b53f)

Closing the last structured-CF item with a justification theorem
rather than an additional check:

- **`Module.dominates_entry`**: the entry dominates every position —
  both `AvReaches` constructors carry the `a ≠ avoid` side condition,
  so a derivation starting on the avoided entry is impossible
  (proved by `cases` on the derivation; `propext` only). In this
  forward-jump subset every path starts at the entry, so entry
  dominance needs no module-specific check.
- **`not_dominates_late_entry`**: a non-entry position does not
  dominate the entry (the empty path at the entry avoids it — the
  `done` constructor), showing the predicate discriminates
  non-entry pairs.
- **Record**: with `mergesDominate` checking the spec's
  header-dominates-construct obligations (all positions from the
  merge instruction through its target), `dominates_entry` covering
  the entry, and `blocksNest`/`branchesForward` constraining where
  paths can go, general pairwise dominance imposes no further check
  in this forward-jump subset — SPIRV_PORT.md and the
  `mergesDominate`/`cfDiscipline` docstrings updated accordingly.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4029 jobs)`, exit 0;
`grep sorry|admit` empty, zero `declaration uses sorry` warnings;
`#print axioms` — both new theorems `propext` only, no `sorryAx`
(77-entry clean census). Mirror synced (byte-identical).

## 2026-12-17 — SPIRV_PORT consistency: dominance-remaining sentence removed (TensorLean)

The §7 structured-CF paragraph still carried the pre-completion
sentence "the full structured-control-flow discipline (general
pairwise dominance, beyond the merge obligation) remains unmodeled"
after the later dominance-completion statement had superseded it.
Replaced with a pointer to `dominates_entry` + the `mergesDominate`
obligations; a full-text scan now finds **zero** "remains unmodeled"
markers in SPIRV_PORT.md — every previously-open model item is
recorded as modeled, and the residual gaps live only in the declared
"Still not done (remaining gaps, honest)" section (full Vulkan axiom
set, path-carrying SymState theory, term-structure commuting bridge,
coverage subset — the spike's declared scope boundary).

## 2026-12-17 — Queued task: SPIR-V → PTX mapping (TensorLean)

Delivered the queued "map Vulkan SPIR-V back to the original PTX"
task in both sanctioned forms — a documented semantic mapping **and**
a machine-checked translation-validation witness:

- **Documented mapping**: new `SPIRV_PORT.md` §3.1
  "Instruction-level correspondence for the modeled subset" —
  three levels:
  - *expressions*: `SymExpr.toTerm` + `SymExpr.toTerm_eval`
    (supported fragment, modulo the width, unsigned) and
    `toTerm_simplifyFold` (structural commuting square);
  - *instructions*: a row-per-op table (constants, ibin add/sub/mul,
    bitwise, div/mod, shifts, comparisons, logical, neg, copy,
    converts, select, bitcast, floats, load/store, atomics, barriers,
    control flow, composites, type declarations) naming the exact
    connecting theorems — the `sym*_sound` + `*_matchTerms(Map)`
    commuting square — and the honest gaps (div/mod/comparisons
    outside the eval-correspondence fragment; floats and composites
    frame-only since `SymVal.toTerm` is `none` for non-scalars;
    `Match` does not relate pc or types);
  - *programs*: per-step simulation (`step_*_sound` preserves the
    term file outside the destination via `step_*_matchTerms*`) so
    whole-module execution preserves the correspondence.
- **Translation validation**: new `lean/PtxSem/Spirv/Correspondence.lean`
  (auto-included by the lake `PtxSem.+` glob) with
  `prog_result_toTerm_eval` (the general `toTerm_eval` instantiated
  on the kernel's result expression `7 + 9`) and
  `prog_translation_validates` — **both readings of the example
  kernel agree**: the SPIR-V driver reaches `16` in id 3
  (`prog_computes`) and the translated PTX term evaluates to `16`.
- Queue entry in the tasks section flipped from "queued, not
  started" to "done" with the outcome pointer.

Verification per protocol: full `lake -d lean build` in the pinned
container `Build completed successfully (4030 jobs)` (the new module
included), exit 0; `grep sorry|admit` empty, zero
`declaration uses sorry` warnings; `#print axioms` on the two new
theorems: `propext`/`Classical.choice`/`Quot.sound` only, no
`sorryAx` (79-entry clean census). Mirror synced (byte-identical).

## 2026-12-17 — Queued note: ggml Vulkan Flash Attention vs the SPIR-V semantics (investigation)

**Source studied** — `ggml-org/ggml` @ master, fetched 2026-12-17,
`src/ggml-vulkan/vulkan-shaders/` (file inventory from the GitHub
tree pages; `flash_attn.comp` fetched in full, ~600 lines):

- main kernel `flash_attn.comp` + shared machinery
  `flash_attn_base.glsl`, `fa_types.glsl`, `flash_attn_dequant.glsl`,
  `flash_attn_mmq_funcs.glsl`, `flash_attn_decode_quant.glsl`,
  `dot_product_funcs.glsl`;
- variants: `flash_attn_prefill.comp`,
  `flash_attn_decode_phase_1/2.comp`, `flash_attn_cm1/cm2(_flip).comp`,
  `flash_attn_mask_opt.comp`, `flash_attn_kv_rows_copy.comp`,
  `flash_attn_split_k_reduce.comp`, `flash_attn_sparse_compact.comp`.

**What the kernel does** (from the fetched source): tiled
FlashAttention — Q/K/V tiles staged through workgroup `shared`
arrays, per-tile `dot_product(Qf, K_Tf, …)` Q·Kᵀ scores, online
softmax (running max `Mf`, sum `Lf`, rescale of the output `Of`),
ALiBi slopes, causal/bias mask staging through `masksh` with
`barrier()` phases, subgroup reductions
(`subgroupShuffleXor`/`subgroupAll`/`subgroupClusteredMax/Add`),
f16/f32 inputs (`FLOAT_TYPEV4`/`f16vec4` buffers), optional
quantized-K MMQ path (`dotPacked4x8EXT`, `pack32`, nibble/byte
dequant block math), logit softcap (`tanh`), sink tokens, and
split-k resolve (`exp`, reciprocal, `clamp`).

**Fit against the modeled subset** (SPIRV_PORT §3/§3.1/§5):

*Fits today (per-instruction):* SSBO/push-constant/shared storage
classes with loads/stores; `barrier()` → `OpControlBarrier`
(workgroup scope, modeled as a frame/no-op instruction);
uint32 index arithmetic — the full twelve `IOp`s, `icmp`,
select/ternaries; `vec4`/`f16vec4` → `OpTypeVector` + the
`Val.vec` composites modeled this session; float add/sub/mul/div at
the exec level (`floatBin`, exact IEEE-75416/32/64).

*Missing — blocks verification as-is:*

1. **Loops / back-edges**: `for (j = start_j; j < end_j; ++j)` and
   the unrolled-loop remnants → `OpLoopMerge` with a back-edge; the
   subset is forward-jump only (`Module.branchesForward` forbids
   back-edges) — no loop construct is modeled.
2. **Buffer indexing**: `data_qv4[q_idx]`, `kvsh[…]`, `Of[r][d]` →
   `OpAccessChain`/`OpInBoundsAccessChain` and array values — the
   subset has no access-chain instruction at all (0 matches in
   `Syntax.lean`); `OpCompositeExtract` alone does not cover
   pointer arithmetic into SSBOs/shared arrays.
3. **GLSL.std.450 extended instructions**: `exp`, `tanh` (softcap),
   `clamp` → `OpExtInst` — not in the subset.
4. **Subgroup/group ops**: `subgroupShuffleXor`, `subgroupAll`,
   `subgroupClusteredMax/Add`, `gl_SubgroupInvocationID`,
   `gl_NumSubgroups` → `OpGroupNonUniform*` — concept-mapped in §3
   but not modeled.
5. **Integer dot product**: `dotPacked4x8EXT`
   (`GL_EXT_integer_dot_product`) in the MMQ path.
6. **Quantized dequant paths**: Q4_*/Q5_*/Q8_0/IQ* block math,
   `dequantize4`, `pack32`/`i8vec4` packing — a quantization theory
   beyond the subset.
7. **Symbolic float sub/mul**: exec `floatBin` computes all four
   float operations, but the symbolic layer dispatches only
   `OpFAdd`/`OpFDiv` (`stepRegs` has no `symFSub`/`symFMul`).

**Verdict.** The ggml Vulkan flash-attention family **cannot be
verified against the current semantics as-is** (gaps 1–6 above).
What is verifiable today: its memory-model skeleton — the
workgroup-barrier/shared-memory phase structure maps onto
`OpControlBarrier` + `Workgroup` storage + the modeled Vulkan
clauses — and the straight-line arithmetic between barriers (twelve
`IOp`s, `icmp`, `select`, `fadd`/`fdiv`, composites).

**Path to verification** (ordered against §5's phases):
1. `OpAccessChain` + array indexing (unblocks all buffer access)
   — **done 2026-12-18** (TensorLean `b8d1b58`, single-index chains);
2. a symbolic `fsub`/`fmul` (small, mirrors `symFAdd`) — **done
   2026-12-18** (TensorLean `82892d4`, full float-op family);
3. subgroup group-ops/shuffles (`OpGroupNonUniform*`, already
   concept-mapped) — **done 2026-12-18** (TensorLean `f4096e6`,
   Shuffle/ShuffleUp/ShuffleDown/Broadcast at the workgroup level);
4. `OpExtInst` for `exp`/`tanh` with an axiomatized or
   float-validated semantics — **done 2026-12-18** (TensorLean
   `4b3acf2`, deterministic Taylor-approximation semantics, both sides
   call the same function);
5. a structured loop construct (relax `branchesForward` to
   SPIR-V-shaped back-edges: continue-target → header) — **done
   2026-12-18** (TensorLean `4692a32`, `branchesLoopShaped` +
   `cfDisciplineLoops` + a proved loop instance);
6. integer dot product for the MMQ path — **done 2026-12-18** (TensorLean
   `17bec90`, `OpUDot`/`OpSDot` + block-scale factor lemma
   `dotProd_scale_left`); the quantization-block half of gap 6
   (Q4_*/Q5_*/Q8_0/IQ* block math, `dequantize4`, `pack32`/`i8vec4`) is
   still **unmodelled** (0 occurrences in `lean/`) — gap 6 stays open;

A first bounded target would be a forward-only, barrier-delimited
FA tile slice (Q·K dot + softmax rescale, no loops, no subgroup
reductions) once access chains exist.

## 2026-12-17 — SPIR-V-port-summary.html expanded (SPIRV_PORT detail + proof appendix)

Expanded the queued deliverable at the user's request (55 KB,921 lines):

- **More from SPIRV_PORT.md**: new §1.1 (checkout inventory —40 files/~19.8k
  lines + Frontend/Reconstruct/Spec), §1.2 (ISA-generic vs PTX-specific
  reuse table), §2.6 (phased plan Phase0–3 with delivered status), §3
  **trust boundaries** (the kernel-source → SPIR-V → spirv-val → driver →
  GPU-ISA → silicon chain and what a proof here is relative to), §5.5 (the11
  open questions, resolved-vs-open), and Appendix B (condensed concept
  cheat-sheet from §3).
- **New Appendix A — proof summary, PTX vs SPIR-V**: the806 theorems grouped
  into ten proof families; each row gives the claim in plain English, the PTX
  version (verified names: `StepSound.lean`125 / `StepSoundVal`50 /
  `GridSoundVal`55 incl. `sgrid_finished_finalMem_sound` / `LoopSound`24 /
  `DrfModel`38 incl. `ptx_proxy_scoped_drf_sc`, `drf_sc_traces_agree`,
  `spokernel_ptx_drf_sc_end_to_end`, the `Structured/` AST, the CTA/mbarrier
  stack, `Simplify/`) and the SPIR-V version (`sym*`32 + wrappers186,
  `*_matchTerms`107, `Vulkan`159 + `VulkanSpec`136, `cfDiscipline`15,
  `Workgroup`8, guards16, examples), with per-family verdict badges:
  equivalent (simplification), partial (step soundness, memory model, floats,
  bridge fragment, control-flow disciplines, barriers, guards), PTX-only
  (whole-run/loop soundness), plus A.10 listing the deliberate differences.
- Validation: HTML parser0 errors/0 unclosed, all TOC anchors resolve,
 17 content checks pass; PTX-side theorem counts grepped from the sources.


## 2026-12-18 — SPIR-V `OpAccessChain` + array indexing (ggml-FA blocker #1)

TensorLean `b8d1b58` on `spirv-port-attempt` (5 files, +240 lines). This was
blocker #1 on the ggml flash-attention path: every real kernel indexes buffers
(`data_qv4[q_idx]`, `kvsh[...]`), and the subset had no access-chain
instruction (0 matches in `Syntax.lean` before this increment).

**What was added, per the established pattern:**

- `Syntax.lean`: `Op.accessChain (ty r base idxs)` with a docstring recording
  the scope decision — **single-index** chains only, using the model's
  element-granular addressing (each cell holds one element of the pointee
  type, so the result pointer is `base + index`). Multi-index/nested/struct
  descent is rejected by `exec` (recorded limitation, not modelled).
- `Semantics.lean`: `exec` computes `base + i.toNat` under three checks —
  result type is a pointer with the base's storage class, the index is an
  integer, and the chain has exactly one index; otherwise `.wrong` with a
  specific message.
- `Symbolic.lean`: `symAccessChain` mirrors the address as
  `ae + (e mod 2^w)` (width-reduced index, same convention as the load
  bridges), with an `symAccessChain_eq` rewriting lemma and a `stepRegs`
  dispatch entry; `symAccessChain_sound` (side condition: nonnegative base
  address, exactly the side condition the existing load bridges carry) plus
  the four standard wrappers `step/stepSimp/stepPre/stepPaths_accessChain_sound`.
- `Theory.lean`: guard theorems `exec_accessChain_multi_index` (two indices →
  the "only single-index ... modelled" wrong) and `exec_accessChain_no_type`.
- `Bridge.lean`: frame bridges `step_accessChain_matchTerms_frame` /
  `..._matchTermsMap_frame` + path-carrying variant. The destination register
  becomes a pointer, which carries no PTX term, so — like `compositeInsert` —
  no value (`_matchTerms`) theorem is possible; only the frame claim
  (non-destination registers unchanged) is stated.

**Verification (full protocol):**

- container build: `Build completed successfully (4030 jobs)`, `EXIT=0`, 0 error lines;
- `grep -rn "sorry\|admit" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on 10 theorems — 8 of them new in this commit
  (`symAccessChain_sound`, the four wrappers, both guards, and the map
  frame bridge), the other 2 (`prog_translation_validates`,
  `prog_result_toTerm_eval`) pre-existing in `Correspondence.lean` since
  `6cd2e63` and merely re-checked here → every entry `[propext,
  Classical.choice, Quot.sound]`, **0 `sorryAx`**; 3 of this commit's 11
  new theorems were not censused (`step_accessChain_matchTerms_frame`,
  `SymRegs.symAccessChain_eq`, `stepPaths_accessChain_matchTermsMap_frame`);
- commit `b8d1b58` → `sync-from-tensorlean.sh` (10 port modules synced).

**Lean gotchas hit this increment** (added to the session's list):

- `cases hb : e` cannot substitute an occurrence of `e` that sits under an
  **unreduced `match` branch body** (the pattern-bound variable shadows the
  context one), so the match stays stuck; `simp [hb]` closes it instead
  (probe-verified: `simp [h]` rewrites the scrutinee and reduces the match).
- `Int.toNat_add` is the right lemma name (`Int.add_toNat` does not exist),
  and its nonnegativity argument must be supplied explicitly as
  `Int.emod_nonneg (SymExpr.eval σ e) (by positivity)` — `by positivity`
  alone fails inside the application ("failed to prove nonzeroness").
- `congrArg` through `some (Val.ptr sc q)` needs the `some` wrapper in the
  function, not around the result.

Path-to-verification item 1 is now **done**; next up is item 2 (symbolic
`fsub`/`fmul`).


## 2026-12-18 — SPIR-V symbolic `fsub`/`fmul` (ggml-FA blocker #2)

TensorLean `82892d4` on `spirv-port-attempt` (2 files, +607/-10 lines).
Blocker #2 on the ggml flash-attention path: `exec`'s `floatBin` already
computed all four float operations (IEEE decode → exact compute → encode),
but `stepRegs` only dispatched `fadd`/`fdiv`, so `fsub`/`fmul` results were
silently unclaimed by the symbolic side.

**The real fix was deeper than two dispatch lines** — the symbolic mirror
needed faithful representations:

- `SymExpr` gained `.fsub`/`.fmul` constructors (previously `ofFOp` had a
  catch-all mapping sub/mul **to `fadd`**, so a symbolic `OpFSub` would have
  eval'd as an addition — unprovable soundness). `ofFOp` is now total over
  `FOp` (add/sub/mul/div → fadd/fsub/fmul/fdiv); `eval`, `simplify`,
  `eval_simplify` and the Bridge's `Supported`/`toTerm_eval`/
  `toTerm_simplifyFold` rows all grew the two new cases.
- `symFSub`/`symFMul` defs + scalar/vector eq lemmas, mirroring `symFAdd`.
- `SymVal.zipFbinS_concrete` generalized: its `hop` premise was
  `op = .add ∨ op = .div`; now `op = .add ∨ op = .sub ∨ op = .mul ∨
  op = .div` with sub/mul `rcases` branches (the commutation proof itself
  is op-generic — `floatBin_emod_x/y` are stated for any `FOp`).
- Soundness: scalar + vector `symFSub`/`symFMul` `_sound`, plus the full
  wrapper family (step/stepSimp/stepPre/stepPaths × scalar × vector) =
  16 wrapper theorems, `stepRegs` dispatch, and Bridge frame + map-frame +
  path-frame bridges for both ops.

**Verification (full protocol):**

- container build: `Build completed successfully (4030 jobs)`, `EXIT=0`,
  0 error lines (the Bridge target built with **0 errors on the first
  attempt** — all twins generated from the fadd blocks by a checked
  token-transform with leftover-token assertions);
- `grep -rn "sorry\|admit" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on 18 sampled new theorems (`symFSub/symFMul_sound`,
  both vector soundness theorems, 8 scalar/vector wrappers,
  `zipFbinS_concrete`, both frame-bridge endpoints,
  `prog_translation_validates` regressed) → all
  `[propext, Classical.choice, Quot.sound]`, **0 `sorryAx`**;
- commit `82892d4` → `sync-from-tensorlean.sh` (2 port modules changed).

Path-to-verification item 2 is now **done**; next up is item 3 (subgroup
group-ops/shuffles, `OpGroupNonUniform*`).


## 2026-12-18 — SPIR-V subgroup collectives (ggml-FA path item 3)

TensorLean `f4096e6` on `spirv-port-attempt` (4 files, +358/-6 lines).
Item 3 on the ggml flash-attention path: `OpGroupNonUniform*` were
concept-mapped only (SPIRV_PORT §3, warp/subgroup collective row); real
ggml kernels use subgroup shuffles for cross-lane softmax exchange.

**Design (recorded honestly in the docstrings + SPIRV_PORT):**

- The single-invocation `exec` **rejects** collectives (`exec_groupOp_wrong`
  guard) — only the multi-invocation workgroup view can read another
  invocation's registers. `wstep` intercepts them before delegating to
  `step`, alongside the barrier interception.
- `groupStep` models the group as the **whole workgroup** — a stated
  simplification: real subgroups are partitions of the workgroup, so the
  model reads only values other invocations actually hold, but may read
  across a partition boundary hardware would not.
- Out-of-range `ShuffleUp`/`ShuffleDown` sources fall back to the invoking
  invocation's own value (SPIR-V leaves the case undefined, so any
  refinement is sound); non-`Subgroup` scope, a bad source id/delta, or a
  missing source value report `wrong`.
- Recorded limits: the result-type operand is not checked;
  votes/reduce/elect/ballot (`GroupNonUniformAll/Any/Reduce/Elect/Ballot`)
  remain unmodeled; and — like the rest of the workgroup phase — the
  collective layer is **concrete-level**: no symbolic `Match` layer for
  `wstep` yet.

**Proved (18 theorems):** `groupAdvance_mem` + `groupAdvance_invs_ne`
(memory + frame), six computation equations (`groupStep_groupShuffle`,
`groupStep_groupBroadcast`, `groupShuffleDown` + `_own` fallback,
`groupShuffleUp` + `_own` fallback), four scope guards, bad-id and
missing-value guards, `wstep_groupShuffle`/`wstep_groupShuffleDown`
end-to-end wrappers, and `exShuffle_result` — a two-invocation `wrun`
example where both invocations read `42` into register 10.

**Verification (full protocol):**

- container build: `Build completed successfully (4030 jobs)`, `EXIT=0`,
  0 error lines;
- `grep -rn "sorry\|admit" lean/PtxSem/Spirv/` → **0 matches** (a
  temporary `sorry` used while debugging the example was removed before
  the final build — the grep is the proof);
- `#print axioms` census on all 18 new theorems → subsets of
  `[propext, Classical.choice, Quot.sound]` (most are `propext`-only or
  axiom-free), **0 `sorryAx`**;
- commit `f4096e6` → `sync-from-tensorlean.sh`; `SPIRV_PORT.md` updated
  in the same commit (§3.1 rows for accessChain + collectives, coverage
  bullet extended, the stale "only those two float operations" sentence
  corrected to all four).

**Debugging note (added to the Lean-gotcha list):** the example theorem
failed with `⊢ False` after simp — the cause was a wrong *program* (the
example module used result register `1` instead of `10`), not a wrong
proof: isolating the conjunction into four probe theorems identified the
false conjunct immediately. `#eval` is unavailable for `WgConfig`
(function fields), so probe theorems are the debugging tool.

Path-to-verification item 3 is now **done**; next up is item 4 (`OpExtInst`
for `exp`/`tanh`).


## 2026-12-18 — SPIR-V `OpExtInst` for `exp`/`tanh` (ggml-FA path item 4)

TensorLean `4b3acf2` on `spirv-port-attempt` (6 files, +260 lines).
Item 4 on the ggml flash-attention path: softmax needs `exp`, and the
subset had no extended-instruction support at all.

**Design decision — deterministic approximation, soundness-independent of
its value** (the path allowed "axiomatized or float-validated"; this is the
axiomatized-in-the-model reading, with no Lean `axiom` added):

- `ratExp` computes the model's exponential as a **fixed 64-term Taylor
  polynomial on the rationals** — a deterministic approximation, *not* the
  correctly-rounded IEEE value; agreement with hardware is not claimed
  (recorded limitation). There is no `axiom` declaration: every theorem
  goes through this same plain function on both the concrete and symbolic
  sides, so the soundness proofs do not depend on what it returns (the
  `#print axioms` census stays clean).
- `glslCore` mirrors `floatCore`'s conventions (NaN operand → canonical
  qNaN; `exp(+∞)=+∞`, `exp(-∞)=0`, `tanh(±∞)=±1`; zero denominator in the
  tanh identity → qNaN); `glslApp` mirrors `floatBin`, with
  `glslApp_emod` the residue lemma (via the existing `emod_pow2_self`).
- `exec` checks the instruction number (`27` = Exp, `21` = Tanh — others
  report `wrong`), operand width and float types; **scalar floats only**
  (vector operands report `wrong` — recorded), and the extended-
  instruction-set operand is not checked (GLSL.std.450 assumed —
  recorded).

**Proved (12 theorems):** `glslApp_emod`, `symFExt_sound` (the same
`hsame`/`hz` bridge shape as `symFAdd_sound`), the four wrappers
(`step`/`stepSimp`/`stepPre`/`stepPaths_fext_sound`),
`exec_extInst_unsupported` + `exec_extInst_no_type` guards, the three
frame bridges (11 new), plus `exShuffle_result` re-verified as a
regression (pre-existing since `f4096e6`); `SymRegs.symFExt_eq` (the
12th new theorem) was not in the sampled set.

**Verification (full protocol):**

- container build: `Build completed successfully (4030 jobs)`, `EXIT=0`,
  0 error lines;
- `grep -rn "sorry\|admit" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on 12 theorems: 11 of this commit's 12 new
  theorems (`glslApp_emod`, `symFExt_sound`, the four wrappers, both
  guards, the three frame bridges — `SymRegs.symFExt_eq` not sampled)
  plus `exShuffle_result` re-checked as a regression (pre-existing since
  `f4096e6`, unchanged by this commit) → subsets of `[propext,
  Classical.choice, Quot.sound]`, **0 `sorryAx`**;
- commit `4b3acf2` → `sync-from-tensorlean.sh`; `SPIRV_PORT.md` §3.1 row
  + coverage bullet updated (including the honest "no hardware
  agreement claimed" note).

**Gotcha added:** `ExtReal` (= `WithBot (WithTop ℚ)`) has **no `Neg`
instance** — write `((-1 : ℚ) : ExtReal ℚ)` (coerce the negated
rational), never `-(x : ExtReal ℚ)`; and a Lean script that aborts on a
failed `assert` silently skips the *later* edits in the same script (the
Theory guards were lost this way and re-added).

Path-to-verification item 4 is now **done**; next up is item 5 (a
structured loop construct — relax `branchesForward` to SPIR-V-shaped
back-edges).


## 2026-12-18 — SPIR-V structured-loop discipline (ggml-FA path item 5)

TensorLean `4692a32` on `spirv-port-attempt` (3 files, +135/-1 lines).
Item 5 on the ggml flash-attention path: real FA kernels loop over KV
tiles, but the bounded control-flow discipline (`branchesForward`:
every branch target strictly later) rejected **every** backward jump, so
SPIR-V loops were unrepresentable in the checklist.

**What was added:**

- `Module.loopBackEdgeAt m h q`: `m[h]` is an `OpLoopMerge merge cont`
  and the branch at `q` is inside the loop body (`h < cont ≤ q < merge`)
  — i.e. the branch sits at or after the continue block and before the
  merge, the SPIR-V back-edge shape (continue-block → header).
- `Module.branchesLoopShaped`: every branch target is strictly forward
  **or** a shaped back-edge targeting the loop header `h + 1` (the
  `OpLoopMerge` immediately before it). This is the requested relaxation.
- `branchesForward_branchesLoopShaped`: the relaxation is **conservative**
  — every forward-only module still satisfies it (so no existing instance
  loses its meaning).
- `Module.cfDisciplineLoops`: the loop-aware checklist (identical to
  `cfDiscipline` except `branchesLoopShaped` replaces `branchesForward`),
  with `cfDiscipline_cfDisciplineLoops` the containment theorem.
- A proved eight-instruction loop instance `loopEx`
  (`label; loopMerge 6 4; header; conditional exit/continue; continue
  block; back-edge to header; merge; return`) with the full instance set:
  `targetsResolved_loop`, `mergesResolved_loop`, `mergesForward_loop`,
  `branchesLoopShaped_loop`, `blocksNest_loop`, `mergesDominate_loop`,
  `cfDisciplineLoops_loop` — the dominance instance reuses the existing
  `AvReaches`-avoidance tactic pattern (the entry falls through onto the
  merge instruction, so no path avoids it).
- Negative instance `not_branchesLoopShaped_free_back`: a backward branch
  with **no** enclosing loop declaration is still rejected — the
  relaxation accepts shaped loops, not arbitrary back-jumps.

**Verification (full protocol):**

- container build: `Build completed successfully (4030 jobs)`, `EXIT=0`,
  0 error lines;
- `grep -rn "sorry\|admit" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on all 10 new theorems → subsets of
  `[propext, Classical.choice, Quot.sound]` (two are the smaller
  `[propext, Quot.sound]`), **0 `sorryAx`**;
- commit `4692a32` → `sync-from-tensorlean.sh`; `SPIRV_PORT.md`
  coverage bullet extended with the relaxation record.

**Gotcha added:** `continue` is a Lean keyword — the `loopBackEdgeAt`
existential witness is named `cont`.

Path-to-verification item 5 is now **done**; next up is item 6 (integer
dot product + a quantization block theory for the MMQ path).


## 2026-12-18 — SPIR-V integer dot product + quantization scale theory (ggml-FA path item 6 — FINAL path item)

TensorLean `17bec90` on `spirv-port-attempt` (6 files, +756 lines).
Item 6 — the last item on the "Path to verification" list: ggml's MMQ
(quantized-K) path uses `dotPacked4x8EXT` (`GL_EXT_integer_dot_product` →
`OpUDot`), and the quantized dot needs the block-scale algebra.

**What was added:**

- **Syntax**: `Op.udot`/`Op.sdot` with an explicit `packed : Bool` flag —
  SPIR-V derives the packed/unpacked interpretation from `DotProductInput*`
  capabilities, which the model does not track (recorded limitation).
- **Semantics**: `dotStep`/`dotResult`/`dotProd`/`dotProdPacked`/`Val.intsW`
  — equal-length, nonempty integer components at the result width (the
  wider-result unpacked form reports `wrong` — recorded). Unpacked sums the
  stored values directly (signedness lives in the stored value, matching the
  model's convention); the packed 4×8 reading splits each32-bit word into
  bytes (unsigned for `udot`, sign-extended for `sdot`).
- **Block-scale factor lemma** (scale algebra only, not Q4/Q8 block math):
  `dotProd_scale_left` (+ `_emod` form) —
  factoring a block's scale out of a quantized dot product is exact in the
  integers, hence equal modulo any width: the algebra that lets a quantized
  integer dot stand in for the scale-times-dequantized dot on the MMQ path.
- **Symbolic**: `SymExpr.dotSum` (add-mul chain), `SymVal.zipIDotS`
  (nonrecursive, mirroring `dotResult`'s checks — the packed byte-splitting
  reading was concrete-only at this commit; closed by the packed-mirror
  increment below), `symIDot` + eq lemma,
  `symUDot_sound`/`symSDot_sound` + the eight `step`/`stepSimp`/`stepPre`/
  `stepPaths` wrappers, `stepRegs` dispatch.
- **Soundness chain** (the hard part — a 20-iteration proof
  development): `zipIDotS_concrete` via `intsW_map_concrete(_cons)`,
  `allIntsW_of_intsW`, `dotProd_emod_some` (residue commutation),
  `dotSum_eval`, `map_eval_mod`, `intExprs_length`.
- **Theory**: `exec_dot_no_type`/`exec_dot_len` guards; **Bridge**: frame +
  map-frame + path-frame bridges.

**Verification (full protocol):**

- container build: `Build completed successfully (4030 jobs)`, `EXIT=0`,
  0 error lines;
- `grep -rn "sorry\|admit" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on16 sampled new theorems → subsets of
  `[propext, Classical.choice, Quot.sound]`, **0 `sorryAx`**;
- commit `17bec90` → `sync-from-tensorlean.sh`; `SPIRV_PORT.md` coverage
  bullet extended.

**Recovery note (recorded for the reviewer):** one edit used a wrong
end-anchor and deleted ~4650 lines of `Symbolic.lean` (including SymState
and other ops' proofs). Recovered by backing up the proven item-6 regions,
restoring the file from git HEAD, and splicing the five proven regions
back at their anchors — the rebuilt file (7013 lines) passed the full
build with0 errors. Lesson: verify `str.index` end-anchors are the *next*
block's start, not a distant one, and keep `cp` backups before bulk
replacements.

**Five of the six "Path to verification" items are done; item 6 is done
for its integer-dot half only** — the quantization block theory
(Q4_*/Q5_*/Q8_0/IQ* block math, `dequantize4`, `pack32`/`i8vec4`) remains
unmodelled, so the verdict above (gaps 1–6 block verification as-is) still
holds for the quantized-K MMQ path. The remaining FA step is the first
bounded target itself: a forward-only, barrier-delimited FA tile slice
(Q·K dot + softmax rescale, no loops, no subgroup reductions) — every
instruction it needs (access chains, fadd/fmul, exp/tanh, composites,
barriers) is now modeled and verified.

## 2026-12-18 — SPIR-V flash-attention tile slice (first bounded FA-tile target)

TensorLean `1883e01` on `spirv-port-attempt` (2 files, +361 lines). The
first bounded target from the "Path to verification": a forward-only,
barrier-delimited FA tile slice — Q·K dot + softmax rescale — with no
loops and no subgroup reductions, as a single straight-line 39-instruction
module over the modelled subset.

**What was added** (`lean/PtxSem/Spirv/FASlice.lean`):

- **The module** (`faSlice`): type/float-int constant declarations, three
  `OpVariable`s (two length-2 arrays + one output cell, allocated at their
  result ids per the model's convention), `OpAccessChain` into the arrays,
  stores that load the tile, a barrier delimiter, the length-2 Q·K dot via
  `OpFMul`/`OpFAdd`, the rescale as `OpFSub` + `OpExtInst` GLSL.std.450
  `Exp` (27) + `OpFMul`, a store of the result, a second barrier, and a
  read-back load.
- **The computation is exact in f32**: q = [2,3], k = [4,5] gives
  Q·K = 23; the softmax offset m is also 23 so the exponential input is 0
  (exp(0) = 1 through the model's Taylor semantics); the rescale factor
  is 2, so the stored/read-back value is exactly 2.0 (bits `0x40000000`).
  Barriers are structural delimiters: `exec` steps over them unchanged in
  the single-invocation reading (the model documents this), while
  `Workgroup.lean`'s `WgConfig` semantics gives them blocking meaning.
- **Seven theorems**: `faSlice_init_stores` (initialization, `rfl`),
  `faSlice_prefix25` (a 20-conjunct fact record about the state after the
  25-instruction prefix, `rfl`), `faSlice_pc_false` (the constant-false
  pc-guard helper), and four split-fuel computational theorems —
  `faSlice_dot` (fuel 7: register 58 = `0x41B80000` = 23.0), `faSlice_exp`
  (fuel 9: register 60 = `0x3F800000` = 1.0), `faSlice_computes` (fuel 13:
  register 62 = `0x40000000` = 2.0) and `faSlice_readback` (fuel 13: the
  read-back load returns `0x40000000`).

**Recorded limitation — float evaluation as hypotheses.** The encoding
chain `floatBin → floatCore → FP.ofBits/FP.mul → encodeResult → FP.toBits
→ FloatBits.encode/decode` does not reduce under `rfl`/`decide`/`simp`/
`norm_num` (probes hit a reduction loop even at `maxRecDepth 2000000`), so
the four computational theorems take the float results as hypotheses about
the model's own `floatBin`/`glslApp` (`hf`, `hf2`, `hf3`, `hsub`, `hexp`,
`hmul`) — the same style as the existing float soundness proofs, which
case-split `floatBin` but never evaluate it. What is proved unconditionally
is the whole pipeline around the floats: instruction fetch, execution,
pc discipline, memory, and the exact bit-pattern values in memory/registers
given those hypotheses. The theorems are stated in split-fuel form
(`runTo faSlice k (runTo faSlice 25 initial)`) with an `rfl` prefix lemma,
to keep each simp pass small.

**Bugs found and fixed while making the slice green:**

- **`OpExtInst` operand order**: the model's `exec` reads the constructor
  positionally as `(ty r _set inst arg)` (4th operand = the GLSL
  instruction number), while `Syntax.lean`'s field *names* suggest the
  opposite; the slice originally wrote `.extInst 1 60 0 59 27` (SPIR-V
  order is type, result, set, instruction, operands — i.e. `27 59`), so
  `exec` saw `inst = 59 ≠ 27` and reported `.wrong`, silently aborting
  `runTo` before register 60 was ever written. Fixed to
  `.extInst 1 60 0 27 59` (7 sites).
- **`simp only` cannot reduce the constant-false pc guard** produced by
  `if Op.isJump i then c'.pc else c.pc + 1` once `Op.isJump` is reduced to
  `false` (probed: plain `simp` closes `(if false = true then a else b) = b`,
  but `simp only` with any subset of `dif_neg`/`if_neg`/`Bool.false_ne_true`/
  `if_false`/`ite_false` and the hypothesis does not) — handled by the
  `faSlice_pc_false` helper lemma proved with plain `simp`.
- **`simp` step limit**: the 13-instruction theorems exceed the default
  step limit; `simp (config := { maxSteps := 100000000 })` fixes it
  (`simp only` rejects a `config` clause in Lean 4.34.1).

**Verification (full protocol):**

- container build: `Build completed successfully (4031 jobs)`, `EXIT=0`,
  0 error lines;
- `grep -rn "sorry\|admit\|TODO\|FIXME" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on all 7 new theorems (`faSlice_init_stores`,
  `faSlice_prefix25`, `faSlice_pc_false`, `faSlice_dot`, `faSlice_exp`,
  `faSlice_computes`, `faSlice_readback`) → every entry a subset of
  `[propext, Classical.choice, Quot.sound]`, **0 `sorryAx`**;
- commit `1883e01` → `sync-from-tensorlean.sh` (11 port modules synced,
  incl. the new `FASlice.lean`); `SPIRV_PORT.md` audit corrections applied
  in the same commit (stubs sentence, 4030-job pass criterion,
  control-flow/vectors/invocations bullet, §3.1 `OpUDot`/`OpSDot` row,
  exact `wstep_groupShuffle`/`wstep_groupShuffleDown` names).

**Where this leaves the FA path.** The bounded slice target — the
recommendation that closed the six-item path — is now proven. Next
recommendations from the path review remain open: (a) an independent audit
of the six increments (in progress), (b) targeting a real SPIR-V producer
(Triton vs glslang vs MLIR — version decision pending), and (c)
RADV/ACO translation validation / cooperative-matrix support (explicitly
deferred).

## 2026-12-18 — independent audit of the six SPIR-V increments

An independent reviewer subagent re-checked the six ggml-FA-path increments
(`b8d1b58` access chains, `82892d4` fsub/fmul, `f4096e6` subgroup shuffles,
`4b3acf2` exp/tanh, `4692a32` loop discipline, `17bec90` integer dot +
quantization) against the files as committed, plus a mechanical census by
the producing session. Per `REPORTING.md`'s review checklist, the producing
agent does not grade its own work; the fixes below were applied from the
reviewer's findings.

**Mechanical evidence (producing session, `/home/emchan/.axchk-work/`):**

- cold full container build: `Build completed successfully (4030 jobs)`,
  `EXIT=0` (evidence `audit_full.txt`);
- comprehensive `#print axioms` census of **all 141 declarations** added by
  the six commits (`new_decls.txt` × `ax_full.txt`): **141/141 clean, 0
  `sorryAx`** — every entry a subset of `[propext, Classical.choice,
  Quot.sound]`;
- `grep -rn "sorry\|admit\|TODO\|FIXME" lean/PtxSem/Spirv/` → **0**;
- all 23 theorem names cited in PROGRESS.md exist in the sources; all 6
  TensorLean hashes valid and cited 3× in PROGRESS.md; numeric claims
  checked (18/18 group theorems, 16 fsub/fmul wrappers, 8 idot wrappers,
  "sampled" counts).

**Reviewer verdict:**

- **PASS** on all citations, recorded limitations, counts, and commit
  hashes across the six increments;
- **FAIL (2, now fixed)**: the census wordings — b8d1b58's "all 10 new
  theorems" (2 of the 10 pre-date the commit; 3 of its 11 new theorems were
  not censused) and 4b3acf2's "all 12 sampled new theorems" (self-
  contradictory: 11 of 12 new sampled, plus `exShuffle_result` re-checked
  as a regression). Both bullets rewritten above with the exact
  counts/names;
- **OVERCLAIM (now fixed)**: the item-6 "done" marker covered the whole of
  gap 6, but only the integer-dot half landed — Q4_*/Q5_*/Q8_0/IQ* block
  math, `dequantize4`, `pack32`/`i8vec4` have **0 occurrences** in
  `lean/`. The marker, the "Quantization block theory" label, and the
  "All six items … done" verdict were narrowed accordingly (gap 6 stays
  open for the quantized-K MMQ path);
- **staleness (now fixed)**: `SPIRV_PORT.md` — the spike-era "barriers and
  float arithmetic are stubs" sentence, the 4029-job pass criterion (→
  4030), the "no control flow / no vectors / no multiple invocations"
  bullet (all three landed after the spike), the missing §3.1
  `OpUDot`/`OpSDot` row, and the `wstep_groupShuffle*` wildcard (→ the
  exact two wrappers `wstep_groupShuffle`, `wstep_groupShuffleDown`);
- trivial: a line-count drift ("7013 vs 7015 lines") from the item-6
  file-rebuild incident already documented above.

**Outcome:** all FAIL/OVERCLAIM/staleness findings applied in this entry's
diff and in TensorLean `1883e01` (`SPIRV_PORT.md` half). The audit closes
the "independent audit" recommendation from the path review; the two
remaining recommendations — choosing a real SPIR-V producer (Triton vs
glslang vs MLIR, version pending) and RADV/ACO translation validation /
cooperative-matrix support (deferred) — are user decisions.

## 2026-12-19 — SPIR-V packed dot symbolic mirror (recorded gap #1 closed)

Closed the first of the three recorded gaps from the audit/path review: the
**packed** 4×8 reading of `OpUDot`/`OpSDot` (the `dotPacked4x8EXT` →
`GL_EXT_integer_dot_product` shape ggml's quantized-K MMQ path needs) was
executed concretely but had no symbolic mirror — `zipIDotS` returned `none`
for `packed = true`, and `symUDot_sound`/`symSDot_sound` carried
`hnp : packed = false`.

**What changed (TensorLean `26245f9`, `Symbolic.lean` + `Bridge.lean`):**

- **`sg` flag threaded through the mirror**: `SymVal.zipIDotS`,
  `SymRegs.symIDot`, `symIDot_eq` gained `sg : Bool` (unsigned/signed byte
  reading); `stepRegs` dispatches `.udot → symIDot false`,
  `.sdot → symIDot true`.
- **Packed branch of `zipIDotS`**: mirrors `dotResult`'s packed branch —
  32-bit components (`allIntsW 32`), equal lengths, result `.int 32` with
  `SymExpr.dotSumPacked sg` (the previous increment's `packedPair`/
  `packedByte`/`sgbyte` builders).
- **New guard `zipIDotS_packed_concrete`**: `dotResult sg true w … = some z`
  → `w = 32 ∧ ∃ e, zipIDotS sg true xs ys = some (.int 32 e) ∧ eval e % 2^32
  = z % 2^32`, via `packedBytes_eval`, `packedByte_eval_bounds`,
  `sgbyte_eval`, `packedPair_eval`, `dotSumPacked_eval` (the packed eval
  chain needs no residue-commutation lemma — `dotSumPacked_eval` states the
  residue form directly).
- **New shared lemma `Match_setVal_int`**: the four-field `Match`-update
  block duplicated across the two dot soundness proofs, extracted once.
- **`symUDot_sound`/`symSDot_sound` now case on `packed`** (unpacked →
  `zipIDotS_concrete`, packed → `zipIDotS_packed_concrete`); the
  `hnp : packed = false` hypothesis is **removed from all eight
  `step`/`stepSimp`/`stepPre`/`stepPaths` `udot`/`sdot` wrappers**; the two
  Bridge frame cases updated (`zipIDotS false packed`).

**Verification (full protocol):**

- container full build: `Build completed successfully (4031 jobs)`,
  `EXIT=0`, 0 error lines (evidence `sym_fullbuild.txt`);
- `grep -rn "sorry\|admit\|TODO\|FIXME" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on **all 26 new/changed declarations** (4 packed
  builders, 5 packed eval lemmas, `zipIDotS`/`symIDot`/`symIDot_eq`,
  `zipIDotS_concrete`, `zipIDotS_packed_concrete`, `Match_setVal_int`,
  both soundness theorems, `stepRegs`, the eight wrappers): every entry a
  subset of `[propext, Classical.choice, Quot.sound]`, **0 `sorryAx`**
  (evidence `ax_g1.txt`);
- commit `26245f9` → `sync-from-tensorlean.sh` (11 port modules);
- docs: `SPIRV_PORT.md` coverage row + §3 detail now say **both readings
  mirrored**; the item-6 "packed concrete-only" wording above marked as
  closed by this increment.

**Remaining recorded gaps:** #2 `GroupNonUniformAll/Any/Reduce` concrete
model (mirroring the item-3 `groupStep_groupShuffle*` templates) and #3
`OpExtInst` `Clamp` (needs the 3-arg extInst syntax change).

## 2026-12-19 — SPIR-V `GroupNonUniformAll/Any/Reduce` concrete model (recorded gap #2 closed)

Closed the second of the three recorded gaps: `OpGroupNonUniformAll`,
`OpGroupNonUniformAny` and `OpGroupNonUniformReduce` were listed as
unmodelled (only the four shuffles/broadcast were ported with item 3).

**What changed (TensorLean `3dbbdff`, `Syntax.lean` + `Semantics.lean` +
`Workgroup.lean`):**

- **Syntax**: `Op.groupAll`/`Op.groupAny` (4 ids each) and
  `Op.groupReduce` (plus the group-operation operand encoded as a `Nat`:
  `0` = Reduce, `1`/`2` = the scans).
- **Semantics**: single-invocation `exec` rejects the three like the other
  collectives ("executed by the workgroup model"); `isGroupOp` extended so
  `wstep` intercepts them.
- **Workgroup**: new `groupIntVals` group read (every invocation's integer
  at `val`, `none` on a hole) + three `groupStep` branches — `All`/`Any`
  store the 32-bit `1`/`0` from `zs.all`/`zs.any` of `z ≠ 0`, `Reduce`
  sums modulo `2 ^ 32` at `gop = 0`; non-`Subgroup` scope, a hole, and a
  scan operation report `wrong`.
- **13 new theorems** mirroring the item-3 templates:
  `groupStep_groupAll`(+`_zero`), `groupStep_groupAny`(+`_zero`),
  `groupStep_groupReduce`, seven `*_no_scope` guards (one per op, four
  pre-existing + three new), `groupStep_groupAll`/`groupAny`/`Reduce`
  `_missing` hole guards, `groupStep_groupReduce_scan`, and the end-to-end
  `wstep_groupAll`.

**Verification (full protocol):**

- container full build: `Build completed successfully (4031 jobs)`,
  `EXIT=0`, 0 error lines (evidence `wg_fullbuild.txt`);
- `grep -rn "sorry\|admit\|TODO\|FIXME" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on **all 16 new/changed declarations**
  (`groupIntVals`, `isGroupOp`, the 13 new theorems, and the re-proved
  regression `exec_groupOp_wrong`): every entry a subset of
  `[propext, Classical.choice, Quot.sound]`, **0 `sorryAx`** (evidence
  `ax_g2.txt`);
- commit `3dbbdff` → `sync-from-tensorlean.sh` (11 port modules);
- docs: `SPIRV_PORT.md` coverage row extended to the seven collectives and
  the collective paragraph updated — only `Elect`/`Ballot` remain
  unmodelled; recorded limits now note the rejected `Reduce` scans.

**Proof note (recorded):** the `All`/`Any` equations cannot be closed by a
single `simp [.., hall]` — plain `simp` normalizes the `zs.all`
condition (via `List.all_eq_true` → `0 ∉ zs`) past the hypothesis's
left-hand side, leaving it "unused" (probed in `ProbeO.lean`). The working
pattern is `simp only [groupStep, hsc, hvals]; simp only [hall]; simp`
(`ProbeP.lean`), applied to the five Bool-eq theorems.

**Remaining recorded gap:** #3 `OpExtInst` `Clamp` (needs the 3-arg
extInst syntax change).

## 2026-12-19 — SPIR-V `OpExtInst` `Clamp` (recorded gap #3 closed)

Closed the third and last of the three recorded gaps: GLSL.std.450
`Clamp` (43) — `min(max(x, lo), hi)` over three float operands — was
unmodelled (`extInst` carries a single operand).

**Design note (recorded):** rather than re-shaping `Op.extInst` to an
operand list (which would ripple through `FASlice`'s seven `.extInst`
sites, the `symFExt` family and the `exec_extInst_*` guards), `Clamp` is
modelled as its own constructor `Op.fclamp ty r x lo hi` — following the
subset's `Op.barrier` precedent (SPIR-V defines `OpBarrier` as sugar for
`OpControlBarrier`, yet the subset keeps both constructors).

**What changed (TensorLean `45b540e`, six files, +288/−7):**

- **Semantics**: `glslClampCore`/`glslClamp` — decode the three operands
  (`FP.ofBits`, NaN → canonical qNaN), clamp in the extended-real order
  (`max (min a b) c`, infinities included), encode — plus the residue
  lemma `glslClamp_emod`; the `exec` branch checks the result type and
  all three operand widths.
- **Theory**: guards `exec_fclamp_no_type`, `exec_fclamp_bad_width`.
- **Symbolic**: new `SymExpr.fclamp` node (eval/simplify/
  `eval_simplify` arms), `symFClamp` + `symFClamp_eq` +
  `symFClamp_sound` (the same `hsame`/`hz` bridge shape as
  `symFExt_sound` — both sides call the same `glslClamp`), the
  `stepRegs` dispatch, and the four `step`/`stepSimp`/`stepPre`/
  `stepPaths` wrappers.
- **Bridge**: `simplify_supported`/`toTerm_eval`/`toTerm_simplifyFold`
  arms for the new node, plus the three `fclamp` frame bridges (frame,
  map-frame, path-frame).
- `SPIRV_PORT.md`: coverage row + extended-instructions paragraph.

**Verification (full protocol):**

- container full build: `Build completed successfully (4031 jobs)`,
  `EXIT=0`, 0 error lines (evidence `cl_fullbuild.txt`);
- `grep -rn "sorry\|admit\|TODO\|FIXME" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on **all 20 new/changed declarations** (2 defs +
  constructor + residue lemma, 2 guards, the symbolic family of 7, the
  three frames, and the four re-proved regression matches
  `SymExpr.eval_simplify`/`simplify_supported`/`toTerm_eval`/
  `toTerm_simplifyFold`): every entry a subset of
  `[propext, Classical.choice, Quot.sound]`, **0 `sorryAx`** (evidence
  `ax_g3.txt`);
- commit `45b540e` → `sync-from-tensorlean.sh` (11 port modules);
- docs updated as above.

**All three recorded gaps from the audit/path review are now closed**
(packed `OpUDot` mirror `26245f9`, `GroupNonUniformAll/Any/Reduce`
`3dbbdff`, `OpExtInst` `Clamp` `45b540e`). Remaining open items are the
two user decisions from the audit (SPIR-V producer choice; RADV/ACO
validation) and the quantized-K MMQ block-math half of gap 6.

## 2026-12-19 — SPIR-V producer decision: glslang on ggml's FA shaders (+ coverage evidence)

Closed the "which producer?" decision (audit recommendation; `SPIRV_PORT.md`
open question 2) with a **glslang** ruling and produced the first
real-module coverage evidence against the `Op` inductive.

**Decision: glslang** — it is ggml-vulkan's own producer (shaderc/glslang at
build time), so the verified SPIR-V is what ggml ships and RADV consumes;
the model's subset was reverse-engineered from exactly these shaders;
Triton's SPIR-V backend (experimental, fork-based) and the MLIR/LLVM
SPIR-V backend (experimental, not ggml's kernels) would validate a
different program. Recorded in `tensorverify/spirv/producer/README.md`;
the `SPIRV_PORT.md` open-question update rides with the next TensorLean
code increment (deliberate: one doc pass per increment, per the audit's
staleness discipline).

**Pipeline** (`tensorverify/spirv/producer/`, all pinned + reproducible via
`fetch_and_build.sh`): glslang `16.7.0` release → ggml `flash_attn.comp` +
`flash_attn_cm2.comp` and their includes at ggml pin
`9be313313c8ecb9488911bd64550190e3ed80f38` → five FA variants replicating
`vulkan-shaders-gen.cpp`'s `string_to_spv` define sets (scalar fp32/f16,
dot2, mmq int8, cm2) → `coverage.py` (SPIR-V binary walker; grammar JSONs
pinned at SPIRV-Headers `ce4f29cd5a7b`) → `coverage-report.md`.
Recorded deviations from ggml's build: glslangValidator for glslc (same
front-end), no spirv-opt `-O` (opcode set unaffected, counts
pre-optimization), `GL_GOOGLE_include_directive` injection (preprocessor
only).

**Coverage headline** (instructions/module): scalar fp32 5686 → 4376
modelled (77%) / 1032 declarative (18%) / 278 gap (5%); mmq 6604 →
5076/1164/364; cm2 3470 → 2199/993/278. Findings:

- FA hot loop covered; `OpExtInst FClamp` (43) occurs ×3 — real-module
  validation of yesterday's `Op.fclamp` (gap 3); `OpGroupNonUniformAll` ×4
  exercises gap 2; `Exp` ×23 / `Tanh` ×5 (item 4).
- **Scalar FA needs only core Vulkan 1.2 + `Float16`** — no
  `VulkanMemoryModel`, no `PhysicalStorageBufferAddresses` (evidence for
  open questions 1/5 on the scalar path); mmq adds `DotProduct*` +
  `GroupNonUniformClustered`; cm2 is the Phase-3 family (cooperative
  matrix/tensor/BDA/VulkanMemoryModel).
- Top gaps (union): `OpBitwiseAnd` ×380, `OpReturnValue` ×218,
  `OpConvertUToF` ×206, `OpFunctionCall` ×166, `OpFConvert` ×112,
  `OpVectorTimesScalar` ×81, `OpPhi` ×62, `OpSwitch` ×25, **predicted
  `OpGroupNonUniformShuffleXor` ×20** (FA reduction tree), `OpVectorShuffle`
  ×20, `OpFOrd*` ×~30; unmodelled GLSL ext insts `FMax` ×38, `Fma` ×8,
  `Pow` ×5, `FAbs`/`Round`/`UMin`.
- Surprises: `OpUDot` never emitted (0×; `OpSDot` ×1 despite
  `DotProductInput4x8BitPacked`); `OpGroupNonUniformIAdd` (gap 2's
  `groupReduce`) never exercised by FA — it is exercised by ggml's other
  `subgroupAdd` users.

**Proposed increments** (priority = frequency × ease, in README): #7 float
family (conversions/compares/FNegate), #8 subgroup tail (ShuffleXor, float
group ops), #9 GLSL ext-inst tail (FMax/Fma/Pow/… via the `glslClamp`
template), plus a decoder-side `BitwiseAnd/Or/Xor → ibin` mapping decision
and a structural normalization pass (inline functions, lower `OpPhi`,
expand `OpSwitch`) for the binary decoder.

**Evidence:** `tensorverify/spirv/producer/` — README (decision record),
`fetch_and_build.sh`, `coverage.py`, `coverage-report.md`, five `.spv`
artifacts, pinned shader sources. No TensorLean change this round (no
build protocol triggered); `check-liquid.py` runs on merge as usual.

## 2026-12-19 — flash attention study COMPLETE (capstone document)

The queued note "look into verifying the Vulkan Flash Attention kernel in
GGML against the SPIR-V semantics" (2026-12-15 request, investigated
2026-12-17) is closed with a capstone document:
**`tensorverify/notes/ggml-flash-attention-study.md`** (status COMPLETE).

The document consolidates, with evidence:

- **all seven original gaps → status table**: six closed with commit refs
  (`4692a32` loops, `b8d1b58` access chains, `4b3acf2`+`45b540e`
  ext-inst, `f4096e6`+`3dbbdff` subgroup ops, `17bec90`+`26245f9`
  integer dot, `82892d4` symbolic fsub/fmul); gap 6's quantization-block
  half explicitly open;
- **the study's six-item path-to-verification: six for six landed**,
  plus the bounded FA tile slice (`FASlice`, `1883e01`) and the three
  post-audit gap closures (`26245f9`, `3dbbdff`, `45b540e`);
- **producer question answered** (glslang, `822eb48`) with the five
  real compiled FA modules and the coverage table (77%/18%/5% scalar;
  `ShuffleXor` ×20 confirmed; scalar path needs only core Vulkan 1.2 +
  `Float16`);
- **the remaining proof backlog, precisely scoped with real-module
  frequencies**: #7 float family (design settled from the module bytes:
  fcvt-with-resolved-width, glslApp-shaped helpers, fcmp mirroring icmp,
  fneg as sign-bit flip, vector FConvert in, vector fcmp recorded),
  #8 subgroup tail, #9 GLSL ext-inst tail, decoder mappings
  (BitwiseAnd→ibin, structural normalization), gap 6 block math, Phase 3,
  and the deferred RADV/ACO decision;
- **updated verdict**: the original "cannot be verified as-is" is resolved
  for the study's purpose — every scalar-path blocker is closed or
  precisely characterized; what remains is the enumerated backlog, not an
  open study question.

**Evidence:** the document itself (§4-§8 with commit refs), the
`producer/` artifacts, and the PROGRESS entries it indexes. No TensorLean
change in this entry (doc-only).

## 2026-12-19 — float family increment #7 landed (FA coverage top gap)

First of the three coverage-driven increments from the producer study:
the float conversions/compares/negate family — the largest semantic gap
in the real FA modules (union `OpConvertUToF` ×206, `OpFConvert` ×112,
`OpConvertSToF` ×40, `OpFOrd*`/`OpFUnordNotEqual` ×~30, `OpFNegate` ×2).

**What changed (TensorLean `a6a9542`, six files, +1353/−241):**

- **Syntax**: `FCvt`/`FCmp` enums; `Op.fconvert`/`ufconvert`/`sfconvert`
  (the result width `wd` resolved by the front end — the branch-target
  precedent, checked against the result type in `exec`), `Op.fcmp`
  (0/1 at the operand width, as `icmp`), `Op.fneg`.
- **Semantics**: `glslApp`-shaped `fcvtApp`/`fnegApp`/`fcmpApp` with
  residue lemmas; `Val.mapFcvt` componentwise map; `exec` branches with
  scalar **and** vector shapes (the module bytes showed f16vec4↔vec4
  `OpFConvert` ×6-8/module, so vector conversions are in scope; vector
  float *compares* ×1-2 recorded as a limitation).
- **Semantics notes**: `s2f` reads two's-complement at the operand width
  (the real modules contain s8→f16); `fnegApp` flips the sign bit —
  correct at ±0 where an ExtReal negation would not be; `fcmpApp`'s
  ordered comparisons are false on NaN and `une` (GLSL `!=`) true.
- **Symbolic**: `SymExpr.cvtF`/`fcmp`/`fneg` nodes (eval/simplify/
  `eval_simplify`), `symFCvt`/`symFNeg`/`symFCmp` + eq lemmas, the
  `mapFcvtS_concrete` componentwise bridge, **8 soundness theorems**
  (scalar+vector per conversion, `fneg`, `fcmp`), **32
  `step`/`stepSimp`/`stepPre`/`stepPaths` wrappers** (scalar+vector
  families), `stepRegs` dispatch.
- **Bridge**: `Supported`/`toTerm`/`toTerm_simplifyFold` arms + **15
  frame bridges** (frame/map/path per op).
- **Theory**: five `exec_*_no_type` guards.
- `SPIRV_PORT.md`: producer open question **resolved (glslang)** with the
  coverage numbers, plus a coverage-table row for the float family.

**Verification (full protocol):**

- container full build: `Build completed successfully (4031 jobs)`,
  `EXIT=0`, 0 error lines (evidence `fc_fullbuild.txt`);
- `grep -rn "sorry\|admit\|TODO\|FIXME" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on **all 88 new/changed declarations** (10 defs
  + 2 enums, 3 residue lemmas, 12 symbolic defs/eqs/bridge lemma, 8
  soundness, 5 guards, 32 wrappers, 15 frames, 4 re-proved regressions):
  every entry a subset of `[propext, Classical.choice, Quot.sound]`,
  **0 `sorryAx`** (evidence `ax_g4.txt`);
- commit `a6a9542` → `sync-from-tensorlean.sh` (11 port modules).

**Coverage delta (regenerated `producer/coverage-report.md`):** scalar
fp32 gaps **278 → 194** (modelled 4376 → 4460); scalar f16 **284 → 194**;
dot2 **282 → 200**; mmq **364 → 274**; cm2 **278 → 234**. Remaining gaps
are exactly the recorded backlog: #8 subgroup tail (`ShuffleXor` ×20,
float group ops), #9 GLSL ext-inst tail (`FMax` ×38, `Fma`, `Pow`, …),
decoder mappings (`BitwiseAnd/Or/Xor` ×414 → `ibin`, structural
normalization: calls/phis/switches), and the cm2 Phase-3 family.

**Known limitation recorded:** vector float compares (×1-2/module) and
vector `ConvertUToF`/`SToF` instances (cm2-only) report `wrong` at exec —
the conversions' vector *mirror and soundness* are in place; the compare's
vector form is the next small follow-up.

## 2026-12-19 — GLSL std.450 tail increment #9 (FMax/Pow/Fma/UMin + FAbs/Round + vector readings)

Second of the three coverage-driven increments: the GLSL.std.450
instruction tail that made `exec` report `wrong` at runtime on real FA
modules — union frequencies `FMax` ×38, `Fma` ×8, `Pow` ×5, `UMin` ×5,
`FAbs`/`Round`/`FClamp` ×1-3 each (the last three in their **vector**
component shapes, which the gap-3 scalar `fclamp` did not cover).

**What changed (TensorLean `1d6b404`, six files, +1309/−44):**

- **Semantics**: `ratPowNat`/`ratFloor`/`ratRound`/`ratLog`/`ratPow` —
  `Pow`'s semantics chosen from the module bytes (its exponent is a
  runtime-loaded value, so: exact integer-exponent fast path, otherwise
  the model's Taylor `exp (y · ln x)`; `Round` rounds half away from
  zero; all recorded as deterministic conventions, hardware agreement not
  claimed); `glslBinApp` (`FMax` = extended-real max, `Pow`),
  `glslFmaApp` (fused exact product-sum rounded once), `iuminApp`
  (minimum of unsigned residues) — all `glslApp`-shaped with residue
  lemmas; `Val.mapFext` (unary vector, strict widths) and
  `Val.mapFclamp` (ternary vector, strict widths).
- **exec**: unary set widened to `{Exp, Tanh, FAbs, Round}` with a vector
  component branch; three new branches (`fext2` validating
  `inst ∈ {40,26}`, `ffma`, `iumin`); `fclamp` gained its vector branch.
- **Syntax**: `Op.fext2 (inst)`, `Op.ffma`, `Op.iumin` — dedicated
  constructors following the `fclamp`/`barrier` precedent.
- **Symbolic**: `SymExpr.fext2`/`ffma`/`iumin` nodes; `mapFextS`/
  `mapFclampS` with `mapFextS_concrete`/`mapFclampS_concrete` bridges;
  `symFext2`/`symFFma`/`symIUmin` + eqs; **vector arms for `symFExt` and
  `symFClamp`** (+ eq_vec lemmas); **7 soundness theorems** (scalar+vector
  extInst, scalar+vector fclamp, fext2, ffma, iumin); **20 wrappers**;
  `symFExt_sound`'s `hinst` widened to the four unary instructions.
- **Theory**: `exec_extInst_unsupported` widened (+5 new guards, incl.
  `exec_fext2_bad_inst` and the corrected `exec_fext2_no_type`, which
  needs the instruction-number hypothesis to be true).
- **Bridge**: `Supported`/`toTerm`/`simplifyFold` arms for the new nodes,
  vector cases in the `fext`/`fclamp` frame bridges (the strict width
  checks align the result widths), **9 new frame bridges**.
- `SPIRV_PORT.md`: extInst + float-family coverage rows and the
  extended-instructions narrative updated.

**Verification (full protocol):**

- container full build: `Build completed successfully (4031 jobs)`,
  `EXIT=0`, 0 error lines (evidence `e9_fullbuild.txt`);
- `grep -rn "sorry\|admit\|TODO\|FIXME" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on **all 87 new/changed declarations** (17
  Semantics defs/lemmas, 20 symbolic defs/eqs/bridges, 7 soundness, 20
  wrappers, 6 Theory guards, 17 Bridge frames/regressions): every entry a
  subset of `[propext, Classical.choice, Quot.sound]`, **0 `sorryAx`**
  (evidence `ax_g5.txt`);
- commit `1d6b404` → `sync-from-tensorlean.sh` (11 port modules).

**Note on coverage accounting:** `FMax`/`Fma`/`Pow`/`UMin`/`FAbs`/`Round`
are `OpExtInst` *instruction numbers*, not opcodes — the coverage
classifier keys on opcodes, so the numbers are unchanged; the
instruction-level modelled set is recorded in the `OpExtInst` row of
`producer/README.md`/the report's operand detail. Remaining gaps are
exactly the recorded backlog: **#8 subgroup tail**
(`ShuffleXor` ×20, `GroupNonUniformFAdd`/`FMax` ×1-2, `OpAll` ×4), the
decoder-mapping items (`BitwiseAnd/Or/Xor` ×414 → `ibin`,
`VectorTimesScalar` ×81, `VectorShuffle` ×20) and the structural
normalization (calls/returns/phis/switches) for the binary decoder, plus
the cm2 Phase-3 family.

## 2026-12-19 — subgroup tail increment #8 (OpAll, ShuffleXor, float group FAdd/FMax)

Third of the coverage-driven increments, and the last FA-specific
semantic gap: the subgroup collectives that made `exec`/`groupStep`
report `wrong` on real FA modules. Frequencies from the five compiled
modules: `OpGroupNonUniformShuffleXor` x20 (the FA reduction tree),
`OpGroupNonUniformFAdd` x1 and `OpGroupNonUniformFMax` x1 (both
`GroupOperation = ClusteredReduce` with a **runtime-loaded cluster size
of 8**), `OpAll` x4.

**What changed (TensorLean `5c81c02`, six files, +577/−2):**

- **Semantics**: `Val.allAny` — the `OpAll`/`OpAny` reading of a boolean
  component list: `none` unless every component is an integer, otherwise
  the **head component's width** and whether every/some component is
  nonzero (`&&`/`||` fold). Bool results carry the operand width, as the
  other boolean-producing ops do. Plus `Val.allAny_int_cons`, a one-step
  unfold lemma (proved by `simp [Val.allAny]`, since `rfl` does not
  unfold the nested match).
- **exec**: `.allAny` branch with the full type check — result type must
  be `vector comp n`, `comp` must be `bool`, the operand's component
  count must equal `n`, and every component must be an integer — result
  `.int ((if b then 1 else 0) % 2^wd) wd`.
- **Workgroup** (the `groupStep` layer, gap-2's `groupStep` templates):
  `groupFloatsIn` (floats held by invocations in `[lo, hi)`, `none` on a
  hole), `isGroupOp` extended, and three new branches:
  - `groupShuffleXor`: reads the mask from a register (as
    `groupShuffle` does), source invocation `i xor id`, `wrong` if that
    id is outside the group or lacks the value.
  - `groupFAdd`/`groupFMax` in **Reduce** (`gop = 0`, whole group) and
    **ClusteredReduce** (`gop = 3`, cluster base `(i / cz) * cz`, size
    `cz` from a register) form; `gop = 1/2` (scan variants) report
    `wrong`, as `groupReduce` does. Sums fold `floatBin .add` over the
    residues; maxima fold `glslBinApp 40` (`FMax`), both recorded as
    deterministic conventions (SPIR-V leaves the order
    implementation-defined).
  - **12 `groupStep_*` theorems** (happy path, no-scope, missing value,
    bad mask / non-positive cluster size).
- **Symbolic**: `SymVal.allAnyS` — each component's nonzero test as
  `icmp w .ne e (const 0)` at the component's own width, folded with an
  `ite` chain (`ite hd tail (const 0)` for All, `ite hd (const 1) tail`
  for Any) so the evaluation is *exactly* the concrete `&&`/`||` fold;
  `SymRegs.symAllAny` + `_eq`; `SymVal.allAnyS_concrete` (the bridge);
  `symAllAny_sound`; **4 wrappers** (`step`/`stepSimp`/`stepPre`/
  `stepPaths`); the `stepRegs` dispatch arm.
- **Bridge**: `step_allAny_matchTerms`, `step_allAny_matchTermsMap`,
  `stepPaths_allAny_matchTermsMap`.
- **Theory**: `exec_allAny_vector_count`, `exec_allAny_no_type`,
  `exec_allAny_no_bool_type`, `exec_allAny_no_bools`.

**Verification (full protocol):**

- container full build: `Build completed successfully (4031 jobs)`,
  `EXIT=0`, 0 error lines (evidence `e8_fullbuild2.txt`);
- `grep -rn "sorry\|admit\|TODO\|FIXME" lean/PtxSem/Spirv/` → **0 matches**;
- `#print axioms` census on **all 36 new/changed declarations** (4
  Syntax, 2 Semantics, 14 Workgroup, 9 Symbolic, 3 Bridge, 4 Theory):
  every entry a subset of `[propext, Classical.choice, Quot.sound]`,
  **0 `sorryAx`** (evidence `ax_g6.txt`);
- commit `5c81c02` → `sync-from-tensorlean.sh` (11 port modules).

**Proof notes (recorded for the next agent):** `simp` normalises
`¬(decide (x % 2^w ≠ 0))` into `2^w ∣ x`, which silently orphans a
`generalize hd : decide (...) = D` — case on the *normal form*
(`Classical.em (2^w ∣ ...)`) instead; `Val.allAny`'s nested match is not
`rfl`-reducible, so the one-step unfold lemma needs `simp [Val.allAny]`;
`Val.int`'s first argument is `Int`, so a lemma binder declared `Nat`
makes the simp pattern `Val.int ↑z …` and never matches.

**Remaining backlog (unchanged, in order):** decoder-mapping items
(`BitwiseAnd`/`Or`/`Xor` x414 → `ibin`, `VectorTimesScalar` x81,
`VectorShuffle` x20), structural normalization (calls/returns/phis/
switch) + the SPIR-V binary decoder milestone, gap-6 block math,
Phase-3 cm2, and the deferred RADV/ACO validation decision.

## Increment #9 — GLSL ext-inst tail (fext2/ffma/iumin, FAbs/Round vector)
- **Lean code**: Syntax (`FCvt`/`FCmp` enums + `fext2`/`ffma`/`iumin` ctors), Semantics
  (`ratPowNat`/`ratFloor`/`ratRound`/`ratLog`/`ratPow`, restructured `glslCore` {27,21,4,1},
  `glslBinCore/App` + emod, `glslFmaCore/App` + emod, `iuminApp` + emod, `Val.mapFext`/`mapFclamp`,
  widened extInst exec branch + vector branch, fclamp vector branch, 3 new exec branches), Theory
  (`exec_extInst_unsupported` widened to four hypotheses with the FAbs/Round message; 5 new guards),
  Symbolic (nodes `fext2`/`ffma`/`iumin` + eval/simplify/eval_simplify, `symFext2`/`symFFma`/
  `symIUmin` + eqs, `mapFextS`/`mapFclampS`, concrete variants, 8 soundness incl.
  `symFExt_vector_sound`/`symFClamp_vector_sound`; hinst widened at 5 sites; 20 wrappers), Bridge
  (9 match arms, fext frames vec-cases, fclamp frames rewritten with full shape tree, 9 new frames).
- **Evidence**: `/home/emchan/.axchk-work/e9_fullbuild.txt` — `Build completed successfully (4031 jobs)`, EXIT=0;
  probe `AxChkG5.lean` (`/home/emchan/.axchk-work/v10.txt`) — all 62 printed lemmas ⊆ `[propext, Classical.choice, Quot.sound]`, no `sorryAx`.
- **Protocol**: TensorLean commit `0665c6f` → sync → PROGRESS entry (this) → draft push → merge main.

## Vulkan flash-attention fix strategy — complete (Bugs #1–#5)

All five recommendations from `tensorverify/spirv/vulkan-proof-findings.md`
are now addressed in the formal proof. Bugs #2–#5 landed across TensorLean
commits `27c7c42` (NEG_FLT_MAX_OVER_2), `184d145`/`c20f4aa`/`a43cc9b`/`de56b1d`
(interval arithmetic + hardware precision models + `glslCore_*_interval`),
`3577e2b` (`fmaDotProd` via `glslFmaApp`), and this increment `3b7c2bc`
(soundness + Bug #1 documentation).

- **Soundness (Bugs #3/#4)**: proved `ratExpInterval_sound` — `ratExp(x)` lies
  in `[s - err, s + err]` via `ratPowNat_nonneg` + `ratExpInterval_err_nonneg`
  (universally sound: `exp` has no pole). The *universal* tanh-interval claim is
  **false**: the map `(e-1)/(e+1)` has a pole at `e = -1`, and for sufficiently
  negative `2x` the 64-term exp interval straddles it, pushing `f(E)` outside the
  image. Replaced the `sorry`-bearing `ratTanhInterval_sound` with a precise
  documentation note recording the limitation and the valid float32 range.
- **Bug #1 (recommendation #2, previously open)**: documented the `f16vec4`
  `subgroupShuffleXor` AMD RDNA2-and-below hardware defect on the
  `groupShuffleXor` constructor in `Syntax.lean` — the GGML Vulkan backend
  works around it by shuffling the full `vec4`; the width-agnostic model matches
  the workaround's intended result.
- **Evidence**: `/home/emchan/.axchk-work/v30_fullbuild.txt` — Stage 1/2/3 all OK,
  `Build completed successfully (4031 jobs)` + `(2690 jobs)`, `status=0`, EXIT=0,
  0 error lines; `grep -rn "sorry|admit|TODO|FIXME" lean/PtxSem/Spirv/` → 0 matches;
  axiom census `AxChkG7.lean` (`/home/emchan/.axchk-work/ax_g7.txt`) — all 7 new
  declarations ⊆ `[propext, Classical.choice, Quot.sound]`, 0 `sorryAx`.
- **Protocol**: TensorLean commits `3b7c2bc` (fix strategy) + `e990033` (build
  cache infra), local on `spirv-port-attempt` (never pushed upstream) →
  `sync-from-tensorlean.sh` → PROGRESS entry (this) → commit → liquid check →
  push main.

## Increment #11 — SPIR-V binary decoder foundation (word-stream decode)

The decoder milestone's front half: `tensorverify/spirv/lean/PtxSem/Spirv/Decode.lean`
mirrors the new TensorLean module `PtxSem.Spirv.Decode`, which decodes a real SPIR-V
binary's *word stream* — the 5-word header (magic `0x07230203`, version, generator,
bound, schema) plus the instruction stream (opcode = low 16 bits, total word count =
high 16 bits of each instruction's first word) — into `RawInst` (opcode, word count,
operand words). It does **not** yet map operands onto the `Op` type; that plus the
structural normalisation (inline `OpFunctionCall`/`OpReturnValue`, lower `OpPhi`, expand
`OpSwitch`) is the milestone's next increment.

- **Lean code**: `Decode.lean` — `spirvMagic`, `SpirvHeader`, `RawInst`, `decodeHeader`,
  `decodeInstsFuel` (structurally recursive on a fuel bound = input length; the earlier
  `drop`-based well-founded recursion elaborated by *looping* even at 8× heartbeats, so
  fuel makes it fast and structural), `decodeInsts`, `SpirvModule`, `decodeModule`,
  `instsWords`, plus soundness `instsWords_cons`, `decodeInstsFuel_partition` (a
  successful decode exactly partitions the input — summed word counts = input length),
  `decodeHeader_len` (header consumes exactly 5 words), `decodeModule_partition`
  (`5 + instsWords insts = ws.length`). Malformed input → `Except.error`, never loops.
- **Validation against real modules**: `fa_cm2_f16.spv` decodes to
  `insts=3470 bound=2292 ver=67072 words=14311`, matching `coverage.py` and a Python
  reference decoder on **all five** artifacts (5686/5714/5699/6604/3470 instructions,
  exact word consumption, bounds and versions agree).
- **Evidence**: `/home/emchan/.axchk-work/v31_decode_fullbuild.txt` — Stage 1/2/3 all OK,
  `Build completed successfully (4032 jobs)` (lean, +1 for `Decode.lean`) + `(2690 jobs)`
  (specs), `status=0`, EXIT=0; `grep -rn "sorry|admit|TODO|FIXME" lean/PtxSem/Spirv/` → 0
  matches; axiom census `AxChkG8.lean` (`/home/emchan/.axchk-work/ax_g8.txt`) — all 10 new
  declarations ⊆ `[propext, Quot.sound]`, 0 `sorryAx`.
- **Protocol**: TensorLean commit `d191c16` → sync → PROGRESS entry (this) → commit →
  liquid check → push main.

## Increment #12 — SPIR-V opcode → `Op` mapping (`decodeOp`)

Continues the decoder milestone: `decodeOp : RawInst → Except String Op` maps a decoded
raw instruction onto the `Op` subset for the direct (non-normalisation) semantic core.

- **Lean code**: `Decode.lean` adds `decodeOp` covering type declarations
  (`Void`/`Bool`/`Int`/`Float`/`Vector`), memory (`load`/`store`/`accessChain`),
  integer arithmetic **including the backlog's decoder-mapping decisions
  `OpBitwiseAnd`/`OpBitwiseOr`/`OpBitwiseXor` → `ibin`** and shifts, float arithmetic,
  `OpVectorTimesScalar` → `vectorTimesScalar`, integer/float comparisons, unary/logic/
  select, width-free conversions, composites, control flow, barriers, and subgroup
  collectives; plus `decodeOps` (folds over a stream) and the `rfl`-decided lemmas
  `decodeOp_bitwiseAnd`/`bitwiseOr`/`bitwiseXor`/`vectorTimesScalar` pinning the
  specific decisions.
- **Validation on `fa_scalar_fp32.spv`**: **4034/5686** instructions map (71%). The
  unmapped split cleanly into (a) declarative instructions the decoder *skips*
  (`OpCapability`/`OpName`/`OpDecorate`/`OpFunction`/…) and (b) the deferred categories —
  constant/type/StorageClass/width-resolved forms (`OpConstant`, `OpTypePointer`,
  `OpVariable`, `OpTypeArray`, `OpFConvert`/`OpConvertUToF`/`OpConvertSToF`),
  `OpExtInst` per-instruction dispatch, and the normalisation-requiring
  `OpFunctionCall`/`OpPhi`/`OpSwitch`/`OpReturnValue`/`OpUnreachable` + `OpVectorShuffle`
  — all increment #13 (opcode completion + structural normalisation).
- **Evidence**: `/home/emchan/.axchk-work/v32_decodeop_fullbuild.txt` — Stage 1/2/3 all OK,
  `Build completed successfully (4032 jobs)` + `(2690 jobs)`, `status=0`, EXIT=0;
  `grep -rn "sorry|admit|TODO|FIXME" lean/PtxSem/Spirv/` → 0 matches; axiom census
  `AxChkG9.lean` (`/home/emchan/.axchk-work/ax_g9.txt`) — all 6 new declarations ⊆
  `[propext]`, 0 `sorryAx`.
- **Protocol**: TensorLean commit `faebe7a` → sync → PROGRESS entry (this) → commit →
  liquid check → push main.

## Increment #13 — SPIR-V opcode completion (decl-skip, type resolution, ext-inst dispatch)

`decodeProgram` now processes a real module's instruction stream end-to-end minus
normalisation: it skips declarative instructions and maps the semantic core with type
resolution. Decode coverage on `fa_scalar_fp32.spv` rose to **4546/5686 (80%)**.

- **Lean code**: `StorageClass.fromNat?` (Syntax) → `OpVariable`/`OpTypePointer`; a
  `TyInfo` type table (`collectTypes`/`lookupTy`, one upfront pass since SPIR-V declares
  types before use) → `OpConstant` (int/float via result type, `constValue` assembling
  value words); `resolveFloatWidth` → the width-resolved `OpConvertUToF`/`OpConvertSToF`/
  `OpFConvert` (wd = result float/component width, matching `exec`); `OpExtInst` dispatch
  to the dedicated GLSL.std.450 constructors (`extInst`/`fext2`/`iumin`/`fclamp`/`ffma`);
  `declOpcodes`/`isDeclOpcode` (declarative skip set, from `coverage.py`'s grammar
  classification); `decodeProgram` (skip decls + `decodeOpTy`).
- **Validation on `fa_scalar_fp32.spv`**: decl-skipped **1032** (exactly `coverage.py`'s
  decl count), mapped **4546/5686 (80%)**, deferred **108** = `OpTypeArray`
  (constant-id length) + the normalisation-requiring `OpFunctionCall`/`OpPhi`/`OpSwitch`/
  `OpReturnValue`/`OpUnreachable`/`OpVectorShuffle` — the structural-normalisation pass
  (increment #14, the decoder milestone's final piece).
- **Evidence**: `/home/emchan/.axchk-work/v33_opcomp_fullbuild.txt` — Stage 1/2/3 all OK,
  `Build completed successfully (4032 jobs)` + `(2690 jobs)`, `status=0`, EXIT=0, 0 error
  lines; `grep -rn "sorry|admit|TODO|FIXME" lean/PtxSem/Spirv/` → 0 matches; axiom census
  `AxChkG10.lean` (`/home/emchan/.axchk-work/ax_g10.txt`) — all 10 new declarations ⊆
  `[propext]`, 0 `sorryAx`.
- **Protocol**: TensorLean commit `9844fa9` → sync → PROGRESS entry (this) → commit →
  liquid check → push main.

## Increment #14 — SPIR-V structural normalisation, part 1: function inlining

The subset has no `OpFunctionCall`/`OpReturnValue`, so a decoded module must be
normalised into the flat form `exec` runs. This increment lands the inliner —
the hardest piece of the decoder milestone's normalisation.

- **Lean code**: `splitModule` (header / entry id / function definitions via one
  `foldl`), `renameLabels` (rewrite a body's label defs + branch/merge targets to
  fresh ids, so inlining one function twice never duplicates a label — index-based
  `branch` would be ambiguous), `inlineCalls` (splice each callee's label-renamed
  body at the call site, initialise params with `OpCopyObject` copies from the
  args, rewrite `OpReturnValue` to copy-result + branch-to-fresh-continuation,
  recurse into nested calls), `normalize` (header + inlined entry, plus
  `OpUnreachable`→`OpReturn` and `OpTypeArray` length-id→value via
  `collectConstants`), and `decodeOpTy` now mapping `OpTypeArray`. `inlineCalls`
  is `partial` (call-graph acyclicity — Vulkan forbids recursion — not proved);
  the census confirms it depends on **no axioms**.
- **Validation on `fa_scalar_fp32.spv`**: `OpFunctionCall` **35→0**,
  `OpReturnValue` **31→0**, `OpUnreachable` 15→0; deferred set **108→59** — now
  exactly `OpPhi`(14)/`OpSwitch`(25)/`OpVectorShuffle`(20), the CFG-requiring
  transforms (increment #15).
- **Evidence**: `/home/emchan/.axchk-work/v34_inline_fullbuild.txt` — Stage 1/2/3
  all OK, `Build completed successfully (4032 jobs)` + `(2690 jobs)`, `status=0`,
  EXIT=0; `grep -rn "sorry|admit|TODO|FIXME" lean/PtxSem/Spirv/` → 0 matches; axiom
  census `AxChkG11.lean` (`/home/emchan/.axchk-work/ax_g11.txt`) — all new
  declarations ⊆ `[propext]`, 0 `sorryAx`.
- **Protocol**: TensorLean commit `df99b84` → sync → PROGRESS entry (this) →
  commit → liquid check → push main.

## Increment #15 — SPIR-V decoder end-to-end on the scalar path (normalisation + linking)

**Milestone: `decodeLinked` turns a real `.spv` into a runnable `Module` for the
scalar flash-attention path.** This completes the decoder milestone's primary
target.

- **Lean code**: `transformPass` (per-instruction, fresh-id threaded) —
  `OpUnreachable`→`OpReturn`, `OpTypeArray` length resolution, `OpVectorShuffle` →
  `OpCompositeExtract`+`OpCompositeConstruct`, `OpSwitch` → `OpIEqual`+
  `OpBranchConditional` chain (`expandSwitch`, using `findDefType` for the
  selector's type and `findBoolType` for the comparison's result type);
  `lowerPhi` (SSA destruction — `OpCopyObject` at each predecessor's terminator,
  phi dropped; sound because each phi's result id is unique and dominance blocks
  premature reads); `link` (resolve branch/merge label-id targets to instruction
  indices, what `exec`'s `pc := target` requires); `decodeLinked` =
  decodeModule → decodeProgram → link. `renameLabels` now also rewrites
  `OpSwitch` targets + `OpPhi` parents (odd operand positions);
  `StorageClass.fromNat?` corrects `PhysicalStorageBuffer` to **5349**.
- **End-to-end result**: `decodeLinked` succeeds on **`fa_scalar_fp32.spv`
  (10152 instructions)** and **`fa_scalar_f16.spv` (10146)**, both with
  **`targetsOk = true`** (every branch target resolves to a label). The other
  three modules (`fa_dot2_f16`/`fa_mmq_int8`/`fa_cm2_f16`) fail only on three
  opcodes with no `Op` constructor — `OpFDot2MixAcc32VALVE`(6916),
  `OpConvertFToS`(110), `OpCreateTensorLayoutNV`(5372) — the mmq/dot2/cm2
  paths' own content gaps (gap-6, Phase-3).
- **Evidence**: `/home/emchan/.axchk-work/v35_decode_fullbuild.txt` — Stage 1/2/3
  all OK, `Build completed successfully (4032 jobs)` + `(2690 jobs)`, `status=0`,
  EXIT=0, 0 error lines; `grep -rn "sorry|admit|TODO|FIXME" lean/PtxSem/Spirv/` →
  0 matches; axiom census `AxChkG12.lean` (`/home/emchan/.axchk-work/ax_g12.txt`)
  — all new declarations ⊆ `[propext]`, 0 `sorryAx`.
- **Protocol**: TensorLean commit `ea93a3d` → sync → PROGRESS entry (this) →
  commit → liquid check → push main.
- **Next**: the correspondence theorem — tie a decoded module's `exec` to the
  flash-attention reference (`FASlice`/`Theory` soundness chain).

## Correspondence preparation — `link` internals exposed (no theorem yet)

**Honest status:** the decoder milestone (#11–#15) is complete for the scalar
path (`decodeLinked fa_scalar_fp32.spv` → 10152 instrs, `targetsOk=true`), but
the **correspondence theorem** — *a decoded module's `exec` reaches a state
matching the flash-attention reference* — is **not yet stated or proven**. This
increment is preparation for it, not the theorem itself.

- **Change**: split `link` into top-level `labelPositions` / `resolveLabel` /
  `rewriteTargets` (identical behaviour) so a proof can reason about them
  directly instead of through `link`'s local closures. `decodeLinked` and its
  end-to-end validation are unchanged.
- **Proof-feasibility probe** (evidence of where the theorem work lies):
  `(l.toArray)[i]? = l[i]?` **is** provable by `simp` (the Array side is fine);
  but `List.mapM` unfolds to an accumulator `.loop` (so element-wise reasoning
  needs a structural `rewriteAll` refactor rather than `mapM`), and
  `List.find?_eq_some` / `List.mem_zip_iff` don't exist under those names —
  the label-membership step needs `find?`-inversion and a zip-index lemma
  derived by induction. A `decodeLinked ws = .ok m → Module.targetsResolved m`
  attempt was started and **removed to keep the tree `sorry`-free**.
- **Why it's large**: stating *exec matches FA* requires the decoded module as a
  Lean value (it is runtime-computed from `.spv` bytes, ~10k instructions), then
  either embedding it or reasoning about `decodeLinked`'s output generally, plus
  float-evaluation hypotheses (the same limitation `FASlice` records). This is
  the genuine next phase and is multi-session.
- **Evidence**: target build green; census `AxChkG13.lean` all decls ⊆
  `[propext]`, 0 `sorryAx`; `grep -rn "sorry|TODO|FIXME" lean/PtxSem/Spirv/` → 0.
- **Protocol**: TensorLean commit `029d67a` → sync → PROGRESS entry (this) →
  commit → liquid → push main.

## Correspondence theorem — a decoded module's `exec` reaches the FA reference state

**Milestone: the correspondence theorem is stated and proven.** This closes the
preparation gap recorded above ("the correspondence theorem … is not yet stated
or proven").

- **Theorem** `decodeLinked_fa_correspondence`
  (`lean/PtxSem/Spirv/Correspondence.lean`): given `decodeLinked ws = .ok m`
  (a decoded ggml module) and window agreement
  `∀ i ≤ 37, m[i]? = faSlice[i]?` (the FA computation reads exactly
  instructions `0..37` of the reference slice — `0..24` initialise the tile,
  `25..37` compute it), the conclusion is a triple:
  (i) `Module.targetsResolved m` — every branch target is a label position,
  the `exec` driver's `pc := target` precondition, from `decodeLinked` alone;
  (ii) `(runTo m 13 (runTo m 25 initial)).mem .workgroup 30 =
  some (.float (0x40000000 : Int) 32)` — the output cell holds `2.0`, the
  reference FA value; (iii) that output projection **equals**
  `(runTo faSlice 13 (runTo faSlice 25 initial)).mem .workgroup 30` — literally
  matching the flash-attention reference run.
- **Supporting lemmas** (`Decode.lean`): `rewriteAll_ok_nth` /
  `rewriteAll_ok_nth_rev` (element-wise inversion of a successful link),
  `rewriteTargets_branchConditional_src`, `resolveLabel_mem` (a resolved label
  id is a `labelPositions` member → the source program has the label at that
  index), `link_targetsResolved`, and the foundation
  **`decodeLinked_targetsResolved : decodeLinked ws = .ok m →
  Module.targetsResolved m`**; plus `toArray_getElem`/`toArray_getElem?`
  array↔list bridges and `rewriteTargets_label`.
- **Supporting lemmas** (`Correspondence.lean`): `faWindow_prefix25` (the
  25-step init phase over an *abstract* module — proved by `simp`, where the
  reference's `rfl` proof cannot run), `faWindow_exec` (the compute phase,
  a line-by-line mirror of `faSlice_computes` with `hagree`-rewritten
  instruction fetches), `faWindow_matches_ref`.
- **Why the statement is conditional**: the module is runtime-computed from
  `.spv` bytes (~10k instructions), so the theorem reasons about
  `decodeLinked`'s output *generally* (the alternative sketched in the
  preparation entry). Discharging `hagree` for the full ggml
  `fa_scalar_fp32.spv` needs its FA region located (its preamble occupies the
  early instructions) and ggml's register allocation related to `faSlice`'s —
  a separate, recorded content gap; float evaluation remains hypotheses, as in
  `FASlice`.
- **Evidence**: full container build `Build completed successfully (4032
  jobs)`, EXIT=0; `grep -rn "sorry|TODO|FIXME" lean/PtxSem/Spirv/` → 0
  matches; axiom census `AxChkG14.lean`
  (`/home/emchan/.axchk-work/ax_g14.txt`) — all14 new declarations ⊆
  `[propext, Classical.choice, Quot.sound]`, 0 `sorryAx`.
- **Protocol**: TensorLean commit `d0aa3fd` (local, `spirv-port-attempt`) →
  sync → PROGRESS entry (this) → commit → liquid → push main.
- **Remaining content gaps** (unchanged, deferred):3 modules still fail
  decode on opcodes with no `Op` constructor (`OpFDot2MixAcc32VALVE`6916,
  `OpConvertFToS`110, `OpCreateTensorLayoutNV`5372) — the mmq/dot2/cm2
  paths' own gaps (gap-6, Phase-3); window-agreement discharge for the full
  binary (above).

## Increment #16 — all five ggml modules decode; correspondence strengthened (cfResolved + readback)

**Milestone: full decode coverage.** The three-opcode blocker from #15 was an
artifact of first-error reporting — the complete unmapped set (found by scanning
every instruction) was larger. All five ggml FA modules now decode end-to-end
with `targetsOk = true`: `fa_scalar_fp32` (10152 instrs), `fa_scalar_f16`
(10146), `fa_dot2_f16` (10126), `fa_mmq_int8` (7508), `fa_cm2_f16` (1602).

- **Opcodes modelled** (`Syntax`/`Decode`/`Semantics`):
  - `OpConvertFToS` (110) — scalar *and* vector signed-int results (the mmq
    path uses `ivec4`); `ftosApp` reads the pattern as an exact extended real,
    truncates toward zero (`Rat` num/den `tdiv`) and returns `none` exactly
    where SPIR-V leaves the result undefined (NaN, infinity, out of range);
    `Val.mapFtos` is the componentwise reading.
  - `OpSDot`/`OpUDot` (4450/4451) — mapped to the existing `.sdot`/`.udot`
    with the explicit `PackedVectorFormat` operand (present ⇒ packed4x8).
  - `OpFDot2MixAcc32VALVE` (6916) — spec order: convert components to the
    `f32` result, two `floatBin` multiplies, two adds; the extension makes
    precision implementation-defined (its Issues section says so), and the
    subset fixes and documents that order.
  - `OpTypeCooperativeMatrixKHR` (4456) — new `TyInfo.coopMatrix` recorded in
    `collectTypes`, so `resolveFloatWidth` sees through it (fixes `OpFConvert`
    whose result type is a cooperative matrix).
  - `OpMatrixTimesScalar` (143), the cooperative-matrix family
    (4459/4460/5366–5369) and the SPV_NV_tensor_addressing family
    (5373–5377/5384) — decode-accepted with spec-shaped operands; `exec`
    reports the documented modelled-subset boundary (one combined arm, as for
    the subgroup collectives): matrix/cooperative-matrix/tensor-layout
    *values* remain the matrix/Phase-3 content gap, recorded in each
    constructor's docstring. gap-6 (quantization block math) untouched.
- **Correspondence strengthened** (the theorem from the previous entry now
  concludes): `Module.cfResolved m` (branch **and** merge targets — new
  `rewriteTargets_loopMerge_src`/`rewriteTargets_selectionMerge_src`,
  `link_mergesResolved`, `decodeLinked_mergesResolved`,
  `decodeLinked_cfResolved`) **∧** output cell `2.0` **∧** output projection
  equals the reference run **∧** read-back register `2.0` (new
  `faWindow_readback`, mirroring `faSlice_readback`).
- **Evidence**: full container build `Build completed successfully (4032 jobs)`,
  EXIT=0; `grep -rn "sorry|TODO|FIXME" lean/PtxSem/Spirv/` → 0; census
  `AxChkG15.lean` (`/home/emchan/.axchk-work/ax_g15.txt`) — all new
  declarations ⊆ `[propext, Classical.choice, Quot.sound]`, 0 `sorryAx`;
  decode validation harness over all five `.spv` files (output above).
- **Protocol**: TensorLean commit `8014ae6` (local, `spirv-port-attempt`) →
  sync → PROGRESS entry (this) → commit → liquid → push main.
- **Remaining content gaps** (honest): matrix/cooperative-matrix/tensor-layout
  *semantics* (Phase-3 — decode accepts, exec reports the boundary);
  gap-6 quantization block math; the correspondence's window-agreement
  discharge for the full ggml binary (locate its FA region + relate ggml's
  register allocation to `faSlice`'s); RADV/ACO validation (deferred user
  decision).

## RADV/ACO validation — attempted, blocked on hardware (runbook prepared)

The deferred RADV/ACO validation decision was activated ("let's do radv with
aco, in the recommended order: CTS baseline → kernel runs → record") and
**attempted on this machine — it is blocked: there is no AMD GPU here**, and
RADV/ACO cannot execute without one.

- **Evidence** (all collected 2026-12-20, reproduced in
  `spirv/radv-validation/runbook.md`): `lspci -nn` shows **zero AMD
  (0x1002) devices** (Intel UHD 630 + NVIDIA RTX 3060 only); `/dev/drm`
  vendors are `0x8086`/`0x10de`; `amdgpu` is not loaded; a compiled Vulkan
  enumeration probe (`spirv/radv-validation/vkenum.c`) reports **3 physical
  devices under all ICDs (NVIDIA, Intel, llvmpipe) and `physical devices: 0`
  when restricted to the RADV ICD** (`radeon_icd.json`). The RADV *driver*
  itself is installed and current (Mesa 25.2.8, `libvulkan_radeon.so`) —
  only the hardware is missing. No remote GPU host is configured
  (no `~/.ssh/config`, localhost-only `/etc/hosts`), and `vulkan-tools`/
  CTS are not installed (no passwordless sudo).
- **Not a model gap**: this is a physical-resource blocker, not a proof or
  content gap — the three validation tasks cannot start until an AMD GPU
  machine (or remote access to one) is provided.
- **Prepared**: `spirv/radv-validation/runbook.md` fixes the exact order
  and commands for when hardware arrives — (1) `deqp-vk -n 'dEQP-VK.compute.*'`
  baseline on RADV+ACO (0 Fail verdict; optional `RADV_DEBUG=llvm`
  differential, debug builds only per Mesa docs), (2) kernel runs via
  Route A `test-backend-ops -b Vulkan` (ggml's CPU-reference oracle) then
  Route B a standalone harness for the five `.spv` files (interface facts
  already extracted: spec constants 0–15, push-constant `parameter` block,
  SSBO bindings 0–6), with the model-comparison points spelled out (the
  proven slice-level `2.0` correspondence vs the recorded full-kernel
  window-agreement gap), and (3) a recording template (GPU, amdgpu, Mesa
  version, backend, results).
- **Protocol**: researchagent commit (this) → push main. No TensorLean
  change (no proof/code touched).

### RADV/ACO validation — handoff: restart on an AMD GPU machine

**Decision (user): restart the RADV/ACO validation on a machine with an AMD
GPU.** The blocker and evidence are in the entry above; nothing further can
run on this host (no AMD device — RADV ICD reports `physical devices: 0`).

**Starting point for the restart** (everything is committed):

1. Read `spirv/radv-validation/runbook.md` — it fixes the order
   (CTS compute baseline → kernel runs → record), the exact commands
   (`deqp-vk -n 'dEQP-VK.compute.*'`, Route A `test-backend-ops`, Route B
   standalone `.spv` harness with the shader-interface facts), and the
   recording template (GPU, amdgpu, Mesa version, backend, results).
2. First command on the new machine: build the sibling `vkenum.c`
   (`gcc -o vkenum vkenum.c -lvulkan`) and confirm run 2 reports a device
   with `vendor 0x1002` before anything else.
3. Then proceed task 1 → task 2 → task 3 in the runbook; file the results
   as the next PROGRESS increment (this validation closes the deferred
   "RADV/ACO decision" noted throughout the log).

No proof/code changes in this note — TensorLean tree untouched.

## RADV/ACO validation — EXECUTED on an AMD GPU host (all three tasks closed)

The deferred "RADV/ACO decision" is resolved: the validation ran end-to-end
on 2026-12-20 on a machine with an AMD GPU (Radeon 780M / RADV PHOENIX,
`1002:1900`, `amdgpu`, Mesa 25.2.8). Evidence lives in
`spirv/radv-validation/` (runbook status flipped to EXECUTED with a full
results section; new `logs/`).

- **Task 1 — CTS compute baseline: PASS.** `deqp-vk -n 'dEQP-VK.compute.*'`
  (69,638 cases, RADV ICD pinned): **Failed 0**, Passed 16,589, Not supported
  53,049 (dominated by cooperative-matrix NV/maintenance1 features this iGPU
  lacks — independent confirmation of finding 1 below).
  `spirv/radv-validation/logs/cts-compute-radv-aco.log`.
- **Task 2 Route A — ggml CPU-reference oracle: PASS.**
  `test-backend-ops test -o FLASH_ATTN_EXT -b Vulkan0` (ggml `1b7fc2e`,
  `-DGGML_VULKAN=ON`): **6,188 OK / 0 Fail / EXIT=0** — masks, sinks, GQA,
  quant K/V, split-KV and permutes all agree with the CPU reference on
  RADV+ACO. `logs/route-a-test-backend-ops.log`.
- **Task 2 Route B — standalone harness: 3 PASS / 0 fail / 2 recorded skips.**
  New `spirv/radv-validation/fa_spv_harness.c` loads each of the five
  `producer/spv/fa_*.spv` directly (no ggml). Dispatch contract extracted
  from `ggml-vulkan.cpp`: local size `(WG,1,1)` (the shader's `local_size_y/z`
  are literal 1), dispatch `(ceil(N/Br), heads, batch)`, 128-byte
  `vk_flash_attn_push_constants`, spec ids 0–15, bindings 0–6; subgroup size
  forced to 64 via the core `VkPipelineShaderStageRequiredSubgroupSize`
  struct (VUID-06532: the EXT feature struct must not be chained with
  Vulkan13Features — subgroup size control is core 1.3). Results vs a
  double-precision CPU reference: `fa_scalar_fp32` max abs **4.47e-08**,
  `fa_scalar_f16` **2.93e-04**, `fa_mmq_int8` (Q8_0 K + F16 V — the layout
  assumption now validated end-to-end) **4.00e-04**. `logs/route-b-harness-aco.log`.
- **ACO/LLVM differential: run and passing.** `RADV_DEBUG=llvm` works on this
  build (device then reports `PHOENIX (LLVM 20.1.2)`); Route B re-run under
  the LLVM backend agrees: 2.98e-08 / 2.54e-04 / 4.89e-04.
  `logs/route-b-harness-llvm.log`.
- **Findings (honest):**
  1. `fa_dot2_f16.spv` requires `SPV_VALVE_mixed_float_dot_product`
     (capability 6912) and `fa_cm2_f16.spv` requires the
     `SPV_NV_cooperative_matrix2` / `SPV_NV_cooperative_matrix_decode_vector`
     / `SPV_NV_tensor_addressing` family — none exposed by Mesa RADV 25.2.8,
     so both report `EXT_SKIP`. Driver-extension gap, **not** a model or proof
     gap (CTS agrees: 38,502 of the 53,049 not-supported compute cases are
     `VK_NV_cooperative_matrix2`).
  2. **Driver bug:** `vkCreateComputePipelines` on `fa_dot2_f16.spv`
     **segfaults `libvulkan_radeon.so`** (Mesa 25.2.8) instead of returning
     `VK_ERROR_EXTENSION_NOT_PRESENT`/invalid-shader — reproduced with and
     without `VK_LAYER_KHRONOS_validation`. The harness therefore pre-flights
     module `OpExtension` strings against the device extension list and
     reports `EXT_SKIP` rather than crashing.
  3. Model-side window-agreement discharge for the full ggml binaries remains
     open (unchanged): Route A's CPU oracle covers the full kernels, the Lean
     correspondence stays slice-level (`decodeLinked_fa_correspondence`).
     Route B does validate the mmQ Q8_0 block layout and the
     push-constant/dispatch contract end-to-end.
- **Corrections to the runbook procedure** (recorded inline there): pin
  `VK_ICD_FILENAMES` on multi-ICD hosts; run `deqp-vk` from
  `vk-gl-cts/external/vulkancts/data` (this CTS revision vendors the Vulkan
  CTS in-tree — there is no `external/deqp` submodule); `grep '^Fail'` matches
  nothing because results print indented — use the totals line or
  `^  Fail \(Fail\)`.
- **Protocol:** researchagent commit (this) → push main. No TensorLean change
  (no proof/code touched).

## Vulkan path validation — NVIDIA + Intel, and a verified ggml/ANV bug

Executed the deferred validation in the runbook's order (CTS baseline → FA
kernel runs → recording) on both Vulkan devices present on this host, per the
user's redirect from RADV/ACO to the available hardware. Reports:
`spirv/Vulkan-flash-nvidia.md`, `spirv/vulkan-flash-intel.md`; tooling in
`spirv/validation/` (`fa_spv_harness.c`, `cts-run-loop.sh`,
`repro-fa-hsk512.sh`).

- **Task1 — CTS compute baseline.** Intel: **complete,0 failures** —69,638
  `dEQP-VK.compute.*` tests (4,624 pass /65,014 not-supported on Gen9.5), no
  exclusions, including the tests that crash the runner on NVIDIA. NVIDIA:
  **complete,0 failures** —**30,030 pass /0 fail /39,603 not-supported** of
  the69,638 (5 cases excluded because the NVIDIA driver **segfaults the
  deqp-vk runner itself**;11 distinct runner-crashers across all attempts,
  context-dependent — all run fine on the Intel ICD; auto-excluded by
  `cts-chunked.sh`, which partitions the case list once and never re-runs a
  completed chunk — the earlier restart-loop wasted9 rounds re-running the
  full suite after each new crasher).
- **Task2 — FA kernels.**
  - Route A (`test-backend-ops -o FLASH_ATTN_EXT`): NVIDIA **6355/6355**;
    Intel **6352/6355** — the3 failures are the verified bug below.
  - Route B (the project's five `.spv` dispatched directly by
    `fa_spv_harness.c`, mirroring ggml's spec/push/binding/dispatch
    conventions): scalar fp32 **PASS** on both (8.3e-7 /7.2e-7), scalar f16
    **PASS** (3.4e-3 /4.1e-3), mmq Q8_0 **PASS** (0.108 /0.060); dot2 and cm2
    **cannot run** — missing `VK_VALVE_shader_mixed_float_dot_product` /
    `VK_NV_tensor_addressing` — and the NVIDIA driver **crashes
    (SIGSEGV/SIGFPE) inside `vkCreateComputePipelines`** where Intel returns
    a clean `VkResult` (same driver-robustness bug the RADV increment found
    in `libvulkan_radeon.so`).
- **BUG VERIFIED (new): ggml FA shader out-of-bounds write at
  `hsk=hsv=512, nh=6` on Intel/ANV.** Root case
  `nr23=[4,1],kv=1024,nb=1024` fails deterministically with
  `sentinel mismatch` (the shader writes outside the destination tensor —
  ggml's sentinels are adjacent canary tensors). The `CPU=nan` failures are a
  **cascade**: with a fixed RNG seed (upstream reseeds per run) the
  `nr23=[8,1],nb=75` case passes alone but fails after an OOB case corrupts
  the pooled buffer. **Attribution — Intel-driver-specific, triangulated
  across three drivers:** with identical inputs *and* Intel's exact FA spec
  forced onto NVIDIA (`SubGroupSize=0`, `Br=8`; `get_subgroup_size` =0 for
  both vendors → identical pipeline flags), the same shader passes **4/4 on
  NVIDIA while Intel fails1/4**; and the RADV increment's Route A shows the
  same four `hsk=512,nh=6` configs **OK on RADV/ACO** (6,188/6,188,
  ggml `1b7fc2e`). No shader-logic error reproduces on any second driver
  under matched conditions. Scope: `hsk=512` only (137/140 other hsk512
  cases pass on Intel); the project's `.spv` (`HSK=64`) unaffected.
  Reproducer: `spirv/validation/repro-fa-hsk512.sh`.
- **Evidence**: full container build EXIT=0; `grep sorry|TODO|FIXME` →0 on
  the Spirv tree (no Lean changes in this increment — no census needed);
  raw logs on this host under `/home/emchan/vulkan-nvidia-validation/`.
- **Protocol**: researchagent commit (this) → push main. No TensorLean change.
## SPIR-V port: reconstructed build, first concrete theorems on the real kernel, sweep bugs (2026-12-20)

The `spirv-port-attempt` branch exists only as the vendored copy in
`tensorverify/spirv/lean/` (never pushed — the public TensorLean repo has no
Spirv tree). This increment reconstructs a buildable checkout, lands the
first proved statements about the *real* `fa_scalar_fp32.spv`, and records
two interface bugs found by the Route B config sweep.

- **Reconstruction (buildable from public sources):** TensorLean `main`
  (`6d255d5`) + the14 vendored files overlaid (12 `PtxSem/Spirv/*` plus
  `SymTerm`/`SymRegs`, which differ from main only by four `@[expose]`
  attributes — the overlay is near-clean). Toolchain `v4.34.1` (elan),
  mathlib olean cache (8,908 files; one network retry after an RPC
  failure). **Full build: `Build completed successfully (4037 jobs)`,
  exit 0** (`/home/opencode/build/spirv-port/03-final-build.log`). One
  lakefile addition: `[[lean_exe]] decodeCheck` (`supportInterpreter`).
- **`Op` deriving** (`lean/PtxSem/Spirv/Syntax.lean`): added
  `deriving Repr, DecidableEq` to the `Op` inductive — enables concrete
  instruction matching (`decide`, `repr`) that window-agreement work needs;
  compiles clean, no downstream breakage (recorded as a delta on the
  vendored copy).
- **Decode of the real binary** (new `PtxSem/Spirv/DecodeCheck.lean` +
  `DecodeCheckMain.lean`, generated `PtxSem/SpvWords.lean` = the22,510
  words of `producer/spv/fa_scalar_fp32.spv`, generator in
  `port-tools/gen_spv_words.py`): **`decodeLinked` accepts the real ggml
  kernel end-to-end → 10,152 instructions**, and dumps the decoded module.
  Interpreter `#eval` is not viable in this module system (cross-module IR
  errors: `unknown module prefix`, `IR of declaration … not available`,
  `Could not find native implementation`), so the check runs as a compiled
  `lean_exe` (`.lake/build/bin/decodeCheck`,0.5 s; report committed at
  `spirv/port-evidence/decode-check.log`).
- **New theorems** (`PtxSem/Spirv/Concrete.lean` + generated
  `PtxSem/MFAdecoded.lean` from the decode dump):
  1. `hdecFA : decodeLinked wsFA = .ok mFA_ok` — the decoder consumes the
     real binary and yields the recorded concrete module;
  2. `cfResolved_fa_scalar_fp32 : Module.cfResolved mFA_ok` — bounded
     control-flow well-formedness (every branch *and* merge target resolves
     to a label position) **for the real kernel**, from
     `decodeLinked_cfResolved`;
  3. `noExactWindow_fa_scalar_fp32 : exactWindowExists = false` — no aligned
     window of the real module matches `faSlice` on `i ≤ 37`. The recorded
     window-agreement gap is now *proved* impossible in its literal form,
     not just observed: `hagree` must be generalized (renamed /
     shape-matched window). Raw material for that generalization is on disk:
     the decoded module (`PtxSem/MFAdecoded.lean`, `mfa_dump.txt`) and the
     per-position diff (`decode-check.log`).
- **Axioms** (`#print axioms`, in `03-final-build.log`): no `sorryAx`
  anywhere (`grep -rn "sorry\|admit" PtxSem/Spirv/` →0; the6 hits in
  `PtxSem/Symbolic` are comment text like "zero `sorryAx`"). The two
  theorems carry `native_decide` evaluation axioms, recorded in-file with
  justification: kernel `decide` was attempted first per the repo's axiom
  discipline and was **OOM-killed (SIGKILL, exit137) after32 minutes at
  >26 GB RSS** — `decodeLinked` over22,510 words grows the kernel term
  quadratically; the identical computation was independently executed by
  the compiled `decodeCheck` exe (two evaluators agree on the result).
- **Route B config sweep — two interface bugs found and fixed** (corrected
  facts now in `radv-validation/runbook.md`): (1) `Flags` (spec id10) bit2
  `LOGIT_SOFTCAP` was not set by the harness, silently skipping the
  shader's tanh (`cap_alibi` config:224/2048 off by up to1.3e-3);
  (2) ggml pushes **`scale / logit_softcap`** when a softcap is active
  (`ggml-vulkan.cpp:10262`) because the shader computes `cap*tanh(Sf)` with
  no division — pushing raw scale produced0.9-level output errors. After
  the fixes: **8 configs ×3 variants =24/24 PASS on ACO and24/24 PASS
  under `RADV_DEBUG=llvm`** (`radv-validation/logs/route-b-sweep.log`,
  `route-b-sweep-llvm.log`), covering base/unaligned(Clamp)/tiling(non-square
  HSK≠HSV)/causal-mask/sinks/softcap+ALiBi paths.
- **Recorded next step (gap, now sharper):** discharge a *generalized*
  window obligation for the FA region of `mFA_ok` (exact `hagree` is
  disproved by `noExactWindow_fa_scalar_fp32`); `DecodeCheck`'s search and
  `mfa_dump.txt` give the concrete instruction sequences to generalize over.
  Reconstruction lives at `/home/opencode/build/spirv-port/TensorLean`
  (local commits only, mirroring the "never pushed" convention).

**Protocol:** researchagent commit (this) → push main. No TensorLean public
change (the port remains local/vendored; TensorLean tree here is a
reconstruction, not the author's branch).

## Generalized window theorem for the real FA region — and the decoder bug it found (2026-12-20)

Continues "reconstructed build, first concrete theorems…" above: the core
shortest-path obligation — window-agreement discharge for the real
`fa_scalar_fp32.spv` — in its **generalized (renamed/shape-matched) form**.

- **New file `lean/PtxSem/Spirv/ConcreteWindow.lean`** (vendored copy +
  the reconstruction at `/home/opencode/build/spirv-port/TensorLean`):
  - `faRegionWindow` — the FA region of the real kernel: `mFA_ok[9005..9019]`,
    15 straight-line instructions (enclosing block `8995..9019` has no
    label/branch): load operands → `fbin.sub` → `extInst Exp(27)` → store →
    reload → load `v` → `fbin.mul` → accessChain → store — ggml's
    softmax-rescale, the renamed counterpart of `faSlice`'s
    `sub → Exp → mul → store` tail with ggml's inlined address chains.
  - `faRegion_hagree : ∀ i ≤ 14, mFA_ok[9005+i]? = faRegionWindow[i]?` —
    **proved by `decide`, no axioms**.
  - `faRegion_exec` — the generalized `faWindow_exec`: window agreement +
    entry-state hypotheses (declarations, pointer registers, operands —
    summarizing the prefix) + the model's `floatBin`/`glslApp` evaluation
    facts ⇒ executing the 15 instructions stores `exp(x−y)·v` into the
    output cell `function (1508+n)`; proved by the same
    `runTo/step/exec` simp method (and `maxSteps` config) as `faWindow_*`.
  - `faRegion_exec_mFA_ok` — instantiated on the real module.
  - **Axioms (`#print axioms`, in the build log): `faRegion_hagree` — none;
    `faRegion_exec` / `faRegion_exec_mFA_ok` — exactly `[propext,
    Classical.choice, Quot.sound]`**, the repo's standard set (kernel
    `simp`; unlike `hdecFA`'s recorded `native_decide` axiom).
- **BUG FOUND AND FIXED — `Decode.lean` `OpExtInst` field swap.** The
  first proof attempt stalled at the window's `extInst` step: the decoder
  built `.extInst ty r set arg inst` (`Decode.lean:595`) while `exec`
  (and `FASlice`, which writes `.extInst 1 60 0 27 59`) read
  `.extInst ty r set inst arg` — so every **decoded** extInst carried the
  instruction number in the argument slot (`inst = 2986 ∉ {1,4,21,27}`),
  `exec` returned `.wrong`, and any decoded-module run silently died at
  its first `Exp`. The decoder validated `inst` *before* the swap, which
  is why the original "decode accepts all five modules" harness never
  caught it — only **executing** a decoded module does. Fixed to
  `.extInst ty r set inst arg`; sibling constructors (`.fext2`, `.iumin`,
  `.fclamp`, `.ffma`) audited against `exec` — they match. Consequences
  cascade and were all redone: regenerated `MFAdecoded.lean`, re-discharged
  `hdecFA` / `cfResolved_fa_scalar_fp32` / `noExactWindow_fa_scalar_fp32`
  (all still hold), re-proved the window theorem. Evidence:
  `port-evidence/decode-check.log`.
- **One entry-state separation hypothesis** (`hsep : ¬(1508+n.toNat = 2981)`):
  the private-array range and the temp-pointer variable share the model's
  `.function` storage class, so for arbitrary `n` the model's memory cannot
  rule out a collision; the prefix's allocation guarantees it. Recorded as
  part of the (still open) prefix discharge.
- **Honest remainder (unchanged, now precisely scoped):** (a) the
  entry-state hypotheses (`hpc`…`hmv`, `hsep`) = the prefix discharge —
  run `mFA_ok` from `initial` to `9005` and derive them; (b) the float
  facts `hsub`/`hexp`/`hmul` stay hypotheses exactly as in `faWindow_*`
  (the recorded `floatBin`/`glslApp` reduction gap); (c) the trust
  statement for RADV/ACO lowering (`SPIRV_PORT.md` §6 Q9).
- Full build after the fix: **`Build completed successfully (4038 jobs)`,
  exit 0** (`/home/opencode/build/spirv-port/04-post-fix-build.log`), with
  the axiom output quoted above; `grep sorry|admit` over
  `PtxSem/Spirv/*.lean` → 0.

**Protocol:** researchagent commit (this) → push main; the TensorLean
reconstruction holds the same file set (local only, per convention).

## Concrete FA-region instance (float facts discharged) + RADV/ACO trust statement (2026-12-20)

Two remaining parts of the shortest-path record closed:

- **Concrete instantiation of the window theorem** (`lean/PtxSem/Spirv/
  ConcreteWindow.lean`, appended):
  - `entryC : Config` — the entry state at pc 9005 (three declarations,
    five pointer registers from the `variable` rule, four operand cells:
    x = 1.0f32 `0x3F800000`, index n = 0 (w = 32), y = 2.0f32, v = 2.0f32);
    every entry hypothesis about it closes by `rfl`/`decide`.
  - `hsub0` / `hexp0` / `hmul0` — **the `floatBin`/`glslApp` facts are now
    discharged by computation** (`native_decide` over the model's own float
    semantics), with the values independently printed by the `decodeCheck`
    exe: sv = 3212836864 (= `0xBF800000`, bits of −1.0), ev = 1052531378
    (`exp(−1)` through the model's 64-term Taylor), mv = 1060919986.
    Kernel `decide` remains infeasible for these (the recorded float-reduction
    gap), so the three `native_decide` evaluation axioms are recorded —
    same treatment as `hdecFA`.
  - **`faRegion_concrete : (runTo mFA_ok 15 entryC).mem .function
    (1508 + (0:Int).toNat) = some (.float (1060919986 % 2^32) 32)`** —
    executing the real kernel's FA region from concrete inputs stores
    `exp(1.0 − 2.0) · 2.0` through the model's semantics. Axioms (build
    log): `[propext, Classical.choice, Quot.sound]` + the three recorded
    `native_decide` evaluation axioms; `faRegion_hagree` still axiom-free,
    `faRegion_exec`/`faRegion_exec_mFA_ok` still exactly the standard set.
- **RADV/ACO trust statement written** — `spirv/SPIRV_PORT.md` §6 Q9
  now carries **"Resolved 2026-12-20: explicit trusted assumption, scoped
  and evidenced"**: what is proved ends at the model's `exec` semantics;
  hardware claims add the driver-trust assumption; evidence = CTS
  0/69638 Fail + Route A 6,188 OK + Route B 24/24 ACO and 24/24 LLVM on
  the same five artifacts; scope = Mesa 25.2.8 + ACO on gfx1103 only,
  re-discharge required after any driver/backend/GPU change (other
  vendors referenced to the parallel record, commit `b103e56`); not
  claimed = ACO translation validation (upgrade path named); the RADV
  segfault-on-unknown-extension finding is cited as the concrete reason
  the harness pre-flights `OpExtension`s at this boundary.
- **Still open (unchanged):** the prefix discharge — deriving the
  entry-state hypotheses (`hpc`…`hmv`, `hsep`) by running `mFA_ok` from
  `initial` to 9005.

**Protocol:** researchagent commit (this) → push main.

## Prefix discharge: three more decoder/model bugs fixed; the `exec` boundary precisely established (2026-12-21)

Continues "Concrete FA-region instance…". The directed step was to prove the
prefix lemma (`runTo mFA_ok K init` reaches pc at the window with
`hpc`…`hsep`). Executing the real module exposed **three more bugs (all
fixed, cascade re-proved)** and a **precise impossibility result** for the
`exec`-level prefix.

- **Bug — spec constants skipped → dangling ids (fixed).** `declOpcodes`
  classified `44/50/51/52` (`OpConstantComposite`, `OpSpecConstant`,
  `OpSpecConstantComposite`, `OpSpecConstantOp`) as declarative and dropped
  them, so execution faulted at the first read of a specialization default
  (pc 468: *"operand is not an integer"* on id 301 = `OpSpecConstant`).
  Raw bytes settled the real opcode numbers (an initial mapping had
  51/52 swapped): **51 = `OpSpecConstantComposite`, 52 = `OpSpecConstantOp`**.
  Fixed in `decodeOpTy`: `43|50` → constant (same operand shape),
  `44|51` → `OpCompositeConstruct`, `52` → embedded-opcode dispatch; plus
  `collectConstants` now collects `50` (which also fixes `OpTypeArray`
  lengths declared from spec constants).
- **Bug — `SpvTy.fits` had no `.bool` case (fixed).** The model represents
  bools as `Val.int` (`icmp`, `logicalNot`, `allAny` all store ints), but
  `fits` returned `false` for `.bool` against everything — any bool
  round-trip through memory faulted (pc 813: *"the stored value is not of
  the result type"*). Fixed: `| .bool, .int _ _ => true`.
- **Multi-index `OpAccessChain` (282 in the module) — decode-time lowering
  added.** `exec` models one index (`base + i`); chains like
  `[const0, idx]` into `struct{array(vec4)}` faulted at pc 833. New
  `transformPass` branch: stride walk over the *raw* type declarations
  (cell sizes: scalar/vector/matrix = 1 cell — the model's `load` reads one
  cell; array = len × elem; struct = Σ fields; dynamic struct indices and
  vector-component steps are unrepresentable → pass through for `exec` to
  report), fresh-id emission of stride constants + `OpIMul`/`OpIAdd` at
  **int32** (the `ibin` rule requires operand widths equal to the result
  width), and a final single-index chain. Module: 10,279 → **11,080
  instructions**. Probe also gained vector/bool default fills.
- **Cascade kept green.** `MFAdecoded.lean` regenerated; the window moved
  **9005 → 9933** (window instructions themselves unchanged — verified by
  dump); `ConcreteWindow.lean` indices shifted; `hdecFA`,
  `cfResolved_fa_scalar_fp32`, `noExactWindow_fa_scalar_fp32`,
  `faRegion_hagree` (axiom-free), `faRegion_exec`/`_mFA_ok` (exactly
  `[propext, Classical.choice, Quot.sound]`) and `faRegion_concrete`
  (+ the three recorded native axioms) all re-discharged. **Full build:
  `Build completed successfully (4038 jobs)`, exit 0.**
- **Prefix discharge — precise result: impossible under `exec` for this
  artifact** (evidence `spirv/port-evidence/prefix-probe.log`,
  `init_fills.txt`). From `initInputs` (29 push constants + auto-filled
  cells, `probeAuto` walk), the deterministic run reaches **pc 9803 and
  dies at `groupShuffleXor`** — `exec` deliberately `.wrong`s on subgroup
  collectives ("executed by the workgroup model"; `FASlice` was scoped
  *"no loops and no subgroup reductions"*). The diversion guard is
  constant-true for the shipped binary: cell 2881 is stored with the baked
  spec default **D_split = 16** (instruction [9790]; constant16 at [146])
  and tested `16 < 32` (constant 32 at [220]) — no input choice can skip
  the reduction. All five `sub→Exp` sites (6518, 8184, **9937** (our
  window, block 9923–9947), 10760, 10794) lie behind collectives on every
  path, so **no FA-exp window is `exec`-reachable from `initial`**.
- **Corrected remaining work (supersedes "run to 9005"):** the entry-state
  discharge must be carried through **`Workgroup.lean`'s multi-invocation
  semantics** for the collective segment (or an `exec`-level abstraction
  that treats `group*` steps as hypotheses); the input side is ready
  (`pushFills` + `probeAuto` + recorded fill table). The window theorems
  are unaffected — the entry state remains a hypothesis, exactly as
  `faWindow_*` does. Also noted: `transformPass`'s fresh-id supply starts
  at `bound` (as the pre-existing switch/shuffle expansions do); value ids
  and label ids are separate namespaces in the model, so overlap is
  harmless.

**Protocol:** researchagent commit (this) → push main.

## Upstream repro cases for the five validation bugs

Self-contained test case per reportable bug in
`spirv/validation/upstream-repro/` (each: `run.sh` + expected output +
ready-to-paste filing text; all verified on this host 2026-12-20):

- **01-anv-fa-oob** (bugs 1+5, ggml + Mesa): end-to-end `./run.sh all` →
  Intel **1/4** (root-case `sentinel mismatch sent_0..4` +2 cascade `CPU=nan`),
  root case alone **0/1**, NVIDIA **4/4 OK**, sources reverted pristine;
  also records the Intel-only `device lost on Vulkan0` (0 occurrences in any
  NVIDIA run).
- **02-nvidia-pipeline-crash** (bug 2, NVIDIA): single C file + the two
  `.spv` → NVIDIA **SIGSEGV** (dot2) + **SIGFPE** (cm2) inside
  `vkCreateComputePipelines`, Intel clean `VkResult` both.
- **03-cts-runner-crash** (bug 3, NVIDIA): the11 `deqp-vk` crasher cases
  standalone → NVIDIA **7/11 exit 139**, Intel **11/11 OK** (0 crashes).
- **04-descriptor-pool** (bug 4, NVIDIA): set needing7 descriptors from a
  pool holding1 → NVIDIA **`VK_SUCCESS`** (bug), Intel
  **`VK_ERROR_OUT_OF_POOL_MEMORY`** (correct).
- Fixes shipped with it: `repro-fa-hsk512.sh` `return0`/`exit2` typos and
  expected-FAIL `pipefail` abort (both found by running the suite).

**Protocol**: researchagent commit (this) → push main. No TensorLean change.
## Model hardened against ggml's full shader matrix; a GPU hang found in the wild (2026-12-21)

Directive: *fix the bugs in our own model to find bugs in actual shipping
code/hardware.* Both halves done.

**Shipping corpus.** ggml ships SPIR-V only via runtime shaderc, so the
corpus was rebuilt with ggml's own recipe: all **1,791 variants** parsed
from the generated `ggml-vulkan-shader-variants.cpp` and compiled with the
pinned glslang **16.7.0** (now installed at
`producer/toolchain/`, making `fetch_and_build.sh` reproducible) —
**1,791/1,791 compile, zero failures** (script:
`port-tools/shader_corpus_build.py`; deviations from ggml: no spirv-opt
`-O`, GLSL-include extension injected — same documented deviations as the
FA recipe). Decoder run: new `corpusCheck` exe
(`lean/PtxSem/Spirv/CorpusCheck.lean`, lakefile `[[lean_exe]]` addition).

**Five more model bugs found and fixed** (cascade built clean):
1. `OpTypeMatrix` (24) unmapped — `Op.typeMatrix` ctor/exec existed but
   decode never emitted it (**497 files** blocked at the first matrix
   type; `mul_mm`/`conv2d` families).
2. `OpCopyLogical` (400) unmapped — same operands as `OpCopyObject`
   (38 files).
3. **`OpSRem`/`OpSMod` mis-mapped**: decode sent opcode138 (`OpSRem`) to
   `IOp.smod`, whose body was `Int.tmod` (SRem semantics — right behavior,
   wrong name) while `OpSMod` (139, sign-of-divisor) was **unmapped**
   (argsort failed). Fixed properly: new `IOp.srem := tmod` (SRem),
   `IOp.smod` redefined to `Int.%` (SMod), decode `138→srem,139→smod`;
   ripples (`intBin`, `SymExpr.ofIBin`, `IOp.symSupported`, Bridge
   `IOp.toIBin`) updated — `imod trunc` flag already distinguished the two
   (`trunc=true`↔SRem, `false`↔SMod), so symbolic semantics stayed
   consistent. The `hop`-disjunction lemma statements were deliberately
   left untouched (adding a disjunct would break their case-split proofs;
   `srem` coverage there is recorded follow-up).
4. `OpGroupNonUniformFAdd/FMax` rejected the **non-clustered (5-operand)**
   form (128+5 files): the workgroup model reads `cluster` only for
   `ClusteredReduce` (gop=3), which always carries operand six — the
   5-operand form now decodes with an inert `cluster :=0`.
5. (Earlier this arc: spec-constant skip, `fits` bool, multi-index
   lowering — see previous entries.)

**Result:** decode acceptance **374 → 638 of 1,791**; the remaining1,153
are characterized subset boundaries with named causes: `151`
`OpUMulExtended` (two-result — no single-result ctor,448 files), `200`
`OpNot` (unary — no ctor,162), `203` `OpBitFieldUExtract` (140), `4452`
`OpSUDot` (90), `4457` `OpCooperativeMatrixLoadKHR` (Phase-3,82), `205`
`OpBitCount`, `333` `OpGroupNonUniformElect`, `148` `OpDot`, `157`
`OpIsInf`, `109` `OpConvertFToU`, `120` `OpConvertUToPtr`, … plus143
files on GLSL.std.450 instructions outside {Round,FAbs,Tanh,Exp}
(`Floor`, `UMax`, `InverseSqrt`, `SMin`, `Log`, `PackHalf2x16`, `SMax`,
`SClamp`, `Sin`, `FindILsb`, `UClamp`, `FMin`, `Sqrt`).

**spirv-val cross-check (Khronos reference vs our decoder), all1,791:**
521 both-accept ·932 val-OK/ours-fail (our subset) ·117 ours-OK/val-fail
·221 both-fail — **every** val-failure is `Invalid capability operand`
(6912/5447/5116/4212/4229 = VALVE/NV/newer extensions unknown to
spirv-val `2025.1-rc1`), i.e. **no structural violations in ggml's
shipping SPIR-V** where checked, and our acceptance of those capabilities
is correct.

**Full build after the semantics changes: `Build completed successfully
(4039 jobs)`, exit 0, `grep sorry` → 0** (axioms unchanged: standard set
+ the recorded `native_decide` evaluations).

**Bug found in shipping hardware/software — GPU hang** (BUGS.md #6):
ggml `CONV_3D` wedges the GPU intermittently — amdgpu ring timeout →
hard recovery/reset — **4/8 isolated runs hang at random test positions
and on both RADV backends (ACO3/5, `RADV_DEBUG=llvm`1/3)**, different
compute rings each time → backend-independent (RADV-common/amdgpu/HW
race), not test-specific, not thermal (59 °C), not CPU contention. FA
paths stayed green throughout (Route A/B, CTS0/69,638). Evidence:
`port-evidence/loop-*.log`, `llvm-loop-*.log`, `repro-conv3d*.log`,
`opsuite-vulkan.log`, `hang-dmesg.log`; full suite died at4,708 OK /0
Fail with the same signature.

**Protocol:** researchagent commit (this) → push main.
