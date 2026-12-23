# Network isolation at the container level: NVIDIA CPUs (Grace/Vera) + BlueField DPUs

Research note, 2026-12-22. Question: how do NVIDIA CPUs work with DPUs for network
isolation at the container level? Short answer: the host CPU (Grace/Vera class Arm)
is deliberately kept **off** the network data path; the DPU's embedded Arm subsystem
owns the NIC's embedded switch (eswitch) and enforces the isolation boundary, so
containers are isolated by hardware/policy on the DPU rather than by host-kernel
software the host CPU controls.

## 1. Two CPUs, two roles

- **Host CPU (Grace, or Vera in Rubin-class platforms):** the workload execution
  layer. NVIDIA's co-design framing (blog, 2026-07-16) is explicit: agentic workloads
  raise CPU demand (tool calls, parsing, orchestration), and the DPU "provides the
  infrastructure-processing layer around <host> CPU workloads, handling front-end
  networking, storage access, security and isolation, provisioning, policy, telemetry,
  and management."
- **DPU CPU (BlueField Arm cores; BlueField-4 integrates a Grace-class Arm die —
  64 Neoverse V2 cores @ 1.7 GHz per Hot Chips 2026 coverage):** the infrastructure
  layer. In DPU mode the embedded Arm subsystem (ECPF) *owns* the NIC resources and
  the data path; the host is a client of the network, not its operator.

## 2. Modes of operation decide who trusts whom

Per the BlueField BSP modes-of-operation table:

| Mode | Host trust | What it means for container isolation |
| --- | --- | --- |
| NIC mode | host-trusted | BlueField Arm cores inactive; device is a ConnectX-class adapter; isolation is host-kernel software only |
| DPU mode | host-trusted | Arm cores active (ECPF); all host↔network traffic passes through representors on the Arm subsystem ("slow path"); the DPU control plane manages NIC resources |
| Zero Trust (restricted) | host **restricted** | Arm cores active *and* enforce restrictions on the external host (host isolation): the DPU is the trust root; the host CPU cannot bypass the data path |

Container-level isolation in the strong sense (host untrusted) is the **Zero Trust /
restricted** mode: the DPU, not the host CPU, holds the isolation policy.

## 3. How a container's network is actually cut

- **Representors + ECPF (DPU mode):** ECPF controls the eswitch; every packet between
  host and fabric transits the Arm subsystem. The host CPU and containers see only
  simple unencapsulated, unencrypted packets — Geneve/VXLAN encap/decap, IPsec,
  encryption and NAT are offloaded to the DPU (Red Hat OpenShift case study: ~70% host
  CPU utilization reduction, freeing host CPU for tenant workloads).
- **Scalable functions (SF) per container/pod:** with the DOCA Platform Framework
  (DPF), a `DPUServiceInterface` declares an SF — a slice of the NIC — for a pod; DPF
  injects the Multus annotation and the SF resource into the pod spec, so the pod gets
  **its own network namespace plus its own NIC slice**, separate from the DPU's own
  stack ("off the host network" recipe, Sched 2026). Isolation per container is then
  enforced on the DPU eswitch (per-SF/VF policy), not in the host kernel.
- **Per-VPC VRF/VNI on every DPU (HBN, containerized Cumulus):** NVIDIA Infra
  Controller's network isolation gives each VPC its own VRF + dedicated VNI on every
  DPU hosting an instance in that VPC; L3 VXLAN/EVPN boundaries are enforced at the DPU
  without leaf-switch changes; floating blackhole routes prevent unauthorized upstream
  hairpinning; network security groups attach per VPC or per instance (instance NSG
  replaces inherited VPC NSG).
- **OVS-DOCA / DOCA Flow + Astra:** DOCA Flow programs traffic classification and ACLs;
  OVS-DOCA applies east-west policy on the DPU; BlueField Astra extends the same VPC
  policy across Scale-Out interfaces, so one policy model governs both paths (NVIDIA
  technical blog, 2026-08-24). On BlueField-4, ASTRA (Advanced Secure Trusted Resource
  Architecture) provides zero-trust tenant isolation with the DPU as "the trusted entity
  of the platform — a server in front of the server" (Hot Chips 2026).
- **Tenant binding at attach time:** DPF zero-trust recipes require two identities to
  agree (volume request carries a tenant ID; no match, no attach) — isolation extends
  beyond network to storage.

## 4. Why the pairing matters (and what it costs)

- The host CPU never owns the isolation boundary it is supposed to be contained by: in
  zero-trust mode the DPU restricts the host, so a compromised host kernel/container
  runtime cannot re-route or sniff its own isolation policy.
- Offload moves overlay/encryption/NAT work off the host CPU (the ~70% figure above),
  which is what makes Grace-class host CPUs spend their cycles on agent workloads
  instead of networking.
- Costs/caveats: the representor "slow path" transits the DPU Arm cores; BlueField-4's
  Arm cores run at 1.7 GHz (below Grace-server clocks per STH), so DPU-side policy
  processing is a budgeted resource; zero-trust mode restricts host management/debug
  paths by design.

## Sources

- See also: [container-agent-path.md](container-agent-path.md) — the full CPU→NIC→GPU path
  for containerized secure agents (sandbox substrates, bounce buffers, TDISP/IDE, attestation).
- BlueField BSP, "Modes of operation" (NIC / DPU / Zero Trust restricted) —
  https://networking-docs.nvidia.com/bsp/latest/modes-of-operation
- NVIDIA technical blog, "NVIDIA BlueField-4 Powers New Scale-In Network Infrastructure
  for Agentic AI Factories" (DOCA HBN, DOCA Flow, OVS-DOCA, Astra, VPC VRF/VNI), 2026-08-24.
- NVIDIA technical blog, "Scaling Agentic AI Factories Through Extreme Co-Design with
  NVIDIA BlueField" (Vera CPU + BlueField-4 roles), 2026-07-16.
- ServeTheHome, "NVIDIA BlueField-4 DPU at Hot Chips 2026" (Grace-class Arm in BF4,
  64× Neoverse V2 @ 1.7 GHz, ASTRA, "trusted entity of the platform"), 2026-08-25.
- NVIDIA Infra Controller docs, "Network isolation" (per-VPC VRF/VNI, blackhole routes, NSGs).
- NVIDIA technical blog, "Accelerating Cloud-Ready Infrastructure and Kubernetes with Red
  Hat OpenShift and the NVIDIA BlueField DPU" (OVS/OVN offload, ~70% host CPU reduction).
- Sched 2026, "From Kernel Module to DPU-Native: A Case Study in Offloading Storage onto
  SmartNICs" (DPF DPUService/DPUServiceInterface, SF-per-pod, Multus, tenant-ID attach).
- arXiv 2605.04842, "Communication Offloading on SmartNIC DPUs" (BF4 Grace-class DPU cores).
