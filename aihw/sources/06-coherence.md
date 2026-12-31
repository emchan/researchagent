# Coherence + Memory Ordering + Data Exclusivity
      
      <div class="takeaways">
        ### Key Takeaways
        
          - Coherence protocols (MESI, MESIF, MOESI) ensure that multiple caches observe a consistent view of memory; they use invalidation, eviction, write-back, write-through, and RFO (read-for-ownership).
          - Memory ordering (acquire/release, fences, barriers) controls the visibility of memory operations across threads and devices; atomic read-modify-write operations provide synchronization primitives.
          - Data exclusivity prevents races; false sharing (different variables on same cache line) and true sharing (same variable) degrade performance; software must manage ownership explicitly for non-coherent scratchpads.
        
      </div>

      ## Coherence Protocols
      <div class="tablewrap scrollmax freeze-first">
      | Protocol | States | Use Case | Overhead |
|---|---|---|---|
| MESI | Modified, Exclusive, Shared, Invalid | Basic cache coherence | Invalidation traffic |
| MESIF | Modified, Exclusive, Shared, Invalid, Forward | Intel QPI/UPI (multi-socket) | Forward state reduces bus traffic |
| MOESI | Modified, Owned, Exclusive, Shared, Invalid | AMD Infinity Fabric (multi-die) | Owned state allows shared dirty data |
| CXL.cache / CXL.mem | Device coherence, back-invalidation | CXL-attached memory | Back-invalidation adds latency |
| NVLink-C2C | CPU-GPU coherent (GH200) | Grace-Hopper superchip | Hardware-managed coherence |
</div>
      Table CO.1: Cache coherence protocols and their use cases.

      ## Memory Ordering and Fences
      
        - **Acquire / release semantics:** Prevent reordering across synchronization points; acquire loads, release stores.
        - **Fences:** `__threadfence()` (GPU), `__threadfence_system()` (CPU-GPU), `mfence` / `sfence` / `lfence` (x86), `dmb` / `dsb` / `isb` (Arm).
        - **Atomic operations:** `atomicAdd`, `atomicCAS`, `fetch_add`, `compare_exchange`; provide lock-free synchronization.
        - **Barriers:** `__syncthreads()` (GPU), `bar.sync` (GPU), `membar` (GPU), `fence` (Arm).
        - **Async copy:** `cp.async` (GPU), DMA engines, commit / wait primitives; overlap computation and data movement.
      

      ## Data Exclusivity and Races
      
        - **True sharing:** Multiple threads access the same variable; requires synchronization (locks, atomics).
        - **False sharing:** Different variables on the same cache line; causes unnecessary invalidation traffic; mitigate with padding, alignment, per-thread allocation.
        - **Races:** Read-after-write, write-after-read, write-after-write hazards; software must enforce ordering.
        - **Atomic reduction order:** Floating-point non-associativity means atomic reductions are not reproducible; affects accuracy and debugging.
