# 2. How agents discover them (published mechanisms) [#](#2-how-agents-discover-them-published-mechanisms)
- **LLM-guided differential fuzzing (HeteroBugDetect):** LLM + grammar-based kernel-sensitive
fuzzing + a differential driver running platform-specific builds on identical fuzzed inputs, flagging discrepancies above an L1-norm threshold. Detected 8 of 20 known heterogeneous bugs in LAMMPS + 2 previously unknown.

- **LLM-seeded fuzzing + differential oracle (SearchSYS):** LLM generates seed C programs, a
fuzzer (AFL++) mutates them, and differential testing compares native vs simulator runs. gem5: 21 new bugs (14 missimulations, 7 crashes); ARM simulators: 624 bug-activating cases from LLM seeds + 126 from fuzzed inputs, 4 developer-confirmed.

- **Micro-arch-knowledge multi-agent stimulus (ISAAC):** LLM agents infused with microarchitectural
knowledge + historical bug patterns generate targeted stimulus; FPGA parallelism gives up to 17,536× over software RTL simulation; found previously unknown CPU bugs (erratum-class).

- **LLM-generated syzkaller descriptions (StepStone):** LLM extracts GPU user-space library APIs
(CUDA/Vulkan) into syzkaller descriptions to fuzz drivers indirectly; 2–4× coverage vs SyzDescribe/KernelGPT/Moneta; 11 new NVIDIA driver bugs.

- **GPU fuzzing with ISA-level oracles (FuzzGPU/cuFuzz):** SIMT program generation + trace-driven
differential testing vs golden reference models; FuzzGPU: 20 unknown bugs (17 RTL, 3 ISS), 10 CVEs; cuFuzz: 43 unknown bugs across 14 CUDA programs, 19 in commercial libraries.

- **Spec-guided differential tests (DiffSpec):** LLM prompt-chains generate targeted tests from
natural-language specs + code artifacts to highlight behavioural differences between implementations (eBPF runtimes, Wasm validators).

- **Agent swarms as miscompile hunters:** ~50 parallel subagents found LLVM backend bugs at
~1 per 4 min (AMDGPU) and ~2 per min (x86), vs hours-per-bug for the incumbent fuzzer.

- **Speed tricks that agents reuse:** probabilistic mutations to hit divergent behaviour
(HeteroFuzz: 17.5×); memorising seen kernel-input boundaries to skip redundant simulator invocations (8.8×; 754× overall); indirect-proxy oracles (TWINFUZZ); test transplantation (running engine A's regression suite on engine B: 35 bugs) alongside differential testing (24 bugs) on JS engines.
