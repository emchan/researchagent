# Page-size + Address-Translation + Migration Matrix

Page-size matrix / Table PS.1 — page size and address translation across components

<div class="tablewrap scrollmax freeze-first">
| Component | Base Page Size | Large-Page Size | Supported Sizes | Virtual + Physical | Allocator | Page Table | TLB | Migration Granularity |
|---|---|---|---|---|---|---|---|---|
| x86-64 CPU | 4 KiB | 2 MiB, 1 GiB | 4 KiB, 2 MiB, 1 GiB | 4-level or 5-level paging | OS (buddy allocator) | 4-level / 5-level | 64-entry L1, 1536-entry L2 | Page (4 KiB, 2 MiB, 1 GiB) |
| Arm64 CPU | 4 KiB, 16 KiB, 64 KiB | 2 MiB, 512 MiB (config) | 4 KiB, 16 KiB, 64 KiB, 2 MiB | 4-level paging | OS (buddy allocator) | 4-level | Implementation-dependent | Page (4 KiB, 16 KiB, 64 KiB) |
| NVIDIA GPU | 2 MiB (prefer) | 2 MiB or larger | 2 MiB (cudaMalloc* GPU-resident) | GPU virtual address space | CUDA runtime | GPU page tables | GPU TLB | 2 MiB (cudaMallocManaged) |
| CXL-attached memory | 4 KiB (CPU page) | 2 MiB (huge pages) | 4 KiB, 2 MiB | CXL physical address | OS (DAX, pmem) | CXL page tables | CXL TLB | Page (migration via CXL) |
</div>
Table PS.1: Page-size and address-translation across components. Base page sizes from architecture documentation; large-page support varies by OS and hardware. TLB entry counts in the x86-64 row are representative, not per-microarchitecture constants — verify against the specific part before using them in performance claims.

## Address Translation and Migration

- **Page tables:** Multi-level page tables (4-level or 5-level) translate virtual to physical addresses; TLBs cache translations.
- **Large pages:** Reduce TLB pressure; 2 MiB or 1 GiB pages improve locality for large allocations.
- **Page faults:** Minor faults (page present, not mapped) vs. major faults (page not in memory); demand paging, prefetch, hints affect performance.
- **Migration:** NUMA balancing, memory binding, first-touch policy, interleaving; migration granularity is page-sized.
- **Fragmentation:** Internal fragmentation (page waste) and external fragmentation (contiguous allocation); huge pages reduce fragmentation.
- **Memory bloat:** Over-allocation, leak, fragmentation; monitoring (numastat, /proc/meminfo) detects bloat.

## TLB reach arithmetic (estimate — arithmetic shown)

TLB reach = entries × page size; the arithmetic below is derived from Table PS.1's own x86-64 row (64-entry L1, 1536-entry L2), so it is an <span class="tag tag-estimate">estimate</span> of that configuration, not a vendor spec:

- **L1 dTLB reach:** 64 × 4 KiB = 256 KiB of address space covered by the L1 TLB at base page size; the same 64 entries cover 64 × 2 MiB = **128 MiB** with large pages — a 512× reach increase per entry.
- **L2 STLB reach:** 1536 × 4 KiB = 6 MiB at base pages; 1536 × 2 MiB = **3 GiB** with large pages.
- **Arm64 base-page options:** the same entry counts yield 4× (16 KiB) or 16× (64 KiB) the L1 reach of a 4 KiB configuration — larger base pages buy reach at the cost of internal fragmentation per allocation, which is why the Arm64 row offers a choice rather than one size.
- **Migration granularity follows page size:** a NUMA migration or first-touch fault moves at least one page; a 2 MiB page moves 512× more data per event than a 4 KiB page, so large pages trade fault/migration event count for per-event volume. This is why the GPU row's migration granularity is fixed at 2 MiB (cudaMallocManaged) while CPU rows expose 4 KiB/2 MiB/1 GiB choices.

These are the mechanisms behind the takeaways below; the [coherence matrix](#coherence-matrix) chapter covers the ordering side of the same kernels, and the [master-memory chapter](#master-memory) lists the OS tooling (numastat, migrate_pages, move_pages, numactl/mbind) used to observe and force the placement decisions this table describes. CXL-attached memory (last row) inherits CPU page semantics through the DAX path, but adds link latency (~200–300 ns estimate, [interconnect chapter](#interconnect)) to every translation miss that reaches the device — treat CXL rows as design inputs for large-footprint kernels, not as free capacity.

<div class="takeaways"><strong>Takeaways — Page-size + Address-Translation</strong>

- Page size and translation behavior affect TLB reach, migration cost, and latency tails; reach scales linearly with page size at fixed entry count (arithmetic above).
- Treat translation/migration rows as design inputs, not afterthoughts, for large-footprint kernels.
- Unverified cells need vendor documentation before use in performance claims.
- Migration granularity is page-sized: large pages reduce fault/migration event count but raise per-event volume — the trade differs per component row.
</div>