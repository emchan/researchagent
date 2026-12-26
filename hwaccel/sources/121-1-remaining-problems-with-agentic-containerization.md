# 1. Remaining problems with agentic containerization [#](#1-remaining-problems-with-agentic-containerization)
- **Isolation is not binary.** runc containers share the host kernel (kernel vuln = escape);
gVisor implements a syscall subset (io_uring, perf counters, block-device mounts, KVM absent); microVM runtimes generally lack GPU/TPU sandbox support on surveyed platforms; side-channel mitigations (L1TF/MDS class) remain the host's responsibility in every model; CC protects data-in-use but not timing/power side channels.

- **Density vs cold-start vs statefulness tension.** Agent sandboxes are bursty and
high-density (microVM boot ~125 ms with kata-fc; gVisor faster cold start, lower memory), but agent *sessions* are long-lived and stateful while containers are ephemeral: no portable checkpoint format across runtimes (CRIU vs vendor snapshots), and GPU/RDMA/in-flight-device state is not checkpointable at all — so the stateful half of an agent has no portable home.

- **GPU granularity and opacity.** Passthrough vs MIG vs vGPU vs CC bounce buffers changes
both performance and timing; PPCIe claims NVSwitches exclusively for one CVM; CC encrypts payloads crossing PCIe, which also makes post-mortem inspection of GPU state harder (opaque ciphertext in shared bounce buffers).

- **Network enforcement placement cost.** Card-as-enforcer models (BlueField zero-trust,
Elba, IPU P4 offload) require every CNI feature to exist in the card's stack; card-as-node doubles patch surface and forces multi-arch images; offloaded policy moves races and telemetry into hardware pipelines containers cannot snapshot.

- **Observability and evidence destruction.** Per-sandbox syscall interception (gVisor sentry)
perturbs timing; ephemeral sandboxes destroy evidence on teardown (logs, core dumps, GPU state gone with the sandbox); distributed agent races span CPU/GPU/NIC with no unified trace correlation id across the three domains.

- **Policy sprawl and supply chain.** Per-agent-class seccomp/LSM/network-policy matrices;
mounted control sockets (docker.sock) inside agent sandboxes; sandbox image supply chain (base images, wheel indexes, model weights) unverified by default.

- **Economics.** Per-sandbox overhead at agent density (memory per microVM, snapshot storage,
cold-start SLA vs packing); token-economics closure requires per-sandbox metering that most stacks do not expose natively.

- **Standards gaps.** OCI runtime spec has no portable accelerator-checkpoint or
snapshot-format contract; agent frameworks pin vendor runtimes (kata-fc vs runsc vs QEMU) with different syscall/GPU semantics; "containerized secure agent" is not yet a portable contract across clouds.
