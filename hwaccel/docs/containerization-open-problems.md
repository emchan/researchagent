# Agentic containerization: open problems, non-isolation benefits, snapshot debugging

Research note, 2026-12-22. Companion to [container-agent-path.md](container-agent-path.md)
and [dpu-ipu-nic-containers.md](dpu-ipu-nic-containers.md). Three questions: what remains
broken about containerizing agents; what containers buy beyond isolation; and whether
snapshotting helps debug hard race conditions.

## 1. Remaining problems with agentic containerization

1. **Isolation is not binary.** runc containers share the host kernel (kernel vuln = escape);
   gVisor implements a syscall subset (io_uring, perf counters, block-device mounts, KVM
   absent); microVM runtimes generally lack GPU/TPU sandbox support on surveyed platforms;
   side-channel mitigations (L1TF/MDS class) remain the host's responsibility in every model;
   CC protects data-in-use but not timing/power side channels.
2. **Density vs cold-start vs statefulness tension.** Agent sandboxes are bursty and
   high-density (microVM boot ~125 ms with kata-fc; gVisor faster cold start, lower memory),
   but agent *sessions* are long-lived and stateful while containers are ephemeral: no portable
   checkpoint format across runtimes (CRIU vs vendor snapshots), and GPU/RDMA/in-flight-device
   state is not checkpointable at all — so the stateful half of an agent has no portable home.
3. **GPU granularity and opacity.** Passthrough vs MIG vs vGPU vs CC bounce buffers changes
   both performance and timing; PPCIe claims NVSwitches exclusively for one CVM; CC encrypts
   payloads crossing PCIe, which also makes post-mortem inspection of GPU state harder
   (opaque ciphertext in shared bounce buffers).
4. **Network enforcement placement cost.** Card-as-enforcer models (BlueField zero-trust,
   Elba, IPU P4 offload) require every CNI feature to exist in the card's stack; card-as-node
   doubles patch surface and forces multi-arch images; offloaded policy moves races and
   telemetry into hardware pipelines containers cannot snapshot.
5. **Observability and evidence destruction.** Per-sandbox syscall interception (gVisor sentry)
   perturbs timing; ephemeral sandboxes destroy evidence on teardown (logs, core dumps, GPU
   state gone with the sandbox); distributed agent races span CPU/GPU/NIC with no unified trace
   correlation id across the three domains.
6. **Policy sprawl and supply chain.** Per-agent-class seccomp/LSM/network-policy matrices;
   mounted control sockets (docker.sock) inside agent sandboxes; sandbox image supply chain
   (base images, wheel indexes, model weights) unverified by default.
7. **Economics.** Per-sandbox overhead at agent density (memory per microVM, snapshot storage,
   cold-start SLA vs packing); token-economics closure requires per-sandbox metering that most
   stacks do not expose natively.
8. **Standards gaps.** OCI runtime spec has no portable accelerator-checkpoint or
   snapshot-format contract; agent frameworks pin vendor runtimes (kata-fc vs runsc vs QEMU)
   with different syscall/GPU semantics; "containerized secure agent" is not yet a portable
   contract across clouds.

## 2. What containers buy you other than isolation

1. **Reproducible environments.** Image = versioned build artifact: agent toolchain, wheel
   indexes, model weights pinned; removes the env-var/dependency class of nondeterminism and
   makes agent runs reproducible and rollback-able.
2. **Density and fast boot.** The economic substrate for bursty agent fleets: microVM ~125 ms,
   gVisor sub-second cold starts, high sandbox-per-node packing; spot/preemptible fleets become
   viable because any node can run any image.
3. **Resource governance.** cgroups CPU/memory/io limits give per-agent QoS and noisy-neighbor
   control inside one node — something VMs give coarsely and bare processes do not give at all.
4. **Immutable, declarative state.** Rootfs as contract: the same image runs on dev laptop,
   cluster, and edge; migration and disaster recovery are image pulls, not re-imaging.
5. **Fork/join and RL rollouts.** Sandbox snapshot/clone is the substrate for agent tree
   search, beam search over agent states, and RL environment reset/fork (snapshot → restore →
   diverge); without containers this state cloning is hand-rolled per framework.
6. **Blast-radius and supply-chain containment.** Minimal base images, signed images/SBOMs,
   least-privilege mounts: containment is a security posture, not just a boundary.
7. **Observability hooks.** Namespaces make inspection easy (nsenter, exec, per-sandbox logs);
   seccomp/audit/eBPF attach per sandbox; syscall-level visibility (gVisor sentry) is a
   debugging surface VMs lack.
8. **Metering and billing.** Per-sandbox accounting (CPU-seconds, GPU-seconds, egress) falls
   out of cgroups/device plugins — the unit the token-economy is billed in.

## 3. Do containers help debug hard race conditions with snapshotting?

**Partially — mostly not for interleaving bugs.**

- **What a snapshot gives you:** a frozen *state* (CRIU checkpoint of CPU/memory/process
  state). That helps state-dependent bugs (corrupted state, memory races that manifest as
  bad state) and post-mortem inspection if you snapshotted *before* the race (checkpoint →
  restore → inspect frozen state). It does **not** replay the scheduling interleaving: restore
  resumes from a state, not from a schedule, and races are timing-dependent by definition.
- **What containers give you for races, indirectly:** (a) reproducible environments remove the
  env-variable class of races; (b) you can spawn N identical sandboxes in parallel to *raise
  the reproduction rate* of rare races; (c) cgroup pinning/affinity stabilizes timing so races
  become reproducible; (d) gVisor sentry gives syscall-level tracing for post-mortem ordering
  analysis; (e) image pinning makes "works on my machine" races bisectable.
- **What containers do not give you:** deterministic replay of interleavings (that is record/
  replay territory: rr/Undo at syscall level, or eBPF-based sched tracing), GPU state checkpoint
  (none exist; CC ciphertext makes shared-memory inspection opaque), RDMA/in-flight network
  state (DPU/IPU-offloaded pipelines are outside the snapshot), and cross-domain race
  correlation (CPU race + NIC race + GPU race needs a trace-correlation layer no container
  runtime provides).
- **Verdict:** snapshotting is a *state* debugging tool and a *fork/join* substrate (RL
  rollouts, beam search), not an interleaving debugger. For true race hunting use record/
  replay (rr), syscall/sched tracing (sentry, eBPF), vendor GPU tools (cuda-gdb,
  compute-sanitizer, rocprof), and card-side telemetry — containers make those reproducible
  and dense, but the snapshot alone does not catch the race.

## Sources

- gVisor docs (Sentry syscall subset, agent sandboxing positioning); Kata Containers
  limitations + kata-fc boot ~125 ms (Agent Sandbox SIG); Docker Sandboxes security model
  (five isolation layers); CSA agent-runtime landscape 2026-10; GKE Agent Sandbox
  architecture requirements (gVisor-only GPU/TPU sandbox support).
- CRIU project docs (checkpoint/restore scope; TCP repair mode; device/GPU state not
  supported); NVIDIA CC docs (bounce-buffer opacity); BlueField/Elba/IPU enforcement
  placement costs (see [dpu-ipu-nic-containers.md](dpu-ipu-nic-containers.md)).
- rr/Undo record-replay; eBPF sched tracing; vendor GPU debug toolchains (cuda-gdb,
  compute-sanitizer, rocprof).
- Companion notes: [container-agent-path.md](container-agent-path.md),
  [dpu-ipu-nic-containers.md](dpu-ipu-nic-containers.md), [network-isolation.md](network-isolation.md).
