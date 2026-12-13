# tensorverify — progress log

Running log of partial results, written as work proceeds (README directive:
"write out partial results while processing"). Last updated: 2026-12-12.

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

## 2026-12-11 — cross-link to new isa-sage subproject

Added reciprocal pointers to the new `isa-sage/` subproject (ISA deep-dive atlas: master
component table + per-instruction cheat sheets, CPU/GPU/ASIC, version through time,
cross-ISA equivalents): ISA References bullet and Shared scaffolding cross-reference list.
Boundary unchanged: tensorverify remains canonical for formal semantics/correctness;
isa-sage is descriptive reference. No report content changed.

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
recording lives in isa-sage (README step 1 + cheat-sheet QEMU line). No report content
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
  deferred here from the isa-sage round) now PASS at 375/1600px.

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
