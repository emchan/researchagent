# Kernel generation: Triton/Mojo-class auto-generation, autotuners, LLM-written kernels, correctness

**Problem statement.** A GPU kernel is a small, deeply hardware-shaped program: it must tile the problem to fit memory hierarchies, schedule work across SMs/wavefronts, hide latency, and match the exact numerical contract of the reference it replaces. Writing one well is expert work (CUDA/CUTLASS/Triton); writing one *correctly and fast* across many backends is the bottleneck that keeps new accelerators from being usable. The 2024-2026 wave attacks this on two fronts: (a) *classical autotuners/compilers* (TVM/Ansor-class search over schedule spaces) and (b) *LLM-written kernels* (Triton/Mojo-class generation, now benchmarked head-to-head). The two fronts are converging: the LLM literature now imports the autotuner's search/cost-model ideas (RL + MCTS over Triton programs), and the compiler literature imports learned priors. The honest framing is that "AI writes kernels" is really three different claims — *compiles*, *is correct*, *is fast* — and most published results only clearly establish the first.

## How it works (mechanism, quantified)

**The schedule-search lineage (TVM → Ansor → autotuners).** TVM exposed graph- and operator-level optimizations so one workload description could be compiled across backends (arXiv:1802.04799); itsAnsor successor replaced hand-written operator schedules with an explicit *cost model + search* over the tensor-program space, reporting that generated programs match or beat vendor-tuned libraries on the operators it searched (arXiv:2006.06762, OSDI 2020). The mechanism is the same one the LLM work now reuses: define a search space (tile sizes, loop order, layout, vectorization), score candidates with a cost model or real measurement, and search (greedy, evolutionary, Monte-Carlo, RL). What changed in 2024-2026 is that the *policy* being searched is now an LLM's output distribution rather than a hand-written schedule grammar.

**LLM-written kernels: the benchmark wave (2025).** KernelBench framed the task as "can LLMs write fast *and correct* kernels" over 250 carefully selected PyTorch workloads, introducing a composite *fast_p*-style metric (fraction that are both correct and faster than the PyTorch baseline) precisely because raw correctness and raw speed are different axes (arXiv:2502.10517). TritonBench isolated the Triton-DSL case and found that general LLMs "struggle to generate accurate, performance-optimized Triton code" because they lack awareness of the language's specifications and GPU-programming complexity (arXiv:2502.14752). MultiKernelBench pushed to multi-platform coverage, spanning 285 tasks across backends and criticizing earlier benchmarks for limited hardware support, coarse kernel categorization, and imbalanced task coverage (arXiv:2507.17773). The through-line: by mid-2025 the field had moved from "can an LLM write a kernel?" to "on which backend, at which difficulty level, measured by which metric?" — i.e., the benchmark is now the contribution.

**RL + search over generated kernels.** AutoTriton applied reinforcement learning directly to Triton generation, treating tile-size/memory-access tuning as an RL problem over the program (arXiv:2507.05687); Geak built a multi-agent Triton kernel agent evaluated on AMD MI300X and reported near-expert performance targets on that backend (arXiv:2507.23194). QiMeng-Kernel's "macro-thinking micro-coding" decomposition attacks the same correctness-vs-efficiency tension by splitting the problem so the LLM plans the optimization policy at a high level and emits micro-code at a low level, rather than generating the whole optimized program in one shot (arXiv:2511.20100). This is the clearest 2025-2026 architectural pattern: *decompose the kernel-generation search space so the model is never asked to hold correctness and peak efficiency in a single generation.*

**The hand-written ceiling the generators chase.** The reference points these systems are measured against are not abstract: FlashAttention shows what IO-aware tiling buys for attention (arXiv:2205.14135), CUTLASS/CuTe shows what templated, layout-algebra GEMM buys for matmul, and AlphaTensor showed RL can *discover* new matrix-multiplication algorithms (Strassen-class, over finite fields) rather than just tune existing ones (Fawzi et al., Nature 2022, doi:10.1038/s41586-022-05172-4). Triton itself (Tillet et al., MAPL 2019, doi:10.1145/3315508.3315510; triton-lang/triton) is the DSL that made block-level GPU programming accessible enough that an LLM can target it; Mojo/MAX (Modular) is the competing "Python-adjacent but systems-grade" attempt.

## Current state of the art (2024-2026)

- **Correctness is the weak axis, not syntax.** TritonBench's central finding is that LLMs produce *plausible but incorrect/unsafe* Triton because they lack spec awareness (arXiv:2502.14752); KernelBench's fast_p metric exists because "compiles" ≠ "correct" ≠ "fast" (arXiv:2502.10517). Generated kernels that silently produce wrong numerics are the dominant failure mode, not compile errors.
- **Benchmark fragmentation is now the field's shape.** KernelBench (250 PyTorch workloads), TritonBench (Triton operators), MultiKernelBench (285 tasks, multi-platform) all appeared within ~6 months of each other in 2025 and disagree on scope/metric — a sign the task definition is still settling (arXiv:2502.10517, 2502.14752, 2507.17773).
- **RL/search is being re-imported into LLM generation.** AutoTriton (RL over Triton) and QiMeng-Kernel (macro/micro decomposition) apply the Ansor-era search discipline to LLM outputs (arXiv:2507.05687, 2511.20100).
- **Non-CUDA backends are being targeted explicitly.** Geak targets AMD MI300X (arXiv:2507.23194); MultiKernelBench spans multiple platforms (arXiv:2507.17773) — evidence that "LLM writes the kernel" is being used as a portability strategy, not just a NVIDIA convenience.
- **Mojo/MAX is the wildcard.** Modular's pitch is a systems language that is Python-adjacent but compiles to hardware; as of 2026 it is a credible alternative target for generated kernels but lacks the benchmark coverage Triton has (docs.modular.com). Recorded as a gap below.

## Key players / vendors

- **Stanford/ScalingIntelligence + collaborators:** KernelBench (arXiv:2502.10517) — the reference LLM-kernel benchmark.
- **Triton ecosystem:** triton-lang/triton (OpenAI-originated, now community); TritonBench and AutoTriton build on it; Triton is the de-facto LLM target DSL.
- **AMD:** Geak (MI300X Triton agent, arXiv:2507.23194); ROCm/Triton-on-AMD path.
- **NVIDIA:** CUTLASS/CuTe (hand-written ceiling), TensorRT, and the FP8/FP4 tensor-core targets that generated kernels must hit.
- **Modular:** Mojo/MAX — the competing language/platform for generated kernels.
- **Academia (search/RL):** AutoTriton, QiMeng-Kernel, MultiKernelBench — the RL/decomposition line.
- **DeepMind:** AlphaTensor (Nature 2022) — RL discovering *new* algorithms, the upstream research anchor.

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| KernelBench suite size | 250 PyTorch ML workloads; fast_p-style composite metric | arXiv:2502.10517 |
| MultiKernelBench task count | 285 tasks, multi-platform | arXiv:2507.17773 |
| TritonBench finding | general LLMs "struggle to generate accurate, performance-optimized Triton" | arXiv:2502.14752 |
| Geak target backend / claim | AMD MI300X; near-expert performance target | arXiv:2507.23194 |
| Ansor claim | generated tensor programs match/beat vendor-tuned libraries on searched operators | arXiv:2006.06762 |
| AlphaTensor | RL discovers Strassen-class matmul algorithms (finite-field 2x2) | doi:10.1038/s41586-022-05172-4 |
| FlashAttention | IO-aware tiling removes attention's HBM round-trips (exact, not approximate) | arXiv:2205.14135 |

## Cross-links to sibling subprojects

- [academy](../academy/index.html) — foundation chapters (GPU architecture, memory hierarchy) underlying why tiling/scheduling matter.
- [hwaccel](../hwaccel/index.html) — per-backend kernel coverage: which generated-kernel targets (Triton/ROCm/CUTLASS) exist per accelerator.
- [isagent](../isagent/index.html) — ISA-level view: what the generated kernel must lower to per backend.
- [tensorverify](../tensorverify/index.html) — the correctness guardrail: formal/equivalence verification of generated kernels is exactly the weak axis TritonBench identifies.
- [aihw](../aihw/index.html) — AI-hardware context: generated kernels as a portability strategy for non-CUDA silicon.
- [llm](../llm/index.html) — model-side context: which LLMs are used as kernel generators.
- [applications](../applications/index.html) — deployment patterns where kernel generation changes time-to-new-hardware.
- [agentic-ecosystem](../agentic-ecosystem/index.html) — kernel-generation agents (Geak-class) as an agentic workload.

## Guardrails + co-evolution lens (topics 12/10)

Kernel generation is the clearest case in this wave where the *formal-verification guardrail is the bottleneck*, not the generation. A generated kernel that compiles but is numerically wrong is a silent-corruption source; the only durable guardrail is equivalence checking against a reference (tensorverify-class) plus bounded-error contracts, and none of the 2025 benchmarks make verification their primary metric — they measure correctness-by-test, which misses the cases that matter. Co-evolution: the reason LLM kernel generation is viable *now* is that Triton/CUTLASS/Mojo gave the models a targetable IR; as backends diversify (MI300X, TPUs, NPUs), the generator must co-evolve with each backend's tile/shape constraints — which is exactly the workload-hardware co-design loop, now with the LLM as the schedule-search policy.

## Honest gap list

- **Per-model success rates** (which LLM writes correct/fast kernels at what rate) are benchmark-specific and move fast; exact percentages are recorded as `reported` pending per-benchmark leaderboard confirmation. Do not cite a number not in the cited paper.
- **Mojo/MAX generated-kernel results** are vendor-published and not yet independently benchmarked at KernelBench scope; gap recorded.
- **Correctness-under-quantization** (does a generated kernel stay correct when the reference is FP8/FP4?) is essentially unbenchmarked; gap recorded.
- **Cross-backend portability of generated kernels** (write once in Triton, run on CUDA+AMD+…) is claimed by MultiKernelBench but not quantified end-to-end here; gap recorded.
- The TritonBench operator count and Geak speedup percentages were not pinned to a verified primary number in this pass; recorded as gaps rather than cited.

## Takeaways

- Three different claims hide behind "AI writes kernels": compiles, correct, fast — the 2025 benchmarks (KernelBench fast_p, TritonBench, MultiKernelBench) exist to separate them, and correctness is the weak axis.
- The field converged on *search-space decomposition* in 2025: RL over Triton (AutoTriton), macro/micro split (QiMeng-Kernel), multi-agent (Geak) — all re-importing the Ansor/TVM schedule-search discipline into LLM generation.
- Triton is the de-facto LLM target DSL; Mojo/MAX is the credible challenger without benchmark coverage yet.
- Generated kernels are being used as a *portability* strategy for non-CUDA backends (Geak/MI300X, MultiKernelBench), not just a NVIDIA convenience.
- The formal guardrail (equivalence verification) lags the generation capability — that is the open problem, and it is a tensorverify-class problem, not an LLM problem.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | KernelBench: Can LLMs Write Efficient GPU Kernels? (Ouyang et al., 2025) — https://arxiv.org/abs/2502.10517 | arXiv | 250-workload LLM-kernel benchmark; fast_p composite metric |
| 2 | TritonBench: Benchmarking LLM Capabilities for Generating Triton Operators (Li et al., 2025) — https://arxiv.org/abs/2502.14752 | arXiv | Triton-specific generation benchmark; correctness/spec-awareness gap |
| 3 | MultiKernelBench: A Multi-Platform Benchmark for Kernel Generation (Wen et al., 2025) — https://arxiv.org/abs/2507.17773 | arXiv | 285-task multi-platform kernel-generation benchmark |
| 4 | Geak: Introducing Triton Kernel AI Agent & Evaluation Benchmarks (Wang et al., 2025) — https://arxiv.org/abs/2507.23194 | arXiv | Multi-agent Triton generation on AMD MI300X |
| 5 | AutoTriton: Automatic Triton Programming with RL in LLMs (Li et al., 2025) — https://arxiv.org/abs/2507.05687 | arXiv | RL over Triton generation |
| 6 | QiMeng-Kernel: Macro-Thinking Micro-Coding for LLM-Based GPU Kernel Generation (Zhu et al., 2025) — https://arxiv.org/abs/2511.20100 | arXiv | Correctness-vs-efficiency decomposition |
| 7 | TVM: An Automated End-to-End Optimizing Compiler for Deep Learning (Chen et al., 2018) — https://arxiv.org/abs/1802.04799 | arXiv | Performance portability; original ML compiler |
| 8 | Ansor: Generating High-Performance Tensor Programs for Deep Learning (Zheng et al., 2020) — https://arxiv.org/abs/2006.06762 | arXiv | Cost-model + schedule search; match/beat vendor libraries |
| 9 | FlashAttention: Fast and Memory-Efficient Exact Attention (Dao et al., 2022) — https://arxiv.org/abs/2205.14135 | arXiv | IO-aware tiling; the hand-written ceiling |
| 12 | Triton repository (triton-lang/triton) — https://github.com/triton-lang/triton | Official repo | The LLM-target DSL; community governance |
| 13 | CUTLASS (NVIDIA) — https://github.com/NVIDIA/cutlass | Official repo | Templated GEMM / CuTe layout algebra; hand-written ceiling |
| 14 | Mojo / MAX (Modular) — https://docs.modular.com | Vendor docs | Competing systems language for generated kernels |
| 15 | KernelBench framework (ScalingIntelligence) — https://github.com/ScalingIntelligence/KernelBench | Official repo | Open-source LLM-kernel evaluation harness |

### Paywalled

*Full text requires a subscription or payment; kept here for provenance (moved 2027-01-01).*

| # | Reference | Type | What it supports |
|---|---|---|---|
| 10 | Triton: An Intermediate Language and Compiler for Tiled Neural Network Computations (Tillet et al., 2019) — https://dl.acm.org/doi/10.1145/3315508.3315510 | ACM DL | The DSL that made block-level GPU programming LLM-targetable |
| 11 | AlphaTensor: Discovering Matrix-Multiplication Algorithms with RL (Fawzi et al., 2022) — https://www.nature.com/articles/s41586-022-05172-4 | Nature | RL discovering new matmul algorithms (Strassen-class) |

