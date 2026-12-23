# How containerized secure agents run: CPU → NIC → GPU

Research note, 2026-12-22. Companion to [network-isolation.md](network-isolation.md)
(NVIDIA CPU+DPU container isolation). Question: what does the full path look like when
a *secure* (containerized) agent runs — from the sandbox boundary, through CPU and NIC,
to GPU?

## 1. The sandbox boundary (what "containerized secure agent" means)

Three substrate families, per the CSA landscape and vendor docs:

| Substrate | Boundary | Agent fit |
| --- | --- | --- |
| runc / OCI default | host kernel namespaces + cgroups + seccomp | baseline; kernel vuln compromises host isolation |
| gVisor (`runsc`) | user-space kernel (Sentry) intercepts syscalls | high-density untrusted code; no KVM needed (systrap); **only runtime with GPU/TPU sandbox support on some platforms** (GKE Agent Sandbox: accelerators work with gVisor, microVMs don't) |
| Kata Containers (QEMU / Firecracker VMMs) | VM per pod, guest kernel | full syscall ABI; QEMU backend is the GPU + TEE (TDX/SEV-SNP) option; `kata-fc` boots ~125 ms |
| Firecracker | microVM per workload | platform builders own kernel/rootfs/net/jailer |
| Confidential Container (CoCo + Kata TEE runtime class) | CVM (SEV-SNP/TDX) + GPU CC | attestation-gated secrets; composite attestation (CPU TEE + GPU) via Trustee |

Agent-specific layers stack on top: Docker Sandboxes' five-layer model (hypervisor,
deny-by-default egress network policy through a host proxy, per-sandbox Docker Engine,
workspace mount policy) is representative; the K8s Agent Sandbox SIG ships Kata and
Firecracker use-cases for the same shape.

## 2. CPU stage

- The agent loop (tool calls, parsing, orchestration) executes inside the sandbox
  boundary above; in confidential deployments inside a CVM whose memory is encrypted
  by the CPU TEE (SEV-SNP/TDX).
- Host hypervisor is *outside* the TCB: shared (non-secure) pages are visible to it, so
  anything crossing must be encrypted — this is exactly the bounce-buffer contract below.
- Attestation precedes work: the host attests hardware before launching CVMs; workload
  owners remotely attest the TEE before secrets are released (key-release gating).

## 3. NIC stage (container network isolation)

See [network-isolation.md](network-isolation.md) for the DPU side. Container-level
egress/ingest for agents:

- Plain containers: veth + bridge/eBPF CNI policy inside the host kernel (host-trusted).
- DPU-owned (BlueField DPU/zero-trust mode): eswitch/ECPF on the DPU Arm cores enforces
  per-container policy (per-SF slice per pod via DPF/Multus, per-VPC VRF/VNI, OVS-DOCA
  ACLs) — the host CPU cannot bypass its own isolation.
- Agent egress: deny-by-default outbound policy proxied at the sandbox layer (Docker
  Sandboxes proxies outbound TCP through the host with policy; ICMP blocked), so agent
  tool-call egress is governed independently of the GPU path.

## 4. GPU stage

- Access shapes: single-GPU passthrough (SPT), MIG slices, vGPU; confidential passthrough
  adds CC modes: Hopper multi-GPU uses Protected PCIe (PPCIE, NVSwitches inside the TCB
  for one CVM); Blackwell multi-GPU uses NVLink encryption (MPT) keeping switches outside
  the TCB.
- **Bounce-buffer path (CC-on):** the in-guest NVIDIA driver encrypts payloads (and
  command buffers/CUDA kernels) into shared non-secure CPU memory; the GPU decrypts into
  its protected memory and re-encrypts on the way back. PCIe itself is *not* a private
  channel; confidentiality comes from the encryption + the TEE session key (DHM-style
  exchange between guest driver and GPU).
- **TDISP/IDE path:** TEE Device Interface Security Protocol extends the TEE over PCIe
  (IDE link encryption), eliminating bounce buffers once the trust relationship forms.
- Multi-GPU CC traffic is encrypted over NVLink (Blackwell); Hopper PPCIe leaves NVLink
  unencrypted but claims the NVSwitches for one CVM.
- Attestation: GPU measurements signed and verified against reference values before
  workloads run; composite attestation (CPU TEE + GPU) feeds attestation-based key
  release (Trustee architecture) — secrets only land after both verify.
- Once attested, CUDA runs transparently in CC-on mode (driver/firmware handle crypto).

## 5. The end-to-end path

1. Attestation: host → CVM (SEV-SNP/TDX) → GPU CC session; composite verify gates key release.
2. Agent loop on CPU inside sandbox boundary (gVisor Sentry / guest kernel / CVM).
3. Egress: sandbox policy proxy → CNI/eBPF or DPU-enforced policy (per-container VF/SF,
   VRF/VNI) → fabric; TLS/IPsec offload on DPU where present.
4. Compute: encrypted bounce buffers over PCIe (or TDISP/IDE direct), NVLink-encrypted
   multi-GPU (Blackwell) or PPCIe-claimed NVSwitches (Hopper).
5. Ingest back through the same encrypted path; agent response egresses under the same
   deny-by-default policy.

## 6. Gaps and caveats

- gVisor implements a syscall subset (io_uring, perf counters, block mounts absent) —
  agent tooling that needs them pushes to Kata/Firecracker.
- GPU+gVisor support is platform-specific (GKE sandbox pods); microVM runtimes generally
  lack GPU/TPU sandbox support on the platforms surveyed.
- Bounce buffers add a copy+crypto hop; TDISP/IDE removes it but requires device+platform
  support (PCIe IDE, TDISP-capable GPU).
- Side-channel mitigations remain the host's responsibility in every model; CC protects
  data-in-use, not timing/power side channels.
- PPCIe claims NVSwitches exclusively for one CVM — multi-tenancy on Hopper HGX under CC
  trades fan-out for isolation.

## Sources

- NVIDIA Confidential Computing docs: threat model (CC/PPCIE traffic tables), configure
  CC mode, configure confidential container workloads, attestation, supported platforms.
- NVIDIA whitepapers: Secure AI with Blackwell and Hopper GPUs (WP-12554-001 v1.3: bounce
  buffers vs TDISP/IDE), Confidential Compute on Hopper H100 (WP-11459-001).
- NVIDIA technical blog: Confidential Computing on H100 (2023-08-03: encrypted bounce
  buffers, signed command buffers, transparent CUDA in CC-on).
- Confidential Containers (CoCo) docs: NVIDIA GPU examples (SPT/PPCIE/MPT pod fragments).
- gVisor.dev (Sentry user-space kernel for agents); Kata Containers docs/limitations;
  Firecracker; Docker Sandboxes security model (five isolation layers); GKE Agent Sandbox
  architecture requirements (gVisor-only GPU/TPU sandbox support); CSA agent-runtime
  landscape (2026-10-27); Agent Sandbox SIG Kata/Firecracker use-cases.
- Companion note: [network-isolation.md](network-isolation.md) (CPU+DPU container isolation).
