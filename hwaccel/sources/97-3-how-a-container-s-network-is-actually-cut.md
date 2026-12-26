# 3. How a container's network is actually cut [#](#3-how-a-containers-network-is-actually-cut)
- **Representors + ECPF (DPU mode):** ECPF controls the eswitch; every packet between
host and fabric transits the Arm subsystem. The host CPU and containers see only simple unencapsulated, unencrypted packets — Geneve/VXLAN encap/decap, IPsec, encryption and NAT are offloaded to the DPU (Red Hat OpenShift case study: ~70% host CPU utilization reduction, freeing host CPU for tenant workloads).

- **Scalable functions (SF) per container/pod:** with the DOCA Platform Framework
(DPF), a `DPUServiceInterface` declares an SF — a slice of the NIC — for a pod; DPF injects the Multus annotation and the SF resource into the pod spec, so the pod gets **its own network namespace plus its own NIC slice**, separate from the DPU's own stack ("off the host network" recipe, Sched 2026). Isolation per container is then enforced on the DPU eswitch (per-SF/VF policy), not in the host kernel.

- **Per-VPC VRF/VNI on every DPU (HBN, containerized Cumulus):** NVIDIA Infra
Controller's network isolation gives each VPC its own VRF + dedicated VNI on every DPU hosting an instance in that VPC; L3 VXLAN/EVPN boundaries are enforced at the DPU without leaf-switch changes; floating blackhole routes prevent unauthorized upstream hairpinning; network security groups attach per VPC or per instance (instance NSG replaces inherited VPC NSG).

- **OVS-DOCA / DOCA Flow + Astra:** DOCA Flow programs traffic classification and ACLs;
OVS-DOCA applies east-west policy on the DPU; BlueField Astra extends the same VPC policy across Scale-Out interfaces, so one policy model governs both paths (NVIDIA technical blog, 2026-08-24). On BlueField-4, ASTRA (Advanced Secure Trusted Resource Architecture) provides zero-trust tenant isolation with the DPU as "the trusted entity of the platform — a server in front of the server" (Hot Chips 2026).

- **Tenant binding at attach time:** DPF zero-trust recipes require two identities to
agree (volume request carries a tenant ID; no match, no attach) — isolation extends beyond network to storage.
