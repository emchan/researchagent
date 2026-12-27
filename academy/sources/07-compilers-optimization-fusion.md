# 7. Compilers that optimize for hardware: LLVM, MLIR, Neuron, CUTLASS, XLA, TensorRT — and what they can fuse

**Gist.** The compiler layer turns graph/operator code into hardware instructions. LLVM is the
backend workhorse; MLIR adds dialects so each layer (graph, tile, kernel) can be transformed
separately; vendor stacks (Neuron, TensorRT, XLA) fuse whole subgraphs for fixed accelerators;
CUTLASS templates expose tile-level control for NVIDIA GEMMs. Fusion buys bandwidth and latency:
pointwise epilogues fold into GEMM stores, reductions fold into epilogues, layout transforms fold
into load paths. The fusion ceiling is set by the memory system and the interconnect, not by the
compiler: cross-node collectives, sparse/irregular access, and anything needing runtime shapes stay
outside what a compiler can fuse away.

**Where the detail lives.** Full per-compiler mechanics, fusion tables and the fusable/not-fusable
boundary: [appendix — compilers](../appendix/index.html#7-compilers-that-optimize-for-hardware-llvm-mlir-neuron-cutlass-xla-tensorrt--and-what-they-can-fuse).
Adjacent homes: `hwaccel` (kernel generation), `isagent` (ISA feature gaps the compiler must
compensate for).
