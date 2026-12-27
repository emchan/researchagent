# Agent fleet economics: what a running agent costs beyond tokens

Token price is the visible cost; the fleet is where the money actually moves. This chapter prices the
**non-token** components of an agent fleet: sandbox/isolation cost, idle-and-cold-start cost,
queueing cost, and the retry tax, with the same evidence discipline as the price source
(`[not-checked]` where a vendor does not publish).

## 2.1 Cost stack of one agent run

| Layer | What it bills for | Typical magnitude | Who pays | Notes |
|---|---|---|---|---|
| Tokens (input/output/cache) | Model inference | See price source | Operator or customer | Cache read is 5-25× cheaper than fresh input; KV reuse is the first-order lever |
| Sandbox / isolation | gVisor/UML/Kata/Firecracker overhead, snapshot/restore | ~0 CPU-idle cost per paused sandbox; syscall-heavy workloads see 1.2-3× syscall latency `[not-checked]` | Operator | Paused sandboxes are near-free storage; resumed sandboxes pay wake-up latency, not compute |
| Idle / warm pool | Reserved capacity kept warm for latency SLAs | Idle GPUs are the single largest waste line in agent fleets `[not-checked]` | Operator | Warm pools trade idle cost for tail-latency; spot fleets trade reliability for ~60-80% discount |
| Queueing | Wait time converted to money (human escalation, SLA credits) | Unbounded; becomes the dominant term at scale | Operator | Queueing theory, not pricing, sets the cost floor once utilization > ~70% |
| Retry tax | Failed attempts: re-runs, rollback, crash-dump replay | 1.2-4× attempts on hard tasks `[not-checked]` | Operator or customer | Replay/recovery (agentic ch. 40) converts retry cost into storage cost — usually a good trade |
| Verification | Sanitizer runs, test harnesses, human review | Bounded per task class | Operator | Verification is the cost that makes benchmark scores trustworthy |

## 2.2 Fleet-shape decisions that move the bill

1. **Pause, don't idle.** An agent that is not producing tokens should not hold a warm sandbox:
   snapshot/restore turns idle GPU-seconds into object-store bytes. The break-even is wake-up
   latency vs idle rate; for latency-insensitive workloads pause-always wins.
2. **Spot for throughput, on-demand for latency.** Benchmark-style batch workloads (thousands of
   independent PoC runs) fit spot fleets; interactive agent sessions do not. Mixing them on one
   pool is the classic self-inflicted SLA incident.
3. **Isolation is a per-run tax you can amortize.** gVisor-class containment per run (agentic ch. 42)
   costs syscall latency but enables fleet scale and multi-tenancy; containers alone are cheaper
   per run but cap the fleet's blast radius at the host kernel.
4. **The retry tax is an economics input, not a bug.** Replay/recovery storage (agentic ch. 40) is
   cheaper than recompute; teams that skip it pay the retry tax twice.

## References

- agentic-ecosystem ch. 40 (crash dumps, replay, recovery), ch. 42 (isolation vs benchmarks).
- agentomics price source (tokens), hwaccel ch. 162 (DPU/IPU offload changes the idle-GPU line).
- `[not-checked]` where no public fleet cost data exists.
