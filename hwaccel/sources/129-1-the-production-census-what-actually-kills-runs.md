# 1. The production census: what actually kills runs [#](#1-the-production-census-what-actually-kills-runs)
Llama 3 405B pre-training (16,384 H100s, 54-day snapshot): **466 job interruptions, 419 unexpected, ~78% confirmed/suspected hardware**; GPU-related issues are 58.7% of the unexpected set. That is a floor of **17.3% all-cause interruptions per GPU-year** — roughly one interruption every three hours at that scale — yet the team held >90% effective training time with manual intervention required only three times, because detection/restart was automated.

<div class="tablewrap">
| Component (Meta Table 5) | Count | % of 419 | Notes |
|---|---|---|---|
| Faulty GPU (incl. NVLink) | 148 | 30.1% | the largest single category |
| GPU HBM3 memory | 72 | 17.2% | ECC-correctable vs uncorrectable mix |
| Software bug | 54 | 12.9% | dependency/framework |
| Network switch/cable | 35 | 8.4% | physical layer |
| Host maintenance (unplanned) | 32 | 7.6% |  |
| GPU SRAM memory | 19 | 4.5% |  |
| GPU system processor | 17 | 4.1% |  |
| NIC | 7 | 1.7% |  |
| NCCL watchdog timeouts | 7 | 1.7% | the catch-all symptom class (§4) |
| Silent data corruption | 6 | 1.4% | counted separately from HBM3 faults |
| GPU thermal interface + sensor | 6 | 1.4% | temperature fluctuations affect throughput |
| SSD / PSU / chassis / IO board / CPU / system memory | 14 | 3.3% | the long tail |
</div>
Cross-checks: MegaScale (10k+ GPUs) found >90% of exceptions auto-detected/located/recovered, and identified **computational stragglers** — specific hosts taking ~10% longer on identical forward compute, consistently across experiments, i.e. hardware-inherent, not software; removing them recovered ~0.7% MFU. Epoch AI's reading of the same census: ~2,100 GPU-days (~50,000 GPU-hours) between failures at 16k-GPU scale. The lesson from both papers is the same: **the fault rate is a fact of life at scale; the surviving variable is mean-time-to-recovery, not fault avoidance.**
