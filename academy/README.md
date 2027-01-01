# Academy — the foundation of researchagent

> **Stack level — all levels (the foundation):** researchagent uses agents to research how agents work, from agent to LLM to SW to HW to silicon, making cross-layer insights along the way. The Academy is the foundation: its Ch. 0, "Anatomy of an agent viewed from each level", is the map for every other subproject, and each Academy chapter zooms into one level of that anatomy.

> **Read this first.** The Academy is the crosscutting foundation subproject of
> `researchagent`: a high-school / college-freshman-level, Feynman-style tour of the
> subjects every other subproject builds on — computers and CPUs, GPUs and parallelism,
> numbers and linear algebra, AI/ML, LLMs, kernels and systems, and quantum computing —
> followed by the Kernel Academy track (24 real accelerator kernel families, moved here
> from `hwaccel`). One idea at a time, a plain analogy, a tiny worked example, and
> check-yourself questions before moving on.

**Published report:** <https://emchan.github.io/researchagent/academy/> (source:
`academy/index.html`, generated — never hand-edit)

## Why it comes first

Every sibling subproject assumes some of these basics and says so: each subproject
README carries an *Academy foundation* pointer, and the root index lists the Academy
first. If a term is unfamiliar anywhere in `researchagent`, the intended move is to
come back here, not to push through confused. The Academy is the crown-jewel
explanation layer of the repository: complexity is earned gradually, chapter by chapter,
instead of being dumped on the reader at first contact.

## Curriculum (reading order)

| # | Chapter | Source | You will be able to explain… |
|---|---|---|---|
| 1 | Computers and CPUs | `sources/01-computers-and-cpus.md` | bits, the fetch–decode–execute loop, registers/caches/RAM/storage, cores and threads |
| 2 | Parallelism and GPUs | `sources/02-parallelism-and-gpus.md` | warps/wavefronts, SMs/CUs, coalescing, occupancy, TBDR vs immediate mode, CPU-vs-GPU fit |
| 3 | Numbers and linear algebra | `sources/03-numbers-and-linear-algebra.md` | floating point (FP32/FP16/BF16/INT8), precision vs range, dot products and matmul shapes |
| 4 | AI and machine learning | `sources/04-ai-and-machine-learning.md` | training vs inference, loss and gradient descent, generalization/overfitting, evaluation |
| 5 | LLMs | `sources/05-llms.md` | tokens/embeddings, attention, pretraining→SFT→alignment, prefill/decode, KV cache, sampling |
| 6 | Kernels and systems | `sources/06-kernels-and-systems.md` | compute- vs memory-bound, tiling/fusion/precision, data/tensor/pipeline parallelism |
| 7 | Quantum computing | `sources/07-quantum-computing.md` | qubits/superposition/entanglement/interference, error correction, relations to AI and crypto migration clocks |
| 8 | Hardware memory tagging: locks and keys for memory safety | `sources/08-hardware-memory-tagging.md` | the lock-and-key tagging model, Arm MTE, x86 ChkTag→MTT (spec v1.0, Dec 2026), what tagging does and does not protect |
| 9 | The many roles of the CPU | `sources/09-cpu-roles.md` | the CPU as compute engine, SoC, MCU, enriched host, memory hub, and XPU pairing partner — and why control plane + coherence anchor won |

Chapters 1–5 are the linear spine (each assumes the previous ones; Chapter 3's matmul is
Chapter 4's training work and Chapter 5's transformer). Chapter 6 bridges to the Kernel
Academy track (now hosted in [hwaccel](../hwaccel/README.md)), which assumes Chapters 1–5.
Chapter 7 (quantum) stands alone after Chapter 3. Chapters 8–9 are the hardware-facing
extensions: Chapter 8 covers hardware memory tagging (Arm MTE → the x86 MTT baseline) and
Chapter 9 the six roles of the CPU.

Chapters that used to live here moved to the sibling project where their detail belongs:
compilers, collectives and topology, gVisor vs UML, and the textbook CPU/GPU pair →
[appendix](../appendix/README.md) (chapters 1–6); the `torch.mm()`→doorbell GEMM walk and
the Kernel Academy track → hwaccel; CPU features for containers/Rust → isagent; agent
harnesses/subagents/swarms → agentic-ecosystem; crash dumps/replay and Rust-vs-C++ bug
finding → applications.

## Where each subproject plugs in

- [`hwaccel`](../hwaccel/README.md) — Ch. 2, 3, 6 + the Kernel Academy track (its former
  in-report Academy tab; the track moved here, hwaccel links to it).
- [`isagent`](../isagent/README.md) — Ch. 1–2 (what instructions and warps are, before
  the per-ISA cheat sheets).
- [`aihw`](../aihw/README.md) — Ch. 1, 2, 3, 6 (hardware, memory hierarchy, numerics).
- [`tensorverify`](../tensorverify/README.md) — Ch. 3, 6 (what the verified kernels compute).
- [`llm`](../llm/README.md) — Ch. 4, 5 (ML and LLM prerequisites).
- [`applications`](../applications/README.md) — Ch. 4, 5, 7 (AI/LLM use and quantum claims).
- [`agentic-ecosystem`](../agentic-ecosystem/README.md) — Ch. 5, 6 (LLM and systems vocabulary).
- [`disruptive`](../disruptive/README.md) — Ch. 4–7 skim (basics behind horizon claims).

## Sources and generation

- Basics chapters (`sources/01`–`09`) are hand-maintained Markdown, Feynman-style:
  analogy first, formalism second, worked micro-example always, no unexplained jargon.
  New jargon must be defined where first used or linked to the chapter that defines it.
- The Kernel Academy track now lives in hwaccel
  (`../hwaccel/sources/163-kernel-academy.md`); it was originally produced by
  `helpers/make_kernel_academy.py` from the hwaccel kernel master table
  (`../hwaccel/docs/kernels.md`) — that generator's output file is no longer part
  of this project's chapter list.
- The report `index.html` (+ dated mirror) is generated by
  `helpers/make_academy_html.py` from all `sources/*.md`, with the shared reader
  Light/Dark/Auto theme and Sidebar/Tabs layout switchers (`../reader_controls.py`).
  Regenerate after any source change; never hand-edit the HTML.

```bash
python3 academy/helpers/make_kernel_academy.py   # only when kernel content changes
python3 academy/helpers/make_academy_html.py      # rebuild index.html + dated mirror
```

## Rules for contributors

1. **Academy first:** new subprojects must add an Academy-foundation pointer to their
   README (and generated report header where generator-owned), naming the chapters to
   read first. Existing subprojects keep theirs current when terminology changes.
2. **Feynman standard:** every concept gets a plain-language analogy *and* a checkable
   micro-example; analogies must be marked as analogies, with limits noted where the
   analogy breaks. No chapter may assume a later chapter.
3. **Honest gaps:** unsettled or contested claims (quantum roadmaps, advantage claims)
   carry evidence labels and dates; vendor claims are `reported` until independently
   verified. See `../REPORTING.md`.
4. **No duplication:** if a sibling subproject already explains something at depth, the
   Academy teaches the *prerequisite* and links onward instead of copying the depth.

## Steering — user directives (append-only)

- 2026-12-19 (user): expand Ch 9 with per-stage pipeline contracts (IF/ID/EX/MEM/WB) and the
  circuits under them (§9.9–9.10) plus dual/multi-sourcing (§9.11); expand Ch 10 with the
  functional-unit inventory (§10.9), dispatch and scheduling (§10.10), memory access and host
  interaction (§10.11), dual/multi-sourcing (§10.12). Regenerate academy HTML.
- 2026-12-25 (user, D26 + flow review): academy reorg — academy is the brief-overview
  track. Detailed chapters moved to the new top-level `appendix/` subproject: 07
  compilers/optimization/fusion, 10 network topologies, 11 gVisor vs UML, 16 quantum
  computing. Academy keeps concise overview stubs (same number prefixes) that link to
  the appendix anchors; appendix chapters link back. Kernel-academy (98) detail split
  still pending.
