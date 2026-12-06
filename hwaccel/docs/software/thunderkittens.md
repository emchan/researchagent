# Findings — thunderkittens

Generated from [`findings.db`](../../findings.db) — 19 findings across 2 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 18 | `5e4d4a5ef928` (2026-09-12) | Add FP8-output and FP4-output Vera Rubin GEMMs |
| `cpu` | 1 | `02e9acbd8c33` (2026-06-15) | Ban bare `char` as TK element type to support ARM CPUs |
| **all** | **19** | | |

## Findings

### 1. Add SM107 support and Vera Rubin FP8/NVFP4 GEMMs

- **Commit:** `f6e16dcc7faeae7b55ccba95fae43590dd61f084`
- **Author / Date:** Dylan Lim (2026-09-10)
- **File:** `include/common/base_types.cuh`
- **Backend:** `cuda`
- **Notes:** Adds SM107 support plus Vera Rubin FP8/NVFP4 GEMM kernels, targeting NVIDIA's next-gen Rubin architecture.

### 2. Add FP8-output and FP4-output Vera Rubin GEMMs

- **Commit:** `5e4d4a5ef9280c0fdf9ebdb92ca392e03dfafe15`
- **Author / Date:** Dylan Lim (2026-09-12)
- **File:** `include/ops/group/memory/tile/tensor_to_register.cuh`
- **Backend:** `cuda`
- **Notes:** Adds FP8-output and FP4-output Vera Rubin GEMMs, extending low-precision accumulation paths.

### 3. Add initial support for SM120

- **Commit:** `d60dc3259b1c347c98796d569097041c6d4e8ef6`
- **Author / Date:** Stuart Sul (2026-05-09)
- **File:** `include/common/base_types.cuh`
- **Backend:** `cuda`
- **Notes:** Adds initial SM120 (GeForce Blackwell) support to the tile primitives.

### 4. Ban bare `char` as TK element type to support ARM CPUs

- **Commit:** `02e9acbd8c330564357a9e2df929e938ac67d6d0`
- **Author / Date:** Stuart Sul (2026-06-15)
- **File:** `include/common/base_types.cuh`
- **Backend:** `cpu`
- **Notes:** Bans bare `char` as a kitten element type to support ARM CPUs, where char is unsigned and breaks the assumed numeric semantics.

### 5. Allow pinned memory

- **Commit:** `41f4c2a7e4246911e4ed2b7ced8ea13bfd295e7f`
- **Author / Date:** Stuart Sul (2026-05-11)
- **File:** `include/pyutils/torchutils.cuh`
- **Backend:** `cuda`
- **Notes:** Allows pinned host memory in the allocation path, so host-side buffers used for H2D staging can be pinned (cudaMallocHost/cudaHostRegister).

### 6. Add KITTENS_NO_HOST flag for JIT compilation use case

- **Commit:** `d6553cbde0ca191e8c86cbd766eb6df0fabdc648`
- **Author / Date:** Stuart Sul (2026-03-17)
- **File:** `include/common/util.cuh`
- **Backend:** `cuda`
- **Notes:** Adds the KITTENS_NO_HOST flag for JIT-compilation use cases, separating device-only from host-side headers.

### 7. Fix alignment for NVRTC compilation on CUDA 13

- **Commit:** `0230013a72b51338a137b50f69538ec69d4d4675`
- **Author / Date:** Stuart Sul (2026-08-18)
- **File:** `include/kittens.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes struct alignment for NVRTC compilation under CUDA 13.

### 8. Fix compiler ordering around mbarrier waits

- **Commit:** `b62aa1528b62918ade5910f8677f1576a0b8af1a`
- **Author / Date:** Dylan Lim (2026-09-10)
- **File:** `include/ops/group/util/sync.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes compiler ordering around mbarrier waits — a memory-ordering bug that could let loads be hoisted above the barrier.

### 9. Fix 4D TMA cache hint operand index

- **Commit:** `5465bcedb0b929cc7a1f2950aefa23ccdd77853b`
- **Author / Date:** nashbrown (2026-08-25)
- **File:** `include/ops/thread/memory/tile/tma.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes the 4D TMA cache-hint operand index, correcting a TMA descriptor field for 4-dimensional tensors.

### 10. Prefetch TMA descriptors

- **Commit:** `7c60e09125b624cee4f4f2dc40f8f84141827222`
- **Author / Date:** Stuart Sul (2026-02-02)
- **File:** `kernels/gemm/mxfp8_b200/mxfp8_b200_gemm.cu`
- **Backend:** `cuda`
- **Notes:** Prefetches TMA descriptors to hide descriptor-fetch latency at kernel start.

### 11. Add generic non-tensor TMA transfers

- **Commit:** `ee78e1df719b211b78afb85f1e77b50c6b4e54cc`
- **Author / Date:** Stuart Sul (2026-02-02)
- **File:** `include/ops/group/util/tma.cuh`
- **Backend:** `cuda`
- **Notes:** Adds generic non-tensor TMA transfers for copies that do not fit the tensor-map path.

### 12. Add non-aligned cluster synchronization primitives

- **Commit:** `82628bee3210490bd4c3e9d531a6d8240497e522`
- **Author / Date:** Stuart Sul (2026-01-31)
- **File:** `include/ops/group/group.cuh`
- **Backend:** `cuda`
- **Notes:** Adds non-aligned cluster synchronization primitives, allowing thread-block clusters whose sizes are not a power of two.

### 13. Use persistent kernel for short sequence lengths (<=4096) in causal MHA (#186)

- **Commit:** `e92bb1c065b6148f3979f320b9f67dbe8eec516e`
- **Author / Date:** nashbrown (2026-03-24)
- **File:** `kernels/attention/bf16_b300_mha_causal/bf16_b300_mha_causal.cu`
- **Backend:** `cuda`
- **Notes:** Uses a persistent kernel for short sequence lengths (<=4096) in causal MHA, avoiding repeated launch/setup overhead.

### 14. Only enable cluster_dims on blackwell for 2-CTA matmul; on Hopper this is unneeded and kills perf (up to -100 TFLOPs)

- **Commit:** `909d64bee3bd4e52b5e35e8c53d5423b47cb7524`
- **Author / Date:** Stuart Sul (2025-10-09)
- **File:** `prototype/lcf/lcf.cuh`
- **Backend:** `cuda`
- **Notes:** Only enables cluster_dims on Blackwell for 2-CTA matmul; on Hopper it is unneeded and cost up to 100 TFLOPs — a perf-regression fix.

### 15. Add SM90 INT8 GEMM kernel

- **Commit:** `9375665b74f8cfd15ae7b093d0b4ec36f4ab4c4f`
- **Author / Date:** Stuart Sul (2026-05-09)
- **File:** `kernels/gemm/int8_h100/int8_h100_gemm.cu`
- **Backend:** `cuda`
- **Notes:** Adds an SM90 INT8 GEMM kernel.

### 16. Add INT8 support for Hopper wgmma

- **Commit:** `fc6b1e18d91cfe46f99e4af22f00c52101580482`
- **Author / Date:** Stuart Sul (2026-05-09)
- **File:** `include/ops/thread/util/util.cuh`
- **Backend:** `cuda`
- **Notes:** Adds INT8 support for Hopper wgmma instructions.

### 17. Make Hopper-compatible

- **Commit:** `d5f5b4df279900492679c145e93531a1863ce82d`
- **Author / Date:** Stuart Sul (2026-01-13)
- **File:** `kernels/gemm/common.cuh`
- **Backend:** `cuda`
- **Notes:** Makes the kernels Hopper (SM90) compatible after the Blackwell-first rewrite.

### 18. Use the newer FlashAttention 4 API for both Hopper and Blackwell

- **Commit:** `55fee06edd1f13e876238436ef7d35e6f5597d7f`
- **Author / Date:** Stuart Sul (2026-04-07)
- **File:** `kernels/parallel/ring_attn/benchmark.py`
- **Backend:** `cuda`
- **Notes:** Uses the newer FlashAttention-4 API for both Hopper and Blackwell, unifying the attention kernel interface.

### 19. add educational Blackwell series

- **Commit:** `a08c28aad5aca73bd0268aefefbf9c291b7fbe54`
- **Author / Date:** Stuart Sul (2026-02-07)
- **File:** `kernels/gemm/educational_b200/launch.cu`
- **Backend:** `cuda`
- **Notes:** Adds an educational Blackwell kernel series (progressive examples of the tcgen05/TMA pipeline).

