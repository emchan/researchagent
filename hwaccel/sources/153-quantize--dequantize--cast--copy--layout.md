# Quantize / dequantize + cast + copy + layout [#](#quantize--dequantize--cast--copy--layout)
Canonical row: [`kernels.md` § Quantize / dequantize](docs/kernels.html) and § Copy / convert / cast. Quantization (FP8/FP4/INT8/INT4 + block scaling + packing), dtype conversion, copy/transpose/layout. Source-present across CUDA, SYCL, Vulkan, OpenCL, Metal, WebGPU, Triton, and the vendor backends. The quantize family overlaps the quantized-matvec family (QMM) where dequantization is fused into GEMM.

<a id="quant-1-llamacpp-cuda-quantize-kernels-quantizecu--q8_1-nvfp4-mxfp4"></a>
## QUANT-1. llama.cpp CUDA quantize kernels (`quantize.cu` — Q8_1, NVFP4, MXFP4) [#](#quant-1-llamacpp-cuda-quantize-kernels-quantizecu--q8_1-nvfp4-mxfp4)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/quantize.cu` L87–L160 (`quantize_q8_1`, abridged) + L161–L230 (`quantize_mmq_nvfp4`) + L369 (`quantize_mmq_mxfp4`) + L489 (`quantize_mmq_q8_1`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Activation quantization kernels: `quantize_q8_1` (per-row/per-block Q8_1 with amax reduction), `quantize_mmq_nvfp4`/`quantize_mmq_mxfp4` (block-scaled FP4 for the NVFP4/MXFP4 matmul paths), `quantize_mmq_q8_1`. These feed the quantized GEMM (GEMM-2/QMM). The packing (4-bit pairs into bytes) and scale computation are source-present. The SYCL/Vulkan/OpenCL twins (`quantize.hpp`, `quantize_q8_1.comp`, `quant_a_q8_1.cl`) implement equivalent quantization.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">quantize_q8_1</span>(
        <span class="tok-kw">const</span> src_t <span class="tok-op">*</span> x_ptr, <span class="tok-type">void</span> <span class="tok-op">*</span> vy_ptr,
        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne00, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s01, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s02, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s03,
        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne0, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> ne1, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> ne2) {
    <span class="tok-fn">ggml_cuda_pdl_lc</span>();
    <span class="tok-kw">const</span> src_t <span class="tok-op">*</span> GGML_CUDA_RESTRICT x  <span class="tok-op">=</span> x_ptr;
    <span class="tok-type">void</span>        <span class="tok-op">*</span> GGML_CUDA_RESTRICT vy <span class="tok-op">=</span> vy_ptr;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i0 <span class="tok-op">=</span> (<span class="tok-type">int64_t</span>)<span class="tok-kw">blockDim</span>.x<span class="tok-op">*</span><span class="tok-kw">blockIdx</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;

    <span class="tok-kw">if</span> (i0 <span class="tok-op">>=</span> ne0) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i3 <span class="tok-op">=</span> <span class="tok-fn">fastdiv</span>(<span class="tok-kw">blockIdx</span>.z, ne2);
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i2 <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.z <span class="tok-op">-</span> i3<span class="tok-op">*</span>ne2.z;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i1 <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y;

    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> <span class="tok-op">&</span> i00 <span class="tok-op">=</span> i0;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> <span class="tok-op">&</span> i01 <span class="tok-op">=</span> i1;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> <span class="tok-op">&</span> i02 <span class="tok-op">=</span> i2;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> <span class="tok-op">&</span> i03 <span class="tok-op">=</span> i3;

    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i_cont <span class="tok-op">=</span> ((i3<span class="tok-op">*</span>ne2.z <span class="tok-op">+</span> i2) <span class="tok-op">*</span> ne1 <span class="tok-op">+</span> i1) <span class="tok-op">*</span> ne0 <span class="tok-op">+</span> i0;

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Quantization: Q8_1/NVFP4/MXFP4; block scaling; packing; amax reduction.

**Annotations:**

- amax reduction → scale → quantize; per-row or per-block.- NVFP4/MXFP4 block-scaled FP4 quantization source-present.- Not checked: MXFP4 variant, other backends.
<a id="quant-2-llamacpp-cuda-fp8-quantization-fp8cu"></a>
## QUANT-2. llama.cpp CUDA FP8 quantization (`fp8.cu`) [#](#quant-2-llamacpp-cuda-fp8-quantization-fp8cu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/fp8.cu` L56–L110 (`quantize_fp8_e4m3`, abridged) + L29 (`fp8_amax_partials`) + L42 (`fp8_amax_final`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

FP8 E4M3 quantization with a two-stage amax reduction (partials → final), then scale + cast. The `fp8_amax_partials`/`fp8_amax_final` pair is the standard two-pass amax pattern. This is the source-present FP8 quantization for the F8_E4M3 weight/activation path (the `ggml_cuda_mm_weight_scale_fusable` check in `fusion.cu` keys off `GGML_TYPE_F8_E4M3`).

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">quantize_fp8_e4m3</span>(
        <span class="tok-kw">const</span> src_t <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> x, <span class="tok-type">uint8_t</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> y, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> amax,
        <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> scale, <span class="tok-type">int64_t</span> ne0, <span class="tok-type">int64_t</span> ne1, <span class="tok-type">int64_t</span> ne2, <span class="tok-type">int64_t</span> ne, <span class="tok-type">int64_t</span> s1, <span class="tok-type">int64_t</span> s2, <span class="tok-type">int64_t</span> s3) {
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i <span class="tok-op">=</span> (<span class="tok-type">int64_t</span>) <span class="tok-kw">blockIdx</span>.x<span class="tok-op">*</span><span class="tok-kw">blockDim</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">if</span> (i <span class="tok-op">>=</span> ne) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-type">int64_t</span> tmp <span class="tok-op">=</span> i <span class="tok-op">/</span> ne0;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i0 <span class="tok-op">=</span> i <span class="tok-op">-</span> tmp<span class="tok-op">*</span>ne0;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i1 <span class="tok-op">=</span> tmp <span class="tok-op">%</span> ne1;
    tmp <span class="tok-op">/=</span> ne1;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i2 <span class="tok-op">=</span> tmp <span class="tok-op">%</span> ne2;
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i3 <span class="tok-op">=</span> tmp <span class="tok-op">/</span> ne2;

    <span class="tok-kw">const</span> <span class="tok-type">float</span> d <span class="tok-op">=</span> <span class="tok-op">*</span>amax <span class="tok-op">></span> <span class="tok-num">0.0f</span> <span class="tok-op">?</span> <span class="tok-op">*</span>amax <span class="tok-op">/</span> <span class="tok-num">448.0f</span> <span class="tok-op">:</span> <span class="tok-num">1.0f</span>;
    y[i] <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_fp32_to_f8_e4m3</span>(ggml_cuda_cast<span class="tok-op"><</span><span class="tok-type">float</span><span class="tok-op">></span>(x[i0 <span class="tok-op">+</span> i1<span class="tok-op">*</span>s1 <span class="tok-op">+</span> i2<span class="tok-op">*</span>s2 <span class="tok-op">+</span> i3<span class="tok-op">*</span>s3]) <span class="tok-op">/</span> d);
    <span class="tok-kw">if</span> (i <span class="tok-op">==</span> <span class="tok-num">0</span>) {
        <span class="tok-op">*</span>scale <span class="tok-op">=</span> d;
    }
}

<span class="tok-com">// src1 (F32 or BF16) to FP8 with one scale for the whole tensor: amax / 448</span>
<span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-kw">typename</span> src_t<span class="tok-op">></span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** FP8 E4M3 quantization; two-stage amax; block/per-tensor scale.

**Annotations:**

- Two-stage amax (partials → final) then scale+cast.- Feeds F8_E4M3 matmul path.- Not checked: dequant direction.
<a id="quant-3-llamacpp-vulkan-dequant--quantize-shaders"></a>
## QUANT-3. llama.cpp Vulkan dequant + quantize shaders [#](#quant-3-llamacpp-vulkan-dequant--quantize-shaders)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/dequant_q4_k.comp` L10–L50 + `quantize_q8_1.comp` L121–L127 + `dequant_funcs.glsl` (783 lines, inventory) + `copy_from_quant.comp`/`copy_to_quant.comp` (abridged) · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged.

The Vulkan backend has a `dequant_*.comp` family (one per quant type: q4_k, q6_k, q8_0, iq*_*, mxfp4, nvfp4, f8_e4m3, tq*_*) plus `quantize_q8_1.comp` and copy-from/to-quant shaders. The `dequant_funcs.glsl` shared library (783 lines) holds the dequantization math. kernels.md records the dequant family under Vulkan quantize/dequant.

<pre><code><span class="tok-type">void</span> <span class="tok-fn">main</span>() {
    [[unroll]] <span class="tok-kw">for</span> (uint wgy <span class="tok-op">=</span> <span class="tok-num">0</span>; wgy <span class="tok-op"><</span> <span class="tok-num">256</span>; wgy<span class="tok-op">++</span>) {
        <span class="tok-kw">const</span> uint ib <span class="tok-op">=</span> gl_WorkGroupID.x <span class="tok-op">*</span> <span class="tok-num">256</span> <span class="tok-op">+</span> wgy;
        <span class="tok-kw">if</span> (ib <span class="tok-op">>=</span> p.nel <span class="tok-op">/</span> QUANT_K) {
            <span class="tok-kw">return</span>;
        }

        <span class="tok-kw">const</span> uint tid <span class="tok-op">=</span> gl_LocalInvocationID.x;
        <span class="tok-kw">const</span> uint il <span class="tok-op">=</span> tid <span class="tok-op">/</span> <span class="tok-num">8</span>;
        <span class="tok-kw">const</span> uint ir <span class="tok-op">=</span> tid <span class="tok-op">%</span> <span class="tok-num">8</span>;
        <span class="tok-kw">const</span> uint is <span class="tok-op">=</span> <span class="tok-num">2</span> <span class="tok-op">*</span> il;
        <span class="tok-kw">const</span> uint n <span class="tok-op">=</span> <span class="tok-num">4</span>;

        <span class="tok-kw">const</span> FLOAT_TYPE dall <span class="tok-op">=</span> <span class="tok-fn">FLOAT_TYPE</span>(data_a[ib].dm.x);
        <span class="tok-kw">const</span> FLOAT_TYPE dmin <span class="tok-op">=</span> <span class="tok-fn">FLOAT_TYPE</span>(data_a[ib].dm.y);

        <span class="tok-kw">const</span> uint y_idx <span class="tok-op">=</span> ib <span class="tok-op">*</span> QUANT_K <span class="tok-op">+</span> <span class="tok-num">64</span> <span class="tok-op">*</span> il <span class="tok-op">+</span> n <span class="tok-op">*</span> ir;
        <span class="tok-kw">const</span> uint qs_idx <span class="tok-op">=</span> <span class="tok-num">32</span><span class="tok-op">*</span>il <span class="tok-op">+</span> n <span class="tok-op">*</span> ir;

        uint scidx0 <span class="tok-op">=</span> (is <span class="tok-op"><</span> <span class="tok-num">4</span>) <span class="tok-op">?</span> is <span class="tok-op">:</span> (is <span class="tok-op">+</span> <span class="tok-num">4</span>);
        uint scidx1 <span class="tok-op">=</span> (is <span class="tok-op"><</span> <span class="tok-num">4</span>) <span class="tok-op">?</span> is <span class="tok-op">:</span> (is <span class="tok-op">-</span> <span class="tok-num">4</span>);
        uint scidxmask1 <span class="tok-op">=</span> (is <span class="tok-op"><</span> <span class="tok-num">4</span>) <span class="tok-op">?</span> <span class="tok-num">0x30</span> <span class="tok-op">:</span> <span class="tok-num">0xC0</span>;
        uint scidxshift1 <span class="tok-op">=</span> (is <span class="tok-op"><</span> <span class="tok-num">4</span>) <span class="tok-op">?</span> <span class="tok-num">0</span> <span class="tok-op">:</span> <span class="tok-num">2</span>;
        uint mbidx0 <span class="tok-op">=</span> is <span class="tok-op">+</span> <span class="tok-num">4</span>;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Dequant/quantize: per-type Vulkan shaders; shared GLSL math library.

**Annotations:**

- Per-quant-type dequant shaders sharing `dequant_funcs.glsl`.- copy_from/to_quant handle layout/cast.- Not checked: full dequant_funcs library.
<a id="quant-4-llamacpp-opencl-cvt--quantize"></a>
## QUANT-4. llama.cpp OpenCL cvt + quantize [#](#quant-4-llamacpp-opencl-cvt--quantize)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-opencl/kernels/cvt.cl` L133–L175 (`kernel_convert_bf16_to_f16`, abridged) + `quant_a_q8_1.cl` + `moe_reorder_quant_a_q8_1.cl` (inventory; not excerpted) · license MIT · language OpenCL C · backend OpenCL · status verified-source, abridged.

OpenCL dtype conversion (`cvt.cl`: bf16→f16 and related) and activation quantization (`quant_a_q8_1.cl`, `moe_reorder_quant_a_q8_1.cl` for MoE). Recorded for the OpenCL quantize/cast row.

<pre><code>kernel <span class="tok-type">void</span> <span class="tok-fn">kernel_convert_bf16_to_f16</span>(
    global <span class="tok-kw">const</span> ushort <span class="tok-op">*</span> src,
    global <span class="tok-type">half</span> <span class="tok-op">*</span> dst,
    ulong off_dst,
    ulong n
) {
    uint i <span class="tok-op">=</span> <span class="tok-fn">get_global_id</span>(<span class="tok-num">0</span>);
    <span class="tok-kw">if</span> (i <span class="tok-op">>=</span> n) {
        <span class="tok-kw">return</span>;
    }

    dst[i <span class="tok-op">+</span> off_dst] <span class="tok-op">=</span> (<span class="tok-type">half</span>) <span class="tok-fn">as_float</span>((uint) src[i] <span class="tok-op"><<</span> <span class="tok-num">16</span>);
}

<span class="tok-com">//------------------------------------------------------------------------------</span>
<span class="tok-com">// f16 to bf16</span>
<span class="tok-com">//------------------------------------------------------------------------------</span>
kernel <span class="tok-type">void</span> <span class="tok-fn">kernel_convert_f16_to_bf16</span>(
    global <span class="tok-kw">const</span> <span class="tok-type">half</span> <span class="tok-op">*</span> src,
    ulong off_src,
    global ushort <span class="tok-op">*</span> dst,
    ulong n
) {
    uint i <span class="tok-op">=</span> <span class="tok-fn">get_global_id</span>(<span class="tok-num">0</span>);
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Cast/quantize: OpenCL; bf16↔f16; Q8_1 activation quant.

**Annotations:**

- cvt.cl: dtype conversion kernels.- quant_a_q8_1 / moe_reorder_quant: activation quantization.- Not checked: full bodies.
<a id="quant-5-mlx-metal-quantizeddequantized-kernels"></a>
## QUANT-5. MLX Metal quantized/dequantized kernels [#](#quant-5-mlx-metal-quantizeddequantized-kernels)
**Provenance:** mlx @ `85e9a4ea` · `mlx/backend/metal/kernels/quantized.metal` (instantiation macros) + `quantized.h` (§QMM-7) + `fp_quantized.metal` + `fp_quantized_nax.metal` (inventory; not excerpted beyond §QMM-7) · license MIT · language Metal · backend Metal (Apple) · status verified-source; bodies not excerpted beyond the header.

MLX quantization: `quantized.metal` generates affine quantize/dequantize/qmv/qmm kernels via instantiation macros (§QMM-7 shows the `load_vector` unpack template); `fp_quantized.metal`/`fp_quantized_nax.metal` add FP8/FP4 (NAX = new-architecture) paths. Recorded for the Metal quantize row.

*No code block — see notes.*

**Family fields:** Quantize/dequant: Metal; 1–8-bit + FP8/FP4; instantiation macros.

**Annotations:**

- Instantiation-macro pattern (see §QMM-7).- FP8/FP4 variants in separate files.- Not checked: full bodies.
<a id="quant-6-llamacpp-cuda-convert--cpy-castcopylayout"></a>
## QUANT-6. llama.cpp CUDA convert + cpy (cast/copy/layout) [#](#quant-6-llamacpp-cuda-convert--cpy-castcopylayout)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/convert.cu` (755 lines) + `cpy.cu` (661 lines) + `ggml/src/ggml-sycl/convert.cpp`/`cpy.cpp` + `ggml/src/ggml-metal/kernels/quantize.metal` L5–L40 (`kernel_cpy_t_t`) (inventory/abridged) · license MIT · languages CUDA/SYCL/Metal · status verified-source; bodies not excerpted (large files).

The convert/cpy family handles dtype conversion and copy/layout across backends. The Metal `quantize.metal` `kernel_cpy_t_t` (L6) is a type-converting copy template. Recorded as inventory evidence for the cast/copy row; kernels.md records `convert.cu`, `cpy.cu`, `cpy.cpp`, `convert.cpp` under copy/convert/cast.

*No code block — see notes.*

**Family fields:** Cast/copy/layout: dtype conversion; type-converting copy templates.

**Annotations:**

- convert.cu/cpy.cu are large (755/661 lines); not excerpted.- Metal kernel_cpy_t_t template (type-converting copy).- Not checked: full bodies.
