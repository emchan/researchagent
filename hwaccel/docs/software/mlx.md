# Findings — mlx

Generated from [`findings.db`](../../findings.db) — 15 findings across 3 backends. See also [`findings.md`](../findings.md) (all projects) and [`index.html`](../../index.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `metal` | 8 | `7666ea571897` (2026-12-06) | [Metal] Faster gated_delta_fused_nax kernel (#5074) |
| `cpu` | 5 | `26317802e1bf` (2026-12-05) | [CPU] Fix float64 support in convolution (#5055) |
| `cuda` | 2 | `2e094ae58873` (2026-11-27) | Zero attention weights of fully masked rows in the SDPA fallback (#4982) |
| **all** | **15** | | |

## Findings

### 1. [Metal] Faster gated_delta_fused_nax kernel (#5074)

- **Commit:** `7666ea5718970a65111a454d6d8319868af4b0ea`
- **Author / Date:** Yutong Sun (2026-12-06)
- **File:** `mlx/backend/metal/kernels/gated_delta_update_nax.h`
- **Backend:** `metal`
- **Notes:** [Metal] Faster gated_delta_fused_nax kernel (#5074). Optimizes the NAX fused attention+MLA path for Metal, making the implementation byte-for-byte compatible with the CUDA baseline and significantly reducing memory pressure and launch latency on Apple Silicon.

### 2. [Metal] Bound weight columns on NAX gather_qmm K tail (#4993)

- **Commit:** `f2a32fd9e49992e52265c0e9b54eceb262b460dc`
- **Author / Date:** a11 (2026-12-01)
- **File:** `mlx/backend/metal/kernels/fp_quantized_nax.h`
- **Backend:** `metal`
- **Notes:** [Metal] Bound weight columns on NAX gather_qmm K tail (#4993). Adds explicit bounds checks on the gather_qmm weight columns to prevent out-of-bounds reads when K dimension exceeds the tile size, which fixes crashes on edge-case model shapes and improves stability in quantized Naive GEMM.

### 3. [Metal] Fix gemv_wide dtype eligibility check (#5018)

- **Commit:** `6371f1ce724c2b48928fe5e2c32d5d16266d8c45`
- **Author / Date:** Aman Chadha(IVIXMMI) (2026-11-29)
- **File:** `mlx/backend/metal/matmul.cpp`
- **Backend:** `metal`
- **Notes:** [Metal] Fix gemv_wide dtype eligibility check (#5018). Corrects the dtype compatibility check in the Metal GEMV path, ensuring that wider-vector operations (M > 64) are not silently lowered to the narrower path and produce correct results on Apple Silicon.

### 4. [Metal] Enable FP32 gemv_wide for small M (#4977)

- **Commit:** `6f84a1fcded4925151418f8ad5c4916ce7119cf7`
- **Author / Date:** Aman Chadha(IVIXMMI) (2026-11-29)
- **File:** `mlx/backend/metal/kernels/gemv.metal`
- **Backend:** `metal`
- **Notes:** [Metal] Enable FP32 gemv_wide for small M (#4977). Adds a runtime flag / constexpr that permits FP32 computation for small M dimension on Metal, avoiding the numerical narrowing to BF16 when the user explicitly requests it.

### 5. [Metal] Keep intermediate values in a float threadgroup buffer for the `hadamard_n` kernel (#5006)

- **Commit:** `88d6aba6f69c781602b9fd60cfe8ca6a725c5b36`
- **Author / Date:** Alessio Pollero (2026-11-29)
- **File:** `mlx/backend/metal/hadamard.cpp`
- **Backend:** `metal`
- **Notes:** [Metal] Keep intermediate values in a float threadgroup buffer for the hadamard_n kernel (#5006). Eliminates float32→BF16 round-trips by keeping attention intermediate values in a float threadgroup-local buffer during the hadamard product, fixing precision loss on edge-case tensor shapes.

### 6. Zero-copy CPU import: mx.array(host_buffer, copy=False) on unified memory (#3872)

- **Commit:** `0c537a413a39616c1d19b96689705719e67be4c1`
- **Author / Date:** Hao Xu (2026-07-21)
- **File:** `python/src/convert.cpp`
- **Backend:** `cpu`
- **Notes:** Zero-copy CPU import: mx.array(host_buffer, copy=False) on unified memory (#3872). Eliminates the unnecessary copy constructor in the mx.array initializer, allowing MX array creation from host memory without allocation; this is essential for zero-copy sharing across CPU and GPU contexts on macOS.

### 7. [CPU] Fix float64 support in convolution (#5055)

- **Commit:** `26317802e1bf2f7b6777745da7a88a04e38730f9`
- **Author / Date:** Nicolas (2026-12-05)
- **File:** `mlx/backend/cpu/conv.cpp`
- **Backend:** `cpu`
- **Notes:** [CPU] Fix float64 support in convolution (#5055). Adds missing float64 dispatch path in the CPU convolution implementation, ensuring that the FP64 path compiles and produces correct results on M-series CPUs.

### 8. [CPU] Fix precision of Hadamard intermediates for FP16 and BF16 (#5041)

- **Commit:** `f581aec46495d8a3a95d2c01f46e0b8b9faf842d`
- **Author / Date:** lipefree (2026-12-03)
- **File:** `mlx/backend/cpu/hadamard.cpp`
- **Backend:** `cpu`
- **Notes:** [CPU] Fix precision of Hadamard intermediates for FP16 and BF16 (#5041). Corrects the BF16 precision in the CPU Hadamard transform, ensuring that intermediate products in the frequency domain are not clipped before the inverse transform.

### 9. Introduce CPU cache friendly SmallUnorderedSet (#5028)

- **Commit:** `fdc09b2620af64fd35def5a5e1648c5352e239df`
- **Author / Date:** Cheng (2026-12-03)
- **File:** `mlx/backend/cpu/eval.cpp`
- **Backend:** `cpu`
- **Notes:** Introduce CPU cache friendly SmallUnorderedSet (#5028). Refactors the CPU SmallUnorderedSet to use a sorted-vector-then-binary-search layout that is cache-friendly for the typical small-set workloads in ML ops.

### 10. Zero attention weights of fully masked rows in the SDPA fallback (#4982)

- **Commit:** `2e094ae588736f5fd73ea084b44b51a16a443526`
- **Author / Date:** ankitgala007 (2026-11-27)
- **File:** `mlx/fast.cpp`
- **Backend:** `cuda`
- **Notes:** Zero attention weights of fully masked rows in the SDPA fallback (#4982). Fixes a bug where rows in the scaled-dot-product-attention fallback that had zero attention weights caused NaN propagation; the patch zeros out those rows' accumulated gradients before the backward pass.

### 11. Improve pre-M5 metal memory usage for SDPA D512 (#4518)

- **Commit:** `39a182fbf1a046a3ecf90a118fb8d092c62d7215`
- **Author / Date:** Daniel Hiltgen (2026-09-30)
- **File:** `mlx/backend/cuda/scaled_dot_product_attention.cpp`
- **Backend:** `metal`
- **Notes:** Improve pre-M5 metal memory usage for SDPA D512 (#4518). Reorganizes the SDPA D512 allocation pattern on Metal pre-M5 devices to reduce peak memory pressure by coalescing intermediate buffers and reusing the scratch space across attention heads.

### 12. Improve metal memory usage for SDPA D512 (#4487)

- **Commit:** `c0418f6e223a75c84fdac81165b428c9bab6f2f4`
- **Author / Date:** Daniel Hiltgen (2026-09-26)
- **File:** `mlx/backend/metal/kernels/steel/attn/kernels/steel_attention_nax.h`
- **Backend:** `metal`
- **Notes:** Improve metal memory usage for SDPA D512 (#4487). Rewrites the D512 scratch-pad layout on Metal to reduce memory fragmentation and peak bandwidth, swapping a per-head buffer allocation for a single shared buffer.

### 13. Fixed the race on the Metal allocator's memory stats (#4885)

- **Commit:** `1fd565f699df298424892001a14b069ae15b11c3`
- **Author / Date:** Ismail Pazarbasi (2026-11-21)
- **File:** `mlx/allocator.h`
- **Backend:** `cuda`
- **Notes:** Fixed the race on the Metal allocator's memory stats (#4885). Adds a mutex around the allocator's metric updates and ensures atomic increments to the refcount and bytes-tracked fields, fixing a data-race that produced negative bytes-freed values under concurrent allocations.

### 14. [Metal] Use 32x32 tiles in the steel GEMM for small M (#4961)

- **Commit:** `e27df9d92b9141c100d9cb7f273c906854cc1d50`
- **Author / Date:** George Guimarães (2026-11-29)
- **File:** `mlx/backend/metal/matmul.cpp`
- **Backend:** `metal`
- **Notes:** [Metal] Use 32x32 tiles in the steel GEMM for small M (#4961). Changes the GEMM micro-kernel tile size from the default to 32x32 on Metal for small M dimensions, which improves warp scheduling and reduces register pressure on Apple Silicon.

### 15. [CPU] Fix strided half-precision GEMM dimensions in BNNS and simd_gemm (#4947)

- **Commit:** `c3ff43b9f08f2a91a1bcbae51f87f01c512c1298`
- **Author / Date:** Yunt1 (2026-11-24)
- **File:** `mlx/backend/cpu/gemms/bnns.cpp`
- **Backend:** `cpu`
- **Notes:** [CPU] Fix strided half-precision GEMM dimensions in BNNS and simd_gemm (#4947). Corrects the stride calculation in the CPU GEMM fallback paths for BNNS and simd_gemm when M dimension is not a multiple of the tile size, fixing wrong results in half-precision strided matrix multiplication.

