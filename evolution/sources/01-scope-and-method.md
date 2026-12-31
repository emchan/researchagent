# Chapter 1 — Scope and method: grounding disruptive paths in the stack

## Why this subproject exists

[`disruptive`](../../disruptive/index.html) answers *what might happen, when, and how
disruptive it could be*. That horizon view is necessarily speculative at the edges. **evolution**
answers the companion question: *what must be true, at which layer of the stack, for each path to
materialize?* It considers **all** projects — CPU, GPU, memory, interconnect, applications,
ecosystem — and uses their architectures and current challenges to put boundaries around what is
plausible. Evolution is the **bridge layer**: it takes the paths identified in `disruptive` and
grounds them in the concrete constraints catalogued by [`hwaccel`](../../hwaccel/index.html),
[`isagent`](../../isagent/index.html), [`aihw`](../../aihw/index.html),
[`tensorverify`](../../tensorverify/index.html), [`llm`](../../llm/index.html),
[`applications`](../../applications/index.html), and
[`agentic-ecosystem`](../../agentic-ecosystem/index.html).

Division of labour (canonical homes):

| Question | Canonical home |
|---|---|
| What might happen, when, how disruptive? | [`disruptive`](../../disruptive/index.html) |
| What must be true for it to happen (preconditions, boundaries)? | **evolution** (this project) |
| What do current architectures actually do? | hwaccel / isagent / aihw |
| What is correct / verified? | tensorverify |
| What are the basics? | [`academy`](../../academy/index.html) |

## The method: preconditions, not predictions

Every path in `disruptive` is decomposed into **preconditions** — statements about the world that
must hold for the path to be viable. A precondition is written so it can be **falsified or
confirmed by observation** (a shipping product, a standards revision, a price, a tape-out, a
grid interconnect queue). Preconditions are grouped by stack level:

1. **Compute** (CPUs, GPUs/accelerators, ISA evolution) — see Ch. 2.
2. **Memory** (HBM, pooled/disaggregated memory, KV tiering) — see Ch. 3.
3. **Interconnect** (scale-up, scale-out, optical, multi-datacenter, cabled PCIe/MCIO-MXIO) — see Ch. 4, Ch. 9.
4. **Applications & agents** (runtimes, agentic capacity, on-device) — see Ch. 5.
5. **Ecosystem & economics** (capital, energy, standards, supply chain) — see Ch. 6.

Ch. 7 combines the levels into per-path scenario tables and a **co-optimization matrix**: pairs of
layers that, if evolved together, unlock paths that neither unlocks alone.

## Boundaries and confidence

- Preconditions are labelled `verified` (observable today), `announced` (committed but
  unshipped), or `speculative` (plausible but unevidenced). Labels follow the shared
  [REPORTING.md](../../REPORTING.md) convention.
- Evolution does **not** re-score disruption; it borrows `disruptive`'s finding IDs and timeframes.
- Where `disruptive` already contains architecture-grounding content, evolution references it
  rather than duplicating it; content moved here is marked as moved in the per-project PROGRESS log.

## References

- Shared reporting convention: [REPORTING.md](../../REPORTING.md)
- Horizon scan (paths): [disruptive](../../disruptive/index.html)
- Foundation basics: [academy](../../academy/index.html)