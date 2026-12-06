# Findings — deep-ep

Generated from [`findings.db`](../../findings.db) — 18 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 18 | `11d1cab604bb` (2026-08-04) | fix: add system-scope release before the GIN barrier when scaleup spans NVLink and RDMA (# |
| **all** | **18** | | |

## Findings

### 1. Support cuMem API in cross process shared memory management (#217)

- **Commit:** `9249c25796320441ffd5a41293365e6d7cdc8df9`
- **Author / Date:** fzyzcjy (2025-11-04)
- **File:** `csrc/deep_ep.cpp`
- **Backend:** `cuda`
- **Notes:** Supports the cuMem (CUDA VMM) API for cross-process shared-memory management, replacing cudaIpcMemHandle-style allocation with reserve/map imports.

### 2. Enable CUDA Graph for internode dispatch (#438)

- **Commit:** `92fe2deaec24bc92ebd9de276daa6ca9ed602ed4`
- **Author / Date:** yifeizhang-c (2025-11-05)
- **File:** `csrc/deep_ep.cpp`
- **Backend:** `cuda`
- **Notes:** Enables CUDA Graph capture for the internode dispatch kernel, removing launch overhead from expert-parallel dispatch.

### 3. Support CUDA graph for intranode normal kernels (#203)

- **Commit:** `a8299ca7c2dba3ad89bd74bece42c513df6b0dcb`
- **Author / Date:** Chenggang Zhao (2025-06-11)
- **File:** `csrc/kernels/api.cuh`
- **Backend:** `cuda`
- **Notes:** Supports CUDA graphs for the intranode normal (NVLink) kernels so fused dispatch/combine replays without per-call launches.

### 4. fix: add system-scope release before the GIN barrier when scaleup spans NVLink and RDMA (#715)

- **Commit:** `11d1cab604bba8ebe15022be44e09c22a659c857`
- **Author / Date:** Yanfu (2026-08-04)
- **File:** `deep_ep/include/deep_ep/common/comm.cuh`
- **Backend:** `cuda`
- **Notes:** Adds a system-scope release before the GIN barrier when scale-up spans both NVLink and RDMA, fixing a memory-ordering bug on cross-domain transfers.

### 5. fix hang due to small rdma_chunk_size (#317)

- **Commit:** `d72817eb05c4e7f425972a2c364b11c13da83907`
- **Author / Date:** Zhiyi Hu (2025-07-21)
- **File:** `csrc/kernels/internode.cu`
- **Backend:** `cuda`
- **Notes:** Fixes a hang caused by a too-small rdma_chunk_size in the low-latency RDMA path.

### 6. Fix for data error and kernel hung because of inflight rdma channel head update (#310)

- **Commit:** `e6012370b01a86e821ace99193f5d912b3f66d06`
- **Author / Date:** Shangyan Zhou (2025-07-18)
- **File:** `csrc/kernels/internode.cu`
- **Backend:** `cuda`
- **Notes:** Fixes a data error and kernel hang caused by the in-flight RDMA channel head update (IBGDA queue race).

### 7. third-party: Add CPU-assisted IBGDA support

- **Commit:** `aa3187efc0726bc1540b5258d5d9c784c30f5654`
- **Author / Date:** Seth Howell (2025-07-11)
- **File:** `csrc/kernels/ibgda_device.cuh`
- **Backend:** `cuda`
- **Notes:** Adds CPU-assisted IBGDA support, letting the host doorbell/RDMA posting path work without GPU-initiated NIC access.

### 8. ibgda: support non-bond dual-port environments

- **Commit:** `898269fa06b743353240f1fc17a4cca9bbf487a9`
- **Author / Date:** Shangyan Zhou (2025-07-11)
- **File:** `csrc/kernels/ibgda_device.cuh`
- **Backend:** `cuda`
- **Notes:** IBGDA: supports non-bonded dual-port InfiniBand environments, broadening the RDMA transport topology.

### 9. add DeepEP_multi_port_nobond ibgda support

- **Commit:** `3571a927a342e1cb584f4cb6705a1396c4446f5e`
- **Author / Date:** liuhe (2025-07-09)
- **File:** `csrc/kernels/ibgda_device.cuh`
- **Backend:** `cuda`
- **Notes:** Adds DeepEP multi-port, non-bonded IBGDA support so both ports of a dual-port RDMA NIC can be used without link aggregation.

### 10. Fix the address of dispatch_rdma_recv_count_buffer to avoid cleaning after each change in hidden_size/token_num. (#313)

- **Commit:** `42253d084685fc7c265e98b1be782566f0cfac1f`
- **Author / Date:** Void (2025-07-29)
- **File:** `csrc/config.hpp`
- **Backend:** `cuda`
- **Notes:** Fixes the address of dispatch_rdma_recv_count_buffer so it is not cleared when hidden_size/token_num changes.

### 11. [Feature] Add Elasticity Support to DeepEP for Fault-Tolerant EP Inference (#370)

- **Commit:** `c475ec6d0283d1be3393a0eb1f0519565ff6e706`
- **Author / Date:** jammy-_- (2025-09-25)
- **File:** `csrc/deep_ep.cpp`
- **Backend:** `cuda`
- **Notes:** Adds elasticity support for fault-tolerant expert-parallel inference (rank join/leave without full re-init).

### 12. fix(setup): resolve real NVSHMEM/NCCL SO names for pip-wheel installs (#627)

- **Commit:** `723716fc11ee44cbd87035fe9c3a360feca33528`
- **Author / Date:** MayDomine (2026-05-22)
- **File:** `setup.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: resolves the real NVSHMEM/NCCL shared-object names for pip-wheel installs so JIT builds link correctly.

### 13. Nvshmem 3 5 runtime fixes (#564)

- **Commit:** `29d31c095796f3c8ece47ee9cdcc167051bbeed9`
- **Author / Date:** seth-howell (2026-01-19)
- **File:** `csrc/kernels/configs.cuh`
- **Backend:** `cuda`
- **Notes:** NVSHMEM 3.5 runtime fixes for the internode low-latency kernels.

### 14. Fix SM90 compatibility (#178)

- **Commit:** `60d44037a702f651a6e18bd4aea65ed8409051c2`
- **Author / Date:** Chenggang Zhao (2026-07-09)
- **File:** `deep_ep/include/deep_ep/common/ptx.cuh`
- **Backend:** `cuda`
- **Notes:** Fixes SM90 (Hopper) compatibility of the kernels/build.

### 15. Check `QP_DEPTH` for low latency kernels. (#430)

- **Commit:** `d981409565a997e1b19e0322f52f257a4149cee4`
- **Author / Date:** Shangyan Zhou (2025-09-25)
- **File:** `deep_ep/buffer.py`
- **Backend:** `cuda`
- **Notes:** Checks QP_DEPTH for the low-latency RDMA kernels to avoid over-subscribing queue pairs.

### 16. Fix OOB (#454)

- **Commit:** `4623c67c482ab917427d1a66a9a02bdb1095f9db`
- **Author / Date:** Chenggang Zhao (2025-10-15)
- **File:** `csrc/deep_ep.cpp`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes an out-of-bounds access in the dispatch/combine kernels.

### 17. Fix bar.sync

- **Commit:** `1d3963d28921be1efda07ea156b16e7e3614e9f6`
- **Author / Date:** Shangyan Zhou (2025-09-11)
- **File:** `csrc/kernels/internode.cu`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes an incorrect bar.sync (barrier participant count) in the fused kernels.

### 18. Support EP48/96 for internode kernels and update some config. (#421)

- **Commit:** `c939644ce0b44426a98f77adaa55ea4c632ea043`
- **Author / Date:** Shangyan Zhou (2025-09-22)
- **File:** `csrc/kernels/launch.cuh`
- **Backend:** `cuda`
- **Notes:** Supports EP48/EP96 configurations for the internode kernels, scaling expert parallelism across more ranks.

