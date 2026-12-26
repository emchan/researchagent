# 4. GPU stage [#](#4-gpu-stage)
- Access shapes: single-GPU passthrough (SPT), MIG slices, vGPU; confidential passthrough
adds CC modes: Hopper multi-GPU uses Protected PCIe (PPCIE, NVSwitches inside the TCB for one CVM); Blackwell multi-GPU uses NVLink encryption (MPT) keeping switches outside the TCB.

- **Bounce-buffer path (CC-on):** the in-guest NVIDIA driver encrypts payloads (and
command buffers/CUDA kernels) into shared non-secure CPU memory; the GPU decrypts into its protected memory and re-encrypts on the way back. PCIe itself is *not* a private channel; confidentiality comes from the encryption + the TEE session key (DHM-style exchange between guest driver and GPU).

- **TDISP/IDE path:** TEE Device Interface Security Protocol extends the TEE over PCIe
(IDE link encryption), eliminating bounce buffers once the trust relationship forms.

- Multi-GPU CC traffic is encrypted over NVLink (Blackwell); Hopper PPCIe leaves NVLink
unencrypted but claims the NVSwitches for one CVM.

- Attestation: GPU measurements signed and verified against reference values before
workloads run; composite attestation (CPU TEE + GPU) feeds attestation-based key release (Trustee architecture) — secrets only land after both verify.

- Once attested, CUDA runs transparently in CC-on mode (driver/firmware handle crypto).
