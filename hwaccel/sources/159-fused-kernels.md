# Fused kernels [#](#fused-kernels)
**Step 14 requirement.** This section documents source-backed fused-kernel implementations and equivalent unfused chains across backends, separating **fusion in source**, **compiler fusion**, **vendor-primitive fusion**, **graph fusion**, **persistent / megakernels**, and **claimed-only fusion**. Fusion is *not* inferred from names: every "fused" claim below is backed by a kernel body that performs multiple logical ops in one launch, or is explicitly marked `no-snippet-found` / `not-checked` / `claimed-only`. No speedups are claimed (no measured evidence is presented here); the analysis describes what fusion *changes* (traffic / launches / allocations / intermediates) and *when it can hurt* (registers / spills / occupancy / serialization), grounded in source comments and findings.md where available.

**What fusion changes (general).** Fusing a chain A→B→C into one kernel: (1) removes intermediate global-memory writes+reads of A's output and B's output (the "intermediate tensor" traffic), (2) removes kernel launches and their synchronization points, (3) removes allocator round-trips for intermediates, (4) improves data locality (B consumes A's output while it is in registers/shared memory). **When fusion hurts:** (1) register pressure rises (more live values per thread) → spills to local memory → occupancy drops; (2) a fused kernel may serialize work that separate kernels would overlap; (3) a fused kernel loses the ability to use a specialized library kernel (e.g. cuBLAS/cutlass) for one stage; (4) launch-config compromises (one grid must serve all stages). The findings.md records real instances of fusion hurting: **#6** (sycl-tla XeRowBroadcast/XeColBroadcast register spills — "Reduces register spills ... to improve occupancy") and **#5** (epilogue double-rounding correctness). These are cited, not inferred.

<a id="fusion-in-source-hand-written-fused-kernels"></a>
## Fusion in source (hand-written fused kernels) [#](#fusion-in-source-hand-written-fused-kernels)
<a id="fuse-1-llamacpp-cuda-gateupglu-fusion-dispatcher-fusioncu"></a>
## FUSE-1. llama.cpp CUDA gate/up/GLU fusion dispatcher (`fusion.cu`) [#](#fuse-1-llamacpp-cuda-gateupglu-fusion-dispatcher-fusioncu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/fusion.cu` L26–L120 (`ggml_cuda_mm_weight_scale_fusable`, `ggml_cuda_should_fuse_mul_mat`, abridged) · license MIT · language CUDA C++ (host dispatcher) · backend CUDA · status verified-source, abridged.

This is the host-side fusion *decision* logic, and it is the honest way to document llama.cpp fusion: rather than claiming "fused" from a name, `fusion.cu` inspects the graph (are `ffn_up`/`ffn_gate` both `MUL_MAT` and `glu` a `GLU`?) and decides whether to route the triple through a fused kernel path. `ggml_cuda_mm_weight_scale_fusable` checks that weight scales are contiguous and per-expert (for MoE) before enabling fusion. The actual fused kernel is `mul_mat_q` with `fusion_available` (GEMM-2). This is **fusion in source** decided at graph-analysis time, with an unfused fallback (separate MUL_MAT + GLU kernels) when the conditions are not met.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">bool</span> <span class="tok-fn">ggml_cuda_mm_weight_scale_fusable</span>(<span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> mm) {
    <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> s <span class="tok-op">=</span> <span class="tok-fn">ggml_get_src_scale</span>(mm, <span class="tok-num">0</span>);
    <span class="tok-kw">return</span> s <span class="tok-op">&&</span> s<span class="tok-op">-></span>type <span class="tok-op">==</span> GGML_TYPE_F32 <span class="tok-op">&&</span> <span class="tok-fn">ggml_is_contiguous</span>(s) <span class="tok-op">&&</span>
        <span class="tok-fn">ggml_nelements</span>(s) <span class="tok-op">==</span> (mm<span class="tok-op">-></span>op <span class="tok-op">==</span> GGML_OP_MUL_MAT_ID <span class="tok-op">?</span> mm<span class="tok-op">-></span>src[<span class="tok-num">0</span>]<span class="tok-op">-></span>ne[<span class="tok-num">2</span>] <span class="tok-op">:</span> <span class="tok-num">1</span>) <span class="tok-op">&&</span>
        (mm<span class="tok-op">-></span>src[<span class="tok-num">0</span>]<span class="tok-op">-></span>type <span class="tok-op">==</span> GGML_TYPE_NVFP4 <span class="tok-op">||</span> mm<span class="tok-op">-></span>src[<span class="tok-num">0</span>]<span class="tok-op">-></span>type <span class="tok-op">==</span> GGML_TYPE_F8_E4M3);
}

<span class="tok-kw">static</span> <span class="tok-kw">bool</span> <span class="tok-fn">ggml_cuda_should_fuse_mul_mat</span>(<span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> ffn_up,
                                          <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> ffn_gate,
                                          <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> glu,
                                          <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> ffn_up_bias <span class="tok-op">=</span> <span class="tok-kw">nullptr</span>,
                                          <span class="tok-kw">const</span> ggml_tensor <span class="tok-op">*</span> ffn_gate_bias <span class="tok-op">=</span> <span class="tok-kw">nullptr</span>) {
    <span class="tok-kw">const</span> <span class="tok-kw">bool</span> has_bias <span class="tok-op">=</span> ffn_up_bias <span class="tok-op">!=</span> <span class="tok-kw">nullptr</span> <span class="tok-op">||</span> ffn_gate_bias <span class="tok-op">!=</span> <span class="tok-kw">nullptr</span>;

    <span class="tok-kw">if</span> (has_bias <span class="tok-op">&&</span> (<span class="tok-op">!</span>ffn_up_bias <span class="tok-op">||</span> <span class="tok-op">!</span>ffn_gate_bias)) {
        <span class="tok-kw">return</span> <span class="tok-kw">false</span>;
    }

    <span class="tok-kw">const</span> <span class="tok-kw">bool</span> is_mul_mat     <span class="tok-op">=</span> ffn_up<span class="tok-op">-></span>op <span class="tok-op">==</span> GGML_OP_MUL_MAT     <span class="tok-op">&&</span> ffn_gate<span class="tok-op">-></span>op <span class="tok-op">==</span> GGML_OP_MUL_MAT     <span class="tok-op">&&</span> glu<span class="tok-op">-></span>op <span class="tok-op">==</span> GGML_OP_GLU;
    <span class="tok-kw">const</span> <span class="tok-kw">bool</span> is_mul_mat_id  <span class="tok-op">=</span> ffn_up<span class="tok-op">-></span>op <span class="tok-op">==</span> GGML_OP_MUL_MAT_ID  <span class="tok-op">&&</span> ffn_gate<span class="tok-op">-></span>op <span class="tok-op">==</span> GGML_OP_MUL_MAT_ID  <span class="tok-op">&&</span> glu<span class="tok-op">-></span>op <span class="tok-op">==</span> GGML_OP_GLU;

    <span class="tok-fn">GGML_ASSERT</span>(ffn_up <span class="tok-op">&&</span> ffn_gate <span class="tok-op">&&</span> glu);

    <span class="tok-kw">if</span> (<span class="tok-op">!</span>is_mul_mat <span class="tok-op">&&</span> <span class="tok-op">!</span>is_mul_mat_id) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Fusion type: source (graph-dispatched). Fuses: gate GEMM + up GEMM + GLU activation. Unfused fallback present.

**Annotations:**

- `ggml_cuda_should_fuse_mul_mat` checks op types (MUL_MAT + MUL_MAT + GLU) and bias presence — fusion is conditional, with unfused fallback.- `ggml_cuda_mm_weight_scale_fusable` gates on scale layout (per-tensor vs per-expert) — source-present precondition.- Unfused equivalent: separate `ggml_cuda_op_mul_mat` + GLU kernel (the fallback path).- This is the canonical example of *not* inferring fusion from names: the dispatcher proves the fusion conditionally exists.
<a id="fuse-2-vllm-fused-mlaropecache-cache_kernels_fusedcu--see-paged-2"></a>
## FUSE-2. vLLM fused MLA+RoPE+cache (`cache_kernels_fused.cu`) — see PAGED-2 [#](#fuse-2-vllm-fused-mlaropecache-cache_kernels_fusedcu--see-paged-2)
**Provenance:** vllm @ `81132543` · `csrc/cache_kernels_fused.cu` L24–L110 (excerpted as PAGED-2) · status verified-source.

Cross-reference: the fused MLA-key-concat + RoPE + cache-insert kernel is excerpted as PAGED-2. Fusion analysis: the unfused chain is `concat_and_cache_mla_kernel` (cache_kernels.cu L492) + a separate RoPE kernel; the fused kernel performs concat+RoPE+insert in one launch, removing the intermediate key-concat tensor write/read and one launch. See §MLA-2 and §PAGED-2 for the body.

*No code block — see notes.*

**Family fields:** Fusion type: source. Fuses: MLA concat + RoPE + cache insert.

**Annotations:**

- See PAGED-2, MLA-2. Fusion type: source. Removes intermediate concat tensor + one launch.
<a id="fuse-3-vllm-fused-qk-normropekv-insert-fused_qknorm_rope_kernelcu-fused_deepseek_v4_qnorm_rope_kv_insert_kernelcu"></a>
## FUSE-3. vLLM fused QK-norm+RoPE+KV-insert (`fused_qknorm_rope_kernel.cu`, `fused_deepseek_v4_qnorm_rope_kv_insert_kernel.cu`) [#](#fuse-3-vllm-fused-qk-normropekv-insert-fused_qknorm_rope_kernelcu-fused_deepseek_v4_qnorm_rope_kv_insert_kernelcu)
**Provenance:** vllm @ `81132543` · `csrc/fused_qknorm_rope_kernel.cu` L104–L185 (`fusedQKNormRopeKernel`, abridged) + L331 (`...NTokenHeads`) + `csrc/fused_deepseek_v4_qnorm_rope_kv_insert_kernel.cu` L480–L560 (MLA-2) + `csrc/fused_minimax_m3_qknorm_rope_kv_insert_kernel.cu` + `csrc/fused_muse_spark_qknorm_rope_kv_insert_*.cu` (inventory) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

A recurring vLLM fusion pattern across model families (DeepSeek-V4, MiniMax-M3, Muse-Spark): QK-norm + RoPE + KV-cache insertion (+ quantization) fused into one kernel. The fusion is source-present (kernel bodies perform norm+rope+insert), and the *family* of these files (5+ model-specific variants) is itself evidence that fusion is a deliberate, repeated engineering pattern here — not a name. The unfused equivalent chain: QK-norm kernel + `rotary_embedding_kernel` (pos_encoding_kernels.cu) + `reshape_and_cache_kernel` (cache_kernels.cu).

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">fusedQKNormRopeKernel</span>(
    <span class="tok-type">void</span><span class="tok-op">*</span> qkv_void,                  <span class="tok-com">// Combined QKV tensor</span>
    <span class="tok-type">int</span> <span class="tok-kw">const</span> num_heads_q,           <span class="tok-com">// Number of query heads</span>
    <span class="tok-type">int</span> <span class="tok-kw">const</span> num_heads_k,           <span class="tok-com">// Number of key heads</span>
    <span class="tok-type">int</span> <span class="tok-kw">const</span> num_heads_v,           <span class="tok-com">// Number of value heads</span>
    <span class="tok-type">float</span> <span class="tok-kw">const</span> eps,                 <span class="tok-com">// Epsilon for RMS normalization</span>
    <span class="tok-type">void</span> <span class="tok-kw">const</span><span class="tok-op">*</span> q_weight_void,       <span class="tok-com">// RMSNorm weights for query</span>
    <span class="tok-type">void</span> <span class="tok-kw">const</span><span class="tok-op">*</span> k_weight_void,       <span class="tok-com">// RMSNorm weights for key</span>
    <span class="tok-type">void</span> <span class="tok-kw">const</span><span class="tok-op">*</span> cos_sin_cache_void,  <span class="tok-com">// Pre-computed cos/sin cache</span>
    <span class="tok-type">int64_t</span> <span class="tok-kw">const</span><span class="tok-op">*</span> position_ids,     <span class="tok-com">// Position IDs for RoPE</span>
    <span class="tok-type">int</span> <span class="tok-kw">const</span> num_tokens,            <span class="tok-com">// Number of tokens</span>
    <span class="tok-type">int</span> <span class="tok-kw">const</span> rotary_dim             <span class="tok-com">// Dimension for RoPE</span>
) {
<span class="tok-pre">#if</span> (<span class="tok-op">!</span><span class="tok-fn">defined</span>(__CUDA_ARCH__) <span class="tok-op">||</span> __CUDA_ARCH__ <span class="tok-op"><</span> <span class="tok-num">800</span>) <span class="tok-op">&&</span> <span class="tok-op">!</span><span class="tok-fn">defined</span>(USE_ROCM)
  <span class="tok-kw">if</span> <span class="tok-kw">constexpr</span> ((std<span class="tok-op">::</span>is_same_v<span class="tok-op"><</span>scalar_t_in, c10<span class="tok-op">::</span><span class="tok-type">BFloat16</span><span class="tok-op">></span>) <span class="tok-op">||</span>
                std<span class="tok-op">::</span>is_same_v<span class="tok-op"><</span>scalar_t_cache, c10<span class="tok-op">::</span><span class="tok-type">BFloat16</span><span class="tok-op">></span>) {
    <span class="tok-kw">return</span>;
  } <span class="tok-kw">else</span> {
<span class="tok-pre">#endif</span>

    <span class="tok-kw">using</span> Converter <span class="tok-op">=</span> vllm<span class="tok-op">::</span>_typeConvert<span class="tok-op"><</span>scalar_t_in<span class="tok-op">></span>;
    <span class="tok-kw">static_assert</span>(Converter<span class="tok-op">::</span>exists,
                  <span class="tok-str">"Input QKV data type is not supported for this CUDA "</span>
                  <span class="tok-str">"architecture or toolkit version."</span>);
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Fusion type: source. Fuses: QK-norm + RoPE + KV insert (+quant). Model-family variants.

**Annotations:**

- Two kernel variants (standard L104, NTokenHeads L331) = shape-adaptive fusion.- Model-family variants (dsv4/minimax/muse) confirm a repeated fusion pattern.- Unfused equivalent: separate norm + RoPE + cache kernels.- Fusion type: source.
<a id="fuse-4-deepgemm-swiglu-epilogue-gemm-sm100_bf16_gemm_nt_with_swiglu_n5632_k1024cuh"></a>
## FUSE-4. DeepGEMM SwiGLU-epilogue GEMM (`sm100_bf16_gemm_nt_with_swiglu_n5632_k1024.cuh`) [#](#fuse-4-deepgemm-swiglu-epilogue-gemm-sm100_bf16_gemm_nt_with_swiglu_n5632_k1024cuh)
**Provenance:** deep-gemm @ `09e7d8e7` · `deep_gemm/include/deep_gemm/experimental/sm100_bf16_gemm_nt_with_swiglu_n5632_k1024.cuh` L110–L180 (`abridged`) + `sm100_bf16_gemm_nt_with_add_norm_n1024_k1024.cuh` + `sm100_bf16_gemm_nt_with_bias_add_norm_n1024_k1024.cuh` + `sm100_bf16_gemm_nt_segmented_k256.cuh` + `sm100_newton_schulz.cuh` (inventory) · license MIT · language CUDA C++ · backend CUDA (sm100) · status verified-source, abridged.

DeepGEMM ships GEMM kernels with fused epilogues: the `with_swiglu` variant applies SwiGLU activation in the GEMM epilogue (the "GEMM + activation" fusion), `with_add_norm` / `with_bias_add_norm` fuse residual-add + norm into the epilogue, and `with_segmented` fuses segmented reduction. The epilogue operators live in `deep_gemm/include/deep_gemm/epilogue/operators.cuh` + `sm100_store_cd*.cuh`. This is **fusion in source** at the GEMM-epilogue level: the activation/norm is part of the kernel's store stage, removing the intermediate GEMM-output write+read. The `experimental/` directory naming (`with_swiglu`, `with_add_norm`) is corroborated by the kernel bodies (epilogue operator init/prefetch, GEMM-1).

<pre><code>CUTLASS_GLOBAL <span class="tok-type">void</span> <span class="tok-kw">__launch_bounds__</span>(kNumThreads, <span class="tok-num">1</span>)
<span class="tok-fn">sm100_bf16_gemm_nt_with_swiglu_n5632_k1024_impl</span>(<span class="tok-type">uint32_t</span> shape_m,
                                                <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> cute<span class="tok-op">::</span>TmaDescriptor tensor_map_a,
                                                <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> cute<span class="tok-op">::</span>TmaDescriptor tensor_map_b,
                                                <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> cute<span class="tok-op">::</span>TmaDescriptor tensor_map_b_tail,
                                                <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> cute<span class="tok-op">::</span>TmaDescriptor tensor_map_cd,
                                                <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> cute<span class="tok-op">::</span>TmaDescriptor tensor_map_cd_tail) {
<span class="tok-pre">#if</span> (<span class="tok-fn">defined</span>(__CUDA_ARCH__) <span class="tok-kw">and</span> (__CUDA_ARCH__ <span class="tok-op">>=</span> <span class="tok-num">1000</span>)) <span class="tok-kw">or</span> <span class="tok-fn">defined</span>(__CLION_IDE__)
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> kUse1SmM64 <span class="tok-op">=</span> kNumMulticast <span class="tok-op">==</span> <span class="tok-num">1</span> <span class="tok-kw">and</span> BLOCK_M <span class="tok-op">==</span> <span class="tok-num">64</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> kUse2SmM64 <span class="tok-op">=</span> kNumMulticast <span class="tok-op">==</span> <span class="tok-num">2</span> <span class="tok-kw">and</span> BLOCK_M <span class="tok-op">==</span> <span class="tok-num">64</span>;
    <span class="tok-kw">using</span> Allocator <span class="tok-op">=</span> cute<span class="tok-op">::</span>conditional_t<span class="tok-op"><</span>kNumMulticast <span class="tok-op">==</span> <span class="tok-num">1</span>, cute<span class="tok-op">::</span>TMEM<span class="tok-op">::</span>Allocator1Sm, cute<span class="tok-op">::</span>TMEM<span class="tok-op">::</span>Allocator2Sm<span class="tok-op">></span>;
    <span class="tok-kw">using</span> MMAOp <span class="tok-op">=</span> cute<span class="tok-op">::</span>conditional_t<span class="tok-op"><</span>kNumMulticast <span class="tok-op">==</span> <span class="tok-num">1</span>, ptx<span class="tok-op">::</span>SM100_MMA_F16BF16_SS, ptx<span class="tok-op">::</span>SM100_MMA_F16BF16_2x1SM_SS<span class="tok-op">></span>;
    <span class="tok-kw">using</span> SharedStorage <span class="tok-op">=</span> SM100BF16GemmWithSwiGLUSharedStorage<span class="tok-op"><</span>
        kNumMulticast, BLOCK_M, BLOCK_N, kNumAStagesOverride, kNumBStagesOverride<span class="tok-op">></span>;
    <span class="tok-fn">DG_STATIC_ASSERT</span>(<span class="tok-kw">sizeof</span>(SharedStorage) <span class="tok-op"><=</span> <span class="tok-num">232448</span>, <span class="tok-str">"SharedStorage exceeds SM100 per-CTA SMEM capacity"</span>);

    <span class="tok-kw">constexpr</span> <span class="tok-type">uint32_t</span> BLOCK_K <span class="tok-op">=</span> <span class="tok-num">64</span>, kShapeN <span class="tok-op">=</span> <span class="tok-num">2816</span>, kShapeK <span class="tok-op">=</span> <span class="tok-num">1024</span>, kNumSwizzleBytes <span class="tok-op">=</span> <span class="tok-num">128</span>, UMMA_K <span class="tok-op">=</span> <span class="tok-num">16</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> kAsymAB <span class="tok-op">=</span> SharedStorage<span class="tok-op">::</span>kAsymAB;
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> kUseCLC <span class="tok-op">=</span> kNumMulticast <span class="tok-op">==</span> <span class="tok-num">2</span> <span class="tok-kw">and</span> BLOCK_N <span class="tok-op">==</span> <span class="tok-num">128</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> kMultiWaveStatic <span class="tok-op">=</span> <span class="tok-kw">not</span> kUseCLC <span class="tok-kw">and</span> kNumMulticast <span class="tok-op">==</span> <span class="tok-num">2</span> <span class="tok-kw">and</span> (kAsymAB <span class="tok-kw">or</span> BLOCK_N <span class="tok-op">></span> <span class="tok-num">80</span>) <span class="tok-kw">and</span> <span class="tok-kw">not</span> (BLOCK_M <span class="tok-op">==</span> <span class="tok-num">64</span> <span class="tok-kw">and</span> BLOCK_N <span class="tok-op">==</span> <span class="tok-num">120</span>);
    <span class="tok-kw">constexpr</span> <span class="tok-type">uint32_t</span> kNumBStageRows <span class="tok-op">=</span> SharedStorage<span class="tok-op">::</span>kNumBStageRows;
    <span class="tok-kw">constexpr</span> <span class="tok-type">uint32_t</span> kNumAStages <span class="tok-op">=</span> SharedStorage<span class="tok-op">::</span>kNumAStages, kNumBStages <span class="tok-op">=</span> SharedStorage<span class="tok-op">::</span>kNumBStages;
    <span class="tok-kw">constexpr</span> <span class="tok-type">uint32_t</span> kNumEpilogueStages <span class="tok-op">=</span> <span class="tok-num">2</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-type">uint32_t</span> kNumNonEpilogueThreads <span class="tok-op">=</span> <span class="tok-num">128</span>, kNumEpilogueThreads <span class="tok-op">=</span> kNumThreads <span class="tok-op">-</span> kNumNonEpilogueThreads;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Fusion type: source (GEMM epilogue). Fuses: GEMM + SwiGLU / add+norm / segmented. sm100.

**Annotations:**

- `with_swiglu` / `with_add_norm` / `with_bias_add_norm` / `with_segmented` = fused-epilogue GEMM variants.- Epilogue operators in `epilogue/operators.cuh` + `sm100_store_cd*.cuh`.- Fusion type: source (GEMM epilogue). Removes intermediate GEMM output traffic.- Not checked: epilogue operator bodies.
<a id="fuse-5-vllm-triton-fused-norms--activation--quant-fused_pre_fc_normspy-activationpy-fused_sigmoid_gate_mulpy-qkv_padded_fp8_quantpy"></a>
## FUSE-5. vLLM Triton fused norms + activation + quant (`fused_pre_fc_norms.py`, `activation.py`, `fused_sigmoid_gate_mul.py`, `qkv_padded_fp8_quant.py`) [#](#fuse-5-vllm-triton-fused-norms--activation--quant-fused_pre_fc_normspy-activationpy-fused_sigmoid_gate_mulpy-qkv_padded_fp8_quantpy)
**Provenance:** vllm @ `81132543` · `vllm/kernels/triton/fused_pre_fc_norms.py` L9–L47 (NORM-5) + `activation.py` L1–L60 (ACT-2, `_gelu_and_mul_sparse_kernel`) + `fused_sigmoid_gate_mul.py` L11–L42 (ACT-4) + `qkv_padded_fp8_quant.py` L1–L60 (QMM-8) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source, abridged.

vLLM's Triton fusion set: `_gelu_and_mul_sparse_kernel` (activation.py) fuses GELU + multiply *and* an inline mean/variance normalization of the gate (the TODO comment at the load site — "Investigate delaying this load to reduce spills for large reductions" — is source-present evidence of the register-pressure cost of fusion). `fused_pre_fc_norms.py` fuses pre-FC norms; `fused_sigmoid_gate_mul.py` fuses sigmoid-gate-mul; `qkv_padded_fp8_quant.py` fuses QKV FP8 quantization with padding. These are **fusion in source** (Triton), and the activation.py TODO comment is a rare source-present acknowledgment that fusion raises register pressure/spills.

<pre><code><span class="tok-com"># SPDX-License-Identifier: Apache-2.0</span>
<span class="tok-com"># SPDX-FileCopyrightText: Copyright contributors to the vLLM project</span>

<span class="tok-kw">import</span> torch
<span class="tok-kw">from</span> torch <span class="tok-kw">import</span> Tensor
<span class="tok-kw">from</span> torch<span class="tok-op">.</span>library <span class="tok-kw">import</span> triton_op<span class="tok-op">,</span> wrap_triton

<span class="tok-kw">from</span> vllm <span class="tok-kw">import</span> ir
<span class="tok-kw">from</span> vllm<span class="tok-op">.</span>platforms <span class="tok-kw">import</span> current_platform
<span class="tok-kw">from</span> vllm<span class="tok-op">.</span>triton_utils <span class="tok-kw">import</span> HAS_TRITON<span class="tok-op">,</span> tl<span class="tok-op">,</span> triton

_MAX_INTERMEDIATE_SIZE <span class="tok-op">=</span> <span class="tok-num">32768</span>
_SUPPORTED_DTYPES <span class="tok-op">=</span> <span class="tok-op">{</span>torch<span class="tok-op">.</span>float16<span class="tok-op">,</span> torch<span class="tok-op">.</span>bfloat16<span class="tok-op">,</span> torch<span class="tok-op">.</span>float32<span class="tok-op">}</span>

<span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">_gelu_and_mul_sparse_kernel</span><span class="tok-op">(</span>
    x_ptr<span class="tok-op">,</span>
    output_ptr<span class="tok-op">,</span>
    d<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    std_multiplier<span class="tok-op">,</span>
    BLOCK_SIZE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
<span class="tok-op">)</span><span class="tok-op">:</span>
    row <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">)</span><span class="tok-op">.</span>to<span class="tok-op">(</span>tl<span class="tok-op">.</span>int64<span class="tok-op">)</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** Fusion type: source (Triton). Fuses: GELU+mul+norm, pre-FC norms, sigmoid-gate-mul, QKV FP8 quant.

**Annotations:**

- `_gelu_and_mul_sparse_kernel` fuses GELU+mul+inline-norm; TODO comment acknowledges spill risk (source-present fusion cost).- Four fused Triton kernels in `vllm/kernels/triton/`.- Fusion type: source (Triton).- The spill TODO is evidence for "when fusion hurts" (registers), cited not inferred.
<a id="fuse-6-sycl-tla-xe-epilogue-fusion-visitor-xe_visitorhpp--fusion-hurting-occupancy-findings-6"></a>
## FUSE-6. sycl-tla Xe epilogue fusion visitor (`xe_visitor.hpp`) — fusion hurting occupancy (findings #6) [#](#fuse-6-sycl-tla-xe-epilogue-fusion-visitor-xe_visitorhpp--fusion-hurting-occupancy-findings-6)
**Provenance:** sycl-tla @ `6274f15d` · `include/cutlass/epilogue/fusion/xe_visitor.hpp` (inventory; findings.md #6) + `include/cutlass/epilogue/collective/xe_epilogue.hpp` (findings.md #5) · license BSD-3-Clause · language SYCL C++ · backend SYCL (Intel Xe) · status verified-source (files exist); body not excerpted (header).

The CUTLASS epilogue-fusion visitor pattern (bias/activation/residual fused into the GEMM epilogue) is ported to SYCL in sycl-tla. findings.md records two real fusion-cost events here: **#6** "Fix register spills in XeRowBroadcast/XeColBroadcast by removing full..." — "Reduces register spills ... to improve occupancy" (fusion raising register pressure → spills → occupancy loss), and **#5** "xe_epilogue: fix identity fast path double-rounding and add EpilogueTile divisibility guard" (fusion introducing a numeric correctness issue). These are cited from findings.md (commit-backed), not inferred. This is the strongest source-tracked evidence in the clone set that fusion can hurt.

*No code block — see notes.*

**Family fields:** Fusion type: source (epilogue visitor). Documented cost: spills (findings #6), rounding (findings #5).

**Annotations:**

- findings.md #6: register spills in XeRowBroadcast/XeColBroadcast (fusion → occupancy loss).- findings.md #5: epilogue double-rounding (fusion → correctness).- Fusion type: source (epilogue visitor), with documented cost.- Not checked: visitor body.
<a id="fuse-7-ascend-aclnn-fused-addrmsnormquant-vendor-primitive-fusion--see-norm-9"></a>
## FUSE-7. Ascend ACLNN fused add+RMSNorm+quant (vendor-primitive fusion) — see NORM-9 [#](#fuse-7-ascend-aclnn-fused-addrmsnormquant-vendor-primitive-fusion--see-norm-9)
**Provenance:** ascend-pytorch @ `4e0f0de2` · `fxrt/fxrt/src/ops/ascend/aclnn/aclnn_add_rms_norm_quant_v2.cpp` L90–L140 (NORM-9) + `aclnn_fused_infer_attention_score.cpp` + `aclnn_ascend_quant_v3.cpp` + `aclnn_contiguous.cpp` (inventory) · license Apache-2.0-style · language C++ (ACLNN wrapper) · backend NPU/Ascend (CANN) · status verified-source (wrapper); underlying kernel is vendor binary.

The Ascend backend exposes vendor-fused ops (`aclnnAddRmsNormQuantV2` = add+RMSNorm+quantize; `aclnnFusedInferAttentionScore` = fused attention) through C++ wrappers. This is **vendor-primitive fusion**: the fusion happens inside the CANN/ACLNN library (binary), not in source-visible kernel code. The wrapper source documents the fused op's interface (parameter order, optional tensors), which is source-present evidence that the fused primitive exists, but the kernel body is `not-checked` (vendor binary). Per README, this is recorded as vendor-primitive fusion, not source fusion.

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
<p>**Family fields:** Fusion type: vendor-primitive. Fuses: add+RMSNorm+quant, fused attention. NPU.

**Annotations:**

- Vendor-primitive fusion: fusion inside CANN/ACLNN binary.- Wrapper source documents fused-op interface (source-present).- Kernel body: vendor binary, `not-checked`.- See NORM-9.
<a id="fuse-8-megakernels--persistent-megakernel-fusion-hazy-research"></a>
## FUSE-8. Megakernels — persistent megakernel fusion (Hazy Research) [#](#fuse-8-megakernels--persistent-megakernel-fusion-hazy-research)
**Provenance:** megakernels @ `7309cec8` · `demos/low-latency-llama/rms_matvec_rope_append.cu` L10–L90 (`rms_qkv_rope_append` struct, abridged) + `upgate.cu` + `matvec_adds.cu` + `attention_partial.cu` + `attention_reduction.cu` + `rms_lm_head.cu` + `llama.cu` (the persistent megakernel driver) + `matvec_pipeline.cuh` · license MIT · language CUDA C++ (ThunderKittens-based) · backend CUDA · status verified-source, abridged.

The megakernels repo (Hazy Research, built on ThunderKittens) is the clearest example of **persistent / megakernel** fusion: a single persistent kernel that runs an entire LLM layer (or more) by chaining operations through a software pipeline. `rms_matvec_rope_append.cu` fuses RMSNorm + matvec + RoPE + KV-append into one megakernel stage (`struct rms_qkv_rope_append` with TK `rv_fl`/`sv_fl` tiles); `upgate.cu` fuses the gate/up projection; `matvec_adds.cu` fuses matvec + residual adds; `llama.cu` is the driver that sequences the whole model. This is fusion by *construction* (one persistent kernel, many logical ops), and the TK tile primitives (`kittens::rv_fl<16>`, `matvec_reduce`) make the fusion explicit in source. The megakernel approach trades occupancy/registers for eliminated launch overhead and intermediate traffic — the classic fusion tradeoff, here a deliberate architecture.

<pre><code><span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-kw">typename</span> Config, <span class="tok-kw">typename</span> Globals<span class="tok-op">></span> <span class="tok-kw">struct</span> rms_qkv_rope_append {
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> opcode <span class="tok-op">=</span>
        OPCODE_RMS_QKV_MatVecRopeAppend; <span class="tok-com">// Op index within the layer --</span>
                                         <span class="tok-com">// controls which barrier to listen to.</span>

    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> K_BLK_START <span class="tok-op">=</span> <span class="tok-num">2048</span> <span class="tok-op">/</span> Globals<span class="tok-op">::</span>matvec_block_size;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> V_BLK_START <span class="tok-op">=</span> <span class="tok-num">2560</span> <span class="tok-op">/</span> Globals<span class="tok-op">::</span>matvec_block_size;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> EXPECTED_ARRIVAL_COUNT <span class="tok-op">=</span> <span class="tok-num">512</span>;

    <span class="tok-kw">using</span> rope_t <span class="tok-op">=</span> kittens<span class="tok-op">::</span>sv_fl<span class="tok-op"><</span>Globals<span class="tok-op">::</span>head_dim<span class="tok-op">></span>;

    <span class="tok-kw">__device__</span> <span class="tok-kw">static</span> <span class="tok-kw">inline</span> <span class="tok-type">uint8_t</span> <span class="tok-op">*</span><span class="tok-fn">get_rope_cos_ptr</span>(megakernel<span class="tok-op">::</span>state<span class="tok-op"><</span>Config<span class="tok-op">></span> <span class="tok-op">&</span>s) {
        <span class="tok-kw">return</span> (<span class="tok-type">uint8_t</span> <span class="tok-op">*</span>)s.<span class="tok-fn">scratch</span>() <span class="tok-op">+</span> Config<span class="tok-op">::</span>SCRATCH_BYTES <span class="tok-op">-</span> <span class="tok-num">512</span>;
    }
    <span class="tok-kw">__device__</span> <span class="tok-kw">static</span> <span class="tok-kw">inline</span> <span class="tok-type">uint8_t</span> <span class="tok-op">*</span><span class="tok-fn">get_rope_sin_ptr</span>(megakernel<span class="tok-op">::</span>state<span class="tok-op"><</span>Config<span class="tok-op">></span> <span class="tok-op">&</span>s) {
        <span class="tok-kw">return</span> (<span class="tok-type">uint8_t</span> <span class="tok-op">*</span>)s.<span class="tok-fn">scratch</span>() <span class="tok-op">+</span> Config<span class="tok-op">::</span>SCRATCH_BYTES <span class="tok-op">-</span> <span class="tok-num">256</span>;
    }
    <span class="tok-kw">__device__</span> <span class="tok-kw">static</span> <span class="tok-kw">inline</span> rope_t <span class="tok-op">&</span><span class="tok-fn">get_rope_cos</span>(megakernel<span class="tok-op">::</span>state<span class="tok-op"><</span>Config<span class="tok-op">></span> <span class="tok-op">&</span>s) {
        <span class="tok-kw">return</span> <span class="tok-op">*</span><span class="tok-kw">reinterpret_cast</span><span class="tok-op"><</span>rope_t <span class="tok-op">*></span>(<span class="tok-fn">get_rope_cos_ptr</span>(s));
    }
    <span class="tok-kw">__device__</span> <span class="tok-kw">static</span> <span class="tok-kw">inline</span> rope_t <span class="tok-op">&</span><span class="tok-fn">get_rope_sin</span>(megakernel<span class="tok-op">::</span>state<span class="tok-op"><</span>Config<span class="tok-op">></span> <span class="tok-op">&</span>s) {
        <span class="tok-kw">return</span> <span class="tok-op">*</span><span class="tok-kw">reinterpret_cast</span><span class="tok-op"><</span>rope_t <span class="tok-op">*></span>(<span class="tok-fn">get_rope_sin_ptr</span>(s));
    }

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Fusion type: persistent/megakernel. Fuses: whole-layer (norm+matvec+rope+append+gate/up+adds).

**Annotations:**

- `struct rms_qkv_rope_append`: RMSNorm+matvec+RoPE+append in one TK tile pipeline.- Persistent megakernel architecture (llama.cu driver sequences the model).- Fusion type: persistent/megakernel. Eliminates launches + intermediates by construction.- TK tile primitives make fusion source-visible.
<a id="fuse-9-sglang-triton-fused-moe-fused_moe_triton_kernelspy--see-moe-5"></a>
## FUSE-9. SGLang Triton fused MoE (`fused_moe_triton_kernels.py`) — see MOE-5 [#](#fuse-9-sglang-triton-fused-moe-fused_moe_triton_kernelspy--see-moe-5)
**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/moe/fused_moe_triton_kernels.py` L313–L420 (MOE-5) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source; see MOE-5.

Cross-reference: the SGLang fused MoE kernel (MOE-5) fuses routed-expert GEMM + activation (+ gate/up split in the `A_OUTPUT_SLICES == 2` path) in one Triton kernel. Fusion type: source (Triton). The GPTQ/AWQ variant adds in-kernel weight dequantization (quantize+GEMM fusion).

*No code block — see notes.*

**Family fields:** Fusion type: source (Triton). See MOE-5.

**Annotations:**

- See MOE-5. Fusion type: source (Triton). Fuses: MoE GEMM + activation (+gate/up split, +dequant).
<a id="fuse-10-compiler-fusion-xla--torchcompile--triton-compiler--not-source-kernels"></a>
## FUSE-10. Compiler fusion (XLA / torch.compile / Triton compiler) — not source kernels [#](#fuse-10-compiler-fusion-xla--torchcompile--triton-compiler--not-source-kernels)
**Provenance:** jax @ `64c594ab` (XLA fusion — compiler, no hand-written fused kernel in source); pytorch @ `80de7d11` (torch.compile / Inductor / Triton codegen — compiler); triton @ `a75aa4e5` (Triton compiler fuses `tl` ops); mindspore @ `16873579` (graph-kernel fusion expander — `ccsrc/backend/common/graph_kernel/adapter/expander.cc`, host-side planner).

**Compiler fusion** is recorded honestly as a category but has no hand-written fused kernel in source: XLA (JAX), torch.compile/Inductor (PyTorch), and the Triton compiler fuse op graphs at compile time. The fusion decisions live in compiler passes, not in kernel source. MindSpore's graph-kernel fusion expander (`expander.cc`, `graph_kernel_cluster_cloud.cc`) is a host-side fusion *planner* (source-present as a planner, not a kernel). Per README, compiler fusion is distinguished from source fusion; no fused-kernel speedup is claimed (these are compiler behaviors, version-dependent, and `not-checked` for emitted code). Recorded so the category is not silently omitted.

*No code block — see notes.*

**Family fields:** Fusion type: compiler (XLA/Inductor/Triton). No source kernel; version-dependent.

**Annotations:**

- XLA/torch.compile/Triton compiler: fusion at compile time, no source kernel.- MindSpore graph-kernel fusion expander: host-side fusion planner (source-present).- Fusion type: compiler. Emitted code `not-checked`.
<a id="fuse-11-graph-fusion-tensorrt-llm--directml--cuda-graphs--runtime-graph-capture"></a>
## FUSE-11. Graph fusion (TensorRT-LLM / DirectML / CUDA graphs) — runtime graph capture [#](#fuse-11-graph-fusion-tensorrt-llm--directml--cuda-graphs--runtime-graph-capture)
**Provenance:** tensorrt-llm @ `1cebe64b` (graph/engine fusion — runtime, version-dependent); directml @ `8700779f` (DML graph metacommands — `DxDispatch/src/dxdispatch/DirectMLHelpers/DmlGraphDeserialization.h`, host-side); pytorch @ `80de7d11` (`aten/src/ATen/cuda/CUDAGraph.cpp` — graph capture, findings.md records CUDA-graph-tree + allocator-capture fixes); sglang @ `be59d565` (`srt/layers/attention/graph_utils.py`, `graph_variants.py` — graph capture for attention).

**Graph fusion** is runtime graph capture/optimization, not a hand-written kernel: TensorRT-LLM builds fused engines, DirectML deserializes graph metacommands, PyTorch CUDA graphs capture and replay kernel sequences (findings.md records the graph-tree and allocator-capture fixes as real engineering), and SGLang captures attention graphs. Per README, graph fusion is distinguished from source fusion; the fusion happens in the runtime/compiler graph, version-dependent, `not-checked` for emitted kernels. Recorded for category completeness.

*No code block — see notes.*

**Family fields:** Fusion type: graph (runtime capture). Version-dependent; not source kernels.

**Annotations:**

- TRT-LLM/DirectML/CUDA-graphs/SGLang: runtime graph capture.- findings.md records PyTorch CUDA-graph-tree + allocator-capture fixes.- Fusion type: graph (runtime). Emitted kernels `not-checked`.
<a id="fuse-12-claimed-only-fusion-no-source--no-test--no-benchmark-in-clones"></a>
## FUSE-12. Claimed-only fusion (no source / no test / no benchmark in clones) [#](#fuse-12-claimed-only-fusion-no-source--no-test--no-benchmark-in-clones)
**Provenance:** various — "fused" op names in vendor libraries (cuDNN fused attention, MIOpen, oneDNN post-ops, ACLNN) where the kernel is binary; marketing/upstream claims of fusion without source in the clones; `no-snippet-found` rows throughout this atlas.

Per README step 14, claimed-only fusion is recorded explicitly: where a "fused" op exists only as a vendor binary (cuDNN/MIOpen/oneDNN/ACLNN/MPS) or as an upstream claim without source in the clones, it is marked `claimed-only` / `no-snippet-found` / `not-checked` rather than treated as source-verified. Examples in this atlas: vendor-primitive fusion (FUSE-7, ACLNN), compiler fusion (FUSE-10), graph fusion (FUSE-11), and the `no-snippet-found` rows for DirectML/Ascend/PyTorch-fused-Adam kernel source. No benchmark or speedup is claimed for any fusion (no measured evidence is presented); correctness-vs-unfused is `not-checked` for all vendor/compiler/graph fusion because the emitted kernels are not in source.

*No code block — see notes.*

**Family fields:** Fusion type: claimed-only / vendor / compiler / graph. Status recorded honestly.

**Annotations:**

- Claimed-only fusion recorded explicitly per README.- No speedup claimed anywhere (no measured evidence in this atlas).- Correctness-vs-unfused `not-checked` for vendor/compiler/graph fusion.
<a id="fused-vs-unfused-what-changes-when-it-hurts"></a>
## Fused-vs-unfused: what changes, when it hurts [#](#fused-vs-unfused-what-changes-when-it-hurts)
<div class="tablewrap">
| Fusion | Type | Fuses | Removes | Adds / risks | Source evidence | When it hurts |
|---|---|---|---|---|---|---|
| llama.cpp gate/up/GLU (FUSE-1) | source (graph-dispatched) | gate GEMM + up GEMM + GLU | intermediate gate/up tensors, 1–2 launches | register pressure, lost cuBLAS path | fusion.cu dispatcher (conditional, unfused fallback) | spills if fused kernel register-heavy |
| vLLM MLA+RoPE+cache (FUSE-2/PAGED-2) | source | MLA concat + RoPE + insert | intermediate concat tensor, 1 launch | — | cache_kernels_fused.cu body | — |
| vLLM QK-norm+RoPE+KV (FUSE-3) | source | QK-norm + RoPE + insert (+quant) | intermediate norm/rope tensors, 1–2 launches | register pressure | fused_*_qknorm_rope_*.cu bodies | spills at large head-dim |
| DeepGEMM SwiGLU epilogue (FUSE-4) | source (GEMM epilogue) | GEMM + SwiGLU / add+norm | intermediate GEMM output | epilogue register pressure | sm100_*_with_swiglu/with_add_norm variants | epilogue occupancy |
| vLLM Triton fusions (FUSE-5) | source (Triton) | GELU+mul+norm, norms, quant | intermediates, launches | spills (source TODO comment) | activation.py TODO | spills for large reductions |
| sycl-tla Xe epilogue (FUSE-6) | source (epilogue visitor) | bias/act/residual in epilogue | intermediate epilogue tensors | register spills (findings #6), rounding (#5) | findings.md #5/#6 | occupancy loss (documented) |
| Ascend ACLNN (FUSE-7) | vendor-primitive | add+RMSNorm+quant, attention | intermediates | opaque (binary) | wrapper source | not-checked |
| Megakernels (FUSE-8) | persistent/megakernel | whole-layer chain | all intermediates + launches | register/occupancy, serialization | rms_matvec_rope_append.cu etc. | occupancy, serialization |
| SGLang fused MoE (FUSE-9) | source (Triton) | MoE GEMM+act(+dequant) | intermediates, launches | register pressure | fused_moe_triton_kernels.py | spills |
| XLA/Inductor/Triton compiler (FUSE-10) | compiler | op graphs | intermediates, launches | version-dependent | compiler passes (not source) | not-checked |
| TRT-LLM/DML/CUDA-graphs (FUSE-11) | graph (runtime) | kernel sequences | launch overhead | capture complexity | runtime graph | not-checked |
</div>
**Numeric / correctness notes.** Fusion changes accumulation order and rounding: the vLLM Triton GELU kernel explicitly matches "input-dtype rounding at each native PyTorch op boundary" (source comment, FUSE-5) — evidence that fusion authors track rounding. The sycl-tla epilogue double-rounding fix (findings #5) is a source-tracked fusion-introduced correctness issue. Online softmax (attention) and RoPE inside fused kernels change the order of max/exp/normalize and rotation; correctness-vs-unfused is `not-checked` for all vendor/compiler/graph fusion (emitted kernels not in source). No nondeterminism claim is made; RNG/dropout fusion is `not-checked`.
