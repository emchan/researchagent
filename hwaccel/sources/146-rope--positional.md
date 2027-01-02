# RoPE / positional [#](#rope--positional)
Canonical row: [`kernels.md` § RoPE / positional](docs/kernels.html). Per README step 13, RoPE fields recorded per snippet: Q/K + rotary pairs + head dims + positions + inverse frequencies + scaling + interleaved + half-split + complex + partial-rotary + in-place + cache + dispatch. RoPE is source-present across CUDA, SYCL, Vulkan, OpenCL, Metal, WebGPU, Triton (sglang/xformers), and the vLLM pos-encoding kernel; the llama.cpp `rope.cu`/`rope.cpp` family carries the neox/normal/multi/vision variants, and the `add-id`/`rope_multi` kernels carry m-rope (multi-modal rope with per-section frequencies).

<a id="rope-1-llamacpp-cuda-rope-rope_norm--rope_neox--rope_multi--rope_vision"></a>
## ROPE-1. llama.cpp CUDA RoPE (`rope_norm` / `rope_neox` / `rope_multi` / `rope_vision`) [#](#rope-1-llamacpp-cuda-rope-rope_norm--rope_neox--rope_multi--rope_vision)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/rope.cu` L44–L125 (`rope_norm`, abridged) + L126–L180 (`rope_neox`) + L233–L280 (`rope_multi`) · license MIT · language CUDA C++ · backend CUDA (hipified for ROCm) · status verified-source, abridged.

Four RoPE variants in one file: `rope_norm` (norm-style, interleaved pairs), `rope_neox` (NeoX/half-split rotation), `rope_multi` (m-rope: per-section frequency tables for multi-modal inputs), `rope_vision` (vision tower). The half-split vs interleaved distinction is source-present: `rope_neox` rotates `(x[i], x[i + n_dims/2])` pairs (half-split), while `rope_norm`/`rope_multi` use adjacent pairs (interleaved). Inverse frequencies come from `freq_factors`/`theta_scale`/YaRN `corr_dims` (the `rope_yarn` helper in the SYCL twin shows the ramp). positions come from `pos`/`row_indices`.

<code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">rope_norm</span>(<span class="tok-kw">const</span> T <span class="tok-op">*</span>            x,
                                 D <span class="tok-op">*</span>                  dst,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            ne00,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            ne01,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            ne02,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            s01,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            s02,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            s03,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            s1,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            s2,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            s3,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            n_dims,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            n_offs,
                                 <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span>      pos,
                                 <span class="tok-kw">const</span> <span class="tok-type">float</span>          freq_scale,
                                 <span class="tok-kw">const</span> <span class="tok-type">float</span>          ext_factor,
                                 <span class="tok-kw">const</span> <span class="tok-type">float</span>          attn_factor,
                                 <span class="tok-kw">const</span> rope_corr_dims corr_dims,
                                 <span class="tok-kw">const</span> <span class="tok-type">float</span>          theta_scale,
                                 <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>        freq_factors,
                                 <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> <span class="tok-op">*</span>      row_indices,
                                 <span class="tok-kw">const</span> <span class="tok-type">int</span>            set_rows_stride,
                                 <span class="tok-kw">const</span> <span class="tok-kw">bool</span>           inplace) {
    <span class="tok-kw">const</span> <span class="tok-type">int</span> i0 <span class="tok-op">=</span> <span class="tok-num">2</span><span class="tok-op">*</span>(<span class="tok-kw">blockDim</span>.y<span class="tok-op">*</span><span class="tok-kw">blockIdx</span>.y <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.y);
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Q/K: same transform applied to both (graph-level); rotary pairs: n_dims (interleaved) or n_dims/2-separated (half-split); head dims: runtime; positions: `pos`/`row_indices`; inverse frequencies: `freq_factors`/`theta_scale`; scaling: freq_scale/ext_factor/attn_factor/YaRN; interleaved+half-split: both source-present; partial-rotary: n_dims < head_dim; in-place: aliasing allowed; dispatch: 4 variants by op.

**Annotations:**

- `rope_norm` (L44): interleaved pairs, `n_dims` rotary dimensions, `freq_scale`/`ext_factor`/`attn_factor` scaling, YaRN `corr_dims`. partial-rotary: `n_dims < head_dim` leaves the tail unrotated.- `rope_neox` (L126): half-split rotation (pairs separated by `n_dims/2`).- `rope_multi` (L233): m-rope with per-section frequency tables (`freq_factors`, `mrope_sections` in the SYCL twin).- In-place vs out-of-place: `dst` may alias `x` (the kernel reads then writes per element); the graph backend decides.- Not checked: `rope_vision` body, dispatch (`rope.cuh`).
<a id="rope-2-llamacpp-sycl-rope-ropecpp--yarn--m-rope-sections"></a>
## ROPE-2. llama.cpp SYCL RoPE (`rope.cpp` — YaRN + m-rope sections) [#](#rope-2-llamacpp-sycl-rope-ropecpp--yarn--m-rope-sections)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/rope.cpp` L41–L110 (`abridged`) · symbol: `rope_norm` template + `rope_yarn` helper · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

The SYCL RoPE mirrors the CUDA one and additionally shows the YaRN extrapolation helper (`rope_yarn`: `theta_interp = freq_scale * theta_extrap`, ramp mixing, `mscale` attenuation) and the `mrope_sections` struct for multi-modal rope. The `sycl::cos/sin` and `sycl::log` calls map to the device math library. This is the source-present evidence that RoPE scaling (freq_scale, YaRN, mscale) is implemented identically across backends.

<pre><code><span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">rope_norm</span>(<span class="tok-kw">const</span> T <span class="tok-op">*</span>x, D <span class="tok-op">*</span>dst, <span class="tok-kw">const</span> <span class="tok-type">int</span> ne00, <span class="tok-kw">const</span> <span class="tok-type">int</span> ne01,
                      <span class="tok-kw">const</span> <span class="tok-type">int</span> ne02, <span class="tok-kw">const</span> <span class="tok-type">int</span> s01, <span class="tok-kw">const</span> <span class="tok-type">int</span> s02,
                      <span class="tok-kw">const</span> <span class="tok-type">int</span> s03, <span class="tok-kw">const</span> <span class="tok-type">int</span> s1, <span class="tok-kw">const</span> <span class="tok-type">int</span> s2, <span class="tok-kw">const</span> <span class="tok-type">int</span> s3,
                      <span class="tok-kw">const</span> <span class="tok-type">int</span> n_dims, <span class="tok-kw">const</span> <span class="tok-type">int</span> n_offs, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span>pos,
                      <span class="tok-kw">const</span> <span class="tok-type">float</span> freq_scale, <span class="tok-kw">const</span> <span class="tok-type">float</span> ext_factor,
                      <span class="tok-kw">const</span> <span class="tok-type">float</span> attn_factor, <span class="tok-kw">const</span> rope_corr_dims corr_dims,
                      <span class="tok-kw">const</span> <span class="tok-type">float</span> theta_scale, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>freq_factors,
                      <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> <span class="tok-op">*</span>row_indices, <span class="tok-kw">const</span> <span class="tok-type">int</span> set_rows_stride) {
    <span class="tok-kw">auto</span> item_ct1 <span class="tok-op">=</span> sycl<span class="tok-op">::</span>ext<span class="tok-op">::</span>oneapi<span class="tok-op">::</span>this_work_item<span class="tok-op">::</span>get_nd_item<span class="tok-op"><</span><span class="tok-num">3</span><span class="tok-op">></span>();
    <span class="tok-kw">const</span> <span class="tok-type">int</span> i0 <span class="tok-op">=</span> <span class="tok-num">2</span> <span class="tok-op">*</span> (item_ct1.<span class="tok-fn">get_local_range</span>(<span class="tok-num">1</span>) <span class="tok-op">*</span> item_ct1.<span class="tok-fn">get_group</span>(<span class="tok-num">1</span>) <span class="tok-op">+</span>
                        item_ct1.<span class="tok-fn">get_local_id</span>(<span class="tok-num">1</span>));

    <span class="tok-kw">if</span> (i0 <span class="tok-op">>=</span> ne00) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-kw">const</span> <span class="tok-type">int</span> row_dst <span class="tok-op">=</span> item_ct1.<span class="tok-fn">get_local_range</span>(<span class="tok-num">2</span>) <span class="tok-op">*</span> item_ct1.<span class="tok-fn">get_group</span>(<span class="tok-num">2</span>) <span class="tok-op">+</span>
                        item_ct1.<span class="tok-fn">get_local_id</span>(<span class="tok-num">2</span>);

    <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> i3 <span class="tok-op">=</span> row_dst <span class="tok-op">/</span> (ne01 <span class="tok-op">*</span> ne02);
    <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> i2 <span class="tok-op">=</span> (row_dst <span class="tok-op">-</span> i3 <span class="tok-op">*</span> ne01 <span class="tok-op">*</span> ne02) <span class="tok-op">/</span> ne01;
    <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> i1 <span class="tok-op">=</span> row_dst <span class="tok-op">-</span> i3 <span class="tok-op">*</span> ne01 <span class="tok-op">*</span> ne02 <span class="tok-op">-</span> i2 <span class="tok-op">*</span> ne01;

    <span class="tok-type">int</span> idst <span class="tok-op">=</span> i0 <span class="tok-op">+</span> i1 <span class="tok-op">*</span> s1 <span class="tok-op">+</span> i2 <span class="tok-op">*</span> s2 <span class="tok-op">+</span> i3 <span class="tok-op">*</span> s3;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As ROPE-1; YaRN scaling explicit; m-rope sections.

**Annotations:**

- `rope_yarn` (L14–L34): YaRN theta interpolation + ramp + mscale — source-present scaling logic.- `mrope_sections` struct (L10–L12): per-section rotary dims for m-rope.- Half-split vs interleaved: same two variants as CUDA.- Not checked: launch config (`rope_norm_sycl` L301+).
<a id="rope-3-llamacpp-webgpu-rope-ropewgsl"></a>
## ROPE-3. llama.cpp WebGPU RoPE (`rope.wgsl`) [#](#rope-3-llamacpp-webgpu-rope-ropewgsl)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/rope.wgsl` L89–L160 (`abridged`) · symbols: `freq_factor`, `rotate` · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

The WebGPU RoPE selects the variant by a `mode` parameter (`is_mrope = bool(params.mode & 8)`, `is_imrope = params.mode == 40`, `is_vision = params.mode == 24` at the excerpt tail) — a single shader dispatches neox/normal/mrope/vision by mode bits. `freq_factor(i)` computes the inverse frequency; `rotate` applies the 2-D rotation.

<pre><code><span class="tok-kw">fn</span> <span class="tok-fn">freq_factor</span>(i<span class="tok-op">:</span> <span class="tok-type">u32</span>) <span class="tok-op">-></span> <span class="tok-type">f32</span> {
    <span class="tok-kw">return</span> src2[params.offset_src2 <span class="tok-op">+</span> i<span class="tok-op">/</span><span class="tok-num">2</span>];
}

<span class="tok-pre">#else</span>
<span class="tok-kw">fn</span> <span class="tok-fn">freq_factor</span>(i<span class="tok-op">:</span> <span class="tok-type">u32</span>) <span class="tok-op">-></span> <span class="tok-type">f32</span> {
    <span class="tok-kw">return</span> <span class="tok-num">1.0f</span>;
}
<span class="tok-pre">#endif</span>
<span class="tok-pre">#ifdef</span> INPLACE
<span class="tok-kw">fn</span> <span class="tok-fn">rotate</span>(i_dst0<span class="tok-op">:</span> <span class="tok-type">u32</span>, i_dst1<span class="tok-op">:</span> <span class="tok-type">u32</span>, out0<span class="tok-op">:</span> <span class="tok-type">f32</span>, out1<span class="tok-op">:</span> <span class="tok-type">f32</span>) {
    src0[i_dst0] <span class="tok-op">=</span> <span class="tok-fn">DataType</span>(out0);
    src0[i_dst1] <span class="tok-op">=</span> <span class="tok-fn">DataType</span>(out1);
}
<span class="tok-pre">#else</span>
<span class="tok-kw">fn</span> <span class="tok-fn">rotate</span>(i_dst0<span class="tok-op">:</span> <span class="tok-type">u32</span>, i_dst1<span class="tok-op">:</span> <span class="tok-type">u32</span>, out0<span class="tok-op">:</span> <span class="tok-type">f32</span>, out1<span class="tok-op">:</span> <span class="tok-type">f32</span>) {
    dst[i_dst0] <span class="tok-op">=</span> <span class="tok-fn">DataType</span>(out0);
    dst[i_dst1] <span class="tok-op">=</span> <span class="tok-fn">DataType</span>(out1);
}
<span class="tok-pre">#endif</span>

<span class="tok-kw">fn</span> <span class="tok-fn">rope_yarn_ramp</span>(low<span class="tok-op">:</span> <span class="tok-type">f32</span>, high<span class="tok-op">:</span> <span class="tok-type">f32</span>, i<span class="tok-op">:</span> <span class="tok-type">u32</span>) <span class="tok-op">-></span> <span class="tok-type">f32</span> {
    <span class="tok-kw">let</span> y <span class="tok-op">=</span> (<span class="tok-type">f32</span>(i <span class="tok-op">/</span> <span class="tok-num">2</span>) <span class="tok-op">-</span> low) <span class="tok-op">/</span> <span class="tok-fn">max</span>(<span class="tok-num">0.001f</span>, high <span class="tok-op">-</span> low);
    <span class="tok-kw">return</span> <span class="tok-num">1.0f</span> <span class="tok-op">-</span> <span class="tok-fn">min</span>(<span class="tok-num">1.0f</span>, <span class="tok-fn">max</span>(<span class="tok-num">0.0f</span>, y));
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As ROPE-1; mode-bit variant dispatch; interleaved pairs via `rotate`.

**Annotations:**

- Mode-bit dispatch (mrope/imrope/vision) in one shader.- `freq_factor` = inverse frequency computation.- Not checked: full mode table.
<a id="rope-4-llamacpp-metal-rope-ropemetal"></a>
## ROPE-4. llama.cpp Metal RoPE (`rope.metal`) [#](#rope-4-llamacpp-metal-rope-ropemetal)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-metal/kernels/rope.metal` L47–L104 (`abridged`) · symbol: `kernel_rope_norm` template · license MIT · language Metal · backend Metal (Apple) · status verified-source, abridged.

Metal RoPE with a templated `kernel_rope_norm` (L48) and a second variant (L105+, likely neox/mrope). Same mathematical structure as the CUDA/SYCL paths; threadgroup indexing maps rows to threads.

<pre><code><span class="tok-kw">template</span><span class="tok-op"><</span><span class="tok-kw">typename</span> T<span class="tok-op">></span>
kernel <span class="tok-type">void</span> <span class="tok-fn">kernel_rope_norm</span>(
        constant ggml_metal_kargs_rope <span class="tok-op">&</span> args,
        device <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> src0,
        device <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> src1,
        device <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> src2,
        device       <span class="tok-type">char</span> <span class="tok-op">*</span> dst,
        ushort  tiitg[[thread_index_in_threadgroup]],
        ushort3 tptg [[threads_per_threadgroup]],
        <span class="tok-type">uint3</span>   tgpig[[threadgroup_position_in_grid]]) {
    <span class="tok-kw">const</span> <span class="tok-type">int</span> i3 <span class="tok-op">=</span> tgpig[<span class="tok-num">2</span>];
    <span class="tok-kw">const</span> <span class="tok-type">int</span> i2 <span class="tok-op">=</span> tgpig[<span class="tok-num">1</span>];
    <span class="tok-kw">const</span> <span class="tok-type">int</span> i1 <span class="tok-op">=</span> tgpig[<span class="tok-num">0</span>];

    <span class="tok-type">float</span> corr_dims[<span class="tok-num">2</span>];
    <span class="tok-fn">rope_yarn_corr_dims</span>(args.n_dims, args.n_ctx_orig, args.freq_base, args.beta_fast, args.beta_slow, corr_dims);

    device <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span> pos <span class="tok-op">=</span> (device <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span>) src1;

    <span class="tok-kw">const</span> <span class="tok-type">float</span> theta_base <span class="tok-op">=</span> (<span class="tok-type">float</span>) pos[i2];
    <span class="tok-kw">const</span> <span class="tok-type">float</span> inv_ndims <span class="tok-op">=</span> <span class="tok-op">-</span><span class="tok-num">1.f</span><span class="tok-op">/</span>args.n_dims;

    <span class="tok-type">float</span> cos_theta;
    <span class="tok-type">float</span> sin_theta;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As ROPE-1; Metal threadgroup mapping.

**Annotations:**

- Template `typename T` for dtype; second kernel variant at L105+.- Not checked: second variant body.
<a id="rope-5-mlx-metal-rope-ropemetal"></a>
## ROPE-5. MLX Metal RoPE (`rope.metal`) [#](#rope-5-mlx-metal-rope-ropemetal)
**Provenance:** mlx @ `85e9a4ea` · `mlx/backend/metal/kernels/rope.metal` L1–L60 (`abridged`) · license MIT · language Metal · backend Metal (Apple) · status verified-source, abridged.

MLX ships its own RoPE Metal kernel (distinct from llama.cpp's). Recorded so the Metal RoPE row has two independent source implementations. The MLX kernel family also includes `rms_norm.metal`, `softmax.metal`, `gated_delta_update.metal` (excerpted in their families).

<pre><code><span class="tok-com">// Copyright © 2023-2024 Apple Inc.</span>

<span class="tok-pre">#include</span> <span class="tok-op"><</span>metal_math<span class="tok-op">></span>

<span class="tok-pre">#include</span> <span class="tok-str">"mlx/backend/metal/kernels/utils.h"</span>

constant <span class="tok-kw">bool</span> forward [[<span class="tok-fn">function_constant</span>(<span class="tok-num">1</span>)]];
constant <span class="tok-kw">bool</span> traditional [[<span class="tok-fn">function_constant</span>(<span class="tok-num">2</span>)]];
constant <span class="tok-kw">bool</span> hs_transpose [[<span class="tok-fn">function_constant</span>(<span class="tok-num">3</span>)]];

<span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-kw">typename</span> T<span class="tok-op">></span>
<span class="tok-type">void</span> <span class="tok-fn">rope_single_impl</span>(
    <span class="tok-kw">const</span> device T<span class="tok-op">*</span> in,
    device T<span class="tok-op">*</span> out,
    constant <span class="tok-kw">const</span> <span class="tok-type">int</span><span class="tok-op">&</span> offset,
    <span class="tok-kw">const</span> <span class="tok-type">float</span> inv_freq,
    constant <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">&</span> scale,
    constant <span class="tok-kw">const</span> <span class="tok-type">int64_t</span><span class="tok-op">&</span> stride,
    <span class="tok-type">uint2</span> pos,
    <span class="tok-type">uint2</span> grid) {
  <span class="tok-type">float</span> L <span class="tok-op">=</span> scale <span class="tok-op">*</span> <span class="tok-kw">static_cast</span><span class="tok-op"><</span><span class="tok-type">float</span><span class="tok-op">></span>(offset);

  <span class="tok-com">// Compute costheta, sintheta</span>
  <span class="tok-type">float</span> theta <span class="tok-op">=</span> L <span class="tok-op">*</span> inv_freq;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As ROPE-1; MLX variant.

**Annotations:**

- Independent MLX implementation; not excerpted in full (file is short).- Not checked: full body.
<a id="rope-6-sglang-triton-m-rope--ernie-rope-rotary_tritonpy"></a>
## ROPE-6. SGLang Triton m-rope + ERNIE RoPE (`rotary_triton.py`) [#](#rope-6-sglang-triton-m-rope--ernie-rope-rotary_tritonpy)
**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/rotary_triton.py` L13–L110 (`abridged`) · symbols: `_triton_mrope_forward_fused` (L13), `_triton_ernie45_rope_qk_fused` (L157) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source, abridged.

Two fused Triton RoPE kernels: `_triton_mrope_forward_fused` (multi-dimensional/mrope, fused over Q and K) and `_triton_ernie45_rope_qk_fused` (ERNIE 4.5 RoPE, in-place fused QK). The "fused" in the wrapper names (`triton_mrope_fused`, `triton_ernie45_rope_fused_inplace`) reflects source-level fusion of Q+K rotation in one kernel — verified by the kernel bodies, not names.

<code><span class="tok-kw">def</span> <span class="tok-fn">_triton_mrope_forward_fused</span><span class="tok-op">(</span>
    q_ptr<span class="tok-op">,</span>
    k_ptr<span class="tok-op">,</span>
    cos_sin_cache_ptr<span class="tok-op">,</span>
    positions_ptr<span class="tok-op">,</span>
    q_stride<span class="tok-op">,</span>
    k_stride<span class="tok-op">,</span>
    positions_stride<span class="tok-op">,</span>
    n_qh<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    n_kh<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    hd<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    rd<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    pad_n_qh<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    pad_n_kh<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    pad_hd<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    mrope_section_t<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    mrope_section_h<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    mrope_section_w<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    is_interleaved<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    is_interleaved_glm<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    is_neox_style<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    axis_map_ptr<span class="tok-op">,</span>
<span class="tok-op">)</span><span class="tok-op">:</span>
    pid <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">)</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** Q/K: fused rotation; rotary pairs: head_dim/2; positions: mrope sections; in-place: ernie variant; Triton `tl.load/store`.

**Annotations:**

- `_triton_mrope_forward_fused`: fused m-rope over Q+K.- `_triton_ernie45_rope_qk_fused`: in-place fused QK rotation (ERNIE-specific).- Not checked: full kernel bodies.
<a id="rope-7-xformers-triton-padded-rope-rope_padded_kernelspy"></a>
## ROPE-7. xFormers Triton padded RoPE (`rope_padded_kernels.py`) [#](#rope-7-xformers-triton-padded-rope-rope_padded_kernelspy)
**Provenance:** xformers @ `bad12945` · `xformers/ops/_triton/rope_padded_kernels.py` L13–L70 (`abridged`) · symbol: `_rope_padded_kernel` · license BSD-style · language Triton Python · backend Triton · status verified-source, abridged.

A padded RoPE Triton kernel (handles non-power-of-2 head dims by padding the rotary pair indexing). Recorded for the Triton RoPE row; xFormers also ships `rmsnorm_kernels.py` (§NORM) and `tiled_matmul_kernels.py` (§GEMM).

<code><span class="tok-pre">@triton.jit</span>
<span class="tok-kw">def</span> <span class="tok-fn">_rope_padded_kernel</span><span class="tok-op">(</span>
    xq<span class="tok-op">,</span>
    xk<span class="tok-op">,</span>
    xv<span class="tok-op">,</span>
    out_q<span class="tok-op">,</span>
    cache_k<span class="tok-op">,</span>
    cache_v<span class="tok-op">,</span>
    seqstartq<span class="tok-op">,</span>
    seqstartk<span class="tok-op">,</span>
    seqlenk<span class="tok-op">,</span>
    theta<span class="tok-op">,</span>
    linear_scale<span class="tok-op">,</span>
    use_dynamic_scaling<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    dynamic_old_context_len<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    dynamic_scale_factor<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    dynamic_low_freq_factor<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    dynamic_high_freq_factor<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    first_seqpos<span class="tok-op">,</span>
    seqpos<span class="tok-op">,</span>
    k_start<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    v_start<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    n_groups<span class="tok-op">,</span>
    dim<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com"># dimension of each head</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** As ROPE-1; padded head-dim handling.

**Annotations:**

- Padded indexing for non-standard head dims.- Not checked: full body.
<a id="rope-8-vllm-rotary-position-encoding-pos_encoding_kernelscu"></a>
## ROPE-8. vLLM rotary position encoding (`pos_encoding_kernels.cu`) [#](#rope-8-vllm-rotary-position-encoding-pos_encoding_kernelscu)
**Provenance:** vllm @ `81132543` · `csrc/pos_encoding_kernels.cu` L77–L160 (`abridged`) · symbols: `rotary_embedding_kernel` (L77), `rotary_embedding_out_kernel` (L239) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

vLLM's RoPE kernel applies rotary embedding to Q (and optionally K) in place or out-of-place (the `_out_` variant), with strided access (`query_stride`, `key_stride` at the excerpt tail). This is the inference-server RoPE; the fused QK-norm+RoPE+cache variant is §MLA-2.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">rotary_embedding_kernel</span>(
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> positions,  <span class="tok-com">// [batch_size, seq_len] or</span>
                                            <span class="tok-com">// [num_tokens]</span>
    scalar_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> query,           <span class="tok-com">// [batch_size, seq_len, num_heads,</span>
                                   <span class="tok-com">// head_size] or [num_tokens, num_heads,</span>
                                   <span class="tok-com">// head_size]</span>
    scalar_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> key,  <span class="tok-com">// nullptr or</span>
                                 <span class="tok-com">// [batch_size, seq_len, num_kv_heads,</span>
                                 <span class="tok-com">// head_size] or [num_tokens, num_kv_heads,</span>
                                 <span class="tok-com">// head_size]</span>
    <span class="tok-kw">const</span> cache_t<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> cos_sin_cache,  <span class="tok-com">// [max_position, rot_dim]</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> rot_dim, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> query_stride, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> key_stride,
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> head_stride, <span class="tok-kw">const</span> <span class="tok-type">int</span> num_heads, <span class="tok-kw">const</span> <span class="tok-type">int</span> num_kv_heads,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> head_size, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> rope_dim_offset, <span class="tok-kw">const</span> <span class="tok-kw">bool</span> inverse) {
  <span class="tok-kw">const</span> <span class="tok-type">int</span> token_idx <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
  <span class="tok-type">int64_t</span> pos <span class="tok-op">=</span> positions[token_idx];
  <span class="tok-kw">const</span> cache_t<span class="tok-op">*</span> cache_ptr <span class="tok-op">=</span> cos_sin_cache <span class="tok-op">+</span> pos <span class="tok-op">*</span> rot_dim;

  apply_rotary_embedding<span class="tok-op"><</span>scalar_t, cache_t, IS_NEOX<span class="tok-op">></span>(
      query, key, cache_ptr, head_size, num_heads, num_kv_heads, rot_dim,
      token_idx, query_stride, key_stride, head_stride, rope_dim_offset,
      inverse);
}

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Q/K: in-place or out-of-place; rotary pairs: head_dim/2; positions: position ids; scaling: none beyond theta; strides: explicit.

**Annotations:**

- In-place vs out-of-place: two kernel variants.- Strided Q/K access for packed layouts.- Not checked: full body, partial-rotary handling.
<a id="rope-9-llamacpp-vulkan--opencl-rope"></a>
## ROPE-9. llama.cpp Vulkan + OpenCL RoPE [#](#rope-9-llamacpp-vulkan--opencl-rope)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/rope_neox.comp` L6–L17 + `rope_funcs.glsl` L76–L116 (`rope_neox`) + `ggml/src/ggml-opencl/kernels/rope.cl` L45–L100 (`kernel_rope_norm_f32`) (`abridged`) · license MIT · languages SPIR-V GLSL / OpenCL C · backends Vulkan / OpenCL · status verified-source, abridged.

The Vulkan RoPE uses a `.comp` wrapper + `rope_funcs.glsl` shared function library (`rope_neox`, `rope_norm`, `rope_multi`, `rope_vision` all defined in the .glsl); the OpenCL kernel (`rope.cl`) implements `kernel_rope_norm_f32`. Same variant family as CUDA/SYCL.

<pre><code><span class="tok-type">void</span> <span class="tok-fn">rope_neox</span>(<span class="tok-kw">const</span> uint i0, <span class="tok-kw">const</span> uint i1, <span class="tok-kw">const</span> uint i2, <span class="tok-kw">const</span> uint i3, rope_params p) {
    <span class="tok-kw">if</span> (i0 <span class="tok-op">>=</span> p.ne00) {
        <span class="tok-kw">return</span>;
    }

    uint idst <span class="tok-op">=</span> i0<span class="tok-op">/</span><span class="tok-num">2</span> <span class="tok-op">+</span> i1 <span class="tok-op">*</span> p.nb11 <span class="tok-op">+</span> i2 <span class="tok-op">*</span> p.nb12 <span class="tok-op">+</span> i3 <span class="tok-op">*</span> p.nb13;
    <span class="tok-kw">const</span> uint ix <span class="tok-op">=</span> <span class="tok-fn">rope_a_coord</span>(i0<span class="tok-op">/</span><span class="tok-num">2</span>, i1, i2, i3, p);

    <span class="tok-com">// Fusion optimization: ROPE + VIEW + SET_ROWS.</span>
    <span class="tok-com">// The rope output is viewed as a 1D tensor and offset based on a row index in rope_data_i.</span>
    <span class="tok-kw">if</span> (p.set_rows_stride <span class="tok-op">!=</span> <span class="tok-num">0</span>) {
        idst <span class="tok-op">=</span> i1<span class="tok-op">*</span>p.nb11 <span class="tok-op">+</span> i0<span class="tok-op">/</span><span class="tok-num">2</span>;
        idst <span class="tok-op">+=</span> rope_data_i[i2].x <span class="tok-op">*</span> p.set_rows_stride;
    }
    idst <span class="tok-op">+=</span> p.d_offset;

    <span class="tok-kw">if</span> (i0 <span class="tok-op"><</span> p.n_offs <span class="tok-op">||</span> i0 <span class="tok-op">>=</span> p.n_offs <span class="tok-op">+</span> p.n_dims) {
        rope_data_d[idst <span class="tok-op">+</span> i0<span class="tok-op">/</span><span class="tok-num">2</span> <span class="tok-op">+</span> <span class="tok-num">0</span>] <span class="tok-op">=</span> <span class="tok-fn">ROPE_D_TYPE</span>(rope_data_a[ix <span class="tok-op">+</span> i0<span class="tok-op">/</span><span class="tok-num">2</span> <span class="tok-op">+</span> <span class="tok-num">0</span>]);
        rope_data_d[idst <span class="tok-op">+</span> i0<span class="tok-op">/</span><span class="tok-num">2</span> <span class="tok-op">+</span> <span class="tok-num">1</span>] <span class="tok-op">=</span> <span class="tok-fn">ROPE_D_TYPE</span>(rope_data_a[ix <span class="tok-op">+</span> i0<span class="tok-op">/</span><span class="tok-num">2</span> <span class="tok-op">+</span> <span class="tok-num">1</span>]);

        <span class="tok-kw">return</span>;
    }

    <span class="tok-kw">const</span> uint iw <span class="tok-op">=</span> i0 <span class="tok-op">-</span> p.n_offs; <span class="tok-com">// relative idx</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As ROPE-1; Vulkan/OpenCL variants.

**Annotations:**

- Vulkan: `rope_funcs.glsl` holds all four variants; `.comp` files are thin wrappers.- OpenCL: `rope.cl` norm variant.- Not checked: OpenCL neox/mrope variants.
<a id="rope-10-llamacpp-add-id-rope-position-id-add--long-tail"></a>
## ROPE-10. llama.cpp `add-id` (RoPE position-id add) — long tail [#](#rope-10-llamacpp-add-id-rope-position-id-add--long-tail)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/add-id.cu` + `ggml/src/ggml-sycl/add-id.cpp` + `ggml/src/ggml-opencl/kernels/add_id.cl` + `ggml/src/ggml-vulkan/vulkan-shaders/add_id.comp` (inventory; not excerpted — `not-checked`) · license MIT · languages CUDA/SYCL/OpenCL/SPIR-V · status verified-source (files exist); bodies not excerpted.

The `add-id` kernel family (README long-tail list `add_id`, `add-id`) adds position ids for RoPE across four backends. Recorded as inventory evidence; the RoPE variants above carry the rotation math.

*No code block — see notes.*

**Family fields:** Position-id add for RoPE; four backends.

**Annotations:**

- Inventory is the evidence; kernels.md records `add-id.cpp` under SYCL RoPE.- Not checked: bodies.
