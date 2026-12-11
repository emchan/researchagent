# Findings — dispatch

Generated from [`findings.db`](../../findings.db) — 25 findings across 6 backends. See also [`findings.md`](../findings.md) (all projects) and [`index.html`](../../index.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 7 | `d2bf5f98f57b` (2026-12-10) | aten::mm/addmm -> TORCH_IMPL_FUNC(addmm_out_cuda) -> addmm_out_cuda_impl |
| `rocm` | 7 | `1eb9a9bf6407` (2026-12-10) | hipModuleLaunchKernel -> ihipLaunchKernel -> ihipModuleLaunchKernel -> ihipLaunchKernelCom |
| `nccl` | 6 | `80de7d1100e5` (2026-11-30) | ProcessGroupNCCL::all_reduce -> NcclApi::allReduce (ProcessGroupNCCL.cpp:1073; NcclApi.cpp |
| `linux` | 3 | `15e8f9651c20` (2026-12-10) | kfd_ioctl_create_queue -> device queue manager (MQD/HQD programming) |
| `level-zero` | 1 | `820495d0b790` (2026-12-10) | ze_command_list_append_launch_kernel / executeCommandLists |
| `rccl` | 1 | `57e58688f44c` (2026-01-22) | rccl ncclAllReduce_impl + XGMI LINK_NVL topo (collectives.cc:246; graph/topo.cc:620) |
| **all** | **25** | | |

## Findings

### 1. aten::mm/addmm -> TORCH_IMPL_FUNC(addmm_out_cuda) -> addmm_out_cuda_impl

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/native/cuda/Blas.cpp`
- **Backend:** `cuda`
- **Notes:** framework->library: aten::mm dispatches to CUDABlas gemm; direction down; pytorch Blas.cpp:913,556

### 2. cublasGemmEx / cublasLtMatmul call sites; heuristic via cublasLtMatmulAlgoGetHeuristic

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/cuda/CUDABlas.cpp`
- **Backend:** `cuda`
- **Notes:** library: cuBLAS/cuBLASLt binary-only below the API; CUDABlas.cpp:1260,651,617

### 3. nvidia_ioctl -> rm_ioctl entry; GPFIFO/USERD channel setup

- **Commit:** `f6913565e860631c94879f463d0f3e0a7e7da9e2`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `kernel-open/nvidia/nv.c`
- **Backend:** `cuda`
- **Notes:** driver: KMD ioctl entry + channel/GPFIFO management; nv.c:2649,3005; kernel_channel.c:2284-2323

### 4. NVA06F_CTRL_CMD_GPFIFO_SCHEDULE = 0xa06f0103

- **Commit:** `f6913565e860631c94879f463d0f3e0a7e7da9e2`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `src/common/sdk/nvidia/inc/ctrl/ctrla06f/ctrla06fgpfifo.h`
- **Backend:** `cuda`
- **Notes:** driver: RM control command scheduling a GPFIFO channel; used at kernel_channel.c:3138

### 5. RM interrupt handling (ISR / bottom half)

- **Commit:** `f6913565e860631c94879f463d0f3e0a7e7da9e2`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `src/nvidia/src/kernel/gpu/intr/intr.c`
- **Backend:** `cuda`
- **Notes:** driver: interrupt path on the KMD side; intr.c

### 6. hipModuleLaunchKernel -> ihipLaunchKernel -> ihipModuleLaunchKernel -> ihipLaunchKernelCommand

- **Commit:** `1eb9a9bf64079b4136b7fdc88b6ea5368840c970`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `hipamd/src/hip_module.cpp`
- **Backend:** `rocm`
- **Notes:** runtime: HIP API entry chain; hip_module.cpp:504,415,354

### 7. AQL dispatch packet construction (header/fence scopes, grid/workgroup sizes)

- **Commit:** `1eb9a9bf64079b4136b7fdc88b6ea5368840c970`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `rocclr/device/pal/palkernel.cpp`
- **Backend:** `rocm`
- **Notes:** runtime: HSA AQL packet; palkernel.cpp:353-378

### 8. doorbell: _mm_sfence(); *(hardware_doorbell_ptr) = value

- **Commit:** `ba56a24c6132c5d195686ae4adf969ca1222fbba`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `runtime/hsa-runtime/core/runtime/amd_aql_queue.cpp`
- **Backend:** `rocm`
- **Notes:** runtime->driver: MMIO doorbell store after store fence; amd_aql_queue.cpp:474

### 9. AMDKFD_IOC_CREATE_QUEUE / UPDATE_QUEUE / DESTROY_QUEUE

- **Commit:** `ba56a24c6132c5d195686ae4adf969ca1222fbba`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `libhsakmt/src/queues.c`
- **Backend:** `rocm`
- **Notes:** runtime->driver: KFD queue ioctls; queues.c:712,777,797

### 10. kfd_ioctl_create_queue -> device queue manager (MQD/HQD programming)

- **Commit:** `15e8f9651c2027eaee7a0db01a8a219876f47287`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `drivers/gpu/drm/amd/amdkfd/kfd_chardev.c`
- **Backend:** `linux`
- **Notes:** driver: KMD queue creation; kfd_chardev.c:381,3507

### 11. amdgpu_irq_handler (shared IRQ) -> KFD event ISR

- **Commit:** `15e8f9651c2027eaee7a0db01a8a219876f47287`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `drivers/gpu/drm/amd/amdgpu/amdgpu_irq.c`
- **Backend:** `linux`
- **Notes:** driver: interrupt top half; amdgpu_irq.c:235,396; kfd_int_process_v9.c:264

### 12. dma_fence_signal_timestamp_locked

- **Commit:** `15e8f9651c2027eaee7a0db01a8a219876f47287`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `drivers/dma-buf/dma-fence.c`
- **Backend:** `linux`
- **Notes:** completion: fence signalling; dma-fence.c:353

### 13. SDPA backend selection -> flash FMHA (run_mha_fwd) / cuDNN SDPA

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/native/transformers/cuda/attention.cu`
- **Backend:** `cuda`
- **Notes:** framework->library: select_sdp_backend (sdp_utils.cpp:1378); flash_api.cpp:292; cudnn/MHA.cpp

### 14. CK FMHA backend (mha_fwd_ck) vs AOTriton (gfx90a/gfx942/gfx1100)

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/native/transformers/hip/flash_attn/ck/mha_fwd_ck.hip`
- **Backend:** `rocm`
- **Notes:** framework->library: getROCmFAPreferredBackend() selection; attention.cu:118-138,1785

### 15. cudnn frontend graph -> cudnnBackendExecute

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/native/cudnn/Conv_v8.cpp`
- **Backend:** `cuda`
- **Notes:** library: cuDNN conv engine choice binary-only; Conv_v8.cpp:423,448

### 16. use_miopen predicate -> at::miopen_convolution -> MIOpen solver

- **Commit:** `d2bf5f98f57b6edb0faa68f03b37f3bf31536af7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `aten/src/ATen/native/miopen/Conv_miopen.cpp`
- **Backend:** `rocm`
- **Notes:** framework->library: Convolution.cpp:485,1671; Conv_miopen.cpp:914; MIOpen src/convolution.cpp:426

### 17. ze_command_list_append_launch_kernel / executeCommandLists

- **Commit:** `820495d0b790ab4f01f710c0e05cefa1528b480b`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `level_zero/api/core/ze_cmdlist_api_entrypoints.cpp`
- **Backend:** `level-zero`
- **Notes:** runtime: Level Zero API entry traced; deeper NEO/DRM path not checked

### 18. torch.ops._rocm_C.paged_attention / merge_attn_states custom ops

- **Commit:** `31ee9563f47de4586b86bfc47be879b5d165ebd7`
- **Author / Date:** dispatch-trace (step 16) (2026-12-10)
- **File:** `vllm/_custom_ops.py`
- **Backend:** `rocm`
- **Notes:** framework: vLLM bypasses SDPA with custom csrc kernels; _custom_ops.py:121,157

### 19. ncclAllReduce -> ncclEnqueueCheck (collectives.cc:206,231)

- **Commit:** `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`
- **Author / Date:** Justus Calvin (2026-11-23)
- **File:** `src/collectives.cc`
- **Backend:** `nccl`
- **Notes:** library: NCCL entry + enqueue planner; ring/tree algorithm, LL/Simple protocol (dispatch.md §9.2)

### 20. ncclLaunchKernel: grid=nChannels, cuLaunchKernelEx (enqueue.cc:1956)

- **Commit:** `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`
- **Author / Date:** Justus Calvin (2026-11-23)
- **File:** `src/enqueue/enqueue.cc`
- **Backend:** `nccl`
- **Notes:** runtime: collective kernel launch on planner stream; cluster attrs sm90+ (enqueue.cc:1984); CE path ceCollTaskAppend:2975

### 21. topology PATH_NVL/NVB/C2C/PIX/PXB/P2C/PXN/PHB/SYS/NET (graph.h:120-160)

- **Commit:** `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`
- **Author / Date:** Justus Calvin (2026-11-23)
- **File:** `src/include/graph.h`
- **Backend:** `nccl`
- **Notes:** topology: intra-node vs rail-local PXN (graph.h:142) vs NET edge costs (dispatch.md §9.3)

### 22. proxy progress + ibv_post_send GDR (proxy.cc:801; net_ib/p2p.cc:251; init.cc:713,717)

- **Commit:** `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`
- **Author / Date:** Justus Calvin (2026-11-23)
- **File:** `src/transport/net_ib/p2p.cc`
- **Backend:** `nccl`
- **Notes:** cross-machine: CPU proxy posts RDMA to NIC doorbell; GDR via nv_peermem/DMA-BUF; NIC-to-switch fabric not traced (dispatch.md §9.4)

### 23. rccl ncclAllReduce_impl + XGMI LINK_NVL topo (collectives.cc:246; graph/topo.cc:620)

- **Commit:** `57e58688f44c77076ad536ef1f6b68741fc6e694`
- **Author / Date:** Ameya Keshava Mallya (2026-01-22)
- **File:** `src/collectives.cc`
- **Backend:** `rccl`
- **Notes:** RCCL: NCCL-API fork; XGMI modeled as NVLink-type links; HIP launch per §3.2 by analogy only (dispatch.md §9.6)

### 24. ProcessGroupNCCL::all_reduce -> NcclApi::allReduce (ProcessGroupNCCL.cpp:1073; NcclApi.cpp:402)

- **Commit:** `80de7d1100e5d566c62be25bc8ccaf92ca9a32f4`
- **Author / Date:** Aaron Orenstein (2026-11-30)
- **File:** `torch/csrc/distributed/c10d/nccl2/ProcessGroupNCCL.cpp`
- **Backend:** `nccl`
- **Notes:** framework: c10d entry, stream start/end events, waitForNcclOperation timeout/watchdog revoke (ProcessGroupNCCL.cpp:177)

### 25. collective variants share ncclEnqueueCheck entry; ncclAlltoAll nccl.h.in:648, ncclSend collectives.cc:383

- **Commit:** `351f33fd087e0c4d0cfb99f1c61dc13da7996c28`
- **Author / Date:** Justus Calvin (2026-11-23)
- **File:** `src/nccl.h.in`
- **Backend:** `nccl`
- **Notes:** variants: reduce-scatter/all-gather ring phases, broadcast/reduce trees, P2P send/recv execution differs, NVLS/CollNet switch compute (dispatch.md §9.9)

