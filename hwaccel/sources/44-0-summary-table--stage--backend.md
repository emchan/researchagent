# 0. Summary table — stage × backend [#](#0-summary-table--stage--backend)
<div class="tablewrap">
| Stage | CUDA (NVIDIA) | ROCm (AMD) | Level Zero (Intel) | Evidence status |
|---|---|---|---|---|
| Framework op entry | aten::mm → TORCH_IMPL_FUNC(addmm_out_cuda) (pytorch Blas.cpp:913) | same PyTorch ops; HIP backend swaps the library under the same ATen op | same ATen op via torch; or JAX → XLA | source-backed |
| Math library | cuBLAS / cuBLASLt (cublasGemmEx, pytorch CUDABlas.cpp:1260) — binary only | rocBLAS/Tensile (rocblas_gemm.cpp), hipBLASLt→rocBLASLt (hipblaslt.cpp:444) | oneDNN/GEMM via SYCL — not checked | mixed (see §2) |
| Conv library | cuDNN frontend graph (cudnn/Conv_v8.cpp:423 cudnnBackendExecute) — binary only | PyTorch use_miopen predicate (native/Convolution.cpp:485) → native/miopen/Conv_miopen.cpp:914 → MIOpen solver → CK/invoker | not checked | mixed |
| Attention library | CUTLASS FMHA (flash_attn/flash_api.cpp:292 run_mha_fwd) or cuDNN SDPA (cudnn/MHA.cpp) — binary only below the API | CK FMHA (transformers/hip/flash_attn/ck/mha_fwd_ck.hip) or AOTriton (gfx90a/gfx942/gfx1100 only); selected by getROCmFAPreferredBackend() (pytorch attention.cu:118-138) | not checked | mixed |
| Runtime API | cudaLaunchKernel etc. — binary only (libcuda.so / libcudart) | hipModuleLaunchKernel → ihipLaunchKernel (clr hip_platform.cpp:723) → HSA AQL | ze_command_list_append_launch_kernel (compute-runtime ze_cmdlist_api_entrypoints.cpp) | mixed |
| Queue / submission | GPFIFO channels; RM control NVA06F_CTRL_CMD_GPFIFO_SCHEDULE = 0xa06f0103 (open-gpu-kernel-modules ctrla06fgpfifo.h:66, used kernel_channel.c:3138) | AQL ring in memory; AMDKFD_IOC_CREATE_QUEUE (libhsakmt queues.c:712; kernel kfd_chardev.c:381) | command lists → ze_command_queue_execute_command_lists (ze_cmdqueue_api_entrypoints.cpp:35) | source-backed (KMD side) |
| Doorbell | user-mode driver writes mapped GPFIFO/USERD page — binary only; KMD maps via nvidia_mmap (kernel-open/nvidia/nv.c:269) | _mm_sfence(); *(signal_.hardware_doorbell_ptr) = value; (ROCR-Runtime amd_aql_queue.cpp:474) | not checked | mixed |
| Device scheduling | host engine / GSP fetches GPFIFO; GSP-RPC in src/nvidia/src/kernel/gpu/gsp/ — firmware closed | MEC firmware consumes AQL queues — firmware closed (kfd_device_queue_manager_v9.c programs MQD/HQD registers) | not checked | inferred/closed |
| Completion | semaphore/timestamp writes by device; interrupt path src/nvidia/src/kernel/gpu/intr/intr.c | queue completion signal → dma_fence (drivers/dma-buf/dma-fence.c:353) | not checked | mixed |
| Interrupt / wake-up | nvidia_ioctl (kernel-open/nvidia/nv.c:2649) → rm_ioctl (:3005); ISR/bottom half in RM intr.c | amdgpu_irq_handler (amdgpu_irq.c:235, shared IRQ :396) → KFD event ISR (kfd_int_process_v9.c:264) → eventfd wake-up | not checked | source-backed (kernel side) |
| Sync back to app | cudaStreamSynchronize — binary only | hipStreamSynchronize → HSA signal wait → KFD event/poll | not checked | mixed |
</div>
Rows marked `not checked` were not traced in this environment (no clone, or no hardware to verify against); they are left open rather than filled in.
