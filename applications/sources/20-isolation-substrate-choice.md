# Isolation substrate per application type — runc/Docker vs gVisor vs Firecracker/Kata (quantified)
Three isolation substrates compete for every application in this book: <b>Docker/runc</b>
(namespaces+cgroups, shared host kernel), <b>gVisor</b> (user-space kernel intercepting ~68 of the
host's ~400 syscalls), and <b>hardware-virtualized microVMs</b> (Firecracker/Kata/Cloud Hypervisor).
Public benchmarks agree on the shape of the trade: runc is the baseline (cold start 0.22–0.61 s,
idle 5–12 MiB); gVisor starts at parity but charges <b>per syscall</b> (getpid 62→830 ns under KVM
platform; 5.2× on a 1M-byte 1-byte-dd syscall loop; 5.8–10.6× on nginx/Redis round-trips) while
leaving compute-bound work nearly free (1.00–1.41×); Firecracker keeps syscalls at ~native
(dd loop 1.66 s vs 1.74 s host; getpid 805 vs 831 ns) and boots in <125 ms with <5 MiB VMM
overhead and ~150 VMs/s per host, but caps block I/O near 13k IOPS (4 kB reads +49 µs at QD1,
128 kB I/O >2× latency) and pays ~2.6 s of file unpacking per microVM block device. Full-cycle
p50 for a create-run-teardown sandbox: host 0.041 s, bubblewrap 0.043, runc 0.422, gVisor 0.491,
Firecracker 0.716, Kata+CLH 1.60–3.44 s (AgentConnect, 2026-12).

<div class="tablewrap scrollmax freeze-first">
| Application type | Recommended substrate | Quantified basis (public sources) | When to choose the other |
|---|---|---|---|
| Coding agents / SWE-bench-style evals (untrusted generated code, process-spawn heavy) | MicroVM per task (Firecracker; Kata+CLH acceptable) | Agent work is fork/exec+git churn: gVisor charges 7.1× on 50 process spawns, 3.5× on git commit, 1.9× on agent command replay; Firecracker keeps syscalls ~native (getpid 805 vs 831 ns) and snapshot-restore at 5 ms gives per-trial reset | gVisor if you must stay on one host kernel and accept 2–7× on spawn-heavy paths; runc only for trusted in-house code behind approvals |
| Terminal-Bench / benchmark harnesses (reproducibility-critical) | MicroVM per trial, snapshot-fork reset | Snapshot+copy-on-write fork pins the start state byte-identical across trials (PandaStack); container-per-task with pinned digests is defensible but shared volumes/caches reintroduce leakage | Docker per task with pinned image digests + disabled network where harness fidelity allows (Terminal-Bench/Harbor default is container-per-task) |
| Customer support / financial risk (long-running, latency-SLO, syscall-dense network) | runc/Docker with host hardening (or gVisor only for untrusted multi-tenancy) | gVisor costs 5–12× on syscall-dense service paths: nginx 4,700 vs 41,762 req/s wrk, p99 34 vs 2.7 ms; Redis ~30% of runc throughput; runc itself is only 32% slower than native (HotCloud19) | gVisor/Kata when tenants are untrusted and the SLO can absorb 5–12× on network syscalls |
| Verification scoring / kernel optimization / AgentKernelArena (GPU + compile-heavy) | Docker with GPU device passthrough (CDI) | Compute-bound work is substrate-agnostic (gVisor 1.00–1.41×; Firecracker guest CPU >95% of bare metal); GPU passthrough is mature for containers, VFIO/SR-IOV for VMs (Firecracker GPU support limited) | microVM where kernel-level escape risk from generated kernels outweighs GPU-passthrough friction |
| Finding security bugs / adversarial samples (hostile input) | Hardware-virtualized microVM (Firecracker/Kata) | Guest kernel separation is the only boundary a hostile sample cannot syscall into; gVisor shrinks the surface (~400→68 syscalls) but still shares the host kernel; runc weakest | gVisor where host-kernel tools (perf/BPF) must keep working inside the sandbox — note gVisor breaks perf/BPF/io_uring anyway |
| Medical / deep research (compliance-driven multi-tenancy) | gVisor or microVM per tenant; runc only inside a trusted single tenant | Overhead is acceptable for these profiles: compile 1.15×, many-small-files tie (1.03×), idle 48.6 vs 11.5 MiB PSS | runc where compliance permits single-tenant deployment and syscall density is high |
</div>
**Takeaways — isolation substrate choice**

- The substrate choice tracks the <b>syscall profile</b> of the application, not its label: spawn/syscall-churn workloads pay on gVisor, syscall-dense network services pay hardest there, compute-bound work pays nowhere.
- Firecracker wins on boundary strength per millisecond (<125 ms boot, <5 MiB overhead, 150 VMs/s, 5 ms snapshot restore) but its serial block-I/O path (≈13k IOPS) disqualifies I/O-heavy per-task storage patterns.
- For this repo's own podman goal-mode runs (runc-equivalent containers on a shared kernel) the census above argues for a microVM step-up only when running <b>hostile</b> generated code; trusted in-house research code stays on containers by design.

**Sources:**
[Firecracker NSDI 2020](https://files.usenix.org/s3fs-public/cdn/nsdi20-paper-agache.pdf);
[Firecracker SPECIFICATION.md](https://github.com/firecracker-microvm/firecracker/blob/main/SPECIFICATION.md);
[AgentConnect agent-sandbox bench (2026-12)](https://www.agentconnect.md/blog/agent-sandbox-microVM-benchmarks/);
[gVisor vs Kata vs runc medians (2026-11)](https://computingforgeeks.com/gvisor-vs-kata-containers-vs-runc);
[gVisor isolation cost (2026-11)](https://lucassantanna.ca/writing/benchmarking-gvisor-isolation-cost);
[agent-sandbox-bench ablations](https://github.com/AshrithaG/agent-sandbox-bench);
[coding-agent isolation costs (2026-10)](https://efraingaray.com/en/blog/sandbox-agentes-runc-gvisor-kata);
[gVisor at Ant (syscall interception cost)](https://gvisor.dev/blog/2021/12/02/running-gvisor-in-production-at-scale-in-ant);
[gVisor case study (HotCloud19)](https://files.usenix.org/s3fs-public/cdn/hotcloud19-paper-young.pdf);
[gVisor attack-surface tour (2026-04)](https://www.mtclinton.com/posts/a-tour-of-the-gvisor-front);
[microVM snapshot harness (PandaStack)](https://www.pandastack.ai/blog/microVM-llm-agent-terminal-benchmark-harness).
