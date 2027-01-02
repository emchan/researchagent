# Attention — decode [#](#attention--decode)
Decode attention (single/short query against a KV cache) is source-present as: llama.cpp `fattn-vec.cuh` (ATT-4), vLLM Octave decode (DEC-1), SGLang Triton sparse-MLA decode, WebGPU `flash_attn_vec_split.wgsl` / `flash_attn_vec_blk.wgsl` / `flash_attn_vec_reduce.wgsl`, Vulkan `flash_attn_decode_phase_1/2.comp`, OpenCL `flash_attn_q8_rows.cl`, Metal `fa_vec_*.metal`, and the split-KV combine kernels (`flash_fwd_combine.cu` in flash-attention; `merge_attn_states.cu` in vLLM).

<a id="dec-1-vllm-octave-decode-attention-cdna-mfma"></a>
## DEC-1. vLLM Octave decode attention (CDNA MFMA) [#](#dec-1-vllm-octave-decode-attention-cdna-mfma)
**Provenance:** vllm @ `81132543` · `csrc/attention/octave_decode_mfma_cdna.cu` L115–L200 (`abridged`) · symbols: `decode_mfma` (L115), `reduce_mfma` (L520) · license Apache-2.0 · language CUDA/HIP · backend ROCm/HIP (CDNA) · status verified-source, abridged.

Octave decode: `decode_mfma` computes per-head attention with MFMA; `reduce_mfma` (L520) is the split-K reduction when the KV sequence is split across workgroups. The RDNA3 WMMA twin (`octave_decode_wmma_rdna3.cu`) and the `merge_attn_states.cu` LSE-merge kernel (§PAGED) complete the vLLM decode story.

<code><span class="tok-kw">__global__</span> <span class="tok-kw">__launch_bounds__</span>(<span class="tok-num">64</span> <span class="tok-op">*</span> NW) <span class="tok-type">void</span> <span class="tok-fn">decode_mfma</span>(
    <span class="tok-kw">const</span> QT<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> Q, <span class="tok-kw">const</span> <span class="tok-type">uint8_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> cache,
    <span class="tok-kw">const</span> <span class="tok-type">int</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> block_table, <span class="tok-kw">const</span> <span class="tok-type">int</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> q_to_req,
    <span class="tok-kw">const</span> <span class="tok-type">int</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> q_to_klen, <span class="tok-type">float</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> mid_o,
    <span class="tok-kw">const</span> <span class="tok-type">int</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> k_signs, <span class="tok-type">float</span> sm_scale, <span class="tok-type">int</span> num_q, <span class="tok-type">int</span> num_q_heads,
    <span class="tok-type">int</span> num_kv_heads, <span class="tok-type">int</span> block_size, <span class="tok-type">int</span> max_blocks, <span class="tok-type">int</span> num_reqs,
    <span class="tok-type">int</span> num_phys_blocks, <span class="tok-type">int</span> num_splits, <span class="tok-type">int</span> min_tps, <span class="tok-type">int</span> num_row_tiles,
    <span class="tok-type">int64_t</span> sq0, <span class="tok-type">int64_t</span> sq1, <span class="tok-type">int64_t</span> scb, <span class="tok-type">int64_t</span> sch, <span class="tok-type">int64_t</span> sct,
    <span class="tok-type">int64_t</span> smo, <span class="tok-type">int64_t</span> smh, <span class="tok-type">int64_t</span> sms) {
<span class="tok-pre">  #ifndef</span> OCTAVE_MFMA_STUB
  <span class="tok-kw">using</span> F <span class="tok-op">=</span> Format<span class="tok-op"><</span>VB, KC<span class="tok-op">></span>;
  <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NG <span class="tok-op">=</span> KC <span class="tok-op">?</span> <span class="tok-num">1</span> <span class="tok-op">:</span> <span class="tok-num">4</span>;  <span class="tok-com">// QK accumulators (one per K scale)</span>
  <span class="tok-kw">const</span> <span class="tok-type">int</span> grp <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> kvh <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> tid <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> w <span class="tok-op">=</span> <span class="tok-fn">__builtin_amdgcn_readfirstlane</span>(tid <span class="tok-op">>></span> <span class="tok-num">6</span>), lane <span class="tok-op">=</span> tid <span class="tok-op">&</span> <span class="tok-num">63</span>;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> col <span class="tok-op">=</span> lane <span class="tok-op">&</span> <span class="tok-num">15</span>, gq <span class="tok-op">=</span> lane <span class="tok-op">>></span> <span class="tok-num">4</span>;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> rt <span class="tok-op">=</span> num_row_tiles <span class="tok-op">==</span> <span class="tok-num">2</span> <span class="tok-op">?</span> (w <span class="tok-op">&</span> <span class="tok-num">1</span>) <span class="tok-op">:</span> <span class="tok-num">0</span>;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> splits_per_block <span class="tok-op">=</span> NW <span class="tok-op">/</span> num_row_tiles;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> si <span class="tok-op">=</span>
      <span class="tok-kw">blockIdx</span>.z <span class="tok-op">*</span> splits_per_block <span class="tok-op">+</span> (num_row_tiles <span class="tok-op">==</span> <span class="tok-num">2</span> <span class="tok-op">?</span> w <span class="tok-op">>></span> <span class="tok-num">1</span> <span class="tok-op">:</span> w);
  <span class="tok-kw">const</span> <span class="tok-type">int</span> hpk <span class="tok-op">=</span> num_q_heads <span class="tok-op">/</span> num_kv_heads;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> max_kv <span class="tok-op">=</span> max_blocks <span class="tok-op">*</span> block_size;
  <span class="tok-kw">const</span> <span class="tok-type">float</span> sm_log2 <span class="tok-op">=</span> sm_scale <span class="tok-op">*</span> <span class="tok-num">1.4426950408889634f</span> <span class="tok-op">/</span> LUT_ONE;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** batch/heads/seq: runtime; KV cache: paged/block-table; split-K: decode+reduce; online softmax: per-split then LSE merge.

**Annotations:**

- Split-K decode: `decode_mfma` partials + `reduce_mfma` reduction — source-present split-K reduction.- LSE merge kernel (`merge_attn_states.cu` L18 `merge_attn_states_kernel`) combines split outputs via log-sum-exp.- Not checked: RDNA3 WMMA decode variant.
<a id="dec-2-sglang-triton-sparse-mla-decode-dsv4d-sa"></a>
## DEC-2. SGLang Triton sparse-MLA decode (DSV4/D SA) [#](#dec-2-sglang-triton-sparse-mla-decode-dsv4d-sa)
**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/dsa/triton_sparse_mla_decode.py` (wrapper) + `dsa/triton_sparse_mla_prefill.py` L54–L137 (`@triton.jit`) · license Apache-2.0 · language Triton Python · backend Triton (ROCm/CUDA) · status verified-source (prefill excerpted); decode wrapper `not-checked` for kernel body.

SGLang ships Triton sparse-MLA kernels for DeepSeek-style latent attention: `triton_sparse_mla_decode.py` (decode wrapper, references tile-config helpers), `triton_sparse_mla_prefill.py` (three `@triton.jit` kernels at L54/L137/L208). The DSV4 directory (`kernels/ops/attention/dsv4/triton_sparse_decode/`) holds fused decode variants. This is the Triton-backend MLA evidence; the CUDA CUTLASS MLA is §MLA-1.

<pre><code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit
<span class="tok-kw">def</span> <span class="tok-fn">_sparse_mla_prefill_kernel</span><span class="tok-op">(</span>
    q_ptr<span class="tok-op">,</span>
    kv_ptr<span class="tok-op">,</span>
    idx_ptr<span class="tok-op">,</span>
    len_ptr<span class="tok-op">,</span>
    o_ptr<span class="tok-op">,</span>
    sm_scale<span class="tok-op">,</span>
    topk<span class="tok-op">,</span>
    H<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    BLOCK_H<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    D_QK<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    D_V<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    BLOCK_N<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
    IDX64<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
<span class="tok-op">)</span><span class="tok-op">:</span>
    t <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">)</span>
    <span class="tok-com"># Token offsets in int64: at h=128 the q offset t*H*D_QK passes 2^31 from</span>
    <span class="tok-com"># t=29128 and the output offset from t=32768, wrapping to another token.</span>
    t64 <span class="tok-op">=</span> t<span class="tok-op">.</span>to<span class="tok-op">(</span>tl<span class="tok-op">.</span>int64<span class="tok-op">)</span>
    D_TAIL<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr <span class="tok-op">=</span> D_QK <span class="tok-op">-</span> D_V

    h <span class="tok-op">=</span> tl<span class="tok-op">.</span>arange<span class="tok-op">(</span><span class="tok-num">0</span><span class="tok-op">,</span> BLOCK_H<span class="tok-op">)</span>
    hmask <span class="tok-op">=</span> h <span class="tok-op"><</span> H
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** MLA: compressed KV (latent); sparse selection; Triton `tl.dot`/manual accumulation; split-K buffers (`_get_splitk_bufs`).

**Annotations:**

- Three JIT kernels in the prefill file = multi-stage sparse attention (score → select → attend).- Decode wrapper references `_gfx950_sparse_mla_decode_tile_config` (ROCm gfx950 tile config).- Not checked: decode kernel body, DSV4 fused decode.
<a id="dec-3-llamacpp-webgpu-vecsplitreduce-decode-attention"></a>
## DEC-3. llama.cpp WebGPU vec/split/reduce decode attention [#](#dec-3-llamacpp-webgpu-vecsplitreduce-decode-attention)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/flash_attn_vec_split.wgsl`, `flash_attn_vec_blk.wgsl`, `flash_attn_vec_reduce.wgsl` (inventory; not excerpted — `not-checked`) · license MIT · language WGSL · backend WebGPU · status verified-source (files exist); bodies not excerpted.

The WebGPU backend splits decode attention into vec (per-row), blk (blocked), split (K-split), and reduce (combine) shaders — the file naming encodes the split-K decode strategy. Recorded as inventory evidence; bodies `not-checked` to keep this atlas within size budget.

*No code block — see notes.*

**Family fields:** Split-K decode via split+reduce shader pair; online softmax per split.

**Annotations:**

- File inventory is the evidence; kernels.md records `flash_attn_vec_split.wgsl` under WebGPU decode attention.- Not checked: shader bodies.
<a id="dec-4-llamacpp-vulkan-decode-attention-phase-12"></a>
## DEC-4. llama.cpp Vulkan decode attention (phase 1/2) [#](#dec-4-llamacpp-vulkan-decode-attention-phase-12)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/flash_attn_decode_phase_1.comp` L1–L60 (`abridged`) · symbol: `void main()` · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged.

Vulkan decode attention is a two-phase shader pair (`flash_attn_decode_phase_1.comp`, `flash_attn_decode_phase_2.comp`): phase 1 computes per-workgroup partials (max/sum/acc over a KV slice), phase 2 reduces them. `local_size_x_id` specialization constants select workgroup size. The prefill counterpart (`flash_attn_prefill.comp`, ATT-10) and sparse variant (`flash_attn_sparse_compact.comp`, §SPARSE) complete the set.

<pre><code><span class="tok-pre">#version</span> <span class="tok-num">450</span>

<span class="tok-pre">#extension</span> GL_EXT_control_flow_attributes <span class="tok-op">:</span> enable
<span class="tok-pre">#extension</span> GL_EXT_shader_16bit_storage <span class="tok-op">:</span> require
<span class="tok-pre">#extension</span> GL_EXT_shader_explicit_arithmetic_types_float16 <span class="tok-op">:</span> require
<span class="tok-pre">#extension</span> GL_KHR_memory_scope_semantics <span class="tok-op">:</span> enable
<span class="tok-pre">#extension</span> GL_KHR_shader_subgroup_basic <span class="tok-op">:</span> enable
<span class="tok-pre">#extension</span> GL_KHR_shader_subgroup_arithmetic <span class="tok-op">:</span> enable
<span class="tok-pre">#extension</span> GL_KHR_cooperative_matrix <span class="tok-op">:</span> enable
<span class="tok-pre">#extension</span> GL_EXT_shared_memory_block <span class="tok-op">:</span> enable

<span class="tok-fn">layout</span> (local_size_x_id <span class="tok-op">=</span> <span class="tok-num">0</span>, local_size_y <span class="tok-op">=</span> <span class="tok-num">1</span>, local_size_z <span class="tok-op">=</span> <span class="tok-num">1</span>) in;

<span class="tok-fn">layout</span> (binding <span class="tok-op">=</span> <span class="tok-num">0</span>) readonly buffer Q {float16_t data_q[];};
<span class="tok-fn">layout</span> (binding <span class="tok-op">=</span> <span class="tok-num">1</span>) readonly buffer KV4 {f16vec4 data_kv4[];};
<span class="tok-fn">layout</span> (binding <span class="tok-op">=</span> <span class="tok-num">2</span>) readonly buffer M {float16_t data_m[];};
<span class="tok-fn">layout</span> (binding <span class="tok-op">=</span> <span class="tok-num">3</span>) buffer P {float16_t data_p[];};
<span class="tok-fn">layout</span> (binding <span class="tok-op">=</span> <span class="tok-num">4</span>) buffer MAX {<span class="tok-type">float</span> data_max[];};
<span class="tok-fn">layout</span> (binding <span class="tok-op">=</span> <span class="tok-num">5</span>) readonly buffer BT {<span class="tok-type">float</span> data_bias_table[];};
<span class="tok-fn">layout</span> (binding <span class="tok-op">=</span> <span class="tok-num">6</span>) readonly buffer BI {<span class="tok-type">int</span> data_bias_idx[];};

<span class="tok-fn">layout</span> (push_constant) uniform parameter
{
    uint neq1;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Split-K decode (phase 1/2); online softmax per phase; specialization-constant workgroup.

**Annotations:**

- Two-phase = split-K decode with a reduction phase.- Specialization constants (`local_size_x_id = 0`) for workgroup size.- Not checked: phase 2 body.
<a id="dec-5-llamacpp-opencl-quantized-kv-decode-attention-flash_attn_q8_rowscl"></a>
## DEC-5. llama.cpp OpenCL quantized-KV decode attention (`flash_attn_q8_rows.cl`) [#](#dec-5-llamacpp-opencl-quantized-kv-decode-attention-flash_attn_q8_rowscl)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-opencl/kernels/flash_attn_q8_rows.cl` L5–L55 (`abridged`) · symbol: `kernel_fa_q8_rows_f16` · license MIT · language OpenCL C · backend OpenCL · status verified-source, abridged.

OpenCL decode attention with Q8_0-quantized KV cache (`flash_attn_q8_rows.cl`; the family includes `flash_attn_f32_q4_0.cl`, `flash_attn_f32_q8_0.cl`, `flash_attn_q8_rows.cl`). Quantized KV cache + decode attention is the source-present evidence for the "quantized KV" attention variant.

<pre><code>kernel <span class="tok-type">void</span> <span class="tok-fn">kernel_fa_q8_rows_f16</span>(
        global <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> src, ulong off_src, ulong nb1, ulong nb2,
        global <span class="tok-type">char</span> <span class="tok-op">*</span> dq, global <span class="tok-type">half</span> <span class="tok-op">*</span> dd,
        <span class="tok-type">int</span> ne0, <span class="tok-type">int</span> nrow, <span class="tok-type">int</span> nhead
) {
    <span class="tok-kw">const</span> <span class="tok-type">int</span> nblk <span class="tok-op">=</span> ne0 <span class="tok-op">/</span> <span class="tok-num">32</span>;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> gid  <span class="tok-op">=</span> <span class="tok-fn">get_global_id</span>(<span class="tok-num">0</span>);
    <span class="tok-kw">if</span> (gid <span class="tok-op">>=</span> nblk<span class="tok-op">*</span>nrow<span class="tok-op">*</span>nhead) {
        <span class="tok-kw">return</span>;
    }
    <span class="tok-kw">const</span> <span class="tok-type">int</span> b <span class="tok-op">=</span> gid <span class="tok-op">%</span> nblk;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> r <span class="tok-op">=</span> (gid <span class="tok-op">/</span> nblk) <span class="tok-op">%</span> nrow;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> h <span class="tok-op">=</span> gid <span class="tok-op">/</span> (nblk<span class="tok-op">*</span>nrow);

    global <span class="tok-kw">const</span> <span class="tok-type">half</span> <span class="tok-op">*</span> p <span class="tok-op">=</span> (global <span class="tok-kw">const</span> <span class="tok-type">half</span> <span class="tok-op">*</span>)(src <span class="tok-op">+</span> off_src <span class="tok-op">+</span> (ulong)h<span class="tok-op">*</span>nb2 <span class="tok-op">+</span> (ulong)r<span class="tok-op">*</span>nb1) <span class="tok-op">+</span> b<span class="tok-op">*</span><span class="tok-num">32</span>;
    <span class="tok-type">float</span> v[<span class="tok-num">32</span>];
    <span class="tok-type">float</span> amax <span class="tok-op">=</span> <span class="tok-num">0.0f</span>;
<span class="tok-pre">    #pragma</span> unroll
    <span class="tok-kw">for</span> (<span class="tok-type">int</span> i <span class="tok-op">=</span> <span class="tok-num">0</span>; i <span class="tok-op"><</span> <span class="tok-num">8</span>; <span class="tok-op">++</span>i) {
        <span class="tok-kw">const</span> <span class="tok-type">float4</span> x <span class="tok-op">=</span> <span class="tok-fn">convert_float4</span>(<span class="tok-fn">vload4</span>(i, p));
        v[i<span class="tok-op">*</span><span class="tok-num">4</span><span class="tok-op">+</span><span class="tok-num">0</span>] <span class="tok-op">=</span> x.s0;
        v[i<span class="tok-op">*</span><span class="tok-num">4</span><span class="tok-op">+</span><span class="tok-num">1</span>] <span class="tok-op">=</span> x.s1;
        v[i<span class="tok-op">*</span><span class="tok-num">4</span><span class="tok-op">+</span><span class="tok-num">2</span>] <span class="tok-op">=</span> x.s2;
        v[i<span class="tok-op">*</span><span class="tok-num">4</span><span class="tok-op">+</span><span class="tok-num">3</span>] <span class="tok-op">=</span> x.s3;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** KV cache: Q8_0 quantized; decode; online softmax; dequant fused into attention.

**Annotations:**

- Q8_0 KV cache dequantized inside the attention kernel.- Not checked: f32_q4_0 variant.
<a id="dec-6-llamacpp-metal-decode-attention-fa_vec_f16metal"></a>
## DEC-6. llama.cpp Metal decode attention (`fa_vec_f16.metal`) [#](#dec-6-llamacpp-metal-decode-attention-fa_vec_f16metal)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-metal/kernels/fa_vec_f16.metal` L1–L50 (header; `abridged`) · license MIT · language Metal · backend Metal (Apple) · status verified-source; body not excerpted (file is an instantiation/header wrapper like `fa_f16.metal`).

The Metal backend has a full `fa_vec_*` family (`fa_vec_f16/f32/q4_0/q4_1/q5_0/q5_1/q8_0.metal`) mirroring the CUDA/SYCL vec decode path, including quantized-KV decode variants. Recorded as inventory evidence; the `fa_common.metal`/`fa_vec_common.metal` headers hold the shared templates.

*No code block — see notes.*

**Family fields:** As DEC-5 for Metal; quantized-KV decode variants per weight type.

**Annotations:**

- File inventory (`fa_vec_*.metal`, 8 files) is the evidence for Metal decode + quantized KV.- Not checked: template bodies.
