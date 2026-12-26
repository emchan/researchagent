# 2. Intel IPU [#](#2-intel-ipu)
- **IPU E2000** (first ASIC IPU; co-designed with Google; TSMC 7nm; 200G; 16 Arm Neoverse
cores + LPDDR4): programmable match-action (P4) packet pipeline, RDMA, NVMe-oF storage offload; mesh fabric between network processor and Arm cores instead of PCIe.

- **IPDK (IPU Programming Development Kit)** + **k8s-infra-offload** recipe: P4 dataplane
plugin offloads **Calico CNI** rules to IPU/DPU/FPGA targets; *Infra Manager* + *Infra Agent* daemonsets receive CNI config over a secure gRPC channel and program the P4 pipeline — cluster config is applied **from the secure IPU, away from the worker CPU cores where tenant pods run** (this is the "card-as-enforcer" model, K8s-native).

- **OpenShift DPU Operator** + **OPI (Open Programmable Infrastructure)** vendor-agnostic
API: daemonset on worker nodes interfaces with the IPU daemon; manages IPU workload lifecycle Kubernetes-natively; demonstrated with F5 NGINX reverse proxy on IPU (E2100) for confidential-AI pod access.

- Agentic fit: infrastructure functions (LB, NAT, network policy, storage transport) moved
off tenant cores; IPU as enforcement point for agent-cluster network policy; RDMA/NVMe-oF for distributed agent training/storage.
