# Detailed Backend Driver Mapping [#](#detailed-backend-driver-mapping)
<a id="nvidia-cuda"></a>
## NVIDIA CUDA [#](#nvidia-cuda)
<div class="tablewrap">
| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| cudaMalloc / cudaFree | pytorch, vllm, cutlass, deep-ep, nccl, msccl, cuda-tile, megakernels, triton | /dev/nvidia0, /dev/nvidia-uvm* | cudaError_t, cudaDeviceSynchronize, cudaGetErrorString |
| cudaMemAdvise | pytorch, deepspeed, cutlass | /dev/nvidia* | cudaMemAdviseSetPreferredLocation, SetAccessedBy |
| cudaMemPool | pytorch, vllm | /dev/nvidia* | cudaCreatePool, cudaMemPoolCreate, cudaMemPoolDestroy |
| NCCL collectives | nccl, msccl, deep-ep | /dev/nvidia* | ncclUniqueId, ncclGroupStart/End, ncclAllReduce, ncclAllGather |
| GDR / PCIe | nccl | /dev/nvidia* | cuMemHostAlloc, cuMemHostGetDevicePointer |
</div>
<a id="amd-rocm--hip"></a>
## AMD ROCm / HIP [#](#amd-rocm--hip)
AMD Instinct accelerators (MI300-series and later) are programmed through the ROCm/HIP runtime via the `amdgpu` kernel driver; see the [ROCm documentation](https://rocm.docs.amd.com/en/latest/), the [AMD ROCm Programming Guide](https://rocm-handbook.amd.com/projects/amd-rocm-programming-guide/en/latest) (HIP programming model, runtime/memory management, graphs; v10.2.0), and the [AMD Instinct documentation](https://instinct.docs.amd.com/latest/).

<div class="tablewrap">
| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| hipMalloc / hipFree | pytorch, rccl, sglang, triton, tvm, deepspeed | /dev/dri/card*, /dev/rocm* | hipError_t, hipDeviceSynchronize, hipGetErrorString |
| hipMemImportFromShareableHandle | pytorch, deepspeed | /dev/dri/card* | HIP memory import from shared handles |
| RCCL collectives | rccl, sglang (via RCCL) | /dev/rocm* | rcclAllReduce, rcclAllGather, rcclReduceScatter |
| HIP graphs | triton, tvm | /dev/rocm* | hipGraphCreate, hipGraphLaunch |
| ROCm kernel compilation | tvm, deepspeed | /dev/rocm* | kernel object compilation, GCN assembly |
</div>
<a id="ai-agent-cudahip-portability-at-scale-moat-amd-2026"></a>
### AI-agent CUDA→HIP portability at scale: MOAT (AMD, 2026) [#](#ai-agent-cudahip-portability-at-scale-moat-amd-2026)
AMD's [MOAT](https://github.com/AMD-Ecosystem/moat) (*Migration Orchestration via Automated Translation*; [ROCm blog, 2026-12-11](https://rocm.blogs.amd.com/software-tools-optimization/moat-agent-ports/README.html), Jeff Daily) drives off-the-shelf coding agents (Claude Code / Codex) through five roles — intake, planner, porter, reviewer, validator — to port CUDA projects to ROCm/HIP. As of 2026-11-30 it had completed **127 ports** (from 587 screened candidates, 179 adopted forks), opened **119 upstream pull requests** (38 merged/landed, incl. Meta's FAISS and PyTorch3D and NVIDIA's barney/cuBQL), and recorded ~111M agent tokens and 1,992 failed builds (`reported` — vendor blog; a port counts as done only after the project's own test suite passes on real AMD hardware, and a person approves every upstream-visible step). The validation gates are the transferable lesson for this catalog: ports must pass on **wave64** (GCN + CDNA 1–4), **wave32** (RDNA + CDNA 5 / MI450), and **Windows** hardware — the wave64 gate catches the most bugs (code hard-coding 32-lane warp assumptions), and 93 runtime fault patterns were distilled into the open [`moat-cuda-to-rocm` skill](https://github.com/amd/skills/blob/main/skills/moat-cuda-to-rocm/SKILL.html). Counting conservatively, MOAT surfaced ≥70 latent bugs in the ported projects themselves, 45 issues against ROCm/AMD libraries, and 8 LLVM compiler bugs (`reported`). Cross-link: the agent-pipeline roles + human PR-approval pattern is noted in the [agentic-ecosystem report](../agentic-ecosystem/index.html).

<a id="intel-oneapi--xpu"></a>
## Intel oneAPI / XPU [#](#intel-oneapi--xpu)
<div class="tablewrap">
| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| xpuMalloc / xpmem | deepspeed, diffusers, pytorch (via ipex) | /dev/xpu* | xpmem_alloc, xpmem_free, xpu_get_device |
| Level Zero | sycl-compiler, deepspeed | /dev/dri/card*, /dev/intel-ipc* | zeContextCreate, zeDeviceMemAlloc, zeUSMAlloc |
| pin_memory / unpin_memory | pytorch, triton | /dev/xpu* | Host memory pinning for XPU transfers |
</div>
<a id="metal--mps-apple"></a>
## Metal / MPS (Apple) [#](#metal--mps-apple)
<div class="tablewrap">
| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| MPS API | pytorch, llama-cpp, transformers, xformers | /dev/metal*, MPS frameworks | MPSCreateCommandQueue, MPSImageNode, MPSFilterNode |
| MTLDevice | llama-cpp, tvm | /dev/metal* | Metal device creation, heap allocation |
| Metal kernel shaders | tvm, flash-attention (via WGSL) | /dev/metal* | Kernel compilation, pipeline state |
</div>
<a id="vulkan"></a>
## Vulkan [#](#vulkan)
<div class="tablewrap">
| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| Vulkan instance | tensorflow, llama-cpp, tvm | /dev/vulkan*, /dev/dri/card* | vkCreateInstance, vkPhysicalDevice, vkDeviceCreate |
| Vulkan memory allocation | tvm | /dev/vulkan* | VkMemoryAllocateInfo, VkMemoryRequirements |
| Vulkan synchronization | tvm | /dev/vulkan* | VkFence, VkSemaphore, VkEvent |
</div>
<a id="opencl"></a>
## OpenCL [#](#opencl)
<div class="tablewrap">
| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| OpenCL platform | tensorflow, llama-cpp, directml (reference), tvm | /dev/cl*, /dev/dri/card* | clGetPlatformIDs, clGetDeviceIDs, clCreateContext |
| OpenCL kernels | flash-attention, sglang (fallback) | /dev/cl* | clCreateKernel, clBuildProgram, clEnqueueNDRangeKernel |
</div>
<a id="sycl--oneapi"></a>
## SYCL / oneAPI [#](#sycl--oneapi)
<div class="tablewrap">
| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| libsycl | sycl-compiler, sycl-tla, llma-cpp | /dev/intel-fpga*, Level Zero ur* | sycl::queue, sycl::usm_allocator, cl::sycl::device |
| USM | sycl-compiler | /dev/ | urUSMGetHandleForAddressRangeExp, handler counterparts |
| AMX | sycl-compiler, pytorch, tvm, jax | /dev/intel-ipc* | Advanced Matrix Extensions, tile dispatch |
</div>
<a id="neuron--aws-trainium"></a>
## Neuron / AWS Trainium [#](#neuron--aws-trainium)
<div class="tablewrap">
| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| NeuronCore | tgi, transformers, diffusers | /dev/neuron* | neuron, Neural Network Compiler, XLA delegate |
| neuron-cc | transformers, diffusers | /dev/neuron* | Compiler for Trainium, graph optimizations |
</div>
<a id="moore-threads-musa"></a>
## Moore Threads MUSA [#](#moore-threads-musa)
<div class="tablewrap">
| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| mudnn.cu | sglang, llama-cpp | /dev/musa* | muDNN kernel, custom collective paths |
| MUSA runtime | sglang | /dev/musa* | Memory management, kernel dispatch |
</div>
<a id="habana-gaudi"></a>
## Habana Gaudi [#](#habana-gaudi)
<div class="tablewrap">
| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| Gaudi CCL | tgi, deepspeed | /dev/gaudi* | Custom collective communication, HCCL-like |
| Gaudi compiler | deepspeed | /dev/gaudi* | Model compilation, graph optimization |
</div>
<a id="linux-compute-acceleration-framework-drm_accel--ai-accelerator-drivers"></a>
## Linux Compute Acceleration Framework (DRM_ACCEL) & AI Accelerator Drivers [#](#linux-compute-acceleration-framework-drm_accel--ai-accelerator-drivers)
The Linux kernel ships a **Compute Acceleration Framework (`DRM_ACCEL`)** that integrates accelerator devices for machine-learning and deep-learning workloads into the DRM/GPU subsystem. This is the kernel-level layer that sits below userspace libraries such as NCCL, RCCL, oneCCL, DeepEP, DeepGEMM, ROCm, oneDNN, XLA and vendor runtimes.

<div class="tablewrap">
| Framework Layer | Kernel Component | AI Projects Consumed / Provided | Notes |
|---|---|---|---|
| Compute Acceleration framework | drivers/accel/ (DRM_ACCEL) | all AI accelerator drivers | Provides shared allocator, scheduler, GEM/shmem, FW loader, fault isolation |
| AMD AI Engine | drivers/accel/amdxdna/ (DRM_ACCEL_AMDXDNA, module amdxdna) | sglang, vllm (via DeepEP/DeepGEMM), deepspeed, pytorch (ROCm/ROCm-NPU) | NPU integrated into AMD client CPUs (Ryzen AI series, e.g. Strix Point, Gorgon Point); selected for ML workloads |
| Intel NPU | drivers/accel/ivpu/ (DRM_ACCEL_IVPU, module intel_vpu) | transformers (via oneCCL/XLA), deepspeed, diffusers, tgi (inference), pytorch (via ipex/oneDNN) | NPU (formerly VPU) for inference on Meteor Lake+; vision + DL |
| Arm Ethos-U | drivers/accel/ethosu/ (DRM_ACCEL_ARM_ETHOSU) | Arm-based AI inference (e.g. Qualcomm Snapdragon AI) | Ethos-U65/U85 NPU for DL inference |
| Qualcomm Cloud AI | drivers/accel/qaic/ (DRM_ACCEL_QAIC, module qaic) | sglang, tgi, deepspeed (Cloud AI accelerators) | PCIe cards for DL inference; IOCTL workload submission |
| Rocket / Rockchip NPU | drivers/accel/rocket/ (DRM_ACCEL_ROCKET) | sglang, deepspeed (via RKNPU), llama-cpp (via RKNN) | NPU inference acceleration; interface via include/uapi/drm/rocket_accel.h via Mesa3D Rocket driver |
| HabanaLabs AI | drivers/accel/habanalabs/ (DRM_ACCEL_HABANALABS) | tgi, deepspeed, transformers (Gaudi) | AIP PCIe cards for DL inference/training; IOCTL + GEM allocator |
</div>
<div class="tablewrap">
| Kernel subsystem | Responsibility | AI relevance |
|---|---|---|
| DRM | GPU/compute acceleration device framework, modesetting, GEM, scheduler | Common base for DRM_ACCEL and GPU drivers; shared for ML accelerators |
| DMA-BUF | Memory management / buffer sharing between processes and frameworks | Used by NCCL, DeepEP, ROCm SHMEM, oneDNN, XLA for interop; dma-buf subsystem shared by all frameworks |
| DRM scheduler | GPU job scheduling (DRM_SCHED) | Used by DRM_ACCEL and amdgpu/i915 to schedule compute and acceleration workloads |
| GEM / shmem / HMM | Graphics memory management | DRM_GEM_* helpers used by DRM_ACCEL for user-space memory; HMM (Heterogeneous Memory Management) mirrors accelerator memory into CPU page tables for on-demand migration and shared access |
</div>
<a id="unified--heterogeneous-memory-management--nvidia-uvm-and-linux-hmm-amd"></a>
## Unified / heterogeneous memory management — NVIDIA UVM and Linux HMM (AMD) [#](#unified--heterogeneous-memory-management--nvidia-uvm-and-linux-hmm-amd)
Two different mechanisms give kernels a single virtual address space across CPU and GPU memory; both are driver/OS memory management underneath the dispatch paths in [`dispatch.md`](docs/dispatch.html) §3.4, not instruction-level features (see `isagent` memory-ops cheat-sheet scope). Hardware page sizes/TLBs are catalogued in `aihw/`.

- **NVIDIA UVM (`/dev/nvidia-uvm*`).** Managed allocations (`cudaMallocManaged`,
`__managed__`) live in one Unified Virtual Addressing (UVA) space. Pages start CPU-resident at system page size; GPU-resident pages use the GPU page size (2 MB) — sizes catalogued in `aihw/`. On a CPU/GPU page fault the UVM driver migrates the pages the faulting side needs and retries the access transparently to the kernel; `cudaMemAdvise` (preferred location / accessed-by / read-mostly — see table above, incl. the CUDA 13 host-location fix in `findings.md`) and `cudaMemPrefetchAsync` steer residency ahead of launch, and oversubscribed managed memory evicts cold pages. Kernel-mode UVM internals are `vendor-doc-only`: no UVM sources were present in the `open-gpu-kernel-modules` clone checked for dispatch, only the device node and the runtime APIs above.

- **Linux HMM (AMD/ROCm).** Heterogeneous Memory Management is the kernel core
(`include/linux/hmm.h`, `migrate_vma_*` in the `linux` clone 15e8f96; authoritative text is kernel.org `mm/hmm.rst`, catalogued in `aihw/`): devices walk shared CPU page tables via `mmu_interval_notifier` (sole API since the `hmm_mirror` removal in Linux 5.10) and `hmm_range_fault()` populates/migrates ranges on faults. AMD wires this through `amdgpu_hmm_register()` (`drivers/gpu/drm/amd/amdgpu/amdgpu_hmm.c:130`, fault range at `:202`). On ROCm this surfaces as SVM: `hipMallocManaged`/`__managed__` from Vega onward, and plain host `new`/`malloc()` allocations from CDNA 2 with `XNACK=1` + HMM support — hardware on-demand migration vs driver-managed pre-kernel migration per the ROCm unified-memory docs catalogued in `aihw/`.

<div class="tablewrap">
| Aspect | NVIDIA UVM | Linux HMM (AMD) |
|---|---|---|
| Address space | UVA: one VA space, driver-managed residency | Shared CPU VA; device walks CPU page tables (SVM) |
| Fault handling | Driver migrates pages to the faulting side, retries | hmm_range_fault() populates/migrates (migrate_vma_* for device-private) |
| Allocation API | cudaMallocManaged, cudaMemAdvise*, prefetch | hipMallocManaged/__managed__; host new/malloc with XNACK+HMM (CDNA 2+) |
| Coherence angle | Managed-access coherence under verification in tensorverify/ | Same — migration/coherence semantics are the verification surface |
</div>
Related emulation/testbed reference: QEMU's CXL device model (<[https://www.qemu.org/docs/master/system/devices/cxl.html>)](https://www.qemu.org/docs/master/system/devices/cxl.html>)) functionally emulates CXL 2.0+ host bridges, root ports, switches, and Type 3 memory devices (CFMW/HDM-decoder interleaving) for software bring-up of exactly these host-managed-memory paths. Its scope is single-host functional emulation only — no coherency-protocol or fabric-management emulation — so it supports driver/software testing, not hardware coherence claims (see `tensorverify/`).
