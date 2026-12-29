# Spot, idle, and sandbox economics: the capacity lines of the bill

Token price is only the first line of an agent fleet's bill. This chapter prices the **capacity**
lines — spot/preemptible fleets, committed-use ladders, idle/warm capacity, and sandbox isolation —
with the same dated-source discipline as ch. 4–6. Where no public figure exists, the cell says
`[not-checked]` rather than inventing one.

## 7.1 Spot / preemptible mechanics by cloud

From the agentic-ecosystem Ch 17 spot-capacity table (vendor pricing pages accessed 2026-12-16,
recorded in `../agentic-ecosystem/sources/21-ch-17-orchestration-snapshots-and-scheduling.md` and
root PROGRESS.md):

| Cloud | Discount ceiling | Interruption mechanics | Resume posture | SLA |
|---|---|---|---|---|
| AWS Spot | up to 90% off on-demand | 2-minute interruption notice + earlier rebalance-recommendation signal; stop/hibernate option instead of terminate | snapshot/restore; EBS-backed state survives stop | none for spot capacity |
| GCP Spot (preemptible) | up to 91% off | notice duration configurable 120 s or 0 (default); shutdown best-effort ≤30 s; STOP/DELETE actions; GPUs-on-spot preempted by default; standard GPU VMs get 1 h maintenance notice | checkpoint to GCS/disk; GCP does not bill VM hours for preemptions <1 min after start | none |
| Azure Spot | up to 90% off PAYG | eviction on capacity reclamation or max-price exceedance; 30 s notice via scheduled events; Deallocate/Delete policies | checkpoint/restart from storage | none; no EA discount |

Snapshot/restore shape (agentic-ecosystem Ch 17, accessed 2026-12-16): a snapshot write ≈ guest RAM
per sandbox (a 4 GB unit → ~4 GB image); restore is tens of ms for minimal configs to seconds for
large images. For snapshot-resumable agents, interruption risk converts into a **cost term**
(checkpoint storage + wake latency), not a reliability failure — which is exactly why ch. 2's
"pause, don't idle" rule and replay/recovery storage (agentic-ecosystem Ch 40) belong in the same
economic argument.

Fleet-fit rule (ch. 2): benchmark-style batch workloads (thousands of independent runs) fit spot
fleets; interactive agent sessions with latency SLAs do not. Mixing them on one pool is the classic
self-inflicted SLA incident.

## 7.2 Committed-use ladders and chip-hour ownership

Two dated anchors for "what does a GPU-hour cost, committed vs elastic":

| Anchor | Figure | Source & date |
|---|---|---|
| Google TPU Ironwood ladder (per chip-hour, us-central1) | $12.00 on-demand / $8.40 1-yr / $5.40 3-yr | cloud.google.com/tpu/pricing, verified 2026-12-08 (agentic-ecosystem Ch 16) |
| SemiAnalysis AI Cloud TCO model — chip-hour ownership | GB200 NVL72 $1.86–2.21/chip-hr; B200 $1.95/GPU-hr; H200 $1.22/chip-hr | July 2026 pricing surveys (disruptive/sources/17-semiconductor-ai-analyst.md) |
| SemiAnalysis InferenceX — measured cost per M tokens, matched interactivity | GB200 NVL72 $0.073/M vs MI300X $0.50 (DeepSeek R1, 37 tok/s/user); GB300 NVL72 $0.12/M vs GB200 $0.28/M (DeepSeek-V4-Pro, 27 tok/s/user) | InferenceX platform, as reported in disruptive/sources/17 |
| NVIDIA enterprise TCO analysis (April 2026), citing the InferenceX numbers | B200 $0.02/M on GPT-OSS-120B; GB300 $0.04/M on DeepSeek-R1 | vendor adoption of an independent analyst model (disruptive/sources/17) |
| Managed inference endpoints (cross-provider spread) | frontier ~$2–8/M in, $12–40/M out; DeepSeek V4.1 Flash $0.15–0.30 off-peak | agentic-ecosystem Ch 10 buyer survey, list prices Nov 2026 (reported; internals unverified) |

Reading: the ladder shape (on-demand → 1-yr → 3-yr ≈ 1.0 → 0.7 → 0.45 of on-demand for the TPU
anchor) is the committed-use version of the spot discount — both sell the same thing (tolerance for
uncertainty) at different horizons. The ch. 4 matrix shows the same shape at the token level
(batch 0.5× everywhere).

## 7.3 Idle, warm pools, and CPU density

- **Idle GPUs are the largest waste line in agent fleets** `[not-checked]` — no public fleet-level
  figure exists; the claim is structural (ch. 2 cost stack). The lever is utilization: warm pools
  trade idle cost for tail latency; spot trades reliability for ~60–80% discount (ch. 2, from the
  spot mechanics above).
- **Pause, don't idle.** An agent that is not producing tokens should not hold a warm sandbox:
  snapshot/restore turns idle GPU-seconds into object-store bytes. Break-even = wake-up latency vs
  idle rate; for latency-insensitive workloads pause-always wins (ch. 2).
- **CPU density → sandboxes per dollar.** Sandbox hosts are CPU-bound (syscall-heavy workloads see
  1.2–3× syscall latency under gVisor-class containment `[not-checked]`); higher core density per
  dollar moves the isolation-per-task cost down. The agentic-ecosystem Ch 11 compute table carries
  the current CPU options (Xeon 6+ Clearwater Forest up to 288 E-cores; EPYC 9965 192 cores;
  Graviton5 192 cores — reported specs).
- **DPU/IPU offload** changes the idle-GPU line by moving collectives/storage work off the host
  (hwaccel dpu-ipu-nic-containers notes; ch. 2 references hwaccel ch. 162).

## 7.4 Levers that would move these prices (structural)

Stated as ch. 1 requires — what changes, direction, what breaks; no invented magnitudes:

| Lever | Mechanism | Direction | What breaks / risk |
|---|---|---|---|
| Larger accelerator memory per device | fewer devices per model shard → fewer interconnect hops per token | ↓ cost/token at fixed utilization | memory-capacity cliffs force re-parallelization; see aihw memory chapters |
| Higher CPU density (sandbox hosts) | more sandboxes per dollar of host | ↓ per-sandbox cost | syscall-heavy workloads pay containment latency |
| Batch utilization | fill the 0.5× async tier (ch. 6) | ↓ blended token price | latency tolerance is the price |
| Quantization (FP8/FP4 paths) | more throughput per device | ↓ $/token | accuracy per task class; ch. 1 precision ladder |
| Spot fleets for resumable agents | 60–91% off capacity ceilings (7.1) | ↓ capacity cost | interruption handling becomes a cost term (checkpoints, wake latency) |
| Cache/recompute policy | prefix stability → 0.025×–0.1× reads (ch. 6) | ↓ input bill | cache churn pays write premiums |
| Model routing (small model for easy tasks) | tier mix per task difficulty | ↓ blended price | misrouted hard tasks pay the retry tax twice (ch. 3) |
| Replay/recovery storage | retry tax → storage cost | ↓ effective retry cost | storage growth; usually a good trade (ch. 2) |

## References

- agentic-ecosystem Ch 10/11/16/17 (buyer survey, compute table, TPU ladder, spot-capacity table —
  accessed/verified 2026-12-08 and 2026-12-16 as recorded there); disruptive/sources/17
  (SemiAnalysis TCO/InferenceX figures); hwaccel ch. 162 (DPU/IPU offload).
- `[not-checked]` wherever no public figure exists (idle-GPU waste share, syscall containment
  overhead, escalation cost).
