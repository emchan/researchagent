# Sources [#](#sources-2)
- See also: [container-agent-path.md](docs/container-agent-path.html) — the full CPU→NIC→GPU path
for containerized secure agents (sandbox substrates, bounce buffers, TDISP/IDE, attestation).

- BlueField BSP, "Modes of operation" (NIC / DPU / Zero Trust restricted) —
[https://networking-docs.nvidia.com/bsp/latest/modes-of-operation](https://networking-docs.nvidia.com/bsp/latest/modes-of-operation)

- NVIDIA technical blog, "NVIDIA BlueField-4 Powers New Scale-In Network Infrastructure
for Agentic AI Factories" (DOCA HBN, DOCA Flow, OVS-DOCA, Astra, VPC VRF/VNI), 2026-08-24.

- NVIDIA technical blog, "Scaling Agentic AI Factories Through Extreme Co-Design with
NVIDIA BlueField" (Vera CPU + BlueField-4 roles), 2026-07-16.

- ServeTheHome, "NVIDIA BlueField-4 DPU at Hot Chips 2026" (Grace-class Arm in BF4,
64× Neoverse V2 @ 1.7 GHz, ASTRA, "trusted entity of the platform"), 2026-08-25.

- NVIDIA Infra Controller docs, "Network isolation" (per-VPC VRF/VNI, blackhole routes, NSGs).- NVIDIA technical blog, "Accelerating Cloud-Ready Infrastructure and Kubernetes with Red
Hat OpenShift and the NVIDIA BlueField DPU" (OVS/OVN offload, ~70% host CPU reduction).

- Sched 2026, "From Kernel Module to DPU-Native: A Case Study in Offloading Storage onto
SmartNICs" (DPF DPUService/DPUServiceInterface, SF-per-pod, Multus, tenant-ID attach).

- arXiv 2605.04842, "Communication Offloading on SmartNIC DPUs" (BF4 Grace-class DPU cores).</div></section>
<section class="panel" id="container-agent-path"><div class="doc"><h1 id="how-containerized-secure-agents-run-cpu--nic--gpu">How containerized secure agents run: CPU → NIC → GPU <a class=perma href="#how-containerized-secure-agents-run-cpu--nic--gpu" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
Research note, 2026-12-22. Companion to [network-isolation.md](docs/network-isolation.html) (NVIDIA CPU+DPU container isolation). Question: what does the full path look like when a *secure* (containerized) agent runs — from the sandbox boundary, through CPU and NIC, to GPU?
