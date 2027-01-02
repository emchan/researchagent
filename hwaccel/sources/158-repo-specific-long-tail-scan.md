# Repo-specific long-tail scan [#](#repo-specific-long-tail-scan)
Per README step 13, the following long-tail names are checked against source. Status per name (source-present / alias / duplicate / abridged / unverified / not-checked / no-snippet-found):

<div class="tablewrap">
| Long-tail name | Status | Source location(s) |
|---|---|---|
| fwht | source-present | llama-cpp ggml-cuda/fwht.cu (Fast Walsh-Hadamard transform, §LT-1); Vulkan fwht.comp, OpenCL fwht.cl |
| snake | source-present | llama-cpp ggml-cuda/snake.cu (§LT-2); Vulkan snake.comp |
| softcap | source-present | llama-cpp ggml-cuda/softcap.cu (§LT-3); also an attention template param (Is_softcap, ATT-1) |
| solve_tri | source-present | llama-cpp ggml-cuda/solve_tri.cu (§LT-4); Metal solve_tri.metal, tri.metal; Vulkan solve_tri.comp; OpenCL solve_tri.cl |
| out-prod | source-present | llama-cpp ggml-cuda/out-prod.cu (§LT-5); Vulkan out_prod.comp |
| roll | source-present | llama-cpp ggml-cuda/roll.cu (§EW-2); Vulkan roll.comp |
| pad | source-present | llama-cpp ggml-cuda/pad.cu, pad_reflect_1d.cu; WebGPU pad.wgsl |
| upscale | source-present | llama-cpp ggml-cuda/upscale.cu; Metal upscale.metal; WebGPU upscale.wgsl; Vulkan upscale.comp; OpenCL upscale.cl |
| fill | source-present | llama-cpp ggml-cuda/fill.cu; WebGPU memset.wgsl; Vulkan fill.comp; OpenCL fill.cl |
| clamp | source-present | llama-cpp ggml-cuda/clamp.cu (§EW-2); OpenCL clamp.cl |
| lightning-indexer | source-present | llama-cpp ggml-cuda/lightning-indexer.cu (§SPARSE-4); Vulkan lightning_indexer.comp |
| moe-weighted-reduction | source-present | llama-cpp ggml-cuda/moe-weighted-reduction.cu (§LT-6) |
| count_experts | source-present | llama-cpp Vulkan count_experts.comp (§MOE); OpenCL count_equal.cl family |
| mul_mat_stream_k_fixup | source-present | llama.cpp Vulkan mul_mat_stream_k_fixup.comp (§GEMM-13); CUDA mmq.cuh stream-K fixup (GEMM-3) |
| dsv4-hc | source-present | llama-cpp ggml-cuda/dsv4-hc.cu (§LIN-11); Vulkan dsv4_hc_*.comp; OpenCL dsv4_hc.cl |
| gla | source-present | llama-cpp ggml-cuda/gla.cu (§LIN-2); SYCL gla.cpp; Vulkan gla.comp |
| hisparse | no-snippet-found | not found as a file/symbol in the clones under this name; sparse attention covered by §SPARSE (lightning-indexer, fattn-sparse, minimax_sparse) — hisparse may be an alias or upstream-only name; unverified |
| batch-copy | source-present | llama-cpp ggml-cuda/batch-copy.cu (§LT-7) |
| get_rows_back | source-present | llama-cpp Vulkan get_rows_back.comp (§EMB-5) |
| set_rows | source-present | llama-cpp ggml-cuda/set-rows.cu (§EMB-2); WebGPU/OpenCL/Vulkan twins |
| add-id / add_id | source-present | llama-cpp ggml-cuda/add-id.cu, SYCL/OpenCL/Vulkan twins (§ROPE-10) |
| tsembd | source-present | llama-cpp ggml-cuda/tsembd.cu (§EMB-3); WebGPU timestep_embedding.wgsl |
| flash_attn | source-present | flash-attention repo (§ATT-1..3); llama.cpp fattn family (§ATT-4..6); many backends |
| paged_attention | source-present | JAX/Pallas paged_attention/ (§PAGED-3); vLLM cache kernels (§PAGED-1); kernels.md records paged_attention under TPU |
| scan / associative_scan | source-present | llama.cpp cumsum/ssm-scan (§EW-2, §LIN-3); Triton associative scan (Triton language feature; no-snippet-found for a dedicated kernel file in triton_kernels) |
| topk | source-present | §TOPK family (many backends) |
| quantize / dequant | source-present | §QUANT family; §QMM |
| cpy / contig_copy / copy | source-present | llama.cpp cpy.cu/cpy.cpp/cpy.comp/cpy.cl; Vulkan contig_copy.comp (§QUANT-6) |
| convert / cvt | source-present | llama.cpp convert.cu/convert.cpp/cvt.cl (§QUANT-4/6) |
| repack | source-present | llama-cpp ggml-cpu/repack.cpp (CPU weight repacking; not-checked for body) |
| cast | source-present | dtype conversion kernels (§QUANT); PyTorch cast ops (vendor/ATen) |
| transpose / roll / pad | source-present | §EW-2 (roll/pad); transpose via layout/stride (no dedicated kernel in llama.cpp; ATen/vendor) |
| fusion | source-present | llama-cpp ggml-cuda/fusion.cu (§FUSE-1); sycl-tla xe_visitor.hpp (§FUSE-6); vLLM fused kernels (§FUSE) |
| glu / geglu / reglu / gglu / swiglu | source-present | §ACT family (llama.cpp unary.cu, vLLM activation, Triton swiglu); WebGPU glu.wgsl |
| fused_sigmoid_gate_mul | source-present | vLLM vllm/kernels/triton/fused_sigmoid_gate_mul.py (§ACT-4) |
| fused_pre_fc_norms | source-present | vLLM vllm/kernels/triton/fused_pre_fc_norms.py (§NORM-5) |
| rms_norm / norm / RMS_NORM_MUL / RMS_NORM_MUL_ROPE | source-present / partial | §NORM family; RMS_NORM_MUL/RMS_NORM_MUL_ROPE as ggml op names — no-snippet-found for those exact op-name strings in the clones (the WebGPU rms_norm_mul.wgsl implements the fused norm+mul; op-name mapping unverified) |
| argmax / argsort / topk / top-k / top-k-mask / grouped_topk / topk-moe / topk_radix | source-present | §TOPK family |
| gated_delta_net / gated-delta-net-mma | source-present | §LIN-1 |
| ssm / ssm-conv / ssm-scan / mamba | source-present | §LIN-3, §LIN-7 |
| wkv | source-present | §LIN-2 |
| dsv4-hc | source-present | §LIN-11 |
| DRM_ACCEL / DRM_IOCTL_ACCEL | source-present (driver) | linux drivers/accel/drm_accel.c (§DRIVER-1); canonical driver details in drivers.md |
</div>
**Note on `hisparse`:** searched the clones for `hisparse` as a file/symbol; no match found under that exact name. The sparse-attention functionality it likely refers to is source-present under other names (§SPARSE: lightning-indexer, fattn-sparse, flash_attn_sparse_compact, minimax_sparse_ops). Recorded as `no-snippet-found` for the literal name, `unverified` for the alias hypothesis — not invented.

<a id="lt-1-llamacpp-cuda-fwht-fwhtcu"></a>
## LT-1. llama.cpp CUDA FWHT (`fwht.cu`) [#](#lt-1-llamacpp-cuda-fwht-fwhtcu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/fwht.cu` L10–L69 (`fwht_cuda`, abridged) + L70 (`fwht_cuda_block`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Fast Walsh-Hadamard transform (used in some attention/linear-attention paths). Two variants (global + block). The README long-tail name `fwht` maps here; Vulkan/OpenCL twins exist.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">fwht_cuda</span>(<span class="tok-kw">const</span> T <span class="tok-op">*</span> src, <span class="tok-type">float</span> <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> n_rows, <span class="tok-kw">const</span> <span class="tok-type">float</span> scale) {
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> warp_size <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_get_physical_warp_size</span>();

    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> r <span class="tok-op">=</span> (<span class="tok-type">int64_t</span>) <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> <span class="tok-kw">blockDim</span>.y <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.y;

    <span class="tok-kw">if</span> (r <span class="tok-op">>=</span> n_rows) {
        <span class="tok-kw">return</span>;
    }

    src <span class="tok-op">+=</span> r <span class="tok-op">*</span> N;
    dst <span class="tok-op">+=</span> r <span class="tok-op">*</span> N;

    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> el_w <span class="tok-op">=</span> N <span class="tok-op">/</span> warp_size;
    <span class="tok-type">float</span>     reg[el_w];
    <span class="tok-kw">const</span> <span class="tok-type">int</span> lane <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;

    <span class="tok-fn">ggml_cuda_pdl_sync</span>();
<span class="tok-pre">#pragma</span> unroll
    <span class="tok-kw">for</span> (<span class="tok-type">int</span> i <span class="tok-op">=</span> <span class="tok-num">0</span>; i <span class="tok-op"><</span> el_w; <span class="tok-op">++</span>i) {
        reg[i] <span class="tok-op">=</span> ggml_cuda_cast<span class="tok-op"><</span><span class="tok-type">float</span><span class="tok-op">></span>(src[i <span class="tok-op">*</span> warp_size <span class="tok-op">+</span> lane]) <span class="tok-op">*</span> scale;
    }

<span class="tok-pre">#pragma</span> unroll
    <span class="tok-kw">for</span> (<span class="tok-type">int</span> h <span class="tok-op">=</span> <span class="tok-num">1</span>; h <span class="tok-op"><</span> warp_size; h <span class="tok-op">*=</span> <span class="tok-num">2</span>) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** FWHT: Hadamard transform; CUDA/Vulkan/OpenCL.

**Annotations:**

- FWHT: Hadamard transform; two variants.- Not checked: block variant.
<a id="lt-2-llamacpp-cuda-snake-activation-snakecu"></a>
## LT-2. llama.cpp CUDA snake activation (`snake.cu`) [#](#lt-2-llamacpp-cuda-snake-activation-snakecu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/snake.cu` L9–L72 (`snake_kernel`, full) · license MIT · language CUDA C++ · backend CUDA · status verified-source.

The `snake` activation (periodic + silu-style, used in some diffusion/audio models): `snake_kernel` computes the snake function elementwise. The README long-tail name `snake` maps here; Vulkan `snake.comp` is the twin.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">snake_kernel</span>(
        <span class="tok-kw">const</span> T     <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> x,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> a,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> inv_b,
        T           <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> dst,
        <span class="tok-kw">const</span> <span class="tok-type">int</span>    total,
        <span class="tok-kw">const</span> <span class="tok-type">uint3</span>  T_len_fastdiv) {
    <span class="tok-kw">const</span> <span class="tok-type">int</span> idx <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> <span class="tok-kw">blockDim</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">if</span> (idx <span class="tok-op">>=</span> total) <span class="tok-kw">return</span>;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> c <span class="tok-op">=</span> (<span class="tok-type">int</span>) <span class="tok-fn">fastdiv</span>((<span class="tok-type">uint32_t</span>) idx, T_len_fastdiv);

    <span class="tok-kw">const</span> <span class="tok-type">float</span> xi <span class="tok-op">=</span> ggml_cuda_cast<span class="tok-op"><</span><span class="tok-type">float</span><span class="tok-op">></span>(x[idx]);
    <span class="tok-kw">const</span> <span class="tok-type">float</span> s  <span class="tok-op">=</span> <span class="tok-fn">sinf</span>(a[c] <span class="tok-op">*</span> xi);
    dst[idx] <span class="tok-op">=</span> ggml_cuda_cast<span class="tok-op"><</span>T<span class="tok-op">></span>(xi <span class="tok-op">+</span> s <span class="tok-op">*</span> s <span class="tok-op">*</span> inv_b[c]);
}

<span class="tok-com">// Internal launcher with explicit x/a/inv_b/dst tensors.</span>
<span class="tok-com">// Shared by the public op (reads dst->src) and the fusion path (explicit args).</span>
<span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">launch_snake</span>(ggml_backend_cuda_context <span class="tok-op">&</span> ctx,
                         <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> x,
                         <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> a,
                         <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> inv_b,
                         ggml_tensor <span class="tok-op">*</span>       dst) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Activation: snake; elementwise.

**Annotations:**

- Snake activation elementwise.- Vulkan twin.
<a id="lt-3-llamacpp-cuda-softcap-softcapcu"></a>
## LT-3. llama.cpp CUDA softcap (`softcap.cu`) [#](#lt-3-llamacpp-cuda-softcap-softcapcu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/softcap.cu` L3–L37 (`softcap_f32`, full) · license MIT · language CUDA C++ · backend CUDA · status verified-source.

Logit softcapping (`softcap_f32`): `dst = softcap * tanh(x / softcap)` elementwise — the Gemma-style logit softcap. The README long-tail name `softcap` maps here; it also appears as the attention template param `Is_softcap` (ATT-1).

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">softcap_f32</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> x, <span class="tok-type">float</span> <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> <span class="tok-type">float</span> scale, <span class="tok-kw">const</span> <span class="tok-type">float</span> softcap, <span class="tok-kw">const</span> <span class="tok-type">int</span> k) {
    <span class="tok-fn">ggml_cuda_pdl_lc</span>();
    <span class="tok-kw">const</span> <span class="tok-type">int</span> i <span class="tok-op">=</span> <span class="tok-kw">blockDim</span>.x<span class="tok-op">*</span><span class="tok-kw">blockIdx</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;

    <span class="tok-kw">if</span> (i <span class="tok-op">>=</span> k) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-fn">ggml_cuda_pdl_sync</span>();
    dst[i] <span class="tok-op">=</span> <span class="tok-fn">tanhf</span>(scale <span class="tok-op">*</span> x[i]) <span class="tok-op">*</span> softcap;
}

<span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">softcap_f32_cuda</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> x, <span class="tok-type">float</span> <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> <span class="tok-type">float</span> scale, <span class="tok-kw">const</span> <span class="tok-type">float</span> softcap, <span class="tok-kw">const</span> <span class="tok-type">int</span> k, <span class="tok-type">cudaStream_t</span> stream) {
    <span class="tok-kw">const</span> <span class="tok-type">int</span> num_blocks <span class="tok-op">=</span> (k <span class="tok-op">+</span> CUDA_SOFTCAP_BLOCK_SIZE <span class="tok-op">-</span> <span class="tok-num">1</span>) <span class="tok-op">/</span> CUDA_SOFTCAP_BLOCK_SIZE;
    <span class="tok-kw">const</span> ggml_cuda_kernel_launch_params launch_params <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_kernel_launch_params</span>(num_blocks, CUDA_SOFTCAP_BLOCK_SIZE, <span class="tok-num">0</span>, stream);
    <span class="tok-fn">ggml_cuda_kernel_launch</span>(softcap_f32, launch_params, x, dst, scale, softcap, k);
}

<span class="tok-com">// fused GGML_OP_SCALE + GGML_UNARY_OP_TANH + GGML_OP_SCALE</span>
<span class="tok-type">void</span> <span class="tok-fn">ggml_cuda_op_softcap</span>(ggml_backend_cuda_context <span class="tok-op">&</span> ctx, ggml_tensor <span class="tok-op">*</span> dst, ggml_tensor <span class="tok-op">*</span> src) {
    <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> src0 <span class="tok-op">=</span> src<span class="tok-op">-></span>src[<span class="tok-num">0</span>];
    <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> src0_d <span class="tok-op">=</span> (<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>)src0<span class="tok-op">-></span>data;
    <span class="tok-type">float</span> <span class="tok-op">*</span> dst_d <span class="tok-op">=</span> (<span class="tok-type">float</span> <span class="tok-op">*</span>)dst<span class="tok-op">-></span>data;
    <span class="tok-type">cudaStream_t</span> stream <span class="tok-op">=</span> ctx.<span class="tok-fn">stream</span>();
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Activation: softcap; elementwise.

**Annotations:**

- Softcap: tanh-bounded scaling.- Also an attention template param (ATT-1).
<a id="lt-4-llamacpp-cuda-triangular-solve-solve_tricu"></a>
## LT-4. llama.cpp CUDA triangular solve (`solve_tri.cu`) [#](#lt-4-llamacpp-cuda-triangular-solve-solve_tricu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/solve_tri.cu` L90–L160 (`solve_tri_f32_fast`, abridged) + L8 (`get_batch_pointers`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Triangular solve (forward/back substitution) for batched small systems — used in some sampling/uncertainty paths. The README long-tail name `solve_tri` maps here; Metal `solve_tri.metal`/`tri.metal`, Vulkan `solve_tri.comp`, OpenCL `solve_tri.cl` are twins.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">solve_tri_f32_fast</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> A,
                                          <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> B,
                                          <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> X,
                                          <span class="tok-kw">const</span> <span class="tok-type">uint3</span>  ne02,
                                          <span class="tok-kw">const</span> <span class="tok-type">size_t</span> nb02,
                                          <span class="tok-kw">const</span> <span class="tok-type">size_t</span> nb03,
                                          <span class="tok-kw">const</span> <span class="tok-type">size_t</span> nb12,
                                          <span class="tok-kw">const</span> <span class="tok-type">size_t</span> nb13,
                                          <span class="tok-kw">const</span> <span class="tok-type">size_t</span> nb2,
                                          <span class="tok-kw">const</span> <span class="tok-type">size_t</span> nb3,
                                          <span class="tok-kw">const</span> <span class="tok-type">int</span>    n_arg,
                                          <span class="tok-kw">const</span> <span class="tok-type">int</span>    k_arg) {
    <span class="tok-kw">const</span> <span class="tok-type">int</span> n <span class="tok-op">=</span> n_template <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">?</span> n_arg <span class="tok-op">:</span> n_template;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> k <span class="tok-op">=</span> k_template <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">?</span> k_arg <span class="tok-op">:</span> k_template;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> batch_idx <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> lane      <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> col_idx   <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.y;

    <span class="tok-kw">if</span> (col_idx <span class="tok-op">>=</span> k) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-kw">const</span> <span class="tok-type">uint2</span>   i02_i03 <span class="tok-op">=</span> <span class="tok-fn">fast_div_modulo</span>(batch_idx, ne02);
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Linear algebra: triangular solve; batched.

**Annotations:**

- Triangular solve; batched.- Metal/Vulkan/OpenCL twins.
<a id="lt-5-llamacpp-cuda-out-product-out-prodcu"></a>
## LT-5. llama.cpp CUDA out-product (`out-prod.cu`) [#](#lt-5-llamacpp-cuda-out-product-out-prodcu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/out-prod.cu` L5–L60 (`k_compute_out_prod_ptrs`, abridged) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Outer-product kernel (computes out-product pointers/accumulation). The README long-tail name `out-prod` maps here; Vulkan `out_prod.comp` is the twin.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">k_compute_out_prod_ptrs</span>(
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> src0_d, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> src1_d, <span class="tok-type">float</span> <span class="tok-op">*</span> dst_d,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">**</span> ptrs_a, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">**</span> ptrs_b, <span class="tok-type">float</span> <span class="tok-op">**</span> ptrs_c,
        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne2, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne3,
        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> dps2, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> dps3,
        <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s02, <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s03,
        <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s12, <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s13,
        <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s2,  <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s3) {
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i2 <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x<span class="tok-op">*</span><span class="tok-kw">blockDim</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i3 <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y<span class="tok-op">*</span><span class="tok-kw">blockDim</span>.y <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.y;

    <span class="tok-kw">if</span> (i2 <span class="tok-op">>=</span> ne2 <span class="tok-op">||</span> i3 <span class="tok-op">>=</span> ne3) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> idx <span class="tok-op">=</span> i3<span class="tok-op">*</span>ne2 <span class="tok-op">+</span> i2;

    ptrs_a[idx] <span class="tok-op">=</span> src0_d <span class="tok-op">+</span> (i3<span class="tok-op">/</span>dps3)<span class="tok-op">*</span>s03 <span class="tok-op">+</span> (i2<span class="tok-op">/</span>dps2)<span class="tok-op">*</span>s02;
    ptrs_b[idx] <span class="tok-op">=</span> src1_d <span class="tok-op">+</span>  i3      <span class="tok-op">*</span>s13 <span class="tok-op">+</span>  i2      <span class="tok-op">*</span>s12;
    ptrs_c[idx] <span class="tok-op">=</span> dst_d  <span class="tok-op">+</span>  i3      <span class="tok-op">*</span>s3  <span class="tok-op">+</span>  i2      <span class="tok-op">*</span>s2;
}

<span class="tok-type">void</span> <span class="tok-fn">ggml_cuda_out_prod</span>(ggml_backend_cuda_context <span class="tok-op">&</span> ctx, ggml_tensor <span class="tok-op">*</span> dst) {
    <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> src0 <span class="tok-op">=</span> dst<span class="tok-op">-></span>src[<span class="tok-num">0</span>];
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Outer product: CUDA/Vulkan.

**Annotations:**

- Outer product.- Vulkan twin.
<a id="lt-6-llamacpp-cuda-moe-weighted-reduction-moe-weighted-reductioncu"></a>
## LT-6. llama.cpp CUDA MoE weighted reduction (`moe-weighted-reduction.cu`) [#](#lt-6-llamacpp-cuda-moe-weighted-reduction-moe-weighted-reductioncu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/moe-weighted-reduction.cu` L3–L65 (`moe_weighted_reduction_f32`, full) · license MIT · language CUDA C++ · backend CUDA · status verified-source.

MoE expert-combine weighted reduction: reduces expert outputs with routing weights. The README long-tail name `moe-weighted-reduction` maps here (full 65-line file shown).

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">moe_weighted_reduction_f32</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> experts,
                                                  <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> expert_scale,
                                                  <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> weights,
                                                  <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> dst,
                                                  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> n_embd,
                                                  <span class="tok-kw">const</span> <span class="tok-type">int</span>     n_expert_used) {
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> token <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> col   <span class="tok-op">=</span> (<span class="tok-type">int64_t</span>) <span class="tok-kw">blockIdx</span>.y <span class="tok-op">*</span> <span class="tok-kw">blockDim</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">if</span> (col <span class="tok-op">>=</span> n_embd) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-kw">const</span> <span class="tok-type">uint64_t</span> first_row   <span class="tok-op">=</span> (<span class="tok-type">uint64_t</span>) token <span class="tok-op">*</span> n_expert_used;
    <span class="tok-kw">const</span> <span class="tok-type">float</span>    first_scale <span class="tok-op">=</span> expert_scale <span class="tok-op">!=</span> <span class="tok-kw">nullptr</span> <span class="tok-op">?</span> expert_scale[first_row] <span class="tok-op">:</span> <span class="tok-num">1.0f</span>;
    <span class="tok-type">float</span>          sum         <span class="tok-op">=</span> (experts[first_row <span class="tok-op">*</span> n_embd <span class="tok-op">+</span> col] <span class="tok-op">*</span> first_scale) <span class="tok-op">*</span> weights[first_row];

    <span class="tok-kw">for</span> (<span class="tok-type">int</span> expert <span class="tok-op">=</span> <span class="tok-num">1</span>; expert <span class="tok-op"><</span> n_expert_used; <span class="tok-op">++</span>expert) {
        <span class="tok-kw">const</span> <span class="tok-type">uint64_t</span> row   <span class="tok-op">=</span> first_row <span class="tok-op">+</span> expert;
        <span class="tok-kw">const</span> <span class="tok-type">float</span>   scale <span class="tok-op">=</span> expert_scale <span class="tok-op">!=</span> <span class="tok-kw">nullptr</span> <span class="tok-op">?</span> expert_scale[row] <span class="tok-op">:</span> <span class="tok-num">1.0f</span>;
        sum <span class="tok-op">+=</span> (experts[row <span class="tok-op">*</span> n_embd <span class="tok-op">+</span> col] <span class="tok-op">*</span> scale) <span class="tok-op">*</span> weights[row];
    }
    dst[token <span class="tok-op">*</span> n_embd <span class="tok-op">+</span> col] <span class="tok-op">=</span> sum;
}

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** MoE combine: weighted reduction.

**Annotations:**

- Weighted reduction over experts.- Full file shown.
<a id="lt-7-llamacpp-cuda-batch-copy-batch-copycu"></a>
## LT-7. llama.cpp CUDA batch-copy (`batch-copy.cu`) [#](#lt-7-llamacpp-cuda-batch-copy-batch-copycu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/batch-copy.cu` L14–L80 (`ggml_cuda_batch_copy_kernel`, abridged) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Batched copy: copies many small buffers described by a descriptor array in one launch (reduces launch overhead for many small copies). The README long-tail name `batch-copy` maps here.

<code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">ggml_cuda_batch_copy_kernel</span>(<span class="tok-kw">const</span> ggml_cuda_batch_copy_descriptor <span class="tok-op">*</span> copies, <span class="tok-type">size_t</span> count) {
    <span class="tok-com">// Blocks along y cooperate on each descriptor.</span>
    <span class="tok-kw">const</span> <span class="tok-type">size_t</span> index <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
    <span class="tok-kw">if</span> (index <span class="tok-op">>=</span> count) {
        <span class="tok-kw">return</span>;
    }
    <span class="tok-kw">const</span> <span class="tok-type">size_t</span> first <span class="tok-op">=</span> (<span class="tok-type">size_t</span>) <span class="tok-kw">blockIdx</span>.y <span class="tok-op">*</span> <span class="tok-kw">blockDim</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">size_t</span> stride <span class="tok-op">=</span> (<span class="tok-type">size_t</span>) <span class="tok-kw">gridDim</span>.y <span class="tok-op">*</span> <span class="tok-kw">blockDim</span>.x;
    <span class="tok-kw">const</span> <span class="tok-kw">auto</span> copy <span class="tok-op">=</span> copies[index];
    <span class="tok-com">// Use 16-, 8-, 4-, or 2-byte copies when both pointers meet that alignment; threads copy separate chunks.</span>
    <span class="tok-kw">const</span> <span class="tok-type">uintptr_t</span> alignment <span class="tok-op">=</span> (<span class="tok-type">uintptr_t</span>) copy.src <span class="tok-op">|</span> (<span class="tok-type">uintptr_t</span>) copy.dst;
    <span class="tok-type">size_t</span> tail <span class="tok-op">=</span> <span class="tok-num">0</span>;
    <span class="tok-kw">if</span> (alignment <span class="tok-op">%</span> <span class="tok-num">16</span> <span class="tok-op">==</span> <span class="tok-num">0</span>) {
        <span class="tok-kw">for</span> (<span class="tok-type">size_t</span> i <span class="tok-op">=</span> first; i <span class="tok-op"><</span> copy.size <span class="tok-op">/</span> <span class="tok-num">16</span>; i <span class="tok-op">+=</span> stride) {
            ggml_cuda_memcpy_1<span class="tok-op"><</span><span class="tok-num">16</span><span class="tok-op">></span>(copy.dst <span class="tok-op">+</span> <span class="tok-num">16</span><span class="tok-op">*</span>i, copy.src <span class="tok-op">+</span> <span class="tok-num">16</span><span class="tok-op">*</span>i);
        }
        tail <span class="tok-op">=</span> copy.size <span class="tok-op">/</span> <span class="tok-num">16</span> <span class="tok-op">*</span> <span class="tok-num">16</span>;
    } <span class="tok-kw">else</span> <span class="tok-kw">if</span> (alignment <span class="tok-op">%</span> <span class="tok-num">8</span> <span class="tok-op">==</span> <span class="tok-num">0</span>) {
        <span class="tok-kw">for</span> (<span class="tok-type">size_t</span> i <span class="tok-op">=</span> first; i <span class="tok-op"><</span> copy.size <span class="tok-op">/</span> <span class="tok-num">8</span>; i <span class="tok-op">+=</span> stride) {
            ggml_cuda_memcpy_1<span class="tok-op"><</span><span class="tok-num">8</span><span class="tok-op">></span>(copy.dst <span class="tok-op">+</span> <span class="tok-num">8</span><span class="tok-op">*</span>i, copy.src <span class="tok-op">+</span> <span class="tok-num">8</span><span class="tok-op">*</span>i);
        }
        tail <span class="tok-op">=</span> copy.size <span class="tok-op">/</span> <span class="tok-num">8</span> <span class="tok-op">*</span> <span class="tok-num">8</span>;
    } <span class="tok-kw">else</span> <span class="tok-kw">if</span> (alignment <span class="tok-op">%</span> <span class="tok-num">4</span> <span class="tok-op">==</span> <span class="tok-num">0</span>) {
        <span class="tok-kw">for</span> (<span class="tok-type">size_t</span> i <span class="tok-op">=</span> first; i <span class="tok-op"><</span> copy.size <span class="tok-op">/</span> <span class="tok-num">4</span>; i <span class="tok-op">+=</span> stride) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Copy: batched descriptor copy.

**Annotations:**

- Descriptor-array batched copy.- Launch-overhead reduction pattern.
<a id="lt-8-llamacpp-cuda-inkling2--count-equal--cross-entropy-loss"></a>
## LT-8. llama.cpp CUDA `inkling2` + `count-equal` + `cross-entropy-loss` [#](#lt-8-llamacpp-cuda-inkling2--count-equal--cross-entropy-loss)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/inkling2.cu`, `count-equal.cu`, `cross-entropy-loss.cu` (inventory; not excerpted — `not-checked`) · license MIT · language CUDA C++ · backend CUDA · status verified-source (files exist); bodies not excerpted.

See §LIN-12. `count-equal` (count of equal elements) supports MoE routing; `cross-entropy-loss` is the training loss kernel; `inkling2` is an Inkling2 model op. Recorded as inventory evidence.

*No code block — see notes.*

**Family fields:** Long tail: inkling2/count-equal/cross-entropy-loss.

**Annotations:**

- See §LIN-12.
<a id="lt-9-vllm-merge-attention-states-split-kv-lse-combine"></a>
## LT-9. vLLM merge-attention-states (split-KV LSE combine) [#](#lt-9-vllm-merge-attention-states-split-kv-lse-combine)
**Provenance:** vllm @ `81132543` · `csrc/attention/merge_attn_states.cu` L18–L80 (`merge_attn_states_kernel`, abridged) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

The split-KV attention combine: merges partial attention outputs (with their log-sum-exp values) from split-KV decode into a single output via LSE weighting. The flash-attention repo's `flash_fwd_combine.cu` is the analogous combine for FA. This is the `flash_attn_combine`-class kernel the README mentions.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">merge_attn_states_kernel</span>(
    output_t<span class="tok-op">*</span> output, <span class="tok-type">float</span><span class="tok-op">*</span> output_lse, <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> prefix_output,
    <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> prefix_lse, <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> suffix_output,
    <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> suffix_lse, <span class="tok-kw">const</span> uint num_tokens, <span class="tok-kw">const</span> uint num_heads,
    <span class="tok-kw">const</span> uint head_size, <span class="tok-kw">const</span> uint prefix_head_stride,
    <span class="tok-kw">const</span> uint output_head_stride, <span class="tok-kw">const</span> uint prefix_lse_head_stride,
    <span class="tok-kw">const</span> uint prefix_lse_token_stride, <span class="tok-kw">const</span> uint suffix_lse_head_stride,
    <span class="tok-kw">const</span> uint suffix_lse_token_stride, <span class="tok-kw">const</span> uint output_lse_head_stride,
    <span class="tok-kw">const</span> uint output_lse_token_stride, <span class="tok-kw">const</span> uint prefix_num_tokens,
    <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> output_scale) {
  <span class="tok-com">// Inputs always load 128-bit packs (pack_size elements of scalar_t).</span>
  <span class="tok-com">// Outputs store pack_size elements of output_t, which is smaller for FP8.</span>
  <span class="tok-kw">using</span> input_pack_t <span class="tok-op">=</span> <span class="tok-type">uint4</span>;
  <span class="tok-kw">using</span> output_pack_t <span class="tok-op">=</span>
      std<span class="tok-op">::</span>conditional_t<span class="tok-op"><</span>USE_FP8_OUTPUT,
                         std<span class="tok-op">::</span>conditional_t<span class="tok-op"><</span><span class="tok-kw">sizeof</span>(scalar_t) <span class="tok-op">==</span> <span class="tok-num">4</span>, uint, <span class="tok-type">uint2</span><span class="tok-op">></span>,
                         <span class="tok-type">uint4</span><span class="tok-op">></span>;
  <span class="tok-kw">const</span> uint pack_size <span class="tok-op">=</span> <span class="tok-num">16</span> <span class="tok-op">/</span> <span class="tok-kw">sizeof</span>(scalar_t);
  <span class="tok-kw">const</span> uint threads_per_head <span class="tok-op">=</span> head_size <span class="tok-op">/</span> pack_size;

  <span class="tok-kw">const</span> uint global_idx <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> NUM_THREADS <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;
  <span class="tok-kw">const</span> uint token_head_threads <span class="tok-op">=</span> num_tokens <span class="tok-op">*</span> num_heads <span class="tok-op">*</span> threads_per_head;

  <span class="tok-kw">if</span> (global_idx <span class="tok-op">>=</span> token_head_threads) <span class="tok-kw">return</span>;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Attention combine: split-KV LSE merge.

**Annotations:**

- LSE-weighted merge of split-KV partials.- FA analogue: flash_fwd_combine.cu.- Not checked: full body.
<a id="lt-10-vllm-dsv3-fused-a-gemm--fp32-router-gemm"></a>
## LT-10. vLLM dsv3 fused A-GEMM + FP32 router GEMM [#](#lt-10-vllm-dsv3-fused-a-gemm--fp32-router-gemm)
**Provenance:** vllm @ `81132543` · `csrc/dsv3_fused_a_gemm.cu`, `csrc/fp32_router_gemm.cu`, `csrc/fp32_router_gemm_entry.cu` (inventory; not excerpted — `not-checked`) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source (files exist); bodies not excerpted.

vLLM ships model-specific fused GEMMs: `dsv3_fused_a_gemm.cu` (DeepSeek-V3 fused A projection) and `fp32_router_gemm.cu` (FP32 router GEMM for MoE routing). Recorded as inventory evidence for the model-specific fused-GEMM pattern; the fusion is source-present in these files (bodies `not-checked`).

*No code block — see notes.*

**Family fields:** Model-specific fused GEMM: dsv3/router.

**Annotations:**

- Inventory is the evidence.- Not checked: bodies.
<a id="lt-11-tensorrt-llm-xqa--fmha-v2-cubinvendor-kernels"></a>
## LT-11. TensorRT-LLM XQA + FMHA v2 (cubin/vendor kernels) [#](#lt-11-tensorrt-llm-xqa--fmha-v2-cubinvendor-kernels)
**Provenance:** tensorrt-llm @ `1cebe64b` · `cpp/kernels/xqa/mha.cu` L1500 (`CUBIN_EXPORT __global__ kernel_mha_impl`, inventory) + `cpp/kernels/fmha_v2/src/fused_multihead_attention.cpp` (host wrapper) + `cpp/kernels/fmha_v2/src/convert.cu` L24 (`convert_int32_to_int8_kernel`) + `cpp/include/tensorrt_llm/deep_gemm/fp8_gemm.cuh` · license NVIDIA license mix (`LICENSE`) · language CUDA C++ · backend CUDA · status verified-source (files exist); XQA kernels are precompiled cubins (`cpp/tensorrt_llm/kernels/trtllmGenKernels/fmha/lib` under NVIDIA Software License Agreement per LICENSE).

TensorRT-LLM's decode attention (XQA) and FMHA v2 are largely precompiled/vendor kernels: the XQA `mha.cu` uses `CUBIN_EXPORT` (kernels shipped as cubins under the NVIDIA software license), and the LICENSE explicitly lists `trtllmGenKernels/fmha/lib` and `internal_cutlass_kernels` under the NVIDIA Software License Agreement. The `convert.cu` type-conversion kernels are source-present. Recorded so the TensorRT-LLM row is honest about source availability: some kernels are source-present (convert, host wrappers), the core XQA/FMHA are vendor cubins (`no-snippet-found` for source).

*No code block — see notes.*

**Family fields:** Decode attention: vendor cubins (XQA/FMHA); source-present: convert kernels.

**Annotations:**

- XQA/FMHA core: vendor cubins (NVIDIA Software License Agreement).- convert.cu type-conversion kernels: source-present.- DeepGEMM wrappers in TRT-LLM mirror deep-gemm (§GEMM-1).
<a id="lt-12-llamacpp-vulkan-get_rows_back-backwardscatter-gather"></a>
## LT-12. llama.cpp Vulkan get_rows_back (backward/scatter gather) [#](#lt-12-llamacpp-vulkan-get_rows_back-backwardscatter-gather)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/get_rows_back.comp` L8–L50 (`void main()`, abridged) · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged.

The README long-tail name `get_rows_back` maps to this Vulkan shader (backward/scatter variant of get_rows). See §EMB-5 for the gather family.

<pre><code><span class="tok-type">void</span> <span class="tok-fn">main</span>() {
    <span class="tok-kw">const</span> uint col <span class="tok-op">=</span> gl_GlobalInvocationID.x;

    <span class="tok-kw">if</span> (col <span class="tok-op">>=</span> p.ne20) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-kw">for</span> (uint row <span class="tok-op">=</span> gl_GlobalInvocationID.y; row <span class="tok-op"><</span> p.ne21; row <span class="tok-op">+=</span> gl_WorkGroupSize.y <span class="tok-op">*</span> gl_NumWorkGroups.y) {
        <span class="tok-type">float</span> sum <span class="tok-op">=</span> <span class="tok-num">0.0f</span>;
        <span class="tok-kw">for</span> (uint i <span class="tok-op">=</span> <span class="tok-num">0</span>; i <span class="tok-op"><</span> p.ne10; <span class="tok-op">++</span>i) {
            <span class="tok-kw">if</span> (data_b[<span class="tok-fn">get_boffset</span>() <span class="tok-op">+</span> i<span class="tok-op">*</span>p.nb10] <span class="tok-op">==</span> <span class="tok-type">int</span>(row)) {
                sum <span class="tok-op">+=</span> data_a[<span class="tok-fn">get_aoffset</span>() <span class="tok-op">+</span> i<span class="tok-op">*</span>p.nb01 <span class="tok-op">+</span> col<span class="tok-op">*</span>p.nb00];
            }
        }

        data_d[<span class="tok-fn">get_doffset</span>() <span class="tok-op">+</span> row<span class="tok-op">*</span>p.nb21 <span class="tok-op">+</span> col<span class="tok-op">*</span>p.nb20] <span class="tok-op">=</span> sum;
    }
}</code></pre>
<p>**Family fields:** Gather/scatter: backward variant; Vulkan.

**Annotations:**

- Backward/scatter gather variant.- See §EMB-1/2/5.
<a id="driver-1-linux-drm-accelerator-driver-drm_accelc--driver-not-tensor-kernel"></a>
## DRIVER-1. Linux DRM accelerator driver (`drm_accel.c`) — driver, not tensor kernel [#](#driver-1-linux-drm-accelerator-driver-drm_accelc--driver-not-tensor-kernel)
**Provenance:** linux @ `292ac9b6` · `drivers/accel/drm_accel.c` L20–L60 (`accel_minors_xa`, `accel_sysfs_device_minor`, abridged) · license GPL-2.0 · language C (Linux kernel) · backend accelerator driver (DRM accel) · status verified-source, abridged; canonical driver details in [`drivers.md`](docs/drivers.html).

Per README step 13, DRM_ACCEL / DRM_IOCTL_ACCEL accelerator-driver snippets (registration + dispatch + memory + fence + synchronization + capability + queue + runtime + test) are recorded as **driver** findings, not tensor-kernel findings, with canonical details in `drivers.md`. The Linux clone carries `drivers/accel/drm_accel.c` (the DRM accel subsystem core, copyright HabanaLabs) plus vendor accel drivers (`amdxdna`, `ethosu`, `habanalabs`, `ivpu`, `qaic`, `rocket`). This row records the driver-layer presence; the ioctl/dispatch/fence mechanics are canonical in `drivers.md` and not duplicated here.

<pre><code>
<span class="tok-fn">DEFINE_XARRAY_ALLOC</span>(accel_minors_xa);

<span class="tok-kw">static</span> <span class="tok-kw">const</span> <span class="tok-kw">struct</span> device_type accel_sysfs_device_minor <span class="tok-op">=</span> {
	.name <span class="tok-op">=</span> <span class="tok-str">"accel_minor"</span>
};

<span class="tok-kw">static</span> <span class="tok-type">char</span> <span class="tok-op">*</span><span class="tok-fn">accel_devnode</span>(<span class="tok-kw">const</span> <span class="tok-kw">struct</span> device <span class="tok-op">*</span>dev, umode_t <span class="tok-op">*</span>mode)
{
	<span class="tok-kw">return</span> <span class="tok-fn">kasprintf</span>(GFP_KERNEL, <span class="tok-str">"accel/%s"</span>, <span class="tok-fn">dev_name</span>(dev));
}

<span class="tok-kw">static</span> <span class="tok-kw">const</span> <span class="tok-kw">struct</span> class accel_class <span class="tok-op">=</span> {
	.name <span class="tok-op">=</span> <span class="tok-str">"accel"</span>,
	.devnode <span class="tok-op">=</span> accel_devnode,
};

<span class="tok-kw">static</span> <span class="tok-type">int</span> <span class="tok-fn">accel_sysfs_init</span>(<span class="tok-type">void</span>)
{
	<span class="tok-kw">return</span> <span class="tok-fn">class_register</span>(<span class="tok-op">&</span>accel_class);
}

<span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">accel_sysfs_destroy</span>(<span class="tok-type">void</span>)
{
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Driver: DRM accel registration/dispatch; cross-ref drivers.md.

**Annotations:**

- DRM accel subsystem core (XArray of accel minors, sysfs device type).- Vendor accel drivers present: amdxdna, ethosu, habanalabs, ivpu, qaic, rocket.- Canonical driver treatment: `drivers.md` (not duplicated).
