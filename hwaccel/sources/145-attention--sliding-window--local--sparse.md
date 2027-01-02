# Attention — sliding window / local / sparse [#](#attention--sliding-window--local--sparse)
Sliding-window, local, and sparse attention are source-present as: llama.cpp `fattn.cu` `flash_attn_mask_to_sparse_indices` (mask→sparse index conversion), `lightning-indexer.cu` (linear-attention-style indexer), SGLang `minimax_sparse_ops` + `qsa/` + `deep_select.py`, vLLM `csrc/attention/dsa/fused_mqa_topk` + `topk/`, Vulkan `flash_attn_sparse_compact.comp`, SGLang SYCL `fattn-sparse.cpp`, and the WebGPU `flash_attn.wgsl` MASK specialization (§ATT-10). Attention sinks appear in the mask/sparse machinery rather than as a named kernel.

<a id="sparse-1-llamacpp-cuda-sparse-attention-index-conversion-flash_attn_mask_to_sparse_indices"></a>
## SPARSE-1. llama.cpp CUDA sparse-attention index conversion (`flash_attn_mask_to_sparse_indices`) [#](#sparse-1-llamacpp-cuda-sparse-attention-index-conversion-flash_attn_mask_to_sparse_indices)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/fattn.cu` L13–L60 (`abridged`) · symbol: `flash_attn_mask_to_sparse_indices` · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Converts a dense attention mask (sliding window / local / arbitrary) into a sparse index list that the flash-attention kernel consumes — the "masking + KV-pruning + indexing" mechanism the README asks about. The SYCL twin is `fattn-sparse.cpp` (§SPARSE-2); the Vulkan sparse variant is `flash_attn_sparse_compact.comp` (§SPARSE-3).

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">flash_attn_mask_to_sparse_indices</span>(
        <span class="tok-kw">const</span> <span class="tok-type">half</span> <span class="tok-op">*</span> mask_ptr, <span class="tok-type">int32_t</span> <span class="tok-op">*</span> indices_ptr, <span class="tok-type">int32_t</span> <span class="tok-op">*</span> counts_ptr, <span class="tok-kw">const</span> <span class="tok-type">int</span> ne30, <span class="tok-kw">const</span> <span class="tok-type">int</span> n_queries,
        <span class="tok-kw">const</span> <span class="tok-type">int</span> n_kv_max, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s31, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s33) {
    <span class="tok-fn">ggml_cuda_pdl_sync</span>();

    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> warp_size <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_get_physical_warp_size</span>();
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> values_per_lane <span class="tok-op">=</span> <span class="tok-num">8</span>;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> tid      <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> warp     <span class="tok-op">=</span> tid <span class="tok-op">/</span> warp_size;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> lane     <span class="tok-op">=</span> tid <span class="tok-op">%</span> warp_size;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> sequence <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> group    <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> q0 <span class="tok-op">=</span> group<span class="tok-op">*</span>ncols1;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> q1 <span class="tok-op">=</span> <span class="tok-fn">min</span>(q0 <span class="tok-op">+</span> ncols1, n_queries);

    <span class="tok-kw">const</span> <span class="tok-type">half</span> <span class="tok-op">*</span> mask <span class="tok-op">=</span> mask_ptr <span class="tok-op">+</span> sequence<span class="tok-op">*</span>s33 <span class="tok-op">+</span> q0<span class="tok-op">*</span>s31;
    <span class="tok-type">int32_t</span> <span class="tok-op">*</span> indices <span class="tok-op">=</span> indices_ptr <span class="tok-op">+</span> (<span class="tok-type">int64_t</span>(sequence)<span class="tok-op">*</span><span class="tok-kw">gridDim</span>.x <span class="tok-op">+</span> group)<span class="tok-op">*</span>n_kv_max;

    <span class="tok-kw">__shared__</span> <span class="tok-type">int</span> warp_offsets[<span class="tok-num">256</span><span class="tok-op">/</span>warp_size];
    <span class="tok-kw">__shared__</span> <span class="tok-type">int</span> row_count;
    <span class="tok-kw">__shared__</span> <span class="tok-type">int</span> chunk_count;

    <span class="tok-kw">if</span> (tid <span class="tok-op">==</span> <span class="tok-num">0</span>) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Sparse: index list from mask; sliding-window/local via mask; KV-pruning: index selection.

**Annotations:**

- Mask→index conversion is the sparse-attention entry point; the attention kernel then gathers only selected KV.- Not checked: downstream gather kernel.
<a id="sparse-2-llamacpp-sycl-sparse-flash-attention-fattn-sparsecpp"></a>
## SPARSE-2. llama.cpp SYCL sparse flash attention (`fattn-sparse.cpp`) [#](#sparse-2-llamacpp-sycl-sparse-flash-attention-fattn-sparsecpp)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/fattn-sparse.cpp` L29–L95 (`abridged`) · symbols: `sparse_fa_compact_mask`, `sparse_fa_gather_rows`, `sparse_fa_gather_mask` · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

The SYCL sparse path compacts masks and gathers rows/masks for sparse attention (three helper kernels in the excerpt). The L205 comment notes a Level Zero ordering subtlety ("a queue memset is not always ordered before the next kernel") — a source-present synchronization note.

<pre><code><span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">sparse_fa_compact_mask</span>(sycl<span class="tok-op">::</span>queue <span class="tok-op">*</span> stream,
                                   <span class="tok-kw">const</span> sycl<span class="tok-op">::</span><span class="tok-type">half</span> <span class="tok-op">*</span> __restrict__ mask,
                                   <span class="tok-type">int32_t</span> <span class="tok-op">*</span> __restrict__ indices,
                                   <span class="tok-type">int32_t</span> <span class="tok-op">*</span> __restrict__ count,
                                   <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> n_kv,
                                   <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> n_kv_g) {
    <span class="tok-kw">constexpr</span> <span class="tok-type">size_t</span> WG <span class="tok-op">=</span> <span class="tok-num">256</span>;
    <span class="tok-kw">const</span> <span class="tok-type">size_t</span> global <span class="tok-op">=</span> (<span class="tok-type">size_t</span>) <span class="tok-fn">GGML_PAD</span>(n_kv, (<span class="tok-type">int64_t</span>) WG);

    stream<span class="tok-op">-></span><span class="tok-fn">parallel_for</span>(
        sycl<span class="tok-op">::</span>nd_range<span class="tok-op"><</span><span class="tok-num">1</span><span class="tok-op">></span>(sycl<span class="tok-op">::</span>range<span class="tok-op"><</span><span class="tok-num">1</span><span class="tok-op">></span>(global), sycl<span class="tok-op">::</span>range<span class="tok-op"><</span><span class="tok-num">1</span><span class="tok-op">></span>(WG)),
        [<span class="tok-op">=</span>](sycl<span class="tok-op">::</span>nd_item<span class="tok-op"><</span><span class="tok-num">1</span><span class="tok-op">></span> item) {
            <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i <span class="tok-op">=</span> (<span class="tok-type">int64_t</span>) item.<span class="tok-fn">get_global_id</span>(<span class="tok-num">0</span>);
            <span class="tok-kw">if</span> (i <span class="tok-op">>=</span> n_kv <span class="tok-op">||</span> <span class="tok-op">!</span>sycl<span class="tok-op">::</span><span class="tok-fn">isfinite</span>((<span class="tok-type">float</span>) mask[i])) {
                <span class="tok-kw">return</span>;
            }

            sycl<span class="tok-op">::</span>atomic_ref<span class="tok-op"><</span><span class="tok-type">int32_t</span>,
                             sycl<span class="tok-op">::</span>memory_order<span class="tok-op">::</span>relaxed,
                             sycl<span class="tok-op">::</span>memory_scope<span class="tok-op">::</span>device,
                             sycl<span class="tok-op">::</span>access<span class="tok-op">::</span>address_space<span class="tok-op">::</span>global_space<span class="tok-op">></span> <span class="tok-fn">ctr</span>(<span class="tok-op">*</span>count);

            <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> pos <span class="tok-op">=</span> ctr.<span class="tok-fn">fetch_add</span>(<span class="tok-num">1</span>);
            <span class="tok-kw">if</span> (pos <span class="tok-op"><</span> (<span class="tok-type">int32_t</span>) n_kv_g) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Sparse: mask compaction + row gather; SYCL queue ordering note.

**Annotations:**

- Three helpers: compact mask, gather rows, gather mask.- L205 comment = source-present sync note (Level Zero memset ordering).- Not checked: attention kernel consuming the sparse indices.
<a id="sparse-3-llamacpp-vulkan-sparse-flash-attention-flash_attn_sparse_compactcomp"></a>
## SPARSE-3. llama.cpp Vulkan sparse flash attention (`flash_attn_sparse_compact.comp`) [#](#sparse-3-llamacpp-vulkan-sparse-flash-attention-flash_attn_sparse_compactcomp)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/flash_attn_sparse_compact.comp` L45–L90 (`abridged`) · symbol: `void main()` · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged.

The Vulkan sparse-attention compact shader: compacts sparse indices/masks before the attention phases (§DEC-4). Part of the Vulkan flash-attention family (`flash_attn.comp`, `flash_attn_cm1/cm2.comp`, `flash_attn_prefill.comp`, `flash_attn_decode_phase_1/2.comp`, `flash_attn_mask_opt.comp`).

<pre><code><span class="tok-type">void</span> <span class="tok-fn">main</span>() {
    <span class="tok-kw">const</span> uint i1 <span class="tok-op">=</span> gl_WorkGroupID.x;
    <span class="tok-kw">const</span> uint i2 <span class="tok-op">=</span> gl_WorkGroupID.y;
    <span class="tok-kw">const</span> uint i3 <span class="tok-op">=</span> gl_WorkGroupID.z;
    <span class="tok-kw">const</span> uint tid <span class="tok-op">=</span> gl_LocalInvocationIndex;

    <span class="tok-kw">const</span> uint m_base   <span class="tok-op">=</span> i3 <span class="tok-op">*</span> p.nbm3 <span class="tok-op">+</span> i2 <span class="tok-op">*</span> p.nbm2 <span class="tok-op">+</span> i1 <span class="tok-op">*</span> p.nbm1;
    <span class="tok-kw">const</span> uint out_base <span class="tok-op">=</span> ((i3 <span class="tok-op">*</span> p.nem2 <span class="tok-op">+</span> i2) <span class="tok-op">*</span> p.nem1 <span class="tok-op">+</span> i1) <span class="tok-op">*</span> p.n_kv_max;

<span class="tok-pre">#ifdef</span> USE_SUBGROUPS
    <span class="tok-kw">const</span> uint sg   <span class="tok-op">=</span> gl_SubgroupID;
    <span class="tok-kw">const</span> uint lane <span class="tok-op">=</span> gl_SubgroupInvocationID;
    <span class="tok-kw">const</span> uint seg  <span class="tok-op">=</span> (p.KV <span class="tok-op">+</span> gl_NumSubgroups <span class="tok-op">-</span> <span class="tok-num">1</span>) <span class="tok-op">/</span> gl_NumSubgroups;
    <span class="tok-kw">const</span> uint seg_begin <span class="tok-op">=</span> <span class="tok-fn">min</span>(sg <span class="tok-op">*</span> seg, p.KV);
    <span class="tok-kw">const</span> uint seg_end   <span class="tok-op">=</span> <span class="tok-fn">min</span>(seg_begin <span class="tok-op">+</span> seg, p.KV);

    <span class="tok-com">// Lanes read consecutive positions, so each step is one coalesced load.</span>
    uint count <span class="tok-op">=</span> <span class="tok-num">0</span>;
    <span class="tok-kw">for</span> (uint k0 <span class="tok-op">=</span> seg_begin; k0 <span class="tok-op"><</span> seg_end; k0 <span class="tok-op">+=</span> gl_SubgroupSize) {
        <span class="tok-kw">const</span> uint k <span class="tok-op">=</span> k0 <span class="tok-op">+</span> lane;
        count <span class="tok-op">+=</span> <span class="tok-fn">subgroupBallotBitCount</span>(<span class="tok-fn">subgroupBallot</span>(k <span class="tok-op"><</span> seg_end <span class="tok-op">&&</span> <span class="tok-fn">is_selected</span>(m_base <span class="tok-op">+</span> k)));
    }
    <span class="tok-kw">if</span> (<span class="tok-fn">subgroupElect</span>()) {
        counts_sh[sg] <span class="tok-op">=</span> count;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Sparse: index compaction; Vulkan specialization constants.

**Annotations:**

- Compaction precedes the phase-1/2 decode or prefill attention.- Not checked: mask_opt variant.
<a id="sparse-4-llamacpp-cuda-lightning-indexer-lightning_indexer_kernel_"></a>
## SPARSE-4. llama.cpp CUDA lightning indexer (`lightning_indexer_kernel_*`) [#](#sparse-4-llamacpp-cuda-lightning-indexer-lightning_indexer_kernel_)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/lightning-indexer.cu` L20–L100 (`abridged`) · symbols: `lightning_indexer_kernel_mma` (L20), `_vec` (L190), `_tile` (L336) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The `lightning-indexer` family (README long-tail list) is a sparse-attention indexer: three kernel variants (MMA, vec, tile) select which KV blocks/tokens to attend to. The Vulkan twin (`lightning_indexer.comp`) and the SGLang `minimax_sparse_ops`/`deep_select.py` are siblings. This is source-present sparse-selection compute, not a name-based inference.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">lightning_indexer_kernel_mma</span>(
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> Q, <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> K, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> W, <span class="tok-kw">const</span> <span class="tok-type">half</span> <span class="tok-op">*</span> M, <span class="tok-type">float</span> <span class="tok-op">*</span> dst,
        <span class="tok-type">int64_t</span> n_stream, <span class="tok-type">int64_t</span> n_batch, <span class="tok-type">int64_t</span> n_kv,
        <span class="tok-type">size_t</span> nb1, <span class="tok-type">size_t</span> nb2, <span class="tok-type">size_t</span> nb3,
        <span class="tok-type">size_t</span> nbq1, <span class="tok-type">size_t</span> nbq2, <span class="tok-type">size_t</span> nbq3,
        <span class="tok-type">size_t</span> nbk1, <span class="tok-type">size_t</span> nbk2, <span class="tok-type">size_t</span> nbk3,
        <span class="tok-type">size_t</span> nbw1, <span class="tok-type">size_t</span> nbw2, <span class="tok-type">size_t</span> nbw3,
        <span class="tok-type">size_t</span> nbm1, <span class="tok-type">size_t</span> nbm2, <span class="tok-type">size_t</span> nbm3,
        <span class="tok-type">int64_t</span> nem3
    ) {
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> MMA_DIM <span class="tok-op">=</span> <span class="tok-num">16</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> WAVE_SIZE <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_get_physical_warp_size</span>();
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> THREADS_PER_BLOCK <span class="tok-op">=</span> WARPS_PER_BLOCK <span class="tok-op">*</span> WAVE_SIZE;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> N_EMBD_PADDED <span class="tok-op">=</span> N_EMBD <span class="tok-op">+</span> <span class="tok-num">8</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> K_VECS_PADDED <span class="tok-op">=</span> K_VECS_PER_BLOCK <span class="tok-op">+</span> <span class="tok-num">8</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> HEAD_CHUNK    <span class="tok-op">=</span> MMA_DIM;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> N_HEAD_CHUNKS <span class="tok-op">=</span> N_HEAD <span class="tok-op">/</span> HEAD_CHUNK;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> N_KV_TILES    <span class="tok-op">=</span> K_VECS_PER_BLOCK <span class="tok-op">/</span> MMA_DIM;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> N_EMBD_TILES  <span class="tok-op">=</span> N_EMBD <span class="tok-op">/</span> MMA_DIM;

    <span class="tok-kw">static_assert</span>(N_HEAD           <span class="tok-op">%</span> MMA_DIM <span class="tok-op">==</span> <span class="tok-num">0</span>, <span class="tok-str">"N_HEAD must be a multiple of 16"</span>);
    <span class="tok-kw">static_assert</span>(N_EMBD           <span class="tok-op">%</span> MMA_DIM <span class="tok-op">==</span> <span class="tok-num">0</span>, <span class="tok-str">"N_EMBD must be a multiple of 16"</span>);
    <span class="tok-kw">static_assert</span>(K_VECS_PER_BLOCK <span class="tok-op">%</span> MMA_DIM <span class="tok-op">==</span> <span class="tok-num">0</span>, <span class="tok-str">"K_VECS_PER_BLOCK must be a multiple of 16"</span>);

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Sparse selection: indexer kernels; MMA/vec/tile variants.

**Annotations:**

- Three variants (MMA/vec/tile) = shape-adaptive sparse selection.- Not checked: selection criterion (in-file).
<a id="sparse-5-sglang-sparse-attention-backends-inventory"></a>
## SPARSE-5. SGLang sparse-attention backends (inventory) [#](#sparse-5-sglang-sparse-attention-backends-inventory)
**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/minimax_sparse_ops/`, `qsa/`, `deep_select.py`, `srt/layers/attention/minimax_sparse/`, `qwen_sparse_attn_backend.py` (inventory; not excerpted — `not-checked`) · license Apache-2.0 · language Python/Triton · backend Triton/CUDA/ROCm · status verified-source (files exist); bodies not excerpted.

SGLang carries several sparse-attention backend families (MiniMax sparse, QSA, DeepSeek V4 sparse decode, Qwen sparse). Recorded as inventory evidence for the sparse/local family on the Triton+ROCm path; §DEC-2 carries the Triton sparse-MLA excerpt.

*No code block — see notes.*

**Family fields:** Sparse/local: multiple backend families; see §DEC-2 for excerpt.

**Annotations:**

- Inventory is the evidence; kernels.md records sglang sparse backends.- Not checked: bodies.
