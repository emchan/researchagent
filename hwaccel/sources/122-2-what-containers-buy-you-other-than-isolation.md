# 2. What containers buy you other than isolation [#](#2-what-containers-buy-you-other-than-isolation)
- **Reproducible environments.** Image = versioned build artifact: agent toolchain, wheel
indexes, model weights pinned; removes the env-var/dependency class of nondeterminism and makes agent runs reproducible and rollback-able.

- **Density and fast boot.** The economic substrate for bursty agent fleets: microVM ~125 ms,
gVisor sub-second cold starts, high sandbox-per-node packing; spot/preemptible fleets become viable because any node can run any image.

- **Resource governance.** cgroups CPU/memory/io limits give per-agent QoS and noisy-neighbor
control inside one node — something VMs give coarsely and bare processes do not give at all.

- **Immutable, declarative state.** Rootfs as contract: the same image runs on dev laptop,
cluster, and edge; migration and disaster recovery are image pulls, not re-imaging.

- **Fork/join and RL rollouts.** Sandbox snapshot/clone is the substrate for agent tree
search, beam search over agent states, and RL environment reset/fork (snapshot → restore → diverge); without containers this state cloning is hand-rolled per framework.

- **Blast-radius and supply-chain containment.** Minimal base images, signed images/SBOMs,
least-privilege mounts: containment is a security posture, not just a boundary.

- **Observability hooks.** Namespaces make inspection easy (nsenter, exec, per-sandbox logs);
seccomp/audit/eBPF attach per sandbox; syscall-level visibility (gVisor sentry) is a debugging surface VMs lack.

- **Metering and billing.** Per-sandbox accounting (CPU-seconds, GPU-seconds, egress) falls
out of cgroups/device plugins — the unit the token-economy is billed in.
