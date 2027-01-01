# Coherence & Memory-Ordering Matrix

Coherence matrix / Table CM.1 — coherence and memory-ordering across hardware designs

<div class="tablewrap scrollmax freeze-first">
| Hardware | Coherent Memory | Coherence Scope | Protocol | CPU + Accelerator | GPU-GPU | NIC | NUMA | Chiplets | CXL |
|---|---|---|---|---|---|---|---|---|---|
| Intel Xeon (multi-socket) | Yes | Socket, cross-socket | MESIF | Coherent (UPI) | N/A | Coherent (DDIO) | Yes (sub-NUMA clustering) | Yes (Infinity Fabric) | CXL.cache (Type 3) |
| AMD EPYC (multi-die) | Yes | Die, cross-die, socket | MOESI | Coherent (Infinity Fabric) | N/A | Coherent | Yes (NPS4, SNC2/4) | Yes (XCD, AID) | CXL (emerging) |
| NVIDIA H100 (single GPU) | No (software-managed) | SM, device | Non-coherent | PCIe (non-coherent) | NVLink (coherent) | NIC (non-coherent) | N/A | Multi-die (NV-HBI) | N/A |
| NVIDIA GH200 (Grace-Hopper) | Yes | CPU-GPU | NVLink-C2C | Coherent (NVLink-C2C) | NVLink (coherent) | Coherent | Yes (Grace NUMA) | Yes | N/A |
| Google TPU Ironwood | No (explicit data movement) | Chip, pod | Non-coherent | Host interface | ICI (200 GB/s per link) | NIC | Pod-scale (9,216 chips) | Dual-chiplet | N/A |
| AWS Trainium3 | No (explicit data movement) | Chip, cluster | Non-coherent | Host interface | NeuronLink | Elastic Fabric Adapter | Cluster-scale | Not documented | N/A |
</div>
Table CM.1: Coherence and memory-ordering across hardware designs. Coherence scope, protocol, and interconnect details from vendor documentation; protocol states are detailed in the [coherence chapter](#coherence) (MESI/MESIF/MOESI/CXL/NVLink-C2C).

## How to read this matrix

- **Scope is not strength.** A "Yes" cell means hardware maintains coherence *within the stated scope* — it says nothing about ordering guarantees outside it, nor about the cost of crossing the scope boundary. The [coherence chapter](#coherence) covers the protocol states (MESIF's Forward state reduces bus traffic; MOESI's Owned state allows shared dirty data) and the fences (`__threadfence_system`, `dmb`) that order operations *within* a coherent scope.
- **Non-coherent does not mean slow — it means explicit.** TPU Ironwood and Trainium3 are marked "No (explicit data movement)" because their programming models stage data through software-managed paths (SBUF, DMA, ICI/NeuronLink transfers) instead of relying on hardware coherence. Kernels for those targets must manage ownership explicitly; assuming a coherent CPU-GPU path on an H100-style PCIe host link is the bug class, not the hardware's.
- **The coherent pairings are the exceptions.** GH200's NVLink-C2C is a hardware-managed coherent CPU-GPU link (~900 GB/s bidirectional per the [interconnect chapter](#interconnect)); AMD MI300A applies the same idea inside one package. The [CPU-roles chapter](../academy/index.html#8-the-many-roles-of-the-cpu-compute-engine-swiss-army-knife-mcu-enriched-host-memory-hub-xpu-pairing) (Roles 5–6) explains why: coherent CPU-GPU memory removes PCIe copies and unifies the address space, at the cost of vendor lock-in and software rewrites ("coherent" means different things per vendor).
- **CXL cells need the transport caveat.** CXL is transport, not a cell type ([master-memory chapter](#master-memory)); a CXL-attached tier inherits the latency of the link (~200–300 ns estimate per the [interconnect chapter](#interconnect)) plus back-invalidation overhead when a device holds a coherent copy. The first *production* CXL memory tier is not coherent-first: Meta's Vistara tier is Type-3 CXL 2.0/1.1 behind PCIe Gen5 x16 with two 72-bit DDR4 channels ≤3200 MT/s (retired DDR4, capacity/tiering play — see the [references chapter](#references) R19). Coherent CXL (CXL.cache, Xeon row) is a different commitment than pooled CXL.mem.
- **Unverified cells are gaps, not defaults.** Where a vendor does not document coherence scope (Trainium3 tile shapes, TPU register-file capacities), the cell stays flagged in the [gaps register](#gaps) until primary documentation is checked.

## Migration and page interaction

Coherence scope determines *what* must stay consistent; the [page-size chapter](#page-size) determines *at what granularity* it moves — NUMA balancing, first-touch, and migration are page-sized operations, and coherent links (NVLink-C2C, CXL.cache) change both the cost and the correctness burden of that migration. Apply the two matrices together at the scope your kernel actually uses, not the widest advertised scope.

<div class="takeaways"><strong>Takeaways — Coherence & Memory-Ordering Matrix</strong>

- Coherence scope and memory-ordering strength vary by vendor and interconnect generation; a "Yes" cell bounds where hardware helps, not where software must still order.
- Matrix entries must be read with their evidence tags; unverified cells are gaps (registered in the gaps chapter), not defaults.
- Apply the matrix at the scope your kernel actually uses, not the widest advertised scope — and pair it with the page-size matrix for migration granularity.
- Explicit-data-movement architectures (TPU, Trainium) are not defective; they move the ownership burden into software by design.
</div>