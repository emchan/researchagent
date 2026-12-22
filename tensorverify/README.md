# tensorverify

> **Stack level — SW:** researchagent uses agents to research how agents work, from agent to LLM to SW to HW to silicon, making cross-layer insights along the way. This subproject studies the **SW** layer: formal verification of AI/tensor programs Level map: [Academy Ch. 0 — Anatomy of an agent viewed from each level](../academy/README.md).

> **Academy foundation:** New to the basics? Start with the [`academy`](../academy/README.md) subproject — Ch. 3 (numbers/floating point) and Ch. 6 (kernels) explain what the verified operations mean.


Survey of state-of-the-art work on **formal verification of tensor kernels**, and
an assessment of how those methods translate to other hardware targets.

## Goal

Understand the state of the art in formal verification of tensor kernels, with
particular attention to two questions:

1. **Cross-hardware applicability.** How can the formal methods be applied to
   other hardware that mimics the same instruction set?
2. **PTX vs. SASS.** How correct is it to verify at the PTX layer when PTX is
   subsequently converted to SASS? Is anything missing when the abstraction is
   too high at the PTX layer and SASS behaves differently on other kinds of
   hardware?


## SPIR-V / Vulkan compute (scoping)

SPIR-V is a relevant portable kernel ISA for Vulkan compute (analogous to PTX as an IR-level verification target). See `notes/spirv-vulkan-formal-verification.md` for formal-verification scope and trust boundaries, and `../isagent/sources/10-spirv.md` for the ISA/IR cheat sheet. Plain-language companion to the port: [`SPIR-V-port-summary.html`](SPIR-V-port-summary.html) (published at `<PUBLISHED_ROOT>/tensorverify/SPIR-V-port-summary.html`); the published main [`index.html`](index.html) links to it from the "SPIR-V port mirror" section.
## Procedure

1. **Literature review.** Study the Tensorlean paper
   (<https://arxiv.org/html/2612.05654v1>) and any follow-up papers noted in
   Google Scholar or other sources.
2. **Hardware applicability.** Analyze the applicability of the formal methods
   to other hardware mimicking the instruction set.
3. **PTX vs. SASS.** Evaluate how correct it is to verify at the PTX layer,
   which is in turn converted to SASS; identify what is missing if the
   abstraction is too high at the PTX layer and SASS acts differently on other
   kinds of hardware.
4. **Related work.** Study the following links, grouped by theme:
   - **GPU kernel verification (PTX/SASS)**
     - **TxVerify** — Lean 4 verification of compiled production GPU kernels at the PTX level — <https://github.com/mlc-ai/tx-verify>
     - **Provably Safe and Fast GPU Kernels in Rust** — Nihal Pasham — <https://nihalpasham.github.io/posts/provably-safe-gpu-kernels/>
     - **Sentryward** — automatic formal verification for warp-specialized GPU kernels — <https://github.com/gpu-verifier/sentryward>
     - **TensorLean** — formal verification framework for NVIDIA GPU kernels at the PTX level — <https://github.com/TensorLean/TensorLean>
     - **TensorLean: Formal Verification of Production GPU Kernels** — <https://arxiv.org/abs/2612.05654>
     - **TensorLean.proof** — exported Lean 4 proofs for production GPU kernels — <https://github.com/TensorLean/TensorLean.proof>
     - **MojoProof** — machine-checked proofs for compiled Mojo GPU kernels, in Lean — <https://github.com/Robertboy18/MojoProof>
     - **lean_kernel_verify** — Lean 4 formal verification for GPU kernels (Meta) — <https://github.com/facebookresearch/lean_kernel_verify>
     - **AgentKernelArena** — canonical project coverage in [applications](../applications/README.md); paper — <https://arxiv.org/abs/2605.16819v1>
   - **Hardware, RTL, and ISA verification**
     - **LeanHardware: Bringing Formal Assurance to Vibe Hardware Development from Intent to RTL via Lean 4** — <https://arxiv.org/abs/2612.05355>
     - **CircuitProver: Agentic Lean 4 Theorem Proving with Reusable Circuit Proof Library for Hardware Verification** — <https://arxiv.org/abs/2607.27259>
     - **VerilLean** — a Lean-embedded framework to verify Verilog modules — <https://github.com/verilog-proof/VerilLean>
     - **Sparkle** — a type-safe, formally verifiable HDL compiler in Lean 4 — <https://github.com/Verilean/sparkle>
     - **RTL2µSPEC: Memory Consistency Model Verification** — synthesizing µSPEC models from SystemVerilog RTL — <https://fava.stanford.edu/05-rtl2uspec.pdf>
     - **riscv-formal** — RISC-V formal verification framework — <https://github.com/SymbioticEDA/riscv-formal>
     - **Surelog** — SystemVerilog pre-processor, parser, elaborator, and UHDM compiler — <https://github.com/chipsalliance/Surelog>
     - **svlint** — SystemVerilog linter — <https://github.com/dalance/svlint>
     - **ROHD Verification Framework (rohd-vf)** — hardware verification and testbench framework — <https://github.com/intel/rohd-vf>
     - **Clafer-to-Alloy compiler in Lean 4** — with machine-checked preservation proofs — <https://github.com/kbak/clafer-compiler-lean>
     - **lean4-alloy** — write C shims from within Lean code — <https://github.com/tydeu/lean4-alloy>
   - **Compiler, assembly, and program verification**
     - **NoCompiler (Not Only Compiler)** — typed assembly framework for machine-code generation, optimization, and formal verification in Lean 4 — <https://github.com/h5i-dev/NoCompiler>
     - **Nagini** — static verifier for Python 3 based on Viper — <https://github.com/marcoeilers/nagini>
     - **Kani Rust Verifier** — <https://model-checking.github.io/kani/>
     - **Velvet** — an auto-active program verifier in Lean — <https://github.com/verse-lab/velvet>
     - **Aristo** — SDK for verifiable intent — <https://github.com/aretta-ai/aristo>
     - **kern** — zero-trust L0–L5 verification gateway in Zig with Z3 and Lean 4 — <https://github.com/newmathphys/kern>
   - **Specification languages and formal methods (TLA+, etc.)**
     - **Leslie: TLA in Lean 4** — a shallow embedding of TLA in Lean 4 — <https://github.com/rupakm/leslie>
     - **TLA+** — Wikipedia — <https://en.wikipedia.org/wiki/TLA%2B>
     - **TLA+ to Lean 4 Rosetta Stone** — indicogni — <https://indicogni.com/learn/prove-it/26-state-machines/05-spec-first-with-an-agent/>
     - **Hydro Lean, TLA+ and Veil** — Hydro — <https://hydro.run/docs/hydro-lean/using/comparison/>
     - **The internet discovers TLA+. Now what?** — Reasonable — <https://reasonable.io/blog/tla-tutorial/>
     - **Fizzbee** — formal methods language for distributed systems, microservices, and cloud applications — <https://github.com/fizzbee-io/fizzbee>
     - **Veil** — <https://veil.dev/>
     - **A Reference of Formal Verification Tools** — Quint — <https://quint.sh/guides/formal-verification-tools>
     - **Learning Formal Verification** — theorem proving with Lean and specifying systems with TLA+ — <https://github.com/unbalancedparentheses/learning_formal_verification>
   - **LLM autoformalization, benchmarks, and theorem proving**
     - **Process-Driven Autoformalization in Lean 4** — <https://arxiv.org/html/2406.01940v1>
     - **Construction–Verification: A Benchmark for Formalizing Applied Mathematics in Lean 4** — <https://arxiv.org/html/2602.01291v1>
     - **How Powerful Are LLMs in Generating Formal Program Specifications?** — <https://arxiv.org/html/2608.13077v2>
     - **VeriSoftBench: Repository-Scale Formal Verification Benchmarks for Lean** — <https://arxiv.org/html/2602.18307v1>
     - **Lean4Code** — Lean 4 code editor — <https://github.com/lean-dojo/lean4code>
     - **LeanDojo: AI-Assisted Theorem Proving in Lean** — <https://leandojo.org/leandojo.html>
     - **LeanDojo-v2** — end-to-end framework for AI-assisted Lean 4 theorem provers — <https://github.com/lean-dojo/LeanDojo-v2>
     - **Leanstral** — Mistral AI's open-source foundation for trustworthy vibe-coding — <https://mistral.ai/news/leanstral/>
     - **Anthropic formal-math** — machine-checked Lean 4 formalizations — <https://github.com/anthropics/formal-math>
     - **OpenAI Math** — mathematical manuscripts and Lean proof artifacts — <https://github.com/openai/math>
     - **LeanPDE: Partial Differential Equations, Rigorous Numerics and Singularity Formation in Lean** — LeanDojo (Caltech): BlowupZoo, PDEAtlas, SymLean; Leray–Hopf nonuniqueness formalization (arXiv:2612.04720) — <https://leandojo.org/leanpde.html>
   - **Background, tooling, and education**
     - **If it compiles, it is correct (almost): an introduction to Lean 4 for ZK systems and engineering** — LambdaClass — <https://blog.lambdaclass.com/if-it-compiles-it-is-correct-almost-an-introduction-to-lean-4-for-zk-systems-and-engineering-2/>
     - **Bend 2** — a fast language that blocks AI mistakes via proof — <https://github.com/bendlang/bend>
     - **Clara** — project management for software teams that work with coding agents — <https://github.com/sherwinvishesh/clara>
     - **Functional Programming in Lean** — the official Lean 4 book; "Getting to Know Lean" summary (source for the executive-summary Lean infographic) — <https://lean-lang.org/functional_programming_in_lean/Getting-to-Know-Lean/Summary/>
5. **Write the findings.** Write a descriptive summary of the main points and
   how they may apply to other hardware, in **`findings-MODELNAME.html`**, in **academic
   style**, with clear sections covering:
   - **what the instruction sets support**;
   - **the approach used to abstract the hardware capabilities**;
   - **the formal verification results**;
   - **where the methods may be applicable**, and **where they may not
     translate**.

   **Target hardware** includes:
   - AMD GPUs, including **MI300X** and **MI455X**;
   - **TPUs**;
   - **Trainium**;
   - **Intel GPUs**;
   - **Xeon CPUs using AMX**;
   - **Arm CPUs using SME**;
   - other **systolic array** implementations.

   **Focus areas** include:
   - data movement;
   - kernel fusion;
   - GEMM semantics;
   - coherence;
   - data exclusivity (another thread can access registers/memory);
   - other relevant aspects.
6. **References.** List out all references.
7. **ISA references.** Also refer to the instruction-set references in
   [ISA References](#isa-references) below.
8. **Reference/Paper summary.** Summarize each reference with title, authors, institution, link, 5 bullet point summary and top 3 images/figures of interest. Add a subsection header for each paper visible from the outline.
9. **Build the ISA database + per-platform ISA pages.** Create a SQLite database `isa.db` in
   this folder, spanning CPU, GPU, and NPU / AI-accelerator hardware, and generate one
   self-contained `isa-PLATFORM.html` per platform family from it (plus a master `isa.html`
   index: platform × ISA version × instruction count, linking every page). `isa.db` is the
   source of truth — HTML is generated (new `helpers/make_isa_html.py`), never hand-edited,
   following the `hwaccel` `findings.db` pattern. Machine-readable sources first: official
   NVIDIA PTX ISA 9.5 and AMD machine-readable ISA XML + `IsaDecoder` (see
   [ISA References](#isa-references)); instructionsets.com (CC0 dataset) and vendor PDFs as
   secondary / gap-filling sources. QEMU system targets
   (<https://www.qemu.org/docs/master/system/targets.html>) are the functional-emulation
   implementation references per platform (see `isagent`).

   **Schema (minimum).** Tables: `platforms` (slug, name, vendor, class = cpu / gpu / npu /
   ai-accelerator, notes); `isa_versions` (platform, ISA name, version, introduced /
   superseded, document title + revision + date, source URL, access date, license);
   `hardware_targets` (target name e.g. `gfx942` / `sm_90`, products / generations,
   wavefront / warp size); `instructions` (mnemonic, encoding / opcode bits, syntax,
   category, semantics / pseudocode, introduced / deprecated version, evidence status);
   `operands` (instruction, position, name, kind = register / immediate / memory /
   predicate / vector / tile, type, width, constraints, encoding field); `encoding_fields`
   (instruction, field name, bit range, values). Every row carries document + revision +
   URL + access date + license + evidence status (`official-pdf`,
   `machine-readable-xml`, `vendor-doc-only`, `secondary-index`, `inferred`, `not checked`,
   `no source available`, `proprietary — encoding not public`). Never invent an opcode,
   encoding field, operand constraint, or semantic claim; mark closed/proprietary ISAs
   honestly instead of filling gaps.

   **Platform coverage (minimum survey; record gaps, don't fabricate).** CPU: x86-64
   (incl. AMX, AVX-512 / AVX10), AArch64 (incl. SVE / SME), RISC-V (incl. vector). GPU:
   NVIDIA PTX + SASS, AMD GCN / RDNA 1–4 / CDNA 1–5, Intel Xe, Apple GPU (Metal), Qualcomm
   Adreno, Arm Mali, Imagination PowerVR, Moore Threads MUSA. NPU / accelerator: Qualcomm
   Hexagon, Arm Ethos-U, AMD XDNA / AIE, Intel NPU, Google TPU, AWS Trainium / Neuron,
   Huawei Ascend, Habana Gaudi, Tenstorrent, Apple Neural Engine, Rockchip RKNPU. Include a
   platform only to the depth its public or vendor documentation supports; list the rest
   in `isa.html` with status and what would change the assessment.

   **Per-platform page (`isa-PLATFORM.html`, PLATFORM = lowercase slug, e.g.
   `isa-nvidia-ptx.html`, `isa-amd-cdna.html`, `isa-intel-amx.html`).** Explain in detail:
   vendor / class / hardware generations + target names; ISA name + version(s) + source
   document revision/date; execution model (virtual vs native ISA, thread / warp /
   wavefront model); register file, state spaces, data types, memory hierarchy; a complete
   sortable / filterable / searchable instruction table (mnemonic, encoding, syntax,
   category, version) with per-instruction detail — operand table (position / name / kind /
   type / width / constraints / encoding bits), encoding fields, semantics pseudocode,
   predicate / flag / memory effects, tensor-matrix notes where relevant; control flow,
   synchronization, atomics, memory consistency; version-to-version changes; assembler /
   disassembler tools; per-section source evidence and counts generated from the DB.
   One section does not imply another platform has the equivalent — cross-link `aihw/`
   (hardware mechanisms) and `hwaccel/` (dispatch path) instead of duplicating them.

   **Output + checks.** `isa.db`, `helpers/make_isa_html.py`, `isa.html`,
   `isa-PLATFORM.html` per platform — all HTML self-contained per [REPORTING.md](../REPORTING.md)
   (embedded CSS/JS, `#` permalinks + deep links, live search, sort/filter, syntax-highlighted
   samples with a plain-English paragraph first, model + `YYYY-MM-DD` attribution, floating
   AI-generated disclaimer, section-numbered tables/code/figures). Verify: SQLite integrity,
   instruction counts sampled against source documents, HTML well-formed with all anchors
   resolving, JS syntax checked, `git diff --check`, no external runtime assets, no invented
   rows. Work in chunks (inventory sources → schema + machine-readable ingest →
   per-platform-family extraction, ≤3 subagents per REPORTING.md); record checked / not
   checked / gaps in `PROGRESS.md` as you go.

## ISA References

- **CDNA 5** — <https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna5-instruction-set-architecture.pdf>
- **AMD machine-readable GPU ISA (CDNA 1–5, RDNA 1–4)** — <https://gpuopen.com/machine-readable-isa/>;
  XML specifications for instructions, encodings, operands, and data formats (CDNA5 uses schema
  v1.2.0), plus the C++ `IsaDecoder` API in the MIT-licensed
  [`GPUOpen-Tools/isa_spec_manager`](https://github.com/GPUOpen-Tools/isa_spec_manager)
  (CMake ≥3.10; `explorer::Spec` API, decoder examples); prefer these for machine-checkable
  instruction decoding and cross-checking the PDF ISA manuals. Catalogued in `aihw/` and used by
  `hwaccel` step 16 for the dispatch-path ISA cross-check.
- **AMD ROCm Programming Guide** —
  <https://rocm-handbook.amd.com/projects/amd-rocm-programming-guide/en/latest>;
  official HIP programming-model/runtime reference (v10.2.0; source repo
  `ROCm/amd-rocm-programming-guide`): kernel programming, runtime API incl. memory
  management (unified memory/HMM entry points), async execution, HIP graphs, cooperative
  groups, multi-device. Complements the machine-readable AMD ISA XML above at the HIP
  level (cf. the older HIP docs-6.3.0 unified-memory page cited in `aihw/` — check latest
  version before citing version-specific behaviour).
- **NVIDIA PTX ISA** — <https://docs.nvidia.com/cuda/parallel-thread-execution/index.html>;
  official Parallel Thread Execution documentation (PTX ISA 9.5; PDF
  <https://docs.nvidia.com/cuda/pdf/ptx_isa_9.5.pdf>); canonical source for PTX syntax, state
  spaces, types, memory consistency model, and instruction semantics (`mma.sync` / `wmma` /
  `wgmma` / `tcgen05`, async copy, barriers / `mbarrier`, tensor memory); prefer it over
  secondary summaries when verifying PTX semantics. Catalogued in `aihw/`; used by `hwaccel`
  step 16 as the NVIDIA counterpart to the AMD machine-readable ISA cross-check.
- **PTX instruction index (instructionsets.com)** —
  <https://instructionsets.com/ptx/categories/integer-arithmetic-instructions/>;
  browsable secondary index of PTX instructions by category (this page: 15 integer-arithmetic
  instructions — `bfe` / `bfi` / `bfind` / `brev` / `clz` / `popc` / `sad` / `mad24` / `mul24` /
  `dp2a` / `dp4a` / `fns` / `bmsk` / `szext` / `clmad` — with mnemonic, syntax, PTX version,
  and per-instruction encoding / pseudocode links; the site also offers a CC0 dataset / API
  and a word decoder). Use for navigation and cross-checking only; verify semantics against
  the official PTX ISA above.
- **Cross-ISA compare: Bit-Field Extract (instructionsets.com)** —
  <https://instructionsets.com/compare/bit-field-extract/>;
  vendor-neutral definition (`d = (a >> pos) & ((1 << len) - 1)`, zero- or sign-extended)
  with an NVIDIA PTX vs AMDGPU table: PTX `bfe` (virtual ISA, PTX ISA 2.0, one family for
  s32/u32/s64/u64 via type modifier) vs AMDGPU `v_bfe_u32` / `v_bfe_i32` / `s_bfe_u32`
  (native, i32/u32, from gfx1100; separate signedness and scalar/vector forms; start+length
  packed into one SRC1 operand, bits [4:0] / [22:16], vs PTX's two operands). The page warns
  cross-vendor mappings are semantic relationships, not guaranteed one-to-one compiler
  translations — use it for ISA-comparison / semantic-mapping work only, and verify against
  the official PTX ISA and AMD ISA (machine-readable XML above) it cites.
- **PTX basics (Viswa Ravichandran blog)** —
  <https://viswaravi.github.io/blog/cuda/microarchitecture/ptx-basics/>;
  tutorial “CUDA PTX: Learning to Read NVIDIA’s Virtual ISA”: PTX vs SASS / virtual ISA,
  instruction anatomy and typed operands (`%r` / `%rd` / `%f` / `%p`, `.s32` / `.f32`,
  `cvt` / `mul.wide`), state spaces (`.param` / `.global` / `.shared` / `.local` / `.const`,
  generic addressing, cache hints), special registers (`%tid` / `%ctaid`), predicates
  (`setp` / `selp` / `@%p`), common arithmetic patterns, a CUDA → PTX vector-add
  walkthrough, inline-PTX constraints and pitfalls, and what PTX hides vs reveals.
  Tutorial / secondary background for reading PTX — verify against the official PTX ISA above.
- **MI300X (CDNA 3)** — <https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-mi300-cdna3-instruction-set-architecture.pdf>
- **Intel AMX** — <https://www.intel.com/content/www/us/en/content-details/790021/intel-architecture-instruction-set-extensions-programming-reference.html>
- **ARM SME** — <https://support.arm.com/documentation/109246/0101/SME-Overview/SME-and-SME2>
- **Intel vISA** — <https://github.com/intel/intel-graphics-compiler/blob/master/documentation/visa/6_instructions.md>
- **Trainium** — <https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/guides/architecture/trainium_inferentia2_arch.html>
- **ISAgent deep-dive** — [../isagent/README.md](../isagent/README.md);
  master ISA component table and per-instruction cheat sheets (CPU/GPU/ASIC, by version through
  time, cross-ISA equivalents such as MFMA vs WMMA vs WGMMA) for the ISAs listed here.
  `isagent` is the descriptive reference atlas; `tensorverify` remains canonical for formal
  semantics/correctness use of those facts.

## Shared scaffolding + cross-project references

Follow [REPORTING.md](../REPORTING.md); preserve local additions and stricter checks.
Cross-reference sibling projects for canonical material rather than copying it; keep generated
reports self-contained.

- **[applications](../applications/README.md)** — concrete application + benchmark evaluation,
  generated-kernel benchmarking, verification versus testing, reliability, scoring, unseen
  generalization, and real-world correctness; `tensorverify` adds formal-verification details.
- **[disruptive](../disruptive/README.md)** — horizon scan + emerging verification + hardware +
  kernel + model + research trends; timeframe + likely impact + industry disruption + confidence;
  `tensorverify` checks formal-verification claims + trust boundaries + evidence.
- **[llm](../llm/README.md)** — LLM architectures and tensor-kernel workloads requiring
  correctness checks; `tensorverify` adds instruction-level verification, not model-survey scope.
- **[aihw](../aihw/README.md)** — hardware targets, instruction-set references,
  hardware→ISA/programming-model mappings, memory ordering, coherence, numeric formats,
  managed-memory (UVM/HMM) migration/coherence semantics, and hardware verification
  challenges; `tensorverify` owns tensor-kernel verification details.
- **[hwaccel](../hwaccel/README.md)** — real repository kernels, per-backend implementations,
  tests, regression findings, bugs, hangs, dispatch, runtime, and backend coverage; distinguish
  repository testing from formal verification.
- **[isagent](../isagent/README.md)** — ISA deep-dive atlas (master component table,
  per-instruction cheat sheets by family/version, cross-ISA equivalents) for the ISAs in
  ISA References above; lookup/reference companion — formal correctness stays here.
- **[agentic-ecosystem](../agentic-ecosystem/README.md)** — agentic inference/workloads,
  KV/cache, communication, rack/fleet, reliability, deployment, vendor, compliance, and strategic
  implications; verified kernel correctness is only one input.

## Other notes and hints

- **Shared scaffolding.** Apply shared output, figure/caption and numbering, self-contained
  embedded-asset, left-side-outline, source/accuracy, review, disclaimer, checkpoint, and
  subagent requirements. Number figures, code blocks, tables, and infographics according to
  section. Embed all images, JavaScript, tables, styles, and data inline.
- **Executive-summary infographic.** Create a large interactive infographic in the executive summary showing the salient points of this article.
- **Per-section infographics.** Add an interactive infographic for each section illustrating the main ideas.
- **Takeaways boxes.** Ensure each section has a takeaways box with 3 bullet points of things to note.
- **ISA comparison table.** Make an ISA comparison table across architectures that compares types of instructions such as data movement, compute, synchronization, etc.
- **ISA verification challenges.** List the challenges of formally verifying each ISA and rank the difficulty.
- **AI-generated disclaimer.** Apply shared disclaimer scaffolding; place a floating window in the **lower right** corner noting that this article was AI-generated and may contain errors, mentioning the model used to generate it.
- **Math infographic.** Show full worked examples of the mathematics used for formal verification (e.g., happens-before orderings, weak-memory axioms, GEMM accumulation semantics, round-off/tolerance bounds) inside an interactive infographic.
- **Bug & issue table.** Build a table listing every bug and potential issue found using these formal methods, noting where the bug was found (paper/tool/kernel) and its potential severity and likelihood.
- **Code samples.** Show code samples when applicable and possible (Lean 4 proof statements, PTX/ISA snippets, kernel source, verification harnesses), embedded inline.
- **Cross-language kernel examples.** Show common functions (matmul, softmax, attention) side-by-side in Lean vs Python/Triton.
- **Lean cheat sheet.** Include a Lean cheat sheet (syntax, tactics, common patterns) for readers new to Lean.
- **Lean summary infographic.** Summarize Lean with an interactive infographic in the executive summary, based on the official "Getting to Know Lean" summary (lean-lang.org).
- **Report copy.** Keep a copy of the complete report at `index.html`.
- **Per-article notes.** Save detailed notes on each article in `notes/ARTICLENAME.html`.
- **Abstract + contributions in notes.** Include the article's abstract in each detailed note, plus a bulleted list of contributions of the paper/reference, noting the **context**, **method**, and **findings**.
- **Full text → `articles.db`.** The full text of each referenced article is stored in the SQLite database [`articles.db`](../articles.db) at the repo root (table `articles`: url, fetch_date, title, authors, keywords, summary, full_text), built with Python's `sqlite3`. The former per-article HTML copies (`references/ARTICLENAME.html`) were retired in favor of this database.
- **Parallel subagents + checkpointing.** Apply shared workflow in [REPORTING.md](../REPORTING.md).
  This analysis is very large; launch subagents to help control pollution of the main context and
  process items in parallel. **Limit to 3 subagents and one main agent for stability.** Persist
  intermediate results as produced — each article's notes and full-text copy as soon as it is
  studied, section fragments as they are drafted, and `PROGRESS.md` — so no work is lost and
  progress remains visible.
