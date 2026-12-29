# Fleet scaling and capacity economics

How the cost of an agent fleet grows as load, batch, precision and parallelism change — and where
the capacity-planning breakpoints sit. This chapter is the qualitative companion to the quantified
tables elsewhere in the report; the numeric figures and their sources live in the fleet-economics,
cost-per-task and pricing chapters, and in the hardware sections.

## The shape of fleet cost

Fleet cost is not linear in tasks. Three regimes dominate:

1. **Idle / reserved regime.** At low load, cost is dominated by reserved capacity (instances held
   warm for latency). Marginal cost of an extra task is near zero until the pool saturates, so
   *effective* unit cost is high and flat-to-decreasing as load rises.
2. **Saturation regime.** Near pool saturation, queueing delay and retry overhead grow; marginal
   cost rises steeply and tail latency dominates. This is the regime where batch and queue policy
   matter most.
3. **Scale-out regime.** Beyond saturation, adding capacity is linear-ish in instances, but
   interconnect and memory bandwidth (not compute) set the ceiling for parallel agents; see the
   interconnect and memory chapters in [aihw](../aihw/index.html).

## What moves the curve

- **Precision.** Lower precision (FP8/FP4 paths) buys throughput per dollar but shifts the
  bottleneck to memory movement; the precision ladder and its bandwidth consequences are tracked in
  [aihw](../aihw/index.html) and [llm](../llm/index.html).
- **Batch and TP size.** Larger batch / tensor-parallel width amortises fixed cost per task but
  raises synchronization cost; the crossover is workload-dependent and is quantified in the
  [hwaccel](../hwaccel/index.html) kernel-family tables.
- **Isolation substrate.** Per-task isolation (sandbox vs container vs warm pool) trades security
  boundary against idle cost; see the isolation and sandbox chapters in
  [applications](../applications/index.html).
- **Retry and verification overhead.** Agent fleets pay for retries and verification; the cost of a
  failed attempt is part of cost-per-solved-task, not just cost-per-token.

## Capacity-planning breakpoints

The breakpoints that matter when sizing a fleet: pool saturation (queueing onset), precision/
throughput crossover, and isolation-per-task overhead. Each is workload-specific; the quantified
breakpoints and their sources are in the fleet-economics and cost-per-task chapters rather than
restated here, to keep a single source of truth for each figure.
