# 1. NVIDIA BlueField (DPU) [#](#1-nvidia-bluefield-dpu)
- Modes decide trust: NIC mode (host-trusted adapter), DPU mode (ECPF owns eswitch; host
traffic transits representors on the Arm cores), **Zero Trust / restricted** (host CPU itself restricted — card is the trust root). See [network-isolation.md](docs/network-isolation.html).

- Container attachment: CNI (often SR-IOV-based) hands pods VFs or scalable functions
(SFs); representors attach to an OVS bridge on the card; **DOCA Platform Framework** manages DPU images/services from the Kubernetes API (DPUService / DPUServiceInterface declare SF slices per pod; Multus annotation injected into pod specs).

- Policy: HBN (containerized Cumulus) gives per-VPC VRF + dedicated VNI on every card;
OVS-DOCA/DOCA Flow program east-west ACLs; Astra extends VPC policy to scale-out interfaces; zero-trust mode makes the host unable to bypass its own isolation.

- Agentic fit: per-agent-container egress/ingress policy enforced off-host; P/D-
disaggregated inference pods land in per-VPC VRFs; NVLink/RoCE fabric for multi-node agent training; BlueField-4 pairs a Grace-class Arm die with ConnectX-9 (800G).
