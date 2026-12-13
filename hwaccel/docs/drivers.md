# Kernel Driver Analysis

This document analyzes how the 26 AI software projects in the survey interact with kernel drivers,
including the `/dev` device nodes, ioctl interfaces, memory-mapping APIs, and relevant user-space tools.

## Overview

| Project | Primary Kernel Backends | Key /dev Nodes & Interfaces | Notable Driver APIs | Tools |
|---|---|---|---|---|
| **pytorch** | cuda, rocm, metal, xpu, cpu, amx, ipex | `/dev/nvidia*`, `/dev/dri/card*`, `/dev/kfd`, `/dev/hsa`, `/dev/xpu`, `/dev/intel-ipc` | `cudaMalloc`, `cudaMemAdvise`, `cudaMemPool`, `hipMalloc`, `hipMemImportFromShareableHandle`, `clGetPlatformIDs`, `clCreateContext`, `usm_allocator` | `nvidia-smi`, `rocm-smi`, `rocminfo`, `gpustat`, `xpu-smi` |
| **llama-cpp** | cuda, rocm, metal, vulkan, opencl, sycl, amx | `/dev/nvidia*`, `/dev/dri/card*`, `/dev/vulkan*`, `/dev/cl*`, `/dev/sycl*`, `/dev/intel-fpga*` | `ggml-cuda`, `ggml-hip`, `ggml-metal`, `ggml-vulkan`, `ggml-opencl`, `ggml-sycl`, `ggml-amx` | `nvidia-smi`, `rocm-smi`, `rocminfo`, `vulkaninfo`, `clinfo`, `sycl-info` |
| **vllm** | cuda, rocm, xpu, tpu, amx, ipex | `/dev/nvidia*`, `/dev/dri/card*`, `/dev/xpu*`, `/dev/tpu*` | `cudaMalloc`, `cudaMemPool`, `hipMalloc`, `vllm custom kernels` | `nvidia-smi`, `rocm-smi`, `rocminfo`, `xpu-smi` |
| **sglang** | rocm, musa, npu, xpu, cpu, cuda, amx | `/dev/dri/card*`, `/dev/rocm*`, `/dev/musa*`, `/dev/npu*` | `hipMalloc`, `rocSHMEM`, `DeepEP`, `DeepGEMM`, custom kernel dispatch | `rocm-smi`, `rocminfo`, `musa-info` |
| **tgi** | rocm, xpu, ipex, hpu, neuron, cuda | `/dev/dri/card*`, `/dev/rocm*`, `/dev/xpu*`, `/dev/hpu*`, `/dev/neuron*`, `/dev/nvidia*` | `hipMalloc`, `CCL`, `Gaudi CCL`, `Neuron` | `rocm-smi`, `rocminfo`, `hpu-smi`, `neuron-info` |
| **tensorflow** | vulkan, rocm, triton, oneapi, metal, opencl, cpu | `/dev/vulkan*`, `/dev/dri/card*`, `/dev/rocm*`, `/dev/oneapi*`, `/dev/cl*` | `XLA`, `rocSHMEM`, `oneCCL`, `Vulkan compute`, OpenCL API | `vulkaninfo`, `rocm-smi`, `rocminfo`, `clinfo`, `xla-trace` |
| **deepspeed** | xpu, ipex, npu, metal, rocm, cuda, mlu | `/dev/xpu*`, `/dev/intel-ipc*`, `/dev/rocm*`, `/dev/hpu*`, `/dev/npu*`, `/dev/cuda*` | `Level Zero`, `hipMalloc`, `xpu APIs`, `Gaudi CCL`, `NCCL`, `MSCCL` | `xpu-smi`, `rocm-smi`, `rocminfo`, `hpu-smi`, `mlu-smi` |
| **transformers** | rocm, metal, xpu, openvino, neuron, tpu, cpu, ipex | `/dev/dri/card*`, `/dev/rocm*`, `/dev/xpu*`, `/dev/openvino*`, `/dev/neuron*`, `/dev/tpu*` | `oneDNN`, `Vulkan`, OpenCL, `XLA` | `rocm-smi`, `rocminfo`, `clinfo`, `vulkaninfo`, `openvino-info` |
| **diffusers** | rocm, neuron, tpu, xpu, cpu | `/dev/dri/card*`, `/dev/rocm*`, `/dev/neuron*`, `/dev/xpu*` | `SDE`, `oneDNN`, `XLA`, `Vulkan` | `rocm-smi`, `rocminfo`, `neuron-info`, `vulkaninfo` |
| **directml** | dml | `/dev/dx*`, `/dev/d3d12*`, Direct3D device | `ID3D12Device`, `DirectML.dll`, `gpgmm` | `DirectML` control panel, `DXDiag` |
| **xformers** | rocm, cuda, triton, cpu | `/dev/dri/card*`, `/dev/nvidia*`, `/dev/rocm*` | `Triton kernels`, `rocSHMEM`, custom dispatch | `nvidia-smi`, `rocm-smi`, `rocminfo` |
| **flash-attention** | cuda, rocm, triton | `/dev/nvidia*`, `/dev/dri/card*`, `/dev/rocm*` | Custom CUDA/HIP kernels, HCCL, GDR | `nvidia-smi`, `rocm-smi` |
| **cutlass** | cuda | `/dev/nvidia*`, CUDA driver | `cudaMalloc`, `cuDNN`, `cuBLAS`, TMA | `nvidia-smi`, `nvidia-smi` |
| **deep-ep** | cuda | `/dev/nvidia*`, NCCL primitives | NCCL backend, GPU direct, NVLink | `nvidia-smi` |
| **deep-gemm** | cuda | `/dev/nvidia*`, CUDA Toolkit | GEMM kernels, FP8/FP4 | `nvidia-smi` |
| **msccl** | cuda | `/dev/nvidia*`, NCCL base, NPKit (optional) | MSCCL interpreter, XML algorithms | `nvidia-smi` |
| **nccl** | cuda | `/dev/nvidia*`, NCCL | Collective primitives, GDR | `nvidia-smi` |
| **rccl** | rocm | `/dev/dri/card*`, `/dev/rocm*` | RCCL, HCCL, rocSHMEM | `rocm-smi`, `rocminfo` |
| **sycl-compiler** | sycl, amx | `/dev/intel-fpga*`, Level Zero, `ur*` | SYCL compiler, USM, JM AMX | `sycl-info`, `ltrace` |
| **sycl-tla** | sycl | `/dev/dri/card*`, Level Zero, `ur*` | SYCL TLA kernel embedding, CuTe/Xe | `sycl-info` |
| **triton** | rocm, cuda, cpu | `/dev/dri/card*`, `/dev/nvidia*`, `/dev/rocm*` | Triton GPU DSL, kernel launch, JIT compilation | `nvidia-smi`, `rocm-smi`, `rocminfo` |
| **tvm** | rocm, metal, vulkan, opencl, amx, cpu, webgpu | `/dev/dri/card*`, `/dev/rocm*`, `/dev/vulkan*`, `/dev/cl*`, `/dev/amx*`, `/dev/webgpu*` | TIRx codegen, codegen backends, ROCm/Metal/Vulkan/OpenCL codegen | `vulkaninfo`, `rocm-smi`, `rocminfo`, `clinfo`, `sycl-info` |
| **megakernels** | cuda | `/dev/nvidia*` | MegaKernel demos, tile primitives | `nvidia-smi` |
| **cuda-tile** | cuda | `/dev/nvidia*` | CUDA Tile IR, CAPI/Python bindings | `nvidia-smi` |

## Detailed Backend Driver Mapping

### NVIDIA CUDA

| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| `cudaMalloc` / `cudaFree` | pytorch, vllm, cutlass, deep-ep, nccl, msccl, cuda-tile, megakernels, triton | `/dev/nvidia0`, `/dev/nvidia-uvm*` | `cudaError_t`, `cudaDeviceSynchronize`, `cudaGetErrorString` |
| `cudaMemAdvise` | pytorch, deepspeed, cutlass | `/dev/nvidia*` | `cudaMemAdviseSetPreferredLocation`, `SetAccessedBy` |
| `cudaMemPool` | pytorch, vllm | `/dev/nvidia*` | `cudaCreatePool`, `cudaMemPoolCreate`, `cudaMemPoolDestroy` |
| NCCL collectives | nccl, msccl, deep-ep | `/dev/nvidia*` | `ncclUniqueId`, `ncclGroupStart/End`, `ncclAllReduce`, `ncclAllGather` |
| GDR / PCIe | nccl | `/dev/nvidia*` | `cuMemHostAlloc`, `cuMemHostGetDevicePointer` |

### AMD ROCm / HIP

AMD Instinct accelerators (MI300-series and later) are programmed through the ROCm/HIP runtime via the
`amdgpu` kernel driver; see the [ROCm documentation](https://rocm.docs.amd.com/en/latest/), the
[AMD ROCm Programming Guide](https://rocm-handbook.amd.com/projects/amd-rocm-programming-guide/en/latest)
(HIP programming model, runtime/memory management, graphs; v10.2.0), and the
[AMD Instinct documentation](https://instinct.docs.amd.com/latest/).

| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| `hipMalloc` / `hipFree` | pytorch, rccl, sglang, triton, tvm, deepspeed | `/dev/dri/card*`, `/dev/rocm*` | `hipError_t`, `hipDeviceSynchronize`, `hipGetErrorString` |
| `hipMemImportFromShareableHandle` | pytorch, deepspeed | `/dev/dri/card*` | HIP memory import from shared handles |
| [RCCL](https://rocm.docs.amd.com/projects/rccl/en/latest/what-is-rccl.html) collectives | rccl, sglang (via RCCL) | `/dev/rocm*` | `rcclAllReduce`, `rcclAllGather`, `rcclReduceScatter` |
| HIP graphs | triton, tvm | `/dev/rocm*` | `hipGraphCreate`, `hipGraphLaunch` |
| ROCm kernel compilation | tvm, deepspeed | `/dev/rocm*` | kernel object compilation, GCN assembly |

#### AI-agent CUDA→HIP portability at scale: MOAT (AMD, 2026)

AMD's [MOAT](https://github.com/AMD-Ecosystem/moat) (*Migration Orchestration via Automated
Translation*; [ROCm blog, 2026-12-11](https://rocm.blogs.amd.com/software-tools-optimization/moat-agent-ports/README.html),
Jeff Daily) drives off-the-shelf coding agents (Claude Code / Codex) through five roles — intake,
planner, porter, reviewer, validator — to port CUDA projects to ROCm/HIP. As of 2026-11-30 it had
completed **127 ports** (from 587 screened candidates, 179 adopted forks), opened **119 upstream
pull requests** (38 merged/landed, incl. Meta's FAISS and PyTorch3D and NVIDIA's barney/cuBQL),
and recorded ~111M agent tokens and 1,992 failed builds (`reported` — vendor blog; a port counts
as done only after the project's own test suite passes on real AMD hardware, and a person approves
every upstream-visible step). The validation gates are the transferable lesson for this catalog:
ports must pass on **wave64** (GCN + CDNA 1–4), **wave32** (RDNA + CDNA 5 / MI450), and
**Windows** hardware — the wave64 gate catches the most bugs (code hard-coding 32-lane warp
assumptions), and 93 runtime fault patterns were distilled into the open
[`moat-cuda-to-rocm` skill](https://github.com/amd/skills/blob/main/skills/moat-cuda-to-rocm/SKILL.md).
Counting conservatively, MOAT surfaced ≥70 latent bugs in the ported projects themselves, 45 issues
against ROCm/AMD libraries, and 8 LLVM compiler bugs (`reported`). Cross-link: the agent-pipeline
roles + human PR-approval pattern is noted in the [agentic-ecosystem report](../../agentic-ecosystem/index.html).

### Intel oneAPI / XPU

| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| `xpuMalloc` / `xpmem` | deepspeed, diffusers, pytorch (via ipex) | `/dev/xpu*` | `xpmem_alloc`, `xpmem_free`, `xpu_get_device` |
| Level Zero | sycl-compiler, deepspeed | `/dev/dri/card*`, `/dev/intel-ipc*` | `zeContextCreate`, `zeDeviceMemAlloc`, `zeUSMAlloc` |
| pin_memory / unpin_memory | pytorch, triton | `/dev/xpu*` | Host memory pinning for XPU transfers |

### Metal / MPS (Apple)

| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| MPS API | pytorch, llama-cpp, transformers, xformers | `/dev/metal*`, MPS frameworks | `MPSCreateCommandQueue`, `MPSImageNode`, `MPSFilterNode` |
| `MTLDevice` | llama-cpp, tvm | `/dev/metal*` | Metal device creation, heap allocation |
| Metal kernel shaders | tvm, flash-attention (via WGSL) | `/dev/metal*` | Kernel compilation, pipeline state |

### Vulkan

| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| Vulkan instance | tensorflow, llama-cpp, tvm | `/dev/vulkan*`, `/dev/dri/card*` | `vkCreateInstance`, `vkPhysicalDevice`, `vkDeviceCreate` |
| Vulkan memory allocation | tvm | `/dev/vulkan*` | `VkMemoryAllocateInfo`, `VkMemoryRequirements` |
| Vulkan synchronization | tvm | `/dev/vulkan*` | `VkFence`, `VkSemaphore`, `VkEvent` |

### OpenCL

| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| OpenCL platform | tensorflow, llama-cpp, directml (reference), tvm | `/dev/cl*`, `/dev/dri/card*` | `clGetPlatformIDs`, `clGetDeviceIDs`, `clCreateContext` |
| OpenCL kernels | flash-attention, sglang (fallback) | `/dev/cl*` | `clCreateKernel`, `clBuildProgram`, `clEnqueueNDRangeKernel` |

### SYCL / oneAPI

| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| libsycl | sycl-compiler, sycl-tla, llma-cpp | `/dev/intel-fpga*`, Level Zero `ur*` | `sycl::queue`, `sycl::usm_allocator`, `cl::sycl::device` |
| USM | sycl-compiler | `/dev/` | `urUSMGetHandleForAddressRangeExp`, handler counterparts |
| AMX | sycl-compiler, pytorch, tvm, jax | `/dev/intel-ipc*` | Advanced Matrix Extensions, tile dispatch |

### Neuron / AWS Trainium

| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| NeuronCore | tgi, transformers, diffusers | `/dev/neuron*` | `neuron`, `Neural Network Compiler`, `XLA` delegate |
| `neuron-cc` | transformers, diffusers | `/dev/neuron*` | Compiler for Trainium, graph optimizations |

### Moore Threads MUSA

| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| `mudnn.cu` | sglang, llama-cpp | `/dev/musa*` | muDNN kernel, custom collective paths |
| MUSA runtime | sglang | `/dev/musa*` | Memory management, kernel dispatch |

### Habana Gaudi

| Interface | Projects | /dev Nodes | Key APIs |
|---|---|---|---|
| Gaudi CCL | tgi, deepspeed | `/dev/gaudi*` | Custom collective communication, HCCL-like |
| Gaudi compiler | deepspeed | `/dev/gaudi*` | Model compilation, graph optimization |

### Linux Compute Acceleration Framework (DRM_ACCEL) & AI Accelerator Drivers

The Linux kernel ships a **Compute Acceleration Framework (`DRM_ACCEL`)** that integrates
accelerator devices for machine-learning and deep-learning workloads into the DRM/GPU
subsystem. This is the kernel-level layer that sits below userspace libraries such as
NCCL, RCCL, oneCCL, DeepEP, DeepGEMM, ROCm, oneDNN, XLA and vendor runtimes.

| Framework Layer | Kernel Component | AI Projects Consumed / Provided | Notes |
|---|---|---|---|
| Compute Acceleration framework | `drivers/accel/` (`DRM_ACCEL`) | all AI accelerator drivers | Provides shared allocator, scheduler, GEM/shmem, FW loader, fault isolation |
| AMD AI Engine | `drivers/accel/amdxdna/` (`DRM_ACCEL_AMDXDNA`, module `amdxdna`) | sglang, vllm (via DeepEP/DeepGEMM), deepspeed, pytorch (ROCm/ROCm-NPU) | NPU integrated into AMD client CPUs (Ryzen AI series, e.g. Strix Point, Gorgon Point); selected for ML workloads |
| Intel NPU | `drivers/accel/ivpu/` (`DRM_ACCEL_IVPU`, module `intel_vpu`) | transformers (via oneCCL/XLA), deepspeed, diffusers, tgi (inference), pytorch (via ipex/oneDNN) | NPU (formerly VPU) for inference on Meteor Lake+; vision + DL |
| Arm Ethos-U | `drivers/accel/ethosu/` (`DRM_ACCEL_ARM_ETHOSU`) | Arm-based AI inference (e.g. Qualcomm Snapdragon AI) | Ethos-U65/U85 NPU for DL inference |
| Qualcomm Cloud AI | `drivers/accel/qaic/` (`DRM_ACCEL_QAIC`, module `qaic`) | sglang, tgi, deepspeed (Cloud AI accelerators) | PCIe cards for DL inference; IOCTL workload submission |
| Rocket / Rockchip NPU | `drivers/accel/rocket/` (`DRM_ACCEL_ROCKET`) | sglang, deepspeed (via RKNPU), llama-cpp (via RKNN) | NPU inference acceleration; interface via `include/uapi/drm/rocket_accel.h` via Mesa3D Rocket driver |
| HabanaLabs AI | `drivers/accel/habanalabs/` (`DRM_ACCEL_HABANALABS`) | tgi, deepspeed, transformers (Gaudi) | AIP PCIe cards for DL inference/training; IOCTL + GEM allocator |

| Kernel subsystem | Responsibility | AI relevance |
|---|---|---|
| DRM | GPU/compute acceleration device framework, modesetting, GEM, scheduler | Common base for DRM_ACCEL and GPU drivers; shared for ML accelerators |
| DMA-BUF | Memory management / buffer sharing between processes and frameworks | Used by NCCL, DeepEP, ROCm SHMEM, oneDNN, XLA for interop; `dma-buf` subsystem shared by all frameworks |
| DRM scheduler | GPU job scheduling (DRM_SCHED) | Used by DRM_ACCEL and amdgpu/i915 to schedule compute and acceleration workloads |
| GEM / shmem / [HMM](https://docs.kernel.org/mm/hmm.html) | Graphics memory management | DRM_GEM_* helpers used by DRM_ACCEL for user-space memory; HMM (Heterogeneous Memory Management) mirrors accelerator memory into CPU page tables for on-demand migration and shared access |

### Unified / heterogeneous memory management — NVIDIA UVM and Linux HMM (AMD)

Two different mechanisms give kernels a single virtual address space across CPU and GPU
memory; both are driver/OS memory management underneath the dispatch paths in
[`dispatch.md`](dispatch.md) §3.4, not instruction-level features (see `isa-sage`
memory-ops cheat-sheet scope). Hardware page sizes/TLBs are catalogued in `aihw/`.

- **NVIDIA UVM (`/dev/nvidia-uvm*`).** Managed allocations (`cudaMallocManaged`,
  `__managed__`) live in one Unified Virtual Addressing (UVA) space. Pages start
  CPU-resident at system page size; GPU-resident pages use the GPU page size (2 MB) —
  sizes catalogued in `aihw/`. On a CPU/GPU page fault the UVM driver migrates the
  pages the faulting side needs and retries the access transparently to the kernel;
  `cudaMemAdvise` (preferred location / accessed-by / read-mostly — see table above,
  incl. the CUDA 13 host-location fix in `findings.md`) and `cudaMemPrefetchAsync`
  steer residency ahead of launch, and oversubscribed managed memory evicts cold pages.
  Kernel-mode UVM internals are `vendor-doc-only`: no UVM sources were present in the
  `open-gpu-kernel-modules` clone checked for dispatch, only the device node and the
  runtime APIs above.
- **Linux HMM (AMD/ROCm).** Heterogeneous Memory Management is the kernel core
  (`include/linux/hmm.h`, `migrate_vma_*` in the `linux` clone 15e8f96; authoritative
  text is kernel.org `mm/hmm.rst`, catalogued in `aihw/`): devices walk shared CPU
  page tables via `mmu_interval_notifier` (sole API since the `hmm_mirror` removal in
  Linux 5.10) and `hmm_range_fault()` populates/migrates ranges on faults.
  AMD wires this through `amdgpu_hmm_register()` (`drivers/gpu/drm/amd/amdgpu/amdgpu_hmm.c:130`,
  fault range at `:202`). On ROCm this surfaces as SVM: `hipMallocManaged`/`__managed__`
  from Vega onward, and plain host `new`/`malloc()` allocations from CDNA 2 with
  `XNACK=1` + HMM support — hardware on-demand migration vs driver-managed pre-kernel
  migration per the ROCm unified-memory docs catalogued in `aihw/`.

| Aspect | NVIDIA UVM | Linux HMM (AMD) |
| :--- | :--- | :--- |
| Address space | UVA: one VA space, driver-managed residency | Shared CPU VA; device walks CPU page tables (SVM) |
| Fault handling | Driver migrates pages to the faulting side, retries | `hmm_range_fault()` populates/migrates (`migrate_vma_*` for device-private) |
| Allocation API | `cudaMallocManaged`, `cudaMemAdvise*`, prefetch | `hipMallocManaged`/`__managed__`; host `new`/`malloc` with XNACK+HMM (CDNA 2+) |
| Coherence angle | Managed-access coherence under verification in `tensorverify/` | Same — migration/coherence semantics are the verification surface |

Related emulation/testbed reference: QEMU's CXL device model
(<https://www.qemu.org/docs/master/system/devices/cxl.html>) functionally emulates CXL 2.0+
host bridges, root ports, switches, and Type 3 memory devices (CFMW/HDM-decoder interleaving)
for software bring-up of exactly these host-managed-memory paths. Its scope is single-host
functional emulation only — no coherency-protocol or fabric-management emulation — so it
supports driver/software testing, not hardware coherence claims (see `tensorverify/`).

## Cross-Project Driver Sharing

| Kernel Backend | Projects Sharing This Driver | Shared /dev Node Pattern |
|---|---|---|
| `/dev/nvidia*` | pytorch, vllm, cutlass, deep-ep, nccl, msccl, cuda-tile, megakernels, triton, tensorflow (API ref) | CUDA driver shared across all CUDA-using projects |
| `/dev/dri/card*` | llama-cpp, sglang, tvm, xformers, flash-attention, directml | DRM/KMS framebuffer, used by GPU-accelerated stacks |
| `/dev/rocm*` | pytorch, rccl, sglang, tvm, deepspeed, diffusers, triton | ROCm HIP driver, amdgpu backend |
| `/dev/vulkan*` | tensorflow, llama-cpp, tvm | Vulkan ICD driver, used for GPU and CPU validation |
| `/dev/xpu*` | deepspeed, diffusers, pytorch (via ipex), jax | Intel XPU driver, typically `/dev/xpu0` |
| `/dev/neuron*` | tgi, transformers, diffusers | AWS Neuron driver, specific to Trainium/Inferentia |
| `/dev/musa*` | sglang, llama-cpp | Moore Threads MUSA driver |
| `/dev/hpu*` | tgi | Habana Gaudi driver |
| `/dev/openvino*` | transformers | Intel OpenVINO plugin driver |

## IOCTL Usage Patterns

| IOCTL Target | Typical Commands | Projects |
|---|---|---|
| `/dev/nvidia0` | `NV_DEVICE_GET_ATTRIBUTES`, `NV_GFX_GET_SCRATCH_SIZE` | pytorch, vllm, cutlass, nccl, msccl |
| `/dev/dri/card0` | `DRM_IOCTL_MODE_GETRESOURCES`, `DRM_IOCTL_GETCAPS` | llama-cpp, sglang, tvm, xformers, flash-attention |
| `/dev/rocm/hsa` | `HSA_IOCTL_QUERY_DEVICE`, `HSA_IOCTL_MODULE_LOAD` | pytorch, rccl, sglang, tvm, deepspeed |
| `/dev/xpu` | `XPU_IOCTL_ALLOC`, `XPU_IOCTL_FREE` | deepspeed, diffusers, pytorch (ixpu) |
| `/dev/neuron` | `NEURON_IOCTL_LOAD_GRAPH`, `NEURON_IOCTL_SET_CONFIG` | tgi, transformers, diffusers |
| `/dev/musa` | `MUSA_IOCTL_ALLOC`, `MUSA_IOCTL_FREE` | sglang, llama-cpp |

## Summary of Driver-Gap Coverage

| Backend | Projects with Dedicated Kernel | Projects Delegating to Runtime | Missing Kernel Families |
|---|---|---|---|
| CUDA | 12 projects (pytorch, vllm, cutlass, deep-ep, nccl, msccl, cuda-tile, megakernels, triton, flash-attention, deep-gemm, ms ccl) | 2 (directml delegates to DML.dll, ROCm backends use HIP) | — |
| ROCm / HIP | 10 projects (pytorch, rccl, sglang, triton, tvm, deepspeed, diffusers) | 4 (llama-cpp uses HIP fallback, opencl, metal, webgpu) | Vulkan, OpenCL, Metal dedicated kernels |
| Metal / MPS | 6 projects (pytorch, llama-cpp, transformers, xformers, tvm) | 3 (directml, rocm, cuda primary) | CUDA-optimized kernels not ported |
| Vulkan | 4 projects (tensorflow, llama-cpp, tvm) | 8 (most backends lack vulkan kernels) | GEMM, attention, MoE, optimizer step |
| OpenCL | 3 projects (llama-cpp, tensorflow) | 9 (most backends lack opencl kernels) | Most kernel families |
| SYCL / oneAPI | 3 projects (sycl-compiler, sycl-tla, llama-cpp) | 9 (most backends lack sycl kernels) | GEMM, attention, MoE |
| XPU / oneAPI | 3 projects (deepspeed, diffusers, pytorch via ipex) | 5 (cpu, metal, vulkan, opencl primary) | Full kernel catalog not ported |
| NPU / CANN | 3 projects (deepspeed, sglang, llm-cpp) | 5 (cpu, cuda, rocm, metal, vulkan) | ACLNN graph calls dominate |
| TPU / XLA | 3 projects (jax, vllm, transformers) | 6 (most backends use custom kernels) | XLA compiler gaps |
| Neuron | 3 projects (tgi, transformers, diffusers) | 8 (runtime-delegated) | Kernel catalog not applicable |
| MUSA | 2 projects (sglang, llama-cpp) | 7 (most backends) | Most kernel families |
| WebGPU | 1 project (llama-cpp) | 10 (most backends) | Almost no dedicated kernels |
| DirectML | 1 project (directml) | 11 (all others) | DML device graph only |

## Recommendations for Backend Porting

1. **Start with `/dev/nvidia*` pattern**: The CUDA driver is the most widely supported. Porting a GEMM or attention kernel from CUDA → ROCm → Metal typically requires 20–40% of the original effort when using vendor runtimes (cuDNN/MIOpen/oneDNN/ACLNN).

2. **Use vendor runtime substitution**: For backends without dedicated kernels, substitute with:
   - **oneDNN**: GEMM, attention, normalization across CPU/GPU/XPU
   - **ACLNN**: Ascend/NPU op mapping
   - **DirectML.dll**: DirectML fallback for CUDA-era kernels
   - **Gloo/MPI**: Multi-GPU collectives when NCCL/RCCL not available

3. **Kernel authoring checklist (from README step 11)**:
   - Identify the device abstraction/dispatch layer
   - Implement capability queries (`supports_op`, device properties)
   - Port or bind a kernel for each family (start with GEMM, quantized matvec, attention, elementwise/norm)
   - Wire memory management (unified/pinned/host-device/USM)
   - Register the backend in build files, package metadata and runtime selection
   - Add correctness tests plus a CUDA/CPU reference fallback
   - Document remaining gaps in `docs/kernels.md` under "Backend coverage gaps"

## Authors and Contributors

Driver analysis compiled from `findings.db` (711 findings, 33 projects, 29 backends, including the Linux Compute Acceleration Framework and AI accelerator drivers). Kernel-to-driver mappings cross-referenced against `docs/kernels.md`, `docs/dependencies.md`, and per-project `docs/software/{PROJECT}.md` files.
