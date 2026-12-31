# CPU-Device + Device-Device Interconnect Bandwidth & Bottlenecks
      
      <div class="takeaways">
        ### Key Takeaways
        
          - Interconnect bandwidth varies 100x: PCIe Gen5 x16 (~64 GB/s), NVLink (~900 GB/s per GPU), NVLink6 (260 TB/s aggregate for NVL144), CXL (PCIe-based), ICI (200 GB/s per TPU link).
          - Bottlenecks include PCIe lane count, negotiated speed, shared root complex, CPU PCIe lanes, NUMA locality, serialization, packing, quantization, compression, alignment, contiguous vs. strided access.
          - Mitigations: pinned memory, zero-copy, async DMA, overlap, batching, chunking, GPUDirect, P2P, NIC-GPU direct path, congestion control (PFC, ECN).
        
      </div>

      ## Interconnect Comparison
      <div class="tablewrap scrollmax freeze-first">
      | Interconnect | Bandwidth (per link) | Latency | Use Case | Bottlenecks |
|---|---|---|---|---|
| PCIe Gen5 x16 | ~64 GB/s (unidirectional) | ~1 µs | CPU-GPU, CPU-NIC, CPU-NVMe | Lane count, shared root complex, NUMA |
| PCIe Gen6 x16 | ~128 GB/s (unidirectional) | ~1 µs | Next-gen CPU-GPU | Signal integrity, retimers |
| NVLink (H100) | ~900 GB/s (per GPU) | ~100 ns | GPU-GPU | NVSwitch topology, congestion |
| NVLink6 (NVL144) | 260 TB/s (aggregate) | Not documented | Rack-scale GPU interconnect | Optical, CPO, retimers |
| NVLink-C2C (GH200) | 900 GB/s (bidirectional) | ~100 ns | CPU-GPU coherent | Power, thermal |
| AMD Infinity Fabric | ~300 GB/s (est., per link) | ~100 ns | CPU-CPU, CPU-GPU, die-to-die | Topology, NUMA |
| Intel UPI | ~100 GB/s (est., per link) | ~100 ns | CPU-CPU (multi-socket) | Socket count, QPI/UPI links |
| CXL | PCIe-based (~64 GB/s Gen5 x16) | ~200–300 ns | Memory pooling, disaggregation | Latency, coherence overhead |
| ICI (TPU Ironwood) | 200 GB/s (per link) | Not documented | TPU chip-to-chip | Pod topology (9,216 chips) |
| NeuronLink (Trainium) | Not documented | Not documented | Trainium chip-to-chip | Cluster scale |
| InfiniBand NDR | 400 Gb/s (~50 GB/s) | ~1 µs | Scale-out network | Switch topology, congestion |
| Ethernet (RoCE, Spectrum-X) | 400 Gb/s (~50 GB/s) | ~1–5 µs | Scale-out network | Congestion, PFC, ECN |
</div>
      Table IC.1: Interconnect bandwidth and latency across CPU-device and device-device links. Bandwidth values from vendor specs; latency estimates where not documented.

      ## Bottleneck Mitigation Strategies
      
        - **Pinned memory:** `cudaMallocHost`, `cudaHostRegister`; prevents page faults, enables DMA.
        - **Zero-copy:** Memory-mapped I/O, GPUDirect RDMA; reduces serialization and copying.
        - **Async DMA:** Overlap computation and data movement; `cp.async`, commit / wait primitives.
        - **Overlap:** Stream parallelism, multi-stream execution; hide latency.
        - **Batching:** Aggregate small transfers into larger chunks; improves bandwidth utilization.
        - **Chunking:** Pipeline data movement; reduce peak memory footprint.
        - **GPUDirect:** NIC-GPU direct path; bypasses CPU, reduces latency.
        - **P2P:** Peer-to-peer GPU-GPU transfer; NVLink, PCIe P2P.
        - **Congestion control:** PFC (Priority Flow Control), ECN (Explicit Congestion Notification), DCQCN; prevents packet loss, reduces tail latency.
