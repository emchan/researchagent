# appendix — moved deep-dive material

Top-level home for detailed chapters moved out of the `academy` overview track
(user directive 2026-12-24/25: "academy should be a brief overview for the
reader to get the gist of the topics, but not excessively detailed; reference
other portions where needed").

Current contents (filename order):

- `07-compilers-optimization-fusion.md` — compilers, MLIR dialects, fusion ceiling.
- `09-networking-and-collectives.md` — networking, collective operations, worked examples.
- `10-network-topologies-fat-tree-dragonfly-torus.md` — topology × collectives/MoE cost models.
- `11-gvisor-vs-user-mode-linux.md` — syscall-interception vs process-model isolation.
- `14-textbook-cpus-mips-riscv.md` — textbook CPUs: MIPS/RISC-V encodings, pipeline, extensions.
- `15-open-source-gpu-vortex.md` — textbook open-source GPU: Vortex ISA + execution model.
- `16-quantum-computing.md` — qubit intuition, error-correction milestones, crypto clocks.
- `17-hardware-memory-tagging.md` — Arm MTE vs x86 MTT hardware memory tagging.

Chapters moved from the academy overview track are kept whole here (the brief
overview stubs were removed when this appendix matured); `academy/README.md`
points readers here and to `hwaccel` for the Kernel Academy track.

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
