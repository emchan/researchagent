# Grouped / MoE GEMM [#](#grouped--moe-gemm)
Canonical rows: [`kernels.md` § Grouped / MoE GEMM](docs/kernels.html). Ragged expert dispatch, routing top-k, expert combine, and quantized MoE variants all appear. The routing/top-k kernels are excerpted under Top-k (§TOPK); the combine/reduction kernel under Long-tail (§LT-9).

<a id="moe-1-llamacpp-cuda-moe-indexed-gemm-mm_ids_helper"></a>
## MOE-1. llama.cpp CUDA MoE-indexed GEMM (`mm_ids_helper`) [#](#moe-1-llamacpp-cuda-moe-indexed-gemm-mm_ids_helper)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/mmid.cu` L79–L160 (`abridged`) · symbol: `mm_ids_helper` · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The MoE-indexed GEMM helper maps expert ids to tile ranges so that `MUL_MAT_ID` can compute per-expert GEMMs in one launch. The tile-spec machinery (`ggml_cuda_mm_id_tile_spec`, used by `mul_mat_q` in GEMM-2) is what lets the same kernel serve dense, MoE, and fused gate/up/GLU shapes.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">mm_ids_helper</span>(
        <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> ids,
        <span class="tok-type">int32_t</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> ids_src1, <span class="tok-type">int32_t</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> ids_dst, ggml_cuda_mm_id_tile_spec <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> tile_spec,
        <span class="tok-kw">const</span> <span class="tok-type">int</span> n_tokens, <span class="tok-kw">const</span> <span class="tok-type">int</span> n_expert_used_var, <span class="tok-kw">const</span> <span class="tok-type">int</span> nchannels_y, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> tile_width,
        <span class="tok-kw">const</span> <span class="tok-type">int</span> si1, <span class="tok-kw">const</span> <span class="tok-type">int</span> sis1, <span class="tok-kw">const</span> <span class="tok-kw">bool</span> write_inverse, <span class="tok-kw">const</span> <span class="tok-type">int</span> ne_store) {
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> warp_size <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_get_physical_warp_size</span>();
    <span class="tok-kw">const</span> <span class="tok-type">int</span> n_expert_used <span class="tok-op">=</span> n_expert_used_template <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">?</span> n_expert_used_var <span class="tok-op">:</span> n_expert_used_template;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> expert <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x; <span class="tok-com">// The expert this CUDA block handles.</span>

    <span class="tok-kw">extern</span> <span class="tok-kw">__shared__</span> <span class="tok-type">char</span> data_mm_ids_helper[];
    mm_ids_helper_store <span class="tok-op">*</span> store <span class="tok-op">=</span> (mm_ids_helper_store <span class="tok-op">*</span>) data_mm_ids_helper;

    <span class="tok-type">int</span> nex_prev   <span class="tok-op">=</span> <span class="tok-num">0</span>; <span class="tok-com">// Number of columns for experts with a lower index.</span>
    <span class="tok-type">int</span> n_dumped   <span class="tok-op">=</span> <span class="tok-num">0</span>; <span class="tok-com">// Number of data values that have been dumped to output buffers.</span>
    <span class="tok-type">int</span> it_compact <span class="tok-op">=</span> <span class="tok-num">0</span>; <span class="tok-com">// Running index for the compact slice of this expert.</span>

    <span class="tok-com">// Step 1:   Iterate over n_tokens, increment nex_prev to determine the output indices, fill up store.</span>
    <span class="tok-com">// Step 1.5: If the store does not have enough space to hold all values, iterate over the rest of the tokens just to increment nex_prev.</span>
    <span class="tok-com">// Step 2:   Dump the stored values using nex_prev to get the correct output indices.</span>
    <span class="tok-com">// Step 3:   If we were not able to process all values, resume at the index up to which we were able to dump the output and re-do.</span>

    <span class="tok-kw">if</span> <span class="tok-kw">constexpr</span> (n_expert_used_template <span class="tok-op">==</span> <span class="tok-num">0</span>) {
        <span class="tok-com">// Generic implementation:</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M: per-expert ragged; dispatch: tile-spec indirection; accumulation: FP32; boundary: per-expert row counts.

**Annotations:**

- Tile-spec indirection is the ragged-dispatch mechanism: per-expert row counts become tile counts.- Not checked: host-side tile-spec construction (`ggml-cuda.cu`).
<a id="moe-2-llamacpp-cuda-moe-top-k-routing-topk_moe_cuda"></a>
## MOE-2. llama.cpp CUDA MoE top-k routing (`topk_moe_cuda`) [#](#moe-2-llamacpp-cuda-moe-top-k-routing-topk_moe_cuda)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/topk-moe.cu` L157–L235 (`abridged`) · symbol: `topk_moe_cuda` · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

MoE routing top-k: selects the top-k experts per token from router logits. The SYCL twin (`topk-moe.cpp`, §MOE-3) and the Vulkan shader (`topk_moe.comp`, present in tree) implement the same selection; the Triton `triton_kernels/topk.py` grouped-topk (§TOPK-4) is the portable analogue.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">topk_moe_cuda</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>         logits,
                              <span class="tok-type">float</span> <span class="tok-op">*</span>               weights,
                              <span class="tok-type">int32_t</span> <span class="tok-op">*</span>             ids,
                              <span class="tok-type">float</span> <span class="tok-op">*</span>               bias,
                              <span class="tok-kw">const</span> <span class="tok-type">int</span>             n_rows,
                              <span class="tok-kw">const</span> <span class="tok-type">int</span>             n_expert_used,
                              <span class="tok-kw">const</span> <span class="tok-type">float</span>           clamp_val,
                              <span class="tok-kw">const</span> <span class="tok-type">float</span>           scale_val,
                              <span class="tok-kw">const</span> topk_moe_config config) {
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> warp_size <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_get_physical_warp_size</span>();

<span class="tok-pre">#if</span> <span class="tok-fn">defined</span>(GGML_USE_MUSA)
    <span class="tok-com">// MUSA: every warp of a partially filled block must reach the barrier below.</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> row <span class="tok-op">=</span> <span class="tok-fn">MIN</span>(<span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> <span class="tok-kw">blockDim</span>.y <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.y, n_rows <span class="tok-op">-</span> <span class="tok-num">1</span>);
<span class="tok-pre">#else</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> row <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> <span class="tok-kw">blockDim</span>.y <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.y;
<span class="tok-pre">#endif</span> <span class="tok-com">// defined(GGML_USE_MUSA)</span>
    <span class="tok-kw">if</span> (row <span class="tok-op">>=</span> n_rows) {
        <span class="tok-kw">return</span>;
    }

    logits <span class="tok-op">+=</span> n_experts <span class="tok-op">*</span> row;
    weights <span class="tok-op">+=</span> n_expert_used <span class="tok-op">*</span> row;
    ids <span class="tok-op">+=</span> n_experts <span class="tok-op">*</span> row;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** top-k per token; ragged expert counts; accumulation: n/a (selection).

**Annotations:**

- Routing top-k is a reduction/selection kernel; see §TOPK for the selection mechanics.- Not checked: exact sort/radix strategy (in-file).
<a id="moe-3-llamacpp-sycl-moe-top-k-routing-topk-moecpp"></a>
## MOE-3. llama.cpp SYCL MoE top-k routing (`topk-moe.cpp`) [#](#moe-3-llamacpp-sycl-moe-top-k-routing-topk-moecpp)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/topk-moe.cpp` L1–L80 (`abridged`) · symbol: file-level · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

SYCL counterpart of MOE-2; same routing semantics, SYCL workgroup mapping.

<pre><code><span class="tok-pre">#include</span> <span class="tok-op"><</span>cfloat<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>initializer_list<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>vector<span class="tok-op">></span>

<span class="tok-pre">#include</span> <span class="tok-str">"ggml.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"ggml-impl.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"ggml-backend-impl.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"topk-moe.hpp"</span>

<span class="tok-com">// SYCL port of ggml-cuda/topk-moe.cu. The kernel is a translation of the CUDA no-bias, no-PDL</span>
<span class="tok-com">// path of topk_moe_cuda; the fusion-detection helpers below are ported near-verbatim from</span>
<span class="tok-com">// ggml-cuda.cu (pure graph / pointer inspection, backend-agnostic). Bias is not implemented here:</span>
<span class="tok-com">// if a routing bias is detected, the fusion is declined and the eager path runs unchanged.</span>

<span class="tok-kw">struct</span> ggml_sycl_topk_moe_args {
    <span class="tok-kw">bool</span> sigmoid{};
    <span class="tok-kw">bool</span> softmax{};
    <span class="tok-kw">bool</span> delayed_softmax{};
    <span class="tok-kw">bool</span> prob_bias{};
    <span class="tok-kw">bool</span> norm{};
    <span class="tok-kw">bool</span> scale{};
};

<span class="tok-kw">struct</span> topk_moe_config {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As MOE-2.

**Annotations:**

- Cross-ref MOE-2.
<a id="moe-4-vllm-cuda-grouped-top-k-fused-routing-kernel"></a>
## MOE-4. vLLM CUDA grouped top-k fused routing kernel [#](#moe-4-vllm-cuda-grouped-top-k-fused-routing-kernel)
**Provenance:** vllm @ `81132543` · `csrc/moe/grouped_topk_kernels.cu` L480–L560 (`abridged`) · symbols: `grouped_topk_fused_kernel`, `grouped_topk_fused_small_expert_count_kernel`, warp-level variants (L929, L1102) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

vLLM's fused MoE routing: grouped top-k over expert logits with fused sigmoid/softplus scoring variants (`topk_softplus_sqrt*.cu` siblings in the same directory are per-dtype instantiations). The `__launch_bounds__(BlockDim)` warp-level kernel (L929) and the `WarpTopKLaunchConfig` variant (L1102) show two launch configurations for different expert counts.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">grouped_topk_fused_kernel</span>(
    T<span class="tok-op">*</span> scores, <span class="tok-type">float</span><span class="tok-op">*</span> topk_values, IdxT<span class="tok-op">*</span> topk_indices, BiasT <span class="tok-kw">const</span><span class="tok-op">*</span> bias,
    <span class="tok-kw">bool</span> <span class="tok-kw">const</span><span class="tok-op">*</span> is_padding, <span class="tok-type">int64_t</span> <span class="tok-kw">const</span> num_tokens, <span class="tok-type">int64_t</span> <span class="tok-kw">const</span> num_experts,
    <span class="tok-type">int64_t</span> <span class="tok-kw">const</span> n_group, <span class="tok-type">int64_t</span> <span class="tok-kw">const</span> topk_group, <span class="tok-type">int64_t</span> <span class="tok-kw">const</span> topk,
    <span class="tok-kw">bool</span> renormalize, <span class="tok-type">double</span> routed_scaling_factor) {
  <span class="tok-type">int32_t</span> <span class="tok-kw">const</span> token_id <span class="tok-op">=</span> <span class="tok-kw">static_cast</span><span class="tok-op"><</span><span class="tok-type">int32_t</span><span class="tok-op">></span>(<span class="tok-kw">blockIdx</span>.x);
  <span class="tok-kw">if</span> (token_id <span class="tok-op">>=</span> num_tokens) {
    <span class="tok-kw">return</span>;
  }

  <span class="tok-type">int32_t</span> <span class="tok-kw">const</span> warp_id <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x <span class="tok-op">/</span> WARP_SIZE;
  <span class="tok-type">int32_t</span> <span class="tok-kw">const</span> lane_id <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x <span class="tok-op">%</span> WARP_SIZE;

  <span class="tok-type">int32_t</span> <span class="tok-kw">const</span> n_group_i32 <span class="tok-op">=</span> <span class="tok-kw">static_cast</span><span class="tok-op"><</span><span class="tok-type">int32_t</span><span class="tok-op">></span>(n_group);
  <span class="tok-type">int32_t</span> <span class="tok-kw">const</span> topk_group_i32 <span class="tok-op">=</span> <span class="tok-kw">static_cast</span><span class="tok-op"><</span><span class="tok-type">int32_t</span><span class="tok-op">></span>(topk_group);
  <span class="tok-type">int32_t</span> <span class="tok-kw">const</span> topk_i32 <span class="tok-op">=</span> <span class="tok-kw">static_cast</span><span class="tok-op"><</span><span class="tok-type">int32_t</span><span class="tok-op">></span>(topk);
  <span class="tok-type">int32_t</span> <span class="tok-kw">const</span> num_experts_i32 <span class="tok-op">=</span> <span class="tok-kw">static_cast</span><span class="tok-op"><</span><span class="tok-type">int32_t</span><span class="tok-op">></span>(num_experts);

  <span class="tok-type">int32_t</span> <span class="tok-kw">const</span> num_warps <span class="tok-op">=</span> <span class="tok-kw">blockDim</span>.x <span class="tok-op">/</span> WARP_SIZE;
  <span class="tok-kw">if</span> (warp_id <span class="tok-op">>=</span> n_group_i32 <span class="tok-op">||</span> num_warps <span class="tok-op"><</span> n_group_i32) {
    <span class="tok-kw">return</span>;
  }

  <span class="tok-type">int32_t</span> <span class="tok-kw">const</span> num_experts_per_group <span class="tok-op">=</span> num_experts_i32 <span class="tok-op">/</span> n_group_i32;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** top-k per token grouped by expert; scoring: sigmoid/softplus/sqrt variants; accumulation: FP32.

**Annotations:**

- Multiple launch configs in one file = shape-adaptive routing.- The `topk_softplus_sqrt_*` family (10+ files) are dtype/instantiation variants — recorded in kernels.md, not individually excerpted.- Not checked: per-config launch parameters (host-side).
<a id="moe-5-sglang-triton-fused-moe-kernel-fused_moe_kernel"></a>
## MOE-5. SGLang Triton fused MoE kernel (`fused_moe_kernel`) [#](#moe-5-sglang-triton-fused-moe-kernel-fused_moe_kernel)
**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/moe/fused_moe_triton_kernels.py` L313–L420 (`abridged`) · symbol: `@triton.jit def fused_moe_kernel` · license Apache-2.0 · language Triton Python · backend Triton (CUDA/ROCm) · status verified-source, abridged.

The canonical portable fused MoE GEMM: one Triton kernel computes, per output tile, the routed expert GEMM with fused activation (silu/relu) and, in the `A_OUTPUT_SLICES == 2` path, the gate/up split. The GPTQ/AWQ variant (`fused_moe_kernel_gptq_awq`, L84) adds weight dequantization. This is source fusion in Triton: routing is done host-side (block tables), the GEMM+activation is fused in-kernel.

<code><span class="tok-kw">def</span> <span class="tok-fn">fused_moe_kernel</span><span class="tok-op">(</span>
    <span class="tok-com"># Pointers to matrices</span>
    a_ptr<span class="tok-op">,</span>
    a_desc<span class="tok-op">,</span>
    b_ptr<span class="tok-op">,</span>
    b_desc<span class="tok-op">,</span>
    bias_ptr<span class="tok-op">,</span>
    c_ptr<span class="tok-op">,</span>
    a_scale_ptr<span class="tok-op">,</span>
    b_scale_ptr<span class="tok-op">,</span>
    topk_weights_ptr<span class="tok-op">,</span>
    sorted_token_ids_ptr<span class="tok-op">,</span>
    expert_ids_ptr<span class="tok-op">,</span>
    num_tokens_post_padded_ptr<span class="tok-op">,</span>
    add_mask_ptr<span class="tok-op">,</span>
    <span class="tok-com"># Matrix dimensions</span>
    N<span class="tok-op">,</span>
    K<span class="tok-op">,</span>
    EM<span class="tok-op">,</span>
    num_valid_tokens<span class="tok-op">,</span>
    <span class="tok-com"># The stride variables represent how much to increase the ptr by when</span>
    <span class="tok-com"># moving by 1 element in a particular dimension. E.g. `stride_am` is</span>
    <span class="tok-com"># how much to increase `a_ptr` by to get the element one row down</span>
    <span class="tok-com"># (A has M rows).</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** M: routed tokens per expert; ragged via block tables; A/B: FP16/BF16 or GPTQ-quantized; epilogue: silu/relu fused; accumulation: FP32; tiling: BLOCK_SIZE_M/N/K; boundary: masked tail tiles.

**Annotations:**

- `A_OUTPUT_SLICES == 2` branch = gate/up dual-slice path (fused GLU inside the GEMM).- The GPTQ/AWQ sibling (L84) dequantizes weights inside the kernel.- Not checked: autotune configs (host-side).
<a id="moe-6-triton-tutorial-grouped-gemm-08-grouped-gemm"></a>
## MOE-6. Triton tutorial grouped GEMM (08-grouped-gemm) [#](#moe-6-triton-tutorial-grouped-gemm-08-grouped-gemm)
**Provenance:** triton @ `a75aa4e5` · `python/tutorials/08-grouped-gemm.py` L93–L230 (`abridged`) · symbol: `@triton.jit` kernel(s) · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The official Triton tutorial for grouped GEMM (the MoE pattern): multiple independent GEMMs in one launch, indexed by group offsets. Educational but source-present; complements MOE-5 (production) and MOE-1 (llama.cpp).

<code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">grouped_matmul_kernel</span><span class="tok-op">(</span>
    <span class="tok-com"># device tensor of matrices pointers</span>
    group_a_ptrs<span class="tok-op">,</span>
    group_b_ptrs<span class="tok-op">,</span>
    group_c_ptrs<span class="tok-op">,</span>
    <span class="tok-com"># device tensor of gemm sizes. its shape is [group_size, 3]</span>
    <span class="tok-com"># dim 0 is group_size, dim 1 is the values of &lt;M, N, K&gt; of each gemm</span>
    group_gemm_sizes<span class="tok-op">,</span>
    <span class="tok-com"># device tensor of leading dimension sizes. its shape is [group_size, 3]</span>
    <span class="tok-com"># dim 0 is group_size, dim 1 is the values of &lt;lda, ldb, ldc&gt; of each gemm</span>
    g_lds<span class="tok-op">,</span>
    <span class="tok-com"># number of gemms</span>
    group_size<span class="tok-op">,</span>
    <span class="tok-com"># number of virtual SM</span>
    NUM_SM<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    <span class="tok-com"># tile sizes</span>
    BLOCK_SIZE_M<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    BLOCK_SIZE_N<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    BLOCK_SIZE_K<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
<span class="tok-op">)</span><span class="tok-op">:</span>
    tile_idx <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">)</span>
    last_problem_end <span class="tok-op">=</span> <span class="tok-num">0</span>
    <span class="tok-kw">for</span> g <span class="tok-kw">in</span> <span class="tok-bi">range</span><span class="tok-op">(</span>group_size<span class="tok-op">)</span><span class="tok-op">:</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** M: per-group; ragged via offsets; accumulation: FP32; tiling: BLOCK_SIZE_M/N/K; boundary: per-group masks.

**Annotations:**

- Group offsets index per-GEMM shapes; one launch serves all groups.- Not checked: autotune configs.
<a id="moe-7-vllm-rocm-moe-q4-gemm-rdna3"></a>
## MOE-7. vLLM ROCm MoE Q4 GEMM (RDNA3) [#](#moe-7-vllm-rocm-moe-q4-gemm-rdna3)
**Provenance:** vllm @ `81132543` · `csrc/rocm/moe_q_gemm_rdna3.cu` L121–L200 (`abridged`) · symbol: `moe_gemm_q4_kernel_rdna3` (two definitions, L121/L478 — arch-gated) · license Apache-2.0 · language CUDA/HIP · backend ROCm/HIP (RDNA3) · status verified-source, abridged.

RDNA3 MoE quantized GEMM: WMMA-based Q4 expert GEMM, arch-gated like GEMM-9. The duplicate symbol at L478 reflects the arch-gating pattern (non-RDNA3 builds get stubs).

<code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">moe_gemm_q4_kernel_rdna3</span>(
    <span class="tok-kw">const</span> T<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> a,                  <span class="tok-com">// [size_m, size_k] or [M*topk, K]</span>
    T<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> c,                        <span class="tok-com">// [M*topk, size_n] pre-zeroed</span>
    <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> b_q_weight,  <span class="tok-com">// [E, K/8, N] packed</span>
    <span class="tok-kw">const</span> T<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> b_scales,           <span class="tok-com">// [E, groups, N]</span>
    <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> b_qzeros,    <span class="tok-com">// [E, groups, N/8] packed</span>
    <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> topk_weights,   <span class="tok-com">// [M*topk] or nullptr</span>
    <span class="tok-kw">const</span> <span class="tok-type">int32_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> sorted_token_ids,
    <span class="tok-kw">const</span> <span class="tok-type">int32_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> expert_ids,
    <span class="tok-kw">const</span> <span class="tok-type">int32_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> num_tokens_post_padded,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> size_m,  <span class="tok-com">// total tokens (original M, or M*topk for w2)</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> size_n,  <span class="tok-com">// output features per expert</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> size_k,  <span class="tok-com">// input features</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> groups,  <span class="tok-com">// K / group_size</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> top_k,   <span class="tok-com">// routing top-k (1 for w2 pass)</span>
    <span class="tok-com">// Per-expert strides (in elements, not bytes)</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> expert_weight_stride,  <span class="tok-com">// (K/8) * N</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> expert_scales_stride,  <span class="tok-com">// groups * N</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> expert_zeros_stride,   <span class="tok-com">// groups * (N/8)</span>
    <span class="tok-kw">const</span> <span class="tok-kw">bool</span> mul_topk_weight,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> output_topk) {  <span class="tok-com">// >0: reduce output by token_id/output_topk</span>
  <span class="tok-kw">const</span> <span class="tok-type">int</span> t <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> token_block <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> offset_n <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y <span class="tok-op">*</span> BLOCK_KN_SIZE <span class="tok-op">*</span> <span class="tok-num">4</span>;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M: routed tokens; A: Q4; accumulation: FP32; tensor cores: WMMA (RDNA3); boundary: arch-gated.

**Annotations:**

- Two `moe_gemm_q4_kernel_rdna3` definitions = arch-gated compilation (see GEMM-9 L61/L343 comments).- Not checked: WMMA intrinsic shapes.
<a id="moe-8-deepgemm-sm100-fp8fp4-mega-moe-inference-kernel"></a>
## MOE-8. DeepGEMM sm100 FP8/FP4 mega-MoE inference kernel [#](#moe-8-deepgemm-sm100-fp8fp4-mega-moe-inference-kernel)
**Provenance:** deep-gemm @ `09e7d8e7` · `deep_gemm/include/deep_gemm/impls/sm100_fp8_fp4_mega_moe_inference.cuh` L1–L60 (`abridged`) · symbol: file-level (kernel entry later in file) · license MIT · language CUDA C++ · backend CUDA (sm100) · status verified-source, abridged; kernel body `not-checked` (file is long).

DeepGEMM ships a dedicated mega-MoE inference kernel for Blackwell: FP8/FP4 grouped GEMM with the same tcgen05/TMA machinery as GEMM-1, specialized for the MoE inference shape (many small expert GEMMs). The `sm100_bf16_mega_moe_inference.cuh` sibling is the BF16 variant. Recorded so the CUDA mega-MoE row is source-backed.

<pre><code><span class="tok-pre">#pragma</span> once

<span class="tok-pre">#include</span> <span class="tok-op"><</span>cstdint<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cutlass<span class="tok-op">/</span>arch<span class="tok-op">/</span>barrier.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cutlass<span class="tok-op">/</span>arch<span class="tok-op">/</span>reg_reconfig.h<span class="tok-op">></span>

<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>common<span class="tok-op">/</span>math.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>common<span class="tok-op">/</span>tma_copy.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>common<span class="tok-op">/</span>utils.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>comm<span class="tok-op">/</span>barrier.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>layout<span class="tok-op">/</span>sym_buffer.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>layout<span class="tok-op">/</span>mega_moe_inference.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>mma<span class="tok-op">/</span>sm100.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>scheduler<span class="tok-op">/</span>mega_moe<span class="tok-op">/</span>inference.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>ptx<span class="tok-op">/</span>tcgen05.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>ptx<span class="tok-op">/</span>tma.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>ptx<span class="tok-op">/</span>math.cuh<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>deep_gemm<span class="tok-op">/</span>ptx<span class="tok-op">/</span>utils.cuh<span class="tok-op">></span>

<span class="tok-kw">namespace</span> deep_gemm {

<span class="tok-kw">template</span> <span class="tok-op"><</span>
    <span class="tok-type">uint32_t</span> kNumMaxTokensPerRank,
    <span class="tok-type">uint32_t</span> kHidden, <span class="tok-type">uint32_t</span> kIntermediateHidden,
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M: per-expert ragged; A/B: FP8/FP4 block-scaled; accumulation: FP32 TMEM; tiling: persistent; boundary: grouped layout asserts.

**Annotations:**

- Same scheduler/index machinery as GEMM-1 (grouped layout args).- Not checked: kernel body (file long; entry point later).
<a id="moe-9-llamacpp-opencl-moe-quantized-gemm-gemm_moe_q4_k_q8_1_dp4acl"></a>
## MOE-9. llama.cpp OpenCL MoE quantized GEMM (`gemm_moe_q4_k_q8_1_dp4a.cl`) [#](#moe-9-llamacpp-opencl-moe-quantized-gemm-gemm_moe_q4_k_q8_1_dp4acl)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-opencl/kernels/gemm_moe_q4_k_q8_1_dp4a.cl` L59–L110 (`abridged`) · symbol: `kernel_gemm_moe_q4_k_q8_1_dp4a` · license MIT · language OpenCL C · backend OpenCL · status verified-source, abridged.

OpenCL MoE GEMM with the same filename-encoded accumulation path as QMM-6 (`_q8_1`, `_dp4a`, `_f32`, `_coopmat` suffixes; the `gemm_moe_*` family has 20+ files covering Q4_0..Q8_0, K-quants, MXFP4). kernels.md records this family under OpenCL.

<pre><code>kernel <span class="tok-type">void</span> <span class="tok-fn">kernel_gemm_moe_q4_k_q8_1_dp4a</span>(
        __read_only  image1d_buffer_t src0_q,   <span class="tok-com">// q4_K weights (transposed, packed nibbles)</span>
        __global     <span class="tok-type">half</span> <span class="tok-op">*</span>           src0_d,   <span class="tok-com">// per-superblock scale</span>
        __global     <span class="tok-type">half</span> <span class="tok-op">*</span>           src0_dm,  <span class="tok-com">// per-superblock min</span>
        __global     uchar <span class="tok-op">*</span>          src0_s,   <span class="tok-com">// 6-bit scale/min codes</span>
        __global     uint <span class="tok-op">*</span>           src1_qa,  <span class="tok-com">// q8_1 activations: int8 quants (as uint, 4/elem)</span>
        __global     <span class="tok-type">half</span> <span class="tok-op">*</span>           src1_da,  <span class="tok-com">// q8_1 per-block scale  [tok_slot * ne00/32]</span>
        __global     <span class="tok-type">half</span> <span class="tok-op">*</span>           src1_sa,  <span class="tok-com">// q8_1 per-block sum*d  [tok_slot * ne00/32]</span>
        __global     uint <span class="tok-op">*</span>           src2,     <span class="tok-com">// post-router (orig out positions)</span>
        __global     ushort <span class="tok-op">*</span>         src2_emap,<span class="tok-com">// tile -> expert id</span>
        __write_only image1d_buffer_t dst,
        __global     <span class="tok-type">int</span> <span class="tok-op">*</span>            total_tiles,
        uint ne00,
        uint ne01,
        <span class="tok-type">int</span>  is_ragged                          <span class="tok-com">// 1: compute only real tokens per tile</span>
) {
    <span class="tok-kw">const</span> uint block_id_m <span class="tok-op">=</span> <span class="tok-fn">get_global_id</span>(<span class="tok-num">1</span>); <span class="tok-com">// m_tile</span>
    <span class="tok-kw">const</span> uint block_id_n <span class="tok-op">=</span> <span class="tok-fn">get_global_id</span>(<span class="tok-num">2</span>); <span class="tok-com">// n_tile</span>

    <span class="tok-kw">if</span> (block_id_n <span class="tok-op">>=</span> total_tiles[<span class="tok-num">0</span>]) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-kw">const</span> uint lid <span class="tok-op">=</span> <span class="tok-fn">get_local_id</span>(<span class="tok-num">0</span>);          <span class="tok-com">// 0..63, == this WI's output row in the M-tile</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As MOE-1/MOE-2; OpenCL DP4A/FMA accumulation variants.

**Annotations:**

- Filename suffix = accumulation path (source-present).- Not checked: per-device selection.
<a id="moe-10-vllm-cuda-top-k--softmax-moe-routing-topk_softmax_kernelscu"></a>
## MOE-10. vLLM CUDA top-k + softmax MoE routing (`topk_softmax_kernels.cu`) [#](#moe-10-vllm-cuda-top-k--softmax-moe-routing-topk_softmax_kernelscu)
**Provenance:** vllm @ `81132543` · `csrc/moe/topk_softmax_kernels.cu` L165–L230 (`abridged`) · symbol: `moeTopK` (L165), `__launch_bounds__(TPB)` kernels (L80, L141) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

The classic vLLM MoE routing kernel: top-k over expert logits with fused softmax (the `moeTopK` kernel). The `topk_softplus_sqrt_*` family in the same directory are the newer scoring variants (MOE-4). Together they show routing evolved in source: sigmoid → softplus+sqrt → grouped fused.

<pre><code><span class="tok-kw">__launch_bounds__</span>(TPB) <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">moeTopK</span>(
    <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> inputs_after_softmax,
    <span class="tok-kw">const</span> <span class="tok-kw">bool</span><span class="tok-op">*</span> finished,
    <span class="tok-type">float</span><span class="tok-op">*</span> output,
    IndType<span class="tok-op">*</span> indices,
    <span class="tok-type">int</span><span class="tok-op">*</span> source_rows,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> num_experts,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> k,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> start_expert,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> end_expert,
    <span class="tok-kw">const</span> <span class="tok-kw">bool</span> renormalize,
    <span class="tok-kw">const</span> <span class="tok-type">float</span><span class="tok-op">*</span> bias,
    <span class="tok-kw">const</span> <span class="tok-type">double</span> routed_scaling_factor,
    <span class="tok-kw">const</span> <span class="tok-kw">bool</span><span class="tok-op">*</span> is_padding)
{

    <span class="tok-kw">using</span> cub_kvp <span class="tok-op">=</span> cub<span class="tok-op">::</span>KeyValuePair<span class="tok-op"><</span><span class="tok-type">int</span>, <span class="tok-type">float</span><span class="tok-op">></span>;
    <span class="tok-kw">using</span> BlockReduce <span class="tok-op">=</span> cub<span class="tok-op">::</span>BlockReduce<span class="tok-op"><</span>cub_kvp, TPB<span class="tok-op">></span>;
    <span class="tok-kw">__shared__</span> <span class="tok-kw">typename</span> BlockReduce<span class="tok-op">::</span>TempStorage tmpStorage;

    cub_kvp thread_kvp;
    cub<span class="tok-op">::</span>ArgMax arg_max;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> num_rows <span class="tok-op">=</span> <span class="tok-kw">gridDim</span>.x;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** top-k per token; softmax/softplus scoring; accumulation: FP32.

**Annotations:**

- `moeTopK` is the legacy path; `grouped_topk_fused_kernel` (MOE-4) the newer one — both source-present.- Not checked: which path is default per model (host-side dispatch).
<a id="moe-11-pytorch-xpu-grouped-gemm-dispatch-groupedblascpp--delegation-no-handwritten-kernel"></a>
## MOE-11. PyTorch XPU grouped GEMM dispatch (`GroupedBlas.cpp`) — delegation, no handwritten kernel [#](#moe-11-pytorch-xpu-grouped-gemm-dispatch-groupedblascpp--delegation-no-handwritten-kernel)
**Provenance:** pytorch @ `80de7d11` · `aten/src/ATen/native/xpu/GroupedBlas.cpp` L1–L40 (checks/dispatch; `abridged`) · symbols: `_check_scales_fp8_rowwise`, `_check_scales_blocked`, `check_swizzle` · license BSD-style · language C++ · backend XPU (Intel) · status verified-source (dispatch layer); kernels delegated to oneAPI/SYCL (`not-checked`).

PyTorch XPU grouped GEMM is a dispatch/check layer: FP8 rowwise vs blocked scale checks and swizzle validation, then delegation to the XPU backend (oneAPI). Recorded as `no-snippet-found` for a handwritten XPU grouped-GEMM kernel in this clone — the dispatch layer is the source-present evidence.

<pre><code><span class="tok-pre">#include</span> <span class="tok-op"><</span>c10<span class="tok-op">/</span>core<span class="tok-op">/</span>Scalar.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>c10<span class="tok-op">/</span>core<span class="tok-op">/</span>ScalarType.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>c10<span class="tok-op">/</span>util<span class="tok-op">/</span>Exception.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>c10<span class="tok-op">/</span>util<span class="tok-op">/</span>SmallVector.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>c10<span class="tok-op">/</span>util<span class="tok-op">/</span><span class="tok-kw">typeid</span>.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cstdint<span class="tok-op">></span>
<span class="tok-pre">#define</span> TORCH_ASSERT_ONLY_METHOD_OPERATORS
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>Context.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>Dispatch.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>ExpandUtils.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>OpMathType.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>TensorUtils.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>core<span class="tok-op">/</span>Tensor.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>native<span class="tok-op">/</span>GroupedMMUtils.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>native<span class="tok-op">/</span>Resize.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>native<span class="tok-op">/</span>ScaledBlasUtils.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>native<span class="tok-op">/</span>mkldnn<span class="tok-op">/</span>xpu<span class="tok-op">/</span>detail<span class="tok-op">/</span>oneDNN.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>c10<span class="tok-op">/</span>util<span class="tok-op">/</span>MaybeOwned.h<span class="tok-op">></span>

<span class="tok-pre">#ifndef</span> AT_PER_OPERATOR_HEADERS
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>Functions.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>NativeFunctions.h<span class="tok-op">></span>
<span class="tok-pre">#else</span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>ops<span class="tok-op">/</span>_grouped_mm_native.h<span class="tok-op">></span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M: per-group; A/B: FP8 rowwise/blocked scales; delegation: oneAPI/SYCL.

**Annotations:**

- Scale-format checks (`_check_scales_fp8_rowwise`, `_check_scales_blocked`) document the supported quantization layouts.- Not checked: underlying XPU kernel library.
<a id="moe-12-tvm-cutlass-grouped-gemm--see-gemm-17"></a>
## MOE-12. TVM CUTLASS grouped GEMM — see GEMM-17 [#](#moe-12-tvm-cutlass-grouped-gemm--see-gemm-17)
**Provenance:** tvm @ `5c101a6c` · `src/runtime/extra/contrib/cutlass/fp16_group_gemm_sm90.cu` (excerpted as GEMM-17) · status verified-source.

Cross-reference: the TVM grouped-GEMM wrapper (GEMM-17) is the MoE grouped-GEMM evidence for the TVM/CUTLASS path.

*No code block — see notes.*

**Family fields:** See GEMM-17.

**Annotations:**

- See GEMM-17.
