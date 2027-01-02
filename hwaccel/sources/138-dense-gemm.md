# Dense GEMM [#](#dense-gemm)
Canonical family table: [`kernels.md` § Dense GEMM](docs/kernels.html). The GEMM snippets below span CUDA (tcgen05 UMMA via DeepGEMM, CUDA-core quantized GEMM via llama.cpp, CUTLASS Blackwell host dispatch, Triton `tl.dot`), ROCm/HIP (vLLM WMMA RDNA3, PyTorch CK), SYCL (sycl-tla BMG, llama.cpp DPAS), Metal (llama.cpp, MLX), WebGPU, Vulkan, OpenCL, CPU/AMX, TPU (Pallas), and the vendor-delegating backends (DirectML, OpenVINO/oneDNN, Ascend/ACLNN, cuda-tile). Per README step 13, GEMM fields recorded per snippet: M/N/K + leading dims + transpose + A/B/C + epilogue + tensor-core/MFMA/DPAS/`tl.dot` + accumulation + tile + boundary.

<a id="gemm-1-deepgemm-sm100-fp8fp4-gemm-kernel-entry--compile-time-config-tcgen05-umma--tma"></a>
## GEMM-1. DeepGEMM sm100 FP8/FP4 GEMM kernel entry + compile-time config (tcgen05 UMMA + TMA) [#](#gemm-1-deepgemm-sm100-fp8fp4-gemm-kernel-entry--compile-time-config-tcgen05-umma--tma)
**Provenance:** deep-gemm @ `09e7d8e7` · `deep_gemm/include/deep_gemm/impls/sm100_fp8_fp4_gemm_1d1d.cuh` L38–L130 (`abridged`) · symbol: `sm100_fp8_fp4_gemm_1d1d_impl` · license MIT · language CUDA C++ (CUTLASS/CuTe) · backend CUDA (sm100/Blackwell) · status verified-source, abridged · claim supported: FP8×FP4 block-scaled GEMM exists in source.

This is the entry point of DeepGEMM's Blackwell (sm100) GEMM kernel, written against CUTLASS/CuTe primitives. The excerpt is the kernel signature plus the compile-time configuration block that fixes the tcgen05 (fifth-generation tensor core) MMA geometry: UMMA_M/UMMA_N/UMMA_K, shared-memory pack factors, scale-factor (SF) granularity, TMEM column layout, and epilogue staging. The signature takes TMA descriptors (`cute::TmaDescriptor tensor_map_a/b/sfa/sfb/cd`) as `__grid_constant__` parameters — global→shared memory is moved by the TMA engine, and the MMA accumulates in tensor memory (TMEM). The `1d1d` in the filename refers to the 1-D scale-factor layout for block-scaled operands. The mainloop body (scheduler index computation, TMA load pipeline, MMA issue) lives later in the same file (L231+; `not-checked` here).

<pre><code>CUTLASS_GLOBAL <span class="tok-type">void</span> <span class="tok-kw">__launch_bounds__</span>(kNumNonEpilogueThreads <span class="tok-op">+</span> kNumEpilogueThreads, <span class="tok-num">1</span>)
<span class="tok-fn">sm100_fp8_fp4_gemm_1d1d_impl</span>(<span class="tok-type">int</span><span class="tok-op">*</span> grouped_layout,
                             <span class="tok-type">uint32_t</span> shape_m, <span class="tok-type">uint32_t</span> shape_n, <span class="tok-type">uint32_t</span> shape_k,
                             <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> EpilogueOperatorArgs epilogue_args,
                             <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> cute<span class="tok-op">::</span>TmaDescriptor tensor_map_a,
                             <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> cute<span class="tok-op">::</span>TmaDescriptor tensor_map_b,
                             <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> cute<span class="tok-op">::</span>TmaDescriptor tensor_map_sfa,
                             <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> cute<span class="tok-op">::</span>TmaDescriptor tensor_map_sfb,
                             <span class="tok-kw">const</span> <span class="tok-kw">__grid_constant__</span> cute<span class="tok-op">::</span>TmaDescriptor tensor_map_cd) {
<span class="tok-pre">#if</span> (<span class="tok-fn">defined</span>(__CUDA_ARCH__) <span class="tok-kw">and</span> (__CUDA_ARCH__ <span class="tok-op">>=</span> <span class="tok-num">1000</span>)) <span class="tok-kw">or</span> <span class="tok-fn">defined</span>(__CLION_IDE__)
    <span class="tok-kw">using</span> Barrier <span class="tok-op">=</span> cutlass<span class="tok-op">::</span>arch<span class="tok-op">::</span>ClusterTransactionBarrier;
    <span class="tok-kw">using</span> Allocator <span class="tok-op">=</span> cute<span class="tok-op">::</span>conditional_t<span class="tok-op"><</span>kNumMulticast <span class="tok-op">==</span> <span class="tok-num">1</span>, cute<span class="tok-op">::</span>TMEM<span class="tok-op">::</span>Allocator1Sm, cute<span class="tok-op">::</span>TMEM<span class="tok-op">::</span>Allocator2Sm<span class="tok-op">></span>;

    <span class="tok-com">// NOTES: an FP4xFP4 pair uses the dedicated MXF4 MMA (packed 4-bit operands, K-major only, UMMA_K=64);</span>
    <span class="tok-com">//        all other combinations use the MXF8F6F4 MMA (unpacked operands, UMMA_K=32)</span>
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> kIsMXF4 <span class="tok-op">=</span> cute<span class="tok-op">::</span>is_same_v<span class="tok-op"><</span>a_dtype_t, cutlass<span class="tok-op">::</span>float_e2m1_t<span class="tok-op">></span> <span class="tok-kw">and</span>
                             cute<span class="tok-op">::</span>is_same_v<span class="tok-op"><</span>b_dtype_t, cutlass<span class="tok-op">::</span>float_e2m1_t<span class="tok-op">></span>;

    <span class="tok-com">// C/D type: BF16 and FP32 are supported, with or without accumulation; FP8 C/D requires the</span>
    <span class="tok-com">// dynamically-scaled epilogue with per-32 UE8M0 SFD output, without accumulation</span>
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> kIsFP8Output <span class="tok-op">=</span> epilogue_operator_t<span class="tok-op">::</span>kIsFP8Output;
    <span class="tok-fn">DG_STATIC_ASSERT</span>(kIsFP8Output <span class="tok-op">?</span> (cute<span class="tok-op">::</span>is_same_v<span class="tok-op"><</span>cd_dtype_t, cutlass<span class="tok-op">::</span>float_e4m3_t<span class="tok-op">></span> <span class="tok-kw">and</span>
                                     (kGemmType <span class="tok-op">==</span> GemmType<span class="tok-op">::</span>Batched <span class="tok-kw">or</span> <span class="tok-fn">is_k_grouped_contiguous</span>(kGemmType)) <span class="tok-kw">and</span>
                                     <span class="tok-kw">not</span> kWithAccumulation) <span class="tok-op">:</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime (shape_m/n/k args); leading dims: TMA descriptors built host-side; transpose: template `kMajorA/kMajorB` (MXF4 forces K-major); A/B/C: FP8/FP4 in, BF16/FP32/FP8 out; epilogue: block-scale application + store (variant with SwiGLU exists — see FUSE-4); tensor cores: tcgen05 UMMA; accumulation: FP32 in TMEM; tiling: BLOCK_M/N/K per config block; boundary: DG_STATIC_ASSERT contract.

**Annotations:**

- File L38 (excerpt L1): `CUTLASS_GLOBAL void __launch_bounds__(kNumNonEpilogueThreads + kNumEpilogueThreads, 1)` — warp-specialized launch: producer warps (TMA load + MMA issue) and epilogue threads; `__launch_bounds__(..., 1)` pins one CTA per SM.- File L51–L54: the in-source note that an FP4×FP4 pair uses the dedicated MXF4 MMA (packed 4-bit operands, K-major only, UMMA_K=64) while other combinations use MXF8F6F4 (unpacked, UMMA_K=32) — this is the source-present evidence for FP4 support, not a name-based inference.- File L65–L82: MMA config — `LAYOUT_AD_M = 128`, `UMMA_M = 128 * kNumMulticast`, `UMMA_K = kIsMXF4 ? 64 : 32`, static asserts on BLOCK_K divisibility and multicast (1 or 2). These constants are the tiling contract.- File L88–L101: SF config — scale-factor block sizes aligned to 128, granularity 32 or 128, K-grouped (MoE) requires matching granularity; this is where grouped/MoE GEMM constraints enter.- File L117–L129: TMEM column accounting — accumulator columns + SF columns overlapped into the 512-column TMEM space; the static asserts document the boundary conditions.- Boundary: static asserts are the boundary documentation; runtime tile validity is handled by the scheduler in the un-excerpted mainloop (file L231+, `not-checked`).
<a id="gemm-2-llamacpp-cuda-quantized-gemm-mul_mat_q-with-fused-gateupglu-dispatch"></a>
## GEMM-2. llama.cpp CUDA quantized GEMM (`mul_mat_q`) with fused gate/up/GLU dispatch [#](#gemm-2-llamacpp-cuda-quantized-gemm-mul_mat_q-with-fused-gateupglu-dispatch)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/mmq.cuh` L1024–L1095 (`abridged`) · symbol: `mul_mat_q` · license MIT · language CUDA C++ · backend CUDA (also compiled for HIP at build time via `ggml-hip/CMakeLists.txt` hipify) · status verified-source, abridged.

llama.cpp's workhorse quantized GEMM: one kernel computes `dst = op(A_quant @ B)` for many quantization types (Q4_0…Q8_0, K-quants, IQ-quants, NVFP4, F8_E4M3) selected by host-side template instantiation (`mmq.cuh` + `mmq-config-*.cuh` per architecture). The excerpt shows the kernel signature and the fusion-availability guard: when the graph dispatcher (`fusion.cu`) decides that a gate/up/GLU triple can be fused, the kernel takes `x_gate`, `glu_op`, `glu_limit`, and per-tile expert specs (`tile_spec`, `ids_dst`) so that MoE indexed GEMM (`MUL_MAT_ID`) and gated activation happen inside one launch. `TURING_MMA_AVAILABLE` selects the tensor-core (mma.sync) path on Turing+; otherwise CUDA-core DP4A/vector paths in `mmq-vec-dot.cuh` are used.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">mul_mat_q</span>(
        <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> x, <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> x_gate, <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> y, <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> ids_dst,
        <span class="tok-kw">const</span> ggml_cuda_mm_id_tile_spec <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> tile_spec, <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> dst, <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> tmp_fixup,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> y_scale, <span class="tok-kw">const</span> ggml_glu_op glu_op, <span class="tok-kw">const</span> <span class="tok-type">float</span> glu_limit,
        <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> x_scale, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> gate_scale,
        <span class="tok-kw">const</span> <span class="tok-type">uint3</span> blocks_per_ne00, <span class="tok-kw">const</span> <span class="tok-type">int</span> nrows_x, <span class="tok-kw">const</span> <span class="tok-type">int</span> ncols_dst, <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_row_x, <span class="tok-kw">const</span> <span class="tok-type">int</span> ncols_y, <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_col_dst,
        <span class="tok-kw">const</span> <span class="tok-type">uint3</span> channel_ratio, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> nchannels_y, <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_channel_x, <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_channel_y, <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_channel_dst,
        <span class="tok-kw">const</span> <span class="tok-type">uint3</span> sample_ratio, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> nsamples_y, <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_sample_x, <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_sample_y, <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_sample_dst,
        <span class="tok-kw">const</span> <span class="tok-type">uint3</span> ntj) {

<span class="tok-pre">#ifdef</span> TURING_MMA_AVAILABLE
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> fusion_available <span class="tok-op">=</span> <span class="tok-kw">true</span>;
<span class="tok-pre">#else</span>
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> fusion_available <span class="tok-op">=</span> <span class="tok-kw">false</span>;
<span class="tok-pre">#endif</span> <span class="tok-com">// TURING_MMA_AVAILABLE</span>
<span class="tok-pre">#ifdef</span> BLACKWELL_MMA_AVAILABLE
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> native_fp4_available <span class="tok-op">=</span> <span class="tok-kw">true</span>;
<span class="tok-pre">#else</span>
    <span class="tok-kw">constexpr</span> <span class="tok-kw">bool</span> native_fp4_available <span class="tok-op">=</span> <span class="tok-kw">false</span>;
<span class="tok-pre">#endif</span> <span class="tok-com">// BLACKWELL_MMA_AVAILABLE</span>

    <span class="tok-com">// Skip unused template specializations for faster compilation (the host only uses 4-bit src1 with native FP4):</span>
    <span class="tok-kw">if</span> (<span class="tok-fn">ggml_cuda_mmq_get_config</span>(type, J, fallback, prec_src1).type <span class="tok-op">==</span> GGML_TYPE_COUNT <span class="tok-op">||</span>
            (has_fusion <span class="tok-op">&&</span> (<span class="tok-op">!</span>fusion_available <span class="tok-op">||</span> (prec_src1 <span class="tok-op">==</span> GGML_PREC_Q4 <span class="tok-op">&&</span> <span class="tok-op">!</span>native_fp4_available)))) {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime; leading dims: `stride_row_x`, `stride_col_dst`, `stride_*_y`; transpose: none (A row-major quantized, B column-tiled); A/B/C: quantized→FP32 acc→FP32/BF16 out; epilogue: optional GLU + scale; tensor cores: mma.sync on Turing+ (`TURING_MMA_AVAILABLE`), DP4A/vector otherwise; accumulation: FP32; tiling: J-tile per warp-group; boundary: col clamp + `ntj`.

**Annotations:**

- Signature (L1024–L1033): `x`/`x_gate` are quantized activations or weights (char*, block-quantized), `y`/`ids_dst` drive MoE row selection, `tile_spec` describes per-expert tile counts, `y_scale`/`x_scale`/`gate_scale` carry per-tensor or per-expert scales.- `fusion_available` (L1035–): compile-time constant per instantiation; when true the kernel fuses GLU (`glu_op`) and MoE indexing — this is source fusion decided by the host dispatcher, not by kernel naming (see Fused kernels §FUSE-1).- Accumulation: FP32 accumulators in registers; quantized blocks are dequantized on the fly in `mul_mat_q_process_tile` (`mmq.cuh` L938) using per-block scales (`dm`/`scales` fields of the block types in `ggml-quants.h`).- Boundary: `col_low/col_high` clamp (tail of excerpt) handles N not divisible by the tile J; `ntj` carries the number of N-tiles.- Not checked: exact mma instruction shape per arch (in `mmq-config-*.cuh`); MFMA/DP4A paths for RDNA/Pascal.
<a id="gemm-3-llamacpp-cuda-stream-k-fixup-kernel-split-k-reduction-for-quantized-gemm"></a>
## GEMM-3. llama.cpp CUDA stream-K fixup kernel (split-K reduction for quantized GEMM) [#](#gemm-3-llamacpp-cuda-stream-k-fixup-kernel-split-k-reduction-for-quantized-gemm)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/mmq.cuh` L1323–L1360 (`abridged`) · symbol: `mul_mat_q_stream_k_fixup` · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Stream-K GEMM splits the K dimension across CTAs to balance work when M·N does not fill the GPU; partial K-slices are written to a `tmp_fixup` buffer and a second kernel reduces them. This is the source-present fixup/reduction stage. The Vulkan backend has a parallel shader (`mul_mat_stream_k_fixup.comp`, excerpted in the Vulkan long-tail section), and Triton's persistent-matmul tutorial (GEMM-6) shows the same idea portably.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">mul_mat_q_stream_k_fixup</span>(
        <span class="tok-kw">const</span> <span class="tok-type">int32_t</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> ids_dst, <span class="tok-kw">const</span> ggml_cuda_mm_id_tile_spec <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> tile_spec, <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> dst,
        <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> tmp_last_tile, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> blocks_per_ne00, <span class="tok-kw">const</span> <span class="tok-type">int</span> nrows_x, <span class="tok-kw">const</span> <span class="tok-type">int</span> ncols_dst,
        <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_col_dst, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> nchannels_y, <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_channel_dst, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> nsamples_y,
        <span class="tok-kw">const</span> <span class="tok-type">int</span> stride_sample_dst, <span class="tok-kw">const</span> <span class="tok-type">uint3</span> ntj) {
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> warp_size       <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_get_physical_warp_size</span>();
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> nwarps          <span class="tok-op">=</span> mul_mat_q_stream_k_fixup_nthreads<span class="tok-op"><</span>type, J, fallback, prec_src1<span class="tok-op">></span>() <span class="tok-op">/</span> warp_size;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> I               <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_mmq_get_I</span>(type, J, fallback, prec_src1);
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> qk              <span class="tok-op">=</span> ggml_cuda_type_traits<span class="tok-op"><</span>type<span class="tok-op">>::</span>qk;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> ITER_K          <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_mmq_get_K_vram</span>(type, J, fallback, prec_src1);
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> blocks_per_iter <span class="tok-op">=</span> ITER_K <span class="tok-op">/</span> qk;

    <span class="tok-type">float</span> sum[J <span class="tok-op">/</span> nwarps] <span class="tok-op">=</span> {<span class="tok-num">0.0f</span>};
    <span class="tok-kw">const</span> <span class="tok-type">int</span> i <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y<span class="tok-op">*</span>warp_size <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> nti <span class="tok-op">=</span> (nrows_x <span class="tok-op">+</span> I <span class="tok-op">-</span> <span class="tok-num">1</span>) <span class="tok-op">/</span> I;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> bidx0 <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;

    <span class="tok-com">// kbc == k block continuous, current index in continuous ijk space.</span>
    <span class="tok-type">int</span> kbc0      <span class="tok-op">=</span> <span class="tok-type">int64_t</span>(<span class="tok-kw">blockIdx</span>.x)    <span class="tok-op">*</span>(nsamples_y.z<span class="tok-op">*</span>nchannels_y.z<span class="tok-op">*</span>ntj.z<span class="tok-op">*</span>nti<span class="tok-op">*</span>blocks_per_ne00.z) <span class="tok-op">/</span> <span class="tok-kw">gridDim</span>.x;
    <span class="tok-type">int</span> kbc0_stop <span class="tok-op">=</span> <span class="tok-type">int64_t</span>(<span class="tok-kw">blockIdx</span>.x <span class="tok-op">+</span> <span class="tok-num">1</span>)<span class="tok-op">*</span>(nsamples_y.z<span class="tok-op">*</span>nchannels_y.z<span class="tok-op">*</span>ntj.z<span class="tok-op">*</span>nti<span class="tok-op">*</span>blocks_per_ne00.z) <span class="tok-op">/</span> <span class="tok-kw">gridDim</span>.x;

    kbc0      <span class="tok-op">-=</span> <span class="tok-fn">fastmodulo</span>(kbc0,      blocks_per_ne00) <span class="tok-op">%</span> blocks_per_iter;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime; accumulation: FP32 fixup buffer; tiling: K-split; boundary: per-tile split flag.

**Annotations:**

- `tmp_fixup` buffer holds per-split partial sums; the fixup kernel accumulates them in FP32 and writes the final tile.- Boundary: fixup only runs for tiles flagged as split; non-split tiles bypass it (host-side `mmq.cuh` L1608+ switch).- Not checked: lock/flag protocol details (in `graph.cuh`/`common.cuh`).
<a id="gemm-4-cutlass-blackwell-gemm-host-dispatch-example-70"></a>
## GEMM-4. CUTLASS Blackwell GEMM host dispatch (example 70) [#](#gemm-4-cutlass-blackwell-gemm-host-dispatch-example-70)
**Provenance:** cutlass @ `3e81d0d4` · `examples/70_blackwell_gemm/70_blackwell_fp16_gemm.cu` L148, L397–L400 (`abridged`, host-side only) · symbol: `Gemm = cutlass::gemm::device::GemmUniversalAdapter<GemmKernel>` · license BSD-3-Clause · language CUDA C++ · backend CUDA · status verified-source; device kernel lives in `cutlass/include/cutlass/gemm/` (not excerpted here; `not-checked` for per-instruction detail).

CUTLASS examples are host-side drivers: they select a kernel type (e.g. `cutlass::gemm::kernel::GemmUniversal` with a sm100 collective mainloop), build `Arguments` (shapes, strides, epilogue fusion op), and call `gemm.initialize(...)` / `gemm.run()`. The actual tensor-core instruction stream is in the library headers (`include/cutlass/gemm/collective/`, `include/cutlass/epilogue/`), which are template-heavy; this atlas records the dispatch pattern rather than duplicating library internals. The epilogue fusion visitors (`include/cutlass/epilogue/fusion/`) are the vendor-primitive-fusion mechanism for bias/activation/residual on NVIDIA GPUs.

*No code block — see notes.*

**Family fields:** M/N/K: runtime via `options`; leading dims: `StrideA/B/C/D`; transpose: layout tags; epilogue: fusion visitors; tensor cores: selected by kernel type; accumulation: FP32; tiling: CollectiveMainloop tile shape; boundary: predicated tiles.

**Annotations:**

- L148: adapter type alias; L397/L400: initialize + run.- Not checked: sm100 collective mainloop instruction sequence (library headers); epilogue visitor details are excerpted under FUSE-6 (sycl-tla Xe fork).
<a id="gemm-5-triton-portable-matmul-kernel-triton_kernels--tldot--mx-format"></a>
## GEMM-5. Triton portable matmul kernel (`triton_kernels` — `tl.dot` + MX format) [#](#gemm-5-triton-portable-matmul-kernel-triton_kernels--tldot--mx-format)
**Provenance:** triton @ `a75aa4e5` · `python/triton_kernels/triton_kernels/matmul_details/_matmul.py` L28–L120 (`abridged`) · symbol: `@triton.jit def _matmul_...` · license MIT · language Triton Python · backend Triton (portable GPU DSL; compiles to PTX/GCNA) · status verified-source, abridged.

OpenAI's `triton_kernels` package ships a production matmul used by OpenAI models. The kernel takes LHS/RHS in possibly-MX-scaled formats (the `stride_*_mx_*` arguments and `tl.assume` hints at the excerpt tail show per-row/per-block scale strides for microscaling formats), accumulates in FP32 via `tl.dot`, and supports fused activation + bias + optional split-K through the host-side `matmul()` (`matmul.py` L248). This is the canonical "Triton backend" GEMM snippet: one source, many GPUs (NVIDIA/AMD/Intel via each vendor's Triton backend).

<pre><code><span class="tok-pre">@triton.jit</span>
<span class="tok-kw">def</span> <span class="tok-fn">_compute_packed_n_w</span><span class="tok-op">(</span>N<span class="tok-op">,</span> W_N_DIVISOR<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span> SWIZZLE_MX_VALUE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">):</span>
    packed_n_w <span class="tok-op">=</span> tl<span class="tok-op">.</span>cdiv<span class="tok-op">(</span>N<span class="tok-op">,</span> W_N_DIVISOR<span class="tok-op">)</span>
    <span class="tok-kw">if</span> SWIZZLE_MX_VALUE <span class="tok-op">==</span> <span class="tok-str">"HOPPER_VALUE"</span><span class="tok-op">:</span>
        packed_n_w <span class="tok-op">=</span> tl<span class="tok-op">.</span>cdiv<span class="tok-op">(</span>packed_n_w<span class="tok-op">,</span> <span class="tok-num">64</span><span class="tok-op">)</span> <span class="tok-op">*</span> <span class="tok-num">64</span>
    <span class="tok-kw">return</span> packed_n_w

_matmul_repr <span class="tok-op">=</span> make_matmul_repr<span class="tok-op">(</span><span class="tok-str">"_matmul"</span><span class="tok-op">,</span> <span class="tok-op">[</span><span class="tok-num">0</span><span class="tok-op">,</span> <span class="tok-num">1</span><span class="tok-op">,</span> <span class="tok-num">2</span><span class="tok-op">])</span>
<span class="tok-pre">@triton.jit</span><span class="tok-op">(</span>do_not_specialize<span class="tok-op">=[</span><span class="tok-str">"TOKENS_PER_EXPT_FOR_ANNOTATION"</span><span class="tok-op">],</span>
            <span class="tok-bi">repr</span><span class="tok-op">=</span>_matmul_repr<span class="tok-op">,</span> launch_metadata<span class="tok-op">=</span>matmul_launch_metadata<span class="tok-op">)</span>
<span class="tok-kw">def</span> <span class="tok-fn">_matmul</span><span class="tok-op">(</span>
             Y<span class="tok-op">,</span> YPtr<span class="tok-op">,</span> stride_y_k<span class="tok-op">,</span> stride_y_z<span class="tok-op">,</span> stride_y_m<span class="tok-op">,</span> stride_y_n<span class="tok-op">,</span>
             YExpectedScale<span class="tok-op">,</span> YActualScale<span class="tok-op">,</span> YChecksumScale<span class="tok-op">,</span>
             stride_y_mx_k<span class="tok-op">,</span> stride_y_mx_z<span class="tok-op">,</span> stride_y_mx_m<span class="tok-op">,</span> stride_y_mx_n<span class="tok-op">,</span>
             X<span class="tok-op">,</span> XPtr<span class="tok-op">,</span> stride_x_z<span class="tok-op">,</span> stride_x_m<span class="tok-op">,</span> stride_x_k<span class="tok-op">,</span> X_TRANSPOSE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
             XScale<span class="tok-op">,</span>
             XMxScale<span class="tok-op">,</span> stride_x_mx_z<span class="tok-op">,</span> stride_x_mx_m<span class="tok-op">,</span> stride_x_mx_k<span class="tok-op">,</span>
             XTensorScale<span class="tok-op">,</span> stride_x_tensor_scale_z<span class="tok-op">,</span> stride_x_tensor_scale_m<span class="tok-op">,</span>
             W<span class="tok-op">,</span> WPtr<span class="tok-op">,</span> stride_w_e<span class="tok-op">,</span> stride_w_k<span class="tok-op">,</span> stride_w_n<span class="tok-op">,</span> W_TRANSPOSE<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
             WScale<span class="tok-op">,</span>
             WMxScale<span class="tok-op">,</span> stride_w_mx_e<span class="tok-op">,</span> stride_w_mx_k<span class="tok-op">,</span> stride_w_mx_n<span class="tok-op">,</span>
             WTensorScale<span class="tok-op">,</span> stride_w_tensor_scale_e<span class="tok-op">,</span> stride_w_tensor_scale_n<span class="tok-op">,</span>
             OutAcc<span class="tok-op">,</span> stride_acc_z<span class="tok-op">,</span> stride_acc_m<span class="tok-op">,</span> stride_acc_n<span class="tok-op">,</span>
             OutAccScale<span class="tok-op">,</span> Y_ACC_IS_Y<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>
<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** M/N/K: runtime; leading dims: stride args; transpose: handled by stride swaps (`get_swap_xw`); A/B/C: mixed (MX) → FP32 acc; epilogue: bias+activation fused host-side; tensor cores: `tl.dot`; accumulation: FP32; tiling: BLOCK_SIZE_M/N/K; boundary: masking on tail tiles.

**Annotations:**

- `tl.dot` is the tensor-core/MFMA abstraction; block shapes (BLOCK_SIZE_M/N/K) are chosen host-side per arch.- MX scale strides (`stride_w_mx_*`) enable block-scaled (mxfp/nvfp4-style) operands without separate kernels.- Host side (`matmul.py` L248 `matmul(...)`) selects precision config, fused activation (ReLU/GELU/SwiGLU via `swiglu.py`), and split-K; see MoE section for the grouped variant.- Not checked: exact autotune configs per arch (host-side).
<a id="gemm-6-triton-persistent-matmul-tutorial-tile-scheduling--tma-on-hopperblackwell"></a>
## GEMM-6. Triton persistent matmul tutorial (tile scheduling + TMA on Hopper/Blackwell) [#](#gemm-6-triton-persistent-matmul-tutorial-tile-scheduling--tma-on-hopperblackwell)
**Provenance:** triton @ `a75aa4e5` · `python/tutorials/09-persistent-matmul.py` L114–L200 (`abridged`) · symbol: `@triton.jit(launch_metadata=_matmul_launch_metadata)` kernel · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The persistent-matmul tutorial demonstrates a single kernel launch that loops over output tiles (persistent CTAs) instead of one CTA per tile, with optional TMA descriptor loads and `tl.dot`. It is the portable counterpart of llama.cpp's stream-K fixup (GEMM-3) and DeepGEMM's persistent schedule (GEMM-1): same idea (fixed grid, tile loop, optional split-K reduction), expressed in Triton.

<pre><code><span class="tok-op">@</span>triton<span class="tok-op">.</span>jit<span class="tok-op">(</span>launch_metadata<span class="tok-op">=</span>_matmul_launch_metadata<span class="tok-op">)</span>
<span class="tok-kw">def</span> <span class="tok-fn">matmul_kernel</span><span class="tok-op">(</span>a_ptr<span class="tok-op">,</span> b_ptr<span class="tok-op">,</span> c_ptr<span class="tok-op">,</span>  <span class="tok-com">#</span>
                  M<span class="tok-op">,</span> N<span class="tok-op">,</span> K<span class="tok-op">,</span>  <span class="tok-com">#</span>
                  stride_am<span class="tok-op">,</span> stride_ak<span class="tok-op">,</span>  <span class="tok-com">#</span>
                  stride_bk<span class="tok-op">,</span> stride_bn<span class="tok-op">,</span>  <span class="tok-com">#</span>
                  stride_cm<span class="tok-op">,</span> stride_cn<span class="tok-op">,</span>  <span class="tok-com">#</span>
                  BLOCK_SIZE_M<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com">#</span>
                  BLOCK_SIZE_N<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com">#</span>
                  BLOCK_SIZE_K<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com">#</span>
                  GROUP_SIZE_M<span class="tok-op">:</span> tl<span class="tok-op">.</span>constexpr<span class="tok-op">,</span>  <span class="tok-com">#</span>
                  <span class="tok-op">)</span><span class="tok-op">:</span>
    pid <span class="tok-op">=</span> tl<span class="tok-op">.</span>program_id<span class="tok-op">(</span>axis<span class="tok-op">=</span><span class="tok-num">0</span><span class="tok-op">)</span>
    num_pid_m <span class="tok-op">=</span> tl<span class="tok-op">.</span>cdiv<span class="tok-op">(</span>M<span class="tok-op">,</span> BLOCK_SIZE_M<span class="tok-op">)</span>
    num_pid_n <span class="tok-op">=</span> tl<span class="tok-op">.</span>cdiv<span class="tok-op">(</span>N<span class="tok-op">,</span> BLOCK_SIZE_N<span class="tok-op">)</span>
    num_pid_in_group <span class="tok-op">=</span> GROUP_SIZE_M <span class="tok-op">*</span> num_pid_n
    group_id <span class="tok-op">=</span> pid <span class="tok-op">//</span> num_pid_in_group
    first_pid_m <span class="tok-op">=</span> group_id <span class="tok-op">*</span> GROUP_SIZE_M
    group_size_m <span class="tok-op">=</span> <span class="tok-bi">min</span><span class="tok-op">(</span>num_pid_m <span class="tok-op">-</span> first_pid_m<span class="tok-op">,</span> GROUP_SIZE_M<span class="tok-op">)</span>
    pid_m <span class="tok-op">=</span> first_pid_m <span class="tok-op">+</span> <span class="tok-op">(</span>pid <span class="tok-op">%</span> group_size_m<span class="tok-op">)</span>
    pid_n <span class="tok-op">=</span> <span class="tok-op">(</span>pid <span class="tok-op">%</span> num_pid_in_group<span class="tok-op">)</span> <span class="tok-op">//</span> group_size_m

    start_m <span class="tok-op">=</span> pid_m <span class="tok-op">*</span> BLOCK_SIZE_M
    start_n <span class="tok-op">=</span> pid_n <span class="tok-op">*</span> BLOCK_SIZE_N

<span class="tok-op">...</span> <span class="tok-op">[</span>abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt<span class="tok-op">]</span> <span class="tok-op">...</span></code></pre>
<p>**Family fields:** M/N/K: runtime; tiling: BLOCK_SIZE_M/N/K + GROUP_SIZE_M; accumulation: FP32; boundary: masked tail tiles; tensor cores: `tl.dot`.

**Annotations:**

- Persistent grid: `NUM_SMS` programs each loop over tile ids; reduces launch/tail effects for small M.- TMA path uses device-side descriptors when available (`tl._experimental_descriptor_load` family in newer Triton; tutorial shows the pattern).- Not checked: exact descriptor API version drift across Triton releases.
<a id="gemm-7-sycl-tla-bmg-gemm-example-intel-xe-via-cutlass-for-sycl"></a>
## GEMM-7. sycl-tla BMG GEMM example (Intel Xe via CUTLASS-for-SYCL) [#](#gemm-7-sycl-tla-bmg-gemm-example-intel-xe-via-cutlass-for-sycl)
**Provenance:** sycl-tla @ `6274f15d` · `examples/00_bmg_gemm/00_bmg_gemm.cpp` L60–L130 (`abridged`, host-side) · symbol: `Gemm` type alias + `GemmUniversalAdapter` · license BSD-3-Clause · language SYCL C++ · backend SYCL (Intel Battle-Mage/Xe2) · status verified-source; device mainloop in `include/cutlass/gemm/collective/collective_mma.hpp` (not excerpted; `not-checked`).

sycl-tla is the Intel fork of CUTLASS that targets Intel GPUs through SYCL (findings.md #1, #13 document its BMG GEMM performance regression fix and the repo rebasing). The example drives a `GemmUniversalAdapter` the same way CUTLASS examples drive NVIDIA ones — proof that the CUTLASS programming model (collective mainloop + epilogue + tile scheduler) was ported to SYCL. The Xe epilogue fusion visitor (`include/cutlass/epilogue/fusion/xe_visitor.hpp`) is excerpted under FUSE-6; findings.md #6 records a register-spill fix in exactly that visitor, i.e. fusion hurting occupancy is a documented, source-tracked event here.

<pre><code>    Call with `<span class="tok-op">--</span>help` <span class="tok-kw">for</span> information about available options
<span class="tok-op">*/</span>

<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/epilogue/collective/default_epilogue.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/epilogue/collective/xe_epilogue.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/epilogue/fusion/xe_callbacks.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/gemm/device/gemm_universal.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/gemm/device/gemm_universal_adapter.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/gemm/collective/collective_mma.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/util/GPU_Clock.hpp"</span>

<span class="tok-pre">#include</span> <span class="tok-op"><</span>cute<span class="tok-op">/</span>tensor.hpp<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>random<span class="tok-op">></span>

<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/util/command_line.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/util/device_memory.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/util/packed_stride.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/util/reference/device/gemm_complex.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"cutlass/util/reference/device/tensor_compare.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"sycl_common.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"helper.h"</span>

<span class="tok-kw">using</span> <span class="tok-kw">namespace</span> cute;

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime; transpose: layout tags; epilogue: Xe fusion visitors; tensor cores: DPAS via SYCL primitives; accumulation: FP32; tiling: collective tile; boundary: predicated tiles.

**Annotations:**

- Includes `cutlass/epilogue/collective/xe_epilogue.hpp` and `cutlass/epilogue/fusion/xe_callbacks.hpp` — the SYCL epilogue fusion path.- Findings cross-ref: findings.md #1 (BMG GEMM perf regression, `examples/cute/tutorial/xe_gemm.cpp`), #6 (XeRowBroadcast/XeColBroadcast register spills in `xe_visitor.hpp`), #5 (epilogue double-rounding fix).- Not checked: DPAS/SYCL tile instruction sequence (library headers).
<a id="gemm-8-llamacpp-sycl-quantized-gemm-vec-dot-dpccdpct-path"></a>
## GEMM-8. llama.cpp SYCL quantized GEMM vec-dot (DPCC/dpct path) [#](#gemm-8-llamacpp-sycl-quantized-gemm-vec-dot-dpccdpct-path)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/mmq.cpp` L103–L185 (`abridged`) · symbol: `vec_dot_q4_0_q8_1_mul_mat` / `vec_dot_q4_1_q8_1_mul_mat` (`__dpct_inline__`) · license MIT · language SYCL (dpct-annotated C++) · backend SYCL (Intel/AMD via DPC++) · status verified-source, abridged.

The SYCL backend reuses the CUDA quantized-GEMM structure through dpct-annotated source (`__dpct_inline__`, `dpct::vectorized_binary<sycl::char4>` with `sub_sat()` — saturating signed byte arithmetic that maps to Intel DPAS / AMD V_DOT instructions). The vec-dot helpers compute the inner product between a quantized block and an FP32/quantized vector, the same mathematical core as the CUDA `mmq` path; the kernel launch and workgroup mapping live in `mmq.cpp`/`mmvq.cpp` host code (not excerpted).

<pre><code><span class="tok-kw">static</span> __dpct_inline__ <span class="tok-type">float</span> <span class="tok-fn">vec_dot_q4_0_q8_1_mul_mat</span>(
    <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">*</span>__restrict__ x_ql, <span class="tok-kw">const</span> sycl<span class="tok-op">::</span>half2 <span class="tok-op">*</span>__restrict__ x_dm,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">*</span>__restrict__ x_qh, <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">*</span>__restrict__ x_sc,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">*</span>__restrict__ y_qs, <span class="tok-kw">const</span> sycl<span class="tok-op">::</span>half2 <span class="tok-op">*</span>__restrict__ y_ds,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">&</span>i, <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">&</span>j, <span class="tok-kw">const</span> <span class="tok-type">int</span> <span class="tok-op">&</span>k) {
    (<span class="tok-type">void</span>)x_qh; (<span class="tok-type">void</span>)x_sc;

    <span class="tok-kw">const</span> <span class="tok-type">int</span> kyqs <span class="tok-op">=</span> k <span class="tok-op">%</span> (QI8_1<span class="tok-op">/</span><span class="tok-num">2</span>) <span class="tok-op">+</span> QI8_1 <span class="tok-op">*</span> (k <span class="tok-op">/</span> (QI8_1<span class="tok-op">/</span><span class="tok-num">2</span>));
    <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> x_dmf <span class="tok-op">=</span> (<span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span>) x_dm;

    <span class="tok-type">int</span> u[<span class="tok-num">2</span><span class="tok-op">*</span>VDR_Q4_0_Q8_1_MMQ];

<span class="tok-pre">#pragma</span> unroll
    <span class="tok-kw">for</span> (<span class="tok-type">int</span> l <span class="tok-op">=</span> <span class="tok-num">0</span>; l <span class="tok-op"><</span> VDR_Q4_0_Q8_1_MMQ; <span class="tok-op">++</span>l) {
        u[<span class="tok-num">2</span><span class="tok-op">*</span>l<span class="tok-op">+</span><span class="tok-num">0</span>] <span class="tok-op">=</span> y_qs[j <span class="tok-op">*</span> WARP_SIZE <span class="tok-op">+</span> (kyqs <span class="tok-op">+</span> l)         <span class="tok-op">%</span> WARP_SIZE];
        u[<span class="tok-num">2</span><span class="tok-op">*</span>l<span class="tok-op">+</span><span class="tok-num">1</span>] <span class="tok-op">=</span> y_qs[j <span class="tok-op">*</span> WARP_SIZE <span class="tok-op">+</span> (kyqs <span class="tok-op">+</span> l <span class="tok-op">+</span> QI4_0) <span class="tok-op">%</span> WARP_SIZE];
    }

    <span class="tok-kw">return</span> vec_dot_q4_0_q8_1_impl<span class="tok-op"><</span>VDR_Q4_0_Q8_1_MMQ<span class="tok-op">></span>
        (<span class="tok-op">&</span>x_ql[i <span class="tok-op">*</span> (WARP_SIZE <span class="tok-op">+</span> <span class="tok-num">1</span>) <span class="tok-op">+</span> k], u, x_dmf[i <span class="tok-op">*</span> (WARP_SIZE<span class="tok-op">/</span>QI4_0) <span class="tok-op">+</span> i<span class="tok-op">/</span>QI4_0 <span class="tok-op">+</span> k<span class="tok-op">/</span>QI4_0],
         y_ds[j <span class="tok-op">*</span> (WARP_SIZE<span class="tok-op">/</span>QI8_1) <span class="tok-op">+</span> (<span class="tok-num">2</span><span class="tok-op">*</span>k<span class="tok-op">/</span>QI8_1) <span class="tok-op">%</span> (WARP_SIZE<span class="tok-op">/</span>QI8_1)]);
}

<span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-type">int</span> mmq_y<span class="tok-op">></span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime; A/B: quantized blocks; accumulation: FP32; tensor cores: DPAS (via dpct lowering); tiling: same J-tile scheme as CUDA.

**Annotations:**

- `dpct::sub_sat()` on `sycl::char4` is the saturating add/sub that DP4A-style quantized dot products need on Intel hardware.- Same block layouts as CUDA (`ggml-quants.h` shared), so quantization semantics match across backends.- Not checked: workgroup-size selection per Intel GPU (host-side `mmq.cpp`).
<a id="gemm-9-vllm-rocm-wmma-quantized-gemm-rdna3"></a>
## GEMM-9. vLLM ROCm WMMA quantized GEMM (RDNA3) [#](#gemm-9-vllm-rocm-wmma-quantized-gemm-rdna3)
**Provenance:** vllm @ `81132543` · `csrc/rocm/q_gemm_rdna3_wmma.cu` L381–L450 (`abridged`) · symbol: `gemm_q4_wmma_kernel_16x16_1w` · license Apache-2.0 · language CUDA/HIP C++ · backend ROCm/HIP (RDNA3 WMMA) · status verified-source, abridged.

RDNA3 has no cuBLAS-equivalent for these quantized shapes, so vLLM ships hand-written WMMA kernels for Q4 GEMM on RDNA3 GPUs. The kernel name encodes the tile: 16×16 per warp, 1 warp per tile. This is the ROCm counterpart of the CUDA quantized-GEMM family; the MoE variant (`moe_q_gemm_rdna3.cu`, MoE section) and the WMMA decode-attention (`octave_decode_wmma_rdna3.cu`, attention section) follow the same pattern.

<pre><code><span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">gemm_q4_wmma_kernel_16x16_1w</span>(
    <span class="tok-kw">const</span> T<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> a, <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> b_q,
    <span class="tok-kw">const</span> <span class="tok-type">uint32_t</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> b_qzeros, <span class="tok-kw">const</span> T<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> b_scales,
    T<span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> c, <span class="tok-kw">const</span> <span class="tok-type">int</span> size_m, <span class="tok-kw">const</span> <span class="tok-type">int</span> size_n, <span class="tok-kw">const</span> <span class="tok-type">int</span> size_k,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> groups, <span class="tok-kw">const</span> <span class="tok-type">int</span> zero_offset,
    <span class="tok-com">// Deterministic split-K: non-null => each block stores its FP32 partial</span>
    <span class="tok-com">// to partials[(z*size_m + m)*size_n + n]; a separate pass then reduces</span>
    <span class="tok-com">// the z-slices in fixed order with a single low-precision rounding.</span>
    <span class="tok-type">float</span><span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> partials) {
  <span class="tok-kw">using</span> E <span class="tok-op">=</span> <span class="tok-kw">typename</span> WmmaNative<span class="tok-op"><</span>T<span class="tok-op">>::</span>elem;
  <span class="tok-kw">using</span> V16 <span class="tok-op">=</span> <span class="tok-kw">typename</span> WmmaNative<span class="tok-op"><</span>T<span class="tok-op">>::</span>v16;

  <span class="tok-kw">const</span> <span class="tok-type">int</span> m_tile <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y <span class="tok-op">*</span> <span class="tok-num">16</span>;
  <span class="tok-kw">const</span> <span class="tok-type">int</span> n_tile <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> <span class="tok-num">16</span>;
  <span class="tok-kw">if</span> (m_tile <span class="tok-op">>=</span> size_m <span class="tok-op">||</span> n_tile <span class="tok-op">>=</span> size_n) <span class="tok-kw">return</span>;

  <span class="tok-kw">const</span> <span class="tok-type">int</span> lane <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;   <span class="tok-com">// 0..31</span>
  <span class="tok-kw">const</span> <span class="tok-type">int</span> lane_lo <span class="tok-op">=</span> lane <span class="tok-op">&</span> <span class="tok-num">15</span>;  <span class="tok-com">// row index within fragment</span>
  <span class="tok-kw">const</span> <span class="tok-type">int</span> lane_hi <span class="tok-op">=</span> lane <span class="tok-op">>></span> <span class="tok-num">4</span>;  <span class="tok-com">// 0 or 1</span>

  v8fp32 c_acc <span class="tok-op">=</span> {<span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>, <span class="tok-num">0</span>};

  <span class="tok-kw">const</span> <span class="tok-type">int</span> groupsize <span class="tok-op">=</span> size_k <span class="tok-op">/</span> groups;

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime; tile: 16×16/warp; A/B: Q4 quantized; accumulation: FP32; tensor cores: WMMA (RDNA3); boundary: arch-gated.

**Annotations:**

- WMMA (wavefront matrix instructions) on RDNA3 vs. mma.sync on NVIDIA — same mathematical tiling, different intrinsic family.- L61/L343 comments in-file note non-RDNA3 devices fall through to empty stubs — the kernel is arch-gated at compile time.- Not checked: exact WMMA instruction shapes (in-file macros).
<a id="gemm-10-pytorch-rocm-ck-bf16-gemm-dispatch-composable-kernel"></a>
## GEMM-10. PyTorch ROCm CK BF16 GEMM dispatch (Composable Kernel) [#](#gemm-10-pytorch-rocm-ck-bf16-gemm-dispatch-composable-kernel)
**Provenance:** pytorch @ `80de7d11` · `aten/src/ATen/native/hip/ck_gemm_bfloat16.hip` L1–L45 (`abridged`) · symbol: `dispatch_bfloat16_gemm` · license BSD-style · language HIP C++ · backend ROCm/HIP (CK) · status verified-source, abridged.

PyTorch on ROCm can route BF16 GEMM to AMD's Composable Kernel library instead of rocBLAS. The dispatch function checks tileability (`m % 256`, `n % 128`, `k % 64`) and pads when needed, then selects a CK kernel configuration. This is vendor-primitive delegation with a source-present dispatch layer: the CK kernels themselves live in the CK submodule (not vendored in this clone; `not-checked`).

<pre><code><span class="tok-pre">#undef</span> __HIP_NO_HALF_CONVERSIONS__
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>native<span class="tok-op">/</span>hip<span class="tok-op">/</span>ck_gemm.h<span class="tok-op">></span>

<span class="tok-pre">#if</span> <span class="tok-fn">defined</span>(USE_ROCM_CK_GEMM)
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ATen<span class="tok-op">/</span>native<span class="tok-op">/</span>hip<span class="tok-op">/</span>ck_gemm_template.h<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>ck<span class="tok-op">/</span>utility<span class="tok-op">/</span>sequence.hpp<span class="tok-op">></span>

<span class="tok-kw">template</span> <span class="tok-op"><</span>ck<span class="tok-op">::</span>index_t... Is<span class="tok-op">></span>
<span class="tok-kw">using</span> S <span class="tok-op">=</span> ck<span class="tok-op">::</span>Sequence<span class="tok-op"><</span>Is...<span class="tok-op">></span>;

<span class="tok-kw">namespace</span> at<span class="tok-op">::</span>native {

<span class="tok-kw">bool</span> <span class="tok-fn">dispatch_bfloat16_gemm</span>(<span class="tok-fn">CUDABLAS_GEMM_ARGTYPES</span>(at<span class="tok-op">::</span><span class="tok-type">BFloat16</span>)) {
  <span class="tok-com">// If any of the shapes can't be tiled, we must use padding.</span>
  <span class="tok-kw">bool</span> use_padding <span class="tok-op">=</span> ((m <span class="tok-op">%</span> <span class="tok-num">256</span> <span class="tok-op">!=</span> <span class="tok-num">0</span>) <span class="tok-op">||</span> (n <span class="tok-op">%</span> <span class="tok-num">128</span> <span class="tok-op">!=</span> <span class="tok-num">0</span>) <span class="tok-op">||</span> (k <span class="tok-op">%</span> <span class="tok-num">64</span> <span class="tok-op">!=</span> <span class="tok-num">0</span>));
  <span class="tok-com">// Dispatch to best implementation.</span>
  <span class="tok-com">// TODO add more configurations. Optimize.</span>
  <span class="tok-kw">bool</span> transa_ <span class="tok-op">=</span> std<span class="tok-op">::</span><span class="tok-fn">tolower</span>(transa) <span class="tok-op">!=</span> <span class="tok-str">'n'</span>;
  <span class="tok-kw">bool</span> transb_ <span class="tok-op">=</span> std<span class="tok-op">::</span><span class="tok-fn">tolower</span>(transb) <span class="tok-op">!=</span> <span class="tok-str">'n'</span>;

  <span class="tok-kw">if</span> (use_padding) {
    <span class="tok-kw">if</span> (m <span class="tok-op"><=</span> <span class="tok-num">128</span>) {
      <span class="tok-kw">if</span>(transa_ <span class="tok-op">&&</span> transb_) {
         <span class="tok-kw">return</span> gemm_impl<span class="tok-op"><</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime; transpose: `transa/transb` flags; A/B/C: BF16; tensor cores: MFMA via CK; accumulation: FP32; tiling: CK tile config; boundary: padding for non-tileable shapes.

**Annotations:**

- `use_padding` decision (L17–L18) is the boundary handling: shapes not divisible by CK tile sizes get padded.- Findings cross-ref: kernels.md cites pytorch commit `be6edbd6b5c` for the CK group-GEMM heuristic.- Not checked: CK kernel internals (external submodule).
<a id="gemm-11-llamacpp-metal-quantized-matmul-kernel_mul_mm"></a>
## GEMM-11. llama.cpp Metal quantized matmul (`kernel_mul_mm`) [#](#gemm-11-llamacpp-metal-quantized-matmul-kernel_mul_mm)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-metal/kernels/mul_mm.metal` L18–L100 (`abridged`) · symbol: `kernel_mul_mm` · license MIT · language Metal Shading Language · backend Metal (Apple) · status verified-source, abridged.

Apple Silicon GEMM for quantized weights: threadgroups compute tiles of the output, dequantizing Q4/Q5/Q6/Q8 blocks on the fly. The sibling `mul_mm_tensor.metal` (excerpted in the quantized-matvec section) uses the Apple GPU matrix core (MPS/tensor ops) path. Metal has no public tensor-core intrinsic equivalent to mma.sync in this source; the "tensor" variant keys off `simdgroup_matrix`-style ops where available.

<pre><code>kernel <span class="tok-type">void</span> <span class="tok-fn">kernel_mul_mm</span>(
        constant ggml_metal_kargs_mul_mm <span class="tok-op">&</span> args,
        device <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> src0,
        device <span class="tok-kw">const</span> <span class="tok-type">char</span> <span class="tok-op">*</span> src1,
        device       <span class="tok-type">char</span> <span class="tok-op">*</span> dst,
        threadgroup  <span class="tok-type">char</span> <span class="tok-op">*</span> shmem [[<span class="tok-fn">threadgroup</span>(<span class="tok-num">0</span>)]],
        <span class="tok-type">uint3</span>  tgpig[[threadgroup_position_in_grid]],
        ushort tiitg[[thread_index_in_threadgroup]],
        ushort sgitg[[simdgroup_index_in_threadgroup]]) {

    <span class="tok-kw">using</span> S0_4x4 <span class="tok-op">=</span> <span class="tok-kw">typename</span> value_type_4x4<span class="tok-op"><</span>S0<span class="tok-op">>::</span>type;
    <span class="tok-kw">using</span> S0_8x8 <span class="tok-op">=</span> <span class="tok-kw">typename</span> value_type_8x8<span class="tok-op"><</span>S0<span class="tok-op">>::</span>type;
    <span class="tok-kw">using</span> S1_2x4 <span class="tok-op">=</span> <span class="tok-kw">typename</span> value_type_2x4<span class="tok-op"><</span>S1<span class="tok-op">>::</span>type;
    <span class="tok-kw">using</span> S1_8x8 <span class="tok-op">=</span> <span class="tok-kw">typename</span> value_type_8x8<span class="tok-op"><</span>S1<span class="tok-op">>::</span>type;
    <span class="tok-kw">using</span> T0_4x4 <span class="tok-op">=</span> <span class="tok-kw">typename</span> value_type_4x4<span class="tok-op"><</span>T0<span class="tok-op">>::</span>type;
    <span class="tok-kw">using</span> T1_2x4 <span class="tok-op">=</span> <span class="tok-kw">typename</span> value_type_2x4<span class="tok-op"><</span>T1<span class="tok-op">>::</span>type;

    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NR0 <span class="tok-op">=</span> <span class="tok-num">64</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NR1 <span class="tok-op">=</span> <span class="tok-num">32</span>;

    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NK  <span class="tok-op">=</span> <span class="tok-num">32</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NL0 <span class="tok-op">=</span> NK<span class="tok-op">/</span><span class="tok-num">16</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> NL1 <span class="tok-op">=</span> NK<span class="tok-op">/</span><span class="tok-num">8</span>;

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime; A/B: quantized; accumulation: FP32/FP16; tiling: threadgroup tile; boundary: bounds checks in kernel.

**Annotations:**

- `threadgroup char *shmem [[threadgroup(0)]]` — explicit threadgroup memory for weight tiles.- Template parameter `ne20` (n_expert_used) at L236 shows MoE-indexed variant sharing the same kernel family.- Not checked: simdgroup matrix intrinsic usage (in `mul_mm_tensor.metal`).
<a id="gemm-12-llamacpp-webgpu-register-tiled-matmul-mul_mat_reg_tilewgsl"></a>
## GEMM-12. llama.cpp WebGPU register-tiled matmul (`mul_mat_reg_tile.wgsl`) [#](#gemm-12-llamacpp-webgpu-register-tiled-matmul-mul_mat_reg_tilewgsl)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/mul_mat_reg_tile.wgsl` L1–L80 (`abridged`) · symbol: `store_val`, `get_local_n` · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

The WebGPU backend keeps accumulators in registers (`array<array<f32, TILE_N>, TILE_M>`) per workgroup item and stores them at the end — a register-tiled GEMM portable across WebGPU implementations. The `.tmpl` template system (`mul_mat_decls.tmpl`) generates type-specialized variants; `mul_mat_subgroup_matrix.wgsl` is the subgroup-matrix (vendor-primitive) variant. kernels.md records both.

<pre><code><span class="tok-kw">enable</span> <span class="tok-type">f16</span>;

<span class="tok-pre">#define</span> DECLARE_BYTE_LOADERS_SRC0

<span class="tok-pre">#ifdef</span> SRC_OVERLAP
<span class="tok-pre">#define</span> SRC0 merged_src
<span class="tok-pre">#define</span> SRC1 merged_src
<span class="tok-pre">#endif</span>
<span class="tok-pre">#include</span> <span class="tok-str">"common_decls.tmpl"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"mul_mat_decls.tmpl"</span>

<span class="tok-pre">#ifdef</span> VEC
<span class="tok-kw">fn</span> <span class="tok-fn">store_val</span>(acc<span class="tok-op">:</span> <span class="tok-type">array</span><span class="tok-op"><</span><span class="tok-type">array</span><span class="tok-op"><</span><span class="tok-type">f32</span>, TILE_N<span class="tok-op">></span>, TILE_M<span class="tok-op">></span>, tn<span class="tok-op">:</span> <span class="tok-type">u32</span>, tm<span class="tok-op">:</span> <span class="tok-type">u32</span>) <span class="tok-op">-></span> <span class="tok-type">vec4</span><span class="tok-op"><</span><span class="tok-type">f32</span><span class="tok-op">></span> {
    <span class="tok-kw">return</span> <span class="tok-type">vec4</span><span class="tok-op"><</span><span class="tok-type">f32</span><span class="tok-op">></span>(acc[tm][tn], acc[tm <span class="tok-op">+</span> <span class="tok-num">1</span>][tn], acc[tm <span class="tok-op">+</span> <span class="tok-num">2</span>][tn], acc[tm <span class="tok-op">+</span> <span class="tok-num">3</span>][tn]);
}
<span class="tok-pre">#endif</span>

<span class="tok-pre">#ifdef</span> SCALAR
<span class="tok-kw">fn</span> <span class="tok-fn">store_val</span>(acc<span class="tok-op">:</span> <span class="tok-type">array</span><span class="tok-op"><</span><span class="tok-type">array</span><span class="tok-op"><</span><span class="tok-type">f32</span>, TILE_N<span class="tok-op">></span>, TILE_M<span class="tok-op">></span>, tn<span class="tok-op">:</span> <span class="tok-type">u32</span>, tm<span class="tok-op">:</span> <span class="tok-type">u32</span>) <span class="tok-op">-></span> <span class="tok-type">f32</span> {
    <span class="tok-kw">return</span> acc[tm][tn];
}
<span class="tok-pre">#endif</span>

<span class="tok-kw">struct</span> MulMatParams {
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime; A/B: f32/quantized via templates; accumulation: f32 registers; tiling: register tile; boundary: bounds checks.

**Annotations:**

- `store_val` has two overloads (L13/L19) selected by compile-time flags — the template system emits the right one.- Register tiling: each workgroup item owns a TILE_M×TILE_N register block.- Not checked: subgroup-matrix variant details (`mul_mat_subgroup_matrix.wgsl`).
<a id="gemm-13-llamacpp-vulkan-quantized-matvec--stream-k-fixup-spir-v"></a>
## GEMM-13. llama.cpp Vulkan quantized matvec + stream-K fixup (SPIR-V) [#](#gemm-13-llamacpp-vulkan-quantized-matvec--stream-k-fixup-spir-v)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/mul_mat_vec_q4_k.comp` L122–L134 + `mul_mat_stream_k_fixup.comp` L54–L86 + `mul_mat_vec_base.glsl` L1–L60 (`abridged`) · symbols: `void main()`, `calc_superblock` · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged.

The Vulkan backend expresses quantized matvec/matmul in GLSL compute shaders with `#include`-composed helper libraries (`mul_mat_vec_base.glsl`, `dequant_funcs.glsl`, `mul_mat_vec_iface.glsl`). `calc_superblock` shows the Q4_K superblock scale unpacking (packed 6-bit scales → FP) done per workgroup; `mul_mat_stream_k_fixup.comp` is the Vulkan twin of the CUDA stream-K fixup (GEMM-3). kernels.md records `mul_mat_stream_k_fixup.comp` under the Vulkan column.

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
<p>**Family fields:** M/N/K: runtime; A/B: Q4_K/Q6_K blocks; accumulation: float; tiling: superblock + workgroup; boundary: `first_row`/`num_rows` guards.

**Annotations:**

- Scale unpacking: `scale_0_4_l/h` bit tricks convert packed scale bytes to FP32 — same math as the CUDA `dequantize.cuh` path.- The `.comp` files are thin wrappers; the math lives in `.glsl` includes (`mul_mat_vec_base.glsl`, `dequant_funcs.glsl` — present in tree, not excerpted here; `not-checked` for full contents).- Not checked: pipeline layout / specialization constant handling (host-side `ggml-vulkan.cpp`).
<a id="gemm-14-llamacpp-opencl-cooperative-kernel-quantized-gemm-dp4a-path"></a>
## GEMM-14. llama.cpp OpenCL cooperative-kernel quantized GEMM (DP4A path) [#](#gemm-14-llamacpp-opencl-cooperative-kernel-quantized-gemm-dp4a-path)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-opencl/kernels/gemm_coopk_q4_k_q8_1_dp4a.cl` L106–L160 (`abridged`) · symbol: `kernel_gemm_coopk_q4_k_q8_1_dp4a` · license MIT · language OpenCL C · backend OpenCL · status verified-source, abridged.

OpenCL GEMM for Q4_K/Q6_K weights with an optional DP4A path (`_dp4a` suffix files; the non-DP4A variants use scalar/vector FMA). The "coopk" (cooperative kernel) family names the workgroup-cooperative tiling. kernels.md records `gemm_noshuffle_q4_k_f32.cl` and the coopk family under OpenCL.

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
<p>**Family fields:** M/N/K: runtime; A/B: Q4_K/Q6_K; accumulation: FP32/INT32 (DP4A); tiling: workgroup cooperative; boundary: bounds guards.

**Annotations:**

- DP4A suffix = integer dot-product instruction path where the OpenCL device supports it; otherwise FMA fallback (separate kernel files).- Not checked: workgroup mapping host-side (`ggml-opencl.cpp`).
<a id="gemm-15-llamacpp-cpu-amx-matmul-intel-amx-tile-path"></a>
## GEMM-15. llama.cpp CPU AMX matmul (Intel AMX tile path) [#](#gemm-15-llamacpp-cpu-amx-matmul-intel-amx-tile-path)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cpu/amx/mmq.cpp` L159–L230 (`abridged`) · symbol: AMX tile config + kernel wrapper · license MIT · language C++ (AMX intrinsics) · backend CPU (Intel AMX) · status verified-source, abridged.

Intel AMX (Advanced Matrix Extensions) gives CPUs tile registers (2 MB TMEM per socket in server parts) driven by `ldtilecfg`/`tdpbssd`-style intrinsics. The comment at L194 documents the tiling contract: "Each `amx` kernel handles 4 blocks at a time: 2MB * 2NB, when m < 2 * BLOCK_M, unpack A". This is the CPU tensor-core analogue in the clone set; PyTorch CPU delegates to oneDNN/MKL (vendor, `not-checked` in this pass).

<pre><code><span class="tok-com">// define amx tile config data structure</span>
<span class="tok-kw">struct</span> tile_config_t{
    <span class="tok-type">uint8_t</span> palette_id <span class="tok-op">=</span> <span class="tok-num">0</span>;
    <span class="tok-type">uint8_t</span> start_row <span class="tok-op">=</span> <span class="tok-num">0</span>;
    <span class="tok-type">uint8_t</span> reserved_0[<span class="tok-num">14</span>] <span class="tok-op">=</span> {<span class="tok-num">0</span>};
    <span class="tok-type">uint16_t</span> colsb[<span class="tok-num">16</span>] <span class="tok-op">=</span> {<span class="tok-num">0</span>};
    <span class="tok-type">uint8_t</span> rows[<span class="tok-num">16</span>] <span class="tok-op">=</span> {<span class="tok-num">0</span>};
};

<span class="tok-com">// Notes: amx tile config</span>
<span class="tok-com">//</span>
<span class="tok-com">// Typically, TMUL calculates A and B of size 16 x 64 containing INT8 values,</span>
<span class="tok-com">// and accumulate the result to a 16 x 16 matrix C containing INT32 values,</span>
<span class="tok-com">//</span>
<span class="tok-com">// As many GGUF quantized types as `block_size` of 32, so a 16-16-32 config is used</span>
<span class="tok-com">// instead of the normally used 16-16-64 config.</span>
<span class="tok-com">//</span>
<span class="tok-com">//    Block A: {16, 32}, dtype = int8_t</span>
<span class="tok-com">//    Block B: {16, 32}, dtype = uint8_t/int8_t</span>
<span class="tok-com">//    Block C: {16, 16}, dtype = int32_t</span>
<span class="tok-com">//</span>
<span class="tok-com">// Block B needs to be prepacked to vnni format before feeding into  TMUL:</span>
<span class="tok-com">//    packed_B: from {n, k} to {k/vnni_blk, n, vnni_blck}, viewed in 2d, we get {8, 64}</span>
<span class="tok-com">//</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime; A/B: quantized→BF16/FP32; accumulation: FP32 in AMX tiles; tiling: BLOCK_M×2NB; boundary: unpack-A path for small m.

**Annotations:**

- Tile config data structure (L159+) describes AMX tile layout for the matmul.- The 4-blocks-at-a-time comment is the source-present tiling contract.- Not checked: KleidiAI path (`ggml-cpu/kleidiai/` vendored library).
<a id="gemm-16-jax-pallas-tpu-matmul-mxu-block-matrix-multiply"></a>
## GEMM-16. JAX Pallas TPU matmul (MXU block matrix multiply) [#](#gemm-16-jax-pallas-tpu-matmul-mxu-block-matrix-multiply)
**Provenance:** jax @ `64c594ab` · `jax/experimental/pallas/ops/tpu/matmul.py` L28–L46 (`abridged`) · symbol: `matmul_kernel` · license Apache-2.0 · language Python (Pallas/Mosaic) · backend TPU · status verified-source.

The TPU matmul op is a thin Pallas kernel around the MXU (matrix multiply unit) primitive: `pl.dot`-class operations on tile references with an FP32 accumulator tile. Unlike GPU backends there is no warp/tile scheduler in source — the TPU compiler (Mosaic/XLA) owns scheduling. This is the "TPU / XLA" column of kernels.md.

<pre><code><span class="tok-kw">def</span> <span class="tok-fn">matmul_kernel</span><span class="tok-op">(</span>x_tile_ref<span class="tok-op">,</span> y_tile_ref<span class="tok-op">,</span> o_tile_ref<span class="tok-op">,</span> acc_ref<span class="tok-op">):</span>
  <span class="tok-pre">@pl.when</span><span class="tok-op">(</span>pl<span class="tok-op">.</span>program_id<span class="tok-op">(</span><span class="tok-num">2</span><span class="tok-op">)</span> <span class="tok-op">==</span> <span class="tok-num">0</span><span class="tok-op">)</span>
  <span class="tok-kw">def</span> <span class="tok-fn">init</span><span class="tok-op">():</span>
    acc_ref<span class="tok-op">[...]</span> <span class="tok-op">=</span> jnp<span class="tok-op">.</span>zeros_like<span class="tok-op">(</span>acc_ref<span class="tok-op">)</span>

  acc_ref<span class="tok-op">[...]</span> <span class="tok-op">=</span> acc_ref<span class="tok-op">[...]</span> <span class="tok-op">+</span> jnp<span class="tok-op">.</span>dot<span class="tok-op">(</span>
      x_tile_ref<span class="tok-op">[...],</span>
      y_tile_ref<span class="tok-op">[...],</span>
      preferred_element_type<span class="tok-op">=</span>acc_ref<span class="tok-op">.</span>dtype<span class="tok-op">,</span>
  <span class="tok-op">)</span>
  <span class="tok-com"># It is possible to make this conditional but in general this bundle packs</span>
  <span class="tok-com"># quite well for a simple matmul kernel</span>
  o_tile_ref<span class="tok-op">[...]</span> <span class="tok-op">=</span> acc_ref<span class="tok-op">[...].</span>astype<span class="tok-op">(</span>o_tile_ref<span class="tok-op">.</span>dtype<span class="tok-op">)</span>

<span class="tok-pre">@functools.partial</span><span class="tok-op">(</span>
    jax<span class="tok-op">.</span>jit<span class="tok-op">,</span> static_argnames<span class="tok-op">=[</span><span class="tok-str">"block_shape"</span><span class="tok-op">,</span> <span class="tok-str">"block_k"</span><span class="tok-op">,</span> <span class="tok-str">"debug"</span><span class="tok-op">,</span> <span class="tok-str">"out_dtype"</span><span class="tok-op">]</span>
<span class="tok-op">)</span>
<span class="tok-kw">def</span> <span class="tok-fn">matmul</span><span class="tok-op">(</span></code></pre>
<p>**Family fields:** M/N/K: runtime; A/B/C: BF16→FP32 acc; tensor cores: MXU via `pl.dot`; tiling: compiler-managed; boundary: compiler padding.

**Annotations:**

- `acc_ref` is the FP32 accumulator tile; `x_tile_ref`/`y_tile_ref` are input tiles.- Not checked: block size selection (host-side `matmul()` wrapper L46+).
<a id="gemm-17-tvm-cutlass-grouped-gemm-wrapper-sm90sm100"></a>
## GEMM-17. TVM CUTLASS grouped-GEMM wrapper (sm90/sm100) [#](#gemm-17-tvm-cutlass-grouped-gemm-wrapper-sm90sm100)
**Provenance:** tvm @ `5c101a6c` · `src/runtime/extra/contrib/cutlass/fp16_group_gemm_sm90.cu` L34–L66 (`abridged`) · symbol: `tvm_cutlass_group_gemm_impl<90>` · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

TVM ships CUTLASS grouped-GEMM wrappers as runtime contrib ops (`refl::GlobalDef().def("cutlass.group_gemm", ...)`), i.e. the MoE grouped GEMM is delegated to CUTLASS kernels compiled into the TVM runtime. Same pattern as OpenVINO's JIT emitter (GEMM-18) and Ascend's ACLNN wrappers: vendor/library primitive delegation rather than handwritten kernels.

<pre><code><span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-kw">typename</span> ElementA, <span class="tok-kw">typename</span> ElementB, <span class="tok-kw">typename</span> ElementC<span class="tok-op">></span>
<span class="tok-kw">struct</span> CutlassGroupGemm<span class="tok-op"><</span><span class="tok-num">90</span>, ElementA, ElementB, ElementC<span class="tok-op">></span> {
  <span class="tok-kw">static</span> <span class="tok-type">void</span> <span class="tok-fn">run</span>(ElementA<span class="tok-op">*</span> A, ElementB<span class="tok-op">*</span> B, <span class="tok-type">int64_t</span><span class="tok-op">*</span> indptr, <span class="tok-type">uint8_t</span><span class="tok-op">*</span> workspace, <span class="tok-type">int</span> workspace_size,
                  <span class="tok-type">int</span> N, <span class="tok-type">int</span> K, <span class="tok-type">int</span> num_groups, <span class="tok-type">float</span> alpha, <span class="tok-type">float</span> beta, ElementC<span class="tok-op">*</span> C,
                  <span class="tok-type">cudaStream_t</span> stream) {
    cutlass_group_gemm_sm90<span class="tok-op"><</span>ElementA, ElementB, ElementC<span class="tok-op">></span>(A, B, indptr, workspace, workspace_size,
                                                          N, K, num_groups, alpha, beta, C, stream);
  }
};

<span class="tok-type">void</span> <span class="tok-fn">tvm_cutlass_group_gemm_sm90</span>(ffi<span class="tok-op">::</span>Tensor x, ffi<span class="tok-op">::</span>Tensor weight, ffi<span class="tok-op">::</span>Tensor indptr,
                                 ffi<span class="tok-op">::</span>Tensor workspace, ffi<span class="tok-op">::</span>Tensor out) {
  <span class="tok-fn">TVM_FFI_ICHECK</span>(x.<span class="tok-fn">defined</span>());
  <span class="tok-fn">TVM_FFI_ICHECK</span>(x.<span class="tok-fn">IsContiguous</span>());
  <span class="tok-fn">TVM_FFI_ICHECK</span>(x.<span class="tok-fn">numel</span>() <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">||</span> x.<span class="tok-fn">IsAligned</span>(kAllocAlignment));
  <span class="tok-fn">TVM_FFI_ICHECK</span>(weight.<span class="tok-fn">defined</span>());
  <span class="tok-fn">TVM_FFI_ICHECK</span>(weight.<span class="tok-fn">IsContiguous</span>());
  <span class="tok-fn">TVM_FFI_ICHECK</span>(weight.<span class="tok-fn">numel</span>() <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">||</span> weight.<span class="tok-fn">IsAligned</span>(kAllocAlignment));
  <span class="tok-fn">TVM_FFI_ICHECK</span>(indptr.<span class="tok-fn">defined</span>());
  <span class="tok-fn">TVM_FFI_ICHECK</span>(indptr.<span class="tok-fn">IsContiguous</span>());
  <span class="tok-fn">TVM_FFI_ICHECK</span>(indptr.<span class="tok-fn">numel</span>() <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">||</span> indptr.<span class="tok-fn">IsAligned</span>(kAllocAlignment));
  <span class="tok-fn">TVM_FFI_ICHECK</span>(workspace.<span class="tok-fn">defined</span>());
  <span class="tok-fn">TVM_FFI_ICHECK</span>(workspace.<span class="tok-fn">IsContiguous</span>());
  <span class="tok-fn">TVM_FFI_ICHECK</span>(workspace.<span class="tok-fn">numel</span>() <span class="tok-op">==</span> <span class="tok-num">0</span> <span class="tok-op">||</span> workspace.<span class="tok-fn">IsAligned</span>(kAllocAlignment));
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: per-group via `indptr`; A/B/C: FP16/FP8; tensor cores: CUTLASS sm90/sm100; accumulation: FP32; tiling: CUTLASS collective; boundary: per-group ragged offsets.

**Annotations:**

- `indptr` carries group offsets — the ragged grouped-GEMM interface.- Sibling files: `fp16_group_gemm_sm100.cu`, `fp8_gemm.cu` (not excerpted).- Not checked: CUTLASS kernel selection per group size.
<a id="gemm-18-openvino-jit-gemm-emitter-aarch64x86-codegen--compiler-fusion-not-a-kernel"></a>
## GEMM-18. OpenVINO JIT GEMM emitter (AArch64/x86 codegen — compiler fusion, not a kernel) [#](#gemm-18-openvino-jit-gemm-emitter-aarch64x86-codegen--compiler-fusion-not-a-kernel)
**Provenance:** openvino @ `06bc815e` · `src/plugins/intel_cpu/src/emitters/snippets/aarch64/jit_gemm_emitter.cpp` L1–L60 (header/includes only; `abridged`) · symbol: `jit_gemm_emitter` · license Apache-2.0 · language C++ (JIT emitter) · backend CPU (AArch64/x86 via JIT) · status verified-source (emitter exists); emitted kernel code is generated at runtime (`not-checked`).

OpenVINO's CPU plugin does not ship handwritten GEMM kernels for every ISA; it JIT-emits them (JIT generator emits the actual instruction sequence at runtime) and delegates blocked GEMM to oneDNN/brgemm (`src/common/snippets/src/op/brgemm.cpp`, `fuse_transpose_brgemm.cpp` passes). This is compiler/JIT fusion infrastructure: the "kernel" is generated per shape/ISA. Recorded here so the CPU column is not misread as "no GEMM exists".

<pre><code><span class="tok-com">// Copyright (C) 2018-2026 Intel Corporation</span>
<span class="tok-com">// SPDX-License-Identifier: Apache-2.0</span>
<span class="tok-com">//</span>

<span class="tok-pre">#include</span> <span class="tok-str">"jit_gemm_emitter.hpp"</span>

<span class="tok-pre">#include</span> <span class="tok-op"><</span>cpu<span class="tok-op">/</span>aarch64<span class="tok-op">/</span>cpu_isa_traits.hpp<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cpu<span class="tok-op">/</span>aarch64<span class="tok-op">/</span>jit_generator.hpp<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cstddef<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>cstdint<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>memory<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>set<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>variant<span class="tok-op">></span>
<span class="tok-pre">#include</span> <span class="tok-op"><</span>vector<span class="tok-op">></span>

<span class="tok-pre">#include</span> <span class="tok-str">"cache/multi_cache.h"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"emitters/snippets/aarch64/jit_binary_call_emitter.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"emitters/snippets/aarch64/kernel_executors/gemm.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"emitters/snippets/aarch64/utils.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"emitters/snippets/utils/utils.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"emitters/utils.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"openvino/core/node.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"openvino/core/type.hpp"</span>
<span class="tok-pre">#include</span> <span class="tok-str">"openvino/core/type/element_type.hpp"</span>
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** M/N/K: runtime shapes drive codegen; A/B/C: delegated to oneDNN/brgemm or JIT-emitted; tensor cores: AMX/SVE via emitter; accumulation: oneDNN-defined; tiling: brgemm blocking; boundary: emitter predicates.

**Annotations:**

- Includes `jit_generator.hpp`, `kernel_executors/gemm.hpp` — the emitter builds GEMM call sequences.- Cross-ref: `openvino/src/common/snippets/src/pass/fuse_transpose_brgemm.cpp` (graph-pass fusion; findings.md has OpenVINO rows).- Not checked: emitted instruction sequences (runtime-generated).
<a id="gemm-19-directml--ascend--cuda-tile--xpu--vendor--compiler-delegation-no-snippet-found-for-handwritten-kernels"></a>
## GEMM-19. DirectML / Ascend / cuda-tile / XPU — vendor & compiler delegation (no-snippet-found for handwritten kernels) [#](#gemm-19-directml--ascend--cuda-tile--xpu--vendor--compiler-delegation-no-snippet-found-for-handwritten-kernels)
**Provenance:** directml @ `8700779f` (DxDispatch metacommand headers only — no `.cu/.cl/.comp/.metal/.wgsl` files found in clone; `no-snippet-found` for kernel source); ascend-pytorch @ `4e0f0de2` (ACLNN/ATB vendor-primitive wrappers, e.g. `fxrt/fxrt/src/ops/ascend/aclnn/aclnn_add_rms_norm_quant_v2.cpp` — excerpted under NORM-9); cuda-tile @ `25732e33` (MLIR dialect + compiler, no handwritten kernels — `no-snippet-found`); pytorch XPU `aten/src/ATen/native/xpu/GroupedBlas.cpp` (dispatch/checks only, kernels delegated to oneAPI — `not-checked`).

These four backends delegate tensor-core work to vendor runtimes (DirectML.dll metacommands, CANN ACLNN/ATB, NVIDIA cuda-tile compiler, Intel oneAPI/SYCL). No handwritten tensor kernels exist in the clones for them, so this atlas records `no-snippet-found` / `not-checked` rather than inventing snippets. The delegation layers themselves are source-present and excerpted where they carry fusion semantics (NORM-9, FUSE sections).

*No code block — see notes.*

**Family fields:** n/a — delegation layers; see per-backend notes in kernels.md.

**Annotations:**

- DirectML: `DxDispatch/src/dxdispatch/DirectMLHelpers/AbstractOperatorDesc.h` + `DmlGraphDeserialization.h` show the metacommand/graph abstraction (host-side).- Ascend: ACLNN op wrappers call `aclnnAddRmsNormQuantV2` etc. — vendor-primitive fusion (see FUSE-7).- cuda-tile: MLIR `cuda_tile` dialect (Apache-2.0 w/ LLVM exceptions); the "kernel" is IR; conformance tests exist (`test/coverage_test/`).- XPU: `GroupedBlas.cpp` contains shape/scale checks (`_check_scales_fp8_rowwise`, `check_swizzle`) — dispatch layer, kernels external.
