# Attention — paged / KV-cache [#](#attention--paged--kv-cache)
Paged attention (block tables, KV append/insert, cache layout) is source-present as: vLLM `cache_kernels.cu` (`reshape_and_cache_kernel` + MLA concat variants + FP8 convert/gather), vLLM `cache_kernels_fused.cu` (fused MLA+RoPE+cache), JAX/Pallas `paged_attention_kernel.py` + `ragged_paged_attention/`, llama.cpp `get_rows`/`set_rows` (KV gather/scatter, §EMB), SGLang Triton KV ops (`not-checked`), and the block-table machinery in each runtime.

<a id="paged-1-vllm-reshape_and_cache_kernel-paged-kv-append"></a>
## PAGED-1. vLLM `reshape_and_cache_kernel` (paged KV append) [#](#paged-1-vllm-reshape_and_cache_kernel-paged-kv-append)
**Provenance:** vllm @ `81132543` · `csrc/cache_kernels.cu` L266–L335 (`abridged`) · symbol: `reshape_and_cache_kernel` · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

The canonical paged-KV append: for each token, compute the (block, offset) from `slot_mapping`, then scatter K/V into the paged cache layout `[num_blocks, num_heads, head_size/x, block_size, x]` (K) and `[num_blocks, num_heads, head_size, block_size]` (V). The comment block in the signature documents the cache shapes in source. Sibling kernels in the same file: `reshape_and_cache_flash_kernel` (L336), `reshape_and_cache_flash_kernel_asym` (L428), `concat_and_cache_mla_kernel` (L492, §MLA), `convert_fp8_kernel` (L1263, §QUANT), `gather_and_maybe_dequant_cache_page` (L1392), `cp_gather_*` (L1600+).

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">reshape_and_cache_kernel</span>(
    <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> key,    <span class="tok-com">// [num_tokens, num_heads, head_size]</span>
    <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> value,  <span class="tok-com">// [num_tokens, num_heads, head_size]</span>
    cache_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> key_cache,     <span class="tok-com">// [num_blocks, num_heads, head_size/x,</span>
                                         <span class="tok-com">// block_size, x]</span>
    cache_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> value_cache,   <span class="tok-com">// [num_blocks, num_heads, head_size,</span>
                                         <span class="tok-com">// block_size]</span>
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> slot_mapping,  <span class="tok-com">// [num_tokens]</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> key_stride, <span class="tok-kw">const</span> <span class="tok-type">int</span> value_stride, <span class="tok-kw">const</span> <span class="tok-type">int</span> num_heads,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> head_size, <span class="tok-kw">const</span> <span class="tok-type">int</span> block_size, <span class="tok-kw">const</span> <span class="tok-type">int</span> x,
    <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> k_scale, <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> v_scale, <span class="tok-kw">const</span> <span class="tok-kw">bool</span> interleaved_v) {
  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> token_idx <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> slot_idx <span class="tok-op">=</span> slot_mapping[token_idx];
  <span class="tok-kw">if</span> (slot_idx <span class="tok-op"><</span> <span class="tok-num">0</span>) {
    <span class="tok-kw">return</span>;
  }

  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> block_idx <span class="tok-op">=</span> slot_idx <span class="tok-op">/</span> block_size;
  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> block_offset <span class="tok-op">=</span> slot_idx <span class="tok-op">%</span> block_size;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> h_block_count <span class="tok-op">=</span> head_size <span class="tok-op">/</span> x;  <span class="tok-com">// head_size//x</span>

  <span class="tok-kw">const</span> <span class="tok-type">int</span> h_block_idx <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;
  <span class="tok-kw">if</span> (h_block_idx <span class="tok-op">>=</span> num_heads <span class="tok-op">*</span> h_block_count) {
    <span class="tok-kw">return</span>;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** KV cache: paged (block_size × x packing); append: scatter via slot_mapping; layout: [blocks, heads, head_size/x, block_size, x]; dispatch: slot_mapping.

**Annotations:**

- `slot_mapping` maps token → cache slot; block table indirection is host-side.- Cache layout documented in the signature comment (source-present).- Asym K/V variant (L428) supports differing K/V cache dtypes.- Not checked: block-table construction (runtime).
<a id="paged-2-vllm-fused-mlaropecache-cache_kernels_fusedcu"></a>
## PAGED-2. vLLM fused MLA+RoPE+cache (`cache_kernels_fused.cu`) [#](#paged-2-vllm-fused-mlaropecache-cache_kernels_fusedcu)
**Provenance:** vllm @ `81132543` · `csrc/cache_kernels_fused.cu` L24–L110 (`abridged`) · symbol: `concat_and_cache_mla_rope_fused_kernel` · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

A source-fused kernel: MLA key concatenation + RoPE + cache insertion in one launch (see §FUSE for the fusion analysis). The filename itself is not the evidence — the kernel body is: it applies rotary embedding to the MLA key part and writes the concat result into the cache. The non-fused chain (separate RoPE kernel + separate cache kernel) is the equivalent unfused baseline.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">concat_and_cache_mla_rope_fused_kernel</span>(
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> positions,  <span class="tok-com">// [num_tokens]</span>
    qk_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> q_pe,        <span class="tok-com">// [num_tokens, num_q_heads, rot_dim]</span>
    qk_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> k_pe,        <span class="tok-com">// [num_tokens, rot_dim]</span>
    <span class="tok-kw">const</span> qk_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> kv_c,  <span class="tok-com">// [num_tokens, kv_lora_rank]</span>
    <span class="tok-kw">const</span> cos_sin_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> rope_cos_sin_cache,  <span class="tok-com">// [max_position, 2,</span>
                                                       <span class="tok-com">// rot_dim // 2]</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> rot_dim, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> q_pe_stride_token,
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> q_pe_stride_head, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> k_pe_stride,
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> kv_c_stride, <span class="tok-kw">const</span> <span class="tok-type">int</span> num_q_heads,
    cache_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> kv_cache,  <span class="tok-com">// [num_blocks, block_size, (kv_lora_rank +</span>
                                     <span class="tok-com">// rot_dim)]</span>
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> slot_mapping,  <span class="tok-com">// [num_tokens]</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> block_stride, <span class="tok-kw">const</span> <span class="tok-type">int</span> entry_stride, <span class="tok-kw">const</span> <span class="tok-type">int</span> kv_lora_rank,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> block_size, <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> kv_cache_quant_scale) {
  <span class="tok-com">// Each thread block is responsible for one token.</span>
  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> token_idx <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> slot_idx <span class="tok-op">=</span> slot_mapping[token_idx];
  <span class="tok-com">// NOTE: slot_idx can be -1 if the token is padded</span>
  <span class="tok-kw">if</span> (slot_idx <span class="tok-op"><</span> <span class="tok-num">0</span>) {
    <span class="tok-kw">return</span>;
  }
  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> pos <span class="tok-op">=</span> positions[token_idx];

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** MLA cache + RoPE + append fused; see §FUSE-3 for traffic/launch analysis.

**Annotations:**

- Fusion verified by kernel body (RoPE math + cache write in one kernel), not by name.- Unfused equivalent: `rotary_embedding_kernel` (pos_encoding_kernels.cu) + `concat_and_cache_mla_kernel` (cache_kernels.cu L492).- Not checked: launch configuration (host-side).
<a id="paged-3-jax-pallas-tpu-paged-flash-attention"></a>
## PAGED-3. JAX Pallas TPU paged flash attention [#](#paged-3-jax-pallas-tpu-paged-flash-attention)
**Provenance:** jax @ `64c594ab` · `jax/experimental/pallas/ops/tpu/paged_attention/paged_attention_kernel.py` L119–L200 (`abridged`) · symbol: `paged_flash_attention_kernel` · license Apache-2.0 · language Python (Pallas) · backend TPU · status verified-source, abridged.

TPU paged attention: block-table indirection (`compute_block_indices`, `advance_b`, `advance_to_next_non_zero_length` in the excerpt) walks page tables per batch element, with optional dequantization (`_maybe_dequantize`, L90) for quantized KV caches. The `ragged_paged_attention/` sibling adds ragged batching. This is the TPU paged-attention evidence.

<code><span class="tok-kw">def</span> <span class="tok-fn">paged_flash_attention_kernel</span><span class="tok-op">(</span>
    lengths_ref<span class="tok-op">,</span>
    page_indices_ref<span class="tok-op">,</span>
    buffer_index_ref<span class="tok-op">,</span>
    init_flag_ref<span class="tok-op">,</span>
    q_ref<span class="tok-op">,</span>
    k_pages_hbm_ref<span class="tok-op">,</span>
    k_scales_pages_hbm_ref<span class="tok-op">,</span>
    v_pages_hbm_ref<span class="tok-op">,</span>
    v_scales_pages_hbm_ref<span class="tok-op">,</span>
    o_ref<span class="tok-op">,</span>
    m_ref<span class="tok-op">,</span>
    l_ref<span class="tok-op">,</span>
    k_vmem_buffer<span class="tok-op">,</span>
    k_scales_vmem_buffer<span class="tok-op">,</span>
    v_vmem_buffer<span class="tok-op">,</span>
    v_scales_vmem_buffer<span class="tok-op">,</span>
    k_sems<span class="tok-op">,</span>
    v_sems<span class="tok-op">,</span>
    <span class="tok-op">*,</span>
    batch_size<span class="tok-op">:</span> <span class="tok-bi">int</span><span class="tok-op">,</span>
    pages_per_compute_block<span class="tok-op">:</span> <span class="tok-bi">int</span><span class="tok-op">,</span>
    pages_per_sequence<span class="tok-op">:</span> <span class="tok-bi">int</span><span class="tok-op">,</span>
    mask_value<span class="tok-op">:</span> <span class="tok-bi">float</span><span class="tok-op">,</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** KV cache: paged (block table); dequant: optional; ragged: sibling kernel; TPU MXU accumulation.

**Annotations:**

- Block-table walk functions (`compute_block_indices`, `advance_*`) are the paged indirection.- Dequantization hook for quantized KV (`_maybe_dequantize`).- Not checked: ragged variant, quantization utils.
<a id="paged-4-llamacpp-kv-gatherscatter-get_rowscu--set-rowscu--see-emb"></a>
## PAGED-4. llama.cpp KV gather/scatter (`get_rows.cu` / `set-rows.cu`) — see §EMB [#](#paged-4-llamacpp-kv-gatherscatter-get_rowscu--set-rowscu--see-emb)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/getrows.cu` L6–L43 + `set-rows.cu` L8–L70 (excerpted as §EMB-1/EMB-2) · status verified-source.

Cross-reference: the KV-cache gather/scatter primitives (`get_rows`/`set_rows`) are excerpted under the embedding family (§EMB-1, §EMB-2); the Vulkan `get_rows_back.comp` (§LT-12) is the backward/scatter variant. Paged-attention block tables in llama.cpp are runtime-side (ggml backend), not a separate kernel.

*No code block — see notes.*

**Family fields:** See §EMB.

**Annotations:**

- See §EMB-1, §EMB-2, §LT-12.
