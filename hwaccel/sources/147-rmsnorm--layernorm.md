# RMSNorm / LayerNorm [#](#rmsnorm--layernorm)
Canonical row: [`kernels.md` § RMSNorm / LayerNorm](docs/kernels.html). Per-row reductions with scale (+bias/residual), in-place and out-of-place, fused and unfused. Source-present across CUDA, SYCL, Vulkan, OpenCL, Metal, WebGPU, Triton (xformers/vllm), CPU, and the Ascend ACLNN fused `add_rms_norm_quant` vendor primitive.

<a id="norm-1-llamacpp-cuda-rmsnorm--layernorm-normcu"></a>
## NORM-1. llama.cpp CUDA RMSNorm / LayerNorm (`norm.cu`) [#](#norm-1-llamacpp-cuda-rmsnorm--layernorm-normcu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/norm.cu` L127–L210 (`rms_norm_f32`, abridged) + L6 (`norm_f32`) + L66 (`group_norm_f32`) + L273 (`rms_norm_back_f32`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Four norm kernels in one file: `norm_f32` (LayerNorm-style: mean+var), `group_norm_f32`, `rms_norm_f32` (RMS: sum-of-squares reduction, no mean subtraction), `rms_norm_back_f32` (backward). The reduction is a warp/block tree reduce over the row; the scale (`w`) is applied after normalization. The SYCL twin (`norm.cpp`, §NORM-2) and the WebGPU `rms_norm_mul.wgsl` (§NORM-6) implement the same RMS reduction.

<code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">rms_norm_f32</span>(<span class="tok-kw">const</span> T <span class="tok-op">*</span>     x,
                                    T <span class="tok-op">*</span>           dst,
                                    <span class="tok-kw">const</span> <span class="tok-type">int</span>     ncols,
                                    <span class="tok-kw">const</span> <span class="tok-type">int</span>     nchannels,
                                    <span class="tok-kw">const</span> <span class="tok-type">int</span>     nsamples,
                                    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> stride_row,
                                    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> stride_channel,
                                    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> stride_sample,
                                    <span class="tok-kw">const</span> <span class="tok-type">float</span>   eps,
                                    <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> mul                  <span class="tok-op">=</span> <span class="tok-kw">nullptr</span>,
                                    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> mul_stride_row       <span class="tok-op">=</span> <span class="tok-num">0</span>,
                                    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> mul_stride_channel   <span class="tok-op">=</span> <span class="tok-num">0</span>,
                                    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> mul_stride_sample    <span class="tok-op">=</span> <span class="tok-num">0</span>,
                                    <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   mul_ncols_packed     <span class="tok-op">=</span> <span class="tok-fn">make_uint3</span>(<span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>),
                                    <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   mul_nrows_packed     <span class="tok-op">=</span> <span class="tok-fn">make_uint3</span>(<span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>),
                                    <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   mul_nchannels_packed <span class="tok-op">=</span> <span class="tok-fn">make_uint3</span>(<span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>),
                                    <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   mul_nsamples_packed  <span class="tok-op">=</span> <span class="tok-fn">make_uint3</span>(<span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>),
                                    <span class="tok-kw">const</span> T_add <span class="tok-op">*</span> add                  <span class="tok-op">=</span> <span class="tok-kw">nullptr</span>,
                                    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> add_stride_row       <span class="tok-op">=</span> <span class="tok-num">0</span>,
                                    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> add_stride_channel   <span class="tok-op">=</span> <span class="tok-num">0</span>,
                                    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> add_stride_sample    <span class="tok-op">=</span> <span class="tok-num">0</span>,
                                    <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   add_ncols_packed     <span class="tok-op">=</span> <span class="tok-fn">make_uint3</span>(<span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>),
                                    <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   add_nrows_packed     <span class="tok-op">=</span> <span class="tok-fn">make_uint3</span>(<span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>),
                                    <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   add_nchannels_packed <span class="tok-op">=</span> <span class="tok-fn">make_uint3</span>(<span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>),
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Per-row reduction: sum-of-squares (RMS) / mean+var (LayerNorm); scale: weight vector; bias/residual: graph-level; in-place: aliasing possible; reduction width: ncols.

**Annotations:**

- `rms_norm_f32`: sum-of-squares → rsqrt → scale by weight; no mean subtraction (vs LayerNorm).- Reduction: warp/block tree reduce over `ncols`.- In-place/out-of-place: `dst` separate from `x` in signature (graph decides aliasing).- Not checked: backward kernel, fused residual variants.
<a id="norm-2-llamacpp-sycl-norm-normcpp"></a>
## NORM-2. llama.cpp SYCL norm (`norm.cpp`) [#](#norm-2-llamacpp-sycl-norm-normcpp)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/norm.cpp` L150–L230 (`rms_norm_f32`, abridged) + L7 (`norm_f32`) + L62 (`group_norm_f32`) + L276 (`l2_norm_f32`) · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

The SYCL norm family mirrors the CUDA one and adds `l2_norm_f32`. Same reduction structure; SYCL workgroup mapping in `norm_f32_sycl` (L305+).

<pre><code><span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">rms_norm_f32</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> x, <span class="tok-type">float</span><span class="tok-op">*</span> dst, <span class="tok-kw">const</span> <span class="tok-type">int</span> ncols,
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> src_stride_col, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> src_stride_row, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> src_stride_channel, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> src_stride_sample,
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> dst_stride_col, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> dst_stride_row, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> dst_stride_channel, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> dst_stride_sample,
    <span class="tok-kw">const</span> <span class="tok-type">float</span> eps, <span class="tok-kw">const</span> sycl<span class="tok-op">::</span>nd_item<span class="tok-op"><</span><span class="tok-num">3</span><span class="tok-op">>&</span> item_ct1, <span class="tok-type">float</span><span class="tok-op">*</span> s_sum, <span class="tok-type">int</span> block_size,
    <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> mul <span class="tok-op">=</span> <span class="tok-kw">nullptr</span>, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> mul_stride_row <span class="tok-op">=</span> <span class="tok-num">0</span>, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> mul_stride_channel <span class="tok-op">=</span> <span class="tok-num">0</span>,
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> mul_stride_sample <span class="tok-op">=</span> <span class="tok-num">0</span>, <span class="tok-kw">const</span> <span class="tok-type">int</span> mul_nrows <span class="tok-op">=</span> <span class="tok-num">0</span>, <span class="tok-kw">const</span> <span class="tok-type">int</span> mul_nchannels <span class="tok-op">=</span> <span class="tok-num">0</span>, <span class="tok-kw">const</span> <span class="tok-type">int</span> mul_nsamples <span class="tok-op">=</span> <span class="tok-num">0</span>,
    <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> add <span class="tok-op">=</span> <span class="tok-kw">nullptr</span>, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> add_stride_row <span class="tok-op">=</span> <span class="tok-num">0</span>, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> add_stride_channel <span class="tok-op">=</span> <span class="tok-num">0</span>,
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> add_stride_sample <span class="tok-op">=</span> <span class="tok-num">0</span>, <span class="tok-kw">const</span> <span class="tok-type">int</span> add_nrows <span class="tok-op">=</span> <span class="tok-num">0</span>, <span class="tok-kw">const</span> <span class="tok-type">int</span> add_nchannels <span class="tok-op">=</span> <span class="tok-num">0</span>, <span class="tok-kw">const</span> <span class="tok-type">int</span> add_nsamples <span class="tok-op">=</span> <span class="tok-num">0</span>,
    <span class="tok-kw">const</span> <span class="tok-type">float</span> scale_mul <span class="tok-op">=</span> <span class="tok-num">1.0f</span>) {

    <span class="tok-kw">static_assert</span>(<span class="tok-op">!</span>do_add <span class="tok-op">||</span> do_multiply, <span class="tok-str">"fusing add is not supported without multiplying"</span>);

    <span class="tok-kw">const</span> <span class="tok-type">int</span> sample  <span class="tok-op">=</span> item_ct1.<span class="tok-fn">get_group</span>(<span class="tok-num">0</span>);
    <span class="tok-kw">const</span> <span class="tok-type">int</span> channel <span class="tok-op">=</span> item_ct1.<span class="tok-fn">get_group</span>(<span class="tok-num">1</span>);
    <span class="tok-kw">const</span> <span class="tok-type">int</span> row     <span class="tok-op">=</span> item_ct1.<span class="tok-fn">get_group</span>(<span class="tok-num">2</span>);

    <span class="tok-kw">const</span> <span class="tok-type">int</span> nthreads <span class="tok-op">=</span> item_ct1.<span class="tok-fn">get_local_range</span>(<span class="tok-num">2</span>);

    <span class="tok-kw">const</span> <span class="tok-type">int</span> tid <span class="tok-op">=</span> item_ct1.<span class="tok-fn">get_local_id</span>(<span class="tok-num">2</span>);
    <span class="tok-kw">const</span> <span class="tok-type">int</span> nwarps <span class="tok-op">=</span> nthreads <span class="tok-op">/</span> WARP_SIZE;

    <span class="tok-kw">const</span> <span class="tok-kw">auto</span> src_offset <span class="tok-op">=</span> calculate_offset<span class="tok-op"><</span><span class="tok-num">3</span><span class="tok-op">></span>({src_stride_sample, src_stride_channel, src_stride_row}, {sample, channel, row});
    <span class="tok-kw">const</span> <span class="tok-kw">auto</span> dst_offset <span class="tok-op">=</span> calculate_offset<span class="tok-op"><</span><span class="tok-num">3</span><span class="tok-op">></span>({dst_stride_sample, dst_stride_channel, dst_stride_row}, {sample, channel, row});

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As NORM-1; SYCL workgroup mapping.

**Annotations:**

- Same RMS reduction as CUDA; adds l2_norm.- Not checked: launch config.
<a id="norm-3-vllm-rmsnorm--layernorm-layernorm_kernelscu--layernorm_quant_kernelscu"></a>
## NORM-3. vLLM RMSNorm / LayerNorm (`layernorm_kernels.cu` + `layernorm_quant_kernels.cu`) [#](#norm-3-vllm-rmsnorm--layernorm-layernorm_kernelscu--layernorm_quant_kernelscu)
**Provenance:** vllm @ `81132543` · `csrc/layernorm_kernels.cu` L15–L90 (`rms_norm_kernel`, abridged) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

vLLM ships both `layernorm_kernels.cu` (rms_norm_kernel L15, plus type-converting variants at L108/L181) and `layernorm_quant_kernels.cu` (fused norm+quantization — the "norm + quantization" fusion point; see §FUSE). The fused norm+quant kernel is source fusion: normalization and FP8/INT8 quantization in one pass.

<code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">rms_norm_kernel</span>(
    scalar_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> out,           <span class="tok-com">// [..., hidden_size]</span>
    <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> input,   <span class="tok-com">// [..., hidden_size]</span>
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> input_stride_d2,        <span class="tok-com">// input.stride(-2)</span>
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> input_stride_d3,        <span class="tok-com">// input.stride(-3)</span>
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> input_stride_d4,        <span class="tok-com">// input.stride(-4)</span>
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> input_shape_d2,         <span class="tok-com">// input.size(-2)</span>
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> input_shape_d3,         <span class="tok-com">// input.size(-3)</span>
    <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> weight,  <span class="tok-com">// [hidden_size] or</span>
                                          <span class="tok-com">// [num_groups, hidden_size];</span>
                                          <span class="tok-com">// null if !HasWeight</span>
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> weight_stride,          <span class="tok-com">// 0 or weight.stride(0)</span>
    <span class="tok-kw">const</span> <span class="tok-type">float</span> epsilon, <span class="tok-kw">const</span> <span class="tok-type">int</span> num_tokens, <span class="tok-kw">const</span> <span class="tok-type">int</span> hidden_size) {
  <span class="tok-kw">__shared__</span> <span class="tok-type">float</span> s_variance;
  <span class="tok-type">float</span> variance <span class="tok-op">=</span> <span class="tok-num">0.0f</span>;
  <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> input_row;
  <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> weight_row;
  <span class="tok-kw">if</span> <span class="tok-kw">constexpr</span> (NUM_DIMS <span class="tok-op">==</span> <span class="tok-num">2</span>) {
    <span class="tok-com">// 2D for layernorm normal case [batch_size, hidden]</span>
    input_row <span class="tok-op">=</span> input <span class="tok-op">+</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> input_stride_d2;
    weight_row <span class="tok-op">=</span> weight <span class="tok-op">+</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> weight_stride;
  } <span class="tok-kw">else</span> <span class="tok-kw">if</span> <span class="tok-kw">constexpr</span> (NUM_DIMS <span class="tok-op">==</span> <span class="tok-num">3</span>) {
    <span class="tok-com">// 3D for q/k norm [batch_size, num_heads, head_size]</span>
    <span class="tok-type">int</span> batch_idx <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">/</span> input_shape_d2;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Per-row reduction; scale+bias; fused norm+quant variant exists.

**Annotations:**

- `rms_norm_kernel` + type-converting variants (L108/L181) handle dtype conversion during norm.- `layernorm_quant_kernels.cu` = fused norm+quant (§FUSE-5).- Not checked: quant kernel body.
<a id="norm-4-xformers-triton-rmsnorm-rmsnorm_kernelspy"></a>
## NORM-4. xFormers Triton RMSNorm (`rmsnorm_kernels.py`) [#](#norm-4-xformers-triton-rmsnorm-rmsnorm_kernelspy)
**Provenance:** xformers @ `bad12945` · `xformers/ops/_triton/rmsnorm_kernels.py` L14–L60 (`abridged`) · symbol: `_rms_norm_kernel` · license BSD-style · language Triton Python · backend Triton · status verified-source, abridged.

A Triton RMSNorm: per-row sum-of-squares reduction (`tl.sum` over BLOCK_SIZE), rsqrt, weight multiply, with `INCLUDE_WEIGHT` constexpr toggling the weight. The row index is cast to int64 (`tl.program_id(0).to(tl.int64)`) for large tensors. Recorded for the Triton norm row.

<pre><code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">_rms_norm_kernel</span><span class="tok-op">(</span>
    x_ptr<span class="tok-op">,</span>
    h1_ptr<span class="tok-op">,</span>
    w_ptr<span class="tok-op">,</span>
    eps<span class="tok-op">,</span>
    stride<span class="tok-op">,</span>
    N_COLS<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    BLOCK_SIZE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    INCLUDE_WEIGHT<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
<span class="tok-op">)</span><span class="tok-op">:</span>
    row <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">)</span><span class="tok-op">.</span>to<span class="tok-op">(</span>tl<span class="tok-op">.</span>int64<span class="tok-op">)</span>
    x_ptr <span class="tok-op">+=</span> row <span class="tok-op">*</span> stride
    h1_ptr <span class="tok-op">+=</span> row <span class="tok-op">*</span> stride

    _mean <span class="tok-op">=</span> tl<span class="tok-op">.</span>zeros<span class="tok-op">(</span><span class="tok-op">[</span>BLOCK_SIZE<span class="tok-op">]</span><span class="tok-op">,</span> dtype<span class="tok-op">=</span>tl<span class="tok-op">.</span>float32<span class="tok-op">)</span>
    <span class="tok-kw">for</span> offset <span class="tok-kw">in</span> <span class="tok-bi">range</span><span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">,</span> N_COLS<span class="tok-op">,</span> BLOCK_SIZE<span class="tok-op">)</span><span class="tok-op">:</span>
        cols <span class="tok-op">=</span> offset <span class="tok-op">+</span> tl<span class="tok-op">.</span>arange<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">,</span> BLOCK_SIZE<span class="tok-op">)</span>
        a <span class="tok-op">=</span> tl<span class="tok-op">.</span>load<span class="tok-op">(</span>
            x_ptr <span class="tok-op">+</span> cols<span class="tok-op">,</span> mask<span class="tok-op">=</span>cols <span class="tok-op"><</span> N_COLS<span class="tok-op">,</span> other<span class="tok-op">=</span><span class="tok-num">0.0</span><span class="tok-op">,</span> eviction_policy<span class="tok-op">=</span><span class="tok-str">"evict_last"</span>
        <span class="tok-op">)</span><span class="tok-op">.</span>to<span class="tok-op">(</span>tl<span class="tok-op">.</span>float32<span class="tok-op">)</span>
        _mean <span class="tok-op">+=</span> a <span class="tok-op">*</span> a
    rstd <span class="tok-op">=</span> rsqrt<span class="tok-op">(</span><span class="tok-op">(</span>tl<span class="tok-op">.</span><span class="tok-bi">sum</span><span class="tok-op">(</span>_mean<span class="tok-op">,</span> axis<span class="tok-op">=</span><span class="tok-num">0</span><span class="tok-op">)</span> <span class="tok-op">/</span> N_COLS<span class="tok-op">)</span> <span class="tok-op">+</span> eps<span class="tok-op">)</span>
    <span class="tok-kw">for</span> offset <span class="tok-kw">in</span> <span class="tok-bi">range</span><span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">,</span> N_COLS<span class="tok-op">,</span> BLOCK_SIZE<span class="tok-op">)</span><span class="tok-op">:</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** Per-row reduction; Triton `tl.sum`; weight toggle constexpr.

**Annotations:**

- `tl.sum(gate, axis=0)` style reduction; BLOCK_SIZE constexpr.- int64 row index for large tensors.- Not checked: full body.
<a id="norm-5-vllm-triton-fused-pre-fc-norms-fused_pre_fc_normspy"></a>
## NORM-5. vLLM Triton fused pre-FC norms (`fused_pre_fc_norms.py`) [#](#norm-5-vllm-triton-fused-pre-fc-norms-fused_pre_fc_normspy)
**Provenance:** vllm @ `81132543` · `vllm/kernels/triton/fused_pre_fc_norms.py` L9–L47 (`abridged`) · symbols: `_gemma_rms_norm` (L10), `_fused_pre_fc_norms_kernel` (L19), `_fused_pre_fc_norms_split_kernel` (L78) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source, abridged.

A source-fused norm: multiple pre-FC normalization passes fused into one kernel (the Gemma RMSNorm variant at L10 suggests a model-specific fusion). The "fused" name is backed by the kernel bodies (norm math inline). The sibling `fused_sigmoid_gate_mul.py` (§ACT-5) is another vLLM Triton fusion.

<pre><code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">_gemma_rms_norm</span><span class="tok-op">(</span>x<span class="tok-op">,</span> w<span class="tok-op">,</span> eps<span class="tok-op">,</span> HIDDEN_SIZE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">)</span><span class="tok-op">:</span>
    x <span class="tok-op">=</span> x<span class="tok-op">.</span>to<span class="tok-op">(</span>tl<span class="tok-op">.</span>float32<span class="tok-op">)</span>
    mean_sq <span class="tok-op">=</span> tl<span class="tok-op">.</span><span class="tok-bi">sum</span><span class="tok-op">(</span>x <span class="tok-op">*</span> x<span class="tok-op">,</span> axis<span class="tok-op">=</span><span class="tok-num">0</span><span class="tok-op">)</span> <span class="tok-op">/</span> HIDDEN_SIZE
    rrms <span class="tok-op">=</span> tl<span class="tok-op">.</span>rsqrt<span class="tok-op">(</span>mean_sq <span class="tok-op">+</span> eps<span class="tok-op">)</span>
    w <span class="tok-op">=</span> w<span class="tok-op">.</span>to<span class="tok-op">(</span>tl<span class="tok-op">.</span>float32<span class="tok-op">)</span> <span class="tok-op">+</span> <span class="tok-num">1.0</span>
    <span class="tok-kw">return</span> <span class="tok-op">(</span>x <span class="tok-op">*</span> rrms<span class="tok-op">)</span> <span class="tok-op">*</span> w

<span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">_fused_pre_fc_norms_kernel</span><span class="tok-op">(</span>
    embeds_ptr<span class="tok-op">,</span>
    embeds_stride<span class="tok-op">,</span>
    hidden_ptr<span class="tok-op">,</span>
    hidden_stride<span class="tok-op">,</span>
    emb_w_ptr<span class="tok-op">,</span>
    hid_w_ptr<span class="tok-op">,</span>
    eps<span class="tok-op">,</span>
    out_ptr<span class="tok-op">,</span>
    out_stride<span class="tok-op">,</span>
    H<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    BLOCK<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
<span class="tok-op">)</span><span class="tok-op">:</span>
    tok <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">)</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** Fused pre-FC norms; Triton; model-specific variants.

**Annotations:**

- `_gemma_rms_norm` = model-specific norm variant fused inline.- Split kernel variant (L78) for large hidden sizes.- Not checked: full bodies.
<a id="norm-6-llamacpp-webgpu-rmsnormmul-rms_norm_mulwgsl"></a>
## NORM-6. llama.cpp WebGPU RMSNorm+mul (`rms_norm_mul.wgsl`) [#](#norm-6-llamacpp-webgpu-rmsnormmul-rms_norm_mulwgsl)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/rms_norm_mul.wgsl` L1–L60 (`abridged`) · symbol: `update` (multiple overloads) · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

The WebGPU RMSNorm fuses the normalization with a downstream multiply (`rms_norm_mul`): the `update` function overloads apply scale/mul per element. The `row_norm.wgsl` and `group_norm.wgsl` siblings complete the family. kernels.md records `rms_norm_mul.wgsl`, `row_norm.wgsl`, `group_norm.wgsl` under WebGPU norms.

<pre><code><span class="tok-pre">#ifdef</span> OVERLAP

<span class="tok-pre">@group</span>(<span class="tok-num">0</span>) <span class="tok-pre">@binding</span>(<span class="tok-num">0</span>)
<span class="tok-kw">var</span><span class="tok-op"><</span>storage, read_write<span class="tok-op">></span> rn_src<span class="tok-op">:</span> <span class="tok-type">array</span><span class="tok-op"><</span><span class="tok-type">f32</span><span class="tok-op">></span>;

<span class="tok-pre">@group</span>(<span class="tok-num">0</span>) <span class="tok-pre">@binding</span>(<span class="tok-num">1</span>)
<span class="tok-kw">var</span><span class="tok-op"><</span>storage, read_write<span class="tok-op">></span> mul_src<span class="tok-op">:</span> <span class="tok-type">array</span><span class="tok-op"><</span><span class="tok-type">f32</span><span class="tok-op">></span>;

<span class="tok-pre">@group</span>(<span class="tok-num">0</span>) <span class="tok-pre">@binding</span>(<span class="tok-num">2</span>)
<span class="tok-kw">var</span><span class="tok-op"><</span>uniform<span class="tok-op">></span> params<span class="tok-op">:</span> Params;

<span class="tok-kw">fn</span> <span class="tok-fn">update</span>(rn_src_offset<span class="tok-op">:</span> <span class="tok-type">u32</span>, dst_offset<span class="tok-op">:</span> <span class="tok-type">u32</span>, scale<span class="tok-op">:</span> <span class="tok-type">f32</span>, mul_src_offset<span class="tok-op">:</span> <span class="tok-type">u32</span>) {
    mul_src[dst_offset] <span class="tok-op">=</span> scale <span class="tok-op">*</span> rn_src[rn_src_offset] <span class="tok-op">*</span> mul_src[mul_src_offset];
}

<span class="tok-pre">#elif</span> INPLACE

<span class="tok-pre">@group</span>(<span class="tok-num">0</span>) <span class="tok-pre">@binding</span>(<span class="tok-num">0</span>)
<span class="tok-kw">var</span><span class="tok-op"><</span>storage, read_write<span class="tok-op">></span> rn_src<span class="tok-op">:</span> <span class="tok-type">array</span><span class="tok-op"><</span><span class="tok-type">f32</span><span class="tok-op">></span>;

<span class="tok-pre">@group</span>(<span class="tok-num">0</span>) <span class="tok-pre">@binding</span>(<span class="tok-num">1</span>)
<span class="tok-kw">var</span><span class="tok-op"><</span>storage, read_write<span class="tok-op">></span> mul_src<span class="tok-op">:</span> <span class="tok-type">array</span><span class="tok-op"><</span><span class="tok-type">f32</span><span class="tok-op">></span>;

<span class="tok-pre">@group</span>(<span class="tok-num">0</span>) <span class="tok-pre">@binding</span>(<span class="tok-num">2</span>)
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Fused RMSNorm+mul; WGSL workgroup reduction.

**Annotations:**

- Fused norm+mul (the "mul" in the filename is source-present via the `update` overloads).- Sibling row_norm/group_norm shaders.- Not checked: full bodies.
<a id="norm-7-mlx-metal-rmsnorm--layernorm"></a>
## NORM-7. MLX Metal RMSNorm + LayerNorm [#](#norm-7-mlx-metal-rmsnorm--layernorm)
**Provenance:** mlx @ `85e9a4ea` · `mlx/backend/metal/kernels/rms_norm.metal` + `layer_norm.metal` (inventory; not excerpted — `not-checked`) · license MIT · language Metal · backend Metal (Apple) · status verified-source (files exist); bodies not excerpted.

MLX ships separate `rms_norm.metal` and `layer_norm.metal` kernels. Recorded as inventory evidence for the Metal norm row.

*No code block — see notes.*

**Family fields:** Per-row reduction; Metal; RMS + LayerNorm separate kernels.

**Annotations:**

- Inventory is the evidence.- Not checked: bodies.
<a id="norm-8-thunderkittens-layernorm-layernormcu"></a>
## NORM-8. ThunderKittens LayerNorm (`layernorm.cu`) [#](#norm-8-thunderkittens-layernorm-layernormcu)
**Provenance:** thunderkittens @ `67845f5f` · `kernels/layernorm/layernorm.cu` L1–L60 (`abridged`) · license MIT · language CUDA C++ (TK tile DSL) · backend CUDA · status verified-source, abridged.

ThunderKittens expresses LayerNorm with its tile abstraction (`rt_fl`, `sv_fl` register/shared tiles, warp-level reduction). The TK kernel family also includes `rotary.cu` (§ROPE-TK), `linear_attention.cu` + `mamba2.cu` (§LIN), and GEMM kernels (§GEMM). Recorded for the CUDA tile-DSL norm row.

<pre><code><span class="tok-pre">#include</span> <span class="tok-str">"kittens.cuh"</span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cooperative_groups.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>curand_kernel.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cuda<span class="tok-op">/</span>semaphore<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cuda<span class="tok-op">/</span>pipeline<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>tuple<span class="tok-op">></span>

<span class="tok-pre">#ifdef</span> TORCH_COMPILE
<span class="tok-pre">#define</span> TK_COMPILE_FUSED_LAYERNORM
<span class="tok-pre">#endif</span>

<span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NUM_WORKERS <span class="tok-op">=</span> (<span class="tok-num">2</span>);
<span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NUM_THREADS <span class="tok-op">=</span> (NUM_WORKERS<span class="tok-op">*</span>kittens<span class="tok-op">::</span>WARP_THREADS);

<span class="tok-kw">using</span> <span class="tok-kw">namespace</span> kittens;

<span class="tok-kw">template</span><span class="tok-op"><</span>kittens<span class="tok-op">::</span>ducks<span class="tok-op">::</span>rv<span class="tok-op">::</span>all T<span class="tok-op">></span>
<span class="tok-kw">__device__</span> <span class="tok-type">void</span> <span class="tok-fn">dropout_mask</span>(T <span class="tok-op">&</span>dst, <span class="tok-type">float</span> keep_prob) {
    <span class="tok-type">unsigned</span> <span class="tok-type">long</span> <span class="tok-type">long</span> seed <span class="tok-op">=</span> <span class="tok-num">0</span>;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> idx <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> <span class="tok-kw">blockDim</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;
    curandStatePhilox4_32_10_t state;
    <span class="tok-fn">curand_init</span>(seed, idx, <span class="tok-num">0</span>, <span class="tok-op">&</span>state);

<span class="tok-pre">    #pragma</span> unroll
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Per-row reduction; TK tile DSL; warp reduction.

**Annotations:**

- TK tile primitives (`rt_fl<16, headdim>` etc.) for the reduction.- Not checked: full body.
<a id="norm-9-ascend-aclnn-fused-addrmsnormquant-vendor-primitive"></a>
## NORM-9. Ascend ACLNN fused add+RMSNorm+quant (vendor primitive) [#](#norm-9-ascend-aclnn-fused-addrmsnormquant-vendor-primitive)
**Provenance:** ascend-pytorch @ `4e0f0de2` · `fxrt/fxrt/src/ops/ascend/aclnn/aclnn_add_rms_norm_quant_v2.cpp` L90–L140 (`abridged`) · symbol: `AclnnAddRmsNormQuantV2::Launch` · license Apache-2.0-style · language C++ (ACLNN wrapper) · backend NPU/Ascend (CANN) · status verified-source (wrapper); underlying ACLNN kernel is vendor binary (`not-checked`).

The Ascend backend exposes a vendor-fused `add + RMSNorm + quantize` op (`aclnnAddRmsNormQuantV2`) through a C++ wrapper that marshals tensors to ACLNN and launches. This is vendor-primitive fusion: the fusion happens inside the CANN library, not in source-visible kernel code. The wrapper documents the parameter order and optional tensors (scales2, zeroPoints, beta) — source-present evidence of the fused op's interface.

<pre><code>      (<span class="tok-op">*</span>outputTuple)[kXOutIdx]<span class="tok-op">-></span><span class="tok-fn">ToTensor</span>(),
      <span class="tok-kw">nullptr</span>);

  <span class="tok-kw">return</span> SUCCESS;
}

OpsErrorCode AclnnAddRmsNormQuantV2<span class="tok-op">::</span><span class="tok-fn">Launch</span>(
    <span class="tok-kw">const</span> std<span class="tok-op">::</span>vector<span class="tok-op"><</span><span class="tok-kw">const</span> ir<span class="tok-op">::</span>Value<span class="tok-op">*>&</span> input,
    <span class="tok-type">void</span><span class="tok-op">*</span> workspace,
    <span class="tok-type">size_t</span> workspaceSize,
    ir<span class="tok-op">::</span>Value<span class="tok-op">*</span> output,
    <span class="tok-type">void</span><span class="tok-op">*</span> stream) {
  <span class="tok-kw">auto</span><span class="tok-op">&</span> outputTuple <span class="tok-op">=</span> output<span class="tok-op">-></span><span class="tok-fn">ToTuple</span>();

  <span class="tok-com">// Parameter order must match CalcWorkspace and ACLNN aclnnAddRmsNormQuantV2 interface</span>
  executor_<span class="tok-op">-></span><span class="tok-fn">Launch</span>(
      workspace,
      workspaceSize,
      stream,
      input[kX1Idx]<span class="tok-op">-></span><span class="tok-fn">ToTensor</span>(),
      input[kX2Idx]<span class="tok-op">-></span><span class="tok-fn">ToTensor</span>(),
      input[kGammaIdx]<span class="tok-op">-></span><span class="tok-fn">ToTensor</span>(),
      input[kScales1Idx]<span class="tok-op">-></span><span class="tok-fn">ToTensor</span>(),
      <span class="tok-com">// Optional parameters order: scales2, zeroPoints1, zeroPoints2, beta</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Fused add+RMSNorm+quant (vendor); NPU; ACLNN primitive.

**Annotations:**

- Wrapper marshals inputs to `aclnnAddRmsNormQuantV2`; fusion is vendor-internal.- Optional tensors (scales2/zeroPoints/beta) documented in source.- Not checked: ACLNN kernel binary.
<a id="norm-10-llamacpp-vulkan--opencl-norm"></a>
## NORM-10. llama.cpp Vulkan / OpenCL norm [#](#norm-10-llamacpp-vulkan--opencl-norm)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/rms_norm.comp` L204–L234 + `rms_norm_partials.comp` + `rms_norm_back.comp` + `ggml/src/ggml-opencl/kernels/rms_norm.cl` L30–L80 (`abridged`) · license MIT · languages SPIR-V GLSL / OpenCL C · backends Vulkan / OpenCL · status verified-source, abridged.

Vulkan RMSNorm uses a main shader + partials (multi-pass reduction for long rows) + backward; OpenCL has `rms_norm.cl` + `l2_norm.cl` + `group_norm.cl`. Same reduction family as CUDA/SYCL.

<code><span class="tok-type">void</span> <span class="tok-fn">main</span>() {
<span class="tok-pre">#if</span> RMS_NORM_ROPE_FUSION
    <span class="tok-kw">const</span> uint num_blocks <span class="tok-op">=</span> (p.ne00 <span class="tok-op">+</span> BLOCK_SIZE <span class="tok-op">-</span> <span class="tok-num">1</span>) <span class="tok-op">/</span> BLOCK_SIZE;
    <span class="tok-fn">rms_norm</span>(num_blocks);
<span class="tok-pre">#else</span>
    <span class="tok-com">// instantiate the rms_norm function for several different</span>
    <span class="tok-com">// dimensions, to allow loop unrolling</span>
    uint num_blocks <span class="tok-op">=</span> (p.ne00 <span class="tok-op">+</span> BLOCK_SIZE <span class="tok-op">-</span> <span class="tok-num">1</span>) <span class="tok-op">/</span> BLOCK_SIZE;
    <span class="tok-kw">if</span> (<span class="tok-op">!</span>UNROLL <span class="tok-op">||</span> num_blocks <span class="tok-op">></span> <span class="tok-num">32</span>) {
        <span class="tok-fn">rms_norm</span>(num_blocks);
    } <span class="tok-kw">else</span> <span class="tok-kw">if</span> (num_blocks <span class="tok-op">></span> <span class="tok-num">16</span>) {
        <span class="tok-fn">rms_norm</span>(<span class="tok-num">32</span>);
    } <span class="tok-kw">else</span> <span class="tok-kw">if</span> (num_blocks <span class="tok-op">></span> <span class="tok-num">12</span>) {
        <span class="tok-fn">rms_norm</span>(<span class="tok-num">16</span>);
    } <span class="tok-kw">else</span> <span class="tok-kw">if</span> (num_blocks <span class="tok-op">></span> <span class="tok-num">10</span>) {
        <span class="tok-fn">rms_norm</span>(<span class="tok-num">12</span>);
    } <span class="tok-kw">else</span> <span class="tok-kw">if</span> (num_blocks <span class="tok-op">></span> <span class="tok-num">8</span>) {
        <span class="tok-fn">rms_norm</span>(<span class="tok-num">10</span>);
    } <span class="tok-kw">else</span> <span class="tok-kw">if</span> (num_blocks <span class="tok-op">></span> <span class="tok-num">4</span>) {
        <span class="tok-fn">rms_norm</span>(<span class="tok-num">8</span>);
    } <span class="tok-kw">else</span> <span class="tok-kw">if</span> (num_blocks <span class="tok-op">==</span> <span class="tok-num">4</span>) {
        <span class="tok-fn">rms_norm</span>(<span class="tok-num">4</span>);
    } <span class="tok-kw">else</span> <span class="tok-kw">if</span> (num_blocks <span class="tok-op">==</span> <span class="tok-num">3</span>) {
        <span class="tok-fn">rms_norm</span>(<span class="tok-num">3</span>);
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Per-row reduction; Vulkan multi-pass + OpenCL variants.

**Annotations:**

- Vulkan partials shader = multi-pass reduction for long rows.- OpenCL rms_norm/l2_norm/group_norm family.- Not checked: full bodies.
