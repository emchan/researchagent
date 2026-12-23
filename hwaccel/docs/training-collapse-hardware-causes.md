# Training collapse: the hardware reasons a run dies or diverges

A production training run does not usually fail because of one dramatic fault; it fails because a
hardware-induced perturbation crosses a threshold where the optimizer, the collective, or the
checkpoint machinery can no longer absorb it. This document catalogues the hardware causes of
training collapse — numerics/rounding, NaN/Inf, silent data corruption, communication failures,
thermal/power, and the straggler/silent-degradation class — with the production censuses that
quantify them and the detection machinery that contains them. Evidence: Llama 3 405B interruption
table (arXiv 2407.21783), MegaScale (NSDI'24), AEGIS (OSDI'26, 35M GPU-hours), SDCs-in-the-Wild /
SDCHUNTER (OSDI'26, ByteDance), ACL 2025 SDC study, IEEE Micro 2026 SDC study, TACC memory-error
study, Meta SDC fleet tools, AWS HyperPod SDC guidance, NCCL/PyTorch watchdog diagnostics, and the
precision-instability literature (attention entropy collapse, BF16 FlashAttention gradient blow-up,
MX-format instabilities, quantization time-bomb spikes).

**AI-generated — may have errors.** Verify counts and thresholds against the cited primary sources.

## 1. The production census: what actually kills runs

Llama 3 405B pre-training (16,384 H100s, 54-day snapshot): **466 job interruptions, 419 unexpected,
~78% confirmed/suspected hardware**; GPU-related issues are 58.7% of the unexpected set. That is a
floor of **17.3% all-cause interruptions per GPU-year** — roughly one interruption every three hours
at that scale — yet the team held >90% effective training time with manual intervention required only
three times, because detection/restart was automated.

| Component (Meta Table 5) | Count | % of 419 | Notes |
| --- | --- | --- | --- |
| Faulty GPU (incl. NVLink) | 148 | 30.1% | the largest single category |
| GPU HBM3 memory | 72 | 17.2% | ECC-correctable vs uncorrectable mix |
| Software bug | 54 | 12.9% | dependency/framework |
| Network switch/cable | 35 | 8.4% | physical layer |
| Host maintenance (unplanned) | 32 | 7.6% | |
| GPU SRAM memory | 19 | 4.5% | |
| GPU system processor | 17 | 4.1% | |
| NIC | 7 | 1.7% | |
| NCCL watchdog timeouts | 7 | 1.7% | the catch-all symptom class (§4) |
| Silent data corruption | 6 | 1.4% | counted separately from HBM3 faults |
| GPU thermal interface + sensor | 6 | 1.4% | temperature fluctuations affect throughput |
| SSD / PSU / chassis / IO board / CPU / system memory | 14 | 3.3% | the long tail |

Cross-checks: MegaScale (10k+ GPUs) found >90% of exceptions auto-detected/located/recovered, and
identified **computational stragglers** — specific hosts taking ~10% longer on identical forward
compute, consistently across experiments, i.e. hardware-inherent, not software; removing them
recovered ~0.7% MFU. Epoch AI's reading of the same census: ~2,100 GPU-days (~50,000 GPU-hours)
between failures at 16k-GPU scale. The lesson from both papers is the same: **the fault rate is a
fact of life at scale; the surviving variable is mean-time-to-recovery, not fault avoidance.**

## 2. Numerics and rounding: when arithmetic itself destabilizes training

Hardware precision choices are not neutral — the rounding behavior of the arithmetic unit changes the
optimization dynamics, and several failure modes are *arithmetically induced*, not merely exposed by
hardware:

- **Attention entropy collapse** (EMNLP 2025): softmax attention's variance sensitivity makes
  attention probabilities concentrate on single tokens; the concentration grows the attention
  probability matrix norm ‖P‖_F, which explodes gradients and diverges the loss. Entropy-stable
  attention (QK-LayerNorm, ReLU-kernel attention) prevents it. Attention logit growth is quadratic
  in parameter norms (small-scale-proxy study, ICLR 2024): instabilities reproduce at small scale
  under high LR, so they are arithmetically predictable, not bad luck.
- **BF16 FlashAttention gradient blow-up** (arXiv 2609.34272): training healthy for 25B tokens, then
  gradient norm grows a thousandfold and loss ends 0.2 nats above FP32 attention — *without a single
  NaN*. Two causes: a fused multiply-add in the forward softmax (an extreme-input NaN case never fixed
  in FA-3), and a broken conservation law — the softmax score gradient sums to zero along every row,
  so the query gradient is blind to where the keys sit as a group; rounding that sum to BF16 leaves a
  nonzero residue that leaks the mean key into the gradient, and the leak grows exactly as late
  training makes keys large and attention sharp. Recomputing two layers' attention backward in FP32
  removes almost all excess gradient.
- **Low-precision bias accumulation** (WL-PTT ICLR 2026): flash attention in low precision produces
  catastrophic loss explosion via two intertwined effects — emergence of similar low-rank attention
  representations and compounding *biased* rounding errors; a minimal modification to the attention
  rounding mitigates it. MX-format study (~1,000 models, 2×10¹⁷–4.8×10¹⁹ FLOPs): quantization of
  layer-norm affine parameters and a small fraction of activations introduces multiplicative gradient
  bias that triggers runaway divergence at larger compute scales; instabilities avertable/delayable by
  changing precision schemes mid-training.
- **Quantization time-bomb spikes** (arXiv 2610.38277): delayed, terminal divergences after prolonged
  training, preceded by rapidly growing quantization error in the LM head — output-logit growth is the
  common precursor of loss spikes across cause classes.
- **Overflow mechanics**: fp16 training needs dynamic loss scaling (DeepSpeed's scaler raises
  `OVERFLOW!` when it cannot find a scale that avoids overflow); bf16-trained checkpoints reused in
  fp16 contexts produce NaN loss (Hugging Face debugging docs); TPU-trained models commonly hit this
  on GPU. The general rule: the format's exponent range decides whether overflow is a scale-tuning
  problem (fp16+loss-scaling, bf16) or a structural one (fp8/mx without careful scaling).

**Why this matters for "hardware" collapse:** the arithmetic unit's rounding mode, accumulation
width, and fused-op ordering are hardware decisions (tensor cores accumulate in fp32 but multiply in
the input format; FMA contraction is a hardware/compiler choice). A run that diverges on one backend
and not another is often diverging on *rounding*, not on a fault — see the llm numerics note
(`llm/sources/numerics-rounding-agent-dumber.md`) for the
non-associativity/flip-rate side of the same coin.

## 3. Silent data corruption: the fault class with no error signal

SDC is hardware producing a wrong-but-plausible result with no exception, no ECC syndrome, no Xid:

- **Where it lives**: manufacturing-defect marginal transistors and aging, most often in a
  multiply-accumulate lane of a tensor core — exactly the hardware model training hammers. Marginal
  circuits compute correctly most of the time and wrong only under stress: high temperature, voltage
  droop, or specific operand patterns. The arithmetic path has **no ECC or parity** (unlike memory),
  so a wrong result (4.0001 vs 4.0000) is never flagged and flows through activations and gradients
  into every replica's weights (AWS HyperPod guidance).
- **Why existing checks miss it** (AWS table): ECC guards memory, not wrong math; Xid errors fire only
  when the GPU detects a fault (SDC by definition raises none); DCGM deep health checks run on idle
  nodes outside your job; NVLink/PCIe/EFA checksums verify bytes arrived as sent, not that they were
  computed correctly; a poisoned-but-consistent checkpoint checksums fine. **The only check that
  catches SDC is checking the result of the computation itself.**
- **Production censuses**: AEGIS (OSDI'26) over 3.5×10⁷ GPU-hours found 18 SDC incidents / 13 faulty
  GPUs at 0.86% overhead — and **only 3 of 18 manifested as observable training failures** (e.g.
  unexpected NaN loss); the rest were silent, masked by normal loss fluctuation. SDCs-in-the-Wild
  (OSDI'26, ByteDance) characterized 23 SDC-defective GPUs: SDCs are **not confined to new hardware**
  (they arise from aging), are **highly data-dependent and unit-specific** (devices passing general
  stress tests fail under specific training input data), and standard ECC/thermal protections do not
  capture logic-level bit flips; synthetic microbenchmarks miss >60% of defective devices. Their
  SDCHUNTER replays the exact training workload+data that triggered failure: 40 incidents mitigated,
  offline debug time from days to under one hour, occurrence rates from 100% down to 0.000001%.
  PinDrop (IEEE 2026): 0.035% of tested machines suffer ≥1 SDC in their lifetime; ~0.0024% of
  machines *begin* failing each quarter beyond burn-in — SDCs emerge long after deployment, so
  continuous testing is a requirement, not a launch checklist. Meta's fleet experience: in-production
  (Ripple) testing detects 70% of corruptions in ~15 days vs ~6 months for opportunistic testing,
  but the last 30% are only findable opportunistically — both methods needed. SEVI (ASPLOS'26):
  78T test rounds found undocumented vector-instruction SDC patterns; algorithm-based fault tolerance
  detects 88–100% of SDC machines at 1.35% overhead. TACC: only 0.61–1.76% of SDCs cause training
  failure, but >75% of the catastrophic ones are detectable in the next iteration's loss.
- **Manifestations**: bit flips in memory; wrong computations; loss spikes; NaN; persistent parameter
  divergence (models on unhealthy nodes converge to *different optima* — ACL 2025: pretraining loss
  curves look similar while weights drift; fine-tuning on some unhealthy nodes fully corrupts
  weights); anomalous loss spikes that invalidate checkpoints (SDCs-in-the-Wild Fig. 4–5). SDC impact
  correlates with training stability: at stable hyperparameters (LR 5e−4, β₂ 0.95) SDC has minimal
  final-loss impact; at larger LR or β₂ it degrades final loss and can cause divergence (IEEE Micro
  2026) — i.e. **the same fault is benign on a stable run and catastrophic on an aggressive one.**
- **Timing signature**: Adept.ai's field experience — if an error is going to occur it usually
  happens within the first 1,000 seconds of a run, rarely within 10,000, almost never after; replacing
  the machine and restarting produced weeks without NaN. (Their countermeasure hunt found ECC counters
  showing nothing unusual — the corruption was in an unprotected compute path.)
- **Detection/mitigation machinery**: self-equivalence detection exploiting *inherent* redundancy
  (FlashAttention recomputes forward intermediates in backward; activation recomputation) — AEGIS's
  cSensor-cVerifier split; Dual Modular Redundancy made cheap by repurposing activation checkpointing
  and idle GPU time (SpareTrain, ICLR 2026: full DMR at 3–14% overhead vs unprotected training);
  XLA SDC checker (non-deterministic-outcome detection + NaN/Inf flags on TPU); Meta Fleetscanner /
  Ripple / Hardware Sentinel (41% better than testing-based methods, test- and architecture-agnostic,
  kernel-space exception analytics); AWS HyperPod's three distributed checks (non-finite gradient
  check per step, rank→node mapping, node replacement); ByteDance SDCHUNTER (exact-workload replay).

## 4. Communication failures: the hang that is not one fault

Collective communication converts any single-rank problem into a whole-job symptom, and the symptom
class is deliberately vague:

- **The NCCL watchdog timeout is a catch-all**: anything that makes a rank wait indefinitely on a
  collective — CPU-side hang, GPU hang, CUDA deadlock, invalid collective arguments, mismatched
  collectives across ranks, hardware/network faults, even a starved dataloader — surfaces as the same
  "Watchdog caught collective operation timeout" error (PyTorch blog). The most common cause in
  practice is **data/storage starvation on one rank**, not the fabric (CoreWeave's diagnostic order
  puts dataloader starvation first). NCCL itself provides no built-in error checking; misuse hangs
  indefinitely on the GPU.
- **Diagnosis order that works**: read the *other* ranks' logs first (the real failure usually printed
  earlier on one rank than the timeout on the rest); compare per-rank logs to find the divergent
  collective via `SeqNum`; check `ibstat` for a port at lower width/speed than neighbors (this is the
  whole answer more often than any tuning knob); size-sweep with `all_reduce_perf -b 8 -e 8G -f 2`
  and compare busbw against link speed (a curve collapsing at one size is a different fault from a
  flat low curve); on RoCE, an ECN/PFC mismatch between NIC and switch looks exactly like a hang under
  load and perfect when idle.
- **Physical-layer signatures**: `vendor err 249` = actively flapping link (up/down during the run);
  `vendor err 129` = transport retries exhausted — and `NCCL_IB_RETRY_CNT` lives in a 3-bit hardware
  register (max 7): a common setting of 16 is silently truncated to **zero retries**, making a healthy
  fabric look broken. Rising `SymbolErrorCounter`/`LinkDownedCounter` (perfquery) point at cables/optics;
  MegaScale's NIC flapping (down for seconds, then up) caused training stalls and speed drops; Meta's
  RoCE evolution: fragmented rack allocation degraded training >30%, ECMP reassignment after a link
  failure collided flows fabric-wide, and the durable fixes were uplink over-provisioning + routing
  evolution + **abandoning DCQCN tuning in favor of receiver-driven traffic admission inside the
  collective library** (SIGCOMM'24) — the network stopped being the congestion manager.
- **Stragglers**: even a single slow GPU slows thousands (Llama 3); MegaScale's ~10%-slower hosts were
  hardware-inherent (consistent across experiments) and removable; Llama 3 built tools to prioritize
  suspect communications from selected process groups — investigating a few top suspects usually found
  the straggler. NVLink failures are especially nasty: NVLink transfers are load/store ops issued by
  CUDA kernels, so a failed remote GPU or link manifests as **stalled load/store with no error code**
  (Llama 3).
- **The diagnostic stack**: PyTorch NCCL flight recorder (circular buffer of collective metadata +
  stack traces, auto-exported on watchdog/heartbeat timeout — used pervasively in Llama 3); NCCL
  active diagnostics (`NCCL_RUN_DIAGNOSTICS=1`: P2P checks, transport validation at communicator
  init, before app traffic — a failure then points at the system, not the app); `ibdiagnet` fabric-wide
  topology/routing/error scan; NVIDIA ConnectX triage guides (isolate failure domain: controlled
  endpoint-to-endpoint RDMA test → reduce workload → fabric triage).

## 5. Thermal, power, and the environment

- **Thermal interface + sensor faults** are a distinct interruption category (6/419 in Llama 3);
  temperature fluctuations affect throughput (qbitai's reading of the same table: "气温波动都会影响
  吞吐量"). H100-class 700W parts under liquid cooling make the thermal path a first-class failure
  domain, not an environment footnote.
- **Voltage droop / di/dt** is the physical mechanism behind marginal-circuit SDC (§3): a defective
  MAC lane computes correctly at nominal voltage and wrong under droop or specific operand patterns —
  which is why SDC is data- and temperature-dependent and why idle-node health checks miss it.
- **Power supply / chassis / IO expansion board** faults are the long tail (14/419) — individually
  rare, collectively non-zero, and the reason fleet managers track them per-component rather than
  per-vendor.
- **Cosmic rays / radiation** induce transient faults in SRAM/DRAM (SDCs-in-the-Wild's causal list);
  ECC + page retirement/row remapping handle the memory class; the compute class (tensor-core lanes)
  has no such protection, closing the loop back to §3.

## 6. The collapse taxonomy, end to end

| Collapse mode | Hardware cause | Signal | Containment |
| --- | --- | --- | --- |
| Hard hang | link flap, dead NIC, crashed rank, starved dataloader | NCCL watchdog timeout (catch-all) | flight recorder, per-rank log diff, SeqNum comparison, node replacement |
| Slow crawl | straggler GPU/host, throttling, ECN/PFC misconfig | MFU drop, one rank 10% slower | heat-map/timeline traces (MegaScale), suspect-communication ranking, port counters |
| NaN / Inf loss | uncorrectable memory, overflow in low-precision format, SDC in a MAC lane | non-finite gradient/loss | per-step non-finite check, loss scaling, format choice (bf16/fp32 master) |
| Loss spike → divergence | SDC, quantization bias, attention entropy collapse, LR×β₂ interaction | loss excursion, gradient-norm spike | AdaGC-style adaptive clipping, entropy-stable attention, precision mid-training change, DMR/SDC hunting |
| Silent quality decay | SDC drifting weights to a different optimum | none in-loss; eval degradation only | self-equivalence detection, workload-replay hunting (SDCHUNTER), continuous fleet testing |
| Checkpoint poisoning | corrupted write + consistent checksum | none until resume | end-to-end checksums, redundant checkpointing, resume-from-known-good |

**The unifying observation:** every collapse mode above is a *threshold* phenomenon — the hardware
perturbation (bit flip, rounding bias, flap, droop) is absorbed by the optimizer, the collective, or
the checkpoint machinery until it isn't. The production answer is never "prevent faults" (17.3% per
GPU-year is the floor); it is **detect fast, contain locally, restart cheap, and hunt the defective
unit with the workload that exposed it.** The detection hierarchy that works mirrors the memory
hierarchy: cheap continuous sensing at the compute boundary (self-equivalence, non-finite checks),
expensive verification lazily (DMR, replay), and fleet-level continuous testing because SDCs emerge
*after* burn-in.

## Sources

- Llama 3 Herd of Models (arXiv 2407.21783): Table 5 interruption census (466/419/78%/58.7%);
  straggler tools; NVLink load/store stall observation; NCCL flight recorder usage; >90% effective
  training time, 3 manual interventions.
- MegaScale (NSDI'24): >90% auto-detected/recovered exceptions; computational stragglers (~10%
  slower hosts, 0.7% MFU recovery); NIC flapping; CUDA-event timers + heat-map/timeline diagnostics.
- Epoch AI, "Hardware failures won't limit AI scaling" (2024): 2,100 GPU-days/failure arithmetic.
- AEGIS (OSDI'26): 3.5×10⁷ GPU-hours, 18 SDC incidents/13 GPUs, 0.86% overhead, 3/18 observable;
  cSensor-cVerifier; self-equivalence detection.
- SDCs in the Wild / SDCHUNTER (OSDI'26, ByteDance): 23 defective GPUs characterized; aging;
  data-dependent/unit-specific; microbenchmarks miss >60%; 40 incidents mitigated; days→<1h debug.
- Understanding SDC in LLM Training (ACL 2025): different optima/weight drift; loss spikes on some
  unhealthy nodes; full weight corruption in worst cases.
- Connecting SDC impact with training characteristics (IEEE Micro 2026): LR/β₂ dependence; NaN on
  larger models; gradient-bounds mitigation limits.
- Memory Error Impact on Deep Learning Training (TACC 2023): 0.61–1.76% of SDCs cause training
  failure; >75% of catastrophic ones detectable next iteration.
- Cores that don't count (HotOS'21): mercurial cores; ephemeral computational errors; call to action.
- Meta engineering: Fleetscanner / Ripple / Hardware Sentinel (41% better than testing-based);
  in-production vs opportunistic coverage (70% in 15 days vs 6 months; last 30% only opportunistic).
- SEVI (ASPLOS'26): 78T test rounds; vector-instruction SDC patterns; ABFT detection 88–100% at
  1.35% overhead. PinDrop (IEEE 2026): 0.035% lifetime SDC machines; 0.0024%/quarter emergence.
- SpareTrain (ICLR'26): DMR via activation checkpointing + idle GPU time; 3–14% overhead.
- XLA SDC checker (OpenXLA): non-deterministic-outcome + NaN/Inf detection on TPU.
- AWS HyperPod SDC guidance (2026-11): the check-boundary table; tensor-core MAC-lane SDC; three
  distributed checks; node replacement.
- Adept.ai, "The Adventure of the Errant Hardware" (2023): 1000-second timing signature; ECC counters
  silent; machine replacement → weeks clean.
- PyTorch flight recorder blog (2026-03); NCCL troubleshooting/diagnostics docs (NCCL_RUN_DIAGNOSTICS,
  P2P checks, perfquery/ibdiagnet); CoreWeave NCCL error guides (dataloader starvation first; vendor
  err 249 vs 129; 3-bit NCCL_IB_RETRY_CNT truncation); NVIDIA ConnectX triage guide; judayakah NCCL
  hang four-signatures; baregpu NCCL/IB debugging guide; Polyaxon K8s NCCL timeout guide.
- Meta RoCE at scale (SIGCOMM'24) + Engineering at Meta (2024-08): fragmentation >30% degradation;
  ECMP reassignment collisions; 1:2 under-subscription; DCQCN→receiver-driven admission.
- Precision-instability literature: Variance Sensitivity Induces Attention Entropy Collapse (EMNLP
  2025); Broken Symmetry in BF16 Attention (arXiv 2609.34272); WL-PTT (ICLR 2026, flash-attention
  low-precision rounding bias); Characterization and Mitigation of Training Instabilities in
  Microscaling Formats (arXiv 2506.20752, ~1,000 models); The Role of Quantization in Loss Spikes
  (arXiv 2610.38277, time-bomb spikes); Spike No More (arXiv 2312.16903, shortcut/LN gradient
  explosion); Small-scale proxies for large-scale training instability (ICLR 2024, logit growth,
  qk-layernorm); AdaGC (arXiv 2502.11034, spikes converge at optimizer moment contamination);
  Hugging Face debugging docs (bf16→fp16 NaN loss; DeepSpeed OVERFLOW!).
- Cross-links: llm numerics note (non-associativity, flip rates, batch invariance);
  hw-dependent-bugs-agent-discovery.md (taxonomy + agent discovery); academy Ch 14 (topology →
  collective cost); academy Ch 08 (networking/collectives); applications bug-lifecycle (n-day
  backporting); aihw (silicon layer).