# appendix — moved deep-dive material

Top-level home for detailed chapters moved out of the `academy` overview track
(user directive 2026-12-24/25: "academy should be a brief overview for the
reader to get the gist of the topics, but not excessively detailed; reference
other portions where needed").

Current contents (filename order):

- `07-compilers-optimization-fusion.md` — compilers, MLIR dialects, fusion ceiling.
- `10-network-topologies-fat-tree-dragonfly-torus.md` — topology × collectives/MoE cost models.
- `11-gvisor-vs-user-mode-linux.md` — syscall-interception vs process-model isolation.
- `16-quantum-computing.md` — qubit intuition, error-correction milestones, crypto clocks.

Each academy chapter that moved here keeps a brief overview stub in
`academy/sources/` with the same number prefix; the stub points at the full
chapter here via `../appendix/index.html#<anchor>`.

Build: `python3 appendix/helpers/make_appendix_html.py` (from `appendix/`);
dated output copied to `index.html`. The generator is a sibling of
`academy/helpers/make_academy_html.py`; keep them in step when the academy
generator changes shape.

## Steering — user directives (append-only)

- 2026-12-24 (user batch D26): academy had grown too large; move quantum,
  gVisor, detailed network topology, compilers and kernel-academy detail out;
  create a top-level appendix for odds and ends and find homes for the moved
  topics. Executed 2026-12-25 for compilers/topologies/gVisor/quantum;
  kernel-academy detail split still pending (see BACKLOG D26).
