# 5. The end-to-end path [#](#5-the-end-to-end-path)
- Attestation: host → CVM (SEV-SNP/TDX) → GPU CC session; composite verify gates key release.- Agent loop on CPU inside sandbox boundary (gVisor Sentry / guest kernel / CVM).- Egress: sandbox policy proxy → CNI/eBPF or DPU-enforced policy (per-container VF/SF,
VRF/VNI) → fabric; TLS/IPsec offload on DPU where present.

- Compute: encrypted bounce buffers over PCIe (or TDISP/IDE direct), NVLink-encrypted
multi-GPU (Blackwell) or PPCIe-claimed NVSwitches (Hopper).

- Ingest back through the same encrypted path; agent response egresses under the same
deny-by-default policy.
