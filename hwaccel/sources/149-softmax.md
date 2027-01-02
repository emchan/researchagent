# Softmax [#](#softmax)
Canonical row: [`kernels.md` § Softmax](docs/kernels.html). Numerically stable max + exp + reduction + normalization, masked/scaled/causal variants, fused softmax+top-k. Source-present across CUDA, SYCL, Vulkan, OpenCL, Metal, WebGPU, Triton, and PyTorch CUDA (`SoftMax.cu`).

<a id="sm-1-llamacpp-cuda-softmax-soft_max_f32--parallel-variant"></a>
## SM-1. llama.cpp CUDA softmax (`soft_max_f32` + parallel variant) [#](#sm-1-llamacpp-cuda-softmax-soft_max_f32--parallel-variant)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/softmax.cu` L55–L147 (`soft_max_f32`, abridged) + L148 (`soft_max_f32_short`) + L423 (`soft_max_f32_parallelize_cols`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Three softmax kernels: `soft_max_f32` (main), `soft_max_f32_short` (short rows), `soft_max_f32_parallelize_cols` (long rows split across columns). The numerically stable recurrence (running max, then exp-sum, then normalize) is the same family as the attention online softmax. The SYCL twin (`softmax.cpp`) and WebGPU `soft_max.wgsl` (§SM-5) mirror it.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">soft_max_f32</span>(
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> x, <span class="tok-kw">const</span> T <span class="tok-op">*</span> mask, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> sinks, <span class="tok-type">float</span> <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> soft_max_params p) {
    <span class="tok-kw">const</span> <span class="tok-type">int</span> ncols <span class="tok-op">=</span> ncols_template <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">?</span> p.ncols <span class="tok-op">:</span> ncols_template;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> tid  <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;

    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i03 <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.z;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i02 <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i01 <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;

    <span class="tok-com">//TODO: noncontigous inputs/outputs</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> rowx <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">+</span> <span class="tok-kw">blockIdx</span>.y <span class="tok-op">*</span> <span class="tok-kw">gridDim</span>.x <span class="tok-op">+</span> <span class="tok-kw">blockIdx</span>.z <span class="tok-op">*</span> <span class="tok-kw">gridDim</span>.x <span class="tok-op">*</span> <span class="tok-kw">gridDim</span>.y;

    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i11 <span class="tok-op">=</span> i01;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i12 <span class="tok-op">=</span> i02 <span class="tok-op">%</span> p.ne12;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i13 <span class="tok-op">=</span> i03 <span class="tok-op">%</span> p.ne13;

    x    <span class="tok-op">+=</span> <span class="tok-type">int64_t</span>(rowx)<span class="tok-op">*</span>ncols;
    mask <span class="tok-op">+=</span> (i11<span class="tok-op">*</span>p.nb11 <span class="tok-op">+</span> i12<span class="tok-op">*</span>p.nb12 <span class="tok-op">+</span> i13<span class="tok-op">*</span>p.nb13) <span class="tok-op">/</span> <span class="tok-kw">sizeof</span>(T) <span class="tok-op">*</span> (mask <span class="tok-op">!=</span> <span class="tok-kw">nullptr</span>);
    dst  <span class="tok-op">+=</span> <span class="tok-type">int64_t</span>(rowx)<span class="tok-op">*</span>ncols;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> block_size <span class="tok-op">=</span> block_size_template <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">?</span> <span class="tok-kw">blockDim</span>.x <span class="tok-op">:</span> block_size_template;

    <span class="tok-kw">const</span> <span class="tok-type">float</span> slope <span class="tok-op">=</span> <span class="tok-fn">get_alibi_slope</span>(p.max_bias, i02, p.n_head_log2, p.m0, p.m1);
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Row softmax; max+exp+sum+normalize; row-length variants.

**Annotations:**

- Numerically stable: max subtraction before exp.- Three variants for row-length regimes.- Not checked: backward kernel (`soft_max_back_f32` L370).
<a id="sm-2-pytorch-cuda-softmax-softmaxcu--cunn_softmaxforward"></a>
## SM-2. PyTorch CUDA softmax (`SoftMax.cu` — `cunn_SoftMaxForward`) [#](#sm-2-pytorch-cuda-softmax-softmaxcu--cunn_softmaxforward)
**Provenance:** pytorch @ `80de7d11` · `aten/src/ATen/native/cuda/SoftMax.cu` L762–L830 (`abridged`) · symbol: `cunn_SoftMaxForward` · license BSD-style · language CUDA C++ · backend CUDA · status verified-source, abridged.

PyTorch's hand-written CUDA softmax (one block per batch sample, shared-memory reduction). The `PersistentSoftmax.cuh` header holds the persistent variant. This is the framework-level softmax that torch.softmax/torch.nn.Softmax dispatch to on CUDA; the attention online softmax (ATT-1) is a different, fused-into-attention implementation.

<pre><code><span class="tok-fn">cunn_SoftMaxForward</span>(outscalar_t <span class="tok-op">*</span>output, <span class="tok-kw">const</span> scalar_t <span class="tok-op">*</span>input, <span class="tok-type">int</span> classes)
{
  <span class="tok-kw">extern</span> <span class="tok-kw">__shared__</span> <span class="tok-type">unsigned</span> <span class="tok-type">char</span> smem[];
  <span class="tok-kw">auto</span> sdata <span class="tok-op">=</span> <span class="tok-kw">reinterpret_cast</span><span class="tok-op"><</span>accscalar_t<span class="tok-op">*></span>(smem);

  <span class="tok-com">// forward pointers to batch[blockIdx.x]</span>
  <span class="tok-com">// each block handles a sample in the mini-batch</span>
  input <span class="tok-op">+=</span> <span class="tok-kw">static_cast</span><span class="tok-op"><</span><span class="tok-type">int64_t</span><span class="tok-op">></span>(<span class="tok-kw">blockIdx</span>.x) <span class="tok-op">*</span> classes;
  output <span class="tok-op">+=</span> <span class="tok-kw">static_cast</span><span class="tok-op"><</span><span class="tok-type">int64_t</span><span class="tok-op">></span>(<span class="tok-kw">blockIdx</span>.x) <span class="tok-op">*</span> classes;

  <span class="tok-kw">const</span> <span class="tok-type">int</span> shift <span class="tok-op">=</span> ((<span class="tok-type">uint64_t</span>)input) <span class="tok-op">%</span> ALIGN_BYTES <span class="tok-op">/</span> <span class="tok-kw">sizeof</span>(scalar_t);
  <span class="tok-kw">const</span> <span class="tok-type">int</span> output_shift <span class="tok-op">=</span> ((<span class="tok-type">uint64_t</span>)output) <span class="tok-op">%</span> ALIGN_BYTES <span class="tok-op">/</span> <span class="tok-kw">sizeof</span>(outscalar_t);

  <span class="tok-com">// find the max</span>
  accscalar_t threadMax <span class="tok-op">=</span> ilpReduce<span class="tok-op"><</span>MaxFloat, ILP, scalar_t, accscalar_t<span class="tok-op">></span>(
    shift, input, classes, MaxFloat<span class="tok-op"><</span>scalar_t, accscalar_t<span class="tok-op">></span>(), std<span class="tok-op">::</span>numeric_limits<span class="tok-op"><</span>accscalar_t<span class="tok-op">>::</span><span class="tok-fn">lowest</span>());
  accscalar_t max_k <span class="tok-op">=</span> blockReduceWarp<span class="tok-op"><</span>Max, accscalar_t<span class="tok-op">></span>(sdata, threadMax,
    Max<span class="tok-op"><</span>accscalar_t<span class="tok-op">></span>(), std<span class="tok-op">::</span>numeric_limits<span class="tok-op"><</span>accscalar_t<span class="tok-op">>::</span><span class="tok-fn">lowest</span>());

  <span class="tok-com">// reduce all values</span>
  accscalar_t threadExp <span class="tok-op">=</span> ilpReduce<span class="tok-op"><</span>SumExpFloat, ILP, scalar_t, accscalar_t<span class="tok-op">></span>(
    shift, input, classes, SumExpFloat<span class="tok-op"><</span>scalar_t, accscalar_t<span class="tok-op">></span>(max_k), <span class="tok-kw">static_cast</span><span class="tok-op"><</span>accscalar_t<span class="tok-op">></span>(<span class="tok-num">0</span>));
  accscalar_t sumAll <span class="tok-op">=</span> blockReduceWarp<span class="tok-op"><</span>Add, accscalar_t<span class="tok-op">></span>(sdata, threadExp,
    Add<span class="tok-op"><</span>accscalar_t<span class="tok-op">></span>(), <span class="tok-kw">static_cast</span><span class="tok-op"><</span>accscalar_t<span class="tok-op">></span>(<span class="tok-num">0</span>));
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Row softmax; block-per-sample; shared-memory reduction.

**Annotations:**

- One block per sample; shared-memory tree reduction.- Distinct from attention online softmax (separate code path).- Not checked: dispatch/ILP variants.
<a id="sm-3-triton-reduce-softmax-path-triton_kernelsreducepy"></a>
## SM-3. Triton reduce (softmax path, `triton_kernels/reduce.py`) [#](#sm-3-triton-reduce-softmax-path-triton_kernelsreducepy)
**Provenance:** triton @ `a75aa4e5` · `python/triton_kernels/triton_kernels/reduce.py` L349–L430 (`_reduce_forward_inner`, abridged) · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The `triton_kernels` reduce machinery implements softmax (and sum/mean/max) reductions with configurable opt flags (the `_select_reduce_forward_config` host side picks block sizes). kernels.md records the softmax path under Triton. The `_create_row_idxs` kernel (L237) supports masked row reduction.

<code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit<span class="tok-op">(</span>noinline<span class="tok-op">=</span><span class="tok-kw">True</span><span class="tok-op">)</span>
<span class="tok-kw">def</span> <span class="tok-fn">_reduce_forward_inner</span><span class="tok-op">(</span>pid_s0<span class="tok-op">,</span> pid_s1<span class="tok-op">,</span>
                          args<span class="tok-op">,</span>
                          BLOCK_S0<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
                          USE_STATIC_LOOP<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
                          LIMIT<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">)</span><span class="tok-op">:</span>
    X <span class="tok-op">=</span> args<span class="tok-op">.</span>X
    stride_xr <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_xr
    stride_x0 <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_x0
    stride_x1 <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_x1
    XMx <span class="tok-op">=</span> args<span class="tok-op">.</span>XMx
    stride_xmxr <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_xmxr
    stride_xmx0 <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_xmx0
    stride_xmx1 <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_xmx1
    Y <span class="tok-op">=</span> args<span class="tok-op">.</span>Y
    stride_y0 <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_y0
    stride_y1 <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_y1
    YMx <span class="tok-op">=</span> args<span class="tok-op">.</span>YMx
    stride_ymx0 <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_ymx0
    stride_ymx1 <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_ymx1
    Mask <span class="tok-op">=</span> args<span class="tok-op">.</span>Mask
    stride_mr <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_mr
    stride_m0 <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_m0
    stride_m1 <span class="tok-op">=</span> args<span class="tok-op">.</span>stride_m1
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** Row reduction; Triton; softmax/sum/mean; masked.

**Annotations:**

- Configurable reduction (softmax/sum/mean) via opt flags.- Masked row reduction support.- Not checked: full config logic.
<a id="sm-4-llamacpp-sycl-softmax-softmaxcpp"></a>
## SM-4. llama.cpp SYCL softmax (`softmax.cpp`) [#](#sm-4-llamacpp-sycl-softmax-softmaxcpp)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/softmax.cpp` L1–L60 (`abridged`) · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

SYCL softmax mirroring the CUDA family. Recorded for cross-backend equivalence.

<pre><code><span class="tok-pre">#include</span> <span class="tok-str">"softmax.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cstdint<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>utility<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cmath<span class="tok-op">></span>

<span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-kw">typename</span> T<span class="tok-op">></span> <span class="tok-kw">static</span> __dpct_inline__ <span class="tok-type">float</span> <span class="tok-fn">t2f32</span>(T val) {
    <span class="tok-kw">return</span> (<span class="tok-type">float</span>) val;
}

<span class="tok-kw">template</span> <span class="tok-op"><></span> <span class="tok-type">float</span> __dpct_inline__ t2f32<span class="tok-op"><</span>sycl<span class="tok-op">::</span><span class="tok-type">half</span><span class="tok-op">></span>(sycl<span class="tok-op">::</span><span class="tok-type">half</span> val) {
  <span class="tok-kw">return</span> sycl<span class="tok-op">::</span>vec<span class="tok-op"><</span>sycl<span class="tok-op">::</span><span class="tok-type">half</span>, <span class="tok-num">1</span><span class="tok-op">></span>(val)
      .convert<span class="tok-op"><</span><span class="tok-type">float</span>, sycl<span class="tok-op">::</span>rounding_mode<span class="tok-op">::</span>automatic<span class="tok-op">></span>()[<span class="tok-num">0</span>];
}

<span class="tok-kw">struct</span> soft_max_params {

    <span class="tok-type">int64_t</span> nheads;
    <span class="tok-type">uint32_t</span> n_head_log2;
    <span class="tok-type">int64_t</span> ncols;
    <span class="tok-type">int64_t</span> nrows_x;
    <span class="tok-type">int64_t</span> nrows_y;
    <span class="tok-type">int64_t</span> ne00;
    <span class="tok-type">int64_t</span> ne01;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As SM-1; SYCL.

**Annotations:**

- Mirror of SM-1.- Not checked: full body.
<a id="sm-5-llamacpp-webgpu--metal--vulkan--opencl-softmax"></a>
## SM-5. llama.cpp WebGPU + Metal + Vulkan + OpenCL softmax [#](#sm-5-llamacpp-webgpu--metal--vulkan--opencl-softmax)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/soft_max.wgsl` L80–L140 + `ggml/src/ggml-metal/kernels/softmax.metal` L3–L108 + `ggml/src/ggml-vulkan/vulkan-shaders/soft_max.comp` L174–L195 + `soft_max_large_common.glsl` + `ggml/src/ggml-opencl/kernels/softmax_f32.cl` L24–L75 (`abridged`) · license MIT · languages WGSL/Metal/SPIR-V/OpenCL · backends WebGPU/Metal/Vulkan/OpenCL · status verified-source, abridged.

Four backends, one algorithm: numerically stable row softmax with workgroup reduction. The Vulkan `soft_max_large_common.glsl` holds the large-row reduction; the Metal `softmax.metal` has a second kernel (L109+, likely backward or large variant). kernels.md records all four under softmax.

<pre><code><span class="tok-kw">fn</span> <span class="tok-fn">inter_value</span>(i<span class="tok-op">:</span> <span class="tok-type">u32</span>) <span class="tok-op">-></span> <span class="tok-type">f32</span> {
    <span class="tok-kw">return</span> src[i];
}
<span class="tok-kw">fn</span> <span class="tok-fn">update</span>(i<span class="tok-op">:</span> <span class="tok-type">u32</span>, val<span class="tok-op">:</span> <span class="tok-type">f32</span>) {
    src[i] <span class="tok-op">=</span> val;
}

<span class="tok-pre">#else</span>
<span class="tok-kw">fn</span> <span class="tok-fn">inter_value</span>(i<span class="tok-op">:</span> <span class="tok-type">u32</span>) <span class="tok-op">-></span> <span class="tok-type">f32</span> {
    <span class="tok-kw">return</span> dst[i];
}
<span class="tok-kw">fn</span> <span class="tok-fn">update</span>(i<span class="tok-op">:</span> <span class="tok-type">u32</span>, val<span class="tok-op">:</span> <span class="tok-type">f32</span>) {
    dst[i] <span class="tok-op">=</span> val;
}
<span class="tok-pre">#endif</span>

<span class="tok-pre">#ifdef</span> HAS_MASK
<span class="tok-kw">fn</span> <span class="tok-fn">mask_val</span>(i<span class="tok-op">:</span> <span class="tok-type">u32</span>) <span class="tok-op">-></span> <span class="tok-type">f32</span> {
    <span class="tok-kw">return</span> <span class="tok-type">f32</span>(mask[i]);
}

<span class="tok-pre">#else</span>
<span class="tok-kw">fn</span> <span class="tok-fn">mask_val</span>(i<span class="tok-op">:</span> <span class="tok-type">u32</span>) <span class="tok-op">-></span> <span class="tok-type">f32</span> {
    <span class="tok-kw">return</span> <span class="tok-num">0.0</span>;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As SM-1; four backends.

**Annotations:**

- Workgroup reduction in all four; max+exp+sum+normalize.- Vulkan large-row common include.- Not checked: full bodies.
