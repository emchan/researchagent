# Top-k / argsort + sampling [#](#top-k--argsort--sampling)
Canonical row: [`kernels.md` § Argmax / argsort / top-k](docs/kernels.html). `argmax`, `argsort`, `topk`, `top-k`, `top-k-mask`, `grouped_topk`, `topk-moe`, `topk_radix`, top-k+top-p, temperature+softmax sampling, repetition penalties. Source-present across CUDA, SYCL, Vulkan, OpenCL, WebGPU, Triton, and the SGLang JIT top-k.

<a id="topk-1-llamacpp-cuda-radix-top-k-top-kcu"></a>
## TOPK-1. llama.cpp CUDA radix top-k (`top-k.cu`) [#](#topk-1-llamacpp-cuda-radix-top-k-top-kcu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/top-k.cu` L143–L175 (`top_k_radix_select`, abridged) + L99 (`top_k_radix_init`) + L107 (`top_k_radix_histogram`) + L175 (`top_k_radix_gather`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Radix top-k: histogram over bit-ranges, then select the k-th value, then gather. Four kernels (init/histogram/select/gather) implement the radix selection. The README long-tail names `top-k`, `top-k-mask`, `topk_radix` map here; the Vulkan `topk_radix_select.comp` and `topk_nary_search.comp` are twins, and `top-k-mask.cu` is the masked variant.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">top_k_radix_select</span>(
        <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> block_histograms,
        top_k_radix_state <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> states,
        <span class="tok-type">int</span> blocks_per_row,
        <span class="tok-type">int</span> shift) {
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NBINS <span class="tok-op">=</span> <span class="tok-num">1</span> <span class="tok-op"><<</span> RADIX_BITS;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> row <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> tid <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">__shared__</span> <span class="tok-type">int</span> histogram[NBINS];

    <span class="tok-type">int</span> count <span class="tok-op">=</span> <span class="tok-num">0</span>;
    <span class="tok-kw">for</span> (<span class="tok-type">int</span> row_block <span class="tok-op">=</span> <span class="tok-num">0</span>; row_block <span class="tok-op"><</span> blocks_per_row; <span class="tok-op">++</span>row_block) {
        <span class="tok-kw">const</span> <span class="tok-type">size_t</span> offset <span class="tok-op">=</span> ((<span class="tok-type">size_t</span>) row <span class="tok-op">*</span> blocks_per_row <span class="tok-op">+</span> row_block) <span class="tok-op">*</span> NBINS;
        count <span class="tok-op">+=</span> block_histograms[offset <span class="tok-op">+</span> tid];
    }
    histogram[tid] <span class="tok-op">=</span> count;
    <span class="tok-kw">__syncthreads</span>();

    <span class="tok-kw">if</span> (tid <span class="tok-op">==</span> <span class="tok-num">0</span>) {
        top_k_radix_state state <span class="tok-op">=</span> states[row];
        <span class="tok-type">int</span> bin <span class="tok-op">=</span> NBINS <span class="tok-op">-</span> <span class="tok-num">1</span>;
        <span class="tok-kw">while</span> (bin <span class="tok-op">></span> <span class="tok-num">0</span> <span class="tok-op">&&</span> histogram[bin] <span class="tok-op"><</span> state.rank) {
            state.rank <span class="tok-op">-=</span> histogram[bin<span class="tok-op">--</span>];
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Top-k: radix selection; histogram+select+gather.

**Annotations:**

- Radix selection: histogram → select → gather.- Four-kernel pipeline.- Not checked: mask variant, Vulkan twins.
<a id="topk-2-llamacpp-cuda-argsort-argsortcu"></a>
## TOPK-2. llama.cpp CUDA argsort (`argsort.cu`) [#](#topk-2-llamacpp-cuda-argsort-argsortcu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/argsort.cu` L202–L260 (`k_argsort_f32_i32`, abridged) + L13/L23 (init kernels) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Bitonic/radix argsort for sampling (sort logits to sample). The OpenCL `argsort.cl` and Vulkan `argsort.comp`/`argsort_large.comp`/`topk_argsort.comp` are twins. The README long-tail `argsort` maps here.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">k_argsort_f32_i32</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> x, <span class="tok-type">int</span> <span class="tok-op">*</span> dst, <span class="tok-kw">const</span> <span class="tok-type">int</span> ncols, <span class="tok-type">int</span> ncols_pad) {
    <span class="tok-kw">const</span> <span class="tok-type">int</span> row <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;

    <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> x_row <span class="tok-op">=</span> x <span class="tok-op">+</span> row <span class="tok-op">*</span> ncols;
    <span class="tok-kw">extern</span> <span class="tok-kw">__shared__</span> <span class="tok-type">int</span> dst_row[];

    <span class="tok-com">// initialize indices</span>
    <span class="tok-kw">for</span> (<span class="tok-type">int</span> col <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x; col <span class="tok-op"><</span> ncols_pad; col <span class="tok-op">+=</span> <span class="tok-kw">blockDim</span>.x) {
        dst_row[col] <span class="tok-op">=</span> col;
    }

    <span class="tok-kw">__syncthreads</span>();

    <span class="tok-kw">for</span> (<span class="tok-type">int</span> k <span class="tok-op">=</span> <span class="tok-num">2</span>; k <span class="tok-op"><=</span> ncols_pad; k <span class="tok-op">*=</span> <span class="tok-num">2</span>) {
        <span class="tok-kw">for</span> (<span class="tok-type">int</span> j <span class="tok-op">=</span> k <span class="tok-op">/</span> <span class="tok-num">2</span>; j <span class="tok-op">></span> <span class="tok-num">0</span>; j <span class="tok-op">/=</span> <span class="tok-num">2</span>) {
            <span class="tok-kw">for</span> (<span class="tok-type">int</span> col <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x; col <span class="tok-op"><</span> ncols_pad; col <span class="tok-op">+=</span> <span class="tok-kw">blockDim</span>.x) {
                bitonic_step<span class="tok-op"><</span>order<span class="tok-op">></span>(x_row, dst_row, ncols, col, k, j);
            }
            <span class="tok-kw">__syncthreads</span>();
        }
    }

    <span class="tok-com">// copy the result to dst without the padding</span>
    <span class="tok-kw">for</span> (<span class="tok-type">int</span> col <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x; col <span class="tok-op"><</span> ncols; col <span class="tok-op">+=</span> <span class="tok-kw">blockDim</span>.x) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Argsort: sort indices; sampling support.

**Annotations:**

- Argsort for sampling.- Not checked: algorithm (bitonic vs radix).
<a id="topk-3-sglang-jit-fast-top-k-fast_topkcuh"></a>
## TOPK-3. SGLang JIT fast top-k (`fast_topk.cuh`) [#](#topk-3-sglang-jit-fast-top-k-fast_topkcuh)
**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/jit/csrc/elementwise/fast_topk.cuh` L214–L250 (`fast_topk_kernel`, abridged) · license Apache-2.0 · language CUDA C++ (JIT-compiled) · backend CUDA/ROCm · status verified-source, abridged.

A JIT-compiled per-row top-k over ragged rows (`fast_topk_kernel<kTopK, kUsePDL>`): naive path for short rows, radix-select for long rows, with PDL (programmatic dependent launch) support (`device::PDLWaitPrimary/TriggerSecondary`). The Python wrapper (`fast_topk.py` L21 `_jit_fast_topk_module`) compiles per-topk-value. This is source fusion of selection + PDL launch optimization.

<pre><code>def <span class="tok-fn">_jit_fast_topk_module</span>(topk<span class="tok-op">:</span> <span class="tok-type">int</span>) <span class="tok-op">-></span> Module<span class="tok-op">:</span>
    <span class="tok-str">""</span><span class="tok-str">"Compile and cache the JIT fast top-k module for a given k."</span><span class="tok-str">""</span>
<span class="tok-pre">    # Checks</span> on the compile key live here, <span class="tok-kw">not</span> in `fast_topk`<span class="tok-op">:</span> `cache_once`
<span class="tok-pre">    # keys</span> on `topk`, so <span class="tok-kw">this</span> runs once per specialisation.
    <span class="tok-kw">if</span> topk <span class="tok-kw">not</span> in _FAST_TOPK_SUPPORTED_K<span class="tok-op">:</span>
        raise <span class="tok-fn">RuntimeError</span>(
            f<span class="tok-str">"Unsupported topk {topk}. Supported: {_FAST_TOPK_SUPPORTED_K}"</span>
        )
    args <span class="tok-op">=</span> <span class="tok-fn">make_cpp_args</span>(topk, <span class="tok-fn">is_arch_support_pdl</span>())
    <span class="tok-kw">return</span> <span class="tok-fn">load_jit</span>(
        <span class="tok-str">"fast_topk"</span>,
        <span class="tok-op">*</span>args,
        cuda_files<span class="tok-op">=</span>[<span class="tok-str">"elementwise/fast_topk.cuh"</span>],
        cuda_wrappers<span class="tok-op">=</span>[(<span class="tok-str">"fast_topk"</span>, f<span class="tok-str">"FastTopKKernel<{args}>::run"</span>)],
    )

def <span class="tok-fn">fast_topk</span>(
    score<span class="tok-op">:</span> torch.Tensor,
    lengths<span class="tok-op">:</span> torch.Tensor,
    topk<span class="tok-op">:</span> <span class="tok-type">int</span>,
    row_starts<span class="tok-op">:</span> Optional[torch.Tensor] <span class="tok-op">=</span> None,
) <span class="tok-op">-></span> torch.Tensor<span class="tok-op">:</span>
    <span class="tok-str">""</span>"
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Top-k: ragged rows; naive/radix paths; PDL launch.

**Annotations:**

- Naive vs radix-select path by row length.- PDL (programmatic dependent launch) hooks in source.- JIT-compiled per topk value.- Not checked: radix_select_topk body.
<a id="topk-4-triton-grouped-top-k-triton_kernelstopkpy"></a>
## TOPK-4. Triton grouped top-k (`triton_kernels/topk.py`) [#](#topk-4-triton-grouped-top-k-triton_kernelstopkpy)
**Provenance:** triton @ `a75aa4e5` · `python/triton_kernels/triton_kernels/topk_details/_topk_forward.py` L15–L90 (`fpval_to_key`, `get_topmask_and_fullmask`, abridged) · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The `triton_kernels` top-k for MoE routing (grouped top-k): converts FP values to sortable keys (`fpval_to_key`), computes top-masks. The README long-tail names `grouped_topk`, `topk-moe` map to this family (the CUDA `topk-moe.cu` is §MOE-2). The `topk_backward.py` sibling provides gradients.

<pre><code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">fpval_to_key</span><span class="tok-op">(</span>x<span class="tok-op">)</span><span class="tok-op">:</span>
    tm<span class="tok-op">,</span> fm <span class="tok-op">=</span> get_topmask_and_fullmask<span class="tok-op">(</span>x<span class="tok-op">)</span>
    <span class="tok-kw">return</span> x <span class="tok-op">^</span> tl<span class="tok-op">.</span>where<span class="tok-op">(</span><span class="tok-op">(</span>x <span class="tok-op">&</span> tm<span class="tok-op">)</span> <span class="tok-op">!=</span> <span class="tok-num">0</span><span class="tok-op">,</span> fm<span class="tok-op">,</span> tm<span class="tok-op">)</span>

<span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">key_to_fpval</span><span class="tok-op">(</span>x<span class="tok-op">)</span><span class="tok-op">:</span>
    tm<span class="tok-op">,</span> fm <span class="tok-op">=</span> get_topmask_and_fullmask<span class="tok-op">(</span>x<span class="tok-op">)</span>
    <span class="tok-kw">return</span> x <span class="tok-op">^</span> tl<span class="tok-op">.</span>where<span class="tok-op">(</span><span class="tok-op">(</span>x <span class="tok-op">&</span> tm<span class="tok-op">)</span> <span class="tok-op">==</span> <span class="tok-num">0</span><span class="tok-op">,</span> fm<span class="tok-op">,</span> tm<span class="tok-op">)</span>

<span class="tok-com"># stable top-k tie-breaks to value with smaller index</span>
<span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">indx_to_key</span><span class="tok-op">(</span>indx<span class="tok-op">,</span> N_EXPTS_PAD<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">)</span><span class="tok-op">:</span>
    <span class="tok-kw">return</span> N_EXPTS_PAD <span class="tok-op">-</span> indx

<span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">key_to_indx</span><span class="tok-op">(</span>indx<span class="tok-op">,</span> N_EXPTS_PAD<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">)</span><span class="tok-op">:</span>
    <span class="tok-kw">return</span> N_EXPTS_PAD <span class="tok-op">-</span> indx

<span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** Grouped top-k: MoE routing; Triton; fwd+bwd.

**Annotations:**

- FP→sortable-key conversion for exact top-k.- Top-mask computation.- Not checked: full body.
<a id="topk-5-llamacpp-webgpu-argmax--argsort"></a>
## TOPK-5. llama.cpp WebGPU argmax + argsort [#](#topk-5-llamacpp-webgpu-argmax--argsort)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/argmax.wgsl` L32–L90 + `argsort.wgsl` + `argsort_merge.wgsl` (abridged) · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

WebGPU argmax/argsort for sampling. The OpenCL `argmax.cl`/`argsort.cl` and Vulkan `argmax.comp`/`topk_argsort.comp`/`topk_moe.comp` complete the cross-backend set. kernels.md records these under Argmax/argsort/top-k.

<code><span class="tok-kw">fn</span> <span class="tok-fn">main</span>(<span class="tok-pre">@builtin</span>(workgroup_id) wid<span class="tok-op">:</span> <span class="tok-type">vec3</span><span class="tok-op"><</span><span class="tok-type">u32</span><span class="tok-op">></span>,
        <span class="tok-pre">@builtin</span>(local_invocation_id) lid<span class="tok-op">:</span> <span class="tok-type">vec3</span><span class="tok-op"><</span><span class="tok-type">u32</span><span class="tok-op">></span>) {
    <span class="tok-kw">let</span> row_idx <span class="tok-op">=</span> params.offset_src <span class="tok-op">+</span> wid.x <span class="tok-op">*</span> params.ne0;
    <span class="tok-kw">var</span> local_pair <span class="tok-op">=</span> <span class="tok-fn">Pair</span>(FLOAT_MIN, <span class="tok-op">-</span><span class="tok-num">1</span>);
<span class="tok-pre">#ifdef</span> <span class="tok-type">VEC4</span>
    <span class="tok-kw">for</span> (<span class="tok-kw">var</span> col <span class="tok-op">=</span> lid.x; col <span class="tok-op"><</span> params.ne0<span class="tok-op">/</span>VEC_SIZE; col <span class="tok-op">+=</span> WG_SIZE) {
        <span class="tok-kw">let</span> vec_val <span class="tok-op">=</span> src[row_idx <span class="tok-op">/</span> VEC_SIZE <span class="tok-op">+</span> col];
        <span class="tok-kw">for</span> (<span class="tok-kw">var</span> v <span class="tok-op">=</span> <span class="tok-num">0u</span>; v <span class="tok-op"><</span> VEC_SIZE; v<span class="tok-op">++</span>) {
            <span class="tok-kw">let</span> val <span class="tok-op">=</span> vec_val[v];
            <span class="tok-kw">if</span> (val <span class="tok-op">>=</span> local_pair.value) {
                local_pair <span class="tok-op">=</span> <span class="tok-fn">Pair</span>(val, <span class="tok-type">i32</span>(col <span class="tok-op">*</span> VEC_SIZE <span class="tok-op">+</span> v));
            }
        }
    }
<span class="tok-pre">#else</span>
    <span class="tok-kw">for</span> (<span class="tok-kw">var</span> col <span class="tok-op">=</span> lid.x; col <span class="tok-op"><</span> params.ne0; col <span class="tok-op">+=</span> WG_SIZE) {
        <span class="tok-kw">if</span> (src[row_idx <span class="tok-op">+</span> col] <span class="tok-op">>=</span> local_pair.value) {
            local_pair <span class="tok-op">=</span> <span class="tok-fn">Pair</span>(src[row_idx <span class="tok-op">+</span> col], <span class="tok-type">i32</span>(col));
        }
    }
<span class="tok-pre">#endif</span>
    shared_max[lid.x] <span class="tok-op">=</span> local_pair;
    <span class="tok-fn">workgroupBarrier</span>();
    <span class="tok-kw">var</span> offset<span class="tok-op">:</span> <span class="tok-type">u32</span> <span class="tok-op">=</span> WG_SIZE <span class="tok-op">>></span> <span class="tok-num">1</span>;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Argmax/argsort: sampling; WebGPU/OpenCL/Vulkan.

**Annotations:**

- Argmax + argsort (+ merge variant).- Not checked: full bodies.
<a id="topk-6-vllm-moe-top-k--softmax-routing--see-moe-4moe-10"></a>
## TOPK-6. vLLM MoE top-k + softmax routing — see MOE-4/MOE-10 [#](#topk-6-vllm-moe-top-k--softmax-routing--see-moe-4moe-10)
**Provenance:** vllm @ `81132543` · `csrc/moe/grouped_topk_kernels.cu` (MOE-4) + `topk_softmax_kernels.cu` (MOE-10) · status verified-source.

Cross-reference: the vLLM MoE routing top-k kernels are excerpted as MOE-4 and MOE-10. The `topk_softplus_sqrt_*` family (10+ dtype files) are instantiation variants recorded in kernels.md.

*No code block — see notes.*

**Family fields:** See MOE-4/MOE-10.

**Annotations:**

- See MOE-4, MOE-10.
