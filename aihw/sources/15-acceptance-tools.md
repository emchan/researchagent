# Hardware-Failure & Acceptance Tools

      <div class="takeaways">
        ### Key Takeaways
        
          - Acceptance testing should combine bandwidth tests (nvbandwidth, STREAM, rocm_bandwidth_test), collective correctness/performance (NCCL/RCCL tests), health diagnostics (DCGM diag, amd-smi, rocm-smi), and stress/soak (stressapptest, memtest86+, GPU Burn).
          - Fabric acceptance uses perftest (ib_write_bw, ib_read_lat), ibdiagnet, ibqueryerrors, mlnx_perf, mlxlink; NIC/FEC/BER counters catch link flapping early.
          - RAS tooling (mcelog, rasdaemon, EDAC, Xid logs, ECC/row-remapper events) plus checkpoint→restore→accuracy replay is the only reliable way to catch silent data corruption (SDC) before production.
        
      </div>

      <div class="tablewrap scrollmax freeze-first">
      | Category | Tools | What it validates | Safety notes |
|---|---|---|---|
| GPU memory / bandwidth | nvbandwidth, rocm_bandwidth_test, gpu_burn, memtest86+, memtester, stressapptest, stress-ng | HBM bandwidth, PCIe/NVLink transfer rates, memory errors under load | Soak tests consume rack power; schedule off-peak |
| Collectives | NCCL Tests (all_reduce_perf, all_gather_perf, reduce_scatter_perf, alltoall_perf, sendrecv_perf), RCCL tests, nccl-tests | Bus bandwidth, algorithm choice (ring/tree/NVLS), correctness of reductions | Run full-mesh across all nodes; compare p50/p99 |
| Health / RAS | DCGM (dcgmi diag, dcgmi health, dcgmi stats, dcgmi nvlink), nvidia-smi (ECC, ROW_REMAPPER, Xid), amd-smi, rocm-smi, mcelog, rasdaemon, EDAC, ipmitool/BMC | ECC events, row remapping, NVLink/PCIe errors, thermal/power throttling, FRU health | Baseline before workload; alert on Xid/MCE trends |
| Sanitizers (development) | compute-sanitizer (memcheck, racecheck, synccheck, initcheck) | Races, out-of-bounds, synchronization bugs in kernels | Slow; use on small problem sizes |
| Storage | fio, badblocks, smartctl, nvme self-test, nvme smart-log, nvme sanitize (dangerous), ndctl/daxctl/cxl (CXL) | Checkpoint/NVMe durability, media wear, CXL device health | nvme sanitize destroys data — never in production without approval |
| Network / fabric | perftest suite (ib_write_bw, ib_read_bw, ib_send_lat, ib_write_lat, ib_atomic_*), rping, fi_pingpong, ucx_perftest, ibv_devinfo, ibstat, iblinkinfo, ibnetdiscover, ibqueryerrors, ibdiagnet, mlnx_perf, mlxlink, ethtool -S, iperf3, sockperf | RDMA bandwidth/latency, link errors, FEC/BER, congestion (PFC/ECN), topology discovery | Run pairwise across leaves/spines; record counters before/after |
| HPC benchmarks | OSU Micro-Benchmarks, Intel MPI Benchmarks, HPL, HPL-MxP, HPCG, DGEMM, STREAM | End-to-end FLOPs, interconnect latency, memory bandwidth | Compare against vendor-tuned baselines, not marketing numbers |
| Vendor acceptance | AMD RVS, rocm_bandwidth_test, RDC; Habana/Gaudi hl_qual, hl-smi, xpu-smi; OCP/OEM diagnostics; cloud provider instance checks | Vendor-specific qualification of nodes/racks | Version-match tools to driver/firmware; record versions |
</div>
      Table AT.1: Hardware-failure and acceptance tool categories. Tool names/syntax should be re-verified against installed versions; fault/failure injection is "safe only" in staging, never production.

      ## NUMA / Chiplet / NIC Diagnostics Quick Reference
      <pre><code># NUMA topology and policy
numactl -H                 # show nodes, CPUs, sizes
numastat                   # per-node allocation / hit/miss counters
hwloc-ls ; lstopo          # full hierarchy incl. bridges, NICs, GPUs
numactl --cpunodebind=0 --membind=0 ./app   # bind process to node 0

# GPU / accelerator topology
nvidia-smi topo -m         # CPU-GPU-GPU-NIC affinity matrix
nvidia-smi -q -d ECC,TEMP,POWER ; amd-smi ; rocm-smi

# NIC / RDMA fabric
ibv_devinfo ; ibstat ; rdma link ; ethtool -S &lt;iface&gt; ; ethtool -t &lt;iface&gt;
ib_write_bw -d mlx5_0 -x 3        # server side ; client adds server IP
ibqueryerrors ; ibdiagnet ; mlnx_perf ; mlxlink

# CXL
cxl list -vvv ; ndctl ; daxctl ; numactl --hardware</code></pre>
      <p class="caption">Code AT.1: Diagnostic command reference (Linux). Commands are standard tool names; exact flags vary by distribution/driver version — verify syntax before production use.
