# Findings — jax

Generated from [`findings.db`](../../findings.db) — 22 findings across 6 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `rocm` | 6 | `3b95c4152cf7` (2026-11-30) | [ROCm] Skip the GPU topology fingerprint check in ROCm CI tests |
| `cpu` | 5 | `ba9ab6e69671` (2026-11-24) | [XLA:CPU] Add vectorized exp2 intrinsics for f32 and f64 on CPU. |
| `cuda` | 5 | `c5de35491e2a` (2026-11-26) | [pallas:mosaic_gpu] Fix `AbstractTMEMRef` equality, hashing, and `update` |
| `tpu` | 4 | `f3766d9d696b` (2026-11-25) | [Pallas:SC] Add tests for unaligned offset vector lengths in indirect DMAs |
| `oneapi` | 1 | `5dfc6388b29f` (2026-10-26) | [OneAPI] Enable Thunky integration |
| `triton` | 1 | `ad098423b80e` (2026-11-30) | [pallas:triton] Use 64-bit offsets for arrays larger than 2 GiB. |
| **all** | **22** | | |

## Findings

### 1. [ROCm] Skip the GPU topology fingerprint check in ROCm CI tests

- **Commit:** `3b95c4152cf78509a9fbd0fdc64019cd4e112afb`
- **Author / Date:** AratiGanesh (2026-11-30)
- **File:** `ci/utilities/rocm_test_env.sh`
- **Backend:** `rocm`
- **Notes:** ROCm: skips the GPU topology fingerprint check in ROCm CI tests, since AMD multi-GPU topologies differ from the NVLink topology the test assumes.

### 2. [ROCm] Switch the pinned ROCm CI legs from 10.1 to 10.2

- **Commit:** `6981256ddf312def0b403210c1895592139068a2`
- **Author / Date:** magaonka-amd (2026-11-23)
- **File:** `ci/run_bazel_test_rocm_rbe.sh`
- **Backend:** `rocm`
- **Notes:** ROCm: switches the pinned ROCm CI legs from 10.1 to 10.2, keeping the AMD XLA plugin validated on the current ROCm release.

### 3. Use static libc++ and C++20 for hermetic ROCm builds

- **Commit:** `a07610730c0a6809bb9ffbe17647e40fa88cdbee`
- **Author / Date:** Pakize Sanal (2026-11-16)
- **File:** `build/rocm/rocm.bazelrc`
- **Backend:** `rocm`
- **Notes:** ROCm: uses static libc++ and C++20 for hermetic ROCm builds, fixing ABI mismatches in the AMD XLA build.

### 4. [ROCm] Trim wheel RUNPATH: drop per-family, tarball, cross-Python and other-depth entries

- **Commit:** `175f26d102c20ea3e4a98fd7cee4022628aaf530`
- **Author / Date:** Gulsum Gudukbay Akbulut (2026-10-16)
- **File:** `jaxlib/rocm/rocm_rpath.bzl`
- **Backend:** `rocm`
- **Notes:** ROCm: trims the wheel RUNPATH (drops per-family, tarball, cross-Python and other-depth entries), fixing library resolution for ROCm jaxlib wheels.

### 5. [ROCm] Fix tests that assume exactly 8 devices

- **Commit:** `d6401f6e7b6605fec25d401fe7ae95b638c23240`
- **Author / Date:** magaonka-amd (2026-11-11)
- **File:** `tests/aot_test.py`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: fixes tests that assume exactly 8 devices, so AMD CI (different device counts) passes.

### 6. [ROCm] Build with the pinned ROCm, not rules_ml_toolchain's test-only one

- **Commit:** `fdbebb4ef1a65f441ee88e599d87ee710e02ee4f`
- **Author / Date:** Gulsum Gudukbay Akbulut (2026-09-22)
- **File:** `MODULE.bazel`
- **Backend:** `rocm`
- **Notes:** ROCm: builds against the pinned ROCm toolchain rather than rules_ml_toolchain's test-only one.

### 7. [OneAPI] Enable Thunky integration

- **Commit:** `5dfc6388b29f0285fc16f9f62c45e35c12b1b11b`
- **Author / Date:** kranipa (2026-10-26)
- **File:** `jaxlib/thunky/custom_call.cc`
- **Backend:** `oneapi`
- **Notes:** OneAPI: enables Thunky (Intel runtime thunk) integration for the XLA:CPU/XPU oneAPI path from Intel-tensorflow.

### 8. [XLA:CPU] Add vectorized exp2 intrinsics for f32 and f64 on CPU.

- **Commit:** `ba9ab6e696713b2c3571c519fbda8eb8fbcc422e`
- **Author / Date:** Peter Hawkins (2026-11-24)
- **File:** `tests/numerics/exp_test.py`
- **Backend:** `cpu`
- **Notes:** XLA:CPU: adds vectorized exp2 intrinsics for f32/f64, an SIMD (AVX/NEON) math-kernel optimization on CPU.

### 9. Add `jax_cpu_flush_subnormals` flag to allow disabling FTZ on CPU.

- **Commit:** `862bd94d62aa464dfbb2c952b29f416648f4793d`
- **Author / Date:** Peter Hawkins (2026-11-24)
- **File:** `jax/_src/compiler.py`
- **Backend:** `cpu`
- **Notes:** Adds a jax_cpu_flush_subnormals flag to allow disabling flush-to-zero on CPU, exposing CPU SIMD rounding behavior to users.

### 10. Add JAX regression test for CPU YNNPACK constant-LHS dot-reduce bug.

- **Commit:** `809352cf7d23dcdbe4709fd34d5a681979a1106c`
- **Author / Date:** Jake VanderPlas (2026-11-17)
- **File:** `jaxlib/xla_client.py`
- **Backend:** `cpu`
- **Notes:** Adds a regression test for a CPU YNNPACK constant-LHS dot-reduce bug, guarding the Arm/x86 CPU matmul kernel.

### 11. Add JAX regression tests for CPU YNNPACK broadcast dot-reduce bugs.

- **Commit:** `75ce26614ff821b14e4343e813e9a0108209484f`
- **Author / Date:** Jake VanderPlas (2026-11-13)
- **File:** `tests/lax_numpy_einsum_test.py`
- **Backend:** `cpu`
- **Notes:** Adds regression tests for CPU YNNPACK broadcast dot-reduce bugs (YNNPACK is JAX's CPU matmul backend).

### 12. Strip device assignment in CPU cache keys

- **Commit:** `12b92072f01857ce43ca45d944850ff918703e57`
- **Author / Date:** Henning Becker (2026-11-23)
- **File:** `jax/_src/cache_key.py`
- **Backend:** `cpu`
- **Notes:** Strips device assignment from CPU compilation cache keys so identical CPU programs reuse compiled kernels.

### 13. Add `is_async` option to `compute_on` for async SparseCore offload.

- **Commit:** `927660ad114e284093ed8ad40d32bb70271e9a1b`
- **Author / Date:** Yanghui Ou (2026-11-20)
- **File:** `jax/_src/compute_on.py`
- **Backend:** `tpu`
- **Notes:** TPU: adds an is_async option to compute_on for asynchronous SparseCore offload, letting the HBM/AX path overlap with SparseCore work.

### 14. [Pallas:SC] Add tests for unaligned offset vector lengths in indirect DMAs

- **Commit:** `f3766d9d696b11ceb2241e27b3be6940f7c0df2e`
- **Author / Date:** jax authors (2026-11-25)
- **File:** `tests/pallas/tpu_sparsecore_pallas_test.py`
- **Backend:** `tpu`
- **Notes:** Pallas SparseCore: adds tests for unaligned offset vector lengths in indirect DMAs on TPU v7.

### 15. [Pallas TPU] Fix lowering of pl.kernel capturing a pinned ref

- **Commit:** `15539b66f4dfab6a2e14e2b4c5ceb38c467bd07f`
- **Author / Date:** guptaishaan (2026-10-21)
- **File:** `jax/_src/pallas/mosaic/pallas_call_registration.py`
- **Backend:** `tpu`
- **Notes:** Pallas TPU bugfix: fixes lowering of a pl.kernel that captures a pinned ref, correcting host/pointer pinning in TPU kernels.

### 16. Skip PinnedBufferTest.test_basic_vmem on TPU < v5

- **Commit:** `b5f1ed33beca4f8f54334d5af9de651f9073e72c`
- **Author / Date:** jax authors (2026-10-27)
- **File:** `tests/pallas/tpu_pallas_state_test.py`
- **Backend:** `tpu`
- **Notes:** Skips PinnedBufferTest.test_basic_vmem on TPU < v5 because pinned host buffers / VMM are unsupported on older TPUs.

### 17. [pallas:triton] Use 64-bit offsets for arrays larger than 2 GiB.

- **Commit:** `ad098423b80ec0406993770f2569ea0f59b9cfb2`
- **Author / Date:** jax authors (2026-11-30)
- **File:** `jax/_src/pallas/triton/lowering.py`
- **Backend:** `triton`
- **Notes:** Pallas Triton: uses 64-bit offsets for arrays larger than 2 GiB, fixing indexing overflow in Triton-generated GPU kernels.

### 18. [Mosaic:GPU] Use explicit CUDA graph node creation API with collective mosaic kernels.

- **Commit:** `3d6f5f57656e7bd8867b6c05f8674ecccb8041b3`
- **Author / Date:** Levon Ter-Grigoryan (2026-10-12)
- **File:** `jaxlib/mosaic/gpu/custom_call.cc`
- **Backend:** `cuda`
- **Notes:** Mosaic GPU: uses the explicit CUDA graph node creation API for collective Mosaic kernels instead of capture, giving deterministic graph construction for multi-GPU kernels.

### 19. Support constructing host memory_space Refs outside jit.

- **Commit:** `cd454bd4d92de993c183c842f149cc1230a1c171`
- **Author / Date:** Sharad Vikram (2026-10-11)
- **File:** `jax/_src/core.py`
- **Backend:** `cuda`
- **Notes:** Supports constructing host memory_space Refs outside jit, enabling pinned/host-memory buffers in Pallas kernels for host-device staging.

### 20. Support JAX AUTO layout for host memory space in XLA.

- **Commit:** `171383a172f511b9edbee503398abfb85520b18d`
- **Author / Date:** jax authors (2026-09-16)
- **File:** `tests/layout_test.py`
- **Backend:** `cuda`
- **Notes:** Supports the JAX AUTO layout for host memory space in XLA, so host-side (unified/pinned) buffers can be sharded automatically.

### 21. Use pinned_host D2H transfers in array_serialization only on GPU.

- **Commit:** `f0d9ce7624b77c9a0d2928534b57a37cc69f7c88`
- **Author / Date:** Robert Dyro (2026-09-30)
- **File:** `jax/experimental/array_serialization/tensorstore_impl.py`
- **Backend:** `cuda`
- **Notes:** Uses pinned_host device-to-host transfers in array serialization only on GPU, avoiding unnecessary host-memory pinning on TPU.

### 22. [pallas:mosaic_gpu] Fix `AbstractTMEMRef` equality, hashing, and `update`

- **Commit:** `c5de35491e2a9a12c630200f5043a143c0bd48cd`
- **Author / Date:** Sergei Lebedev (2026-11-26)
- **File:** `jax/_src/pallas/mosaic_gpu/core.py`
- **Backend:** `cuda`
- **Notes:** Mosaic GPU bugfix: fixes AbstractTMEMRef equality/hashing/update, correcting tensor-memory (TMEM) handling in Blackwell kernels.

