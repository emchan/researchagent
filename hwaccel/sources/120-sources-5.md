# Sources [#](#sources-5)
- NVIDIA Open Agent Safety Platform blog (2026-09-28); Inside NVIDIA Sentry blog (2026-10-21);
OpenShell reference architecture newsroom (2026-10-21); DOCA in-silicon security blog (2026-06-01); Intel Agent Toolkit + OpenShell newsroom (2026-09-28); Intel IPU E2100 datasheet (2024-07); Red Hat KB 7120276 (E2100 + DPU Operator + F5 NGINX).

- NVIDIA: BlueField BSP modes-of-operation; DOCA Platform Framework DPUService docs; NVIDIA
technical blogs (BlueField-4 scale-in VPC/HBN/Astra; co-design with Vera CPU); Hot Chips 2026 coverage (ServeTheHome).

- Intel: IEEE Xplore 10067333 (IPU E2000 architecture); ipdk-io/k8s-infra-offload README
(P4 Calico offload, Infra Manager/Agent); Red Hat blog "Unleashing the potential of Intel IPU with Red Hat OpenShift"; Red Hat KB 7120276 (E2100 + DPU Operator + F5 NGINX, OPI); Intel BMRA v23.10 guide (IPU E2000 + IPDK recipe); Lovelock paper arXiv 2309.12665 (smart-NIC clusters; E2000 16 Arm cores).

- AMD: Pensando Elba product brief (2024-04); AMD Network Operator docs (instinct.docs.amd.com:
Host-Device CNI, SR-IOV, Multus integration flow); ROCm blog (Network Operator v1.0); Crusoe blog (MI355X + Pollara 400 VFs, ATS P2P DMA); Canonical blog (IBM Cloud bare-metal isolation with Elba).

- Cross-vendor: "DPUs and SmartNICs: BlueField vs Pensando vs Intel IPU" (iotdigitaltwinplm.com,
2026-10) — three deployment models frame.

- Companion notes: [network-isolation.md](docs/network-isolation.html), [container-agent-path.md](docs/container-agent-path.html),
[hygon-xpu.md](docs/hygon-xpu.html) (Hygon HSL/HySwitch as the domestic-interconnect counterpoint).
</div></section>
<section class="panel" id="containerization-open-problems"><div class="doc"><h1 id="agentic-containerization-open-problems-non-isolation-benefits-snapshot-debugging">Agentic containerization: open problems, non-isolation benefits, snapshot debugging <a class=perma href="#agentic-containerization-open-problems-non-isolation-benefits-snapshot-debugging" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
Research note, 2026-12-22. Companion to [container-agent-path.md](docs/container-agent-path.html) and [dpu-ipu-nic-containers.md](docs/dpu-ipu-nic-containers.html). Three questions: what remains broken about containerizing agents; what containers buy beyond isolation; and whether snapshotting helps debug hard race conditions.
