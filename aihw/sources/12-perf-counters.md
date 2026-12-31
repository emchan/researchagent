# Performance-Counter Type Comparison
      
      <div class="tablewrap scrollmax freeze-first">
      | Hardware | Counter Type | Class | Scope | Tool | Availability |
|---|---|---|---|---|---|
| CPU (Intel/AMD) | PMU (Performance Monitoring Unit) | Cycle, instruction, cache, TLB, branch, NUMA | Per-core, per-socket | perf, PAPI, LIKWID, VTune, μProf | Hardware + software events |
| GPU (NVIDIA) | CUPTI (CUDA Profiling Tools Interface) | SM occupancy, memory bandwidth, tensor core utilization | Per-SM, per-kernel | Nsight Compute (ncu), Nsight Systems (nsys) | Hardware counters, software instrumentation |
| GPU (AMD) | ROCprof | Compute unit occupancy, memory bandwidth, LDS utilization | Per-CU, per-kernel | rocprof, rocprofv3, RGP (Radeon GPU Profiler) | Hardware counters, software instrumentation |
| NIC (Mellanox/NVIDIA) | RDMA counters, Ethernet stats | Packet count, byte count, retransmission, congestion | Per-port, per-queue | mlnx_perf, ethtool, ibv_devinfo, perfquery | Hardware counters, driver stats |
| Memory (DRAM, HBM) | Memory controller counters | Bandwidth, latency, row buffer hits/misses, refresh cycles | Per-channel, per-DIMM | Intel MLC, AMD μProf, vendor-specific tools | Hardware counters (limited access) |
| CXL | CXL performance counters | Memory bandwidth, latency, coherence traffic | Per-device | Linux perf (CXL events), vendor tools | Emerging (CXL 3.1+) |
| TPU | Not publicly documented | MXU utilization, memory bandwidth, ICI traffic | Per-chip, per-pod | TensorFlow profiler, JAX profiler | Software instrumentation |
| Trainium | Neuron Monitor | NeuronCore utilization, memory bandwidth, NeuronLink traffic | Per-chip, per-cluster | Neuron Monitor, CloudWatch, Prometheus | Software instrumentation |
</div>
      Table PC.1: Performance-counter types across hardware. Counter availability varies by vendor, driver version, and hardware generation.

      ## Counter Catalog (detailed list)
      Representative documented counters behind the summary types in Table PC.1 — one row per
      named counter or counter family, not just per hardware class. Exact event names and
      availability vary by architecture generation, driver, and privilege level; the tool
      documentation for the specific part is authoritative (Nsight Compute metric reference for
      NVIDIA names, rocprof/RGP counter lists for AMD, the kernel perf-event list for CPU PMU
      events). Software-instrumentation rows (TPU, Trainium) are profiler-derived rather than
      dedicated hardware counters, as noted in Table PC.1.

      <div class="tablewrap scrollmax freeze-first">
      | Counter / event | Hardware | What it counts | Scope | Access / tool |
|---|---|---|---|---|
| CPU | cycles (CPU_CLK_UNHALTED.THREAD) | Core cycles not halted | Per-core | perf |
| CPU | instructions (INST_RETIRED) | Instructions retired | Per-core | perf |
| CPU | branch-misses | Mispredicted branches | Per-core | perf, PAPI |
| CPU | cache-references / cache-misses | Last-level-cache references and misses | Per-socket (uncore where exposed) | perf |
| CPU | L1-dcache-load-misses | L1 data-cache load misses | Per-core | perf |
| CPU | dTLB-load-misses | Data TLB load misses | Per-core | perf |
| CPU | context-switches / cpu-migrations / page-faults | OS scheduling and paging events | Per-CPU / system | perf stat |
| GPU (NVIDIA) | sm__throughput.avg.pct_of_peak_sustained_elapsed | SM pipe throughput as % of peak sustained | Per-kernel / per-SM | Nsight Compute (CUPTI) |
| GPU (NVIDIA) | dram__throughput.avg.pct_of_peak_sustained_elapsed | DRAM throughput as % of peak sustained | Per-kernel | Nsight Compute (CUPTI) |
| GPU (NVIDIA) | dram__bytes_read.sum / dram__bytes_write.sum | HBM bytes read / written | Per-kernel | Nsight Compute (CUPTI) |
| GPU (NVIDIA) | sm__warps_active.avg.pct_of_peak_sustained_active | Active warps as % of peak sustained-active (occupancy) | Per-SM / per-kernel | Nsight Compute (CUPTI) |
| GPU (NVIDIA) | gpu__time_duration.sum | Kernel duration (ns) | Per-kernel | Nsight Compute / Systems |
| GPU (AMD) | SQ_WAVES | Wavefronts dispatched to compute units | Per-CU / per-kernel | rocprof / RGP |
| GPU (AMD) | SQ_ACTIVE_INST_VALU | Vector-ALU instructions active (VALU utilization proxy) | Per-CU / per-kernel | rocprof / RGP |
| GPU (AMD) | TCC_HIT / TCC_MISS | L2 (texture-cache controller) hits / misses | Per-kernel | rocprof / RGP |
| GPU (AMD) | GRBM_GUI_ACTIVE | Graphics command processor busy cycles | Per-kernel | rocprof / RGP |
| GPU (AMD) | LDS access/conflict counters (SQ_LDS_* family) | Local data store accesses and bank conflicts | Per-CU / per-kernel | rocprof / RGP |
| NIC | rx_bytes / rx_packets / tx_bytes / tx_packets | Bytes/packets received and transmitted | Per-port | ethtool, perfquery |
| NIC | rx_errors / rx_dropped / tx_errors | Receive/transmit errors and drops | Per-port | ethtool, driver stats |
| NIC | PortXmitData / PortRcvData | InfiniBand port byte counters | Per-port | perfquery, ibv_devinfo |
| NIC | LinkDowned / link-down events | Link-down transitions (flap detection) | Per-port | perfquery, mlnx_perf |
| Memory | CAS read/write counts (memory-controller uncore) | DRAM read/write commands issued | Per-channel | Intel MLC, AMD uProf |
| Memory | Row hits / row misses / refresh count | Row-buffer behaviour and refresh overhead | Per-channel / per-DIMM | Vendor memory-controller tools |
| CXL | CXL device PMU read/write bytes + latency histograms | Bytes moved and latency distribution per device (CXL 3.1 PMU) | Per-device | Linux perf (CXL events), vendor tools |
| TPU (software) | MXU utilization (op-time share in MXU ops) | Matrix-unit busy fraction from profiler traces | Per-chip / per-pod | JAX / TensorFlow profiler (software) |
| TPU (software) | HBM bandwidth utilization (profiler) | Profiled HBM traffic vs peak | Per-chip | JAX / TensorFlow profiler (software) |
| Trainium (software) | NeuronCore utilization | NeuronCore busy fraction | Per-chip | Neuron Monitor (software) |
| Trainium (software) | NeuronLink traffic | Interconnect bytes/messages between NeuronCores | Per-cluster | Neuron Monitor (software) |
</div>
      Table PC.2: Detailed performance-counter catalog by hardware domain.
      Names are the documented perf-event / CUPTI-metric / rocprof-counter identifiers where a
      stable public name exists; family rows (e.g. SQ_LDS_*) group vendor-documented variants.

      ## Counter Features and Limitations
      
        - **Hardware vs. software events:** Hardware counters are accurate but limited; software events (tracing, instrumentation) are flexible but add overhead.
        - **Multiplexing:** Limited hardware counters require time-division multiplexing; scaling factors estimate full counts.
        - **Sampling:** Periodic sampling reduces overhead but introduces aliasing; precise event counting requires dedicated counters.
        - **Overflow:** Counters wrap at 32-bit or 64-bit; software must handle overflow and reset.
        - **Permissions:** Hardware counters require root or special privileges; cloud VMs may restrict access.
        - **Profiling perturbation:** Instrumentation adds overhead; sampling reduces perturbation but affects accuracy.
      
    <div class="takeaways"><strong>Takeaways — Performance-Counter Type Comparison</strong>

- Counter availability and semantics differ enough that cross-vendor comparisons need per-tool caveats.
- A missing counter is a blind spot, not evidence of absence of the bottleneck.
- Prefer counters tied to the specific stall or bandwidth question being asked.
</div>
