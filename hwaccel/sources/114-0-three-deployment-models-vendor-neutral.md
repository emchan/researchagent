# 0. Three deployment models (vendor-neutral) [#](#0-three-deployment-models-vendor-neutral)
- **Host-trusted offload:** host runs CNI + policy engine; the card only accelerates the
datapath. Weakest isolation (compromised host reprograms rules).

- **Card-as-enforcer:** policy control plane runs on the card's Arm complex; host kernel
and tenant code only see the VFs/SFs they are given. Strongest isolation; every CNI feature must exist in the card's stack.

- **Card-as-Kubernetes-node:** the card's Arm cores join the cluster as an arm64 node
running infra daemonsets. Clean separation; doubles patch surface; multi-arch images become mandatory.
