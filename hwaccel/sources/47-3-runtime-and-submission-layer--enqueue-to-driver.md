# 3. Runtime and submission layer — enqueue to driver [#](#3-runtime-and-submission-layer--enqueue-to-driver)
<a id="31-cuda-binary-boundary"></a>
## 3.1 CUDA: binary boundary [#](#31-cuda-binary-boundary)
`cudaLaunchKernel`, `cudaMemcpyAsync`, `cudaGraphLaunch`, and the driver API (`cuLaunchKernel`, `cuMemAllocAsync`) live in libcudart.so / libcuda.so, which NVIDIA ships as **binary only**. No source exists in this environment; the stage is marked `binary only` throughout. What *is* source-backed is the kernel-mode side: the RM ioctl entry (`kernel-open/nvidia/nv.c:2649` `nvidia_ioctl` → `:3005` `rm_ioctl`) and the channel/GPFIFO management in `src/nvidia/src/kernel/gpu/fifo/kernel_channel.c` (USERD setup at lines 2284-2323: "USERD is always expected to be client-allocated"). The user-mode driver mmaps the channel's USERD page (via `nvidia_mmap`, `kernel-open/nvidia/nv.c:269`) and writes GPFIFO entries + the put token entirely in user space; the KMD only traps into the scheduler when the channel is scheduled through the RM control command `NVA06F_CTRL_CMD_GPFIFO_SCHEDULE` (0xa06f0103, `src/common/sdk/nvidia/inc/ctrl/ctrla06fgpfifo/ctrla06fgpfifo.h:66`, used at `src/nvidia/src/kernel/gpu/fifo/kernel_channel.c:3138`). Whether a given launch takes the user-space ring path or an RM-control path is a user-mode driver policy — **inferred**, not checked.

<a id="32-rocm-fully-source-backed-userspace-chain"></a>
## 3.2 ROCm: fully source-backed userspace chain [#](#32-rocm-fully-source-backed-userspace-chain)
- **HIP API**: `hipModuleLaunchKernel` (ROCm/clr 1eb9a9b, `hipamd/src/hip_module.cpp:504`) →
`ihipLaunchKernel` (`hipamd/src/hip_platform.cpp:723`) → `ihipModuleLaunchKernel` (`hipamd/src/hip_module.cpp:415`) → `ihipLaunchKernelCommand` (`:354`) → `command->enqueue()` (`:488-491`).

- **AQL packet construction**: `Kernel::loadArguments` (`rocclr/device/pal/palkernel.cpp:161`)
fills an `hsa_kernel_dispatch_packet_t` in a managed ring slot: header at `palkernel.cpp:353-359` (`HSA_PACKET_TYPE_KERNEL_DISPATCH | BARRIER | ACQUIRE_SYSTEM | RELEASE_AGENT` fence scopes), workgroup/grid sizes at `:362-368`, `kernel_object`/`kernarg_address` at `:373-377`. The slot comes from `GetAqlPacketSlot` (`rocclr/device/pal/palvirtual.hpp:597`), which bumps `write_dispatch_id` with `fetch_add(1, relaxed)` and waits on a prior event if the slot is still in flight.

- **HSA runtime doorbell**: ROCR-Runtime ba56a24, `AqlQueue::StoreRelaxed`
(`runtime/hsa-runtime/core/runtime/amd_aql_queue.cpp:474`): `_mm_sfence(); *(signal_.hardware_doorbell_ptr) = uint64_t(value);` — a plain 64-bit store to the mapped doorbell page after a store fence; the release-index update is `AqlQueue::AddWriteIndexRelease` (`:463-466`, `memory_order_release`). The alternative `enable_dtif()` path calls `hsaKmtQueueRingDoorbell` (an ioctl instead of a mapped write).

- **KFD ioctls**: queue creation/update/destroy go through libhsakmt
(`ROCR-Runtime/libhsakmt/src/queues.c:712` `AMDKFD_IOC_CREATE_QUEUE`, `:777` `AMDKFD_IOC_UPDATE_QUEUE`, `:797` `AMDKFD_IOC_DESTROY_QUEUE`). The ioctl numbers are defined in the kernel UAPI header `linux/include/uapi/linux/kfd_ioctl.h:1599`.

- **Kernel driver**: `kfd_ioctl_create_queue` (`linux/drivers/gpu/drm/amd/amdkfd/kfd_chardev.c:381`,
dispatch table entry at `:3507`) → device queue manager (`kfd_device_queue_manager_v9.c` and per-ASIC variants) programs the MQD/HQD registers for the hardware queue.

<a id="33-level-zero-intel"></a>
## 3.3 Level Zero (Intel) [#](#33-level-zero-intel)
`ze_command_list_append_launch_kernel` is implemented in compute-runtime 820495d at `level_zero/api/core/ze_cmdlist_api_entrypoints.cpp`; execution is `ze_command_queue_execute_command_lists` → `L0::CommandQueue::fromHandle(hCommandQueue)->executeCommandLists(...)` (`level_zero/api/core/ze_cmdqueue_api_entrypoints.cpp:35`). The deeper NEO/DRM submission path (kernel-mode `i915`/`xe` ioctls) is **not checked** in this environment.

<a id="34-memory-stage-variants-managed-memory-uvm--hmm"></a>
## 3.4 Memory-stage variants: managed memory (UVM / HMM) [#](#34-memory-stage-variants-managed-memory-uvm--hmm)
The chains above assume explicit allocation (`cudaMalloc`/`hipMalloc`) plus copies. With managed memory only the allocation/residency stage changes — submission, doorbell, and execution are identical:

- **NVIDIA UVM:** `cudaMallocManaged` registers pages with `/dev/nvidia-uvm`; the kernel
launches exactly as in §3.1, and first-touch/wrong-side page faults migrate pages transparently (driver fault → migrate → retry; internals `vendor-doc-only`). `cudaMemAdvise` hints and prefetch steer residency before launch. Mechanism detail: [`drivers.md`](docs/drivers.html) "Unified / heterogeneous memory management".

- **AMD/Linux HMM:** host allocations are accessed device-side through the shared VA
(SVM); a GPU fault drives `hmm_range_fault()` migration (`amdgpu_hmm.c:130,202`, `linux` 15e8f96) or direct peer access for coherent pages. Submission is still the §3.2 AQL path; `hipMallocManaged`/`__managed__` (Vega+) and plain `new`/`malloc` with `XNACK=1` (CDNA 2+) are the allocation entry points.

Managed migration is synchronous with the faulting access — neither the kernel nor the dispatch order sees it. Coherence/migration semantics are the verification surface in `tensorverify/`; page sizes/TLBs are catalogued in `aihw/`.
