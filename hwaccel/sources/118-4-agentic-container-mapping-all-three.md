# 4. Agentic-container mapping (all three) [#](#4-agentic-container-mapping-all-three)
<div class="tablewrap">
| Need | NVIDIA | Intel | AMD |
|---|---|---|---|
| Per-agent-container net attach | VF/SF via DPF + Multus | VF via CNI + P4 offload | PF/VF via Host-Device / SR-IOV CNI + Multus |
| Egress/policy enforcement off-host | OVS-DOCA/DOCA Flow, HBN VRF/VNI, zero-trust mode | IPU P4 pipeline (Calico offload), DPU Operator | Elba stateful firewall/security groups in hardware |
| Host untrusted | Zero-trust (restricted) mode | infra config applied from IPU away from worker cores | Elba enforcer model (policy engine outside tenant reach) |
| Agent RDMA fabric | RoCE/NVLink (BF4: CX-9 800G) | IPU RDMA + NVMe-oF | Pollara RoCE (ATS P2P DMA) |
| K8s lifecycle | DPF / GPU Operator | DPU Operator + OPI | AMD Network Operator |
| P/D disaggregation | per-VPC VRF/VNI superpods | IPU-enforced VPC boundaries | Elba VPC/security groups + Pollara fabric |
</div>
Agent workloads are bursty, sandbox-heavy, multi-tenant: the enforcement question ("who owns the network namespace and the policy?") is the same in all three stacks; the vendors differ in where the policy engine lives (host kernel vs card Arm complex vs separate arm64 node) and in how containers attach (VF/SF vs P4-offloaded Calico vs Host-Device CNI PF/VF moves).
