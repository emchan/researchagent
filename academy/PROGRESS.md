# Academy — progress log

## 2026-12-13 — created (extracted from hwaccel)

- User direction: pull the Kernel Academy out of `hwaccel` and make it a separate
  crosscutting subproject covering GPU/CPU/LLM/AI basics at high-school to
  college-freshman level, as the foundation for the rest of `researchagent`; make it
  the **first** section; all subprojects refer to it and build on it; Feynman-style
  simple explanations as the crown-jewel explanation layer. Quantum computing added
  as its own chapter (AI/crypto/applications relations, big players by modality).
- Moved from hwaccel: `docs/academy.md` → `sources/98-kernel-academy.md`,
  `docs/academy/*.svg` (24 figures) → `assets/`, `helpers/make_academy.py` →
  `helpers/make_kernel_academy.py` (paths adapted: reads hwaccel kernels master
  table, emits `sources/98-*.md` + `assets/`).
- New basics chapters (hand-written, Feynman-style): 01 computers/CPUs,
  02 parallelism/GPUs, 03 numbers/linear algebra, 04 AI/ML, 05 LLMs,
  06 kernels/systems, 07 quantum computing.
- New generator `helpers/make_academy_html.py` (sidebar layout, shared reader
  theme/layout switchers, section-numbered figures/tables); README charter.
- hwaccel: Academy tab removed from the findings generator (link to `../academy/`),
  task 12 rewritten as the moved-academy cross-reference, static page link updated.
- 2026-12-19 (host): Ch 9/Ch 10 sources expanded on user request (§9.9–9.11 per-stage
  contracts, circuits, multi-sourcing; §10.9–10.12 Vortex functional units, dispatch,
  scheduler, memory/host path, multi-sourcing); academy/README.md curriculum rows updated;
  academy/index.html regenerated.
- 2026-12-23 (host): chapter 13 — agent harnesses, subagents, and swarms: harness's five
  responsibilities (loop control, tool schemas, context management, permissions/sandbox,
  persistence); subagent-as-process (context isolation, tens-of-thousands→1-2k token
  distillation, 25-thread cap, one-level delegation, 3-10x/15x token cost, capability-
  saturation threshold predicting 94% of SWE-bench/Terminal-Bench configurations); swarm
  topologies as systems patterns (handoff=exec, blackboard=shared memory, debate=RPC
  broadcast, pipeline=make); decision rule (single first, breadth not depth, isolation is
  the product, verifier beats consensus, budget before fork); curriculum table + note
  updated; index regenerated (15 chapters), gate 0 FAIL.
- 2026-12-23 (host): chapter 14 — network topology: fat tree, dragonfly, torus: topology-zoo
  table (direct vs indirect, routing, diameter, bisection scaling, production examples); topology→
  collective mapping (ring native on torus, all-to-all the torus weak spot, ECMP entropy paradox
  60.8% vs 2.5% Hedera, rail-optimized 91.0us zero-variance vs fat-tree 10.42x worst); training
  (rail alignment = NIC i on rail i leaf, SuperPOD SU arithmetic, PXN, Meta DCQCN→receiver-driven
  admission, oversubscription budget, parallelism→torus dimensions, hybrid AR 1ms vs 4.83s);
  MoE inference (two all-to-alls per block ~7KB, DeepEP/IBGDA GPU-initiated, hierarchical
  NVLink-first dispatch, EP-aware topology, INC-MoE in-network −33/43%, UBEP −52.4%, TP16EP2 vs
  TP2EP16 3.68-4.35x); other applications (HPC dragonfly/torus, embeddings N^(1/2)→N^(2/3),
  multi-tenancy Morphlux/RFold, reconfigurability frontier); curriculum row added; index
  regenerated (16 chapters), gate 0 FAIL.
