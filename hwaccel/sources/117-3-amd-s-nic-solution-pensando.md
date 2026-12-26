# 3. AMD's NIC solution (Pensando) [#](#3-amds-nic-solution-pensando)
- **Pensando DPU family:** Capri (1st gen) → **Elba** (2nd gen, 2×200 Gb/s line rate,
source-code compatible with Capri): stateful firewall, security groups, stateless/reflexive ACLs, IPsec/TLS/DTLS termination, NAT/PAT, NVMe-oF + RDMA storage, SR-IOV for workload isolation — the "card-as-enforcer" product (IBM Cloud bare-metal single-tenant isolation uses Elba with Ubuntu Core/Snaps; policy engine outside tenant reach).

- **Pensando Pollara AI NIC** (the "AMD AINIC"): the RoCE/RDMA fabric NIC for AI clusters
(Pollara 400); VFs split via SR-IOV carry GPU-to-GPU RDMA (MI355X VM passthrough case: Pollara 400 VFs in VMs for RoCE; AMD ATS enables P2P DMA GPU↔NIC across a shared PCIe switch even when both are VM-passthrough).

- **AMD Network Operator** (K8s operator, ROCm ecosystem): manages AMD AINIC lifecycle —
dynamic kernel driver build/install, Multus secondary CNIs (**Host-Device CNI** moves PF/VF interfaces into pod netns preserving IPs; SR-IOV CNI; RDMA CNI), RDMA monitoring, rollbacks.

- So AMD's container story splits: **Pollara + Network Operator** for the AI/RoCE fabric and
per-pod interface attachment; **Elba** as the enforcement DPU (tenant isolation, security groups in hardware). AMD does not ship a BlueField-DPF-style SF-per-pod framework in the same shape; Host-Device CNI + SR-IOV VFs play that role.
