# Findings — rccl

Generated from [`findings.db`](../../findings.db) — 19 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `rocm` | 19 | `3d4813d99196` (2026-01-21) | applying the changes from net_ib.cc to rocm_net_ib.cc  to ensure DMABUF-disabled configura |
| **all** | **19** | | |

## Findings

### 1. applying the changes from net_ib.cc to rocm_net_ib.cc  to ensure DMABUF-disabled configurations are respected. (#2152)

- **Commit:** `3d4813d99196bb349eccd50a925e2addc8f1622c`
- **Author / Date:** mberenjk (2026-01-21)
- **File:** `src/transport/net_ib_rocm.cc`
- **Backend:** `rocm`
- **Notes:** Applies the net_ib.cc changes to rocm_net_ib.cc so DMABUF-disabled configurations are respected on the ROCm IB transport.

### 2. Adding a check to respect DMABUF being disabled by the user (#2076)

- **Commit:** `9a443f305499e768095c4deabce075c5ad7927d5`
- **Author / Date:** mberenjk (2026-01-21)
- **File:** `src/include/net.h`
- **Backend:** `rocm`
- **Notes:** Adds a check to respect the user disabling DMABUF, falling back to non-DMA-BUF memory import for GPU buffers on ROCm.

### 3. [DEVICE] Switch to amd-smi from rocm-smi (#1759)

- **Commit:** `cd745b1f4b940aadf6c215ccbaa0f4a9a140ed09`
- **Author / Date:** Nilesh M Negi (2026-01-21)
- **File:** `src/misc/rocm_smi_wrap.cc`
- **Backend:** `rocm`
- **Notes:** [DEVICE] Switches topology/health queries from rocm-smi to amd-smi for ROCm device detection.

### 4. fix bug in reduce kernel bfloat16 for ROCm >= 6.0 (#2139)

- **Commit:** `fa366ac03fbd0e965ed0877b1db816b02a2eb19f`
- **Author / Date:** prasanna-amd (2026-01-20)
- **File:** `src/device/reduce_kernel.h`
- **Backend:** `rocm`
- **Notes:** Fixes a bug in the bfloat16 reduce kernel for ROCm >= 6.0 (HIP bf16 intrinsic change), correcting all-reduce numerics on AMD.

### 5. GDA support for alltoall via rocshmem integration (#2099)

- **Commit:** `27648b09008521e7ce2a3defd20152d3cce54c86`
- **Author / Date:** Nusrat Islam (2026-01-09)
- **File:** `src/init.cc`
- **Backend:** `rocm`
- **Notes:** Adds GPUDirect Async (GDA) support for AllToAll via rocSHMEM integration, a ROCm-native device-initiated communication path.

### 6. Add check for P2pPolicy for rocm-ib (#2122)

- **Commit:** `d0d00c33ee70e808eb693816095f5234b7797faf`
- **Author / Date:** Karthikeyan Arumugam (2026-01-09)
- **File:** `src/transport/net.cc`
- **Backend:** `rocm`
- **Notes:** Adds a P2P-policy check for the ROCm IB transport so peer-to-peer fallback is honored.

### 7. [NAVI3X] [MI308X] Fix UT hangs and failures for ROCm RCCL builds (#2124)

- **Commit:** `e905d52fc0125eb5a73a03cf86d64baec9211070`
- **Author / Date:** Kapil S. Pawar (2026-01-08)
- **File:** `toolchain-linux.cmake`
- **Backend:** `rocm`
- **Notes:** Fixes unit-test hangs and failures for Navi3X/MI308X ROCm RCCL builds.

### 8. Navi4 LL enablement and tuning (#2095)

- **Commit:** `9545ae04b2c0b4c0590b5f0be4ae65a034ead317`
- **Author / Date:** Avinash (2026-01-05)
- **File:** `src/enqueue.cc`
- **Backend:** `rocm`
- **Notes:** Enables and tunes the LL (low-latency) protocol for Navi4 (RDNA4 / gfx12), bringing RCCL latency-optimal kernels to AMD consumer GPUs.

### 9. gfx950: restrict maxChannels to 48 for multi-node collectives (#2116)

- **Commit:** `f756aa9add28d7d751453d9ff635919128830ff2`
- **Author / Date:** Nusrat Islam (2025-12-31)
- **File:** `src/enqueue.cc`
- **Backend:** `rocm`
- **Notes:** gfx950 (MI355X): restricts maxChannels to 48 for multi-node collectives, fixing a channel over-allocation performance problem.

### 10. Virtual device enablement ( Minimal changes ) (#2110)

- **Commit:** `6f62165369459e32fee4d04bcd3761ef160db71f`
- **Author / Date:** Avinash (2025-12-25)
- **File:** `src/graph/topo.cc`
- **Backend:** `rocm`
- **Notes:** Enables virtual-device support (minimal changes) so RCCL can operate on AMD vGPU/sliced devices.

### 11. Add support for AMD AINIC within RCCL default internal network plugin. (#2078)

- **Commit:** `9f4651f20fedcae9f57a96d8f5b2b0d65ab1bbcf`
- **Author / Date:** Karthikeyan Arumugam (2025-12-23)
- **File:** `src/transport/net_ib_rocm.cc`
- **Backend:** `rocm`
- **Notes:** Adds support for AMD AINIC in the RCCL default internal network plugin, wiring AMD's AI NIC into the ROCm transport layer.

### 12. Tuning: fixed out-of-bound access

- **Commit:** `dea50b5e1121ca638f495bd16c8d69243997fbaf`
- **Author / Date:** alexander-sannikov (2025-12-08)
- **File:** `src/graph/tuning.cc`
- **Backend:** `rocm`
- **Notes:** Bugfix: fixes an out-of-bounds access in the tuning correction-factor tables.

### 13. Adding tuning conf file for CU reduction for AR, AG, and RS with under-subscribed number of GPUs per node (#2102)

- **Commit:** `f0e7e8745f7f783c45d0501e1258fe3914a3d519`
- **Author / Date:** Pedram Alizadeh (2025-12-17)
- **File:** `ext-tuner/example/subset_gpus_nccl_cu_tuning.conf`
- **Backend:** `rocm`
- **Notes:** Adds a tuning conf that reduces compute units for AllReduce/AllGather/ReduceScatter when fewer GPUs per node than SMs are available.

### 14. Keep P2P self-copy for batched ops to prevent >32N hang. (#2108)

- **Commit:** `596567ff959d330e38b0f4ca3079557bbe98676b`
- **Author / Date:** Mustafa Abduljabbar (2025-12-16)
- **File:** `src/enqueue.cc`
- **Backend:** `rocm`
- **Notes:** Keeps the P2P self-copy for batched operations to prevent a hang when more than 32*N operations are batched — an AMD P2B/CE hang fix.

### 15. Remove node-count and threshold restrictions from p2p-batching (#2077)

- **Commit:** `7c1049d2a4409ccff0f87d704a64e1e7a326722f`
- **Author / Date:** isaki001 (2025-12-15)
- **File:** `src/device/common.h`
- **Backend:** `rocm`
- **Notes:** Removes node-count and threshold restrictions from P2P batching so ROCm copy-engine batching applies more broadly.

### 16. Add fix for WarpSpeed auto mode (#2104)

- **Commit:** `5787c960fc088c419a1e1c26b0be8b895df933b4`
- **Author / Date:** Mustafa Abduljabbar (2025-12-12)
- **File:** `src/rccl_wrap.cc`
- **Backend:** `rocm`
- **Notes:** Adds a fix for WarpSpeed auto mode (AMD adaptive bandwidth control) in transport tuning.

### 17. Fix rccl test suite to use hip_bf16.h instead of hip_bfloat16.h for the __bf16 intrinsic (#2082)

- **Commit:** `cc6e259a0208c380d21cf2e7636714720f1263f4`
- **Author / Date:** Atul Kulkarni (2025-12-04)
- **File:** `test/common/CollectiveArgs.cpp`
- **Backend:** `rocm`
- **Notes:** Fixes the RCCL test suite to use hip_bf16.h instead of hip_bfloat16.h for the __bf16 intrinsic on newer ROCm.

### 18. Fix broken build due to ncclCudaCalloc change (#2135)

- **Commit:** `11e0f4445eb77ce8dee792927234337dd2450999`
- **Author / Date:** Wenkai Du (2026-01-09)
- **File:** `src/init.cc`
- **Backend:** `rocm`
- **Notes:** Fixes a broken build caused by the ncclCudaCalloc (device allocation wrapper) change.

### 19. fix potential segfaults due to use after malloc fails (#2137)

- **Commit:** `4a32ec2501b9d52e1c6b41a646a4b2d917d54138`
- **Author / Date:** prasanna-amd (2026-01-20)
- **File:** `ext-profiler/example/plugin.cc`
- **Backend:** `rocm`
- **Notes:** Fixes potential segfaults from use-after-failed-malloc in the allocation paths.

