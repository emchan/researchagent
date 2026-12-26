# 3. Practical agent-discovery recipe (for this repo's workloads) [#](#3-practical-agent-discovery-recipe-for-this-repos-workloads)
- **Matrix the hardware axis:** vendor/SKU (NVIDIA/AMD/Hygon/CPU), page size, precision
(BF16/FP16/FP32/FP8/MXFP4/INT4), TP/batch/GPU-count, driver/firmware versions.

- **Differential oracle with thresholds:** run identical seeds/inputs across the matrix;
flag output divergence above a tolerance (L1-norm class); record per-precision flip-rate baselines so "different" is quantified, not vibes.

- **LLM-seeded targeted probes:** inject errata corpora + microarch knowledge into stimulus
generation (ISAAC/HeteroBugDetect pattern); fuzz-mutate LLM seeds (SearchSYS pattern).

- **Shape sweeps** to find accidental-invariance cliffs (sequence length/batch where FP
differences vanish or reappear — measurement warning from the margin-regularisation paper).

- **Correlate with telemetry:** EDAC/ECC counters, HBM row-remap events, throttle events,
NIC/DPU offload-path toggles; attribute divergences to hardware events, not just configs.

- **Cross-check errata:** suspected bug matches a vendor specification update → workaround +
flag; no match → report (vendor errata process / CVE).

- **Bisect and minimise:** agents bisect configuration axes (batch→TP→precision→vendor) and
minimise reproducer inputs, then re-verify on the golden reference model.

- **Keep evidence:** containers/sandboxes destroy state on teardown (see containerization
note) — snapshot or stream divergent inputs/outputs out of the sandbox before teardown.
