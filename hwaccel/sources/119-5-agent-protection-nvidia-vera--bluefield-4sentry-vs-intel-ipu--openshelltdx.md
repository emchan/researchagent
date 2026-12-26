# 5. Agent protection: NVIDIA Vera + BlueField-4/Sentry vs Intel IPU + OpenShell/TDX [#](#5-agent-protection-nvidia-vera--bluefield-4sentry-vs-intel-ipu--openshelltdx)
- **NVIDIA OpenShell reference architecture** (announced GTC Berlin 2026): agents and their
harnesses/tool-use run on **Vera CPUs**; **BlueField-4 DPUs sit on the node's only path to the model**, running **NVIDIA Sentry** (built on DOCA) in a hardware-isolated trust domain *outside the agent's reach*: in-silicon enforcement of agent-to-model policy with millisecond quarantine, memory introspection via DOCA DMA (zero-copy reads of host-memory snippets without host agents), DOCA Argus runtime integrity, DOCA Vault zero-trust file access, DOCA Flow policy at line rate. Vera is the agent-execution layer; BlueField-4 is the enforcement layer — the split the co-design blog states explicitly.

- **Intel's equivalent stack**: the **IPU E2100** carries root-of-trust, secure boot and
inline IPSec per packet (infrastructure NIC enforcement), and the **Intel Agent Toolkit** adopts **NVIDIA OpenShell** as an optional component: OpenShell is the declarative-YAML policy runtime (supervisor in every sandbox) providing default-deny egress at program/host/method/path granularity, endpoint-bound credentials the agent never holds, and decision logs independent of the agent's own account. On Intel, Kubernetes nodes run as **TDX confidential VMs** so data-in-use is encrypted and isolated from host/hypervisor *while OpenShell's enforcement runs unchanged inside the CVM*.

- **Comparison**: both vendors put the enforcement point outside the agent's reach, but the
placement differs — NVIDIA in DPU silicon on the I/O path (BlueField-4/Sentry as an independent hardware domain, Vera as agent CPU); Intel in host-side policy runtime (OpenShell supervisor) + TDX CVM memory boundary + IPU/P4 network enforcement. The Vera CPU's counterpart in the Intel pairing is the Xeon host running TDX CVMs; the DPU's counterpart is the IPU (infrastructure NIC) plus the OpenShift DPU Operator for lifecycle.

- **Container/agent mapping**: gVisor/Kata/microVM sandboxes (see academy ch 12 and
container-agent-path) run on Vera or on TDX-CVM hosts; egress and per-container policy are enforced by BlueField-4/Sentry or IPU/OpenShell independently of the sandbox runtime, so a compromised sandbox cannot relax its own restrictions.
