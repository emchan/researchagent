# BlueField vs Intel IPU vs AMD NICs with agentic containers

Research note, 2026-12-22. How the three infrastructure vendors' NIC/DPU/IPU products
attach to containerized (agent) workloads, and what each vendor's Kubernetes story is.
Common frame first, then per vendor, then the agentic mapping.

## 0. Three deployment models (vendor-neutral)

1. **Host-trusted offload:** host runs CNI + policy engine; the card only accelerates the
   datapath. Weakest isolation (compromised host reprograms rules).
2. **Card-as-enforcer:** policy control plane runs on the card's Arm complex; host kernel
   and tenant code only see the VFs/SFs they are given. Strongest isolation; every CNI
   feature must exist in the card's stack.
3. **Card-as-Kubernetes-node:** the card's Arm cores join the cluster as an arm64 node
   running infra daemonsets. Clean separation; doubles patch surface; multi-arch images
   become mandatory.

## 1. NVIDIA BlueField (DPU)

- Modes decide trust: NIC mode (host-trusted adapter), DPU mode (ECPF owns eswitch; host
  traffic transits representors on the Arm cores), **Zero Trust / restricted** (host CPU
  itself restricted — card is the trust root). See [network-isolation.md](network-isolation.md).
- Container attachment: CNI (often SR-IOV-based) hands pods VFs or scalable functions
  (SFs); representors attach to an OVS bridge on the card; **DOCA Platform Framework**
  manages DPU images/services from the Kubernetes API (DPUService / DPUServiceInterface
  declare SF slices per pod; Multus annotation injected into pod specs).
- Policy: HBN (containerized Cumulus) gives per-VPC VRF + dedicated VNI on every card;
  OVS-DOCA/DOCA Flow program east-west ACLs; Astra extends VPC policy to scale-out
  interfaces; zero-trust mode makes the host unable to bypass its own isolation.
- Agentic fit: per-agent-container egress/ingress policy enforced off-host; P/D-
  disaggregated inference pods land in per-VPC VRFs; NVLink/RoCE fabric for multi-node
  agent training; BlueField-4 pairs a Grace-class Arm die with ConnectX-9 (800G).

## 2. Intel IPU

- **IPU E2000** (first ASIC IPU; co-designed with Google; TSMC 7nm; 200G; 16 Arm Neoverse
  cores + LPDDR4): programmable match-action (P4) packet pipeline, RDMA, NVMe-oF storage
  offload; mesh fabric between network processor and Arm cores instead of PCIe.
- **IPDK (IPU Programming Development Kit)** + **k8s-infra-offload** recipe: P4 dataplane
  plugin offloads **Calico CNI** rules to IPU/DPU/FPGA targets; *Infra Manager* + *Infra
  Agent* daemonsets receive CNI config over a secure gRPC channel and program the P4
  pipeline — cluster config is applied **from the secure IPU, away from the worker CPU
  cores where tenant pods run** (this is the "card-as-enforcer" model, K8s-native).
- **OpenShift DPU Operator** + **OPI (Open Programmable Infrastructure)** vendor-agnostic
  API: daemonset on worker nodes interfaces with the IPU daemon; manages IPU workload
  lifecycle Kubernetes-natively; demonstrated with F5 NGINX reverse proxy on IPU (E2100)
  for confidential-AI pod access.
- Agentic fit: infrastructure functions (LB, NAT, network policy, storage transport) moved
  off tenant cores; IPU as enforcement point for agent-cluster network policy; RDMA/NVMe-oF
  for distributed agent training/storage.

## 3. AMD's NIC solution (Pensando)

- **Pensando DPU family:** Capri (1st gen) → **Elba** (2nd gen, 2×200 Gb/s line rate,
  source-code compatible with Capri): stateful firewall, security groups, stateless/reflexive
  ACLs, IPsec/TLS/DTLS termination, NAT/PAT, NVMe-oF + RDMA storage, SR-IOV for workload
  isolation — the "card-as-enforcer" product (IBM Cloud bare-metal single-tenant isolation
  uses Elba with Ubuntu Core/Snaps; policy engine outside tenant reach).
- **Pensando Pollara AI NIC** (the "AMD AINIC"): the RoCE/RDMA fabric NIC for AI clusters
  (Pollara 400); VFs split via SR-IOV carry GPU-to-GPU RDMA (MI355X VM passthrough case:
  Pollara 400 VFs in VMs for RoCE; AMD ATS enables P2P DMA GPU↔NIC across a shared PCIe
  switch even when both are VM-passthrough).
- **AMD Network Operator** (K8s operator, ROCm ecosystem): manages AMD AINIC lifecycle —
  dynamic kernel driver build/install, Multus secondary CNIs (**Host-Device CNI** moves PF/VF
  interfaces into pod netns preserving IPs; SR-IOV CNI; RDMA CNI), RDMA monitoring, rollbacks.
- So AMD's container story splits: **Pollara + Network Operator** for the AI/RoCE fabric and
  per-pod interface attachment; **Elba** as the enforcement DPU (tenant isolation, security
  groups in hardware). AMD does not ship a BlueField-DPF-style SF-per-pod framework in the
  same shape; Host-Device CNI + SR-IOV VFs play that role.

## 4. Agentic-container mapping (all three)

| Need | NVIDIA | Intel | AMD |
| --- | --- | --- | --- |
| Per-agent-container net attach | VF/SF via DPF + Multus | VF via CNI + P4 offload | PF/VF via Host-Device / SR-IOV CNI + Multus |
| Egress/policy enforcement off-host | OVS-DOCA/DOCA Flow, HBN VRF/VNI, zero-trust mode | IPU P4 pipeline (Calico offload), DPU Operator | Elba stateful firewall/security groups in hardware |
| Host untrusted | Zero-trust (restricted) mode | infra config applied from IPU away from worker cores | Elba enforcer model (policy engine outside tenant reach) |
| Agent RDMA fabric | RoCE/NVLink (BF4: CX-9 800G) | IPU RDMA + NVMe-oF | Pollara RoCE (ATS P2P DMA) |
| K8s lifecycle | DPF / GPU Operator | DPU Operator + OPI | AMD Network Operator |
| P/D disaggregation | per-VPC VRF/VNI superpods | IPU-enforced VPC boundaries | Elba VPC/security groups + Pollara fabric |

Agent workloads are bursty, sandbox-heavy, multi-tenant: the enforcement question ("who owns
the network namespace and the policy?") is the same in all three stacks; the vendors differ in
where the policy engine lives (host kernel vs card Arm complex vs separate arm64 node) and in
how containers attach (VF/SF vs P4-offloaded Calico vs Host-Device CNI PF/VF moves).

## 5. Agent protection: NVIDIA Vera + BlueField-4/Sentry vs Intel IPU + OpenShell/TDX

- **NVIDIA OpenShell reference architecture** (announced GTC Berlin 2026): agents and their
  harnesses/tool-use run on **Vera CPUs**; **BlueField-4 DPUs sit on the node's only path to
  the model**, running **NVIDIA Sentry** (built on DOCA) in a hardware-isolated trust domain
  *outside the agent's reach*: in-silicon enforcement of agent-to-model policy with
  millisecond quarantine, memory introspection via DOCA DMA (zero-copy reads of host-memory
  snippets without host agents), DOCA Argus runtime integrity, DOCA Vault zero-trust file
  access, DOCA Flow policy at line rate. Vera is the agent-execution layer; BlueField-4 is the
  enforcement layer — the split the co-design blog states explicitly.
- **Intel's equivalent stack**: the **IPU E2100** carries root-of-trust, secure boot and
  inline IPSec per packet (infrastructure NIC enforcement), and the **Intel Agent Toolkit**
  adopts **NVIDIA OpenShell** as an optional component: OpenShell is the declarative-YAML
  policy runtime (supervisor in every sandbox) providing default-deny egress at
  program/host/method/path granularity, endpoint-bound credentials the agent never holds, and
  decision logs independent of the agent's own account. On Intel, Kubernetes nodes run as
  **TDX confidential VMs** so data-in-use is encrypted and isolated from host/hypervisor
  *while OpenShell's enforcement runs unchanged inside the CVM*.
- **Comparison**: both vendors put the enforcement point outside the agent's reach, but the
  placement differs — NVIDIA in DPU silicon on the I/O path (BlueField-4/Sentry as an
  independent hardware domain, Vera as agent CPU); Intel in host-side policy runtime
  (OpenShell supervisor) + TDX CVM memory boundary + IPU/P4 network enforcement. The Vera
  CPU's counterpart in the Intel pairing is the Xeon host running TDX CVMs; the DPU's
  counterpart is the IPU (infrastructure NIC) plus the OpenShift DPU Operator for lifecycle.
- **Container/agent mapping**: gVisor/Kata/microVM sandboxes (see academy ch 12 and
  container-agent-path) run on Vera or on TDX-CVM hosts; egress and per-container policy are
  enforced by BlueField-4/Sentry or IPU/OpenShell independently of the sandbox runtime, so a
  compromised sandbox cannot relax its own restrictions.

## Sources

- NVIDIA Open Agent Safety Platform blog (2026-09-28); Inside NVIDIA Sentry blog (2026-10-21);
  OpenShell reference architecture newsroom (2026-10-21); DOCA in-silicon security blog
  (2026-06-01); Intel Agent Toolkit + OpenShell newsroom (2026-09-28); Intel IPU E2100
  datasheet (2024-07); Red Hat KB 7120276 (E2100 + DPU Operator + F5 NGINX).
- NVIDIA: BlueField BSP modes-of-operation; DOCA Platform Framework DPUService docs; NVIDIA
  technical blogs (BlueField-4 scale-in VPC/HBN/Astra; co-design with Vera CPU); Hot Chips 2026
  coverage (ServeTheHome).
- Intel: IEEE Xplore 10067333 (IPU E2000 architecture); ipdk-io/k8s-infra-offload README
  (P4 Calico offload, Infra Manager/Agent); Red Hat blog "Unleashing the potential of Intel IPU
  with Red Hat OpenShift"; Red Hat KB 7120276 (E2100 + DPU Operator + F5 NGINX, OPI); Intel
  BMRA v23.10 guide (IPU E2000 + IPDK recipe); Lovelock paper arXiv 2309.12665 (smart-NIC
  clusters; E2000 16 Arm cores).
- AMD: Pensando Elba product brief (2024-04); AMD Network Operator docs (instinct.docs.amd.com:
  Host-Device CNI, SR-IOV, Multus integration flow); ROCm blog (Network Operator v1.0); Crusoe
  blog (MI355X + Pollara 400 VFs, ATS P2P DMA); Canonical blog (IBM Cloud bare-metal isolation
  with Elba).
- Cross-vendor: "DPUs and SmartNICs: BlueField vs Pensando vs Intel IPU" (iotdigitaltwinplm.com,
  2026-10) — three deployment models frame.
- Companion notes: [network-isolation.md](network-isolation.md), [container-agent-path.md](container-agent-path.md),
  [hygon-xpu.md](hygon-xpu.md) (Hygon HSL/HySwitch as the domestic-interconnect counterpoint).
