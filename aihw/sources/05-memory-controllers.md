# Memory Controllers
      
      <div class="takeaways">
        ### Key Takeaways
        
          - Memory controllers manage request scheduling, banking, row buffer hits/misses, refresh, ECC, QoS, and NUMA locality; they are the bottleneck for memory-bound workloads.
          - HBM provides high bandwidth via wide parallel interfaces (1024-bit per stack); DDR5/LPDDR5 use narrower buses but higher pin speeds.
          - CXL-attached memory adds latency but increases capacity; memory-side compute (near-memory processing) reduces data movement.
        
      </div>

      ## Memory Technology Comparison
      <div class="tablewrap scrollmax freeze-first">
      | Memory Type | Bandwidth | Latency | Capacity (per device) | Power | Use Case |
|---|---|---|---|---|---|
| HBM3 / HBM4 | 3.35 TB/s (H100), 13 TB/s (NVL144 aggregate) | ~100 ns | 80 GB (H100), 288 GB (Rubin) | High (W per GB) | GPU training, inference |
| DDR5 | ~50 GB/s per channel (est.) | ~80 ns | 128 GB per DIMM | Moderate | CPU host memory, KV cache offload |
| LPDDR5 / LPDDR5X | Lower than DDR5 | Similar to DDR5 | 16–32 GB per package | Low | Edge, mobile, embedded |
| CXL-attached DRAM | PCIe Gen5 x16 (~64 GB/s) | ~200–300 ns (est.) | Scalable (pooled) | Moderate | Memory pooling, disaggregation |
| Flash / NVMe | NVMe SSD: ~14 GB/s (Gen5 x4) | ~10–100 µs | TB-scale | Low (idle) | Checkpoint, dataset, cold storage |
</div>
      Table MC.1: Memory technology bandwidth, latency, capacity, and use cases. Bandwidth values are estimates where not explicitly documented.

      ## Memory Controller Features
      
        - **Scheduling:** Request reordering, bank parallelism, row buffer hits reduce latency; write combining improves throughput.
        - **Banking:** Multiple banks allow concurrent accesses; bank conflicts serialize requests.
        - **Row buffer:** Open-row policy vs. closed-row policy; row buffer hits are fast, misses require precharge + activate.
        - **Refresh:** DRAM capacitors leak; refresh cycles consume bandwidth and power.
        - **ECC:** Error-correcting code detects/corrects soft errors; adds latency and reduces capacity (7/8 or 8/9 efficiency).
        - **QoS:** Quality-of-service prioritizes requests; prevents starvation; affects tail latency.
        - **NUMA locality:** Non-uniform memory access; remote NUMA node adds latency; first-touch policy, memory binding, interleaving affect performance.
