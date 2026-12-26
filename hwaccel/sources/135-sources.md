# Sources [#](#sources-8)
- Llama 3 Herd of Models (arXiv 2407.21783): Table 5 interruption census (466/419/78%/58.7%);
straggler tools; NVLink load/store stall observation; NCCL flight recorder usage; >90% effective training time, 3 manual interventions.

- MegaScale (NSDI'24): >90% auto-detected/recovered exceptions; computational stragglers (~10%
slower hosts, 0.7% MFU recovery); NIC flapping; CUDA-event timers + heat-map/timeline diagnostics.

- Epoch AI, "Hardware failures won't limit AI scaling" (2024): 2,100 GPU-days/failure arithmetic.- AEGIS (OSDI'26): 3.5×10⁷ GPU-hours, 18 SDC incidents/13 GPUs, 0.86% overhead, 3/18 observable;
cSensor-cVerifier; self-equivalence detection.

- SDCs in the Wild / SDCHUNTER (OSDI'26, ByteDance): 23 defective GPUs characterized; aging;
data-dependent/unit-specific; microbenchmarks miss >60%; 40 incidents mitigated; days→<1h debug.

- Understanding SDC in LLM Training (ACL 2025): different optima/weight drift; loss spikes on some
unhealthy nodes; full weight corruption in worst cases.

- Connecting SDC impact with training characteristics (IEEE Micro 2026): LR/β₂ dependence; NaN on
larger models; gradient-bounds mitigation limits.

- Memory Error Impact on Deep Learning Training (TACC 2023): 0.61–1.76% of SDCs cause training
failure; >75% of catastrophic ones detectable next iteration.

- Cores that don't count (HotOS'21): mercurial cores; ephemeral computational errors; call to action.- Meta engineering: Fleetscanner / Ripple / Hardware Sentinel (41% better than testing-based);
in-production vs opportunistic coverage (70% in 15 days vs 6 months; last 30% only opportunistic).

- SEVI (ASPLOS'26): 78T test rounds; vector-instruction SDC patterns; ABFT detection 88–100% at
1.35% overhead. PinDrop (IEEE 2026): 0.035% lifetime SDC machines; 0.0024%/quarter emergence.

- SpareTrain (ICLR'26): DMR via activation checkpointing + idle GPU time; 3–14% overhead.- XLA SDC checker (OpenXLA): non-deterministic-outcome + NaN/Inf detection on TPU.- AWS HyperPod SDC guidance (2026-11): the check-boundary table; tensor-core MAC-lane SDC; three
distributed checks; node replacement.

- Adept.ai, "The Adventure of the Errant Hardware" (2023): 1000-second timing signature; ECC counters
silent; machine replacement → weeks clean.

- PyTorch flight recorder blog (2026-03); NCCL troubleshooting/diagnostics docs (NCCL_RUN_DIAGNOSTICS,
P2P checks, perfquery/ibdiagnet); CoreWeave NCCL error guides (dataloader starvation first; vendor err 249 vs 129; 3-bit NCCL_IB_RETRY_CNT truncation); NVIDIA ConnectX triage guide; judayakah NCCL hang four-signatures; baregpu NCCL/IB debugging guide; Polyaxon K8s NCCL timeout guide.

- Meta RoCE at scale (SIGCOMM'24) + Engineering at Meta (2024-08): fragmentation >30% degradation;
ECMP reassignment collisions; 1:2 under-subscription; DCQCN→receiver-driven admission.

- Precision-instability literature: Variance Sensitivity Induces Attention Entropy Collapse (EMNLP
2025); Broken Symmetry in BF16 Attention (arXiv 2609.34272); WL-PTT (ICLR 2026, flash-attention low-precision rounding bias); Characterization and Mitigation of Training Instabilities in Microscaling Formats (arXiv 2506.20752, ~1,000 models); The Role of Quantization in Loss Spikes (arXiv 2610.38277, time-bomb spikes); Spike No More (arXiv 2312.16903, shortcut/LN gradient explosion); Small-scale proxies for large-scale training instability (ICLR 2024, logit growth, qk-layernorm); AdaGC (arXiv 2502.11034, spikes converge at optimizer moment contamination); Hugging Face debugging docs (bf16→fp16 NaN loss; DeepSpeed OVERFLOW!).

- Cross-links: llm numerics note (non-associativity, flip rates, batch invariance);
hw-dependent-bugs-agent-discovery.md (taxonomy + agent discovery); academy Ch 14 (topology → collective cost); academy Ch 08 (networking/collectives); applications bug-lifecycle (n-day backporting); aihw (silicon layer).
</div></section>
<section class="panel" id="snippets"><div class="doc"><h1 id="snippets-2">Snippets <a class=perma href="#snippets-2" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
**AI-generated — may have errors.** Source-grounded, annotated snippet atlas for the `hwaccel` subproject, produced 2026-12-08/09 from the 33+ repositories cloned under `git-repos/` (also reachable as `hwaccel/git-repos/`). Every code block below was extracted verbatim from a working tree at the commit named in its provenance line; line ranges are 1-based inclusive. Excerpts shortened from the original file are marked `abridged`; nothing is reconstructed. Claims are tagged `verified` (read in source at the named commit), `reported` (upstream comment/doc says so), `inferred` (reasoned from source structure), `unverified`, `not-checked`, or `no-snippet-found`. Canonical cross-references: [`kernels.md`](docs/kernels.html) (kernel-family × backend master table), [`findings.md`](docs/findings.html) (686 optimization/bug findings), [`collectives.md`](docs/collectives.html), [`drivers.md`](docs/drivers.html), the root [Academy](../academy/index.html), and the `tensorverify` / sibling projects. This document does not duplicate those canonical tables; it adds per-snippet mechanism + annotation.
