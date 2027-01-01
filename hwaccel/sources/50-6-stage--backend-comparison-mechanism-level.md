# 6. Stage × backend comparison (mechanism level) [#](#6-stage--backend-comparison-mechanism-level)
<div class="tablewrap">
| Stage | CUDA | ROCm | Level Zero | Vulkan / Metal / DirectML / DRM_ACCEL |
|---|---|---|---|---|
| Submit API | cudaLaunchKernel (binary) | hipModuleLaunchKernel → HSA AQL (source) | ze_command_list_append_launch_kernel (source) | not checked |
| Queue object | GPFIFO channel (KMD: kernel_channel.c) | AQL ring + doorbell page (source: amd_aql_queue.cpp) | command list → queue (source: ze_cmdqueue_api_entrypoints.cpp) | not checked |
| Doorbell mechanism | mapped USERD/GPFIFO page (user-mode write; binary) | MMIO doorbell aperture, 8-byte store after _mm_sfence (source) | not checked | not checked |
| Device scheduler | host engine / GSP (firmware closed) | MEC firmware (closed); MQD/HQD programmed by KFD (source) | not checked | not checked |
| Completion | device semaphore write (binary observe) | HSA completion signal → dma_fence (source) | not checked | not checked |
| Interrupt | RM intr.c (source, kernel side) | amdgpu_irq_handler → KFD ISR (source) | not checked | not checked |
| Wake-up | user-mode sync (binary) | eventfd / signal wait (source: HSA signal + KFD event) | not checked | not checked |
| Evidence | mixed: KMD source-backed, UMD binary | source-backed end-to-end in userspace+kernel; firmware closed | partial (API layer only) | not checked |
</div>
`linux` 15e8f96 also carries `drivers/accel/*` (amdxdna, ethosu, habanalabs, ivpu, qaic, rocket) — the DRM_ACCEL compute framework path. Tracing those vendors' submission ioctls is out of scope for this task's reference chains and is marked `not checked` rather than guessed.
