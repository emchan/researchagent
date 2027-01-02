# Quantized matvec / quantized GEMM [#](#quantized-matvec--quantized-gemm)
Canonical rows: [`kernels.md` § Quantized mat-vec / matmul](docs/kernels.html). FP8/FP4/INT8/INT4 + block scaling + packing + dequant-then-accumulate appear across CUDA, ROCm, SYCL, Metal, WebGPU, Vulkan, OpenCL, Triton, and CPU. Matvec (M=1 or few rows) and matmul (M>1) variants are separate source files in llama.cpp (`mmvq` vs `mmq`); the block formats live in the shared `ggml-quants.h`.

<a id="qmm-1-llamacpp-cuda-quantized-matvec-mul_mat_vec_q--int4int8-block-dequant--fp32-accumulate"></a>
## QMM-1. llama.cpp CUDA quantized matvec (`mul_mat_vec_q`) — INT4/INT8 block dequant + FP32 accumulate [#](#qmm-1-llamacpp-cuda-quantized-matvec-mul_mat_vec_q--int4int8-block-dequant--fp32-accumulate)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/mmvq.cu` L706–L790 (`abridged`) · symbol: `mul_mat_vec_q` · license MIT · language CUDA C++ · backend CUDA (hipified for ROCm at build time) · status verified-source, abridged.

Decode-phase matvec: one row of quantized weights times a batch of activation vectors. Each warp/block reduces over K; quantized blocks are dequantized on the fly using per-block scales (`dm`/`scales`), accumulated in FP32. The MOE sibling `mul_mat_vec_q_moe` (L966) adds expert-id indexing. This is the canonical "quantized matvec" snippet; the matmul (M>1) counterpart is `mmq.cu`/`mmq.cuh` (GEMM-2).

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">mul_mat_vec_q</span>(
        <span class="tok-kw">const</span> <span class="tok-type">void</span> <span class="tok-op">*</span> vx_ptr, <span class="tok-kw">const</span> <span class="tok-type">void</span> <span class="tok-op">*</span> vy_ptr, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span> ids_ptr, <span class="tok-kw">const</span> ggml_cuda_mm_fusion_args_device fusion, <span class="tok-type">float</span> <span class="tok-op">*</span> dst_ptr,
        <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> ncols_x, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> nchannels_y, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_row_x, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_col_y,
        <span class="tok-type">uint32_t</span> stride_col_dst, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> channel_ratio, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_channel_x,
        <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_channel_y, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_channel_dst, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> sample_ratio,
        <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_sample_x, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_sample_y, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> stride_sample_dst,
        <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span> ids_stride) {
    <span class="tok-kw">const</span> <span class="tok-type">void</span>    <span class="tok-op">*</span> GGML_CUDA_RESTRICT vx  <span class="tok-op">=</span> vx_ptr;
    <span class="tok-kw">const</span> <span class="tok-type">void</span>    <span class="tok-op">*</span> GGML_CUDA_RESTRICT vy  <span class="tok-op">=</span> vy_ptr;
    <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span> GGML_CUDA_RESTRICT ids <span class="tok-op">=</span> ids_ptr;
    <span class="tok-type">float</span>         <span class="tok-op">*</span> GGML_CUDA_RESTRICT dst <span class="tok-op">=</span> dst_ptr;

    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> qk  <span class="tok-op">=</span> ggml_cuda_type_traits<span class="tok-op"><</span>type<span class="tok-op">>::</span>qk;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> qi  <span class="tok-op">=</span> ggml_cuda_type_traits<span class="tok-op"><</span>type<span class="tok-op">>::</span>qi;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> vdr <span class="tok-op">=</span> <span class="tok-fn">get_vdr_mmvq</span>(type);
    <span class="tok-kw">constexpr</span> mmvq_parameter_table_id table_id <span class="tok-op">=</span> <span class="tok-fn">get_device_table_id</span>();
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> nwarps <span class="tok-op">=</span> <span class="tok-fn">calc_nwarps</span>(type, ncols_dst, table_id, small_k, halve_iters);
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> rows_per_cuda_block <span class="tok-op">=</span> <span class="tok-fn">calc_rows_per_block</span>(type, ncols_dst, table_id, small_k, nwarps);
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> warp_size <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_get_physical_warp_size</span>();

    <span class="tok-kw">constexpr</span> vec_dot_q_cuda_t vec_dot_q_cuda <span class="tok-op">=</span> <span class="tok-fn">get_vec_dot_q_cuda</span>(type);

    <span class="tok-kw">const</span>     <span class="tok-type">int</span> tid <span class="tok-op">=</span> warp_size<span class="tok-op">*</span><span class="tok-kw">threadIdx</span>.y <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">const</span>     <span class="tok-type">int</span> row0 <span class="tok-op">=</span> rows_per_cuda_block<span class="tok-op">*</span><span class="tok-kw">blockIdx</span>.x;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M: 1 (matvec); N/K: runtime; A: quantized weights (Q4_0..Q8_0, K-quants, IQ-quants); B: FP32 activations; accumulation: FP32; tiling: warp/block reduction over K; boundary: K-tail guards.

**Annotations:**

- Per-block scale fields (`dm`, `scales`) are read from the quantized block layout defined in `ggml-quants.h` (shared across backends).- Accumulation is FP32; dequantization is fused into the reduction loop (no materialized FP16 weight copy).- Not checked: exact warp reduction width per arch (template parameters).
<a id="qmm-2-llamacpp-sycl-quantized-matvec-mmvqcpp--dpasdpct-path"></a>
## QMM-2. llama.cpp SYCL quantized matvec (`mmvq.cpp`) — DPAS/dpct path [#](#qmm-2-llamacpp-sycl-quantized-matvec-mmvqcpp--dpasdpct-path)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/mmvq.cpp` L1–L60 (header + includes; `abridged`) · symbol: file-level (kernel bodies in `mmvq.cpp`/`mmq.cpp`) · license MIT · language SYCL (dpct) · backend SYCL · status verified-source; body excerpted under GEMM-8 (vec-dot helpers).

The SYCL matvec mirrors the CUDA one through dpct-annotated source; the saturating byte arithmetic (`dpct::sub_sat`) maps to Intel DPAS / AMD V_DOT. Recorded here so the SYCL quantized-matvec row is source-backed rather than assumed from the CUDA file.

<pre><code><span class="tok-pre">#include</span> <span class="tok-str">"mmvq.hpp"</span>

<span class="tok-pre">#include</span> <span class="tok-str">"ggml.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"common.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"element_wise.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"quants.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"vecdotq.hpp"</span>

<span class="tok-pre">#ifdef</span> GGML_SYCL_MMVQ_HAS_XMX
<span class="tok-pre">#    include</span> <span class="tok-str">"esimd.hpp"</span>
<span class="tok-pre">#endif</span> <span class="tok-com">// GGML_SYCL_MMVQ_HAS_XMX</span>

<span class="tok-com">// vec_dot_q_sycl_t adapters for the IQ vec_dots that take their codebook tables as extra</span>
<span class="tok-com">// arguments: bind the constant tables here (as vec_dot_iq2_s_q8_1 / vec_dot_iq1_m_q8_1 already do</span>
<span class="tok-com">// internally) so they can be used as template arguments of mul_mat_vec_q_moe.</span>
<span class="tok-kw">static</span> __dpct_inline__ <span class="tok-type">float</span> <span class="tok-fn">vec_dot_iq2_xxs_q8_1_moe</span>(<span class="tok-kw">const</span> <span class="tok-type">void</span> <span class="tok-op">*</span> __restrict__ vbq,
                                                      <span class="tok-kw">const</span> block_q8_1 <span class="tok-op">*</span> __restrict__ bq8_1,
                                                      <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">&</span> iqs) {
    <span class="tok-kw">return</span> <span class="tok-fn">vec_dot_iq2_xxs_q8_1</span>(vbq, bq8_1, iqs, iq2xxs_grid, ksigns_iq2xs, kmask_iq2xs);
}

<span class="tok-kw">static</span> __dpct_inline__ <span class="tok-type">float</span> <span class="tok-fn">vec_dot_iq2_xs_q8_1_moe</span>(<span class="tok-kw">const</span> <span class="tok-type">void</span> <span class="tok-op">*</span> __restrict__ vbq,
                                                     <span class="tok-kw">const</span> block_q8_1 <span class="tok-op">*</span> __restrict__ bq8_1,
                                                     <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">&</span> iqs) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As GEMM-8/QMM-1; DPAS accumulation path on Intel.

**Annotations:**

- Same block layouts as CUDA (`ggml-quants.h` shared) — quantization semantics match across backends.- Not checked: workgroup mapping (host-side).
<a id="qmm-3-llamacpp-metal-quantized-matvec--matmul-mul_mvmetal-mul_mv_mmametal"></a>
## QMM-3. llama.cpp Metal quantized matvec / matmul (`mul_mv.metal`, `mul_mv_mma.metal`) [#](#qmm-3-llamacpp-metal-quantized-matvec--matmul-mul_mvmetal-mul_mv_mmametal)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-metal/kernels/mul_mv.metal` L218–L305 + `mul_mv_mma.metal` L26–L100 (`abridged`) · symbols: templated `mul_mv` kernels · license MIT · language Metal · backend Metal (Apple) · status verified-source, abridged.

Apple Silicon quantized matvec: `mul_mv.metal` holds the CUDA-core-style path (templates over `block_q_type`, NR0 rows per threadgroup); `mul_mv_mma.metal` holds the matrix-core (simdgroup matrix) path. The template instantiation macros at the top of `quantized.metal` (`instantiate_simple`, `instantiate_qmm`) generate per-type/per-bit variants — the same instantiation pattern as the WebGPU `.tmpl` system.

<pre><code><span class="tok-kw">template</span><span class="tok-op"><</span><span class="tok-kw">typename</span> block_q_type, <span class="tok-type">short</span> NR0, <span class="tok-kw">typename</span> args_t<span class="tok-op">></span>
<span class="tok-type">void</span> <span class="tok-fn">mul_vec_q_n_f32_impl</span>(
        args_t args,
        device <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> src0,
        device <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> src1,
        device       <span class="tok-type">char</span> <span class="tok-op">*</span> dst,
        threadgroup  <span class="tok-type">char</span> <span class="tok-op">*</span> shmem,
        <span class="tok-type">uint3</span>  tgpig,
        ushort tiisg,
        ushort sgitg) {
    <span class="tok-kw">const</span> <span class="tok-type">short</span> NSG <span class="tok-op">=</span> FC_mul_mv_nsg;

    <span class="tok-kw">constexpr</span> <span class="tok-type">short</span> NW <span class="tok-op">=</span> N_SIMDWIDTH;
    <span class="tok-kw">constexpr</span> <span class="tok-type">short</span> NQ <span class="tok-op">=</span> <span class="tok-num">16</span>;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> nb <span class="tok-op">=</span> args.ne00<span class="tok-op">/</span>QK4_0;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> r0 <span class="tok-op">=</span> (tgpig.x<span class="tok-op">*</span>NSG <span class="tok-op">+</span> sgitg)<span class="tok-op">*</span>NR0;
  <span class="tok-com">//const int r0 =  tgpig.x*NR0;</span>
    <span class="tok-kw">const</span> <span class="tok-type">int</span> r1 <span class="tok-op">=</span>  tgpig.y;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> im <span class="tok-op">=</span>  tgpig.z;

    <span class="tok-kw">const</span> uint i12 <span class="tok-op">=</span> im<span class="tok-op">%</span>FC_mul_mv_ne12;
    <span class="tok-kw">const</span> uint i13 <span class="tok-op">=</span> im<span class="tok-op">/</span>FC_mul_mv_ne12;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M: 1; A: quantized; accumulation: FP32/FP16; tiling: NR0 rows/threadgroup; boundary: bounds checks.

**Annotations:**

- `template<typename block_q_type, short NR0, typename args_t>` — NR0 rows per threadgroup is the matvec tiling knob.- MMA variant uses simdgroup matrix ops where the Apple GPU exposes them.- Not checked: full instantiation list (macro-generated).
<a id="qmm-4-llamacpp-webgpu-quantized-matvec-mul_mat_vecwgsl"></a>
## QMM-4. llama.cpp WebGPU quantized matvec (`mul_mat_vec.wgsl`) [#](#qmm-4-llamacpp-webgpu-quantized-matvec-mul_mat_vecwgsl)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/mul_mat_vec.wgsl` L63–L130 (`abridged`) · symbols: `partial_index`, `main` · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

The WebGPU matvec uses the same block-quantized layouts; `partial_index` maps workgroup items to (row, k-slice) pairs. The `mul_mat_vec_q_acc.tmpl` template adds the accumulation variant. kernels.md records `mul_mat_vec.wgsl` under the WebGPU quantized row.

<pre><code><span class="tok-kw">fn</span> <span class="tok-fn">partial_index</span>(row<span class="tok-op">:</span> <span class="tok-type">u32</span>, thread<span class="tok-op">:</span> <span class="tok-type">u32</span>) <span class="tok-op">-></span> <span class="tok-type">u32</span> {
    <span class="tok-kw">return</span> row <span class="tok-op">*</span> WG_SIZE <span class="tok-op">+</span> thread;
}

<span class="tok-pre">@compute</span> <span class="tok-pre">@workgroup_size</span>(WG_SIZE)
<span class="tok-kw">fn</span> <span class="tok-fn">main</span>(
    <span class="tok-pre">@builtin</span>(local_invocation_id) local_id<span class="tok-op">:</span> <span class="tok-type">vec3</span><span class="tok-op"><</span><span class="tok-type">u32</span><span class="tok-op">></span>,
    <span class="tok-pre">@builtin</span>(workgroup_id) wg_id<span class="tok-op">:</span> <span class="tok-type">vec3</span><span class="tok-op"><</span><span class="tok-type">u32</span><span class="tok-op">></span>,
    <span class="tok-pre">@builtin</span>(num_workgroups) num_wg<span class="tok-op">:</span> <span class="tok-type">vec3</span><span class="tok-op"><</span><span class="tok-type">u32</span><span class="tok-op">></span>
<span class="tok-pre">#ifdef</span> USE_SUBGROUP_REDUCTION
  , <span class="tok-pre">@builtin</span>(subgroup_id) subgroup_id<span class="tok-op">:</span> <span class="tok-type">u32</span>,
    <span class="tok-pre">@builtin</span>(subgroup_invocation_id) subgroup_invocation_id<span class="tok-op">:</span> <span class="tok-type">u32</span>,
    <span class="tok-pre">@builtin</span>(num_subgroups) num_subgroups<span class="tok-op">:</span> <span class="tok-type">u32</span>,
    <span class="tok-pre">@builtin</span>(subgroup_size) subgroup_size<span class="tok-op">:</span> <span class="tok-type">u32</span>
<span class="tok-pre">#endif</span>
) {
    <span class="tok-kw">let</span> thread_id <span class="tok-op">=</span> local_id.x;

    <span class="tok-kw">let</span> total_batches <span class="tok-op">=</span> params.bs02 <span class="tok-op">*</span> params.broadcast2 <span class="tok-op">*</span> params.bs03 <span class="tok-op">*</span> params.broadcast3;
    <span class="tok-kw">let</span> wg_linear <span class="tok-op">=</span> wg_id.y <span class="tok-op">*</span> num_wg.x <span class="tok-op">+</span> wg_id.x;
    <span class="tok-kw">let</span> output_groups <span class="tok-op">=</span> (params.m <span class="tok-op">+</span> OUTPUTS_PER_WG <span class="tok-op">-</span> <span class="tok-num">1u</span>) <span class="tok-op">/</span> OUTPUTS_PER_WG;
    <span class="tok-kw">let</span> batch_idx <span class="tok-op">=</span> wg_linear <span class="tok-op">/</span> output_groups;
    <span class="tok-kw">if</span> (batch_idx <span class="tok-op">>=</span> total_batches) {
        <span class="tok-kw">return</span>;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M: 1; A: quantized; accumulation: f32; tiling: workgroup items over K; boundary: bounds checks.

**Annotations:**

- `partial_index(row, thread)` is the index mapping; accumulation template handles K-splitting.- Not checked: full template matrix (`.tmpl` files).
<a id="qmm-5-llamacpp-vulkan-quantized-matvec-mul_mat_vec_q4_kcomp--q4_k-superblock-unpack"></a>
## QMM-5. llama.cpp Vulkan quantized matvec (`mul_mat_vec_q4_k.comp` + Q4_K superblock unpack) [#](#qmm-5-llamacpp-vulkan-quantized-matvec-mul_mat_vec_q4_kcomp--q4_k-superblock-unpack)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/mul_mat_vec_q4_k.comp` L122–L134 (`abridged`) · symbol: `void main()` / `calc_superblock` · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged (see GEMM-13 for the superblock unpack).

Vulkan matvec for Q4_K: the `.comp` file is a thin wrapper; the math is in `mul_mat_vec_base.glsl` / `dequant_funcs.glsl` includes (present in tree, not excerpted — `not-checked`). The Q4_K superblock scale unpacking is shown in GEMM-13.

<pre><code><span class="tok-type">void</span> <span class="tok-fn">main</span>() {
    <span class="tok-kw">const</span> uint first_row <span class="tok-op">=</span> NUM_ROWS <span class="tok-op">*</span> (gl_WorkGroupID.x <span class="tok-op">+</span> gl_NumWorkGroups.x <span class="tok-op">*</span> gl_WorkGroupID.z);

    <span class="tok-com">// do NUM_ROWS at a time, unless there aren't enough remaining rows</span>
    <span class="tok-kw">if</span> (first_row <span class="tok-op">+</span> NUM_ROWS <span class="tok-op"><=</span> p.stride_d) {
        <span class="tok-fn">compute_outputs</span>(first_row, NUM_ROWS);
    } <span class="tok-kw">else</span> {
        <span class="tok-kw">if</span> (first_row <span class="tok-op">>=</span> p.stride_d) {
            <span class="tok-kw">return</span>;
        }
        <span class="tok-fn">compute_outputs</span>(first_row, p.stride_d <span class="tok-op">-</span> first_row);
    }
}</code></pre>
<p>**Family fields:** As QMM-1; SPIR-V integer unpack for scales.

**Annotations:**

- Per-quant-type `.comp` files (`mul_mat_vec_q2_k.comp` … `mul_mat_vec_tq2_0.comp`) share the base include.- Not checked: base include contents.
<a id="qmm-6-llamacpp-opencl-quantized-gemmmatvec-dp4a-family"></a>
## QMM-6. llama.cpp OpenCL quantized GEMM/matvec (DP4A family) [#](#qmm-6-llamacpp-opencl-quantized-gemmmatvec-dp4a-family)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-opencl/kernels/gemm_coopk_q4_k_q8_1_dp4a.cl` L106–L160 (`abridged`) · symbol: `kernel_gemm_coopk_q4_k_q8_1_dp4a` · license MIT · language OpenCL C · backend OpenCL · status verified-source, abridged (see GEMM-14).

The OpenCL family names the accumulation path in the filename suffix: `_q8_1` (dequant to q8_1 then integer dot), `_dp4a` (integer DP4A instruction), `_f32` (FP32 FMA), `_coopmat` (cooperative matrix). This naming is source-present (filename + kernel symbol), not inferred.

<pre><code>kernel <span class="tok-type">void</span> <span class="tok-fn">kernel_gemm_coopk_q4_k_q8_1_dp4a</span>(
<span class="tok-pre">#ifdef</span> COOPK_Q_BIN
    global <span class="tok-kw">const</span> uint   <span class="tok-op">*</span> src0_q,     <span class="tok-com">// eight consecutive K nibbles per uint, [k/8][m]</span>
<span class="tok-pre">#else</span>
    global <span class="tok-kw">const</span> ushort <span class="tok-op">*</span> src0_q,     <span class="tok-com">// four consecutive K nibbles per ushort, [k/4][m]</span>
<span class="tok-pre">#endif</span>
    global <span class="tok-kw">const</span> uchar  <span class="tok-op">*</span> src0_s,     <span class="tok-com">// packed 6-bit scales/mins, [k/256][12][m]</span>
    global <span class="tok-kw">const</span> <span class="tok-type">half</span>   <span class="tok-op">*</span> src0_d,     <span class="tok-com">// super-block scales, [k/256][m]</span>
    global <span class="tok-kw">const</span> <span class="tok-type">half</span>   <span class="tok-op">*</span> src0_dm,    <span class="tok-com">// super-block mins, [k/256][m]</span>
    global <span class="tok-kw">const</span> uint   <span class="tok-op">*</span> src1_qa,    <span class="tok-com">// four signed activation bytes per uint, [n][k/4]</span>
    global <span class="tok-kw">const</span> <span class="tok-type">half</span>   <span class="tok-op">*</span> src1_da,    <span class="tok-com">// activation scales, [n][k/32]</span>
    global <span class="tok-kw">const</span> <span class="tok-type">half</span>   <span class="tok-op">*</span> src1_sa,    <span class="tok-com">// scaled activation sums, [n][k/32]</span>
    global <span class="tok-type">float</span> <span class="tok-op">*</span> dst,
    ulong offsetd,
    <span class="tok-type">int</span> m,
    <span class="tok-type">int</span> n,
    <span class="tok-type">int</span> k,
    <span class="tok-type">int</span> n_no_padding,
    uchar mask_d6,
    uchar mask_d4,
    uchar mask_hi2
) {
    dst <span class="tok-op">=</span> (global <span class="tok-type">float</span> <span class="tok-op">*</span>)((global <span class="tok-type">char</span> <span class="tok-op">*</span>)dst <span class="tok-op">+</span> offsetd);

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** As GEMM-14; DP4A integer accumulation variant.

**Annotations:**

- Filename suffix = accumulation path; verified by kernel symbol names.- Not checked: per-device selection (host-side `ggml-opencl.cpp`).
<a id="qmm-7-mlx-metal-quantized-loadunpack-quantizedh--bits-18-templates"></a>
## QMM-7. MLX Metal quantized load/unpack (`quantized.h` — bits 1..8 templates) [#](#qmm-7-mlx-metal-quantized-loadunpack-quantizedh--bits-18-templates)
**Provenance:** mlx @ `85e9a4ea` · `mlx/backend/metal/kernels/quantized.h` L28–L90 (`abridged`) · symbol: `load_vector<T,U,values_per_thread,bits>` · license MIT · language Metal C++ headers · backend Metal (Apple) · status verified-source, abridged.

MLX supports 1/2/3/4/5/6/8-bit quantization with a template that unpacks packed bits into per-thread vectors and computes the group sum in one pass. The `bits == 2` branch shows the unpack arithmetic (`x[i+1]/4.0f`, `/16`, `/64` — base-4 digit expansion). The `.metal` instantiation files (`quantized.metal`, `fp_quantized.metal`) generate the kernel variants; the actual matvec/qmm kernels are in `steel/gemm/` (not excerpted — `not-checked`).

<pre><code><span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-kw">typename</span> T, <span class="tok-kw">typename</span> U, <span class="tok-type">int</span> values_per_thread, <span class="tok-type">int</span> bits<span class="tok-op">></span>
<span class="tok-kw">inline</span> U <span class="tok-fn">load_vector</span>(<span class="tok-kw">const</span> device T<span class="tok-op">*</span> x, thread U<span class="tok-op">*</span> x_thread) {
  <span class="tok-kw">static_assert</span>(
      bits <span class="tok-op">==</span> <span class="tok-num">1</span> <span class="tok-op">||</span> bits <span class="tok-op">==</span> <span class="tok-num">2</span> <span class="tok-op">||</span> bits <span class="tok-op">==</span> <span class="tok-num">3</span> <span class="tok-op">||</span> bits <span class="tok-op">==</span> <span class="tok-num">4</span> <span class="tok-op">||</span> bits <span class="tok-op">==</span> <span class="tok-num">5</span> <span class="tok-op">||</span>
          bits <span class="tok-op">==</span> <span class="tok-num">6</span> <span class="tok-op">||</span> bits <span class="tok-op">==</span> <span class="tok-num">8</span>,
      <span class="tok-str">"Template undefined for bits not in {1, 2, 3, 4, 5, 6, 8}"</span>);

  U sum <span class="tok-op">=</span> <span class="tok-num">0</span>;

  <span class="tok-kw">if</span> (bits <span class="tok-op">==</span> <span class="tok-num">1</span>) {
    <span class="tok-kw">for</span> (<span class="tok-type">int</span> i <span class="tok-op">=</span> <span class="tok-num">0</span>; i <span class="tok-op"><</span> values_per_thread; i <span class="tok-op">+=</span> <span class="tok-num">8</span>) {
      sum <span class="tok-op">+=</span> x[i] <span class="tok-op">+</span> x[i <span class="tok-op">+</span> <span class="tok-num">1</span>] <span class="tok-op">+</span> x[i <span class="tok-op">+</span> <span class="tok-num">2</span>] <span class="tok-op">+</span> x[i <span class="tok-op">+</span> <span class="tok-num">3</span>] <span class="tok-op">+</span> x[i <span class="tok-op">+</span> <span class="tok-num">4</span>] <span class="tok-op">+</span> x[i <span class="tok-op">+</span> <span class="tok-num">5</span>] <span class="tok-op">+</span>
          x[i <span class="tok-op">+</span> <span class="tok-num">6</span>] <span class="tok-op">+</span> x[i <span class="tok-op">+</span> <span class="tok-num">7</span>];
      x_thread[i] <span class="tok-op">=</span> x[i];
      x_thread[i <span class="tok-op">+</span> <span class="tok-num">1</span>] <span class="tok-op">=</span> x[i <span class="tok-op">+</span> <span class="tok-num">1</span>];
      x_thread[i <span class="tok-op">+</span> <span class="tok-num">2</span>] <span class="tok-op">=</span> x[i <span class="tok-op">+</span> <span class="tok-num">2</span>];
      x_thread[i <span class="tok-op">+</span> <span class="tok-num">3</span>] <span class="tok-op">=</span> x[i <span class="tok-op">+</span> <span class="tok-num">3</span>];
      x_thread[i <span class="tok-op">+</span> <span class="tok-num">4</span>] <span class="tok-op">=</span> x[i <span class="tok-op">+</span> <span class="tok-num">4</span>];
      x_thread[i <span class="tok-op">+</span> <span class="tok-num">5</span>] <span class="tok-op">=</span> x[i <span class="tok-op">+</span> <span class="tok-num">5</span>];
      x_thread[i <span class="tok-op">+</span> <span class="tok-num">6</span>] <span class="tok-op">=</span> x[i <span class="tok-op">+</span> <span class="tok-num">6</span>];
      x_thread[i <span class="tok-op">+</span> <span class="tok-num">7</span>] <span class="tok-op">=</span> x[i <span class="tok-op">+</span> <span class="tok-num">7</span>];
    }
  }

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** A: 1–8-bit packed; group size + bits template parameters; accumulation: U (float) sum; packing: per-thread vectors.

**Annotations:**

- `static_assert(bits == 1 || ... || bits == 8)` documents the supported bit widths in source.- The 2-bit unpack divides by 4/16/64 — base-4 expansion, source-visible.- Not checked: steel GEMM kernel bodies (external template library).
<a id="qmm-8-vllm-triton-fp8-qkv-padded-quantization-qkv_padded_fp8_quantpy"></a>
## QMM-8. vLLM Triton FP8 QKV padded quantization (`qkv_padded_fp8_quant.py`) [#](#qmm-8-vllm-triton-fp8-qkv-padded-quantization-qkv_padded_fp8_quantpy)
**Provenance:** vllm @ `81132543` · `vllm/kernels/triton/qkv_padded_fp8_quant.py` L1–L60 (`abridged`) · symbol: Triton kernel(s) · license Apache-2.0 · language Triton Python · backend Triton (CUDA) · status verified-source, abridged.

A Triton kernel that quantizes QKV projections to FP8 with padding — the "quantize + GEMM input preparation" fusion point between the quantize family and GEMM. Recorded so the Triton quantized-GEMM row is source-backed.

<pre><code><span class="tok-com"># SPDX-License-Identifier: Apache-2.0</span>
<span class="tok-com"># SPDX-FileCopyrightText: Copyright contributors to the vLLM project</span>
<span class="tok-str">"""Stride-aware FP8 quantization with head_dim padding for ViT attention.

Reads directly from non-contiguous QKV views using 3D strides and pads
head_dim to a multiple of 16 for cuDNN compatibility.
"""</span>

<span class="tok-kw">import</span> torch

<span class="tok-kw">from</span> vllm<span class="tok-op">.</span>model_executor<span class="tok-op">.</span>layers<span class="tok-op">.</span>quantization<span class="tok-op">.</span>input_quant_fp8 <span class="tok-kw">import</span> QuantFP8
<span class="tok-kw">from</span> vllm<span class="tok-op">.</span>model_executor<span class="tok-op">.</span>layers<span class="tok-op">.</span>quantization<span class="tok-op">.</span>utils<span class="tok-op">.</span>quant_utils <span class="tok-kw">import</span> <span class="tok-op">(</span>
    get_fp8_min_max<span class="tok-op">,</span>
<span class="tok-op">)</span>
<span class="tok-kw">from</span> vllm<span class="tok-op">.</span>platforms <span class="tok-kw">import</span> current_platform
<span class="tok-kw">from</span> vllm<span class="tok-op">.</span>triton_utils <span class="tok-kw">import</span> HAS_TRITON<span class="tok-op">,</span> tl<span class="tok-op">,</span> triton
<span class="tok-kw">from</span> vllm<span class="tok-op">.</span>utils<span class="tok-op">.</span>math_utils <span class="tok-kw">import</span> round_up

_FP8_MIN<span class="tok-op">,</span> _FP8_MAX <span class="tok-op">=</span> get_fp8_min_max<span class="tok-op">()</span>

<span class="tok-pre">@triton.jit</span>
<span class="tok-kw">def</span> <span class="tok-fn">_quantize_pad_fp8_kernel</span><span class="tok-op">(</span>
    x_ptr<span class="tok-op">,</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** dtype: FP8 (e4m3/e5m2 per config); padding for tensor-core alignment; accumulation: n/a (quantize stage).

**Annotations:**

- Not checked: full kernel body (file is short; excerpt covers the head).
<a id="qmm-9-vllm-rocm-wmma-q4-gemm-rdna3--see-gemm-9"></a>
## QMM-9. vLLM ROCm WMMA Q4 GEMM (RDNA3) — see GEMM-9 [#](#qmm-9-vllm-rocm-wmma-q4-gemm-rdna3--see-gemm-9)
**Provenance:** vllm @ `81132543` · `csrc/rocm/q_gemm_rdna3_wmma.cu` (excerpted as GEMM-9) · status verified-source.

Cross-reference only: the ROCm WMMA quantized GEMM (GEMM-9) doubles as the quantized-GEMM row for ROCm; the MoE variant is MOE-7.

*No code block — see notes.*

**Family fields:** See GEMM-9.

**Annotations:**

- See GEMM-9 and MOE-7.
