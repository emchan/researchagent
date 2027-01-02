# GeGLU / SiLU / GLU activations [#](#geglu--silu--glu-activations)
Canonical row: [`kernels.md` § GeGLU / SiLU / GLU](docs/kernels.html). Gated activations (silu/gelu/reglu/glu/swiglu) appear as: llama.cpp `unary.cu` (`unary_gated_op_kernel`, `swiglu_oai_kernel`, `swiglu_clamp_kernel`) + WebGPU `glu.wgsl`; vLLM `activation_kernels.cu` (`act_and_mul_kernel`) + Triton (`fused_sigmoid_gate_mul.py`, `activation.py`); Triton `triton_kernels/swiglu.py`; the gate/up/GLU triple fusion in llama.cpp `fusion.cu` (§FUSE-1); and the DeepGEMM SwiGLU-epilogue GEMM (§FUSE-4).

<a id="act-1-llamacpp-cuda-gated-activation-unary_gated_op_kernel-swiglu_oai_kernel-swiglu_clamp_kernel"></a>
## ACT-1. llama.cpp CUDA gated activation (`unary_gated_op_kernel`, `swiglu_oai_kernel`, `swiglu_clamp_kernel`) [#](#act-1-llamacpp-cuda-gated-activation-unary_gated_op_kernel-swiglu_oai_kernel-swiglu_clamp_kernel)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/unary.cu` L307–L360 (`unary_gated_op_kernel`, abridged) + L416–L470 (`swiglu_oai_kernel`) + L486 (`swiglu_clamp_kernel`) + L118 (`unary_op_kernel`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The gated activation kernels compute `dst = silu(gate) * up` (and OAI/clamp variants) elementwise over the gated dimension. `unary_gated_op_kernel` takes two inputs (x, g) and produces the product; `swiglu_oai_kernel` adds alpha/limit clamping (OAI = OpenAI-style clamped SwiGLU); `swiglu_clamp_kernel` is the clamped variant. The host dispatch (`ggml_cuda_op_reglu` L393, `ggml_cuda_op_silu` L229) selects per op. This is the source-present evidence for GLU/SwiGLU/RegLU as elementwise kernels (the fused gate/up/GLU *triple* is §FUSE-1).

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">unary_gated_op_kernel</span>(<span class="tok-kw">const</span> T <span class="tok-op">*</span> x, <span class="tok-kw">const</span> T <span class="tok-op">*</span> g, T <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> k, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> n, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> o0, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> o1) {
    <span class="tok-fn">ggml_cuda_pdl_lc</span>();
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i <span class="tok-op">=</span> <span class="tok-type">int64_t</span>(<span class="tok-kw">blockDim</span>.x)<span class="tok-op">*</span><span class="tok-kw">blockIdx</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;

    <span class="tok-kw">if</span> (i <span class="tok-op">>=</span> k) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-com">// perform base op and multiply with gate (either offset in same tensor or a separate one)</span>
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> j0 <span class="tok-op">=</span> (i <span class="tok-op">/</span> n) <span class="tok-op">*</span> o0 <span class="tok-op">+</span> (i <span class="tok-op">%</span> n);
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> j1 <span class="tok-op">=</span> o0 <span class="tok-op">==</span> o1 <span class="tok-op">?</span> j0 <span class="tok-op">:</span> (i <span class="tok-op">/</span> n) <span class="tok-op">*</span> o1 <span class="tok-op">+</span> (i <span class="tok-op">%</span> n);

    <span class="tok-fn">ggml_cuda_pdl_sync</span>();
    dst[i] <span class="tok-op">=</span> ggml_cuda_cast<span class="tok-op"><</span>T<span class="tok-op">></span>(<span class="tok-fn">op</span>(ggml_cuda_cast<span class="tok-op"><</span><span class="tok-type">float</span><span class="tok-op">></span>(x[j0])) <span class="tok-op">*</span> ggml_cuda_cast<span class="tok-op"><</span><span class="tok-type">float</span><span class="tok-op">></span>(g[j1]));
}

<span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-type">float</span> (<span class="tok-op">*</span>op)(<span class="tok-type">float</span>), <span class="tok-kw">typename</span> T<span class="tok-op">></span>
<span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">unary_gated_cuda</span>(<span class="tok-kw">const</span> T <span class="tok-op">*</span> x, <span class="tok-kw">const</span> T <span class="tok-op">*</span> g, T <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> k, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> n, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> o0, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> o1, <span class="tok-type">cudaStream_t</span> stream) {
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> num_blocks <span class="tok-op">=</span> (k <span class="tok-op">+</span> CUDA_GLU_BLOCK_SIZE <span class="tok-op">-</span> <span class="tok-num">1</span>) <span class="tok-op">/</span> CUDA_GLU_BLOCK_SIZE;
    <span class="tok-kw">const</span> ggml_cuda_kernel_launch_params launch_params <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_kernel_launch_params</span>((<span class="tok-type">dim3</span>)num_blocks, CUDA_GLU_BLOCK_SIZE, <span class="tok-num">0</span>, stream);
    <span class="tok-fn">ggml_cuda_kernel_launch</span>(unary_gated_op_kernel<span class="tok-op"><</span>op, T<span class="tok-op">></span>, launch_params, x, g, dst, k, n, o0, o1);
}

<span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-type">float</span> (<span class="tok-op">*</span>op)(<span class="tok-type">float</span>)<span class="tok-op">></span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Gated activation: silu(gate)*up; elementwise; clamp variants; two-input (gate, up).

**Annotations:**

- `unary_gated_op_kernel(x, g, dst)`: gated product elementwise.- `swiglu_oai_kernel(..., alpha, limit)`: clamped SwiGLU (OAI variant).- Host dispatch selects op (`ggml_cuda_op_silu`, `ggml_cuda_op_reglu`).- Not checked: clamp kernel body.
<a id="act-2-vllm-cuda-activation-act_and_mul_kernel"></a>
## ACT-2. vLLM CUDA activation (`act_and_mul_kernel`) [#](#act-2-vllm-cuda-activation-act_and_mul_kernel)
**Provenance:** vllm @ `81132543` · `csrc/activation_kernels.cu` L110–L180 (`abridged`) · symbol: `act_and_mul_kernel` · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

vLLM's fused activation-and-multiply kernel: computes `act(x_gate) * x_up` in one pass (the "activation + GEMM epilogue" family at the elementwise level). The Triton sibling `vllm/kernels/triton/activation.py` (`_gelu_and_mul_sparse_kernel`) shows a sparse GELU variant with mean/variance normalization inline. Recorded for the CUDA + Triton activation rows.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">act_and_mul_kernel</span>(
    scalar_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> out,          <span class="tok-com">// [..., d]</span>
    <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> input,  <span class="tok-com">// [..., 2, d]</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> d, <span class="tok-kw">const</span> <span class="tok-type">float</span> limit, <span class="tok-kw">const</span> <span class="tok-type">float</span> alpha, <span class="tok-kw">const</span> <span class="tok-type">float</span> beta) {
  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> token_idx <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
  <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> x_ptr <span class="tok-op">=</span> input <span class="tok-op">+</span> token_idx <span class="tok-op">*</span> <span class="tok-num">2</span> <span class="tok-op">*</span> d;
  <span class="tok-kw">const</span> scalar_t<span class="tok-op">*</span> y_ptr <span class="tok-op">=</span> x_ptr <span class="tok-op">+</span> d;
  scalar_t<span class="tok-op">*</span> out_ptr <span class="tok-op">=</span> out <span class="tok-op">+</span> token_idx <span class="tok-op">*</span> d;

  <span class="tok-kw">if</span> <span class="tok-kw">constexpr</span> (use_vec) {
    <span class="tok-kw">using</span> cuda_t <span class="tok-op">=</span> <span class="tok-kw">typename</span> CUDATypeConverter<span class="tok-op"><</span>scalar_t<span class="tok-op">>::</span>Type;
    <span class="tok-kw">using</span> pvec_t <span class="tok-op">=</span> PackedVec<span class="tok-op"><</span>cuda_t, use_256b<span class="tok-op">></span>;

    <span class="tok-kw">const</span> pvec_t<span class="tok-op">*</span> x_vec <span class="tok-op">=</span> <span class="tok-kw">reinterpret_cast</span><span class="tok-op"><</span><span class="tok-kw">const</span> pvec_t<span class="tok-op">*></span>(x_ptr);
    <span class="tok-kw">const</span> pvec_t<span class="tok-op">*</span> y_vec <span class="tok-op">=</span> <span class="tok-kw">reinterpret_cast</span><span class="tok-op"><</span><span class="tok-kw">const</span> pvec_t<span class="tok-op">*></span>(y_ptr);
    pvec_t<span class="tok-op">*</span> out_vec <span class="tok-op">=</span> <span class="tok-kw">reinterpret_cast</span><span class="tok-op"><</span>pvec_t<span class="tok-op">*></span>(out_ptr);
    <span class="tok-kw">const</span> <span class="tok-type">int</span> num_vecs <span class="tok-op">=</span> d <span class="tok-op">/</span> <span class="tok-num">2</span> <span class="tok-op">/</span> pvec_t<span class="tok-op">::</span>NUM_ELTS;

    <span class="tok-kw">for</span> (<span class="tok-type">int</span> i <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x; i <span class="tok-op"><</span> num_vecs; i <span class="tok-op">+=</span> <span class="tok-kw">blockDim</span>.x) {
      pvec_t x, y;
      <span class="tok-kw">if</span> <span class="tok-kw">constexpr</span> (use_256b) {
        <span class="tok-fn">ld256</span>(x, <span class="tok-op">&</span>x_vec[i]);
        <span class="tok-fn">ld256</span>(y, <span class="tok-op">&</span>y_vec[i]);
      } <span class="tok-kw">else</span> {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Fused act+mul; elementwise; CUDA + Triton variants.

**Annotations:**

- `act_and_mul_kernel`: act(gate)*up fused elementwise.- Triton sparse GELU variant normalizes gate inline (mean/var) — source fusion of norm+activation.- Not checked: full bodies.
<a id="act-3-triton-swiglu-triton_kernelsswiglupy"></a>
## ACT-3. Triton SwiGLU (`triton_kernels/swiglu.py`) [#](#act-3-triton-swiglu-triton_kernelsswiglupy)
**Provenance:** triton @ `a75aa4e5` · `python/triton_kernels/triton_kernels/swiglu_details/_swiglu.py` L15–L80 (`abridged`) · symbol: `clip`, swiglu kernel · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The `triton_kernels` SwiGLU with alpha/limit clamping (`clip(x, limit, clip_lower)` at L7). The host wrapper (`swiglu.py` L28/L85) supports routing data (MoE) — the activation can be fused with routing. Recorded for the Triton activation row.

<pre><code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">thread_local_absmax</span><span class="tok-op">(</span>x<span class="tok-op">,</span> BLOCK_SIZE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span> NUM_THREADS<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">)</span><span class="tok-op">:</span>
    <span class="tok-kw">return</span> tl<span class="tok-op">.</span><span class="tok-bi">max</span><span class="tok-op">(</span>tl<span class="tok-op">.</span>reshape<span class="tok-op">(</span>tl<span class="tok-op">.</span><span class="tok-bi">abs</span><span class="tok-op">(</span>x<span class="tok-op">)</span><span class="tok-op">,</span> <span class="tok-op">[</span>NUM_THREADS<span class="tok-op">,</span> BLOCK_SIZE <span class="tok-op">//</span> NUM_THREADS<span class="tok-op">]</span><span class="tok-op">)</span><span class="tok-op">,</span> axis<span class="tok-op">=</span><span class="tok-num">1</span><span class="tok-op">)</span>

<span class="tok-kw">def</span> <span class="tok-fn">swiglu_repr</span><span class="tok-op">(</span>specialization<span class="tok-op">)</span><span class="tok-op">:</span>
    signature <span class="tok-op">=</span> specialization<span class="tok-op">.</span>signature
    constants <span class="tok-op">=</span> specialization<span class="tok-op">.</span>constants
    convert_dtype <span class="tok-op">=</span> <span class="tok-kw">lambda</span> dtype<span class="tok-op">:</span> <span class="tok-str">"mxfp4"</span> <span class="tok-kw">if</span> <span class="tok-str">"u8"</span> <span class="tok-kw">in</span> dtype <span class="tok-kw">else</span> dtype
    dtypes <span class="tok-op">=</span> <span class="tok-str">"x"</span><span class="tok-op">.</span>join<span class="tok-op">(</span><span class="tok-op">[</span>convert_dtype<span class="tok-op">(</span>f"<span class="tok-op">{</span>signature<span class="tok-op">[</span>i<span class="tok-op">]</span><span class="tok-op">[</span><span class="tok-num">1</span><span class="tok-op">:</span><span class="tok-op">]</span><span class="tok-op">}</span>"<span class="tok-op">)</span> <span class="tok-kw">for</span> i <span class="tok-kw">in</span> <span class="tok-op">[</span><span class="tok-str">"Out"</span><span class="tok-op">,</span> <span class="tok-str">"A"</span><span class="tok-op">]</span><span class="tok-op">]</span><span class="tok-op">)</span>
    blocks <span class="tok-op">=</span> <span class="tok-str">"x"</span><span class="tok-op">.</span>join<span class="tok-op">(</span><span class="tok-op">[</span>f"<span class="tok-op">{</span>constants<span class="tok-op">[</span>i<span class="tok-op">]</span><span class="tok-op">}</span>" <span class="tok-kw">for</span> i <span class="tok-kw">in</span> <span class="tok-op">[</span><span class="tok-str">"BLOCK_M"</span><span class="tok-op">,</span> <span class="tok-str">"BLOCK_N"</span><span class="tok-op">]</span><span class="tok-op">]</span><span class="tok-op">)</span>
    <span class="tok-kw">return</span> f"_swiglu_<span class="tok-op">{</span>dtypes<span class="tok-op">}</span>_<span class="tok-op">{</span>blocks<span class="tok-op">}</span>"

<span class="tok-kw">def</span> <span class="tok-fn">swiglu_launch_metadata</span><span class="tok-op">(</span>grid<span class="tok-op">,</span> kernel<span class="tok-op">,</span> args<span class="tok-op">)</span><span class="tok-op">:</span>
    M<span class="tok-op">,</span> N <span class="tok-op">=</span> args<span class="tok-op">[</span><span class="tok-str">"M"</span><span class="tok-op">]</span><span class="tok-op">,</span> args<span class="tok-op">[</span><span class="tok-str">"N"</span><span class="tok-op">]</span>
    ret <span class="tok-op">=</span> <span class="tok-bi">dict</span><span class="tok-op">(</span><span class="tok-op">)</span>
    ret<span class="tok-op">[</span><span class="tok-str">"name"</span><span class="tok-op">]</span> <span class="tok-op">=</span> f"<span class="tok-op">{</span>kernel<span class="tok-op">.</span>name<span class="tok-op">}</span> [M = <span class="tok-op">{</span>M<span class="tok-op">}</span>, N = <span class="tok-op">{</span>N<span class="tok-op">}</span>]"
    A<span class="tok-op">,</span> Out <span class="tok-op">=</span> args<span class="tok-op">[</span><span class="tok-str">"A"</span><span class="tok-op">]</span><span class="tok-op">,</span> args<span class="tok-op">[</span><span class="tok-str">"Out"</span><span class="tok-op">]</span>
    ret<span class="tok-op">[</span><span class="tok-str">"bytes"</span><span class="tok-op">]</span> <span class="tok-op">=</span> Out<span class="tok-op">.</span>numel<span class="tok-op">(</span><span class="tok-op">)</span> <span class="tok-op">*</span> Out<span class="tok-op">.</span>element_size<span class="tok-op">(</span><span class="tok-op">)</span> <span class="tok-op">+</span> A<span class="tok-op">.</span>numel<span class="tok-op">(</span><span class="tok-op">)</span> <span class="tok-op">*</span> A<span class="tok-op">.</span>element_size<span class="tok-op">(</span><span class="tok-op">)</span>
    <span class="tok-kw">return</span> ret

<span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** SwiGLU; clamped; Triton; MoE-routing aware.

**Annotations:**

- Clamped SwiGLU (`clip` with limit).- Routing-data support (MoE-aware).- Not checked: full body.
<a id="act-4-vllm-triton-fused-sigmoid-gate-mul-fused_sigmoid_gate_mulpy"></a>
## ACT-4. vLLM Triton fused sigmoid gate mul (`fused_sigmoid_gate_mul.py`) [#](#act-4-vllm-triton-fused-sigmoid-gate-mul-fused_sigmoid_gate_mulpy)
**Provenance:** vllm @ `81132543` · `vllm/kernels/triton/fused_sigmoid_gate_mul.py` L11–L42 (`abridged`) · symbol: `_fused_sigmoid_gate_mul_kernel` · license Apache-2.0 · language Triton Python · backend Triton · status verified-source.

A fused sigmoid-gate-multiply kernel (the README long-tail name `fused_sigmoid_gate_mul` is a real source symbol here). Computes `sigmoid(gate) * x` fused. Recorded because the README explicitly lists this name; the fusion is source-present (one kernel).

<pre><code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">_fused_sigmoid_gate_mul_kernel</span><span class="tok-op">(</span>
    x_ptr<span class="tok-op">,</span>
    gate_ptr<span class="tok-op">,</span>
    out_ptr<span class="tok-op">,</span>
    scale_ptr<span class="tok-op">,</span>
    hidden<span class="tok-op">,</span>
    x_stride_t<span class="tok-op">,</span>
    gate_stride_t<span class="tok-op">,</span>
    out_stride_t<span class="tok-op">,</span>
    BLOCK<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    QUANT_FP8<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
<span class="tok-op">)</span><span class="tok-op">:</span>
    row <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">)</span><span class="tok-op">.</span>to<span class="tok-op">(</span>tl<span class="tok-op">.</span>int64<span class="tok-op">)</span>
    offs <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">1</span><span class="tok-op">)</span> <span class="tok-op">*</span> BLOCK <span class="tok-op">+</span> tl<span class="tok-op">.</span>arange<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">,</span> BLOCK<span class="tok-op">)</span>
    mask <span class="tok-op">=</span> offs <span class="tok-op"><</span> hidden

    x <span class="tok-op">=</span> tl<span class="tok-op">.</span>load<span class="tok-op">(</span>x_ptr <span class="tok-op">+</span> row <span class="tok-op">*</span> x_stride_t <span class="tok-op">+</span> offs<span class="tok-op">,</span> mask<span class="tok-op">=</span>mask<span class="tok-op">,</span> other<span class="tok-op">=</span><span class="tok-num">0.0</span><span class="tok-op">)</span>
    g <span class="tok-op">=</span> tl<span class="tok-op">.</span>load<span class="tok-op">(</span>gate_ptr <span class="tok-op">+</span> row <span class="tok-op">*</span> gate_stride_t <span class="tok-op">+</span> offs<span class="tok-op">,</span> mask<span class="tok-op">=</span>mask<span class="tok-op">,</span> other<span class="tok-op">=</span><span class="tok-num">0.0</span><span class="tok-op">)</span>
    out <span class="tok-op">=</span> x<span class="tok-op">.</span>to<span class="tok-op">(</span>tl<span class="tok-op">.</span>float32<span class="tok-op">)</span> <span class="tok-op">*</span> tl<span class="tok-op">.</span>sigmoid<span class="tok-op">(</span>g<span class="tok-op">.</span>to<span class="tok-op">(</span>tl<span class="tok-op">.</span>float32<span class="tok-op">)</span><span class="tok-op">)</span>
    <span class="tok-kw">if</span> QUANT_FP8<span class="tok-op">:</span>
        <span class="tok-com"># Static FP8 from the rounded product, like scaled_fp8_quant.</span>
        out <span class="tok-op">=</span> out<span class="tok-op">.</span>to<span class="tok-op">(</span>x_ptr<span class="tok-op">.</span>dtype<span class="tok-op">.</span>element_ty<span class="tok-op">)</span><span class="tok-op">.</span>to<span class="tok-op">(</span>tl<span class="tok-op">.</span>float32<span class="tok-op">)</span>
        out <span class="tok-op">=</span> tl<span class="tok-op">.</span>clamp<span class="tok-op">(</span>out <span class="tok-op">*</span> tl<span class="tok-op">.</span>math<span class="tok-op">.</span>div_rn<span class="tok-op">(</span><span class="tok-num">1.0</span><span class="tok-op">,</span> tl<span class="tok-op">.</span>load<span class="tok-op">(</span>scale_ptr<span class="tok-op">)</span><span class="tok-op">)</span><span class="tok-op">,</span> <span class="tok-op">-</span><span class="tok-num">448.0</span><span class="tok-op">,</span> <span class="tok-num">448.0</span><span class="tok-op">)</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** Fused sigmoid gate mul; Triton; elementwise.

**Annotations:**

- Single fused kernel: sigmoid(gate)*x.- Source-present fusion (not name-inferred).
<a id="act-5-llamacpp-webgpu-glu--metal-unary"></a>
## ACT-5. llama.cpp WebGPU GLU + Metal unary [#](#act-5-llamacpp-webgpu-glu--metal-unary)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/glu.wgsl` + `ggml/src/ggml-metal/kernels/unary.metal` (inventory; not excerpted — `not-checked`) · license MIT · languages WGSL / Metal · backends WebGPU / Metal · status verified-source (files exist); bodies not excerpted.

The WebGPU `glu.wgsl` and Metal `unary.metal` carry the gated/unary activation family for those backends. Recorded as inventory evidence; kernels.md records `glu.wgsl`, `unary.wgsl` under WebGPU GeGLU/SiLU.

*No code block — see notes.*

**Family fields:** Gated activation; WebGPU + Metal.

**Annotations:**

- Inventory is the evidence.- Not checked: bodies.
