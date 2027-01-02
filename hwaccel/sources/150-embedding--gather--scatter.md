# Embedding / gather + scatter [#](#embedding--gather--scatter)
Canonical row: [`kernels.md` § get_rows / embedding](docs/kernels.html). Token embeddings, `get_rows`/`set_rows`/`getrows`/`set-rows`, gather/scatter, KV insertion + cache scatter. Source-present across CUDA, SYCL, Vulkan, OpenCL, Metal, WebGPU, Triton (xformers `k_index_select_cat`), and CPU.

<a id="emb-1-llamacpp-cuda-get_rows-embedding-gather"></a>
## EMB-1. llama.cpp CUDA `get_rows` (embedding gather) [#](#emb-1-llamacpp-cuda-get_rows-embedding-gather)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/getrows.cu` L6–L43 (`k_get_rows`, abridged) + L44 (`k_get_rows_kq`) + L73/L105 (float/vec variants) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Embedding gather: for each output row, copy the source row indexed by the token id. Four variants (quantized, kq, float, float-vec) handle different src/dst types. The same primitive serves token embeddings and KV-cache row gathering (§PAGED-4). The SYCL/OpenCL/WebGPU/Vulkan twins are inventory-equivalent.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">k_get_rows</span>(
        <span class="tok-kw">const</span> <span class="tok-type">void</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> src0, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> src1, dst_t <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> dst,
        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne00, <span class="tok-com">/*const int64_t ne01, const int64_t ne02, const int64_t ne03,*/</span>
        <span class="tok-com">/*const int64_t ne10,*/</span> <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne11, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> ne12_fdv, <span class="tok-com">/*const int64_t ne13,*/</span>
        <span class="tok-com">/*const size_t s0,*/</span> <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s1, <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s2, <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s3,
        <span class="tok-com">/*const size_t nb00,*/</span> <span class="tok-kw">const</span> <span class="tok-type">size_t</span> nb01, <span class="tok-kw">const</span> <span class="tok-type">size_t</span> nb02, <span class="tok-kw">const</span> <span class="tok-type">size_t</span> nb03,
        <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s10, <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s11, <span class="tok-kw">const</span> <span class="tok-type">size_t</span> s12<span class="tok-com">/*, const size_t s13*/</span>) {

    <span class="tok-fn">ggml_cuda_pdl_sync</span>();
    <span class="tok-kw">for</span> (<span class="tok-type">int64_t</span> z <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.z; z <span class="tok-op"><</span> ne11<span class="tok-op">*</span>(<span class="tok-type">int64_t</span>)ne12_fdv.z; z <span class="tok-op">+=</span> <span class="tok-kw">gridDim</span>.z) {
        <span class="tok-kw">for</span> (<span class="tok-type">int64_t</span> i00 <span class="tok-op">=</span> <span class="tok-num">2</span><span class="tok-op">*</span>(<span class="tok-kw">blockIdx</span>.y<span class="tok-op">*</span><span class="tok-kw">blockDim</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x); i00 <span class="tok-op"><</span> ne00; i00 <span class="tok-op">+=</span> <span class="tok-kw">gridDim</span>.y<span class="tok-op">*</span><span class="tok-kw">blockDim</span>.x) {
            <span class="tok-com">// The x and y dimensions of the grid are swapped because the maximum allowed grid size for x is higher.</span>
            <span class="tok-kw">const</span> <span class="tok-type">int</span> i10 <span class="tok-op">=</span>  <span class="tok-kw">blockIdx</span>.x;
            <span class="tok-kw">const</span> <span class="tok-type">uint2</span> dm  <span class="tok-op">=</span> <span class="tok-fn">fast_div_modulo</span>((<span class="tok-type">uint32_t</span>)z, ne12_fdv);
            <span class="tok-kw">const</span> <span class="tok-type">int</span> i11 <span class="tok-op">=</span>  dm.x;
            <span class="tok-kw">const</span> <span class="tok-type">int</span> i12 <span class="tok-op">=</span>  dm.y;

            <span class="tok-kw">const</span> <span class="tok-type">int</span> i01 <span class="tok-op">=</span> src1[i10<span class="tok-op">*</span>s10 <span class="tok-op">+</span> i11<span class="tok-op">*</span>s11 <span class="tok-op">+</span> i12<span class="tok-op">*</span>s12];

            dst_t <span class="tok-op">*</span> dst_row <span class="tok-op">=</span> dst <span class="tok-op">+</span> i10<span class="tok-op">*</span>s1 <span class="tok-op">+</span> i11<span class="tok-op">*</span>s2 <span class="tok-op">+</span> i12<span class="tok-op">*</span>s3;
            <span class="tok-kw">const</span> <span class="tok-type">void</span> <span class="tok-op">*</span> src0_row <span class="tok-op">=</span> (<span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span>) src0 <span class="tok-op">+</span> i01<span class="tok-op">*</span>nb01 <span class="tok-op">+</span> i11<span class="tok-op">*</span>nb02 <span class="tok-op">+</span> i12<span class="tok-op">*</span>nb03;

            <span class="tok-kw">const</span> <span class="tok-type">int</span> ib   <span class="tok-op">=</span>  i00<span class="tok-op">/</span>qk;      <span class="tok-com">// block index</span>
            <span class="tok-kw">const</span> <span class="tok-type">int</span> iqs  <span class="tok-op">=</span> (i00<span class="tok-op">%</span>qk)<span class="tok-op">/</span>qr;  <span class="tok-com">// quant index</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Gather: row copy by index; types: quantized/float; dispatch: variant per type.

**Annotations:**

- Row gather by index; type-specialized variants.- Serves both embedding lookup and KV gather.- Not checked: other variants.
<a id="emb-2-llamacpp-cuda-set_rows-scatter--kv-insertion"></a>
## EMB-2. llama.cpp CUDA `set_rows` (scatter / KV insertion) [#](#emb-2-llamacpp-cuda-set_rows-scatter--kv-insertion)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/set-rows.cu` L8–L70 (`k_set_rows_quant`, abridged) + L124 (`k_set_rows`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Scatter: write source rows into destination rows by index (the inverse of gather). `k_set_rows_quant` handles quantized destination (KV-cache insertion into a quantized cache). The WebGPU `set_rows.wgsl`/`set_rows_quant.wgsl`, OpenCL `set_rows.cl`, and Vulkan equivalents complete the family.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">k_set_rows_quant</span>(<span class="tok-kw">const</span> src_t <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> src0,
                                        <span class="tok-kw">const</span> idx_t <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> src1,
                                        block_type <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> dst,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne_total,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne10,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne11,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne12,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> ne13,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s01,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s02,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s03,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s10,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s11,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s12,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s1,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s2,
                                        <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s3,
                                        <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   ne00,
                                        <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   ne01,
                                        <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   ne02,
                                        <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   ne11_fd,
                                        <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   ne12_fd) {
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i <span class="tok-op">=</span> <span class="tok-type">int64_t</span>(<span class="tok-kw">blockDim</span>.x) <span class="tok-op">*</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Scatter: row write by index; quantized destination variant.

**Annotations:**

- Scatter by index; quantized-destination variant for KV cache.- Not checked: other backends' bodies.
<a id="emb-3-llamacpp-cuda-timestep-embedding-tsembdcu"></a>
## EMB-3. llama.cpp CUDA timestep embedding (`tsembd.cu`) [#](#emb-3-llamacpp-cuda-timestep-embedding-tsembdcu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/tsembd.cu` L3–L47 (`timestep_embedding_f32`, full file) · license MIT · language CUDA C++ · backend CUDA · status verified-source.

The diffusion timestep embedding (sinusoidal positional embedding for diffusion models): `dst[row, :] = sin/cos(timesteps[row] * freq)` with `max_period` controlling the frequency base. The README long-tail name `tsembd` maps to this kernel. The WebGPU `timestep_embedding.wgsl` is the twin.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">timestep_embedding_f32</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> timesteps, <span class="tok-type">float</span> <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> <span class="tok-type">int</span> nb1, <span class="tok-kw">const</span> <span class="tok-type">int</span> dim, <span class="tok-kw">const</span> <span class="tok-type">int</span> max_period) {
    <span class="tok-com">// blockIDx.y: idx of timesteps->ne[0]</span>
    <span class="tok-com">// blockIDx.x: idx of ((dim + 1) / 2) / BLOCK_SIZE</span>
    <span class="tok-type">int</span> i <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y;
    <span class="tok-type">int</span> j <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x <span class="tok-op">+</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> <span class="tok-kw">blockDim</span>.x;
    <span class="tok-type">float</span> <span class="tok-op">*</span> embed_data <span class="tok-op">=</span> (<span class="tok-type">float</span> <span class="tok-op">*</span>)((<span class="tok-type">char</span> <span class="tok-op">*</span>)dst <span class="tok-op">+</span>  i<span class="tok-op">*</span>nb1);

    <span class="tok-type">int</span> <span class="tok-type">half</span> <span class="tok-op">=</span> dim <span class="tok-op">/</span> <span class="tok-num">2</span>;
    <span class="tok-kw">if</span> (dim <span class="tok-op">%</span> <span class="tok-num">2</span> <span class="tok-op">!=</span> <span class="tok-num">0</span> <span class="tok-op">&&</span> j <span class="tok-op">==</span> <span class="tok-type">half</span>) {
        embed_data[<span class="tok-num">2</span> <span class="tok-op">*</span> <span class="tok-type">half</span>] <span class="tok-op">=</span> <span class="tok-num">0.f</span>;
    }

    <span class="tok-kw">if</span> (j <span class="tok-op">>=</span> <span class="tok-type">half</span>) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-type">float</span> timestep <span class="tok-op">=</span> timesteps[i];
    <span class="tok-type">float</span> freq <span class="tok-op">=</span> (<span class="tok-type">float</span>)<span class="tok-fn">expf</span>(<span class="tok-op">-</span><span class="tok-fn">logf</span>(max_period) <span class="tok-op">*</span> j <span class="tok-op">/</span> <span class="tok-type">half</span>);
    <span class="tok-type">float</span> arg <span class="tok-op">=</span> timestep <span class="tok-op">*</span> freq;
    embed_data[j] <span class="tok-op">=</span> <span class="tok-fn">cosf</span>(arg);
    embed_data[j <span class="tok-op">+</span> <span class="tok-type">half</span>] <span class="tok-op">=</span> <span class="tok-fn">sinf</span>(arg);
}

<span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">timestep_embedding_f32_cuda</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> x, <span class="tok-type">float</span> <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> <span class="tok-type">int</span> ne00, <span class="tok-kw">const</span> <span class="tok-type">int</span> nb1,
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Embedding: sinusoidal timestep; diffusion; elementwise sin/cos.

**Annotations:**

- Sinusoidal embedding: sin/cos of timestep × inverse frequencies.- Full file is short (47 lines); complete kernel shown.- Not checked: WebGPU twin.
<a id="emb-4-xformers-triton-index_select_cat-k_index_select_catpy"></a>
## EMB-4. xFormers Triton index_select_cat (`k_index_select_cat.py`) [#](#emb-4-xformers-triton-index_select_cat-k_index_select_catpy)
**Provenance:** xformers @ `bad12945` · `xformers/ops/_triton/k_index_select_cat.py` L11–L60 (fwd kernel, abridged) + L82–L126 (bwd) · license BSD-style · language Triton Python · backend Triton · status verified-source, abridged.

The README long-tail name `k_index_select_cat` is a real Triton kernel here: forward + backward index-select-concat (gather rows by index, concatenate). Used in attention/embedding paths. Recorded because the README lists this exact name.

<pre><code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">index_select_cat_fwd_kernel</span><span class="tok-op">(</span>
    output_ptr<span class="tok-op">,</span>  <span class="tok-com"># *Pointer* to output tensor.</span>
    source_ptr<span class="tok-op">,</span>  <span class="tok-com"># *Pointer* to source tensor.</span>
    index_ptr<span class="tok-op">,</span>  <span class="tok-com"># *Pointer* to index tensor.</span>
    num_indices<span class="tok-op">,</span>
    num_cols<span class="tok-op">,</span>
    stride0<span class="tok-op">,</span>  <span class="tok-com"># Stride information of source tensor.</span>
    stride1<span class="tok-op">,</span>
    BLOCK_SIZE_INDEX<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com"># Number of indices each program should process.</span>
    BLOCK_SIZE_COL<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com"># Number of cols each program should process.</span>
<span class="tok-op">)</span><span class="tok-op">:</span>
    pid0 <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span>axis<span class="tok-op">=</span><span class="tok-num">0</span><span class="tok-op">)</span>  <span class="tok-com"># We use 2D launch grid</span>
    pid1 <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span>axis<span class="tok-op">=</span><span class="tok-num">1</span><span class="tok-op">)</span>

    indices <span class="tok-op">=</span> pid0 <span class="tok-op">*</span> BLOCK_SIZE_INDEX <span class="tok-op">+</span> tl<span class="tok-op">.</span>arange<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">,</span> BLOCK_SIZE_INDEX<span class="tok-op">)</span>
    rows <span class="tok-op">=</span> tl<span class="tok-op">.</span>load<span class="tok-op">(</span>index_ptr <span class="tok-op">+</span> indices<span class="tok-op">,</span> mask<span class="tok-op">=</span><span class="tok-op">(</span>indices <span class="tok-op"><</span> num_indices<span class="tok-op">)</span><span class="tok-op">)</span>
    cols <span class="tok-op">=</span> pid1 <span class="tok-op">*</span> BLOCK_SIZE_COL <span class="tok-op">+</span> tl<span class="tok-op">.</span>arange<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">,</span> BLOCK_SIZE_COL<span class="tok-op">)</span>

    source_offsets <span class="tok-op">=</span> source_ptr <span class="tok-op">+</span> rows<span class="tok-op">[</span><span class="tok-op">:</span><span class="tok-op">,</span> <span class="tok-kw">None</span><span class="tok-op">]</span> <span class="tok-op">*</span> stride0 <span class="tok-op">+</span> cols<span class="tok-op">[</span><span class="tok-kw">None</span><span class="tok-op">,</span> <span class="tok-op">:</span><span class="tok-op">]</span> <span class="tok-op">*</span> stride1
    mask <span class="tok-op">=</span> <span class="tok-op">(</span>indices<span class="tok-op">[</span><span class="tok-op">:</span><span class="tok-op">,</span> <span class="tok-kw">None</span><span class="tok-op">]</span> <span class="tok-op"><</span> num_indices<span class="tok-op">)</span> <span class="tok-op">&</span> <span class="tok-op">(</span>cols<span class="tok-op">[</span><span class="tok-kw">None</span><span class="tok-op">,</span> <span class="tok-op">:</span><span class="tok-op">]</span> <span class="tok-op"><</span> num_cols<span class="tok-op">)</span>
    output <span class="tok-op">=</span> tl<span class="tok-op">.</span>load<span class="tok-op">(</span>source_offsets<span class="tok-op">,</span> mask<span class="tok-op">=</span>mask<span class="tok-op">)</span>

    output_offsets <span class="tok-op">=</span> output_ptr <span class="tok-op">+</span> indices<span class="tok-op">[</span><span class="tok-op">:</span><span class="tok-op">,</span> <span class="tok-kw">None</span><span class="tok-op">]</span> <span class="tok-op">*</span> stride0 <span class="tok-op">+</span> cols<span class="tok-op">[</span><span class="tok-kw">None</span><span class="tok-op">,</span> <span class="tok-op">:</span><span class="tok-op">]</span> <span class="tok-op">*</span> stride1
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** Gather+concat: index select; Triton; fwd+bwd.

**Annotations:**

- Fwd + bwd index-select-concat in Triton.- README long-tail name verified as real symbol.- Not checked: full body.
<a id="emb-5-llamacpp-webgpu--vulkan--opencl-gatherscatter"></a>
## EMB-5. llama.cpp WebGPU / Vulkan / OpenCL gather+scatter [#](#emb-5-llamacpp-webgpu--vulkan--opencl-gatherscatter)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/get_rows.wgsl` L7–L60 + `set_rows.wgsl` + `set_rows_quant.wgsl` + `ggml/src/ggml-vulkan/vulkan-shaders/get_rows.comp` L8–L45 + `get_rows_back.comp` + `get_rows_quant.comp` + `ggml/src/ggml-opencl/kernels/get_rows.cl` L62–L100 + `set_rows.cl` L14–L55 (`abridged`) · license MIT · languages WGSL/SPIR-V/OpenCL · backends WebGPU/Vulkan/OpenCL · status verified-source, abridged.

Three backends carry the gather/scatter family. The Vulkan `get_rows_back.comp` (README long-tail `get_rows_back`) is the backward/scatter variant. kernels.md records these under get_rows/embedding.

<pre><code><span class="tok-kw">fn</span> <span class="tok-fn">copy_elements</span>(src_base<span class="tok-op">:</span> <span class="tok-type">u32</span>, dst_base<span class="tok-op">:</span> <span class="tok-type">u32</span>, offset<span class="tok-op">:</span> <span class="tok-type">u32</span>) {
    dst[(dst_base <span class="tok-op">/</span> <span class="tok-num">4</span>) <span class="tok-op">+</span> offset] <span class="tok-op">=</span> src[(src_base <span class="tok-op">/</span> <span class="tok-num">4</span>) <span class="tok-op">+</span> offset];
}
<span class="tok-pre">#endif</span>

<span class="tok-pre">#ifdef</span> <span class="tok-type">F32</span>
<span class="tok-kw">fn</span> <span class="tok-fn">copy_elements</span>(src_base<span class="tok-op">:</span> <span class="tok-type">u32</span>, dst_base<span class="tok-op">:</span> <span class="tok-type">u32</span>, offset<span class="tok-op">:</span> <span class="tok-type">u32</span>) {
    dst[dst_base <span class="tok-op">+</span> offset] <span class="tok-op">=</span> src[src_base <span class="tok-op">+</span> offset];
}
<span class="tok-pre">#endif</span>

<span class="tok-pre">#ifdef</span> <span class="tok-type">F16</span>
<span class="tok-kw">fn</span> <span class="tok-fn">copy_elements</span>(src_base<span class="tok-op">:</span> <span class="tok-type">u32</span>, dst_base<span class="tok-op">:</span> <span class="tok-type">u32</span>, offset<span class="tok-op">:</span> <span class="tok-type">u32</span>) {
    dst[dst_base <span class="tok-op">+</span> offset] <span class="tok-op">=</span> <span class="tok-type">f32</span>(src[src_base <span class="tok-op">+</span> offset]);
}
<span class="tok-pre">#endif</span>

<span class="tok-pre">#ifdef</span> <span class="tok-type">I32</span>
<span class="tok-kw">fn</span> <span class="tok-fn">copy_elements</span>(src_base<span class="tok-op">:</span> <span class="tok-type">u32</span>, dst_base<span class="tok-op">:</span> <span class="tok-type">u32</span>, offset<span class="tok-op">:</span> <span class="tok-type">u32</span>) {
    dst[dst_base <span class="tok-op">+</span> offset] <span class="tok-op">=</span> src[src_base <span class="tok-op">+</span> offset];
}
<span class="tok-pre">#endif</span>

<span class="tok-pre">#ifdef</span> BF16
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Gather/scatter; three backends; quantized variants.

**Annotations:**

- `copy_elements` overloads handle type/shape variants.- Vulkan `get_rows_back` = backward/scatter.- Not checked: full bodies.
