# 2. CPU stage [#](#2-cpu-stage)
- The agent loop (tool calls, parsing, orchestration) executes inside the sandbox
boundary above; in confidential deployments inside a CVM whose memory is encrypted by the CPU TEE (SEV-SNP/TDX).

- Host hypervisor is *outside* the TCB: shared (non-secure) pages are visible to it, so
anything crossing must be encrypted — this is exactly the bounce-buffer contract below.

- Attestation precedes work: the host attests hardware before launching CVMs; workload
owners remotely attest the TEE before secrets are released (key-release gating).
