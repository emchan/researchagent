# 4. Doorbell, scheduling, execution [#](#4-doorbell-scheduling-execution)
<a id="41-how-the-host-tells-the-device-work-exists"></a>
## 4.1 How the host tells the device work exists [#](#41-how-the-host-tells-the-device-work-exists)
- **ROCm**: the doorbell is a PCI MMIO aperture mapped into the process; each AQL queue owns an
8-byte doorbell slot. `amd_gpu_agent.cpp:1781-1785` (ROCR-Runtime ba56a24) computes the doorbell index from `hardware_doorbell_ptr` (`doorbell_addr >> 3 & (MAX_NUM_DOORBELLS-1)`); the kernel side assigns doorbell pages per process (`linux/drivers/gpu/drm/amd/amdkfd/kfd_doorbell.c:31-40`: "Each device exposes a doorbell aperture, a PCI MMIO aperture... We assign doorbells to applications in PAGE_SIZE-sized and aligned chunks"). The write itself is the fenced 64-bit store quoted in §3.2.3. Ordering: release semantics on the write-index atomic + `_mm_sfence()` before the doorbell store; the device observes packets in write-index order.

- **CUDA**: the user-mode driver (binary only) writes GPFIFO put tokens / USERD state through the
mmap'd channel page; the KMD maps that page via `nvidia_mmap` (`kernel-open/nvidia/nv.c:269`) and validates channel state on the scheduled control path (§3.1). The exact register/page layout of the user-space ring is **vendor-doc-only / binary only** — not invented here.

- **Device front-end**: NVIDIA host engine / GSP fetches GPFIFO entries (GSP-RPC message queue in
`src/nvidia/src/kernel/gpu/gsp/message_queue_cpu.c`); AMD MEC firmware consumes AQL packet rings (firmware **closed**; the kernel only programs queue descriptors — `kfd_device_queue_manager_v9.c:47` `mqd_manager_init`). Marked `inferred`/`closed` accordingly.

<a id="42-execution-and-completion"></a>
## 4.2 Execution and completion [#](#42-execution-and-completion)
Device completion is a memory write by the device: AMD queues signal a completion semaphore/signal object (`hsaDisp->completion_signal.handle`, `palkernel.cpp:378`); NVIDIA channels complete via semaphore/post-amble writes observed by the user-mode driver. The kernel-side visibility of those writes is what turns into an interrupt or a polled fence:

- **AMD**: `amdgpu_irq_handler` (`linux/drivers/gpu/drm/amd/amdgpu/amdgpu_irq.c:235`, registered
shared at `:396`) demultiplexes by source id; KFD event interrupts land in `event_interrupt_isr_v9` (`linux/drivers/gpu/drm/amd/amdkfd/kfd_int_process_v9.c:264`, "Only handle interrupts from KFD VMIDs" at `:275`), which resolves the pasid from the interrupt payload and signals the user waiters (eventfd / `dma_fence`). Fence signalling itself is `dma_fence_signal_timestamp_locked` (`linux/drivers/dma-buf/dma-fence.c:353`).

- **NVIDIA**: interrupt handling lives in the RM source (`src/nvidia/src/kernel/gpu/intr/intr.c`;
stall/pending-engine queries at `:161-167`); the user-mode wait path (`cudaStreamSynchronize`) is binary only. Whether a given sync spins or sleeps is a user-mode driver policy — **not checked**.

<a id="43-wake-up-and-error-paths"></a>
## 4.3 Wake-up and error paths [#](#43-wake-up-and-error-paths)
The userspace wake-up for AMD is the HSA signal wait: `AqlQueue` signals (`amd_aql_queue.cpp:139-147` wire `doorbell_signal`), and the KFD event ISR wakes the waiting thread. Coalesced-interrupt and spin/no-interrupt behaviour is firmware/driver policy — marked `not checked` rather than described as fact. Error path: sticky errors surface through `hipGetLastError`/`cudaGetLastError` equivalents in the runtime (binary for CUDA; source for HIP at `clr/hipamd/src/hip_error.cpp`); Xid (NVIDIA) and GPU reset (AMD `amdgpu_device_recover` path in `linux/drivers/gpu/drm/amd/amdgpu/`) are out of scope for the per-op chain but belong to the driver docs ([`docs/drivers.html`](docs/drivers.html)).
