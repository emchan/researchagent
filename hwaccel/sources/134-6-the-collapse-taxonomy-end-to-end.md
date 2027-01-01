# 6. The collapse taxonomy, end to end [#](#6-the-collapse-taxonomy-end-to-end)
<div class="tablewrap">
| Collapse mode | Hardware cause | Signal | Containment |
|---|---|---|---|
| Hard hang | link flap, dead NIC, crashed rank, starved dataloader | NCCL watchdog timeout (catch-all) | flight recorder, per-rank log diff, SeqNum comparison, node replacement |
| Slow crawl | straggler GPU/host, throttling, ECN/PFC misconfig | MFU drop, one rank 10% slower | heat-map/timeline traces (MegaScale), suspect-communication ranking, port counters |
| NaN / Inf loss | uncorrectable memory, overflow in low-precision format, SDC in a MAC lane | non-finite gradient/loss | per-step non-finite check, loss scaling, format choice (bf16/fp32 master) |
| Loss spike → divergence | SDC, quantization bias, attention entropy collapse, LR×β₂ interaction | loss excursion, gradient-norm spike | AdaGC-style adaptive clipping, entropy-stable attention, precision mid-training change, DMR/SDC hunting |
| Silent quality decay | SDC drifting weights to a different optimum | none in-loss; eval degradation only | self-equivalence detection, workload-replay hunting (SDCHUNTER), continuous fleet testing |
| Checkpoint poisoning | corrupted write + consistent checksum | none until resume | end-to-end checksums, redundant checkpointing, resume-from-known-good |
</div>
**The unifying observation:** every collapse mode above is a *threshold* phenomenon — the hardware perturbation (bit flip, rounding bias, flap, droop) is absorbed by the optimizer, the collective, or the checkpoint machinery until it isn't. The production answer is never "prevent faults" (17.3% per GPU-year is the floor); it is **detect fast, contain locally, restart cheap, and hunt the defective unit with the workload that exposed it.** The detection hierarchy that works mirrors the memory hierarchy: cheap continuous sensing at the compute boundary (self-equivalence, non-finite checks), expensive verification lazily (DMR, replay), and fleet-level continuous testing because SDCs emerge *after* burn-in.
