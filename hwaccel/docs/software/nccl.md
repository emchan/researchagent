# Findings — nccl

Generated from [`findings.db`](../../findings.db) — 18 findings across 2 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 17 | `3c74619cdc15` (2026-10-30) | Fix race conditions in net_socket code |
| `cpu` | 1 | `d884e79c78c7` (2026-10-19) | Fix Windows Arm64 compilation |
| **all** | **18** | | |

## Findings

### 1. Avoid unnecessary CUDA host registration in PXN proxies

- **Commit:** `0768b9eecb99eef4716dbd10a78f95894bab291d`
- **Author / Date:** Maxim Moraru (2026-10-28)
- **File:** `src/transport/net.cc`
- **Backend:** `cuda`
- **Notes:** Avoids unnecessary CUDA host registration (cudaHostRegister) in PXN proxies, cutting pinned-host-memory setup cost and failures in multi-rail proxy paths.

### 2. GDR: honor cuMem host allocation policy

- **Commit:** `7575e23fc370e9a06d1cfd1f374fe388b104231c`
- **Author / Date:** Sylvain Jeaugey (2026-09-17)
- **File:** `src/include/gdrwrap.h`
- **Backend:** `cuda`
- **Notes:** GDR: honors the cuMem host allocation policy, so GPUDirect RDMA respects the user's unified/managed host-memory allocation settings.

### 3. p2p: close the imported SHM segment in CE memcpy mode with cuMem

- **Commit:** `066b8d0ca739799610fdf344aef2cb037beebe79`
- **Author / Date:** RunguoLi (2026-09-21)
- **File:** `src/transport/p2p.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: closes the imported SHM segment in CE memcpy mode when using cuMem (VMM), fixing a leaked virtual-memory handle per peer.

### 4. register: return a NULL handle when skipping a CPU-backed buffer

- **Commit:** `e9de4c61939c7307185aeaa18129fff53a31c1a0`
- **Author / Date:** RunguoLi (2026-09-21)
- **File:** `src/register/register.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: buffer registration returns a NULL handle when skipping a CPU-backed buffer, avoiding invalid device-memory registrations.

### 5. register: validate and initialize registration handle

- **Commit:** `856e78af20529e4407e044e331265952dc06d424`
- **Author / Date:** Jean-Baptiste BESNARD (2026-10-19)
- **File:** `src/register/register.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: validates and initializes the registration handle for user-buffer registration (symmetric windows).

### 6. Enable CE batch copies in graph capture

- **Commit:** `2e1c966c447cad3580c994018d3ec51402af3558`
- **Author / Date:** David Addison (2026-07-27)
- **File:** `src/ce_coll.cc`
- **Backend:** `cuda`
- **Notes:** Enables copy-engine (CE) batch copies inside CUDA graph capture, so graph-replayed collectives can use batched DMA copies.

### 7. graph: cap p2p channels by maxCTAs after rounding to a power of 2

- **Commit:** `36807e4af77a58bdab264038ea4314c63a05eea2`
- **Author / Date:** RunguoLi (2026-09-21)
- **File:** `src/graph/paths.cc`
- **Backend:** `cuda`
- **Notes:** Graph: caps p2p channels by maxCTAs after rounding up to a power of two, fixing over-subscribed graph plans.

### 8. Tune B200 registered-buffer CTA selection by node count

- **Commit:** `762d1616e4c1312f0660d449f1128aa782191311`
- **Author / Date:** Yuanyuan Li (2026-10-08)
- **File:** `src/transport/nvls.cc`
- **Backend:** `cuda`
- **Notes:** Tuning: selects registered-buffer CTA counts on B200 by node count, improving zero-copy/registered-buffer collective throughput.

### 9. Add opt-in symmetric AlltoAll LL kernel

- **Commit:** `6c51b6cbc4cec9fc00008e9192f239cd0cd362a2`
- **Author / Date:** Akhil Langer (2026-10-12)
- **File:** `src/channel.cc`
- **Backend:** `cuda`
- **Notes:** Adds an opt-in symmetric AlltoAll LL kernel using NVLink symmetric memory windows.

### 10. Add cgaClusterSize to the symmetric TUNING INFO

- **Commit:** `ec43da6f6b2d7ee35d7898d66d011c06defb646a`
- **Author / Date:** Kamil Iskra (2026-10-04)
- **File:** `src/enqueue/enqueue.cc`
- **Backend:** `cuda`
- **Notes:** Adds cgaClusterSize to the symmetric tuning info, exposing thread-block-cluster size to the symmetric-kernel tuner.

### 11. Improve the LL128 performance

- **Commit:** `22ee024746e192098c1b91bb73f30a7ac023ffbc`
- **Author / Date:** Kamil Iskra (2026-10-27)
- **File:** `src/include/nccl_device/impl/flow__ll128_funcs.h`
- **Backend:** `cuda`
- **Notes:** Improves LL128 protocol performance on NVLink.

### 12. Improve the performance of LL and LL128 ncclFlowBase::process

- **Commit:** `06d94f7bbf424a708d471564e79ad10cd5e09899`
- **Author / Date:** Kamil Iskra (2026-10-27)
- **File:** `src/include/nccl_device/impl/flow__ll128_funcs.h`
- **Backend:** `cuda`
- **Notes:** Improves the performance of the LL and LL128 device-side flow processing.

### 13. Fix race conditions in net_socket code

- **Commit:** `3c74619cdc157b7e63c13d5a1ba527290198d6ce`
- **Author / Date:** Madeleine Thompson (2026-10-30)
- **File:** `src/transport/net_socket.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes race conditions in the net_socket transport code (socket proxy hangs/corruption).

### 14. shm: throttle the abort poll in the shared-memory allgather

- **Commit:** `e7b7d38510c2267412ccbe45227c3c937b796e99`
- **Author / Date:** Justus Calvin (2026-09-28)
- **File:** `src/misc/shmutils.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: throttles the abort poll in the shared-memory allgather, avoiding a busy-poll that starved progress.

### 15. Fix Windows SHM collisions between communicators

- **Commit:** `acc8d06ca7fc736de70636e8cbb3d55e9a96b94a`
- **Author / Date:** Unmesh Deodhar (2026-06-26)
- **File:** `src/os/windows.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes Windows shared-memory collisions between communicators.

### 16. fix: avoid Windows crash when NCCL_DEBUG_FILE is set

- **Commit:** `9d70ea679b722a7503ebb4d51c24bce9c79340ec`
- **Author / Date:** Unmesh Deodhar (2026-10-15)
- **File:** `src/debug.cc`
- **Backend:** `cuda`
- **Notes:** Bugfix: avoids a Windows crash when NCCL_DEBUG_FILE is set.

### 17. Fix Windows Arm64 compilation

- **Commit:** `d884e79c78c7e27c79750a63c5ee8e577eb22fa8`
- **Author / Date:** Jay Skrobola (2026-10-19)
- **File:** `src/graph/xml.cc`
- **Backend:** `cpu`
- **Notes:** Fixes Windows Arm64 compilation, enabling NCCL builds on ARM Windows hosts.

### 18. graph/search: skip GPU scoring when an NVSwitch is present

- **Commit:** `5bd23c9622dbf118c6624ab7aa56fe7f0f74dca1`
- **Author / Date:** Justus Calvin (2026-09-03)
- **File:** `src/graph/search.cc`
- **Backend:** `cuda`
- **Notes:** Graph search: skips GPU link scoring when an NVSwitch is present, speeding topology detection.

