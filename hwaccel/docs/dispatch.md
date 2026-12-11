# End-to-end accelerator dispatch path — framework op to driver to hardware and back

Task: hwaccel README step 16. One operator dispatch traced from framework code through the math
library, the runtime API, the driver ioctl and command submission, the host MMIO doorbell, device
scheduling and execution, the completion write and interrupt, the driver ISR / bottom half, and
fence/event synchronization, back up to the framework. Section 9 extends the trace to
multi-node collectives (NCCL/RCCL), where the path additionally crosses the host-CPU,
GPU→NIC, NIC→switch, and remote-NIC→GPU boundaries between machines. Reference paths: **CUDA** (NVIDIA
proprietary user-mode driver + `NVIDIA/open-gpu-kernel-modules`) and **ROCm** (`amdgpu` +
`amdkfd` + ROCR/HIP). Level Zero (`intel/compute-runtime`) is added where a source-backed chain
exists. Stages with no source in this environment are marked `binary only`, `vendor-doc-only`,
`inferred`, or `not checked` — never invented.

**Method.** Every claim below cites project, file, symbol, revision, and line range from a shallow
clone pinned on 2026-12-10 (access date for all rows). Clones live in `hwaccel/git-repos/`
(environment-specific, gitignored). Revisions: `open-gpu-kernel-modules` f691356, `ROCR-Runtime`
ba56a24, `ROCm/clr` (hipamd) 1eb9a9b, `ROCclr` 52639fe, `rocBLAS` defce20, `hipBLASLt` 3a609b0,
`composable_kernel` f20c80c, `MIOpen` 0697717, `compute-runtime` 820495d, `linux` 15e8f96
(sparse: `drivers/gpu/drm/amd/*`, `drivers/accel/*`, `drivers/dma-buf`, `include/*`), `pytorch`
d2bf5f9 (sparse), `jax` bec0283 (sparse), `openxla/xla` fbc4b68 (sparse), `vllm` 31ee956 (sparse).
Licenses: PyTorch BSD-style, JAX/XLA/vLLM Apache-2.0, Linux GPL-2.0, ROCm components MIT/NCSA,
`open-gpu-kernel-modules` MIT (per-file headers vary).

## 0. Summary table — stage × backend

| Stage | CUDA (NVIDIA) | ROCm (AMD) | Level Zero (Intel) | Evidence status |
| :-- | :-- | :-- | :-- | :-- |
| Framework op entry | `aten::mm` → `TORCH_IMPL_FUNC(addmm_out_cuda)` (pytorch `Blas.cpp:913`) | same PyTorch ops; HIP backend swaps the library under the same ATen op | same ATen op via torch; or JAX → XLA | source-backed |
| Math library | cuBLAS / cuBLASLt (`cublasGemmEx`, pytorch `CUDABlas.cpp:1260`) — **binary only** | rocBLAS/Tensile (`rocblas_gemm.cpp`), hipBLASLt→rocBLASLt (`hipblaslt.cpp:444`) | oneDNN/GEMM via SYCL — not checked | mixed (see §2) |
| Conv library | cuDNN frontend graph (`cudnn/Conv_v8.cpp:423` `cudnnBackendExecute`) — **binary only** | PyTorch `use_miopen` predicate (`native/Convolution.cpp:485`) → `native/miopen/Conv_miopen.cpp:914` → MIOpen solver → CK/invoker | not checked | mixed |
| Attention library | CUTLASS FMHA (`flash_attn/flash_api.cpp:292` `run_mha_fwd`) or cuDNN SDPA (`cudnn/MHA.cpp`) — **binary only** below the API | CK FMHA (`transformers/hip/flash_attn/ck/mha_fwd_ck.hip`) or AOTriton (gfx90a/gfx942/gfx1100 only); selected by `getROCmFAPreferredBackend()` (pytorch `attention.cu:118-138`) | not checked | mixed |
| Runtime API | `cudaLaunchKernel` etc. — **binary only** (libcuda.so / libcudart) | `hipModuleLaunchKernel` → `ihipLaunchKernel` (clr `hip_platform.cpp:723`) → HSA AQL | `ze_command_list_append_launch_kernel` (compute-runtime `ze_cmdlist_api_entrypoints.cpp`) | mixed |
| Queue / submission | GPFIFO channels; RM control `NVA06F_CTRL_CMD_GPFIFO_SCHEDULE` = 0xa06f0103 (open-gpu-kernel-modules `ctrla06fgpfifo.h:66`, used `kernel_channel.c:3138`) | AQL ring in memory; `AMDKFD_IOC_CREATE_QUEUE` (libhsakmt `queues.c:712`; kernel `kfd_chardev.c:381`) | command lists → `ze_command_queue_execute_command_lists` (`ze_cmdqueue_api_entrypoints.cpp:35`) | source-backed (KMD side) |
| Doorbell | user-mode driver writes mapped GPFIFO/USERD page — **binary only**; KMD maps via `nvidia_mmap` (`kernel-open/nvidia/nv.c:269`) | `_mm_sfence(); *(signal_.hardware_doorbell_ptr) = value;` (ROCR-Runtime `amd_aql_queue.cpp:474`) | not checked | mixed |
| Device scheduling | host engine / GSP fetches GPFIFO; GSP-RPC in `src/nvidia/src/kernel/gpu/gsp/` — firmware **closed** | MEC firmware consumes AQL queues — firmware **closed** (`kfd_device_queue_manager_v9.c` programs MQD/HQD registers) | not checked | inferred/closed |
| Completion | semaphore/timestamp writes by device; interrupt path `src/nvidia/src/kernel/gpu/intr/intr.c` | queue completion signal → `dma_fence` (`drivers/dma-buf/dma-fence.c:353`) | not checked | mixed |
| Interrupt / wake-up | `nvidia_ioctl` (`kernel-open/nvidia/nv.c:2649`) → `rm_ioctl` (`:3005`); ISR/bottom half in RM `intr.c` | `amdgpu_irq_handler` (`amdgpu_irq.c:235`, shared IRQ `:396`) → KFD event ISR (`kfd_int_process_v9.c:264`) → eventfd wake-up | not checked | source-backed (kernel side) |
| Sync back to app | `cudaStreamSynchronize` — **binary only** | `hipStreamSynchronize` → HSA signal wait → KFD event/poll | not checked | mixed |

Rows marked `not checked` were not traced in this environment (no clone, or no hardware to verify
against); they are left open rather than filled in.

## 1. Framework layer — where the operator enters

### 1.1 PyTorch (eager): `aten::mm` / `aten::addmm`

The Python call `torch.mm(a, b)` enters the dispatcher as `aten::mm`, which lands on the CUDA
implementation registered by `TORCH_IMPL_FUNC`. In pytorch d2bf5f9,
`aten/src/ATen/native/cuda/Blas.cpp:913` defines `TORCH_IMPL_FUNC(addmm_out_cuda)`, and
`aten/src/ATen/native/cuda/Blas.cpp:556` defines `addmm_out_cuda_impl`, the single funnel that
selects the BLAS backend. The eager path does **not** contain a GEMM kernel: it calls into the
vendor library through `aten/src/ATen/cuda/CUDABlas.cpp` — `cublasGemmEx` at line 1260,
`cublasLtMatmul` at lines 651 and 1997, `cublasGemmStridedBatchedEx` at line 743 — after
`cublasLtMatmulAlgoGetHeuristic` (lines 617/629) picks an algorithm. The same file carries the
HIP-equivalent cache keys (`HipblasltCacheKey`, line 313), which is how one source tree reaches
both cuBLASLt and hipBLASLt.

Plain English: PyTorch decides *which library call* to make, not *which kernel runs*. The kernel
selection happens inside the closed (CUDA) or open (ROCm) math library.

Stream selection is explicit: `at::cuda::getCurrentCUDAStream` is declared in
`c10/cuda/CUDAStream.h:226` (pytorch d2bf5f9) and forwarded from
`aten/src/ATen/cuda/CUDAContext.h`; every library call below receives that stream handle.

### 1.2 PyTorch eager: convolution and SDPA

- Convolution: `aten/src/ATen/native/cudnn/Conv_v8.cpp` uses the cuDNN frontend graph API —
  `cudnnBackendExecute` at lines 423 and 448 (pytorch d2bf5f9). The plan/engine choice is made by
  cuDNN (**binary only**); PyTorch only supplies descriptors (`ConvDescBuilder`,
  `aten/src/ATen/native/cudnn/Conv_v8.cpp:117-127`).
- Scaled dot-product attention: `aten/src/ATen/native/transformers/cuda/attention.cu` dispatches
  among backends via `sdp_utils.cpp` (`select_sdp_backend`, `sdp_utils.cpp:1378`; backend enum use at
  `attention.cu:800`). The flash path calls `at::_flash_attention_forward` at
  `attention.cu:942` (impl `_scaled_dot_product_flash_attention_cuda` at `:908`, `_flash_attention_forward_impl`
  at `:476`). The FMHA kernel bodies are compiled into libtorch from
  `aten/src/ATen/native/transformers/cuda/flash_attn/` (`flash_api.cpp:292` `run_mha_fwd` →
  `run_mha_fwd_<elem_type, kHeadDim, Is_causal>` template dispatch at `:297-299`) — source-backed for
  the *call site and dispatch*, but the CUTLASS kernel selection logic lives in `sdp_utils.cpp`.
  The cuDNN SDPA backend is `aten/src/ATen/native/cudnn/MHA.cpp` (cudnn_frontend graph;
  `check_cudnn_sdpa_execution` at `:201`) — **binary only** below the cuDNN API.
- **ROCm attention backends** (same `attention.cu`, guarded by `__HIP_PLATFORM_AMD__`): the
  wrapper also includes `<ATen/native/cudnn/hip/MHA.h>` under that guard (`attention.cu:65-69`);
  that header is **not present in the upstream pytorch tree at this revision** (it ships with the
  ROCm fork of PyTorch — `not checked` here). The
  `mha_fwd` wrapper (`attention.cu:118`) branches on `USE_ROCM_CK_SDPA` +
  `getROCmFAPreferredBackend()`: the **CK backend** calls `mha_fwd_ck`
  (`attention.cu:138`; kernel source
  `aten/src/ATen/native/transformers/hip/flash_attn/ck/mha_fwd_ck.hip`, which includes
  `<fmha_fwd.hpp>` from composable_kernel), otherwise the **AOTriton backend** is used
  (`attention.cu:1783-1790`: `aotriton::v2::flash::check_gpu`, restricted to
  gfx90a/gfx942/gfx1100 — MI200/MI300X/Navi31). The AOT FMHA source is
  `aten/src/ATen/native/transformers/hip/flash_attn/aot/mha_all_aot.hip`. Composable Kernel's
  FMHA code generator lives in `composable_kernel/dispatcher/codegen/fmha/`
  (`codegen.py`, `instance_gen.py`, `fmha_arch_specs.json`) with runtime dispatch in
  `composable_kernel/dispatcher/include/ck_tile/dispatcher/fmha_dispatcher.hpp`.

### 1.3 PyTorch compiled: torch.compile / Inductor

`torch.compile` replaces the ATen call with generated code. Two shapes matter for dispatch:

- **Extern kernels**: `torch/_inductor/kernel/mm.py:198` (pytorch d2bf5f9) defines
  `aten_mm = ExternKernelChoice(torch.mm, "at::mm_out", ...)` — the compiled graph calls straight
  back into the ATen op (→ §1.1 → cuBLAS/cuBLASLt). The generated wrapper imports
  `extern_kernels` from `torch._inductor.select_algorithm` (`torch/_inductor/codegen/wrapper.py:2761`).
- **Triton**: Inductor generates a Triton launcher; `torch/_inductor/runtime/triton_heuristics.py:3312`
  emits `def launcher(...)` Python source that eventually calls the Triton runtime, which invokes
  `cuLaunchKernel` (CUDA) or the HIP equivalent. The generated-code path is distinct from the
  hand-written library path: same runtime submission, different kernel author.

### 1.4 JAX → XLA

`jax.lax.dot_general` is defined in `jax/jax/_src/lax/lax.py:3195` (jax bec0283). It lowers to the
HLO `dot` operation; XLA:GPU then emits either a generated kernel or a library call. In
openxla/xla fbc4b68 the GPU codegen emitters live under `xla/backends/gpu/codegen/emitters/`
(e.g. `mlir_kernel_emitter.cc`), and the cuBLASLt matmul algorithm selection is in
`xla/stream_executor/cuda/cublas_lt_matmul_algorithm.cc`. The HLO→kernel boundary inside XLA is
**not checked** here beyond these entry points; the JAX→XLA client boundary itself crosses into
jaxlib (binary).

### 1.5 Serving stacks (vLLM example)

vLLM 31ee956 calls framework ops and custom kernels through `vllm/vllm/_custom_ops.py`:
`torch.ops._rocm_C.paged_attention` at line 121 and `torch.ops._C.merge_attn_states` at line 157.
The `torch.ops._C` / `_rocm_C` namespaces are registered from `csrc/` (e.g.
`csrc/attention/merge_attn_states.cu`). So a vLLM attention call is: Python `_custom_ops` →
custom C++/CUDA op → (for paged attention) a hand-written kernel in `csrc/`, **not** the PyTorch
SDPA path of §1.2. This is the "custom kernel" branch the task asks to separate.

## 2. Library layer — the kernel that actually runs

| Library | Entry point | Selection mechanism | Source status |
| :-- | :-- | :-- | :-- |
| cuBLAS / cuBLASLt | `cublasGemmEx`, `cublasLtMatmul` | `cublasLtMatmulAlgoGetHeuristic` (pytorch `CUDABlas.cpp:617`) | **binary only** (NVIDIA ships no source for these) |
| cuDNN | frontend graph `cudnnBackendExecute` (pytorch `Conv_v8.cpp:423`); SDPA graph (`cudnn/MHA.cpp`) | plan cache + heuristic | **binary only** |
| CUTLASS FMHA (PyTorch flash) | `run_mha_fwd` (pytorch `transformers/cuda/flash_attn/flash_api.cpp:292`) | template dispatch `run_mha_fwd_<elem_type, kHeadDim, Is_causal>` (`:297-299`) | source-backed (call site + dispatch) |
| CK FMHA (PyTorch ROCm flash) | `mha_fwd_ck` (pytorch `transformers/hip/flash_attn/ck/mha_fwd_ck.hip:245`) | `getROCmFAPreferredBackend()` (`attention.cu:118-138`); CK codegen `dispatcher/codegen/fmha/` | source-backed |
| AOTriton (PyTorch ROCm SDPA) | `aotriton::v2::flash::check_gpu` (pytorch `attention.cu:1785`) | GPU-arch gated (gfx90a/gfx942/gfx1100) | source-backed (adapter); AOT kernels prebuilt |
| rocBLAS | `rocblas_gemm.cpp` (rocBLAS defce20, `library/src/blas3/`) | Tensile logic tables (`library/src/blas3/Tensile/Logic/<arch>/`) | source-backed |
| hipBLASLt | `hipblasLtMatmul` (hipBLASLt 3a609b0, `library/src/amd_detail/hipblaslt.cpp:444`) | rocBLASLt underneath | source-backed |
| composable_kernel | template instances (CK f20c80c) | header-only kernel library; selected by MIOpen/hipBLASLt/Tensile callers | source-backed |
| MIOpen | `miopenConvolutionForward` (pytorch `native/miopen/Conv_miopen.cpp:914`) → `GetSolutions` (MIOpen 0697717, `src/convolution.cpp:426`) | solver finders (`src/conv/solver_finders.cpp`) + kernel DB; invokers in `src/conv/invokers/` | source-backed |
| Triton (JIT) | generated launcher (pytorch `triton_heuristics.py:3312`) | autotune cache | source-backed (generator), JIT at runtime |

The launch configuration (grid/block/shared/register counts) for a hand-written kernel is fixed at
compile time by the library author; for Tensile/MIOpen it is chosen from pre-tuned logic tables per
architecture. PyTorch does not set grid dims for library GEMMs — the library does. This is the
boundary the task asks to record: **framework chooses the library call; library chooses the kernel
and launch config.**

## 3. Runtime and submission layer — enqueue to driver

### 3.1 CUDA: binary boundary

`cudaLaunchKernel`, `cudaMemcpyAsync`, `cudaGraphLaunch`, and the driver API
(`cuLaunchKernel`, `cuMemAllocAsync`) live in libcudart.so / libcuda.so, which NVIDIA ships as
**binary only**. No source exists in this environment; the stage is marked `binary only` throughout.
What *is* source-backed is the kernel-mode side: the RM ioctl entry
(`kernel-open/nvidia/nv.c:2649` `nvidia_ioctl` → `:3005` `rm_ioctl`) and the channel/GPFIFO
management in `src/nvidia/src/kernel/gpu/fifo/kernel_channel.c` (USERD setup at lines 2284-2323:
"USERD is always expected to be client-allocated"). The user-mode driver mmaps the channel's USERD
page (via `nvidia_mmap`, `kernel-open/nvidia/nv.c:269`) and writes GPFIFO entries + the put token
entirely in user space; the KMD only traps into the scheduler when the channel is scheduled through
the RM control command `NVA06F_CTRL_CMD_GPFIFO_SCHEDULE` (0xa06f0103,
`src/common/sdk/nvidia/inc/ctrl/ctrla06fgpfifo/ctrla06fgpfifo.h:66`, used at
`src/nvidia/src/kernel/gpu/fifo/kernel_channel.c:3138`). Whether a given launch takes the
user-space ring path or an RM-control path is a user-mode driver policy — **inferred**, not checked.

### 3.2 ROCm: fully source-backed userspace chain

1. **HIP API**: `hipModuleLaunchKernel` (ROCm/clr 1eb9a9b, `hipamd/src/hip_module.cpp:504`) →
   `ihipLaunchKernel` (`hipamd/src/hip_platform.cpp:723`) → `ihipModuleLaunchKernel`
   (`hipamd/src/hip_module.cpp:415`) → `ihipLaunchKernelCommand` (`:354`) → `command->enqueue()`
   (`:488-491`).
2. **AQL packet construction**: `Kernel::loadArguments` (`rocclr/device/pal/palkernel.cpp:161`)
   fills an `hsa_kernel_dispatch_packet_t` in a managed ring slot: header at `palkernel.cpp:353-359`
   (`HSA_PACKET_TYPE_KERNEL_DISPATCH | BARRIER | ACQUIRE_SYSTEM | RELEASE_AGENT` fence scopes),
   workgroup/grid sizes at `:362-368`, `kernel_object`/`kernarg_address` at `:373-377`. The slot
   comes from `GetAqlPacketSlot` (`rocclr/device/pal/palvirtual.hpp:597`), which bumps
   `write_dispatch_id` with `fetch_add(1, relaxed)` and waits on a prior event if the slot is still
   in flight.
3. **HSA runtime doorbell**: ROCR-Runtime ba56a24, `AqlQueue::StoreRelaxed`
   (`runtime/hsa-runtime/core/runtime/amd_aql_queue.cpp:474`):
   `_mm_sfence(); *(signal_.hardware_doorbell_ptr) = uint64_t(value);` — a plain 64-bit store to the
   mapped doorbell page after a store fence; the release-index update is
   `AqlQueue::AddWriteIndexRelease` (`:463-466`, `memory_order_release`). The alternative
   `enable_dtif()` path calls `hsaKmtQueueRingDoorbell` (an ioctl instead of a mapped write).
4. **KFD ioctls**: queue creation/update/destroy go through libhsakmt
   (`ROCR-Runtime/libhsakmt/src/queues.c:712` `AMDKFD_IOC_CREATE_QUEUE`, `:777`
   `AMDKFD_IOC_UPDATE_QUEUE`, `:797` `AMDKFD_IOC_DESTROY_QUEUE`). The ioctl numbers are defined in
   the kernel UAPI header `linux/include/uapi/linux/kfd_ioctl.h:1599`.
5. **Kernel driver**: `kfd_ioctl_create_queue` (`linux/drivers/gpu/drm/amd/amdkfd/kfd_chardev.c:381`,
   dispatch table entry at `:3507`) → device queue manager (`kfd_device_queue_manager_v9.c` and
   per-ASIC variants) programs the MQD/HQD registers for the hardware queue.

### 3.3 Level Zero (Intel)

`ze_command_list_append_launch_kernel` is implemented in compute-runtime 820495d at
`level_zero/api/core/ze_cmdlist_api_entrypoints.cpp`; execution is
`ze_command_queue_execute_command_lists` → `L0::CommandQueue::fromHandle(hCommandQueue)->executeCommandLists(...)`
(`level_zero/api/core/ze_cmdqueue_api_entrypoints.cpp:35`). The deeper NEO/DRM submission path
(kernel-mode `i915`/`xe` ioctls) is **not checked** in this environment.

### 3.4 Memory-stage variants: managed memory (UVM / HMM)

The chains above assume explicit allocation (`cudaMalloc`/`hipMalloc`) plus copies. With
managed memory only the allocation/residency stage changes — submission, doorbell, and
execution are identical:

- **NVIDIA UVM:** `cudaMallocManaged` registers pages with `/dev/nvidia-uvm`; the kernel
  launches exactly as in §3.1, and first-touch/wrong-side page faults migrate pages
  transparently (driver fault → migrate → retry; internals `vendor-doc-only`).
  `cudaMemAdvise` hints and prefetch steer residency before launch. Mechanism detail:
  [`drivers.md`](drivers.md) "Unified / heterogeneous memory management".
- **AMD/Linux HMM:** host allocations are accessed device-side through the shared VA
  (SVM); a GPU fault drives `hmm_range_fault()` migration
  (`amdgpu_hmm.c:130,202`, `linux` 15e8f96) or direct peer access for coherent pages.
  Submission is still the §3.2 AQL path; `hipMallocManaged`/`__managed__` (Vega+) and
  plain `new`/`malloc` with `XNACK=1` (CDNA 2+) are the allocation entry points.

Managed migration is synchronous with the faulting access — neither the kernel nor the
dispatch order sees it. Coherence/migration semantics are the verification surface in
`tensorverify/`; page sizes/TLBs are catalogued in `aihw/`.

## 4. Doorbell, scheduling, execution

### 4.1 How the host tells the device work exists

- **ROCm**: the doorbell is a PCI MMIO aperture mapped into the process; each AQL queue owns an
  8-byte doorbell slot. `amd_gpu_agent.cpp:1781-1785` (ROCR-Runtime ba56a24) computes the doorbell
  index from `hardware_doorbell_ptr` (`doorbell_addr >> 3 & (MAX_NUM_DOORBELLS-1)`); the kernel side
  assigns doorbell pages per process (`linux/drivers/gpu/drm/amd/amdkfd/kfd_doorbell.c:31-40`:
  "Each device exposes a doorbell aperture, a PCI MMIO aperture... We assign doorbells to
  applications in PAGE_SIZE-sized and aligned chunks"). The write itself is the fenced 64-bit store
  quoted in §3.2.3. Ordering: release semantics on the write-index atomic + `_mm_sfence()` before the
  doorbell store; the device observes packets in write-index order.
- **CUDA**: the user-mode driver (binary only) writes GPFIFO put tokens / USERD state through the
  mmap'd channel page; the KMD maps that page via `nvidia_mmap` (`kernel-open/nvidia/nv.c:269`) and
  validates channel state on the scheduled control path (§3.1). The exact register/page layout of the
  user-space ring is **vendor-doc-only / binary only** — not invented here.
- **Device front-end**: NVIDIA host engine / GSP fetches GPFIFO entries (GSP-RPC message queue in
  `src/nvidia/src/kernel/gpu/gsp/message_queue_cpu.c`); AMD MEC firmware consumes AQL packet rings
  (firmware **closed**; the kernel only programs queue descriptors — `kfd_device_queue_manager_v9.c:47`
  `mqd_manager_init`). Marked `inferred`/`closed` accordingly.

### 4.2 Execution and completion

Device completion is a memory write by the device: AMD queues signal a completion semaphore/signal
object (`hsaDisp->completion_signal.handle`, `palkernel.cpp:378`); NVIDIA channels complete via
semaphore/post-amble writes observed by the user-mode driver. The kernel-side visibility of those
writes is what turns into an interrupt or a polled fence:

- **AMD**: `amdgpu_irq_handler` (`linux/drivers/gpu/drm/amd/amdgpu/amdgpu_irq.c:235`, registered
  shared at `:396`) demultiplexes by source id; KFD event interrupts land in
  `event_interrupt_isr_v9` (`linux/drivers/gpu/drm/amd/amdkfd/kfd_int_process_v9.c:264`, "Only
  handle interrupts from KFD VMIDs" at `:275`), which resolves the pasid from the interrupt payload
  and signals the user waiters (eventfd / `dma_fence`). Fence signalling itself is
  `dma_fence_signal_timestamp_locked` (`linux/drivers/dma-buf/dma-fence.c:353`).
- **NVIDIA**: interrupt handling lives in the RM source (`src/nvidia/src/kernel/gpu/intr/intr.c`;
  stall/pending-engine queries at `:161-167`); the user-mode wait path (`cudaStreamSynchronize`) is
  binary only. Whether a given sync spins or sleeps is a user-mode driver policy — **not checked**.

### 4.3 Wake-up and error paths

The userspace wake-up for AMD is the HSA signal wait: `AqlQueue` signals (`amd_aql_queue.cpp:139-147`
wire `doorbell_signal`), and the KFD event ISR wakes the waiting thread. Coalesced-interrupt and
spin/no-interrupt behaviour is firmware/driver policy — marked `not checked` rather than described
as fact. Error path: sticky errors surface through `hipGetLastError`/`cudaGetLastError` equivalents
in the runtime (binary for CUDA; source for HIP at `clr/hipamd/src/hip_error.cpp`); Xid (NVIDIA) and
GPU reset (AMD `amdgpu_device_recover` path in `linux/drivers/gpu/drm/amd/amdgpu/`) are out of scope
for the per-op chain but belong to the driver docs (`docs/drivers.md`).

## 5. Per-operation chains

### 5.1 GEMM / matmul

**CUDA (eager PyTorch):** `torch.mm` → `aten::mm` → `TORCH_IMPL_FUNC(addmm_out_cuda)`
(pytorch `Blas.cpp:913`) → `addmm_out_cuda_impl` (`:556`) → `CUDABlas.cpp` heuristic
(`:617`) → `cublasGemmEx`/`cublasLtMatmul` (`:1260`/`:651`) → **binary only** runtime →
GPFIFO/USERD user-space ring (§3.1) → host engine/GSP fetch (closed firmware) → semaphore completion
→ RM interrupt path (`intr.c`) → user-mode wake (binary).

**ROCm (eager PyTorch):** same ATen op → hipBLASLt `hipblasLtMatmul` (hipBLASLt
`hipblaslt.cpp:444`) → rocBLASLt → rocBLAS/Tensile logic table (`rocblas_gemm.cpp`) → CK or
Tensile-generated kernel → HIP `hipModuleLaunchKernel` (clr `hip_module.cpp:504`) → AQL packet
(`palkernel.cpp:353-378`) → doorbell store (`amd_aql_queue.cpp:474`) → `AMDKFD_IOC_*` for queue
management (`queues.c:712`) → `kfd_ioctl_create_queue` (`kfd_chardev.c:381`) → MEC firmware
(closed) consumes AQL ring → completion signal → `amdgpu_irq_handler` (`amdgpu_irq.c:235`) →
KFD ISR (`kfd_int_process_v9.c:264`) → eventfd/dma_fence wake → `hipStreamSynchronize` returns.

**Compiled (both):** Inductor may replace the library call with a Triton kernel (§1.3); submission
still goes through the same runtime/driver stages, so only the library layer differs.

### 5.2 Attention

**CUDA:** `aten::scaled_dot_product_attention` → backend selection (`select_sdp_backend`,
`sdp_utils.cpp:1378`) → flash path `at::_flash_attention_forward` (`attention.cu:942`) →
`FLASH_NAMESPACE::mha_fwd` (`attention.cu:567`) → `run_mha_fwd` (`flash_attn/flash_api.cpp:292`) →
CUTLASS FMHA kernels compiled from `aten/src/ATen/native/transformers/cuda/flash_attn/`; or the
cuDNN SDPA backend (`cudnn/MHA.cpp`, **binary only** below the API); or mem-efficient attention
(`transformers/cuda/mem_eff_attention/`, CUTLASS custom-MMA templates). All three then take the
same runtime/driver stages as §5.1 CUDA. vLLM bypasses SDPA entirely with
`torch.ops._rocm_C.paged_attention` / `torch.ops._C.merge_attn_states` (`_custom_ops.py:121,157`)
→ hand-written kernels in `csrc/attention/`.

**ROCm:** the same ATen op and the same `attention.cu` source, but the `mha_fwd` wrapper
(`attention.cu:118-138`) selects the **CK FMHA backend** (`mha_fwd_ck` →
`transformers/hip/flash_attn/ck/mha_fwd_ck.hip` → composable_kernel `<fmha_fwd.hpp>` kernels,
instance-generated by `composable_kernel/dispatcher/codegen/fmha/`) or the **AOTriton backend**
(`attention.cu:1783-1790`, gfx90a/gfx942/gfx1100 only; AOT source
`transformers/hip/flash_attn/aot/mha_all_aot.hip`). Selection is runtime policy:
`getROCmFAPreferredBackend()` (env/context-controlled). Either way the launch goes through the HIP
runtime → HSA AQL → doorbell → KFD chain of §5.1 ROCm. vLLM's ROCm paged-attention op
(`torch.ops._rocm_C.paged_attention`) lands in vLLM's own `csrc` kernels, then the same chain.

### 5.3 Convolution

**CUDA:** `aten::convolution` → cudnn frontend plan → `cudnnBackendExecute` (pytorch
`Conv_v8.cpp:423`) → cuDNN engine choice (**binary only**) → runtime/driver as §5.1.

**ROCm:** `aten::convolution` has a dedicated MIOpen path in PyTorch: the dispatcher predicate
`use_miopen` (`aten/src/ATen/native/Convolution.cpp:485`, gated on
`compiledWithMIOpen()`) diverts to `at::miopen_convolution` (`Convolution.cpp:1671`) →
`aten/src/ATen/native/miopen/Conv_miopen.cpp` calls
`miopenConvolutionForwardGetSolutionCount` /
`...GetSolution` (lines 397/407) and `miopenConvolutionForward` (line 914) /
`miopenConvolutionForwardImmediate` (line 894) — MIOpen then picks a solver via its finders
(`MIOpen/src/conv/solver_finders.cpp`, solution lookup at `src/convolution.cpp:426`
`GetSolutions`) and dispatches through an invoker (`src/conv/invokers/`, e.g.
`gcn_asm_1x1u.cpp`) or a composable_kernel instance → HIP/AQL dispatch as §5.1 ROCm.

### 5.4 Elementwise / norm / softmax / collectives

Elementwise and norm ops in PyTorch eager launch hand-written ATen CUDA kernels directly
(`aten/src/ATen/native/cuda/ApplyGridUtils.cuh` grid helpers) — same runtime submission, no library
layer. Collectives are traced end-to-end across machines in §9 below (NCCL/RCCL); the
provider / cost-model survey remains in [`collectives.md`](collectives.md).

## 6. Stage × backend comparison (mechanism level)

| Stage | CUDA | ROCm | Level Zero | Vulkan / Metal / DirectML / DRM_ACCEL |
| :-- | :-- | :-- | :-- | :-- |
| Submit API | `cudaLaunchKernel` (binary) | `hipModuleLaunchKernel` → HSA AQL (source) | `ze_command_list_append_launch_kernel` (source) | not checked |
| Queue object | GPFIFO channel (KMD: `kernel_channel.c`) | AQL ring + doorbell page (source: `amd_aql_queue.cpp`) | command list → queue (source: `ze_cmdqueue_api_entrypoints.cpp`) | not checked |
| Doorbell mechanism | mapped USERD/GPFIFO page (user-mode write; binary) | MMIO doorbell aperture, 8-byte store after `_mm_sfence` (source) | not checked | not checked |
| Device scheduler | host engine / GSP (firmware closed) | MEC firmware (closed); MQD/HQD programmed by KFD (source) | not checked | not checked |
| Completion | device semaphore write (binary observe) | HSA completion signal → `dma_fence` (source) | not checked | not checked |
| Interrupt | RM `intr.c` (source, kernel side) | `amdgpu_irq_handler` → KFD ISR (source) | not checked | not checked |
| Wake-up | user-mode sync (binary) | eventfd / signal wait (source: HSA signal + KFD event) | not checked | not checked |
| Evidence | mixed: KMD source-backed, UMD binary | source-backed end-to-end in userspace+kernel; firmware closed | partial (API layer only) | not checked |

`linux` 15e8f96 also carries `drivers/accel/*` (amdxdna, ethosu, habanalabs, ivpu, qaic, rocket) —
the DRM_ACCEL compute framework path. Tracing those vendors' submission ioctls is out of scope for
this task's reference chains and is marked `not checked` rather than guessed.

## 7. Latency / ordering model (conceptual — no measured numbers)

No latency or throughput numbers are presented: nothing was measured on hardware in this
environment (`not measured` per the task rule). Conceptual ordering only:

1. **Stream-ordered, asynchronous**: framework → library → runtime enqueue. The host returns from
   `cudaLaunchKernel`/`hipModuleLaunchKernel` once the work is *enqueued*, not done.
2. **Memory visibility points**: AQL packet fence scopes (`ACQUIRE_SYSTEM`/`RELEASE_AGENT`,
   `palkernel.cpp:353-359`) and the release-ordered write-index (`amd_aql_queue.cpp:463-466`)
   establish what the device may observe; on CUDA the equivalent ordering is enforced by the binary
   runtime (not checked).
3. **Host-synchronous points**: `cudaStreamSynchronize` / `hipStreamSynchronize` block until the
   completion signal fires; the wake-up path is interrupt-driven on AMD (§4.2) and policy-defined on
   NVIDIA (binary).
4. **Graph capture/replay** collapses per-launch host overhead by batching submission; the per-launch
   doorbell/ioctl cost described above is amortized. Mechanism detail for CUDA graphs is binary-only;
   for HIP it is source-backed in `clr/hipamd/src/hip_graph.cpp` (not traced stage-by-stage here —
   `not checked` beyond entry point).

## 9. Collective dispatch across machines: NCCL / RCCL all-reduce

Unlike the single-device chains above, a collective is entered by **every rank**, runs on
many GPUs at once, and — when the communicator spans nodes — its data path leaves the
machine: GPU → (PCIe) → NIC → fabric switch → remote NIC → (PCIe) → remote GPU. This
section traces one worked example end-to-end, an in-place `all_reduce` (sum) on an
NCCL/RCCL communicator, in the same stage order as §§1–5 plus the extra cross-machine
stages. Other collectives (`all_gather`, `reduce_scatter`, broadcast, send/recv) enter
through the same library entry pattern — every public collective in `src/collectives.cc`
builds an `ncclInfo` and ends in `ncclEnqueueCheck` — but only all-reduce is traced
stage-by-stage here (`inferred` for the others at graph level, kernel loops not traced;
variant-level differences are tabulated in §9.9).
Provider landscape and cost models stay in [`collectives.md`](collectives.md); this
section is the *path*, not the survey.

**Revisions (clones in this environment, access date 2026-12-10):** `nccl` 351f33f
(v2.32.7-1), `rccl` 57e5868, `pytorch` d2bf5f9. Licenses vary per repo (NCCL and
RCCL are BSD-style; PyTorch BSD-style) — see each file header. All line citations
below were verified against these clones.

### 9.1 Framework entry (PyTorch c10d)

`ProcessGroupNCCL::all_reduce`
(`torch/csrc/distributed/c10d/nccl2/ProcessGroupNCCL.cpp:1058`) guards with
`checkInitialized()` / `checkAndAbortIfTimedOutOrError()`, takes the operation stream
(`getOperationStream`), records a start event on it, and calls
`nccl_api_->allReduce(tensor.data_ptr(), tensor.data_ptr(), tensor.numel(), dataType,
getNcclReduceOp(op, …), nccl_comm_, stream, native_config)` in-place (the call site is
`ProcessGroupNCCL.cpp:1082`; the start event is recorded at `:1078`, the end event at
`:1095`). The API wrapper (`torch/csrc/distributed/c10d/nccl2/NcclApi.cpp:375`,
config variant at `:385-390`) calls
`ncclAllReduce` / `ncclAllReduceConfig`; coalesced work uses `ncclGroupStart`
(`NcclApi.cpp:573`). The enqueue call is wrapped in `waitForNcclOperation`
(`ProcessGroupNCCL.cpp:177`): on timeout/failure it reports via the watchdog, and when
reconfigure/blocking-wait is enabled it revokes the communicator so a late kernel cannot
block the stream forever — teardown ownership then passes to the watchdog
(`waitForNcclCompletion`). The end event is recorded after enqueue and the work is
returned as a `WorkNCCL` handle; host completion is therefore **stream-event based
(§4.2 mechanism), not a synchronous return**.

### 9.2 Library entry and enqueue (NCCL; RCCL same shape)

Communicators are built once: `ncclCommInitRankConfig` (`src/nccl.h.in:283`) /
`ncclCommInitRank` (`:292`) exchange peer info through the bootstrap store and
synchronize all ranks before returning (the header states init “implicitly syncronizes
with other ranks”, `:290-291`). Per call: `ncclAllReduce` (`src/collectives.cc:206`)
fills an `ncclInfo` (function, count, datatype, op, communicator, stream) and calls
`ncclEnqueueCheck` (`src/collectives.cc:231`; identical tail for the other collectives).
The planner (`src/enqueue/enqueue.cc`) selects the algorithm (ring/tree — built in
`src/graph/rings.cc:29` `ncclBuildRings` and `src/graph/trees.cc`), the protocol
(LL vs Simple: LL traffic is costed ×4 for its flag overhead at `enqueue.cc:554` and
uses half-size chunks, `:969`), and the channel count, then launches **one device
kernel per collective**: `ncclLaunchKernel` (`enqueue.cc:1956`) sets
`grid = nChannels`, resolves the kernel via `cudaGetFuncBySymbol`, and launches with
`cuLaunchKernelEx` (thread-block-cluster attributes on sm90+, cluster size at `enqueue.cc:1984`, the launch at `:2062`) on the planner
stream, associated with a launch-completion event (`enqueue.cc:1964`: `plan->launchCompletionEvent`). A copy-engine
path exists as an alternative submission (`ceCollTaskAppend`, `enqueue.cc:2975`).
RCCL keeps the NCCL API and shape: `NCCL_API(ncclAllReduce, …)` →
`ncclAllReduce_impl` (`rccl/src/collectives.cc:244-246`) →
`ncclEnqueueCheck` (`rccl/src/enqueue.cc:3027`).

### 9.3 Topology: which edges exist before any data moves

NCCL first discovers the machine topology into a graph whose edge costs are the
`PATH_*` types (`src/include/graph.h:120-160`): `PATH_LOC` (same GPU),
`PATH_NVL` (NVLink), `PATH_NVB` (NVLink via an intermediate GPU — the NVSwitch hop),
`PATH_C2C` (chip-to-chip CPU↔GPU), `PATH_PIX` / `PATH_PXB` (PCIe within / across PCIe
bridges), `PATH_PHB` (PCIe via the host bridge/CPU),
`PATH_SYS` (PCIe + NUMA interconnect, e.g. QPI/UPI), `PATH_P2C` (GPU → CPU → PCIe →
NIC), `PATH_PXN` (GPU → intermediate GPU → PCIe → NIC, commented “rail-local,
aggregated network send/recv”, `graph.h:140-142`), and `PATH_NET` (through the
network). Rings/trees are searched over this graph (`src/graph/search.cc`,
`src/graph/paths.cc`), so **intra-node edges are NVLink/NVSwitch, C2C, or PCIe;
inter-node edges exist only where the graph connects ranks through NICs**, and the
PXN path type exists specifically to aggregate a node's GPUs onto their rail-local
NIC. Per-edge transport is then chosen from
`ncclTransports = {p2pTransport, shmTransport, netTransport, collNetTransport}`
(`src/transport.cc:15`) by `selectTransport` (`:23`): peer-GPU memory (P2P),
host shared memory (SHM, same-node CPU staging), network (NET), or in-network
collection (collNet). RCCL's array adds a profiler placeholder
(`rccl/src/transport.cc:15-20`) and its selection is XGMI-aware: it queries link type
via `ncclTopoGetLinkType` and skips SHM / non-XGMI P2P for NET connections
(`rccl/src/transport.cc:35-39`); RCCL models XGMI links as NVLink-type edges with
speed/bandwidth counts (`rccl/src/graph/topo.cc:620,672`).

### 9.4 The five boundaries a chunk crosses (the cross-machine path)

1. **GPU ↔ GPU, intra-node (no host, no NIC).** For NVLink/NVSwitch (`PATH_NVB`),
   C2C, PCIe (`PATH_PIX/PXB/PHB`), or XGMI edges, the device kernel reads/writes peer
   GPU memory and fifo buffers directly (P2P transport; LL protocol bundles the flag
   with the data, Simple uses head/tail pointers — costing at `enqueue.cc:554,969`).
   The CPU is not involved during the data phase. Source-backed: transport array +
   `PATH_*` graph costs (§9.3).
2. **GPU → host/NIC staging boundary (PCIe).** For `PATH_NET` edges the kernel cannot
   address the peer GPU, so data passes through host-visible fifo buffers progressed
   by CPU proxy threads (§9.5). Whether the NIC then reads GPU memory **directly**
   depends on GPUDirect RDMA registration: `NCCL_PTR_CUDA` via nv_peermem
   (`src/transport/net_ib/init.cc:713`) or `NCCL_PTR_DMABUF` via DMA-BUF (`:717`).
   With GDR the NIC DMAs to/from GPU memory; without it the path stages through host
   pinned buffers (the staging detail itself is `inferred` from the transport split —
   the GDR registration points above are source-backed).
3. **CPU proxy → NIC doorbell boundary.** Proxy threads post RDMA work requests to
   NIC queue pairs: `wrap_ibv_post_send` (`src/transport/net_ib/p2p.cc:251`, plus
   the CTS QP at `:449` and GPU-flush QP at `:604`). Ports are probed for InfiniBand
   or Ethernet link layers (`init.cc:510-511`; `IBV_ACCESS_RELAXED_ORDERING` support
   queried at `:157`). This host write to the NIC's doorbell/queue is a **different
   doorbell from §4.1's GPU doorbell** — CPU→NIC, progressed by polling threads, not
   by the submitting thread.
4. **NIC → fabric switch → remote NIC (the wire boundary).** Bytes leave the node on
   the rail-local NIC (aggregated over `PATH_PXN` when several local GPUs share it,
   `graph.h:140-142`) and traverse the InfiniBand/Ethernet fabric. **Switch
   internals, routing, and congestion control are not in NCCL/RCCL source** — the
   libraries only see endpoints (QPs, completion queues); everything between the two
   NICs is `vendor-doc-only` / `not checked` here. What the source *does* decide is
   which NICs are endpoints: graph search prefers rail-local NET edges (§9.3), so
   cross-rail traffic would have to be routed by the selected ring/tree through
   intermediate ranks — that routing consequence is `inferred` from the graph model,
   not measured.
5. **Remote NIC → remote GPU/host, then device-side completion.** The RDMA write
   lands in GPU memory (GDR) or the host fifo buffer; the receiving device kernel
   observes the fifo flag/head and reduces. A ring all-reduce is a reduce-scatter
   followed by an all-gather over the ring (`ncclBuildRings`, `rings.cc:29`), so
   boundary 1–4 crossings repeat per chunk step around the ring; the last step
   restores the full reduced tensor on every rank. Kernel-loop detail is
   graph-level source-backed; the inner device reduction loop was **not** traced
   line-by-line (`not checked`).

### 9.5 Completion, errors, and return up the stack

Two completion planes run concurrently and are joined by the stream: the **device
plane** (collective kernel finishes on the planner stream, §9.2 — the same
completion mechanism as §4.2, with the plan's launch-completion event,
`enqueue.cc:1964`) and the **host/proxy plane** (proxy threads poll network
completions and advance ops — `progressOps` calling each op's `progress`
(`src/proxy.cc:801`), `ncclProxyService` threads). A proxy/network failure surfaces
as an `ncclResult_t` error to the host thread at the next synchronization point;
the enqueue call itself is asynchronous (`ncclInProgress` is a normal return that
PyTorch's `waitForNcclOperation` handles, `ProcessGroupNCCL.cpp:177+`). At the
framework layer the end event recorded in §9.1 makes the result visible to
subsequent stream work, and `WorkNCCL::wait` blocks the host on that event. Errors
are collective by contract: every rank must enter the matching collective in the
same order (the communicator-init synchronization at `nccl.h.in:290-291` is the
documented instance of that contract); one rank's timeout/abort therefore tears
down the communicator for all — the propagation path is watchdog/comm-abort
machinery (`waitForNcclOperation` revoke logic, §9.1) rather than a per-rank
return code. **Ordering:** enqueue is stream-ordered on each rank independently;
cross-rank progress requires the peers' kernels and proxies to be running — there
is no global barrier in the enqueue path itself.

### 9.6 RCCL deltas (source-backed only)

RCCL is an NCCL-API fork for ROCm: same `ncclAllReduce` entry shape
(`rccl/src/collectives.cc:244-246`), same `ncclEnqueueCheck` planner
(`rccl/src/enqueue.cc:3027`), transports P2P/SHM/NET/collNet plus a profiler
placeholder (`rccl/src/transport.cc:15-20`). Differences traced here: (a) intra-node
GPU edges are **XGMI** (Infinity Fabric), modeled as NVLink-type links with
speed/bandwidth weights (`rccl/src/graph/topo.cc:620,672`) and honored during
transport selection (`rccl/src/transport.cc:35-39`); (b) the device kernel is a HIP
kernel, so its launch/completion follows the ROCm path of §3.2/§4.2 by analogy —
the RCCL-specific launch lines were **not** traced (`not checked` for that hop);
(c) remote transport is the same verbs-class NET plugin pattern (IB/Ethernet
ports, GDR registration) under ROCm names — plugin internals not separately
traced. MSCCL++ / rocSHMEM paths are out of scope here; see
[`collectives.md`](collectives.md).

### 9.7 Cross-machine boundary summary

| Boundary | Intra-node path | Cross-node path | Mechanism (source) | Evidence |
| :-- | :-- | :-- | :-- | :-- |
| GPU ↔ GPU data | NVLink/NVSwitch, C2C, PCIe, XGMI peer access | — | P2P transport; `PATH_NVB/C2C/PIX/PXB/PHB`, XGMI-as-NVL (RCCL) | source-backed (§9.3–9.4.1) |
| GPU → host/NIC | — | PCIe (`PATH_P2C`), rail aggregation (`PATH_PXN`) | host fifo buffers + GDR when registered | GDR source-backed; staging inferred (§9.4.2) |
| CPU → NIC doorbell | — | proxy thread posts RDMA WRs | `ibv_post_send` QP writes (`net_ib/p2p.cc:251`) | source-backed |
| NIC ↔ NIC wire | — | IB/Ethernet fabric via switches | endpoints = QPs/CQs only; switch internals absent from source | vendor-doc-only / not checked |
| Remote NIC → GPU | — | RDMA write lands in GPU/host memory | GDR (`init.cc:713/717`) or host-buffer flag | source-backed endpoints; fabric not checked |
| Completion → host | stream event (§4.2) | proxy CQ poll + stream event | `progressOps` (`proxy.cc:801`); `WorkNCCL` end event | source-backed |

### 9.8 Ordering model and honest gaps (collectives)

No latency/throughput numbers are presented (`not measured`): conceptually a ring
all-reduce serializes chunk steps around the ring, so wall time is governed by the
slowest edge in the ring — inter-node NET edges (boundary 4) included — but nothing
here was measured on hardware. Not traced: inner device-kernel reduction loops
line-by-line; InfiniBand/Ethernet switch firmware, routing, and congestion control
(closed / vendor-doc-only); RCCL's HIP launch lines (by analogy to §3.2 only);
PXN rail-aggregation beyond the `graph.h` path-type comment; the non-GDR staging
buffer copy loop; MSCCL++ and DeepEP (see [`collectives.md`](collectives.md)).

### 9.9 Other collectives and variants — what changes in the dispatch path

Only all-reduce is traced stage-by-stage above. The other public collectives enter through
the same pattern (`src/collectives.cc`: build `ncclInfo` → `ncclEnqueueCheck`, RCCL fork
identical in shape, `rccl/src/collectives.cc:244-246`), crossing the same five boundaries
(§9.4) — what differs is algorithm/graph selection and, for two variants, where compute
happens. Semantics/cost/provider survey remains canonical in
[`collectives.md`](collectives.md) §1/§5; this table only records dispatch-path deltas.

| Collective / variant | Entry + enqueue | What changes vs the traced all-reduce | Evidence |
| :--- | :--- | :--- | :--- |
| Reduce-scatter / All-gather | Same | Literally the two ring phases of §9.4 step 5, run standalone; planner picks ring/tree/NVLS by size — same proxy/NIC boundaries, no new stages | `ncclReduceScatter`/`ncclAllGather` (`nccl.h.in`), `ncclBuildRings` (`rings.cc:29`) |
| Broadcast / Reduce | Same | Root-based tree (`src/graph/trees.cc`): root sources (broadcast) or sinks (reduce) the data; same boundaries, different graph and root handling | API in `nccl.h.in`; tree graph not line-traced |
| Send / Recv (P2P) | Same entry (`ncclSend`, `collectives.cc:383` → `ncclEnqueueCheck`) | Execution differs: pairwise per-channel transfer tasks (proxy-progressed, paired by `ncclGroupStart`) instead of ring collectives; matching order is per-pair, not all-rank | Entry source-backed; P2P execution detail `inferred`, not line-traced |
| All-to-all / All-to-all-v | Same (`ncclAlltoAll`, `nccl.h.in:648`; RCCL same spelling, `rccl/src/nccl.h.in:707`) | Every rank exchanges a distinct chunk with every other (uneven counts in `-v`); MoE dispatch/combine are this pattern at framework level — DeepEP is the specialised transport, see `collectives.md` §4 | API source-backed; DeepEP path out of scope here |
| Barrier | No library entry | No barrier entry point in the NCCL/RCCL public API; frameworks build it from all-reduce/broadcast, so its dispatch path *is* that collective's path | API list in `nccl.h.in` (absence) |
| NVLS / CollNet / symmetric variants | Same API | Hardware path differs: reduction in the NVLink switch (NVLS) or IB fabric (CollNet/SHARP), symmetric kernels multicast via registered windows — boundary 4 (fabric) becomes a compute site; copy-engine submission already noted in §9.2 | `collNetTransport` in transport list (§9.3); switch compute `vendor-doc-only` / not checked |
| Grouped (`ncclGroupStart`/`End`) | Already §9.1–9.2 | Batches several collectives into one plan/launch; no path change per collective | `NcclApi.cpp:573` |

## 10. What was *not* traced (honest gaps)

- CUDA user-mode runtime/driver (libcuda.so, libcudart.so), cuBLAS, cuDNN: **binary only**.
- NVIDIA GSP firmware and AMD MEC/pFP firmware: **closed**; only their kernel-side programming
  interfaces are source-backed.
- Level Zero below the API entry points (NEO command submission, `i915`/`xe` kernel ioctls):
  **not checked**.
- Vulkan / Metal / DirectML submission chains: **not checked** (no clones in this environment).
- DRM_ACCEL vendor ioctls (`drivers/accel/*`): present in the linux clone but **not checked** stage
  by stage.
- Any measured latency: **not measured**.

Cross-references: device-node and driver details in [`drivers.md`](drivers.md), capability entry
points in [`callgraph.md`](callgraph.md), kernel families in [`kernels.md`](kernels.md), snippet
evidence in [`snippets.md`](snippets.md), collectives in [`collectives.md`](collectives.md),
correctness of the traced kernels in the tensorverify project, hardware mechanisms in aihw, and
deployment implications in agentic-ecosystem.
