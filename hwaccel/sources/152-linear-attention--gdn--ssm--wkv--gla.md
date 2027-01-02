# Linear attention / GDN / SSM / WKV / GLA [#](#linear-attention--gdn--ssm--wkv--gla)
Canonical row: [`kernels.md` § Linear attention (GDN / SSM / WKV / GLA)](docs/kernels.html). Recurrent + chunked scan; gated delta net (GDN), state-space models (Mamba/SSM), WKV, GLA. Source-present across CUDA, SYCL, Metal, WebGPU, Vulkan, OpenCL, Triton (sglang FLA), and the vLLM ROCm KDA kernel. This is one of the broadest families in the clones.

<a id="lin-1-llamacpp-cuda-gated-delta-net-gated_delta_netcu--gated-delta-net-mmacu"></a>
## LIN-1. llama.cpp CUDA gated delta net (`gated_delta_net.cu` + `gated-delta-net-mma.cu`) [#](#lin-1-llamacpp-cuda-gated-delta-net-gated_delta_netcu--gated-delta-net-mmacu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/gated_delta_net.cu` L28–L110 (`gated_delta_net_cuda`, abridged) + `gated-delta-net-mma.cu` L149–L235 (`gdn_single`, abridged) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The GDN (gated delta net) recurrent update: `gated_delta_net_cuda` is the scalar path (launch bounds keyed to warp size and S_v), `gdn_single` is the MMA (tensor-core) path for the delta-rule state update. The README long-tail names `gated_delta_net`, `gated-delta-net-mma` map here. The SYCL twin (`gated_delta_net.cpp`), Metal (`gated_delta_net.metal`), WebGPU (`gated_delta_net.wgsl`), Vulkan (`gated_delta_net.comp`), OpenCL (`gated_delta_net.cl`) implement the same recurrence; the SGLang Triton FLA family (§LIN-8) is the chunked/portable variant.

<code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-kw">__launch_bounds__</span>((<span class="tok-fn">ggml_cuda_get_physical_warp_size</span>() <span class="tok-op"><</span> S_v <span class="tok-op">?</span> <span class="tok-fn">ggml_cuda_get_physical_warp_size</span>() <span class="tok-op">:</span> S_v) <span class="tok-op">*</span> <span class="tok-num">4</span>, <span class="tok-num">2</span>)
<span class="tok-fn">gated_delta_net_cuda</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> q,
                                     <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> k,
                                     <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> v,
                                     <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> g,
                                     <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> beta,
                                     <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> curr_state,
                                     <span class="tok-type">float</span> <span class="tok-op">*</span>       dst,
                                     <span class="tok-type">float</span> <span class="tok-op">*</span>       state,
                                     <span class="tok-type">int64_t</span>       H,
                                     <span class="tok-type">int64_t</span>       n_tokens,
                                     <span class="tok-type">int64_t</span>       n_seqs,
                                     <span class="tok-type">int64_t</span>       sq1,
                                     <span class="tok-type">int64_t</span>       sq2,
                                     <span class="tok-type">int64_t</span>       sq3,
                                     <span class="tok-type">int64_t</span>       sv1,
                                     <span class="tok-type">int64_t</span>       sv2,
                                     <span class="tok-type">int64_t</span>       sv3,
                                     <span class="tok-type">int64_t</span>       sb1,
                                     <span class="tok-type">int64_t</span>       sb2,
                                     <span class="tok-type">int64_t</span>       sb3,
                                     <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   neqk1_magic,
                                     <span class="tok-kw">const</span> <span class="tok-type">uint3</span>   rq3_magic,
                                     <span class="tok-type">float</span>         scale,
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** GDN: recurrent state update; delta rule; scalar+MMA paths; state cache.

**Annotations:**

- Scalar path (`gated_delta_net_cuda`) + MMA path (`gdn_single`) = two implementations.- Recurrent state (`curr_state`) updated per token; delta rule.- Not checked: MMA path details, other backends.
<a id="lin-2-llamacpp-cuda-wkv-wkvcu--gla-glacu"></a>
## LIN-2. llama.cpp CUDA WKV (`wkv.cu`) + GLA (`gla.cu`) [#](#lin-2-llamacpp-cuda-wkv-wkvcu--gla-glacu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/wkv.cu` L69–L142 (`rwkv_wkv7_f32`, abridged) + L5 (`rwkv_wkv_f32`) + L143 (wkv7 variant) + `gla.cu` L5–L93 (`gated_linear_attn_f32`, full) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

WKV (RWKV) linear attention: `rwkv_wkv_f32` (WKV6) and `rwkv_wkv7_f32` (WKV7) implement the recurrent WKV scan over (B, T, C, H). GLA (gated linear attention) is `gated_linear_attn_f32` (the full 93-line file is shown). The README long-tail names `wkv`, `gla` map here. The SYCL twins (`wkv.cpp`, `gla.cpp`), Metal (`wkv.metal`), Vulkan (`wkv6/wkv7.comp`, `gla.comp`), OpenCL (`gated_delta_net.cl` covers GDN; WKV/GLA via respective files) complete the set.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">rwkv_wkv7_f32</span>(<span class="tok-kw">const</span> <span class="tok-type">int</span> B, <span class="tok-kw">const</span> <span class="tok-type">int</span> T, <span class="tok-kw">const</span> <span class="tok-type">int</span> C, <span class="tok-kw">const</span> <span class="tok-type">int</span> H, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> r, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> w, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> k, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> v, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> a, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> b, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> s, <span class="tok-type">float</span> <span class="tok-op">*</span> dst) {
    <span class="tok-kw">const</span> <span class="tok-type">int</span> tid <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> bid <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> head_size <span class="tok-op">=</span> block_size;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> batch_i <span class="tok-op">=</span> bid <span class="tok-op">/</span> H;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> head_i <span class="tok-op">=</span> bid <span class="tok-op">%</span> H;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> state_size <span class="tok-op">=</span> C <span class="tok-op">*</span> head_size;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> n_seq_tokens <span class="tok-op">=</span> T <span class="tok-op">/</span> B;

    <span class="tok-type">float</span> state[head_size];
    <span class="tok-kw">__shared__</span> <span class="tok-type">float</span> _r[head_size], _w[head_size], _k[head_size], _a[head_size], _b[head_size];

<span class="tok-pre">    #pragma</span> unroll
    <span class="tok-kw">for</span> (<span class="tok-type">int</span> i <span class="tok-op">=</span> <span class="tok-num">0</span>; i <span class="tok-op"><</span> head_size; i<span class="tok-op">++</span>) {
        state[i] <span class="tok-op">=</span> s[batch_i <span class="tok-op">*</span> state_size <span class="tok-op">+</span> head_i <span class="tok-op">*</span> head_size <span class="tok-op">*</span> head_size <span class="tok-op">+</span> tid <span class="tok-op">*</span> head_size <span class="tok-op">+</span> i];
    }

    <span class="tok-kw">for</span> (<span class="tok-type">int</span> t <span class="tok-op">=</span> batch_i <span class="tok-op">*</span> n_seq_tokens <span class="tok-op">*</span> C <span class="tok-op">+</span> head_i <span class="tok-op">*</span> head_size <span class="tok-op">+</span> tid; t <span class="tok-op"><</span> (batch_i <span class="tok-op">+</span> <span class="tok-num">1</span>) <span class="tok-op">*</span> n_seq_tokens <span class="tok-op">*</span> C <span class="tok-op">+</span> head_i <span class="tok-op">*</span> head_size <span class="tok-op">+</span> tid; t <span class="tok-op">+=</span> C) {
        <span class="tok-kw">__syncthreads</span>();
        _r[tid] <span class="tok-op">=</span> r[t];
        _w[tid] <span class="tok-op">=</span> w[t];
        _k[tid] <span class="tok-op">=</span> k[t];
        _a[tid] <span class="tok-op">=</span> a[t];
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** WKV/GLA: recurrent scan; state cache; (B,T,C,H) layout.

**Annotations:**

- WKV6 + WKV7 variants; recurrent scan over T.- GLA full file shown (93 lines).- Not checked: other backends.
<a id="lin-3-llamacpp-cuda-ssm-scan--conv-ssm-scancu--ssm-convcu"></a>
## LIN-3. llama.cpp CUDA SSM scan + conv (`ssm-scan.cu` + `ssm-conv.cu`) [#](#lin-3-llamacpp-cuda-ssm-scan--conv-ssm-scancu--ssm-convcu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/ssm-scan.cu` L34–L143 (`__launch_bounds__(splitD,1)` kernel, abridged) + L144 (d_state kernel) + L388 (`ssm_ssd_prepare_dt_kernel`) + L474 (`ssm_ssd_pre_matmul_kernel`) + `ssm-conv.cu` L6–L60 (`ssm_conv_f32`, abridged) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The Mamba/SSM family: `ssm-scan.cu` holds the SSD (state-space duality) scan kernels (prepare_dt, pre_matmul, scan), `ssm-conv.cu` holds the causal conv1d stage (`ssm_conv_f32`, `ssm_conv_long_token_f32`). The README long-tail names `ssm-conv`, `ssm-scan`, `ssm_conv`, `ssm_scan` map here. The WebGPU `ssm_scan.wgsl`/`ssm_conv.wgsl`, Metal `ssm.metal`, OpenCL `ssm_scan.cl`/`ssm_conv.cl`, Vulkan `ssm_scan.comp`/`ssm_conv.comp`, SYCL `ssm_scan.cpp`/`ssm_conv.cpp` complete the set; the ThunderKittens `mamba2.cu` (§LIN-7) is the tile-DSL variant.

<code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-kw">__launch_bounds__</span>(splitD, <span class="tok-num">1</span>)
    <span class="tok-fn">ssm_scan_f32</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> src0_ptr, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> src1_ptr, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> src2_ptr,
                 <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> src3_ptr, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> src4_ptr, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> src5_ptr,
                 <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span> src6_ptr, <span class="tok-type">float</span> <span class="tok-op">*</span> dst_ptr,
                 <span class="tok-kw">const</span> <span class="tok-type">int</span> src0_nb2, <span class="tok-kw">const</span> <span class="tok-type">int</span> src0_nb3, <span class="tok-kw">const</span> <span class="tok-type">int</span> src1_nb2, <span class="tok-kw">const</span> <span class="tok-type">int</span> src1_nb3,
                 <span class="tok-kw">const</span> <span class="tok-type">int</span> src2_nb1, <span class="tok-kw">const</span> <span class="tok-type">int</span> src2_nb2, <span class="tok-kw">const</span> <span class="tok-type">int</span> src3_nb1,
                 <span class="tok-kw">const</span> <span class="tok-type">int</span> src4_nb2, <span class="tok-kw">const</span> <span class="tok-type">int</span> src4_nb3, <span class="tok-kw">const</span> <span class="tok-type">int</span> src5_nb2, <span class="tok-kw">const</span> <span class="tok-type">int</span> src5_nb3,
                 <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> s_off, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> d_inner, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> L_param)
{
    <span class="tok-kw">const</span> <span class="tok-type">float</span>   <span class="tok-op">*</span> GGML_CUDA_RESTRICT src0 <span class="tok-op">=</span> src0_ptr;
    <span class="tok-kw">const</span> <span class="tok-type">float</span>   <span class="tok-op">*</span> GGML_CUDA_RESTRICT src1 <span class="tok-op">=</span> src1_ptr;
    <span class="tok-kw">const</span> <span class="tok-type">float</span>   <span class="tok-op">*</span> GGML_CUDA_RESTRICT src2 <span class="tok-op">=</span> src2_ptr;
    <span class="tok-kw">const</span> <span class="tok-type">float</span>   <span class="tok-op">*</span> GGML_CUDA_RESTRICT src3 <span class="tok-op">=</span> src3_ptr;
    <span class="tok-kw">const</span> <span class="tok-type">float</span>   <span class="tok-op">*</span> GGML_CUDA_RESTRICT src4 <span class="tok-op">=</span> src4_ptr;
    <span class="tok-kw">const</span> <span class="tok-type">float</span>   <span class="tok-op">*</span> GGML_CUDA_RESTRICT src5 <span class="tok-op">=</span> src5_ptr;
    <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span> GGML_CUDA_RESTRICT src6 <span class="tok-op">=</span> src6_ptr;
    <span class="tok-type">float</span>         <span class="tok-op">*</span> GGML_CUDA_RESTRICT dst  <span class="tok-op">=</span> dst_ptr;
    <span class="tok-kw">const</span> <span class="tok-type">size_t</span> L <span class="tok-op">=</span> L_template <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">?</span> L_param <span class="tok-op">:</span> L_template;
    <span class="tok-fn">ggml_cuda_pdl_sync</span>();
    <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>s0_block <span class="tok-op">=</span> (<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>)((<span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span>)src0 <span class="tok-op">+</span> src6[<span class="tok-kw">blockIdx</span>.x] <span class="tok-op">*</span> src0_nb3 <span class="tok-op">+</span> <span class="tok-kw">blockIdx</span>.y <span class="tok-op">*</span> splitD <span class="tok-op">*</span> src0_nb2);
    <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>x_block <span class="tok-op">=</span> (<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>)((<span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span>)src1 <span class="tok-op">+</span> (<span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> src1_nb3) <span class="tok-op">+</span> <span class="tok-kw">blockIdx</span>.y <span class="tok-op">*</span> splitD <span class="tok-op">*</span> <span class="tok-kw">sizeof</span>(<span class="tok-type">float</span>));
    <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>dt_block <span class="tok-op">=</span> (<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>)((<span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span>)src2 <span class="tok-op">+</span> (<span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> src2_nb2) <span class="tok-op">+</span> <span class="tok-kw">blockIdx</span>.y <span class="tok-op">*</span> splitD <span class="tok-op">*</span> <span class="tok-kw">sizeof</span>(<span class="tok-type">float</span>));
    <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>A_block <span class="tok-op">=</span> (<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>)((<span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span>)src3 <span class="tok-op">+</span> <span class="tok-kw">blockIdx</span>.y <span class="tok-op">*</span> splitD <span class="tok-op">*</span> src3_nb1);
    <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>B_block <span class="tok-op">=</span> (<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>)((<span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span>)src4 <span class="tok-op">+</span> (<span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> src4_nb3));
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** SSM/Mamba: scan + conv stages; recurrent state; chunked (SSD).

**Annotations:**

- SSD scan: prepare_dt → pre_matmul → scan (multi-kernel pipeline).- Causal conv1d stage separate (`ssm_conv_f32`).- Not checked: other backends, mamba2 TK variant.
<a id="lin-4-llamacpp-sycl-gdn--wkv--gla--ssm"></a>
## LIN-4. llama.cpp SYCL GDN / WKV / GLA / SSM [#](#lin-4-llamacpp-sycl-gdn--wkv--gla--ssm)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/gated_delta_net.cpp` L1–L80 + `wkv.cpp` L1–L70 + `gla.cpp` L1–L107 + `ssm_scan.cpp` L1–L90 + `ssm_conv.cpp` (abridged) · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

The SYCL backend carries the full linear-attention family (GDN, WKV, GLA, SSM scan/conv) mirroring the CUDA set. Recorded for cross-backend equivalence; bodies not individually excerpted to control size.

<pre><code><span class="tok-pre">#include</span> <span class="tok-op"><</span>sycl<span class="tok-op">/</span>sycl.hpp<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-str">"dpct/helper.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"common.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"ggml.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"gated_delta_net.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cmath<span class="tok-op">></span>

<span class="tok-pre">#ifdef</span> GGML_SYCL_DMMV_HAS_ESIMD
<span class="tok-pre">#    include</span> <span class="tok-op"><</span>sycl<span class="tok-op">/</span>ext<span class="tok-op">/</span>intel<span class="tok-op">/</span>esimd.hpp<span class="tok-op">></span>

<span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">launch_gated_delta_net_esimd</span>(<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>   q,
                                         <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>   k,
                                         <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>   v,
                                         <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>   g,
                                         <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>   beta,
                                         <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>   curr_state,
                                         <span class="tok-type">float</span> <span class="tok-op">*</span>         dst,
                                         <span class="tok-type">float</span> <span class="tok-op">*</span>         state,
                                         <span class="tok-type">int64_t</span>         H,
                                         <span class="tok-type">int64_t</span>         n_tokens,
                                         <span class="tok-type">int64_t</span>         n_seqs,
                                         <span class="tok-type">int64_t</span>         sq1,
                                         <span class="tok-type">int64_t</span>         sq2,
                                         <span class="tok-type">int64_t</span>         sq3,
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As LIN-1/2/3; SYCL.

**Annotations:**

- Full family present in SYCL (GDN/WKV/GLA/SSM).- Not checked: individual bodies.
<a id="lin-5-llamacpp-metal--webgpu--vulkan--opencl-linear-attention"></a>
## LIN-5. llama.cpp Metal + WebGPU + Vulkan + OpenCL linear attention [#](#lin-5-llamacpp-metal--webgpu--vulkan--opencl-linear-attention)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-metal/kernels/gated_delta_net.metal` L9–L100 + `wkv.metal` L88–L160 + `ssm.metal` L7–L72 + `ggml/src/ggml-webgpu/wgsl-shaders/gated_delta_net.wgsl` L102–L160 + `ssm_scan.wgsl` L78–L140 + `ssm_conv.wgsl` + `ggml/src/ggml-vulkan/vulkan-shaders/gated_delta_net.comp` L116–L160 + `gla.comp` L25–L70 + `wkv7.comp` L26–L70 + `ssm_scan.comp` L53–L95 + `ssm_conv.comp` L26–L70 + `ggml/src/ggml-opencl/kernels/gated_delta_net.cl` L85–L130 + `ssm_scan.cl` L29–L75 + `dsv4_hc.cl` L12–L55 (`abridged`) · license MIT · languages Metal/WGSL/SPIR-V/OpenCL · backends Metal/WebGPU/Vulkan/OpenCL · status verified-source, abridged.

Four more backends carry GDN/WKV/SSM/GLA. The WebGPU `gated_delta_net.wgsl` (`main` at L102) and `ssm_scan.wgsl` (state-slot indexing) are excerpted below; the rest are inventory-equivalent. kernels.md records all of these under the linear-attention row.

<pre><code><span class="tok-kw">fn</span> <span class="tok-fn">main</span>(
    <span class="tok-pre">@builtin</span>(workgroup_id) workgroup_id<span class="tok-op">:</span> <span class="tok-type">vec3</span><span class="tok-op"><</span><span class="tok-type">u32</span><span class="tok-op">></span>,
    <span class="tok-pre">@builtin</span>(local_invocation_id) local_id<span class="tok-op">:</span> <span class="tok-type">vec3</span><span class="tok-op"><</span><span class="tok-type">u32</span><span class="tok-op">></span>
) {
    <span class="tok-kw">let</span> head_id <span class="tok-op">=</span> workgroup_id.x;
    <span class="tok-kw">let</span> seq_id <span class="tok-op">=</span> workgroup_id.y;
    <span class="tok-kw">let</span> col <span class="tok-op">=</span> local_id.x;

    <span class="tok-kw">let</span> iq1 <span class="tok-op">=</span> head_id <span class="tok-op">%</span> params.neq1;
    <span class="tok-kw">let</span> iq3 <span class="tok-op">=</span> seq_id <span class="tok-op">/</span> params.rq3;

    <span class="tok-kw">let</span> state_size <span class="tok-op">=</span> S_V <span class="tok-op">*</span> S_V;
    <span class="tok-com">// input state holds s0 only [S_v, S_v, H, n_seqs]: per-seq stride is H*D.</span>
    <span class="tok-kw">let</span> state_in_base <span class="tok-op">=</span> (seq_id <span class="tok-op">*</span> params.h <span class="tok-op">+</span> head_id) <span class="tok-op">*</span> state_size;
    <span class="tok-kw">let</span> state_out_base <span class="tok-op">=</span> (seq_id <span class="tok-op">*</span> params.h <span class="tok-op">+</span> head_id) <span class="tok-op">*</span> state_size;

<span class="tok-pre">#ifdef</span> FUSED_CACHE
    <span class="tok-kw">let</span> state_size_per_snap <span class="tok-op">=</span> params.dst_fuse_nb2;
    <span class="tok-kw">let</span> snap_off <span class="tok-op">=</span> params.dst_fuse_off;
<span class="tok-pre">#else</span>
    <span class="tok-kw">let</span> state_size_per_snap <span class="tok-op">=</span> state_size <span class="tok-op">*</span> params.h <span class="tok-op">*</span> params.n_seqs;
    <span class="tok-kw">let</span> snap_off <span class="tok-op">=</span> params.s_off;
<span class="tok-pre">#endif</span>

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As LIN-1/2/3; four backends.

**Annotations:**

- WebGPU GDN `main` (L102) + ssm_scan state-slot indexing.- Metal gated_delta_net/wkv/ssm kernels.- Vulkan GDN/GLA/WKV7/SSM shaders.- OpenCL GDN/SSM/dsv4_hc.- Not checked: full bodies.
<a id="lin-6-mlx-metal-gated-delta-update-gated_delta_updatemetal"></a>
## LIN-6. MLX Metal gated delta update (`gated_delta_update.metal`) [#](#lin-6-mlx-metal-gated-delta-update-gated_delta_updatemetal)
**Provenance:** mlx @ `85e9a4ea` · `mlx/backend/metal/kernels/gated_delta_update.metal` L1–L50 (`abridged`) · license MIT · language Metal · backend Metal (Apple) · status verified-source, abridged.

MLX ships a gated-delta-update Metal kernel (with `_nax` and `_vjp` variants for new-architecture and vector-Jacobian paths). Recorded for the Metal GDN row; the `_vjp` variants indicate autograd support.

<pre><code><span class="tok-pre">#include</span> <span class="tok-str">"mlx/backend/metal/kernels/gated_delta_update.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"mlx/backend/metal/kernels/utils.h"</span>

<span class="tok-kw">using</span> <span class="tok-kw">namespace</span> metal;

<span class="tok-pre">#define</span> <span class="tok-fn">instantiate_gated_delta_update_seq</span>(in_type, dk, dv, hk, hv, ckpt) \
  <span class="tok-fn">instantiate_kernel</span>(                                                    \
      <span class="tok-str">"seq_gated_delta_"</span> #in_type <span class="tok-str">"_"</span> #dk <span class="tok-str">"_"</span> #dv <span class="tok-str">"_"</span> #hk <span class="tok-str">"_"</span> #hv         \
      <span class="tok-str">"_"</span> #ckpt,                                                         \
      gated_delta_seq,                                                   \
      in_type,                                                           \
      dk,                                                                \
      dv,                                                                \
      hk,                                                                \
      hv,                                                                \
      ckpt)

<span class="tok-pre">#define</span> <span class="tok-fn">instantiate_gated_delta_update_fused_chunk</span>(in_type, dk, dv, hk, hv, c) \
  <span class="tok-fn">instantiate_kernel</span>(                                                          \
      <span class="tok-str">"gated_delta_fused_chunk_"</span> #in_type <span class="tok-str">"_"</span> #dk <span class="tok-str">"_"</span> #dv <span class="tok-str">"_"</span> #hk <span class="tok-str">"_"</span> #hv      \
      <span class="tok-str">"_"</span> #c,                                                                  \
      gated_delta_fused_chunk,                                                 \
      in_type,                                                                 \
      dk,                                                                      \
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** GDN: recurrent update; Metal; autograd variants.

**Annotations:**

- GDN update + nax/vjp variants.- Not checked: full body.
<a id="lin-7-thunderkittens-linear-attention--mamba2-tile-dsl"></a>
## LIN-7. ThunderKittens linear attention + Mamba2 (tile DSL) [#](#lin-7-thunderkittens-linear-attention--mamba2-tile-dsl)
**Provenance:** thunderkittens @ `67845f5f` · `kernels/linear_attention/linear_attention.cu` L39–L110 (`abridged`) + `kernels/mamba2/mamba2.cu` L1–L60 (`abridged`) + `kernels/rotary/rotary.cu` L11–L80 (§ROPE) · license MIT · language CUDA C++ (TK tile DSL) · backend CUDA · status verified-source, abridged.

ThunderKittens expresses linear attention and Mamba2 with its tile abstraction (`__global__ __launch_bounds__(NUM_THREADS,1)` at linear_attention.cu L133; `mamba2_fwd_template` struct at mamba2.cu L50). The TK `rotary.cu` (ROPE-TK below) and GEMM kernels complete the TK family. Recorded for the CUDA tile-DSL linear-attention row.

<pre><code><span class="tok-kw">template</span><span class="tok-op"><</span>ducks<span class="tok-op">::</span>rt<span class="tok-op">::</span>row_layout RT<span class="tok-op">></span>
<span class="tok-kw">__device__</span> <span class="tok-kw">static</span> <span class="tok-kw">inline</span> <span class="tok-type">void</span> <span class="tok-fn">wg_mask</span>(RT <span class="tok-op">&</span>dst, <span class="tok-kw">const</span> RT <span class="tok-op">&</span>src, <span class="tok-type">float</span> slope) {
    <span class="tok-kw">const</span> <span class="tok-kw">typename</span> RT<span class="tok-op">::</span>dtype packed_val <span class="tok-op">=</span> base_types<span class="tok-op">::</span>packing<span class="tok-op"><</span><span class="tok-kw">typename</span> RT<span class="tok-op">::</span>dtype<span class="tok-op">>::</span><span class="tok-fn">pack</span>(<span class="tok-num">0.0f</span>);

    <span class="tok-type">int</span> i <span class="tok-op">=</span> <span class="tok-fn">warpid</span>() <span class="tok-op">%</span> kittens<span class="tok-op">::</span>WARPGROUP_WARPS;
<span class="tok-pre">    #pragma</span> unroll
    <span class="tok-kw">for</span>(<span class="tok-type">int</span> j <span class="tok-op">=</span> <span class="tok-num">0</span>; j <span class="tok-op"><</span> dst.width; j<span class="tok-op">++</span>) {
        <span class="tok-kw">if</span>(j <span class="tok-op"><</span> i) { <span class="tok-com">// below the diagonal, copy</span>
<span class="tok-pre">            #pragma</span> unroll
            <span class="tok-kw">for</span>(<span class="tok-type">int</span> k <span class="tok-op">=</span> <span class="tok-num">0</span>; k <span class="tok-op"><</span> dst.packed_per_tile; k<span class="tok-op">++</span>) {
                <span class="tok-kw">const</span> <span class="tok-type">int</span> row <span class="tok-op">=</span> (i <span class="tok-op">*</span> dst.tile_size_row) <span class="tok-op">+</span> ((k <span class="tok-op">%</span> <span class="tok-num">2</span>) <span class="tok-op">*</span> <span class="tok-num">8</span>) <span class="tok-op">+</span> ((<span class="tok-fn">laneid</span>() <span class="tok-op">/</span> <span class="tok-num">4</span>));
                <span class="tok-kw">const</span> <span class="tok-type">int</span> col_x <span class="tok-op">=</span> (j <span class="tok-op">*</span> dst.tile_size_col) <span class="tok-op">+</span> ((k <span class="tok-op">/</span> <span class="tok-num">2</span>) <span class="tok-op">*</span> <span class="tok-num">8</span>) <span class="tok-op">+</span> ((<span class="tok-fn">laneid</span>() <span class="tok-op">%</span> <span class="tok-num">4</span>) <span class="tok-op">*</span> <span class="tok-num">2</span>);
                <span class="tok-kw">const</span> <span class="tok-type">int</span> col_y <span class="tok-op">=</span> (j <span class="tok-op">*</span> dst.tile_size_col) <span class="tok-op">+</span> ((k <span class="tok-op">/</span> <span class="tok-num">2</span>) <span class="tok-op">*</span> <span class="tok-num">8</span>) <span class="tok-op">+</span> ((<span class="tok-fn">laneid</span>() <span class="tok-op">%</span> <span class="tok-num">4</span>) <span class="tok-op">*</span> <span class="tok-num">2</span>) <span class="tok-op">+</span> <span class="tok-num">1</span>;

                <span class="tok-kw">const</span> <span class="tok-type">float</span> decay_x <span class="tok-op">=</span> <span class="tok-fn">__expf</span>(<span class="tok-op">-</span><span class="tok-num">1.0f</span> <span class="tok-op">*</span> slope <span class="tok-op">*</span> (row <span class="tok-op">-</span> col_x));
                <span class="tok-kw">const</span> <span class="tok-type">float</span> decay_y <span class="tok-op">=</span> <span class="tok-fn">__expf</span>(<span class="tok-op">-</span><span class="tok-num">1.0f</span> <span class="tok-op">*</span> slope <span class="tok-op">*</span> (row <span class="tok-op">-</span> col_y));

                dst.tiles[i][j].data[k].x <span class="tok-op">=</span> src.tiles[i][j].data[k].x <span class="tok-op">*</span> decay_x;
                dst.tiles[i][j].data[k].y <span class="tok-op">=</span> src.tiles[i][j].data[k].y <span class="tok-op">*</span> decay_y;
            }
        }
        <span class="tok-kw">else</span> <span class="tok-kw">if</span>(j <span class="tok-op">></span> i) { <span class="tok-com">// above the diagonal, zero</span>
<span class="tok-pre">            #pragma</span> unroll
            <span class="tok-kw">for</span>(<span class="tok-type">int</span> k <span class="tok-op">=</span> <span class="tok-num">0</span>; k <span class="tok-op"><</span> dst.packed_per_tile; k<span class="tok-op">++</span>) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Linear attention/Mamba2: TK tile DSL; recurrent+chunked.

**Annotations:**

- TK tile primitives for the scan/recurrence.- mamba2_fwd_template struct (producer/consumer setup/load/store).- Not checked: full bodies.
<a id="lin-8-sglang-triton-fla-gated-delta-rule-chunked--recurrent"></a>
## LIN-8. SGLang Triton FLA (gated delta rule, chunked + recurrent) [#](#lin-8-sglang-triton-fla-gated-delta-rule-chunked--recurrent)
**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/fla/fused_recurrent.py` L17–L126 (`fused_recurrent_gated_delta_rule_fwd_kernel`, abridged) + L188 (packed decode kernel) + `chunk_fwd.py` L40–L376 (`chunk_gated_delta_rule_fwd_kkt_solve_kernel`) + `triton_gdn_fused_proj.py` L23–L110 (§LIN-9) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source, abridged.

SGLang ships a Triton FLA (flash linear attention) family: fused recurrent gated-delta-rule forward (and a packed-decode variant at L188), chunked forward (`chunk_fwd.py`, `chunk_intra.py`, `chunk_o.py`, `cumsum.py`), and fused norm/gate (`fused_norm_gate.py`). This is the portable Triton counterpart of the CUDA GDN kernels (§LIN-1): same gated delta rule, recurrent + chunked forms.

<code><span class="tok-kw">def</span> <span class="tok-fn">fused_recurrent_gated_delta_rule_fwd_kernel</span><span class="tok-op">(</span>
    q<span class="tok-op">,</span>
    k<span class="tok-op">,</span>
    v<span class="tok-op">,</span>
    g<span class="tok-op">,</span>
    beta<span class="tok-op">,</span>
    o<span class="tok-op">,</span>
    h0<span class="tok-op">,</span>
    ht<span class="tok-op">,</span>
    cu_seqlens<span class="tok-op">,</span>
    scale<span class="tok-op">,</span>
    T<span class="tok-op">,</span>
    B<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    H<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    HV<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    K<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    V<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    BK<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    BV<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    USE_INITIAL_STATE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com"># whether to use initial state</span>
    STORE_FINAL_STATE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com"># whether to store final state</span>
    IS_BETA_HEADWISE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com"># whether beta is headwise vector or scalar,</span>
    USE_QK_L2NORM_IN_KERNEL<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    IS_VARLEN<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** GDN: recurrent+chunked; Triton; FLA family.

**Annotations:**

- Fused recurrent GDN forward + packed-decode variant.- Chunked forward family (chunk_fwd/chunk_intra/chunk_o).- Not checked: full bodies.
<a id="lin-9-sglang-triton-fused-gdn-projection-triton_gdn_fused_projpy"></a>
## LIN-9. SGLang Triton fused GDN projection (`triton_gdn_fused_proj.py`) [#](#lin-9-sglang-triton-fused-gdn-projection-triton_gdn_fused_projpy)
**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/triton_gdn_fused_proj.py` L23–L110 (`fused_qkvzba_split_reshape_cat_kernel`, abridged) + L169 (contiguous variant) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source, abridged.

A fused GDN input-projection kernel: splits/reshapes/concats the QKVZBA projection in one Triton kernel (the "fusion" is source-present: split+reshape+cat in one kernel). Two variants (standard + contiguous). Recorded for the Triton GDN fusion row.

<code><span class="tok-kw">def</span> <span class="tok-fn">fused_qkvzba_split_reshape_cat_kernel</span><span class="tok-op">(</span>
    mixed_qkv<span class="tok-op">,</span>
    z<span class="tok-op">,</span>
    b<span class="tok-op">,</span>
    a<span class="tok-op">,</span>
    mixed_qkvz<span class="tok-op">,</span>
    mixed_ba<span class="tok-op">,</span>
    NUM_HEADS_QK<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    NUM_HEADS_V<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    HEAD_QK<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    HEAD_V<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
<span class="tok-op">)</span><span class="tok-op">:</span>
    i_bs<span class="tok-op">,</span> i_qk <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">)</span><span class="tok-op">,</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">1</span><span class="tok-op">)</span>
    QKVZ_DIM_T<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr <span class="tok-op">=</span> HEAD_QK <span class="tok-op">*</span> <span class="tok-num">2</span> <span class="tok-op">+</span> NUM_HEADS_V <span class="tok-op">//</span> NUM_HEADS_QK <span class="tok-op">*</span> HEAD_V <span class="tok-op">*</span> <span class="tok-num">2</span>
    BA_DIM_T<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr <span class="tok-op">=</span> NUM_HEADS_V <span class="tok-op">//</span> NUM_HEADS_QK <span class="tok-op">*</span> <span class="tok-num">2</span>
    QKV_DIM_T<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr <span class="tok-op">=</span> HEAD_QK <span class="tok-op">*</span> <span class="tok-num">2</span> <span class="tok-op">+</span> NUM_HEADS_V <span class="tok-op">//</span> NUM_HEADS_QK <span class="tok-op">*</span> HEAD_V
    q_end<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr <span class="tok-op">=</span> HEAD_QK
    blk_q_ptr <span class="tok-op">=</span> <span class="tok-op">(</span>
        mixed_qkvz
        <span class="tok-op">+</span> i_bs <span class="tok-op">*</span> NUM_HEADS_QK <span class="tok-op">*</span> QKVZ_DIM_T
        <span class="tok-op">+</span> i_qk <span class="tok-op">*</span> QKVZ_DIM_T
        <span class="tok-op">+</span> tl<span class="tok-op">.</span>arange<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">,</span> q_end<span class="tok-op">)</span>
    <span class="tok-op">)</span>
    k_end<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr <span class="tok-op">=</span> q_end <span class="tok-op">+</span> HEAD_QK
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** GDN projection: fused split/reshape/cat; Triton.

**Annotations:**

- Fused split+reshape+cat projection.- Two variants (standard/contiguous).- Not checked: full bodies.
<a id="lin-10-vllm-rocm-kda-chunked-attention-kimi-k3-rocm"></a>
## LIN-10. vLLM ROCm KDA chunked attention (Kimi K3, ROCm) [#](#lin-10-vllm-rocm-kda-chunked-attention-kimi-k3-rocm)
**Provenance:** vllm @ `81132543` · `csrc/kimi_k3/fused_kda_chunk_kernel_rocm.cu` L577–L650 (`kda_chunk_fused`, abridged) + L1163 (`kda_group_scan`) + L1399 · license Apache-2.0 · language CUDA/HIP · backend ROCm/HIP · status verified-source, abridged.

A ROCm-specific fused chunked KDA (Kimi Delta Attention) kernel: the in-source comment at L582–L586 explains the workgroup/residency tradeoff ("one workgroup is resident per CU and no LDS/VGPR headroom can add a second. KS raises waves/SIMD by widening the workgroup instead") — source-present evidence of occupancy/register tuning. The `fused_kda_decode_kernel_rocm.cu` sibling is the decode path. Recorded for the ROCm linear-attention row.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-kw">__launch_bounds__</span>(<span class="tok-num">64</span> <span class="tok-op">*</span> WAVES <span class="tok-op">*</span> KS,
                             KS) <span class="tok-type">void</span> <span class="tok-fn">kda_chunk_fused</span>(Params p) {
<span class="tok-pre">#ifdef</span> ROCM_USE_FUSED_PREFILL_KDA
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kNV <span class="tok-op">=</span> BVW <span class="tok-op">/</span> <span class="tok-num">16</span>;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kBV <span class="tok-op">=</span> BVW <span class="tok-op">*</span> WAVES;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kNThread <span class="tok-op">=</span> <span class="tok-num">64</span> <span class="tok-op">*</span> WAVES <span class="tok-op">*</span> KS;
  <span class="tok-com">// The grid is <= num_cus at every launched shape, so one workgroup is</span>
  <span class="tok-com">// resident per CU and no LDS/VGPR headroom can add a second. KS raises</span>
  <span class="tok-com">// waves/SIMD by widening the workgroup instead.</span>
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kNKTL <span class="tok-op">=</span> kNKT <span class="tok-op">/</span> KS;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kNMTL <span class="tok-op">=</span> kNMT <span class="tok-op">/</span> KS;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kNKSL <span class="tok-op">=</span> kNKS <span class="tok-op">/</span> KS;
  <span class="tok-kw">using</span> Tiles <span class="tok-op">=</span> KdaTiles<span class="tok-op"><</span>kBV, kNThread<span class="tok-op">></span>;
  <span class="tok-kw">using</span> L <span class="tok-op">=</span> LdsLayout<span class="tok-op"><</span>kNThread<span class="tok-op">></span>;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kRegsA <span class="tok-op">=</span> <span class="tok-num">2</span> <span class="tok-op">*</span> <span class="tok-kw">decltype</span>(Tiles<span class="tok-op">::</span>w)<span class="tok-op">::</span>kUnits;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kRegsB <span class="tok-op">=</span> <span class="tok-kw">decltype</span>(Tiles<span class="tok-op">::</span>a)<span class="tok-op">::</span>kUnits <span class="tok-op">+</span>
                         <span class="tok-kw">decltype</span>(Tiles<span class="tok-op">::</span>k)<span class="tok-op">::</span>kUnits <span class="tok-op">+</span>
                         <span class="tok-kw">decltype</span>(Tiles<span class="tok-op">::</span>u)<span class="tok-op">::</span>kUnits;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kRegs <span class="tok-op">=</span> kRegsA <span class="tok-op">></span> kRegsB <span class="tok-op">?</span> kRegsA <span class="tok-op">:</span> kRegsB;

  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kStrU <span class="tok-op">=</span> kBV <span class="tok-op">+</span> L<span class="tok-op">::</span>kPad;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kOffU <span class="tok-op">=</span> L<span class="tok-op">::</span>kLdsBuf;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kOffD <span class="tok-op">=</span> kOffU <span class="tok-op">+</span> kBT <span class="tok-op">*</span> kStrU;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> kBufE <span class="tok-op">=</span> kOffD <span class="tok-op">+</span> <span class="tok-num">2</span> <span class="tok-op">*</span> kK;  <span class="tok-com">// decay row, fp32 in bf16 slots</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** KDA: chunked+scan+decode; ROCm; occupancy-tuned.

**Annotations:**

- In-source comment documents workgroup/occupancy tradeoff (LDS/VGPR headroom).- Chunked + group-scan + decode variants.- Not checked: full bodies.
<a id="lin-11-llamacpp-cuda-dsv4-hyper-connections-dsv4-hccu--long-tail"></a>
## LIN-11. llama.cpp CUDA DSV4 hyper-connections (`dsv4-hc.cu`) — long tail [#](#lin-11-llamacpp-cuda-dsv4-hyper-connections-dsv4-hccu--long-tail)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/dsv4-hc.cu` L36–L103 (`dsv4_hc_comb_f32`, abridged) + L104 (`_pre`) + L150 (`_post`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The README long-tail name `dsv4-hc` (DeepSeek-V4 hyper-connections) maps to three kernels (comb/pre/post). The Vulkan `dsv4_hc_pre/post/comb.comp` and OpenCL `dsv4_hc.cl` are twins. Recorded because the README lists this name explicitly.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">dsv4_hc_comb_f32</span>(
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> mixes,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> scale,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> base,
        <span class="tok-type">float</span> <span class="tok-op">*</span> dst,
        <span class="tok-type">int64_t</span> n_tokens,
        <span class="tok-type">int64_t</span> sm0,
        <span class="tok-type">int64_t</span> sm1,
        <span class="tok-type">int64_t</span> ss0,
        <span class="tok-type">int64_t</span> sb0,
        <span class="tok-type">int64_t</span> sd0,
        <span class="tok-type">int64_t</span> sd1,
        <span class="tok-type">int64_t</span> sd2,
        <span class="tok-type">float</span> eps,
        <span class="tok-type">int32_t</span> n_iter) {
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> comb_offset <span class="tok-op">=</span> <span class="tok-num">2</span><span class="tok-op">*</span>DSV4_HC;

    <span class="tok-fn">ggml_cuda_pdl_lc</span>();
    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> it <span class="tok-op">=</span> (<span class="tok-type">int64_t</span>) <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> <span class="tok-kw">blockDim</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;

    <span class="tok-kw">if</span> (it <span class="tok-op">>=</span> n_tokens) {
        <span class="tok-kw">return</span>;
    }

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** DSV4 hyper-connections: comb/pre/post; CUDA/Vulkan/OpenCL.

**Annotations:**

- Three kernels: comb/pre/post.- Vulkan/OpenCL twins.- Not checked: full bodies.
<a id="lin-12-llamacpp-inkling2--count-equal--cross-entropy-loss--long-tail"></a>
## LIN-12. llama.cpp `inkling2` + `count-equal` + `cross-entropy-loss` — long tail [#](#lin-12-llamacpp-inkling2--count-equal--cross-entropy-loss--long-tail)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/inkling2.cu`, `count-equal.cu`, `cross-entropy-loss.cu` (+ Vulkan/OpenCL twins; inventory; not excerpted — `not-checked`) · license MIT · languages CUDA/SPIR-V/OpenCL · status verified-source (files exist); bodies not excerpted.

Additional llama.cpp CUDA kernels relevant to linear-attention/training workloads: `inkling2` (Inkling2 model op), `count-equal` (count of equal elements, used in MoE routing), `cross-entropy-loss` (training loss). Recorded as inventory evidence for the long-tail scan.

*No code block — see notes.*

**Family fields:** Long tail: inkling2/count-equal/cross-entropy-loss.

**Annotations:**

- Inventory is the evidence; kernels.md records these files.- Not checked: bodies.
