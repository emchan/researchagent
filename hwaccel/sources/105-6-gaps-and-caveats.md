# 6. Gaps and caveats [#](#6-gaps-and-caveats)
- gVisor implements a syscall subset (io_uring, perf counters, block mounts absent) —
agent tooling that needs them pushes to Kata/Firecracker.

- GPU+gVisor support is platform-specific (GKE sandbox pods); microVM runtimes generally
lack GPU/TPU sandbox support on the platforms surveyed.

- Bounce buffers add a copy+crypto hop; TDISP/IDE removes it but requires device+platform
support (PCIe IDE, TDISP-capable GPU).

- Side-channel mitigations remain the host's responsibility in every model; CC protects
data-in-use, not timing/power side channels.

- PPCIe claims NVSwitches exclusively for one CVM — multi-tenancy on Hopper HGX under CC
trades fan-out for isolation.
