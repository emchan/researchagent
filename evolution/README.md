# evolution

> **Stack level — bridge (grounding layer):** evolution considers **all** projects and uses their
> architectures and challenges to consider how agents are likely to evolve at each layer of the
> stack (CPU, GPU, memory, interconnect, applications, ecosystem). While
> [`disruptive`](../disruptive/README.md) covers potential future paths, evolution grounds those
> paths in current architectures: for each scenario it states **what must be true** (e.g., optical
> requires very large data transfer volumes, limited shorelines, multi-datacenter cooperation;
> pooled memory requires memory prices staying high and large models dominating), and identifies
> where **co-optimization** can occur across layers.

> **Academy foundation:** New to the basics? Start with the [`academy`](../academy/README.md)
> subproject — Ch. 6 (kernels/systems) and Ch. 8 (networking/collectives) are the skim-first
> basics behind every boundary claim here.

## Directive (2026-12-14)

Add a new top-level topic called **evolution**. It considers all projects and uses their
architectures and challenges to consider how agents are likely to evolve at each layer of the
stack. While disruptive covers potential future paths, evolution grounds those paths in current
architectures: for each scenario, state what must be true (e.g., optical requires very large data
transfer volumes, limited shorelines, multi-datacenter cooperation; pooled memory requires memory
prices staying high and large models dominating). Identify where co-optimization can occur. Move
content from disruptive as needed.

## Boundary with disruptive (canonical homes)

- `disruptive` owns *what might happen, when, how disruptive* (horizon scan + scores).
- `evolution` owns *what must be true* for each path: preconditions per stack layer,
  co-optimization pairs, falsification watchlist.
- Content is referenced, not duplicated; anything moved from `disruptive` is re-homed
  rather than copied, and the boundary above is what keeps the two from drifting.

## Chapters

1. [01-scope-and-method.md](sources/01-scope-and-method.md) — scope, method, level map.
2. [02-compute-evolution.md](sources/02-compute-evolution.md) — CPU/GPU/accelerator paths + preconditions.
3. [03-memory-evolution.md](sources/03-memory-evolution.md) — HBM/pooling/tiering preconditions.
4. [04-interconnect-evolution.md](sources/04-interconnect-evolution.md) — scale-up/out/optical preconditions.
5. [05-applications-and-agents-evolution.md](sources/05-applications-and-agents-evolution.md) — agent-layer paths.
6. [06-ecosystem-economics.md](sources/06-ecosystem-economics.md) — capital/energy/standards.
7. [07-cooptimization-scenarios.md](sources/07-cooptimization-scenarios.md) — matrix + scenario boundaries.

## Deliverable

`evolution/index.html` (self-contained; shared Light/Dark/Auto + Sidebar/Tabs reader controls;
sidebar outline; back-link to root index; Academy pointer). Dated copy convention per
[REPORTING.md](../REPORTING.md).

## Cross-project references

- [academy](../academy/README.md) — foundation (Ch. 6, 8).
- [disruptive](../disruptive/README.md) — the paths being grounded.
- [hwaccel](../hwaccel/README.md), [isagent](../isagent/README.md), [aihw](../aihw/README.md) —
  architecture inventories the preconditions are written against.
- [tensorverify](../tensorverify/README.md) — correctness bar for quantized/verified paths.
- [llm](../llm/README.md), [applications](../applications/README.md),
  [agentic-ecosystem](../agentic-ecosystem/README.md) — application-layer preconditions.