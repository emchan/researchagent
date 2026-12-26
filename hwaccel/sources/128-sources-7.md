# Sources [#](#sources-7)
- RemembERR (MicroTOP'22/ETH): errata documents as design-test stimulus; errata permanence.- HeteroBugDetect (Motwani 2025, AIxSE): LLM-guided differential fuzzing; LAMMPS 8/20 known +
2 unknown heterogeneous bugs; L1-threshold differential driver.

- SearchSYS (UCL ASE 2025; UCL discovery 10203327): LLM-seeded AFL++ + native-vs-simulator
differential; gem5 21 bugs; ARM simulators 624+126 activating cases, 4 confirmed.

- ISAAC (arXiv 2510.10225): LLM multi-agent stimulus + FPGA parallelism; 17,536×; erratum-class
CPU bugs (Intel ADL001, AMD Zen 3 1297 examples).

- StepStone (IEEE S&P 2026): LLM syzkaller descriptions for GPU libraries; 11 NVIDIA driver bugs.- FuzzGPU (USENIX Security 2026): SIMT generation + trace-driven differential vs ISA oracle;
20 bugs, 10 CVEs. cuFuzz (PLP/ OOPSLA 2026): 43 unknown CUDA bugs, 19 commercial libs.

- DiffSpec (arXiv 2410.04249): LLM differential tests from NL specs; eBPF/Wasm validators.- EXAMINER (ASPLOS 2022): ARM real devices vs emulators; 171k–223k inconsistent streams; 12 bugs.- DifuzzRTL (HPCA 2021): coverage-guided differential fuzzing of CPU RTL vs ISA golden model.- HeteroFuzz (ESEC/FSE 2021): probabilistic mutations + boundary memorisation; 754× speedup.- TWINFUZZ (NDSS 2025): indirect-proxy oracle for hardware-accelerated video stacks; 5 disclosed
vulnerabilities. Cross-architecture binary bug search (IEEE S&P 2015): x86/ARM/MIPS signatures.

- JS-engine test transplantation + differential testing (arXiv 2012.03759): 35 + 24 bugs.- SemiAnalysis miscompile hunting note (2026-05-28): 50-subagent swarm rates.- GPU numerical-bug study (ACM TOSEM/FSE 2025, GPU-NBDetect): 397 real GPU numerical bugs taxonomy.- Cross-links: llm/sources/numerics-rounding-agent-dumber.md; hwaccel docs hygon-xpu,
dpu-ipu-nic-containers, containerization-open-problems.
</div></section>
<section class="panel" id="training-collapse"><div class="doc"><h1 id="training-collapse-the-hardware-reasons-a-run-dies-or-diverges">Training collapse: the hardware reasons a run dies or diverges <a class=perma href="#training-collapse-the-hardware-reasons-a-run-dies-or-diverges" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
A production training run does not usually fail because of one dramatic fault; it fails because a hardware-induced perturbation crosses a threshold where the optimizer, the collective, or the checkpoint machinery can no longer absorb it. This document catalogues the hardware causes of training collapse — numerics/rounding, NaN/Inf, silent data corruption, communication failures, thermal/power, and the straggler/silent-degradation class — with the production censuses that quantify them and the detection machinery that contains them. Evidence: Llama 3 405B interruption table (arXiv 2407.21783), MegaScale (NSDI'24), AEGIS (OSDI'26, 35M GPU-hours), SDCs-in-the-Wild / SDCHUNTER (OSDI'26, ByteDance), ACL 2025 SDC study, IEEE Micro 2026 SDC study, TACC memory-error study, Meta SDC fleet tools, AWS HyperPod SDC guidance, NCCL/PyTorch watchdog diagnostics, and the precision-instability literature (attention entropy collapse, BF16 FlashAttention gradient blow-up, MX-format instabilities, quantization time-bomb spikes).

**AI-generated — may have errors.** Verify counts and thresholds against the cited primary sources.
