# Attention — flash / prefill [#](#attention--flash--prefill)
Canonical rows: [`kernels.md` § Flash/prefill attention](docs/kernels.html). Per README step 13, attention fields recorded per snippet: batch + heads + sequence + head dims + Q/K/V + KV cache + causal + mask + scaling + softmax + online accumulation + prefill + decode + paged + grouped. The flash-attention repo carries three generations (FA2 sm80 CUTLASS, FA3 sm90 warp-specialized, FA4 CuTe-DSL); llama.cpp carries CUDA/SYCL/Vulkan/OpenCL/Metal/WebGPU flash+vec attention; vLLM carries Octave (ROCm) + MLA; SGLang carries Triton sparse-MLA; JAX/Pallas carries TPU flash + paged attention.

<a id="att-1-flashattention-2-forward-kernel-sm80-compute_attn_1rowblock"></a>
## ATT-1. FlashAttention-2 forward kernel (sm80, `compute_attn_1rowblock`) [#](#att-1-flashattention-2-forward-kernel-sm80-compute_attn_1rowblock)
**Provenance:** flash-attention @ `373c36b3` · `csrc/flash_attn/src/flash_fwd_kernel.h` L56–L150 (`abridged`) · symbol: `compute_attn_1rowblock` · license BSD-3-Clause · language CUDA C++ (CUTLASS) · backend CUDA (sm80/Ampere) · status verified-source, abridged.

FA2's forward inner loop: one threadblock per (batch, head, M-tile). Q tile is loaded to shared memory/registers once; K/V tiles stream through with the online-softmax recurrence (running max `m_i`, running sum `l_i`, rescale of the accumulator `acc_o`). The template parameters (`Is_causal`, `Is_local`, `Is_softcap`, `Is_even_MN/K`) compile out masking and boundary checks per specialization. `Kernel_traits` fixes head-dim, tile sizes, and the MMA layout.

<pre><code><span class="tok-kw">template</span><span class="tok-op"><</span><span class="tok-kw">typename</span> Kernel_traits, <span class="tok-kw">bool</span> Is_dropout, <span class="tok-kw">bool</span> Is_causal, <span class="tok-kw">bool</span> Is_local, <span class="tok-kw">bool</span> Has_alibi, <span class="tok-kw">bool</span> Is_even_MN, <span class="tok-kw">bool</span> Is_even_K, <span class="tok-kw">bool</span> Is_softcap, <span class="tok-kw">bool</span> Return_softmax, <span class="tok-kw">typename</span> Params<span class="tok-op">></span>
<span class="tok-kw">inline</span> <span class="tok-kw">__device__</span> <span class="tok-type">void</span> <span class="tok-fn">compute_attn_1rowblock</span>(<span class="tok-kw">const</span> Params <span class="tok-op">&</span>params, <span class="tok-kw">const</span> <span class="tok-type">int</span> bidb, <span class="tok-kw">const</span> <span class="tok-type">int</span> bidh, <span class="tok-kw">const</span> <span class="tok-type">int</span> m_block) {

    <span class="tok-kw">using</span> Element <span class="tok-op">=</span> <span class="tok-kw">typename</span> Kernel_traits<span class="tok-op">::</span>Element;
    <span class="tok-kw">using</span> ElementAccum <span class="tok-op">=</span> <span class="tok-kw">typename</span> Kernel_traits<span class="tok-op">::</span>ElementAccum;
    <span class="tok-kw">using</span> index_t <span class="tok-op">=</span> <span class="tok-kw">typename</span> Kernel_traits<span class="tok-op">::</span>index_t;

    <span class="tok-com">// Shared memory.</span>
    <span class="tok-kw">extern</span> <span class="tok-kw">__shared__</span> <span class="tok-type">char</span> smem_[];

    <span class="tok-com">// The thread index.</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> tidx <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;

    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kBlockM <span class="tok-op">=</span> Kernel_traits<span class="tok-op">::</span>kBlockM;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kBlockN <span class="tok-op">=</span> Kernel_traits<span class="tok-op">::</span>kBlockN;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kHeadDim <span class="tok-op">=</span> Kernel_traits<span class="tok-op">::</span>kHeadDim;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kNWarps <span class="tok-op">=</span> Kernel_traits<span class="tok-op">::</span>kNWarps;

<span class="tok-pre">#ifndef</span> FLASHATTENTION_DISABLE_DROPOUT
    <span class="tok-kw">auto</span> seed_offset <span class="tok-op">=</span> at<span class="tok-op">::</span>cuda<span class="tok-op">::</span>philox<span class="tok-op">::</span><span class="tok-fn">unpack</span>(<span class="tok-op">*</span><span class="tok-kw">reinterpret_cast</span><span class="tok-op"><</span>at<span class="tok-op">::</span>PhiloxCudaState <span class="tok-kw">const</span><span class="tok-op">*></span>(params.philox_args));
<span class="tok-pre">#else</span>
    <span class="tok-kw">auto</span> seed_offset <span class="tok-op">=</span> std<span class="tok-op">::</span><span class="tok-fn">make_tuple</span>(<span class="tok-type">uint64_t</span>(<span class="tok-num">0</span>), <span class="tok-type">uint64_t</span>(<span class="tok-num">0</span>));
<span class="tok-pre">#endif</span>
    FLASH_NAMESPACE<span class="tok-op">::</span>Dropout <span class="tok-fn">dropout</span>(std<span class="tok-op">::</span>get<span class="tok-op"><</span><span class="tok-num">0</span><span class="tok-op">></span>(seed_offset), std<span class="tok-op">::</span>get<span class="tok-op"><</span><span class="tok-num">1</span><span class="tok-op">></span>(seed_offset), params.p_dropout_in_uint8_t,
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** batch/heads/seq: runtime (params); head dims: Kernel_traits (32/64/96/128/192/256 per instantiation file); Q/K/V: global→smem; KV cache: none in fwd (append_KV variant exists for decode); causal/mask: template bools; scaling: pre-softmax; softmax: online (m_i/l_i); accumulation: FP32 acc; prefill: this is the prefill path; decode: split-KV variant `compute_attn_1rowblock_splitkv` (L507).

**Annotations:**

- Online softmax: `m_i`/`l_i`/`acc_o` updated per K-tile with the rescale factor `exp(m_old - m_new)` — the source-present online accumulation.- Template booleans compile causal/local/softcap/even specializations — no runtime branch for masking in the inner loop.- Scaling: `scale` applied to QK product before softmax (params).- Not checked: backward kernel (`flash_bwd_kernel.h`), launch template (`flash_fwd_launch_template.h`).
<a id="att-2-flashattention-3-forward-kernel-sm90-hopper-warp-specialized--tma--wgmma"></a>
## ATT-2. FlashAttention-3 forward kernel (sm90 Hopper, warp-specialized + TMA + wgmma) [#](#att-2-flashattention-3-forward-kernel-sm90-hopper-warp-specialized--tma--wgmma)
**Provenance:** flash-attention @ `373c36b3` · `hopper/flash_fwd_kernel_sm90.h` L27–L130 (`abridged`) · symbol: `FlashFwdKernel` collective mainloop · license BSD-3-Clause · language CUDA C++ (CUTLASS 3.x collective) · backend CUDA (sm90/Hopper) · status verified-source, abridged.

FA3 uses the CUTLASS 3.x warp-specialized collective pattern: producer warps issue TMA loads and wgmma (Hopper warp-group MMA), consumer warps do softmax/rescale, all synchronized with mbarriers. The scheduler loop (`get_initial_work`/`get_next_work`, visible at L328–L330 in the grep) is the persistent tile scheduler. This is the same collective architecture as CUTLASS GEMM (GEMM-4) applied to attention.

<pre><code><span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-kw">class</span> CollectiveMainloop_, <span class="tok-kw">class</span> CollectiveEpilogue_, <span class="tok-kw">class</span> TileScheduler_<span class="tok-op">></span>
<span class="tok-kw">class</span> FlashAttnFwdSm90 {

<span class="tok-kw">public</span><span class="tok-op">:</span>

    <span class="tok-com">// Type Aliases</span>
    <span class="tok-kw">using</span> CollectiveMainloop <span class="tok-op">=</span> CollectiveMainloop_;
    <span class="tok-kw">using</span> CollectiveEpilogue <span class="tok-op">=</span> CollectiveEpilogue_;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> Is_causal <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>Is_causal;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> Is_local <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>Is_local;
    <span class="tok-kw">static_assert</span>(CollectiveMainloop<span class="tok-op">::</span>Varlen <span class="tok-op">==</span> CollectiveEpilogue<span class="tok-op">::</span>Varlen);
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> Has_softcap <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>Has_softcap;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> Varlen <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>Varlen;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> Split <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>Split;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> Is_FP8 <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>Is_FP8;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> Transpose_V <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>Transpose_V;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> AppendKV <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>AppendKV;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> HasQv <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>HasQv;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> Use_TMA_Q <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>Use_TMA_Q;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> Use_TMA_KV <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>Use_TMA_KV;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> Use_TMA_O <span class="tok-op">=</span> CollectiveEpilogue<span class="tok-op">::</span>Use_TMA_O;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> PackGQA <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>PackGQA;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NumProducerThreads <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>NumProducerThreads;
    <span class="tok-kw">static</span> <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> SameHeadDim <span class="tok-op">=</span> CollectiveMainloop<span class="tok-op">::</span>SameHeadDim;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As ATT-1 plus: tensor cores = wgmma; TMA loads; mbarrier sync; persistent scheduler; head dims via instantiations (`generate_kernels.py`).

**Annotations:**

- Warp specialization: `SingleProducerWarp` flag selects whether one warp produces (TMA+MMA) — visible in the scheduler loop condition.- TMA descriptors + mbarrier synchronization replace FA2's manual cp.async.- wgmma (warp-group MMA) is the Hopper tensor-core path; accumulation in FP32 registers/TMEM.- Not checked: epilogue (`epilogue_fwd.hpp`), combine kernel (`flash_fwd_combine.cu`), launch templates.
<a id="att-3-flashattention-4-cute-dsl-forward-sm100-python-cute-dsl"></a>
## ATT-3. FlashAttention-4 CuTe-DSL forward (sm100, Python CuTe DSL) [#](#att-3-flashattention-4-cute-dsl-forward-sm100-python-cute-dsl)
**Provenance:** flash-attention @ `373c36b3` · `flash_attn/cute/flash_fwd_sm100.py` (class `FlashAttentionForwardSm100`, `@cute.jit` at L471; file not excerpted — `not-checked` for body) · license BSD-3-Clause · language Python (CuTe DSL) · backend CUDA (sm100/Blackwell) · status verified-source (file exists); body not excerpted here.

FA4 expresses the Blackwell forward attention in the CuTe Python DSL (`flash_attn/cute/flash_fwd_sm100.py`, `flash_fwd_sm90.py`, `flash_fwd_sm120.py`, MLA variants `flash_fwd_mla_*_sm100.py`). The DSL compiles to the same tcgen05/TMA machinery as DeepGEMM (GEMM-1). Recorded as `not-checked` for body detail to avoid duplicating the GEMM-1 mechanism; the file inventory itself is the source-present evidence that FA4 exists in three arch flavors (sm90/sm100/sm120) plus MLA.

*No code block — see notes.*

**Family fields:** See GEMM-1 for the sm100 tcgen05/TMA mechanism; MLA variants under §MLA.

**Annotations:**

- File inventory (`flash_fwd_sm90.py`, `flash_fwd_sm100.py`, `flash_fwd_sm120.py`, `flash_fwd_mla_1cta_sm100.py`, `flash_fwd_mla_1cta_kb64_sm100.py`, `flash_fwd_mla_sm100.py`) is the evidence.- Not checked: DSL body (tcgen05 instruction sequence).
<a id="att-4-llamacpp-cuda-flash-attention-fattn-veccuh--fattn-commoncuh"></a>
## ATT-4. llama.cpp CUDA flash attention (`fattn-vec.cuh` / `fattn-common.cuh`) [#](#att-4-llamacpp-cuda-flash-attention-fattn-veccuh--fattn-commoncuh)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/fattn-vec.cuh` L21–L110 + `fattn-common.cuh` L118–L180 (`abridged`) · symbols: `flash_attn_ext_vec`, templated `flash_attn_ext_f16` · license MIT · language CUDA C++ · backend CUDA (hipified for ROCm) · status verified-source, abridged.

llama.cpp's flash attention: `fattn-vec.cuh` holds the vec (decode-style, one query row against many KV) kernel; `fattn-common.cuh` holds the templated prefill kernels (`template<int D, int nthreads>` at L118+). The `flash_attn_ext` naming is the source-present symbol family; `fattn.cu` (L13) additionally has `flash_attn_mask_to_sparse_indices` for sparse masking (see §SPARSE). kernels.md records `fattn.cu`/`fattn-tile.cu` under CUDA flash attention.

<code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">flash_attn_ext_vec</span>(
        <span class="tok-kw">const</span> <span class="tok-type">float2</span> <span class="tok-op">*</span> Q_ptr,
        <span class="tok-kw">const</span> <span class="tok-type">char</span>   <span class="tok-op">*</span> K_ptr,
        <span class="tok-kw">const</span> <span class="tok-type">char</span>   <span class="tok-op">*</span> V_ptr,
        <span class="tok-kw">const</span> <span class="tok-type">half</span>   <span class="tok-op">*</span> mask_ptr,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> sinks_ptr,
        <span class="tok-kw">const</span> <span class="tok-type">int</span>   <span class="tok-op">*</span> KV_max_ptr,
        <span class="tok-kw">const</span> <span class="tok-type">int</span>   <span class="tok-op">*</span> KV_rows_ptr,
        <span class="tok-type">float</span>       <span class="tok-op">*</span> dst_ptr,
        <span class="tok-type">float2</span>      <span class="tok-op">*</span> dst_meta_ptr,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> scale,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> max_bias,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> m0,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> m1,
        <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> n_head_log2,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> logit_softcap,
        <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> ne00, <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   ne01, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> ne02, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> ne03,
                            <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> s01,  <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> s02,  <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> s03,
        <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> ne10, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> ne11, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> ne12, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> ne13,
                            <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> s11,  <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> s12,  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s13,
                            <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> s21,  <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> s22,  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s23,
                            <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> ne31, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> ne32, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> ne33,
                            <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> s31,  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s32,  <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s33,
        <span class="tok-kw">const</span> fattn_bias_indexed bias) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** batch/heads/seq: runtime; head dims: template D; Q/K/V: global; KV cache: via graph; causal/mask: mask params + sparse indices; scaling: params; softmax: online; prefill: fattn-common templates; decode: fattn-vec.

**Annotations:**

- `flash_attn_ext_vec` is the decode/vec path: one query row, online softmax over KV blocks.- Templated `D` (head dim) and `nthreads` in `fattn-common.cuh` = compile-time head-dim specialization.- Online accumulation present (same m_i/l_i recurrence as FA2).- Not checked: `fattn-tile.cu` (tile path), `fattn-mma-f16.cuh` (MMA path).
<a id="att-5-llamacpp-sycl-flash-attention-dpas-path-fattn-dpascpp"></a>
## ATT-5. llama.cpp SYCL flash attention (DPAS path, `fattn-dpas.cpp`) [#](#att-5-llamacpp-sycl-flash-attention-dpas-path-fattn-dpascpp)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/fattn-dpas.cpp` L205–L280 (`abridged`) · symbol: `fattn_dpas_kernel` · license MIT · language SYCL (dpct) · backend SYCL · status verified-source, abridged.

The SYCL flash attention has three paths in-tree: `fattn-dpas.cpp` (DPAS matrix path), `fattn-tile.cpp` (subgroup tile path, 59 lines), `fattn-onednn.cpp` (oneDNN delegation), plus `fattn-sparse.cpp` (sparse, §SPARSE). The DPAS path uses Intel matrix extensions; the launch uses `sycl::nd_range<3>` (visible at L233). findings.md documents SYCL FMHA work (LSE output #3, remainder mask #11).

<pre><code><span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">fattn_dpas_kernel</span>(<span class="tok-kw">const</span> fa_dpas_params p, <span class="tok-kw">const</span> <span class="tok-type">int</span> nkvh, <span class="tok-kw">const</span> <span class="tok-type">int</span> ne03, dpct<span class="tok-op">::</span>queue_ptr stream) {
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> RMAX  <span class="tok-op">=</span> <span class="tok-num">16</span> <span class="tok-op">*</span> NR16;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> RTMAX <span class="tok-op">=</span> RMAX <span class="tok-op">/</span> <span class="tok-num">8</span>;                         <span class="tok-com">// 8-row tiles in Q.K</span>
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> TK    <span class="tok-op">=</span> <span class="tok-num">16</span> <span class="tok-op">*</span> KG;                          <span class="tok-com">// keys per tile</span>
    <span class="tok-kw">static_assert</span>(QK4_0 <span class="tok-op">==</span> QK8_0, <span class="tok-str">"q4_0 and q8_0 blocks hold the same number of dims"</span>);
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> BB    <span class="tok-op">=</span> Q8 <span class="tok-op">?</span> (<span class="tok-type">int</span>) <span class="tok-kw">sizeof</span>(block_q8_0) <span class="tok-op">:</span> (<span class="tok-type">int</span>) <span class="tok-kw">sizeof</span>(block_q4_0); <span class="tok-com">// bytes per block</span>
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NQ    <span class="tok-op">=</span> (BB <span class="tok-op">-</span> <span class="tok-num">2</span>) <span class="tok-op">/</span> <span class="tok-num">4</span>;                     <span class="tok-com">// quant dwords per block</span>
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NB    <span class="tok-op">=</span> D <span class="tok-op">/</span> QK4_0;                        <span class="tok-com">// blocks per row</span>
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> DPS   <span class="tok-op">=</span> D <span class="tok-op"><=</span> <span class="tok-num">128</span> <span class="tok-op">?</span> <span class="tok-num">8</span> <span class="tok-op">:</span> D <span class="tok-op"><=</span> <span class="tok-num">256</span> <span class="tok-op">?</span> <span class="tok-num">16</span> <span class="tok-op">:</span> <span class="tok-num">32</span>; <span class="tok-com">// head dims per sub-group in P.V, inside one 32-dim block</span>
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NPV   <span class="tok-op">=</span> D <span class="tok-op">/</span> DPS;                          <span class="tok-com">// sub-groups doing P.V, the rest only reach its barrier</span>
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> ALLPV <span class="tok-op">=</span> NPV <span class="tok-op">==</span> FA_DPAS_NSG;              <span class="tok-com">// every sub-group does P.V: no runtime check in the loops</span>
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> XT    <span class="tok-op">=</span> DPS <span class="tok-op">/</span> <span class="tok-num">8</span>;                          <span class="tok-com">// 8-dim tiles per sub-group in P.V</span>
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> PS    <span class="tok-op">=</span> TK <span class="tok-op">+</span> <span class="tok-num">16</span>;                          <span class="tok-com">// f16 row stride of P</span>
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> RW    <span class="tok-op">=</span> NB <span class="tok-op">*</span> BB <span class="tok-op">/</span> <span class="tok-num">4</span>;                      <span class="tok-com">// dwords per row</span>
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> ODD  <span class="tok-op">=</span> (NB <span class="tok-op">*</span> BB) <span class="tok-op">%</span> <span class="tok-num">4</span> <span class="tok-op">!=</span> <span class="tok-num">0</span>;               <span class="tok-com">// odd block count: rows may start 2 bytes into a dword</span>
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> SW    <span class="tok-op">=</span> RW <span class="tok-op">+</span> <span class="tok-num">1</span>;                           <span class="tok-com">// odd SLM row stride: no bank conflicts for lane = key</span>
    <span class="tok-kw">static_assert</span>(D <span class="tok-op">%</span> QK4_0 <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">&&</span> D <span class="tok-op">%</span> DPS <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">&&</span> NPV <span class="tok-op"><=</span> FA_DPAS_NSG <span class="tok-op">&&</span> QK4_0 <span class="tok-op">%</span> DPS <span class="tok-op">==</span> <span class="tok-num">0</span>, <span class="tok-str">"unsupported head size"</span>);
    <span class="tok-kw">static_assert</span>(ST <span class="tok-op">!=</span> <span class="tok-num">1</span> <span class="tok-op">||</span> RW <span class="tok-op">%</span> <span class="tok-num">4</span> <span class="tok-op">==</span> <span class="tok-num">0</span>, <span class="tok-str">"16-byte staging needs rows of 16-byte multiples"</span>);

    stream<span class="tok-op">-></span><span class="tok-fn">submit</span>([<span class="tok-op">&</span>](sycl<span class="tok-op">::</span>handler <span class="tok-op">&</span> cgh) {
        sycl<span class="tok-op">::</span>local_accessor<span class="tok-op"><</span>fa_dpas_short8, <span class="tok-num">1</span><span class="tok-op">></span> <span class="tok-fn">sQ8</span>(sycl<span class="tok-op">::</span>range<span class="tok-op"><</span><span class="tok-num">1</span><span class="tok-op">></span>(RTMAX <span class="tok-op">*</span> NB <span class="tok-op">*</span> <span class="tok-num">16</span>), cgh); <span class="tok-com">// Q s8 [tile][block][lane]</span>
        sycl<span class="tok-op">::</span>local_accessor<span class="tok-op"><</span>fa_dpas_float8, <span class="tok-num">1</span><span class="tok-op">></span> <span class="tok-fn">sDQ</span>(sycl<span class="tok-op">::</span>range<span class="tok-op"><</span><span class="tok-num">1</span><span class="tok-op">></span>(RTMAX <span class="tok-op">*</span> NB), cgh);      <span class="tok-com">// Q scales [tile][block]</span>
        sycl<span class="tok-op">::</span>local_accessor<span class="tok-op"><</span><span class="tok-type">float</span>, <span class="tok-num">1</span><span class="tok-op">></span>          <span class="tok-fn">sS</span>(sycl<span class="tok-op">::</span>range<span class="tok-op"><</span><span class="tok-num">1</span><span class="tok-op">></span>(RMAX <span class="tok-op">*</span> TK), cgh);        <span class="tok-com">// S [row][key]</span>
        sycl<span class="tok-op">::</span>local_accessor<span class="tok-op"><</span>fa_dpas_int8, <span class="tok-num">1</span><span class="tok-op">></span>   <span class="tok-fn">sP</span>(sycl<span class="tok-op">::</span>range<span class="tok-op"><</span><span class="tok-num">1</span><span class="tok-op">></span>(RMAX <span class="tok-op">*</span> PS <span class="tok-op">/</span> <span class="tok-num">16</span>), cgh);   <span class="tok-com">// P f16 [row][key]</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As ATT-4; DPAS accumulation; nd_range launch.

**Annotations:**

- `sycl::nd_range<3>(...)` launch (L233) maps (Q rows, KV heads, split) to workgroups.- Three coexisting paths (DPAS/tile/oneDNN) = backend choice, not inferred.- Cross-ref findings.md #3 (LSE output for softmax recombination), #11 (remainder mask fix).
<a id="att-6-vllm-octave-rocm-prefill-attention-cdna-mfma"></a>
## ATT-6. vLLM Octave ROCm prefill attention (CDNA MFMA) [#](#att-6-vllm-octave-rocm-prefill-attention-cdna-mfma)
**Provenance:** vllm @ `81132543` · `csrc/attention/octave_prefill_cdna.cu` L118–L200 (`abridged`) · symbol: `prefix_attn` · license Apache-2.0 · language CUDA/HIP · backend ROCm/HIP (CDNA MFMA) · status verified-source, abridged.

The "Octave" attention family is vLLM's hand-written ROCm attention: `octave_prefill_cdna.cu` (MFMA prefill), `octave_prefill_rdna3.cu` (WMMA prefill), `octave_decode_mfma_cdna.cu` / `octave_decode_wmma_rdna3.cu` (decode, §DEC), plus `octave_rdna4/` directory. This is the ROCm counterpart of the CUDA flash-attention kernels: same mathematical tiling, MFMA/WMMA instead of mma.sync/wgmma.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-kw">__launch_bounds__</span>(NT1) <span class="tok-type">void</span> <span class="tok-fn">prefix_attn</span>(
    <span class="tok-kw">const</span> <span class="tok-type">__half</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> q, <span class="tok-kw">const</span> <span class="tok-type">uint8_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> cache,
    <span class="tok-kw">const</span> <span class="tok-type">int</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> block_table, <span class="tok-kw">const</span> <span class="tok-type">int</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> cu_seqlens_q,
    <span class="tok-kw">const</span> <span class="tok-type">int</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> seq_lens, <span class="tok-type">float</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> ws, <span class="tok-type">float</span> sm_scale,
    <span class="tok-type">int</span> num_q_heads, <span class="tok-type">int</span> num_kv_heads, <span class="tok-type">int</span> block_size, <span class="tok-type">int</span> max_blocks,
    <span class="tok-type">int</span> num_splits, <span class="tok-type">int</span> total_q_tokens, <span class="tok-type">int64_t</span> sq_tok, <span class="tok-type">int64_t</span> sq_head,
    <span class="tok-type">int64_t</span> scb, <span class="tok-type">int64_t</span> sch, <span class="tok-type">int64_t</span> sct) {
<span class="tok-pre">  #ifndef</span> OCTAVE_CDNA_STUB
  <span class="tok-kw">using</span> F <span class="tok-op">=</span> Format<span class="tok-op"><</span>VB, KC<span class="tok-op">></span>;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> seq <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x, kvh <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> rowtile <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.z <span class="tok-op">/</span> num_splits, split <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.z <span class="tok-op">%</span> num_splits;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> tid <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> w <span class="tok-op">=</span> tid <span class="tok-op">>></span> <span class="tok-num">6</span>, lane <span class="tok-op">=</span> tid <span class="tok-op">&</span> <span class="tok-num">63</span>;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> col <span class="tok-op">=</span> lane <span class="tok-op">&</span> <span class="tok-num">15</span>, gq <span class="tok-op">=</span> lane <span class="tok-op">>></span> <span class="tok-num">4</span>;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> hpk <span class="tok-op">=</span> num_q_heads <span class="tok-op">/</span> num_kv_heads;

  <span class="tok-kw">const</span> <span class="tok-type">int</span> q0 <span class="tok-op">=</span> cu_seqlens_q[seq];
  <span class="tok-kw">const</span> <span class="tok-type">int</span> qlen <span class="tok-op">=</span> cu_seqlens_q[seq <span class="tok-op">+</span> <span class="tok-num">1</span>] <span class="tok-op">-</span> q0;
  <span class="tok-type">int</span> ctx <span class="tok-op">=</span> seq_lens[seq] <span class="tok-op">-</span> qlen;
  ctx <span class="tok-op">=</span> <span class="tok-fn">max</span>(<span class="tok-num">0</span>, <span class="tok-fn">min</span>(ctx, max_blocks <span class="tok-op">*</span> block_size));
  <span class="tok-kw">const</span> <span class="tok-type">int</span> nqv <span class="tok-op">=</span> qlen <span class="tok-op">*</span> hpk;
  <span class="tok-kw">if</span> (rowtile <span class="tok-op">*</span> QB1 <span class="tok-op">>=</span> nqv) <span class="tok-kw">return</span>;

  <span class="tok-kw">const</span> <span class="tok-type">int</span> used <span class="tok-op">=</span> <span class="tok-fn">used_splits</span>(ctx, num_splits);
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As ATT-1; tensor cores = MFMA (CDNA) / WMMA (RDNA3); online softmax present.

**Annotations:**

- `__launch_bounds__(NT1)` + MFMA intrinsics = CDNA matrix-core path.- RDNA3 variant uses WMMA (GEMM-9 family); RDNA4 directory exists (not excerpted).- Not checked: decode variants (excerpted as DEC-1), RDNA4.
<a id="att-7-triton-tutorial-fused-attention-06-fused-attention"></a>
## ATT-7. Triton tutorial fused attention (06-fused-attention) [#](#att-7-triton-tutorial-fused-attention-06-fused-attention)
**Provenance:** triton @ `a75aa4e5` · `python/tutorials/06-fused-attention.py` L47–L165 (`abridged`) · symbol: `@triton.jit` attention kernel · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The official Triton fused-attention tutorial: the canonical portable flash-attention in ~100 lines of Triton (online softmax, causal mask, block pointers). It is the reference implementation against which vendor kernels are conceptually compared; SGLang/vLLM ship production Triton attention variants (e.g. `sglang/.../flash_attention_v4.py`, `vllm/.../triton/`).

<code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">_attn_fwd_inner</span><span class="tok-op">(</span>acc<span class="tok-op">,</span> l_i<span class="tok-op">,</span> m_i<span class="tok-op">,</span> q<span class="tok-op">,</span>  <span class="tok-com">#</span>
                    desc_k<span class="tok-op">,</span> desc_v<span class="tok-op">,</span>  <span class="tok-com">#</span>
                    off_hz<span class="tok-op">,</span> dtype<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span> start_m<span class="tok-op">,</span> qk_scale<span class="tok-op">,</span>  <span class="tok-com">#</span>
                    BLOCK_M<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span> HEAD_DIM<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span> BLOCK_N<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com">#</span>
                    STAGE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span> offs_m<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span> offs_n<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com">#</span>
                    N_CTX<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span> warp_specialize<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span> IS_HOPPER<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">)</span><span class="tok-op">:</span>
    <span class="tok-com"># range of values handled by this stage</span>
    <span class="tok-kw">if</span> STAGE <span class="tok-op">==</span> <span class="tok-num">1</span><span class="tok-op">:</span>
        lo<span class="tok-op">,</span> hi <span class="tok-op">=</span> <span class="tok-num">0</span><span class="tok-op">,</span> start_m <span class="tok-op">*</span> BLOCK_M
    <span class="tok-kw">elif</span> STAGE <span class="tok-op">==</span> <span class="tok-num">2</span><span class="tok-op">:</span>
        lo<span class="tok-op">,</span> hi <span class="tok-op">=</span> start_m <span class="tok-op">*</span> BLOCK_M<span class="tok-op">,</span> <span class="tok-op">(</span>start_m <span class="tok-op">+</span> <span class="tok-num">1</span><span class="tok-op">)</span> <span class="tok-op">*</span> BLOCK_M
        lo <span class="tok-op">=</span> tl<span class="tok-op">.</span>multiple_of<span class="tok-op">(</span>lo<span class="tok-op">,</span> BLOCK_M<span class="tok-op">)</span>
    <span class="tok-com"># causal = False</span>
    <span class="tok-kw">else</span><span class="tok-op">:</span>
        lo<span class="tok-op">,</span> hi <span class="tok-op">=</span> <span class="tok-num">0</span><span class="tok-op">,</span> N_CTX
    offset_y <span class="tok-op">=</span> off_hz <span class="tok-op">*</span> N_CTX
    offsetk_y <span class="tok-op">=</span> offset_y <span class="tok-op">+</span> lo
    offsetv_y <span class="tok-op">=</span> offset_y <span class="tok-op">+</span> lo
    <span class="tok-com"># loop over k, v and update accumulator</span>
    <span class="tok-kw">for</span> start_n <span class="tok-kw">in</span> tl<span class="tok-op">.</span><span class="tok-bi">range</span><span class="tok-op">(</span>lo<span class="tok-op">,</span> hi<span class="tok-op">,</span> BLOCK_N<span class="tok-op">,</span> warp_specialize<span class="tok-op">=</span>warp_specialize<span class="tok-op">)</span><span class="tok-op">:</span>
        start_n <span class="tok-op">=</span> tl<span class="tok-op">.</span>multiple_of<span class="tok-op">(</span>start_n<span class="tok-op">,</span> BLOCK_N<span class="tok-op">)</span>
        <span class="tok-com"># -- compute qk ----</span>
        k <span class="tok-op">=</span> desc_k<span class="tok-op">.</span>load<span class="tok-op">(</span><span class="tok-op">[</span>offsetk_y<span class="tok-op">,</span> <span class="tok-num">0</span><span class="tok-op">]</span><span class="tok-op">)</span><span class="tok-op">.</span>T
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** As ATT-1 in Triton; online softmax; causal mask; block tiling.

**Annotations:**

- Online softmax recurrence visible (m_i, l_i, acc rescale).- Block-pointer based K/V streaming.- Not checked: production variants (sglang flash_attention_v4.py etc.).
<a id="att-8-jax-pallas-tpu-flash-attention"></a>
## ATT-8. JAX Pallas TPU flash attention [#](#att-8-jax-pallas-tpu-flash-attention)
**Provenance:** jax @ `64c594ab` · `jax/experimental/pallas/ops/tpu/flash_attention.py` L342–L420 (`abridged`) · symbol: `_flash_attention_kernel_single_batch` · license Apache-2.0 · language Python (Pallas) · backend TPU · status verified-source, abridged.

TPU flash attention written as a Pallas kernel: Q/K/V tiles with segment ids for variable-length batches, online softmax across KV blocks, MXU dot products. The `q_segment_ids` tiling (excerpt tail) handles ragged batches. The backward (`_flash_attention_dkv_kernel`, L796) and the paged variant (§PAGED-3) are siblings.

<code><span class="tok-kw">def</span> <span class="tok-fn">_flash_attention_kernel_single_batch</span><span class="tok-op">(</span>
    batch_idx<span class="tok-op">:</span> <span class="tok-bi">tuple</span><span class="tok-op">[</span><span class="tok-bi">int</span><span class="tok-op">,</span> <span class="tok-op">...</span><span class="tok-op">]</span><span class="tok-op">,</span>
    q_tile_ref<span class="tok-op">,</span>
    k_tile_ref<span class="tok-op">,</span>
    v_tile_ref<span class="tok-op">,</span>
    ab_tile_ref<span class="tok-op">,</span>
    q_segment_ids_tile_ref<span class="tok-op">,</span>
    kv_segment_ids_tile_ref<span class="tok-op">,</span>  <span class="tok-com"># Input arrays</span>
    o_tile_ref<span class="tok-op">,</span>  <span class="tok-com"># Output arrays</span>
    l_ref<span class="tok-op">,</span>
    m_ref<span class="tok-op">,</span>
    m_scratch_ref<span class="tok-op">,</span>
    l_scratch_ref<span class="tok-op">,</span>
    acc_scratch_ref<span class="tok-op">,</span>
    <span class="tok-op">*</span><span class="tok-op">,</span>
    causal<span class="tok-op">,</span>
    sm_scale<span class="tok-op">,</span>
    block_k<span class="tok-op">,</span>
    kv_seq_len<span class="tok-op">,</span>
    mask_value<span class="tok-op">,</span>
<span class="tok-op">)</span><span class="tok-op">:</span>
  block_k_major <span class="tok-op">=</span> k_tile_ref<span class="tok-op">.</span>shape<span class="tok-op">[</span><span class="tok-num">2</span><span class="tok-op">]</span>
  block_q <span class="tok-op">=</span> q_tile_ref<span class="tok-op">.</span>shape<span class="tok-op">[</span><span class="tok-num">2</span><span class="tok-op">]</span>
  head_dim <span class="tok-op">=</span> q_tile_ref<span class="tok-op">.</span>shape<span class="tok-op">[</span><span class="tok-op">-</span><span class="tok-num">1</span><span class="tok-op">]</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** batch/heads/seq: runtime; head dims: block sizes; Q/K/V: tile refs; causal: segment/mask; softmax: online; MXU accumulation.

**Annotations:**

- Segment ids implement variable-length (ragged) batching without padding.- Online softmax across KV blocks (same recurrence as ATT-1).- Not checked: backward kernel, paged variant (excerpted as PAGED-3).
<a id="att-9-sageattention-int8fp8-qk-attention-sm80sm89sm90"></a>
## ATT-9. SageAttention INT8/FP8 QK attention (sm80/sm89/sm90) [#](#att-9-sageattention-int8fp8-qk-attention-sm80sm89sm90)
**Provenance:** sageattention @ `cd00653e` · `csrc/qattn/qk_int_sv_f16_cuda_sm80.cu` L46–L60 (signature + static asserts; `abridged`) · symbol: `qk_int_sv_f16_attn_kernel` · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

SageAttention quantizes Q/K to INT8 (or FP8 on sm89/sm90) while keeping V in FP16, with per-block/per-warp/per-thread quantization granularity (the `static_assert`s enumerate `QuantGranularity::kPerBlock/kPerWarp/kPerThread`). This is the source-present evidence for quantized attention (QK int8/int4, SV f16) — a distinct point in the attention×quantization space.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">qk_int_sv_f16_attn_kernel</span>(<span class="tok-type">int8_t</span> <span class="tok-op">*</span><span class="tok-kw">__restrict__</span> Q, <span class="tok-type">int8_t</span> <span class="tok-op">*</span><span class="tok-kw">__restrict__</span> K, <span class="tok-type">half</span> <span class="tok-op">*</span><span class="tok-kw">__restrict__</span> V, DTypeOut <span class="tok-op">*</span><span class="tok-kw">__restrict__</span> O, <span class="tok-type">float</span> <span class="tok-op">*</span><span class="tok-kw">__restrict__</span> Lse,
                      <span class="tok-type">float</span> <span class="tok-op">*</span><span class="tok-kw">__restrict__</span> Q_scale, <span class="tok-type">float</span> <span class="tok-op">*</span><span class="tok-kw">__restrict__</span> K_scale, DTypeOut <span class="tok-op">*</span><span class="tok-kw">__restrict__</span> V_mean,
                      <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> qo_len, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> kv_len, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> num_kv_groups,
                      <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_bz_q, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_seq_q, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_h_q,
                      <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_bz_k, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_seq_k, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_h_k,
                      <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_bz_v, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_seq_v, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_h_v,
                      <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_bz_o, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_seq_o, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_h_o,
                      <span class="tok-type">float</span> sm_scale)
{
  <span class="tok-com">// compile time check</span>
  <span class="tok-kw">static_assert</span>(DTypeQK <span class="tok-op">==</span> DataType<span class="tok-op">::</span>kInt8 <span class="tok-op">||</span> DTypeQK <span class="tok-op">==</span> DataType<span class="tok-op">::</span>kInt4, <span class="tok-str">"DTypeQK must be int8 or int4"</span>);
  <span class="tok-kw">static_assert</span>(Q_GRAN <span class="tok-op">==</span> QuantGranularity<span class="tok-op">::</span>kPerBlock <span class="tok-op">||</span> Q_GRAN <span class="tok-op">==</span> QuantGranularity<span class="tok-op">::</span>kPerWarp <span class="tok-op">||</span> Q_GRAN <span class="tok-op">==</span> QuantGranularity<span class="tok-op">::</span>kPerThread, <span class="tok-str">"Q_GRAN must be kPerBlock, kPerWarp or kPerThread"</span>);
  <span class="tok-kw">static_assert</span>(K_GRAN <span class="tok-op">==</span> QuantGranularity<span class="tok-op">::</span>kPerBlock <span class="tok-op">||</span> K_GRAN <span class="tok-op">==</span> QuantGranularity<span class="tok-op">::</span>kPerWarp <span class="tok-op">||</span> K_GRAN <span class="tok-op">==</span> QuantGranularity<span class="tok-op">::</span>kPerThread, <span class="tok-str">"K_GRAN must be kPerBlock, kPerWarp or kPerThread"</span>);
  <span class="tok-kw">static_assert</span>(std<span class="tok-op">::</span>is_same<span class="tok-op"><</span>DTypeSVAccum, <span class="tok-type">float</span><span class="tok-op">>::</span>value <span class="tok-op">||</span> <span class="tok-op">!</span>use_inst_buffer, <span class="tok-str">"use_inst_buffer only supports DTypeSVAccum as float"</span>);
  <span class="tok-kw">static_assert</span>(std<span class="tok-op">::</span>is_same<span class="tok-op"><</span>DTypeSVAccum, <span class="tok-type">float</span><span class="tok-op">>::</span>value <span class="tok-op">||</span> std<span class="tok-op">::</span>is_same<span class="tok-op"><</span>DTypeSVAccum, <span class="tok-type">half</span><span class="tok-op">>::</span>value, <span class="tok-str">"DTypeSVAccum must be float or half"</span>);
  <span class="tok-kw">static_assert</span>(std<span class="tok-op">::</span>is_same<span class="tok-op"><</span>DTypeOut, <span class="tok-type">half</span><span class="tok-op">>::</span>value <span class="tok-op">||</span> std<span class="tok-op">::</span>is_same<span class="tok-op"><</span>DTypeOut, nv_bfloat16<span class="tok-op">>::</span>value, <span class="tok-str">"DTypeOut must be half or nv_bfloat16"</span>);
  <span class="tok-kw">static_assert</span>(head_dim <span class="tok-op">%</span> <span class="tok-num">64</span> <span class="tok-op">==</span> <span class="tok-num">0</span>, <span class="tok-str">"head_dim must be a multiple of 64"</span>);
  <span class="tok-kw">static_assert</span>(<span class="tok-op">!</span>fuse_v_mean <span class="tok-op">||</span> std<span class="tok-op">::</span>is_same<span class="tok-op"><</span>DTypeSVAccum, <span class="tok-type">half</span><span class="tok-op">>::</span>value, <span class="tok-str">"fuse_v_mean only supports half"</span>);
  <span class="tok-kw">static_assert</span>(CTA_Q <span class="tok-op">/</span> CTA_K <span class="tok-op"><=</span> <span class="tok-num">2</span>); <span class="tok-com">// for efficient causal implementation</span>

  <span class="tok-kw">using</span> DTypeOut2 <span class="tok-op">=</span> <span class="tok-kw">typename</span> std<span class="tok-op">::</span>conditional<span class="tok-op"><</span>std<span class="tok-op">::</span>is_same<span class="tok-op"><</span>DTypeOut, <span class="tok-type">half</span><span class="tok-op">>::</span>value, half2, nv_bfloat162<span class="tok-op">>::</span>type;

  <span class="tok-kw">constexpr</span> <span class="tok-type">uint32_t</span> num_warps_q <span class="tok-op">=</span> CTA_Q <span class="tok-op">/</span> WARP_Q;
  <span class="tok-kw">constexpr</span> <span class="tok-type">uint32_t</span> num_warps_k <span class="tok-op">=</span> CTA_K <span class="tok-op">/</span> WARP_K;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Q/K: INT8/INT4/FP8 per-granularity; V: FP16; accumulation: FP32/FP16; quantization granularity: block/warp/thread.

**Annotations:**

- `static_assert(DTypeQK == kInt8 || kInt4)` and granularity asserts document supported formats in source.- sm89/sm90 FP8 variants exist as separate files (`qk_int_sv_f8_cuda_sm89.cuh`, `_sm90.cu`).- Not checked: MMA instruction usage (in `mma.cuh`).
<a id="att-10-webgpu--vulkan--opencl--metal-flash-attention-llamacpp-multi-backend"></a>
## ATT-10. WebGPU / Vulkan / OpenCL / Metal flash attention (llama.cpp multi-backend) [#](#att-10-webgpu--vulkan--opencl--metal-flash-attention-llamacpp-multi-backend)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/flash_attn.wgsl` L57–L140 + `ggml/src/ggml-vulkan/vulkan-shaders/flash_attn_prefill.comp` L1–L60 + `ggml/src/ggml-opencl/kernels/flash_attn_f16.cl` L43–L100 + `ggml/src/ggml-metal/kernels/fa_f16.metal` L30–L40 (`abridged`) · license MIT · languages WGSL / SPIR-V GLSL / OpenCL C / Metal · backends WebGPU / Vulkan / OpenCL / Metal · status verified-source, abridged.

Four backends, four languages, one algorithm: online-softmax flash attention with template/specialization for head dim and mask. The WebGPU shader (`flash_attn.wgsl`, `calc_softmax_term` + `main`) shows the online recurrence and softcap/mask specializations; the Vulkan prefill shader uses `local_size_x_id` specialization constants; the OpenCL kernel (`flash_attn_f16`) and Metal instantiation table (`fa_f16.metal` host_name template instantiations for dk/dv 32..256) complete the set. kernels.md records all four under flash/prefill attention.

<pre><code><span class="tok-kw">fn</span> <span class="tok-fn">calc_softmax_term</span>(kv_idx<span class="tok-op">:</span> <span class="tok-type">u32</span>, q_tile_row<span class="tok-op">:</span> <span class="tok-type">u32</span>, slope<span class="tok-op">:</span> <span class="tok-type">f32</span>) <span class="tok-op">-></span> <span class="tok-type">f32</span> {
    <span class="tok-kw">var</span> v <span class="tok-op">=</span> <span class="tok-fn">select</span>(FLOAT_MIN,
                   <span class="tok-type">f32</span>(inter_shmem[kv_idx <span class="tok-op">+</span> q_tile_row <span class="tok-op">*</span> KV_TILE]) <span class="tok-op">*</span> params.scale,
                   kv_idx <span class="tok-op"><</span> KV_TILE);
<span class="tok-pre">#ifdef</span> LOGIT_SOFTCAP
    v <span class="tok-op">=</span> params.logit_softcap <span class="tok-op">*</span> <span class="tok-fn">tanh</span>(v);
<span class="tok-pre">#endif</span>
<span class="tok-pre">#ifdef</span> MASK
    <span class="tok-kw">let</span> mask_val <span class="tok-op">=</span> <span class="tok-fn">select</span>(<span class="tok-num">0.0</span>, <span class="tok-type">f32</span>(mask_shmem[q_tile_row <span class="tok-op">*</span> KV_TILE <span class="tok-op">+</span> kv_idx]), kv_idx <span class="tok-op"><</span> KV_TILE);
    <span class="tok-kw">let</span> mask_term <span class="tok-op">=</span> slope <span class="tok-op">*</span> mask_val;
    v <span class="tok-op">+=</span> mask_term;
<span class="tok-pre">#endif</span>
    <span class="tok-kw">return</span> v;
}

<span class="tok-pre">@compute</span> <span class="tok-pre">@workgroup_size</span>(WG_SIZE)
<span class="tok-kw">fn</span> <span class="tok-fn">main</span>(<span class="tok-pre">@builtin</span>(workgroup_id) wg_id<span class="tok-op">:</span> <span class="tok-type">vec3</span><span class="tok-op"><</span><span class="tok-type">u32</span><span class="tok-op">></span>,
    <span class="tok-pre">@builtin</span>(local_invocation_id) local_id<span class="tok-op">:</span> <span class="tok-type">vec3</span><span class="tok-op"><</span><span class="tok-type">u32</span><span class="tok-op">></span>,
    <span class="tok-pre">@builtin</span>(subgroup_id) subgroup_id<span class="tok-op">:</span> <span class="tok-type">u32</span>,
    <span class="tok-pre">@builtin</span>(subgroup_size) subgroup_size<span class="tok-op">:</span> <span class="tok-type">u32</span>,
    <span class="tok-pre">@builtin</span>(num_subgroups) num_subgroups<span class="tok-op">:</span> <span class="tok-type">u32</span>,
    <span class="tok-pre">@builtin</span>(subgroup_invocation_id) sg_inv_id<span class="tok-op">:</span> <span class="tok-type">u32</span>) {

    <span class="tok-com">// initialize row max for online softmax</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As ATT-1 across four languages; head dims via templates/specialization constants; online softmax in all.

**Annotations:**

- WebGPU: `calc_softmax_term` applies scale + optional softcap + mask per KV index.- Vulkan: `local_size_x_id = 0` specialization constant selects workgroup size at pipeline creation.- OpenCL: `flash_attn_f16.cl` kernel; quantized-KV variants (`flash_attn_f32_q4_0.cl`, `_q8_0.cl`) exist as separate files.- Metal: `fa_f16.metal` is an instantiation table (host_name template instantiations per head dim).
