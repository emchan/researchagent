# Coherence & Memory-Ordering Matrix
      
      <div class="tablewrap scrollmax freeze-first">| Hardware | Coherent Memory | Coherence Scope | Protocol | CPU + Accelerator | GPU-GPU | NIC | NUMA | Chiplets | CXL |
|---|---|---|---|---|---|---|---|---|---|
| Intel Xeon (multi-socket) | Yes | Socket, cross-socket | MESIF | Coherent (UPI) | N/A | Coherent (DDIO) | Yes (sub-NUMA clustering) | Yes (Infinity Fabric) | CXL.cache (Type 3) |
| AMD EPYC (multi-die) | Yes | Die, cross-die, socket | MOESI | Coherent (Infinity Fabric) | N/A | Coherent | Yes (NPS4, SNC2/4) | Yes (XCD, AID) | CXL (emerging) |
| NVIDIA H100 (single GPU) | No (software-managed) | SM, device | Non-coherent | PCIe (non-coherent) | NVLink (coherent) | NIC (non-coherent) | N/A | Multi-die (NV-HBI) | N/A |
| NVIDIA GH200 (Grace-Hopper) | Yes | CPU-GPU | NVLink-C2C | Coherent (NVLink-C2C) | NVLink (coherent) | Coherent | Yes (Grace NUMA) | Yes | N/A |
| Google TPU Ironwood | No (explicit data movement) | Chip, pod | Non-coherent | Host interface | ICI (200 GB/s per link) | NIC | Pod-scale (9,216 chips) | Dual-chiplet | N/A |
| AWS Trainium3 | No (explicit data movement) | Chip, cluster | Non-coherent | Host interface | NeuronLink | Elastic Fabric Adapter | Cluster-scale | Not documented | N/A |</div>
      Table CM.1: Coherence and memory-ordering across hardware designs. Coherence scope, protocol, and interconnect details from vendor documentation.

    <div class="takeaways"><strong>Takeaways — Coherence & Memory-Ordering Matrix</strong>- Coherence scope and memory-ordering strength vary by vendor and interconnect generation.- Matrix entries must be read with their evidence tags; unverified cells are gaps, not defaults.- Apply the matrix at the scope your kernel actually uses, not the widest advertised scope.</div>
<div class="takeaways"><strong>Takeaways — Page-size + Address-Translation</strong>- Page size and translation behavior affect TLB reach, migration cost, and latency tails.- Treat translation/migration rows as design inputs, not afterthoughts, for large-footprint kernels.- Unverified cells need vendor documentation before use in performance claims.</div>
