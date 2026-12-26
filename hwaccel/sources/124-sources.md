# Sources [#](#sources-6)
- gVisor docs (Sentry syscall subset, agent sandboxing positioning); Kata Containers
limitations + kata-fc boot ~125 ms (Agent Sandbox SIG); Docker Sandboxes security model (five isolation layers); CSA agent-runtime landscape 2026-10; GKE Agent Sandbox architecture requirements (gVisor-only GPU/TPU sandbox support).

- CRIU project docs (checkpoint/restore scope; TCP repair mode; device/GPU state not
supported); NVIDIA CC docs (bounce-buffer opacity); BlueField/Elba/IPU enforcement placement costs (see [dpu-ipu-nic-containers.md](docs/dpu-ipu-nic-containers.html)).

- rr/Undo record-replay; eBPF sched tracing; vendor GPU debug toolchains (cuda-gdb,
compute-sanitizer, rocprof).

- Companion notes: [container-agent-path.md](docs/container-agent-path.html),
[dpu-ipu-nic-containers.md](docs/dpu-ipu-nic-containers.html), [network-isolation.md](docs/network-isolation.html).
</div></section>
<section class="panel" id="hw-dependent-bugs"><div class="doc"><h1 id="software-bugs-that-only-manifest-on-certain-hardware--and-how-agents-find-them">Software bugs that only manifest on certain hardware — and how agents find them <a class=perma href="#software-bugs-that-only-manifest-on-certain-hardware--and-how-agents-find-them" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
Research note, 2026-12-22. Two questions: what classes of bug are invisible until the right silicon runs them; and how autonomous agents (LLM-driven fuzzing/differential testing/swarms) are now discovering them. Cross-links: [../../llm/sources/numerics-rounding-agent-dumber.md] (numerics side), [hygon-xpu.md](docs/hygon-xpu.html) (vendor GEMM divergence), [dpu-ipu-nic-containers.md](docs/dpu-ipu-nic-containers.html) (offload divergence), [containerization-open-problems.md](docs/containerization-open-problems.html) (evidence destruction).
