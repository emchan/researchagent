# On-Chip Memory
      
      <div class="takeaways">
        ### Key Takeaways
        
          - On-chip memory includes register files, caches (L1/L2/L3), scratchpads, accumulators, tensor memory (TMEM), SBUF/PSUM, LDS, Infinity Cache, cluster cache, shared memory.
          - Capacity varies 100x across architectures: TPU Ironwood has large SRAM scratchpads; Groq LPU is SRAM-only (tens of GB per wafer); CPU caches are smaller but coherent.
          - Coherence, banking, conflicts, retention, ECC, RAS, reset, checkpoint, restore affect performance and reliability; software must manage layout, synchronization, and data movement explicitly for scratchpads.
        
      </div>

      ## Memory Hierarchy Comparison
      <div class="tablewrap scrollmax freeze-first">
      | Architecture | Register File | L1 Cache | L2 Cache | L3 / LLC | Scratchpad / SRAM | Coherence |
|---|---|---|---|---|---|---|
| Intel Xeon (AMX) | Architected registers | 32–48 KB | 1–2 MB per core | Shared LLC (100s of MB) | AMX tiles (8 per core, 1 KB each) | MESIF (cache-coherent) |
| NVIDIA H100 | Per-thread registers | Shared memory / L1 (combined) | L2 cache (50 MB) | HBM (80 GB) | Shared memory (program-managed) | Non-coherent (software-managed) |
| Google TPU Ironwood | Not publicly documented | On-chip SRAM | On-chip SRAM | HBM (192 GiB) | MXU accumulator tiles | Non-coherent (explicit data movement) |
| Groq LPU | Not publicly documented | SRAM-only (no DRAM) | SRAM-only | SRAM-only | Large SRAM arrays (tens of GB per wafer) | Non-coherent (deterministic scheduling) |
| SambaNova SN40L | Not publicly documented | PMU SRAM (520 MiB on-chip) | Co-packaged HBM (64 GiB) | DDR DRAM (up to 1.5 TiB) | RDU (reconfigurable data unit) | Non-coherent (three-tier memory) |
</div>
      Table OM.1: On-chip memory hierarchy across architectures. Capacities from vendor specs; coherence models from ISA documentation.

      ## Memory Types and Use Cases
      
        - **Register files:** Fastest, smallest; per-thread or per-core;architected by ISA.
        - **Caches (L1/L2/L3):** Hardware-managed; coherent (CPU) or non-coherent (GPU); reduce memory latency.
        - **Scratchpads / SRAM:** Software-managed; explicit data movement; TPU, Groq, SambaNova use large SRAM arrays.
        - **Accumulators:** MXU partial sums, tensor cores accumulate in tile registers; precision affects accuracy.
        - **Tensor memory (TMEM):** Intel AMX tiles; 2D registers for matrix operations.
        - **SBUF / PSUM:** AWS NeuronCore scratchpad and partial-sum buffers.
        - **LDS (Local Data Share):** AMD CDNA shared memory; program-managed, banked.
        - **Infinity Cache / cluster cache:** AMD MI300X large L3 cache; reduces HBM bandwidth demand.
