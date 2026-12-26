# 3. NIC stage (container network isolation) [#](#3-nic-stage-container-network-isolation)
See [network-isolation.md](docs/network-isolation.html) for the DPU side. Container-level egress/ingest for agents:

- Plain containers: veth + bridge/eBPF CNI policy inside the host kernel (host-trusted).- DPU-owned (BlueField DPU/zero-trust mode): eswitch/ECPF on the DPU Arm cores enforces
per-container policy (per-SF slice per pod via DPF/Multus, per-VPC VRF/VNI, OVS-DOCA ACLs) — the host CPU cannot bypass its own isolation.

- Agent egress: deny-by-default outbound policy proxied at the sandbox layer (Docker
Sandboxes proxies outbound TCP through the host with policy; ICMP blocked), so agent tool-call egress is governed independently of the GPU path.
