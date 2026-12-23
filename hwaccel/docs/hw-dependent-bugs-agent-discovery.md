# Software bugs that only manifest on certain hardware — and how agents find them

Research note, 2026-12-22. Two questions: what classes of bug are invisible until the right
silicon runs them; and how autonomous agents (LLM-driven fuzzing/differential testing/swarms)
are now discovering them. Cross-links: [../../llm/sources/numerics-rounding-agent-dumber.md]
(numerics side), [hygon-xpu.md](hygon-xpu.md) (vendor GEMM divergence),
[dpu-ipu-nic-containers.md](dpu-ipu-nic-containers.md) (offload divergence),
[containerization-open-problems.md](containerization-open-problems.md) (evidence destruction).

## 1. Taxonomy of hardware-conditional bugs

1. **Numerical/rounding.** FP non-associativity + kernel reduction order varying with batch/TP/
   SM count/vendor library; TF32/tensor-core shapes; BF16-vs-FP16-vs-FP32 mantissa (8×/8192×
   perturbation steps); FP8/MXFP4 formats; libm implementations; FMA contraction and fast-math
   flags; vector width (AVX-512 vs SVE vs Neon). Manifests as tie-flips, divergence cascades in
   reasoning models (see llm note), crash-vs-no-crash splits (LAMMPS: CPU crashes at step 10,
   GPU at step 20 with different source files blamed).
2. **Microarchitectural errata.** Vendor specification-update/errata documents (Intel ADL001:
   x87 FPU data pointer saved incorrectly; AMD Zen 3 erratum 1297: misaligned store crossing a
   4K boundary may miss #DB under rare timing). Errata bugs are permanent for the silicon
   lifetime; workarounds documented but often undiscovered by application testers (RemembERR
   shows errata can instead be *used* as design-test stimulus).
3. **Alignment / page size / ISA.** 4K vs 64K pages (ARM64 servers) change alignment and TLB
   behaviour; unaligned-access faults/penalties differ; ISA codegen differs (x86 vs ARM vs
   MIPS); cross-architecture binary bug search exists precisely because signatures are
   ISA-independent but manifestation is not.
4. **Concurrency/timing.** Core count, NUMA topology, cache sizes, interconnect latency,
   thermal/power throttling change interleavings: races and Heisenbugs appear on one topology
   only; GPU microarchitectural timing non-determinism defeats naive differential oracles
   (FuzzGPU had to build trace-driven comparison against an ISA-level oracle).
5. **Offload/driver divergence.** DPU/IPU/NIC hardware paths vs host software paths (checksum/
   TSO/LRO semantics), SR-IOV VF vs PF behaviour, driver branches (NVIDIA vs ROCm vs Hygon DTK),
   firmware/microcode versions; TWINFUZZ uses a white-box *software* implementation as an
   indirect proxy oracle to fuzz black-box hardware-accelerated stacks.
6. **Memory hierarchy.** ECC vs non-ECC, HBM row-remap events, bit-flip rates; SKU variants
   (SM/CU counts change tiling → reduction order → numerical behaviour).
7. **Simulator vs real silicon.** gem5 missimulations (14 bugs where simulator ≠ native hardware
   per SearchSYS); ARM emulator inconsistencies (EXAMINER: 171k–223k inconsistent instruction
   streams across QEMU/Unicorn/Angr vs four ARMv5–v8 devices; causes: undefined manual
   implementations + emulator bugs). Bugs can manifest only on real hardware *or only in
   simulation*.
8. **Compiler/miscompile per backend.** LLVM AMDGPU vs x86 backends produce different
   miscompiles; agent swarms found backend bugs at ~1–2 per minute (50-subagent runs), far
   faster than the incumbent fuzzer.

## 2. How agents discover them (published mechanisms)

- **LLM-guided differential fuzzing (HeteroBugDetect):** LLM + grammar-based kernel-sensitive
  fuzzing + a differential driver running platform-specific builds on identical fuzzed inputs,
  flagging discrepancies above an L1-norm threshold. Detected 8 of 20 known heterogeneous bugs
  in LAMMPS + 2 previously unknown.
- **LLM-seeded fuzzing + differential oracle (SearchSYS):** LLM generates seed C programs, a
  fuzzer (AFL++) mutates them, and differential testing compares native vs simulator runs.
  gem5: 21 new bugs (14 missimulations, 7 crashes); ARM simulators: 624 bug-activating cases
  from LLM seeds + 126 from fuzzed inputs, 4 developer-confirmed.
- **Micro-arch-knowledge multi-agent stimulus (ISAAC):** LLM agents infused with microarchitectural
  knowledge + historical bug patterns generate targeted stimulus; FPGA parallelism gives up to
  17,536× over software RTL simulation; found previously unknown CPU bugs (erratum-class).
- **LLM-generated syzkaller descriptions (StepStone):** LLM extracts GPU user-space library APIs
  (CUDA/Vulkan) into syzkaller descriptions to fuzz drivers indirectly; 2–4× coverage vs
  SyzDescribe/KernelGPT/Moneta; 11 new NVIDIA driver bugs.
- **GPU fuzzing with ISA-level oracles (FuzzGPU/cuFuzz):** SIMT program generation + trace-driven
  differential testing vs golden reference models; FuzzGPU: 20 unknown bugs (17 RTL, 3 ISS),
  10 CVEs; cuFuzz: 43 unknown bugs across 14 CUDA programs, 19 in commercial libraries.
- **Spec-guided differential tests (DiffSpec):** LLM prompt-chains generate targeted tests from
  natural-language specs + code artifacts to highlight behavioural differences between
  implementations (eBPF runtimes, Wasm validators).
- **Agent swarms as miscompile hunters:** ~50 parallel subagents found LLVM backend bugs at
  ~1 per 4 min (AMDGPU) and ~2 per min (x86), vs hours-per-bug for the incumbent fuzzer.
- **Speed tricks that agents reuse:** probabilistic mutations to hit divergent behaviour
  (HeteroFuzz: 17.5×); memorising seen kernel-input boundaries to skip redundant simulator
  invocations (8.8×; 754× overall); indirect-proxy oracles (TWINFUZZ); test transplantation
  (running engine A's regression suite on engine B: 35 bugs) alongside differential testing
  (24 bugs) on JS engines.

## 3. Practical agent-discovery recipe (for this repo's workloads)

1. **Matrix the hardware axis:** vendor/SKU (NVIDIA/AMD/Hygon/CPU), page size, precision
   (BF16/FP16/FP32/FP8/MXFP4/INT4), TP/batch/GPU-count, driver/firmware versions.
2. **Differential oracle with thresholds:** run identical seeds/inputs across the matrix;
   flag output divergence above a tolerance (L1-norm class); record per-precision flip-rate
   baselines so "different" is quantified, not vibes.
3. **LLM-seeded targeted probes:** inject errata corpora + microarch knowledge into stimulus
   generation (ISAAC/HeteroBugDetect pattern); fuzz-mutate LLM seeds (SearchSYS pattern).
4. **Shape sweeps** to find accidental-invariance cliffs (sequence length/batch where FP
   differences vanish or reappear — measurement warning from the margin-regularisation paper).
5. **Correlate with telemetry:** EDAC/ECC counters, HBM row-remap events, throttle events,
   NIC/DPU offload-path toggles; attribute divergences to hardware events, not just configs.
6. **Cross-check errata:** suspected bug matches a vendor specification update → workaround +
   flag; no match → report (vendor errata process / CVE).
7. **Bisect and minimise:** agents bisect configuration axes (batch→TP→precision→vendor) and
   minimise reproducer inputs, then re-verify on the golden reference model.
8. **Keep evidence:** containers/sandboxes destroy state on teardown (see containerization
   note) — snapshot or stream divergent inputs/outputs out of the sandbox before teardown.

## Sources

- RemembERR (MicroTOP'22/ETH): errata documents as design-test stimulus; errata permanence.
- HeteroBugDetect (Motwani 2025, AIxSE): LLM-guided differential fuzzing; LAMMPS 8/20 known +
  2 unknown heterogeneous bugs; L1-threshold differential driver.
- SearchSYS (UCL ASE 2025; UCL discovery 10203327): LLM-seeded AFL++ + native-vs-simulator
  differential; gem5 21 bugs; ARM simulators 624+126 activating cases, 4 confirmed.
- ISAAC (arXiv 2510.10225): LLM multi-agent stimulus + FPGA parallelism; 17,536×; erratum-class
  CPU bugs (Intel ADL001, AMD Zen 3 1297 examples).
- StepStone (IEEE S&P 2026): LLM syzkaller descriptions for GPU libraries; 11 NVIDIA driver bugs.
- FuzzGPU (USENIX Security 2026): SIMT generation + trace-driven differential vs ISA oracle;
  20 bugs, 10 CVEs. cuFuzz (PLP/ OOPSLA 2026): 43 unknown CUDA bugs, 19 commercial libs.
- DiffSpec (arXiv 2410.04249): LLM differential tests from NL specs; eBPF/Wasm validators.
- EXAMINER (ASPLOS 2022): ARM real devices vs emulators; 171k–223k inconsistent streams; 12 bugs.
- DifuzzRTL (HPCA 2021): coverage-guided differential fuzzing of CPU RTL vs ISA golden model.
- HeteroFuzz (ESEC/FSE 2021): probabilistic mutations + boundary memorisation; 754× speedup.
- TWINFUZZ (NDSS 2025): indirect-proxy oracle for hardware-accelerated video stacks; 5 disclosed
  vulnerabilities. Cross-architecture binary bug search (IEEE S&P 2015): x86/ARM/MIPS signatures.
- JS-engine test transplantation + differential testing (arXiv 2012.03759): 35 + 24 bugs.
- SemiAnalysis miscompile hunting note (2026-05-28): 50-subagent swarm rates.
- GPU numerical-bug study (ACM TOSEM/FSE 2025, GPU-NBDetect): 397 real GPU numerical bugs taxonomy.
- Cross-links: llm/sources/numerics-rounding-agent-dumber.md; hwaccel docs hygon-xpu,
  dpu-ipu-nic-containers, containerization-open-problems.
