# Attention — MLA (multi-head latent attention) [#](#attention--mla-multi-head-latent-attention)
MLA (compressed latent KV, query/key transforms, absorbed vs non-absorbed forms) is source-present as: vLLM CUTLASS SM100 MLA (`sm100_cutlass_mla_kernel.cu`), vLLM MLA cache concat kernels (`cache_kernels.cu` L492+), vLLM fused DSV4 QK-norm+RoPE+KV-insert (`fused_deepseek_v4_qnorm_rope_kv_insert_kernel.cu`), SGLang Triton sparse-MLA (§DEC-2) + `flash_mla_sm120_triton.py`, flash-attention FA4 MLA CuTe-DSL variants (§ATT-3), and the DeepGEMM/DeepEP ecosystem wrappers. The absorbed vs non-absorbed distinction is a runtime/model-level choice; the kernels below are the source-present MLA compute.

<a id="mla-1-vllm-cutlass-sm100-mla-decode-kernel"></a>
## MLA-1. vLLM CUTLASS SM100 MLA decode kernel [#](#mla-1-vllm-cutlass-sm100-mla-decode-kernel)
**Provenance:** vllm @ `81132543` · `csrc/attention/mla/sm100_cutlass_mla_kernel.cu` L1–L80 (host launch; `abridged`) · symbols: `sm100_cutlass_mla_decode` (L36, L225), `runMla` (L191) · license Apache-2.0 · language CUDA C++ (CUTLASS) · backend CUDA (sm100) · status verified-source; device kernel in `cutlass_sm100_mla/` (not excerpted — `not-checked`).

The host-side launcher for CUTLASS-based MLA decode on Blackwell: it validates input dtypes (`STD_TORCH_CHECK(false, "Unsupported input data type of MLA")` at L256) and dispatches to the CUTLASS MLA collective. The actual decode kernel lives in `csrc/attention/mla/cutlass_sm100_mla/` (CUTLASS collective mainloop; `not-checked`). The MLA latent-space GEMM (compressed KV) is the kernel-family evidence; the absorbed/non-absorbed form choice is model-side.

<code><span class="tok-com">/*
Copyright (c) 2025, NVIDIA CORPORATION.  All rights reserved.
Copyright 2025 SGLang Team. All Rights Reserved.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    [http://www.apache.org/licenses/LICENSE-2.0](http://www.apache.org/licenses/LICENSE-2.0)

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
==============================================================================*/</span>
<span class="tok-com">/*
 * Taken from SGLANG PR [https://github.com/sgl-project/sglang/pull/6929](https://github.com/sgl-project/sglang/pull/6929)
 * by Alcanderian JieXin Liang
 */</span>
<span class="tok-pre">#include</span> <span class="tok-str">"torch_utils.h"</span>

<span class="tok-pre">#include</span> <span class="tok-op"><</span>torch<span class="tok-op">/</span>csrc<span class="tok-op">/</span>stable<span class="tok-op">/</span>library.h<span class="tok-op">></span>

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** MLA: latent compressed KV; decode; CUTLASS sm100 collective; dtype-gated.

**Annotations:**

- Dtype validation + dispatch is the source-present evidence; device collective not excerpted.- Sibling: `cutlass_sm100_mla/` directory (CUTLASS MLA collective).- Not checked: device kernel, absorbed-form GEMM.
<a id="mla-2-vllm-fused-dsv4-qk-norm--rope--kv-insert"></a>
## MLA-2. vLLM fused DSV4 QK-norm + RoPE + KV-insert [#](#mla-2-vllm-fused-dsv4-qk-norm--rope--kv-insert)
**Provenance:** vllm @ `81132543` · `csrc/fused_deepseek_v4_qnorm_rope_kv_insert_kernel.cu` L480–L560 (`abridged`) · symbols: `fusedDeepseekV4QNormRopeKVRopeQuantInsertKernel` (L480), `...ReducedGrid` (L571), `fusedDeepseekV4FullCacheKernel` (L805) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

A heavily source-fused kernel: QK-norm + RoPE + KV quantization + cache insertion in one launch (the filename lists the fusion; the kernel body confirms it). Three variants (standard, reduced-grid, full-cache) show shape-adaptive fusion. The sibling `fused_minimax_m3_qknorm_rope_kv_insert_kernel.cu` and `fused_muse_spark_qknorm_rope_kv_insert_*.cu` apply the same pattern to other model families — fusion is a recurring source pattern here, not a name.

<code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">fusedDeepseekV4QNormRopeKVRopeQuantInsertKernel</span>(
    scalar_t_in <span class="tok-kw">const</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> q_in,      <span class="tok-com">// [N, num_heads_q,      512]</span>
    scalar_t_in<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> q_out,           <span class="tok-com">// [N, kNumHeadsQPadded, 512]</span>
    scalar_t_in <span class="tok-kw">const</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> kv_in,     <span class="tok-com">// [N, 512] bf16</span>
    <span class="tok-type">uint8_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> k_cache,             <span class="tok-com">// [num_blocks, block_stride]</span>
    <span class="tok-type">int64_t</span> <span class="tok-kw">const</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> slot_mapping,  <span class="tok-com">// [num_tokens_insert] i64</span>
    <span class="tok-type">int64_t</span> <span class="tok-kw">const</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> position_ids,  <span class="tok-com">// [N] i64</span>
    <span class="tok-type">float</span> <span class="tok-kw">const</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> cos_sin_cache,   <span class="tok-com">// [max_pos, 64] fp32</span>
    <span class="tok-type">float</span> <span class="tok-kw">const</span> eps,
    <span class="tok-type">int</span> <span class="tok-kw">const</span> num_tokens_full,    <span class="tok-com">// = q.size(0) = kv.size(0)</span>
    <span class="tok-type">int</span> <span class="tok-kw">const</span> num_tokens_insert,  <span class="tok-com">// = slot_mapping.size(0), ≤ num_tokens_full</span>
    <span class="tok-type">int</span> <span class="tok-kw">const</span> num_heads_q,        <span class="tok-com">// live Q heads (input layout)</span>
    <span class="tok-type">int</span> <span class="tok-kw">const</span> cache_block_size,   <span class="tok-com">// tokens per paged-cache block</span>
    <span class="tok-type">int</span> <span class="tok-kw">const</span> kv_block_stride,    <span class="tok-com">// bytes per paged-cache block</span>
    <span class="tok-kw">bool</span> <span class="tok-kw">const</span> kv_mxfp8,          <span class="tok-com">// V4.1 all-dims MXFP8 record</span>
    <span class="tok-kw">bool</span> <span class="tok-kw">const</span> apply_q_rope) {    <span class="tok-com">// rotate Q too, not just KV</span>
<span class="tok-pre">#if</span> (<span class="tok-op">!</span><span class="tok-fn">defined</span>(__CUDA_ARCH__) <span class="tok-op">||</span> __CUDA_ARCH__ <span class="tok-op"><</span> <span class="tok-num">800</span>) <span class="tok-op">&&</span> <span class="tok-op">!</span><span class="tok-fn">defined</span>(USE_ROCM)
  <span class="tok-com">// BF16 _typeConvert specialization is unavailable on pre-Ampere.  The</span>
  <span class="tok-com">// DeepseekV4 kernel only runs with bf16 inputs in practice, so compile a</span>
  <span class="tok-com">// no-op stub for sm_70/sm_75 to keep multi-arch builds happy.</span>
  <span class="tok-kw">if</span> <span class="tok-kw">constexpr</span> (std<span class="tok-op">::</span>is_same_v<span class="tok-op"><</span>scalar_t_in, c10<span class="tok-op">::</span><span class="tok-type">BFloat16</span><span class="tok-op">></span>) {
    <span class="tok-kw">return</span>;
  } <span class="tok-kw">else</span> {
<span class="tok-pre">#endif</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** QK-norm + RoPE + KV quant + insert fused; see §FUSE-3.

**Annotations:**

- Three kernel variants in one file = fusion with shape-adaptive grids.- Fusion verified by body (norm + rope + quant + insert), not name.- Unfused equivalent: separate QK-norm + RoPE (pos_encoding_kernels.cu) + cache insert (cache_kernels.cu).- Not checked: launch config.
<a id="mla-3-sglang-triton-flash-mla-sm120--sparse-mla-decode"></a>
## MLA-3. SGLang Triton flash-MLA (sm120) + sparse-MLA decode [#](#mla-3-sglang-triton-flash-mla-sm120--sparse-mla-decode)
**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/flash_mla_sm120_triton.py`, `dsa/triton_sparse_mla_decode.py` (inventory; prefill excerpted as §DEC-2) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source (files exist); bodies `not-checked` beyond §DEC-2.

SGLang's Triton MLA path: `flash_mla_sm120_triton.py` (sm120/Blackwell consumer), the DSA sparse-MLA family (§DEC-2), and `cutedsl_mla_backend.py`/`cutedsl_gdn.py` (CuTe-DSL backends). The `aiter_triton_mla.py` (srt/layers) is a backend resolver, not a kernel. Recorded as inventory; §DEC-2 carries the excerpt.

*No code block — see notes.*

**Family fields:** MLA: Triton + CuTe-DSL variants; sparse selection; see §DEC-2.

**Annotations:**

- Inventory is the evidence; §DEC-2 excerpt covers the Triton sparse-MLA kernels.- Not checked: sm120 Triton MLA body, CuTe-DSL MLA backend.
<a id="mla-4-flashattention-4-mla-cute-dsl-variants-sm100"></a>
## MLA-4. FlashAttention-4 MLA CuTe-DSL variants (sm100) [#](#mla-4-flashattention-4-mla-cute-dsl-variants-sm100)
**Provenance:** flash-attention @ `373c36b3` · `flash_attn/cute/flash_fwd_mla_sm100.py`, `flash_fwd_mla_1cta_sm100.py`, `flash_fwd_mla_1cta_kb64_sm100.py`, `flash_bwd_mla_dk_sm100.py`, `flash_bwd_mla_dq_dqv_sm100.py` (inventory; not excerpted — `not-checked`) · license BSD-3-Clause · language Python (CuTe DSL) · backend CUDA (sm100) · status verified-source (files exist); bodies not excerpted.

FA4 ships MLA forward and backward as CuTe-DSL kernels for Blackwell, including 1-CTA and KB64 variants (the `1cta` naming refers to CTA group size in the tcgen05 multicast). The `benchmark_mla_decode.py` at the package root is the benchmark harness. Recorded as inventory evidence for MLA on the CuTe-DSL path; mechanism matches §ATT-3/§GEMM-1.

*No code block — see notes.*

**Family fields:** MLA forward+backward, sm100, CuTe-DSL; CTA-group variants.

**Annotations:**

- File inventory (`flash_fwd_mla_*`, `flash_bwd_mla_*`) is the evidence.- Not checked: DSL bodies.
