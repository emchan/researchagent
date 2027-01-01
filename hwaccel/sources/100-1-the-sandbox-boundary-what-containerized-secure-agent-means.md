# 1. The sandbox boundary (what "containerized secure agent" means) [#](#1-the-sandbox-boundary-what-containerized-secure-agent-means)
Three substrate families, per the CSA landscape and vendor docs:

<div class="tablewrap">
| Substrate | Boundary | Agent fit |
|---|---|---|
| runc / OCI default | host kernel namespaces + cgroups + seccomp | baseline; kernel vuln compromises host isolation |
| gVisor (runsc) | user-space kernel (Sentry) intercepts syscalls | high-density untrusted code; no KVM needed (systrap); only runtime with GPU/TPU sandbox support on some platforms (GKE Agent Sandbox: accelerators work with gVisor, microVMs don't) |
| Kata Containers (QEMU / Firecracker VMMs) | VM per pod, guest kernel | full syscall ABI; QEMU backend is the GPU + TEE (TDX/SEV-SNP) option; kata-fc boots ~125 ms |
| Firecracker | microVM per workload | platform builders own kernel/rootfs/net/jailer |
| Confidential Container (CoCo + Kata TEE runtime class) | CVM (SEV-SNP/TDX) + GPU CC | attestation-gated secrets; composite attestation (CPU TEE + GPU) via Trustee |
</div>
Agent-specific layers stack on top: Docker Sandboxes' five-layer model (hypervisor, deny-by-default egress network policy through a host proxy, per-sandbox Docker Engine, workspace mount policy) is representative; the K8s Agent Sandbox SIG ships Kata and Firecracker use-cases for the same shape.
