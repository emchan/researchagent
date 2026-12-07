# Findings — msccl

Generated from [`findings.db`](../../findings.db) — 12 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`index.html`](../../index.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 12 | `b8d148f22e54` (2023-08-21) | using clipping only for sm_80 and higher |
| **all** | **12** | | |

## Findings

### 1. Lowlatency (#18)

- **Commit:** `e74fa51863195ffbd69ae00789400319101bc368`
- **Author / Date:** Saeed Maleki (2022-04-11)
- **File:** `src/collectives/all_to_all.cc`
- **Backend:** `cuda`
- **Notes:** Adds low-latency (LL) and LL128 custom collective algorithms to the MSCCL interpreter. The patch extends topology parsing, enqueue and the device interpreter so XML-described algorithms can select the LL/LL128 primitives for small messages; LL/LL128 use fewer bytes in flight and lower latency than Simple on NVLink.

### 2. Add 2D Hierarchical AlltoAll Algorithm (#15)

- **Commit:** `10d847e3f99fb7185385dc120758b8cdcd4f3352`
- **Author / Date:** Yifan Xiong (2022-03-08)
- **File:** `src/collectives/all_to_all.cc`
- **Backend:** `cuda`
- **Notes:** Adds a 2-D hierarchical AllToAll for multi-node NVLink systems. A new stride_copy.cu kernel transposes the GPU/node layout in two passes around intra-node and inter-node p2p exchanges, avoiding a monolithic AllToAll kernel and letting each phase use the fastest transport (NVLink inside a node, IB/RoCE across nodes).

### 3. adding reduce-scatter support

- **Commit:** `15546a67b06f9c471107b143c32545c96cff4f8b`
- **Author / Date:** Saeed Maleki (2021-09-22)
- **File:** `src/collectives/device/reduce_scatter.h`
- **Backend:** `cuda`
- **Notes:** Adds reduce-scatter support to the MSCCL device interpreter. The reduce_scatter.h path now handles the chunked reduce+scatter schedule emitted by the XML compiler instead of falling back to NCCL's generic reduce-scatter.

### 4. Runtime algorithm selection support (#9)

- **Commit:** `0e490fc2d971c8afd30257a090de85961d050575`
- **Author / Date:** Olli Saarikivi (2021-09-29)
- **File:** `src/graph/topo.cc`
- **Backend:** `cuda`
- **Notes:** Adds runtime algorithm selection. MSCCL now parses an SCCL_CONFIG file listing several XML algorithms with minBytes/maxBytes/protocol ranges, registers them, and selects the matching algorithm at collective-call time; SCCL_XML_FILES remains supported. This lets one process keep size-specialized algorithms resident instead of choosing a single static kernel.

### 5. Add Feature - Add NPKit Support in MSCCL (#44)

- **Commit:** `0696e9909569b183fb38df5c4fdc773be0b8f260`
- **Author / Date:** Ziyue Yang (2022-08-26)
- **File:** `README.md`
- **Backend:** `cuda`
- **Notes:** Integrates NPKit profiling into MSCCL. Device primitives (LL, LL128, Simple, sendrecv, all-reduce) emit timestamped events around dependence checks and reductions; host code allocates per-rank buffers and dumps traces when built with NPKIT=1 and NPKIT_DUMP_DIR is set. This makes per-primitive send/receive bottlenecks visible in Chrome/Edge tracing.

### 6. Merging with nccl 2.12.12 (#43)

- **Commit:** `58b5006ded3983c17c317ba9e330e0b19e2325f1`
- **Author / Date:** Saeed Maleki (2022-08-02)
- **File:** `ext-net/dummy/plugin.c`
- **Backend:** `cuda`
- **Notes:** Rebases MSCCL onto NCCL 2.12.12. The merge brings in NCCL's newer bootstrap, channel, transport and collective-device code (CUDA 11-era APIs) while retaining MSCCL's XML interpreter and custom-algorithm hooks; it is the compatibility baseline for later MSCCL releases.

### 7. Fix nvcc link issue for alltoall in cuda 11.6+ (#24)

- **Commit:** `80ce192467ac70e4b0463f6b71b4c4d5261cb808`
- **Author / Date:** Yifan Xiong (2022-06-09)
- **File:** `src/collectives/device/Makefile`
- **Backend:** `cuda`
- **Notes:** Fixes an nvcc device-link failure for AllToAll on CUDA 11.6+. stride_copy.cu is compiled as separate _lib and _dev objects and device-linked explicitly, avoiding duplicate/undefined kernel symbols in the static library on newer toolchains.

### 8. Scratch pad is allocated in init (#46)

- **Commit:** `84856d9198e7468670343db20c872ff94f65d3ae`
- **Author / Date:** Saeed Maleki (2022-09-08)
- **File:** `src/enqueue.cc`
- **Backend:** `cuda`
- **Notes:** Moves the MSCCL scratch-pad allocation from the collective enqueue path into communicator init. Enqueue now only checks that the preallocated buffer is large enough and returns an error otherwise, removing a cudaMalloc/cudaMemcpyAsync from the hot path and the stream-ordering hazard that came with resizing mid-collective.

### 9. precision clipping for half

- **Commit:** `baa3a6eb61163f93b7f1ce5a285b54a865c52616`
- **Author / Date:** Saeed Maleki (2023-08-19)
- **File:** `src/collectives/device/reduce_kernel.h`
- **Backend:** `cuda`
- **Notes:** Clamps half-precision sums to the finite half range during all-reduce. The half/half2 FuncSum specializations now apply __hmax/__hmin (or __hmax2/__hmin2) after __hadd, preventing overflow to infinity for large reductions at the cost of two extra instructions per add.

### 10. using clipping only for sm_80 and higher

- **Commit:** `b8d148f22e542980e96ca9ab97ad80ee2622743b`
- **Author / Date:** Saeed Maleki (2023-08-21)
- **File:** `src/collectives/device/reduce_kernel.h`
- **Backend:** `cuda`
- **Notes:** Gates the half-precision clipping added in baa3a6e on __CUDA_ARCH__ >= 800. Pre-Ampere targets keep the plain __hadd/__hadd2 path (and the float fallback for older architectures), avoiding unsupported half min/max intrinsics and unnecessary instructions on sm_70 and earlier.

### 11. bug fix for allgather LL proto

- **Commit:** `7f595cef1f630a57ec5f158aa64eb3319e3e5879`
- **Author / Date:** Saeed Maleki (2022-08-19)
- **File:** `src/collectives/device/all_gather.h`
- **Backend:** `cuda`
- **Notes:** Fixes the AllGather LL protocol dispatch: the NCCL_PROTO_LL specialization was instantiating runInterpreter with ProtoLL128, so LL AllGather silently used LL128 primitives and the wrong flag/data layout. The one-line change selects ProtoLL and restores the intended low-latency path.

### 12. work index bug fix

- **Commit:** `29f628f30670638125083952d3ee9a2b14bd40b9`
- **Author / Date:** root (2023-08-19)
- **File:** `src/collectives/device/msccl_interpreter.h`
- **Backend:** `cuda`
- **Notes:** Fixes a stale-flag race in the MSCCL dependence wait. A thread could observe a flag from an earlier work index that was already >= the goal, so the new loop also decodes the work index from the flag (GET_WORKINDEX_FROM_FLAG) and waits until both the step and the work index match.

