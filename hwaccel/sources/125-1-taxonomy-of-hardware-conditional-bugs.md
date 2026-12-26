# 1. Taxonomy of hardware-conditional bugs [#](#1-taxonomy-of-hardware-conditional-bugs)
- **Numerical/rounding.** FP non-associativity + kernel reduction order varying with batch/TP/
SM count/vendor library; TF32/tensor-core shapes; BF16-vs-FP16-vs-FP32 mantissa (8×/8192× perturbation steps); FP8/MXFP4 formats; libm implementations; FMA contraction and fast-math flags; vector width (AVX-512 vs SVE vs Neon). Manifests as tie-flips, divergence cascades in reasoning models (see llm note), crash-vs-no-crash splits (LAMMPS: CPU crashes at step 10, GPU at step 20 with different source files blamed).

- **Microarchitectural errata.** Vendor specification-update/errata documents (Intel ADL001:
x87 FPU data pointer saved incorrectly; AMD Zen 3 erratum 1297: misaligned store crossing a 4K boundary may miss #DB under rare timing). Errata bugs are permanent for the silicon lifetime; workarounds documented but often undiscovered by application testers (RemembERR shows errata can instead be *used* as design-test stimulus).

- **Alignment / page size / ISA.** 4K vs 64K pages (ARM64 servers) change alignment and TLB
behaviour; unaligned-access faults/penalties differ; ISA codegen differs (x86 vs ARM vs MIPS); cross-architecture binary bug search exists precisely because signatures are ISA-independent but manifestation is not.

- **Concurrency/timing.** Core count, NUMA topology, cache sizes, interconnect latency,
thermal/power throttling change interleavings: races and Heisenbugs appear on one topology only; GPU microarchitectural timing non-determinism defeats naive differential oracles (FuzzGPU had to build trace-driven comparison against an ISA-level oracle).

- **Offload/driver divergence.** DPU/IPU/NIC hardware paths vs host software paths (checksum/
TSO/LRO semantics), SR-IOV VF vs PF behaviour, driver branches (NVIDIA vs ROCm vs Hygon DTK), firmware/microcode versions; TWINFUZZ uses a white-box *software* implementation as an indirect proxy oracle to fuzz black-box hardware-accelerated stacks.

- **Memory hierarchy.** ECC vs non-ECC, HBM row-remap events, bit-flip rates; SKU variants
(SM/CU counts change tiling → reduction order → numerical behaviour).

- **Simulator vs real silicon.** gem5 missimulations (14 bugs where simulator ≠ native hardware
per SearchSYS); ARM emulator inconsistencies (EXAMINER: 171k–223k inconsistent instruction streams across QEMU/Unicorn/Angr vs four ARMv5–v8 devices; causes: undefined manual implementations + emulator bugs). Bugs can manifest only on real hardware *or only in simulation*.

- **Compiler/miscompile per backend.** LLVM AMDGPU vs x86 backends produce different
miscompiles; agent swarms found backend bugs at ~1–2 per minute (50-subagent runs), far faster than the incumbent fuzzer.
