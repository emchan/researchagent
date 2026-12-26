# Page-size + Address-Translation + Migration Matrix
      
      <div class="tablewrap scrollmax freeze-first">| Component | Base Page Size | Large-Page Size | Supported Sizes | Virtual + Physical | Allocator | Page Table | TLB | Migration Granularity |
|---|---|---|---|---|---|---|---|---|
| x86-64 CPU | 4 KiB | 2 MiB, 1 GiB | 4 KiB, 2 MiB, 1 GiB | 4-level or 5-level paging | OS (buddy allocator) | 4-level / 5-level | 64-entry L1, 1536-entry L2 | Page (4 KiB, 2 MiB, 1 GiB) |
| Arm64 CPU | 4 KiB, 16 KiB, 64 KiB | 2 MiB, 512 MiB (config) | 4 KiB, 16 KiB, 64 KiB, 2 MiB | 4-level paging | OS (buddy allocator) | 4-level | Implementation-dependent | Page (4 KiB, 16 KiB, 64 KiB) |
| NVIDIA GPU | 2 MiB (prefer) | 2 MiB or larger | 2 MiB (cudaMalloc* GPU-resident) | GPU virtual address space | CUDA runtime | GPU page tables | GPU TLB | 2 MiB (cudaMallocManaged) |
| CXL-attached memory | 4 KiB (CPU page) | 2 MiB (huge pages) | 4 KiB, 2 MiB | CXL physical address | OS (DAX, pmem) | CXL page tables | CXL TLB | Page (migration via CXL) |</div>
      Table PS.1: Page-size and address-translation across components. Base page sizes from architecture documentation; large-page support varies by OS and hardware.

      ## Address Translation and Migration
      
        - **Page tables:** Multi-level page tables (4-level or 5-level) translate virtual to physical addresses; TLBs cache translations.
        - **Large pages:** Reduce TLB pressure; 2 MiB or 1 GiB pages improve locality for large allocations.
        - **Page faults:** Minor faults (page present, not mapped) vs. major faults (page not in memory); demand paging, prefetch, hints affect performance.
        - **Migration:** NUMA balancing, memory binding, first-touch policy, interleaving; migration granularity is page-sized.
        - **Fragmentation:** Internal fragmentation (page waste) and external fragmentation (contiguous allocation); huge pages reduce fragmentation.
        - **Memory bloat:** Over-allocation, leak, fragmentation; monitoring (numastat, /proc/meminfo) detects bloat.
