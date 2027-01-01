# Hardware design
Agentic hardware design spans CPU/GPU/accelerator/FPGA/ASIC/SoC/chiplet work and hardware-software co-design. The benchmark cluster matured in 2026: **VerilogEval v2** and **RTLLM 2.0** (50 designs each, medium complexity), **CVDP**, and **ChipBench** are now evaluated together by formal-assurance work — LeanHardware (arXiv 2612.05355) covers 329 designs across all four using official testbenches plus Lean 4 proofs <span class="tag tag-reported">reported</span>. **RTL-BenchLS** claims 10,000+ formally verified tasks (arXiv 2606.08976); a synthesis-in-the-loop study evaluated 32 models on 202 Verilog tasks with five attempts each through a staged pipeline (Icarus Verilog syntax → …) <span class="tag tag-reported">reported</span> (arXiv 2603.11287).

Hardware design / Table 7 — benchmark comparison

<div class="tablewrap scrollmax freeze-first">
| Benchmark | Tasks / scale | Verification depth | What passing proves | Source |
|---|---|---|---|---|
| VerilogEval v1/v2 | 156/156/143 designs (10–50 LoC) | testbench pass | functional correctness on tested cases only | reported (Liu et al. 2023; CorrectRTL survey arXiv 2610.24977) |
| RTLLM v1.1/v2 | 50 designs each | testbench + synthesis | medium-complexity generation | reported (Lu et al., ASP-DAC) |
| CVDP / ChipBench | not captured here | varies | — | unverified (scale not checked this pass) |
| RTL-BenchLS | 10,000+ formally verified tasks | formal (Lean) | strongest claim in the cluster | reported (arXiv 2606.08976) |
| LeanHardware coverage | 329 designs across 4 benchmarks | testbenches + Lean 4 | intent→RTL with formal assurance | reported (arXiv 2612.05355) |
</div>
The critical distinction, repeated across sources: **HDL compilation ≠ functional correctness ≠ physical signoff**. No proof from one implies the others; timing/power/area (PPA), DRC/LVS, and tapeout readiness are separate evidence classes that benchmark pass rates do not establish. Generated-vs-hand-written baselines, unseen specs, and toolchain/version pinning belong in every evaluation record.

<div class="takeaways"><strong>Takeaways — hardware design</strong>

- The RTL benchmark cluster (VerilogEval/RTLLM/CVDP/ChipBench + RTL-BenchLS) now spans testbench to formal verification — record which depth each score represents.
- Compilation, functional correctness, and physical signoff are three different claims; never let one imply another.
- Never invent tapeout success, silicon measurements, PPA results, or formal proofs.
</div>
