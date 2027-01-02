# Elementwise + reductions + scans [#](#elementwise--reductions--scans)
Canonical rows: [`kernels.md` § Elementwise add/mul/scale](docs/kernels.html), § Reductions, § Cumsum / scans. Broadcasting, scale, residual, sum/mean/argmax/cumsum/scan. Source-present across CUDA, SYCL, Vulkan, OpenCL, WebGPU, Metal, Triton, and CPU.

<a id="ew-1-llamacpp-cuda-binbcast-broadcast-binary-op"></a>
## EW-1. llama.cpp CUDA binbcast (broadcast binary op) [#](#ew-1-llamacpp-cuda-binbcast-broadcast-binary-op)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/binbcast.cu` L35–L106 (`k_bin_bcast`, abridged) + L107 (`k_bin_bcast_unravel`) + L372 (`k_repeat_back`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The broadcast binary-op kernel (add/mul/div/etc. with broadcasting): `k_bin_bcast` handles the general broadcast case, `k_bin_bcast_unravel` the unraveled-index case, `k_repeat_back` the reverse (repeat) direction. The SYCL twin (`binbcast.cpp`) and WebGPU `binary.wgsl` (§EW-4) implement equivalent broadcasting. This is the "binbcast/binary/broadcasting" family the README lists.

<code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">k_bin_bcast</span>(<span class="tok-kw">const</span> src0_t <span class="tok-op">*</span>         src0,
                                   <span class="tok-kw">const</span> src1_t <span class="tok-op">*</span>         src1,
                                   dst_t <span class="tok-op">*</span>                dst,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         ne0,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         ne1,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         ne2,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint3</span>            ne3,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint3</span>            ne10,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint3</span>            ne11,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint3</span>            ne12,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint3</span>            ne13,
                                 <span class="tok-com">/*const uint32_t         s0,*/</span>
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s1,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s2,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s3,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s00,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s01,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s02,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s03,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s10,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s11,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s12,
                                   <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span>         s13,
                                   src1_ptrs... src1s) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Elementwise binary: broadcasting; index unravel; repeat-back.

**Annotations:**

- Broadcast binary op with index unraveling.- Reverse (repeat-back) variant.- Not checked: op selection (host-side template dispatch).
<a id="ew-2-llamacpp-cuda-clamp--roll--mean--sumrows--cumsum"></a>
## EW-2. llama.cpp CUDA clamp / roll / mean / sumrows / cumsum [#](#ew-2-llamacpp-cuda-clamp--roll--mean--sumrows--cumsum)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/clamp.cu` L9–L67 (`op_clamp_kernel`, full) + `roll.cu` L14–L71 (`roll_f32_cuda`, full) + `mean.cu` L9 (`divide_by_count`) + `sumrows.cu` (60 lines) + `cumsum.cu` L86–L140 (`cumsum_kernel`, abridged) + `sum.cu` + `scale.cu` + `fill.cu` + `pad.cu` + `upscale.cu` (inventory; not excerpted) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The elementwise/reduction/scans family: `op_clamp_kernel` (clamp with mask), `roll_f32_cuda` (roll/rotate), `divide_by_count` (mean finalize), `sumrows`/`sum` (row reductions), `cumsum_kernel` (prefix scan, with CUB variant at L12), plus scale/fill/pad/upscale. The README long-tail names `clamp`, `roll`, `fill`, `pad`, `upscale`, `sum`, `mean`, `sumrows`, `cumsum`, `scan` map here. The WebGPU `binary.wgsl`/`scale.wgsl`/`cumsum.wgsl`/`sum_rows.wgsl` and Vulkan `scale.comp`/`fill.comp`/`sum_rows.comp`/`cumsum*.comp` are twins.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">op_clamp_kernel</span>(<span class="tok-kw">const</span> T <span class="tok-op">*</span> x, T <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> T min, <span class="tok-kw">const</span> T max, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> k,
        <span class="tok-kw">const</span> <span class="tok-type">uint3</span> ne0, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> ne1, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> ne2,
        <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> s01, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> s02, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> s03,
        <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> s1,  <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> s2,  <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> s3) {
    <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> i <span class="tok-op">=</span> <span class="tok-kw">blockDim</span>.x<span class="tok-op">*</span><span class="tok-kw">blockIdx</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;

    <span class="tok-kw">if</span> (i <span class="tok-op">>=</span> k) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-kw">const</span> <span class="tok-type">uint2</span> d0 <span class="tok-op">=</span> <span class="tok-fn">fast_div_modulo</span>(i,    ne0); <span class="tok-com">// <i / ne0, i0></span>
    <span class="tok-kw">const</span> <span class="tok-type">uint2</span> d1 <span class="tok-op">=</span> <span class="tok-fn">fast_div_modulo</span>(d0.x, ne1); <span class="tok-com">// <i / (ne0*ne1), i1></span>
    <span class="tok-kw">const</span> <span class="tok-type">uint2</span> d2 <span class="tok-op">=</span> <span class="tok-fn">fast_div_modulo</span>(d1.x, ne2); <span class="tok-com">// &lt;i3, i2&gt;</span>

    <span class="tok-kw">const</span> <span class="tok-type">size_t</span> i_src <span class="tok-op">=</span> d0.y <span class="tok-op">+</span> <span class="tok-type">size_t</span>(d1.y)<span class="tok-op">*</span>s01 <span class="tok-op">+</span> <span class="tok-type">size_t</span>(d2.y)<span class="tok-op">*</span>s02 <span class="tok-op">+</span> <span class="tok-type">size_t</span>(d2.x)<span class="tok-op">*</span>s03;
    <span class="tok-kw">const</span> <span class="tok-type">size_t</span> i_dst <span class="tok-op">=</span> d0.y <span class="tok-op">+</span> <span class="tok-type">size_t</span>(d1.y)<span class="tok-op">*</span>s1  <span class="tok-op">+</span> <span class="tok-type">size_t</span>(d2.y)<span class="tok-op">*</span>s2  <span class="tok-op">+</span> <span class="tok-type">size_t</span>(d2.x)<span class="tok-op">*</span>s3;

    dst[i_dst] <span class="tok-op">=</span> (T)<span class="tok-fn">op_clamp</span>((<span class="tok-type">float</span>)x[i_src], (<span class="tok-type">float</span>)min, (<span class="tok-type">float</span>)max);
}

<span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-kw">class</span> T<span class="tok-op">></span>
<span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">clamp_cuda</span>(<span class="tok-kw">const</span> T <span class="tok-op">*</span> x, T <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> T min, <span class="tok-kw">const</span> T max, <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> src0, <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> t, <span class="tok-type">cudaStream_t</span> stream) {
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> k  <span class="tok-op">=</span> <span class="tok-fn">ggml_nelements</span>(src0);
    <span class="tok-kw">const</span> <span class="tok-type">size_t</span>  ts <span class="tok-op">=</span> <span class="tok-kw">sizeof</span>(T);
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Elementwise/reductions/scans: clamp/roll/mean/sum/cumsum/scale/fill/pad; CUDA+WebGPU+Vulkan.

**Annotations:**

- clamp/roll/mean/sumrows/cumsum/sum/scale/fill/pad/upscale all source-present.- CUB-backed cumsum variant (L12).- Not checked: individual bodies beyond clamp/roll/cumsum.
<a id="ew-3-triton-reduce-summeanmaxargmax-triton_kernelsreducepy"></a>
## EW-3. Triton reduce (sum/mean/max/argmax, `triton_kernels/reduce.py`) [#](#ew-3-triton-reduce-summeanmaxargmax-triton_kernelsreducepy)
**Provenance:** triton @ `a75aa4e5` · `python/triton_kernels/triton_kernels/reduce.py` L349–L430 (§SM-3) + L236 (`_create_row_idxs`) · license MIT · language Triton Python · backend Triton · status verified-source; see §SM-3.

Cross-reference: the Triton reduce machinery (softmax/sum/mean/max/argmax) is excerpted as §SM-3. The `_create_row_idxs` kernel supports masked row reduction; opt flags select the reduction.

*No code block — see notes.*

**Family fields:** Reductions: Triton; sum/mean/max/argmax; masked.

**Annotations:**

- See §SM-3.
<a id="ew-4-llamacpp-webgpu-binary--scale"></a>
## EW-4. llama.cpp WebGPU binary + scale [#](#ew-4-llamacpp-webgpu-binary--scale)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/binary.wgsl` L104–L160 (`op`, abridged) + `scale.wgsl` + `unary.wgsl` + `row_norm.wgsl` + `group_norm.wgsl` (inventory; not excerpted) · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

The WebGPU elementwise family: `binary.wgsl` (broadcast binary op via the `op` function overloads), `scale.wgsl`, `unary.wgsl`, plus norm shaders. Recorded for the WebGPU elementwise row; kernels.md records `binary.wgsl`, `scale.wgsl`, `unary.wgsl` under elementwise.

<pre><code><span class="tok-kw">fn</span> <span class="tok-fn">op</span>(a<span class="tok-op">:</span> DataType, b<span class="tok-op">:</span> DataType) <span class="tok-op">-></span> DataType {
<span class="tok-pre">#ifdef</span> OP_ADD
    <span class="tok-kw">return</span> a <span class="tok-op">+</span> b;
<span class="tok-pre">#elif</span> <span class="tok-fn">defined</span>(OP_SUB)
    <span class="tok-kw">return</span> a <span class="tok-op">-</span> b;
<span class="tok-pre">#elif</span> <span class="tok-fn">defined</span>(OP_MUL)
    <span class="tok-kw">return</span> a <span class="tok-op">*</span> b;
<span class="tok-pre">#elif</span> <span class="tok-fn">defined</span>(OP_DIV)
    <span class="tok-kw">return</span> a <span class="tok-op">/</span> b;
<span class="tok-pre">#endif</span>
}

<span class="tok-kw">fn</span> <span class="tok-fn">update</span>(dst_i<span class="tok-op">:</span> <span class="tok-type">u32</span>, src0_i<span class="tok-op">:</span> <span class="tok-type">u32</span>, src1_i<span class="tok-op">:</span> <span class="tok-type">u32</span>) {
<span class="tok-pre">#ifdef</span> SRC_OVERLAP
    <span class="tok-kw">let</span> result <span class="tok-op">=</span> <span class="tok-fn">op</span>(merged_src[src0_i], merged_src[src1_i]);
<span class="tok-pre">#else</span>
    <span class="tok-kw">let</span> result <span class="tok-op">=</span> <span class="tok-fn">op</span>(src0[src0_i], src1[src1_i]);
<span class="tok-pre">#endif</span>

<span class="tok-pre">#ifdef</span> INPLACE
    src0[src0_i] <span class="tok-op">=</span> result;
<span class="tok-pre">#elif</span> <span class="tok-fn">defined</span>(OVERLAP)
    src1[src1_i] <span class="tok-op">=</span> result;
<span class="tok-pre">#else</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Elementwise: broadcasting binary/scale/unary; WebGPU.

**Annotations:**

- `op(a, b)` overloads implement the binary op set.- scale/unary/row_norm/group_norm siblings.- Not checked: full bodies.
<a id="ew-5-llamacpp-vulkan--opencl-elementwisereductions"></a>
## EW-5. llama.cpp Vulkan + OpenCL elementwise/reductions [#](#ew-5-llamacpp-vulkan--opencl-elementwisereductions)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/scale.comp` + `fill.comp` + `sum_rows.comp` + `sum_rows.glsl` + `cumsum*.comp` + `generic_binary_head.glsl` + `generic_unary_head.glsl` + `ggml/src/ggml-opencl/kernels/add.cl`/`mul.cl`/`clamp.cl`/`scale.cl`/`sum_rows.cl`/`cumsum.cl`/`repeat.cl`/`arange.cl` (inventory; not excerpted) · license MIT · languages SPIR-V GLSL / OpenCL C · status verified-source (files exist); bodies not excerpted.

Vulkan and OpenCL carry the elementwise/reduction family via generic head includes (`generic_binary_head.glsl`, `generic_unary_head.glsl`) and per-op shaders. Recorded as inventory evidence; kernels.md records these under elementwise/reductions.

*No code block — see notes.*

**Family fields:** Elementwise/reductions: Vulkan+OpenCL; generic head includes.

**Annotations:**

- Generic head includes parameterize binary/unary ops.- Not checked: bodies.
