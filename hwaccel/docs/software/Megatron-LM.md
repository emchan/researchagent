# Findings — Megatron-LM

Generated from [`findings.db`](../../findings.db) — 14 findings across 4 backends. See also [`findings.md`](../findings.md) (all projects) and [`index.html`](../../index.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 8 | `7f4f86c2d878` (2026-12-05) | inference: Enable PDL for the NVLS collectives and MoE kernels (#9742) |
| `cpu` | 4 | `868794628a6d` (2026-12-04) | Inference, aarch64 only: Validate CPU placement during dynamic inference engine initializa |
| `npu` | 1 | `c030b0172860` (2026-09-17) | Use dynamic device_type in torch.amp.custom_fwd/custom_bwd |
| `rocm` | 1 | `595b78bbf30d` (2026-09-23) | [Dev] Stage async checkpoint tensors through pageable memory on ROCm |
| **all** | **14** | | |

## Findings

### 1. Use dynamic device_type in torch.amp.custom_fwd/custom_bwd

- **Commit:** `c030b01728607977c37ad1a551551862bd8a7f8c`
- **Author / Date:** li-lizhe (2026-09-17)
- **File:** `megatron/core/tensor_parallel/layers.py`
- **Backend:** `npu`
- **Notes:** Replaces the hardcoded device_type='cuda' in torch.amp.custom_fwd/custom_bwd with torch.accelerator.current_accelerator().device_type. On Ascend NPU the autocast context is registered as device_type='npu', so the old decorator silently bypassed autocast; the dynamic lookup makes tensor-parallel layers work on NPU and other non-CUDA accelerators without a separate code path.

### 2. [Dev] Stage async checkpoint tensors through pageable memory on ROCm

- **Commit:** `595b78bbf30dfe82149724b27fd6decdbeb06f20`
- **Author / Date:** Sree Rohith Pulipaka (2026-09-23)
- **File:** `megatron/core/dist_checkpointing/strategies/filesystem_async.py`
- **Backend:** `rocm`
- **Notes:** Stages asynchronous-checkpoint tensors through pageable host memory when running on ROCm. FileSystemWriterAsync.preload_tensors used pinned host memory for non_blocking D2H copies, but forking the async checkpoint writer after pinning a large tensor segfaults on HIP. The patch forces blocking copies into pageable memory only under HIP; CUDA keeps the pinned, non-blocking fast path.

### 3. Inference, aarch64 only: Validate CPU placement during dynamic inference engine initialization (#9082)

- **Commit:** `868794628a6d7c7b66f929955639e51dda66b784`
- **Author / Date:** helen ngo (2026-12-04)
- **File:** `megatron/core/inference/config.py`
- **Backend:** `cpu`
- **Notes:** Adds aarch64-only validation of CPU placement to the dynamic inference engine. The engine can run CPU-resident inference on aarch64 hosts, so initialization now checks that no CUDA/NPU device is required, validates the configured CPU device count and placement, and fails early with a clear message instead of hitting an opaque device error later.

### 4. Guard the module-level triton import in moe/ops/paged_stash.py

- **Commit:** `1a0add687c9dc6e32ea57071f0504703652fca10`
- **Author / Date:** Rui Zhu (2026-08-26)
- **File:** `megatron/core/transformer/moe/ops/paged_stash.py`
- **Backend:** `cpu`
- **Notes:** Guards the module-level Triton import in moe/ops/paged_stash.py, which sits on the unconditional `import megatron.core` path. Triton is not a declared dependency and is absent from manylinux aarch64 torch wheels, so the import made Megatron unimportable on CPU/aarch64 installs. The guard substitutes the tree's MagicMock idiom and only enables the paged-stash path when Triton is present.

### 5. ADLR/megatron-lm!2526 - Optimizer CPU offload support

- **Commit:** `60007c93d3aad8ce5fcca8c60267220e22f35b45`
- **Author / Date:** Jack Chang (2025-02-14)
- **File:** `megatron/core/optimizer/__init__.py`
- **Backend:** `cpu`
- **Notes:** Adds optimizer CPU offload: Adam moments and master weights can live in pinned host memory while the model remains on the accelerator. This lets a training job trade host PCIe bandwidth for a much larger optimizer-state budget, the same lever that non-CUDA accelerators with small HBM rely on; the step copies slices H2D, updates, and copies them back on a dedicated stream.

### 6. Preserve pinned host memory for CPU-offloaded FP32 params (#4547)

- **Commit:** `faecf6b5033ff39c84c4ca64ba0018e4566784f2`
- **Author / Date:** Orange-Lv (2026-08-21)
- **File:** `megatron/core/optimizer/cpu_offloading/hybrid_optimizer.py`
- **Backend:** `cpu`
- **Notes:** Preserves pinned host memory when CPU-offloaded FP32 parameters are rebuilt. The hybrid-device optimizer was reallocating the host master buffer as pageable memory on some resume and reconfiguration paths, turning the offload copies into slow pageable H2D/D2H transfers. The fix keeps the pinned allocation and reuses it, which matters most on PCIe-attached non-CUDA devices where host bandwidth is the bottleneck.

### 7. inference: Enable PDL for the NVLS collectives and MoE kernels (#9742)

- **Commit:** `7f4f86c2d878cd7abb72f9de4350a07b039af803`
- **Author / Date:** Song Bian (2026-12-05)
- **File:** `megatron/core/inference/communication/torch_symm_triton/collectives.py`
- **Backend:** `cuda`
- **Notes:** Enables programmatic dependent launch (PDL) for the NVLS collectives and MoE kernels used by inference. Kernels call gdc_wait() before touching producer data and are launched with the PDL launch attribute, overlapping the launch of the next kernel with the tail of the previous one while keeping memory ordering correct; this hides launch latency in the decode path on Hopper/Blackwell.

### 8. inference: Enable PDL for Triton kernels (#9406)

- **Commit:** `e54d3896a1c5ce14b08d0a493a078c77c01a182c`
- **Author / Date:** Jupiter (2026-11-22)
- **File:** `megatron/core/inference/contexts/fused_kv_append_kernel.py`
- **Backend:** `cuda`
- **Notes:** Adds PDL to the Triton inference kernels (fused KV append, zero-padding rows, sigmoid top-k, MXFP8 quantize). Each kernel takes a USE_PDL constexpr, begins with gdc_wait(), and is launched with pdl_kwargs(); the overlap is enabled only under torch.inference_mode() on compute capability 9.0+ and can be disabled with MCORE_INFERENCE_TRITON_PDL=0, leaving training and older GPUs unchanged.

### 9. Release a discarded CUDA graph's pool memory when the graph is reset

- **Commit:** `17a51d03cfb167513e7911595aaaf7541bc6a870`
- **Author / Date:** Xiaowei Ren (2026-11-14)
- **File:** `megatron/core/full_cuda_graph.py`
- **Backend:** `cuda`
- **Notes:** Releases a discarded CUDA graph's private pool memory when the graph is reset. After a paged-stash overflow or a rejected step, the captured graphs were discarded but their pool stayed cached and unusable by eager steps, inflating peak memory (204 GiB vs 159 GiB on a Nemotron-4 proxy). Emptying the allocator cache on reset brings the rerun/warmup peak down to 168 GiB.

### 10. Reject host-synchronizing MoE dispatchers under full-iteration CUDA graphs

- **Commit:** `56828f145ac45640d4221180f26ff6b1503fa4d6`
- **Author / Date:** Xiaowei Ren (2026-11-18)
- **File:** `megatron/core/transformer/transformer_config.py`
- **Backend:** `cuda`
- **Notes:** Rejects host-synchronizing MoE dispatchers during full-iteration CUDA graph capture. The AllGather dispatcher and the unpadded AlltoAll dispatcher copy routing metadata to the CPU inside the step, which cannot be captured; config validation now rejects AllGather outright and requires expert capacity plus padding for AlltoAll, while megakernel backends remain allowed.

### 11. Join only captured GTP side streams in the grad-reduction fence

- **Commit:** `0b8bd912b5506b3f7f7b6553117565b4540a1f8a`
- **Author / Date:** Xiaowei Ren (2026-12-02)
- **File:** `megatron/core/tensor_parallel/generalized_tensor_parallelism.py`
- **Backend:** `cuda`
- **Notes:** Fixes CUDA graph capture of the gradient-reduction fence: it joined every all-gather and reduce-scatter side stream, including streams that did no captured work, which raises cudaErrorStreamCaptureIsolation. The fence now applies the same rule as the all-gather join and waits only on streams that actually joined the capture.

### 12. perf(GTP): pool reduce-scatter output buffers under full-iteration CUDA graphs

- **Commit:** `4136c1f27f2775b8c408e6552664e3300c706b02`
- **Author / Date:** Xiaowei Ren (2026-11-23)
- **File:** `megatron/core/tensor_parallel/generalized_tensor_parallelism.py`
- **Backend:** `cuda`
- **Notes:** Pools generalized-tensor-parallel reduce-scatter output buffers under a full-iteration CUDA graph. A graphed reduce-scatter ticket previously kept its output buffer forever so independently replayed per-layer graphs could not recycle it; a full-iteration graph has a fixed order, so the buffers can return to the pool as in eager mode, removing one buffer per weight.

### 13. perf(moe): skip the combine communication when re-running a checkpointed MoE layer

- **Commit:** `47d5f274284a84f787a189ba852ecd5fa2c54380`
- **Author / Date:** wdykas (2026-10-19)
- **File:** `megatron/core/tensor_parallel/mappings.py`
- **Backend:** `cuda`
- **Notes:** Skips the combine all-to-all (AlltoAll dispatcher) or combine reduce-scatter (AllGather dispatcher) when a checkpointed MoE layer is re-run during backprop. The recompute only rebuilds the autograd graph; the combined values are not read by the backward of the unpermutation, shared-expert add or layer output, so the communication is dead work and is elided while the combine's own backward still runs.

### 14. perf(moe): skip the recompute combine communication for latent MoE too

- **Commit:** `1592e1c48a06dcbadb2883f2d9e056d91fc8b91f`
- **Author / Date:** wdykas (2026-10-19)
- **File:** `megatron/core/transformer/moe/moe_layer.py`
- **Backend:** `cuda`
- **Notes:** Extends the recompute-combine elision to latent MoE. Because fc2_norm and fc2_latent_proj read the combined latent tensor, the forward now retains the unpermuted combined latent values ([tokens, moe_latent_size]) so the re-run can reuse them instead of repeating the combine all-to-all; outputs and gradients remain bitwise identical.

