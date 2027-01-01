# Backend coverage gaps & how to fill them [#](#backend-coverage-gaps--how-to-fill-them)
Gaps are cells where a backend has **no dedicated kernel** (`—`) or only delegates to a vendor runtime, read from the [Master comparison](#master-comparison--kernel-families--backends) table above and section A below. CUDA is the reference — it carries every family; everything else is measured against it.

<a id="gap-summary-by-backend-vs-cuda-reference"></a>
## Gap summary by backend (vs CUDA reference) [#](#gap-summary-by-backend-vs-cuda-reference)
<div class="tablewrap">
| Backend | Missing / weak families | Why it matters |
|---|---|---|
| zDNN (IBM z, 14 files) | quantized matvec, softmax, rms/layer norm, rope, get_rows, topk/argmax, cumsum, conv, pool, im2col, MoE, linear attention, allreduce, optimizer step — only GEMM, flash attention, dequantize and quantize present | IBM Z inference currently falls back to CPU for most work; a dedicated path would unlock low-latency z-arch serving. |
| Hexagon (Qualcomm HTP) | GEMM, quantized matvec, flash attention, dequantize, MoE, linear attention | Qualcomm NPU/HTP is the main mobile accelerator; missing families force CPU fallback for those ops. |
| Ethos-U (Arm) | quantized matvec, dequantize, topk/argmax, pool, MoE | Arm microcontrollers need these to run full inference graphs without a host round-trip. |
| Metal / MPS | dequantize, cumsum, im2col, MoE | Apple Silicon is the main non-NVIDIA GPU; missing families push work back to CPU or vendor paths. |
| CPU / AMX (llama.cpp lens) | quantized matvec, flash attention, MoE, linear attention | llama.cpp's CPU path lacks these even though vLLM/SGLang ship dedicated AMX kernels — a gap between the two stacks. |
| WebGPU | MoE, allreduce, optimizer step (otherwise fairly complete) | WebGPU is otherwise well-covered; only distributed and training ops are missing. |
| OpenCL | pool, allreduce, optimizer step | OpenCL has no dedicated pooling/collective/optimizer kernels in these clones. |
| Vulkan | allreduce (otherwise very complete) | Only collectives is missing — everything else is covered by the 206 shaders. |
| MUSA (Moore Threads) | linear attention, collectives, optimizer step; mostly delegates to muDNN | MUSA ships only mudnn.cu + a few SGLang kernels; most work goes through the cuDNN→muDNN shim. |
| NPU / CANN (Huawei) | no dedicated kernels for many families — everything is an ACLNN graph call | NPU inference delegates to the vendor runtime rather than hand-written kernels. |
</div>
<a id="how-gaps-can-be-filled"></a>
## How gaps can be filled [#](#how-gaps-can-be-filled)
Two complementary paths: **substitution** (reuse an existing kernel or vendor runtime) and **AI-assisted authoring** (adapt a reference kernel, or write one from scratch with LLM help). For each gap below, both are sketched.

<a id="1-collectives--allreduce--only-cuda--hexagon-have-dedicated-kernels"></a>
### 1. Collectives / allreduce — only CUDA & Hexagon have dedicated kernels [#](#1-collectives--allreduce--only-cuda--hexagon-have-dedicated-kernels)
- Substitution: reuse the NCCL→RCCL shared lineage for ROCm; for other backends substitute a vendor collective (oneCCL for Intel, HCCL via CANN for Huawei, XLA `all_gather.py` / Gloo / MPI for CPU) or fall back to host-side Gloo/shm.- AI: adapt an NCCL protocol kernel (LL / LL128 / Simple) into the target backend's ISA — an LLM can translate the reference given the op spec; or write a new allreduce for WebGPU using subgroup operations from scratch.
<a id="2-optimizer-step--only-cuda-vulkan--sycl-have-dedicated-kernels"></a>
### 2. Optimizer step — only CUDA, Vulkan & SYCL have dedicated kernels [#](#2-optimizer-step--only-cuda-vulkan--sycl-have-dedicated-kernels)
- Substitution: use vendor optimizer kernels (oneDNN / cuDNN equivalent) or CPU Adam/AdamW; llama.cpp has `opt_step` only for CUDA/Vulkan/SYCL — substitute with a generic elementwise loop in the target backend's runtime.- AI: adapt ggml's `opt-step-adamw.cu` to another backend (e.g. Metal MSL or WebGPU WGSL); LLMs are good at this translation given the reference kernel + op spec.
<a id="3-moe--grouped-gemm--absent-from-metal-webgpu-cpullamacpp-hexagon-ethos-u--zdnn"></a>
### 3. MoE / grouped GEMM — absent from Metal, WebGPU, CPU(llama.cpp), Hexagon, Ethos-U & zDNN [#](#3-moe--grouped-gemm--absent-from-metal-webgpu-cpullamacpp-hexagon-ethos-u--zdnn)
- Substitution: use a vendor runtime's grouped GEMM (oneDNN, cuBLASLt/MIOpen equivalent) or fall back to per-expert dense GEMM; for llama.cpp substitute with the indexed `mul_mm` path in Metal/WebGPU.- AI: adapt vLLM's `moe_wna16.cu` / CUTLASS grouped kernels to another backend, or write a new MoE kernel for WebGPU using subgroup ops — an LLM can generate this from the op spec + reference implementation.
<a id="4-quantized-matvec--missing-on-cpuhexagonethos-uzdnn-llamacpp-lens"></a>
### 4. Quantized matvec — missing on CPU/Hexagon/Ethos-U/zDNN (llama.cpp lens) [#](#4-quantized-matvec--missing-on-cpuhexagonethos-uzdnn-llamacpp-lens)
- Substitution: use an existing dequant+GEMM path; for CPU substitute with oneDNN or AMX INT8 kernels; for zDNN fall back to the generic CPU vec path.- AI: adapt ggml's `mmvq.cu` (or Vulkan `mul_mat_vec*.comp`) to another backend — an LLM can translate these given the reference + op spec.
<a id="5-flash-attention-on-non-gpu-accelerators--missing-in-cpu--hexagon-llamacpp-lens"></a>
### 5. Flash attention on non-GPU accelerators — missing in CPU & Hexagon (llama.cpp lens) [#](#5-flash-attention-on-non-gpu-accelerators--missing-in-cpu--hexagon-llamacpp-lens)
- Substitution: use a vendor runtime's flash attention (oneDNN, cuDNN equivalent) or fall back to tiled softmax+matmul; for CPU substitute with the existing AMX path (`cpu_attn_amx.hpp`) — this is more an "extend" than a gap.- AI: adapt FA2/FA3 kernels to another backend's ISA, or write new flash attention for WebGPU using subgroup operations.
<a id="6-linear-attention-gdn--ssm--wkv--gla--missing-in-cpu--zdnn-llamacpp-lens"></a>
### 6. Linear attention (GDN / SSM / WKV / GLA) — missing in CPU & zDNN (llama.cpp lens) [#](#6-linear-attention-gdn--ssm--wkv--gla--missing-in-cpu--zdnn-llamacpp-lens)
- Substitution: use a vendor runtime or fall back to the generic path; llama.cpp has GDN only for CUDA/Vulkan/OpenCL/Metal/SYCL/WebGPU — substitute with the generic path elsewhere.- AI: adapt ggml's `gated_delta_net.cu` to another backend, or write new SSM kernels for WebGPU using subgroup operations.
<a id="7-softmax--norm--rope-on-zdnn-specifically"></a>
### 7. Softmax / norm / rope on zDNN specifically [#](#7-softmax--norm--rope-on-zdnn-specifically)
- Substitution: use the generic CPU vec path (zDNN is a z-arch backend) or vendor runtime.- AI: adapt CUDA/Vulkan softmax to zDNN's instruction set — an LLM can translate these given the reference + spec.
<a id="notes-on-gap-severity"></a>
## Notes on gap severity [#](#notes-on-gap-severity)
- **High impact**: collectives and optimizer step — they gate distributed inference and training, so their absence forces CPU fallback for those ops.- **Medium impact**: MoE/grouped GEMM and quantized matvec — common in LLM serving; missing them means slower or unsupported paths on the affected backends.- **Lower impact**: softmax/norm/rope on zDNN, pool/im2col on OpenCL/Ethos-U — these are elementwise/reduction ops that can be substituted cheaply with a generic loop.
<a id="how-to-verify-a-gap-is-real-not-just-missing-in-llamacpp"></a>
## How to verify a gap is real (not just missing in llama.cpp) [#](#how-to-verify-a-gap-is-real-not-just-missing-in-llamacpp)
The Master comparison table above covers all repos; section A below covers only llama.cpp's per-backend op coverage. A cell marked `—` in the master table means no dedicated kernel was found in any cloned repo for that family/backend — a genuine gap. A `—` in section A alone may mean "not implemented in llama.cpp specifically" while another repo (e.g. vLLM) still ships it.
<div class="takeaways"><strong>Takeaways — Kernel catalog</strong>- Coverage is uneven: most families have a representative kernel on CUDA first, with non-CUDA backends trailing.- A missing cell means no DB-labelled kernel was found in the cloned trees, not that support is impossible.- Use the catalog to find porting starting points, then verify against the source repos.</div></div></section>
<section class="panel" id="collectives"><div class="doc"><h1 id="collectives-in-ai-systems--analysis">Collectives in AI Systems — Analysis <a class=perma href="#collectives-in-ai-systems--analysis" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
Collectives are the data-movement primitives that let many devices behave like one model. This document is the communication companion to [`docs/kernels.html`](docs/kernels.html): it explains the common collectives, where training and inference use them, how mixture-of-experts (MoE) changes the pattern, what DeepSeek and DeepEP contribute, which frameworks consume which provider, and how the picture changes on non-CUDA hardware. Evidence is drawn from the 26 repositories in this survey, with commit hashes from `findings.db`.

**AI-generated — may have errors.** Verify topology, version and performance claims against the cited source trees and primary vendor documentation before relying on them.
