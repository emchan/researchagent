# 15. A textbook open-source GPU: Vortex

**Gist.** Vortex is an open-source RISC-V-based GPU: a SIMT machine where warps of threads execute
in lockstep on RISC-V cores augmented with graphics/compute extensions. It is the clearest public
specimen of what a GPU front-end looks like without proprietary ISA secrecy — thread scheduling,
warp divergence handling, and memory coalescing are all inspectable in source.

**Where the detail lives.** Full chapter — architecture walkthrough, thread-block/warp mechanics
and the mapping back to commercial GPUs: [appendix — Vortex](../appendix/index.html#5-a-textbook-open-source-gpu-vortex).
Adjacent homes: `hwaccel` (kernel families/backends), `isagent` (GPU ISA families).
