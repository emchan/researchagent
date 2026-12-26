# 1. Two CPUs, two roles [#](#1-two-cpus-two-roles)
- **Host CPU (Grace, or Vera in Rubin-class platforms):** the workload execution
layer. NVIDIA's co-design framing (blog, 2026-07-16) is explicit: agentic workloads raise CPU demand (tool calls, parsing, orchestration), and the DPU "provides the infrastructure-processing layer around <host> CPU workloads, handling front-end networking, storage access, security and isolation, provisioning, policy, telemetry, and management."

- **DPU CPU (BlueField Arm cores; BlueField-4 integrates a Grace-class Arm die —
64 Neoverse V2 cores @ 1.7 GHz per Hot Chips 2026 coverage):** the infrastructure layer. In DPU mode the embedded Arm subsystem (ECPF) *owns* the NIC resources and the data path; the host is a client of the network, not its operator.
