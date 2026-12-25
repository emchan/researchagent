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
| 7 | Compilers that optimize for hardware | `sources/07-compilers-optimization-fusion.md` | the ML compiler as a lowering pipeline: graph → IR → optimized kernel; what each pass buys |
| 8 | From `torch.mm()` to the doorbell | `sources/08-pytorch-gemm-dispatch-to-doorbell.md` | the eight worlds a GEMM crosses: dispatcher → math library / Triton JIT → MLIR layers → PTX/SASS → pushbuffer/GPFIFO/doorbell → HW scheduler → completion notify; the launch-latency budget |
| 9 | Networking and collectives | `sources/09-networking-and-collectives.md` | all-reduce/all-gather/reduce-scatter/all-to-all, ring vs tree collectives, NVLink/InfiniBand/Ethernet fabrics, MoE dispatch/combine |
| 10 | Network topology: fat tree, dragonfly, torus | `sources/10-network-topologies-fat-tree-dragonfly-torus.md` | which collective each topology makes cheap; rail alignment and the ECMP entropy paradox; torus bisection N^(1/d) and the all-to-all mismatch; MoE dispatch/combine and EP-aware placement; reconfigurable topologies (OCS/photonic) |
| 11 | gVisor vs User Mode Linux | `sources/11-gvisor-vs-user-mode-linux.md` | two userspace kernels, two resource models: UML virtualizes hardware (VM-shaped footprint), gVisor treats resources as threads/mappings (process-shaped, container-fast) |
| 12 | CPU features for better containers, and CPU features for Rust | `sources/12-cpu-features-containers-and-rust.md` | containers and Rust ask the CPU opposite-but-complementary things: hardware isolation/virtualization vs memory-safe language guarantees |
| 13 | The many roles of the CPU | `sources/13-cpu-roles-taxonomy.md` | the CPU is not one thing but six machines wearing the same name; which role dominates and why |
| 14 | Textbook CPUs: MIPS and RISC-V | `sources/14-textbook-cpus-mips-riscv.md` | the five-stage pipeline, instruction encodings (MIPS R/I/J vs RISC-V R/I/S/B/U/J), x0=zero, RISC-V modular extensions (M/A/F/D/C/V), hazards and forwarding, per-stage contracts and the circuits under them (6T SRAM, carry-lookahead adders, forwarding muxes), dual/multi-sourcing of ISA/core/foundry/toolchain |
| 15 | A textbook open-source GPU: Vortex | `sources/15-open-source-gpu-vortex.md` | the six Vortex ISA extensions, wavefront/SIMT execution and divergence (IPDPS'24) |
| 16 | Quantum computing | `sources/16-quantum-computing.md` | qubits/superposition/entanglement/interference, error correction, relations to AI and crypto (PQC migration), simulation applications, big players by modality |
| 17 | Agent harnesses, subagents, and swarms | `sources/17-agent-harnesses-subagents-swarms.md` | the harness's five responsibilities; subagent-as-process (context isolation, distilled returns); swarm topologies as IPC patterns; the token-cost decision rule |
| 18 | Crash dumps, record-and-replay, and state recovery for AI coding agents | `sources/18-agent-crash-dumps-replay-recovery.md` | "save and restore the failed program state" means two different things for a coding agent; dumps, deterministic replay, recovery |
| 19 | Does Rust change how agents search for bugs vs C/C++? | `sources/19-rust-vs-cpp-agent-bug-finding.md` | Rust moves the dominant bug class (memory unsafety) out of the agent's search space; where C++ still earns its place |
| 98 | Kernel Academy track | `sources/98-kernel-academy.md` (generated) | 24 kernel families from first principles: concept diagram, plain Python reference code, why it matters, substitutes, compute/memory-bound character |

Chapters 1–5 are the linear spine (each assumes the previous ones; Chapter 3's matmul is
Chapter 4's training work and Chapter 5's transformer). Chapter 6 bridges to the Kernel
Academy track, which assumes Chapters 1–5. Chapters 7–8 follow the software path down:
Chapter 7 is the compiler lowering pipeline (graph → IR → optimized kernel); Chapter 8
follows one GEMM from `torch.mm()` to the doorbell — the systems view of the whole stack.
Chapters 9–10 cover communication: collectives and fabrics, then how topology (fat tree,
dragonfly, torus) changes collective, training, and MoE-inference cost. Chapter 11 compares
the two userspace-kernel sandbox models (gVisor vs UML). Chapters 12–13 turn to the CPU:
the features containers and Rust demand, then a taxonomy of the six machines the CPU is.
Chapters 14–15 are the "open the hood" pair: Ch.14 teaches the CPU discipline on MIPS and
RISC-V, Ch.15 applies the same lens to a full-stack open GPU (Vortex); both feed the
Kernel Academy track and Ch.2/Ch.6. Chapter 16 (quantum) stands alone after Chapter 3.
Chapters 17–19 turn the lens on agents: harness → subagents → swarms as memory hierarchy →
processes → IPC, then crash dumps/replay/recovery, then Rust vs C++ for bug finding.

## Where each subproject plugs in

- [`hwaccel`](../hwaccel/README.md) — Ch. 2, 3, 6 + the Kernel Academy track (its former
  in-report Academy tab; the track moved here, hwaccel links to it).
- [`isagent`](../isagent/README.md) — Ch. 1–2 (what instructions and warps are, before
  the per-ISA cheat sheets).
- [`aihw`](../aihw/README.md) — Ch. 1, 2, 3, 6 (hardware, memory hierarchy, numerics).
- [`tensorverify`](../tensorverify/README.md) — Ch. 3, 6 (what the verified kernels compute).
- [`llm`](../llm/README.md) — Ch. 4, 5 (ML and LLM prerequisites).
- [`applications`](../applications/README.md) — Ch. 4, 5, 16 (AI/LLM use and quantum claims).
- [`agentic-ecosystem`](../agentic-ecosystem/README.md) — Ch. 5, 6 (LLM and systems vocabulary).
- [`disruptive`](../disruptive/README.md) — Ch. 4–7 skim (basics behind horizon claims).

## Sources and generation

- Basics chapters (`sources/01`–`10`) are hand-maintained Markdown, Feynman-style:
  analogy first, formalism second, worked micro-example always, no unexplained jargon.
  New jargon must be defined where first used or linked to the chapter that defines it.
- The Kernel Academy track (`sources/98-kernel-academy.md` + `assets/fig-*.svg`) is
  generated by `helpers/make_kernel_academy.py` from the hwaccel kernel master table
  (`../hwaccel/docs/kernels.md`); edit the generator's knowledge base, not the output.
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
